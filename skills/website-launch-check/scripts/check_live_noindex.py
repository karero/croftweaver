#!/usr/bin/env python3
"""check_live_noindex.py — is a page the live sitemap lists told to stay out of search?

    python3 check_live_noindex.py <live address>

Reads the sitemap, then every address in it: the X-Robots-Tag headers and, for an HTML answer,
the robots and googlebot meta tags. Exit 1: at least one page says noindex or none (each named).
Exit 2: none found, but something was not read ("not checked" lines say what). Exit 0: every
listed page was read and none says it. It judges what it is served, for Google: a rule naming
another crawler does not count. A space separates rules as a comma does. Standard library only.
"""
import html.parser
import http.client
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET

# These rules carry a value after a colon, so `max-image-preview:none` is not `none`.
VALUE_RULES = re.compile(r"\b(?:max-snippet|max-image-preview|max-video-preview|unavailable_after)\s*:\s*[^,\s]*")
AGENT = re.compile(r"\s*([a-z][a-z0-9_-]*)\s*:(.*)", re.S)
META_NAMES = ("robots", "googlebot")


class NotRead(Exception):
    def __init__(self, why, status=None):
        super().__init__(why)
        self.status = status


def blocks(text):
    words = re.split(r"[\s,]+", VALUE_RULES.sub(" ", text.lower()))
    return "noindex" in words or "none" in words


def header_blocks(value):
    """An X-Robots-Tag value: True if it says noindex or none to every crawler or to googlebot.
    None if it says so only after another crawler's name and a comma: unclear whom that means."""
    agent, unclear = None, False
    for part in VALUE_RULES.sub(" ", value.lower()).split(","):
        named = AGENT.match(part)
        if named:
            agent, part = named.group(1), named.group(2)
        if blocks(part):
            if agent in (None, "googlebot"):
                return True
            unclear = unclear or not named
    return None if unclear else False


class Metas(html.parser.HTMLParser):
    def __init__(self):
        super().__init__()
        self.found = []

    def handle_starttag(self, tag, attrs):
        a = {name: value or "" for name, value in reversed(attrs)}  # a browser keeps the first
        name = a.get("name", "").lower()
        if tag == "meta" and name in META_NAMES:
            self.found.append((name, a.get("content", "")))


def site_of(url):
    try:
        host = (urllib.parse.urlsplit(url).hostname or "").lower()
    except ValueError:
        return ""
    return host[4:] if host.startswith("www.") else host


def fetch(url, site):
    """Returns (headers, body) of a final 2xx answer from this site."""
    if not url.lower().startswith(("http://", "https://")) or site_of(url) != site:
        raise NotRead(f"is not an address on {site}")
    req = urllib.request.Request(url, headers={"User-Agent": "croftweaver-launch-check"})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            status, headers, final = r.status, r.headers, r.geturl()
            body = r.read()
    except urllib.error.HTTPError as e:
        raise NotRead(f"answered {e.code}", e.code)
    except (urllib.error.URLError, http.client.HTTPException, OSError, ValueError) as e:
        raise NotRead(f"could not be fetched: {getattr(e, 'reason', e)}")
    if not 200 <= status < 300:
        raise NotRead(f"answered {status}", status)
    if site_of(final) != site:
        raise NotRead(f"redirects to another site, {final}")
    packed = headers.get("Content-Encoding", "identity").lower()
    if packed != "identity":
        raise NotRead(f"answered compressed ({packed}), though none was asked for")
    if not body.strip():
        raise NotRead("answered with nothing in it")
    return headers, body


def read_sitemap(url, site, unread):
    """Returns (is_index, addresses)."""
    body = fetch(url, site)[1]
    try:
        root = ET.fromstring(body)
    except ET.ParseError:
        raise NotRead("is not a sitemap (not XML)")
    space, _, kind = root.tag.rpartition("}")
    space = space + "}" if space else ""
    if kind not in ("urlset", "sitemapindex"):
        raise NotRead(f"is not a sitemap (it starts with <{kind}>)")
    entry = "url" if kind == "urlset" else "sitemap"
    addresses = [(e.findtext(space + "loc") or "").strip() for e in root.findall(space + entry)]
    if "" in addresses:
        unread.append(f"{url} has {addresses.count('')} entry(s) with no address")
    return kind == "sitemapindex", [a for a in addresses if a]


def listed_pages(origin, site, unread):
    for name in ("/sitemap-index.xml", "/sitemap.xml"):
        try:
            is_index, addresses = read_sitemap(origin + name, site, unread)
            break
        except NotRead as e:
            if e.status == 404 and name != "/sitemap.xml":
                continue
            unread.append(f"{origin + name} {e}")
            return []
    if not is_index:
        return addresses
    pages = []
    for child in addresses:
        try:
            nested, found = read_sitemap(child, site, unread)
            if nested:
                raise NotRead("is a sitemap index inside a sitemap index, which is not followed")
            pages += found
        except NotRead as e:
            unread.append(f"{child} {e}")
    return pages


def reasons(headers, body):
    """Why a page is kept out of search, as a list; empty when it is not."""
    values = headers.get_all("X-Robots-Tag") or []
    found = [f'header X-Robots-Tag "{v}"' for v in values if header_blocks(v)]
    # A browser guesses at a page sent with no type, so its tags are read too.
    if headers.get("Content-Type") is None or headers.get_content_type() in ("text/html", "application/xhtml+xml"):
        if b"\x00" in body:  # UTF-16 or UTF-32, where the tags would read as nothing
            if not found:
                raise NotRead("is in a text encoding this check does not read (UTF-16 or UTF-32)")
        else:
            metas = Metas()
            metas.feed(body.decode("utf-8", errors="replace"))
            metas.close()
            found += [f'meta {name} "{content}"' for name, content in metas.found if blocks(content)]
    unclear = [v for v in values if header_blocks(v) is None]
    if unclear and not found:
        raise NotRead(f'has X-Robots-Tag "{unclear[0]}": it is unclear whether that noindex is meant for Google too')
    return found


def main(argv):
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")
    if len(argv) != 2:
        print("usage: check_live_noindex.py <live address>", file=sys.stderr)
        return 2
    address = urllib.parse.urlsplit(argv[1])
    if address.scheme not in ("http", "https") or not address.hostname:
        print(f"not checked: the address {argv[1]!r} is not an http(s) address")
        return 2
    if not address.hostname.isascii():
        print(f"not checked: {argv[1]!r} has letters outside a-z; give the domain in its xn-- form")
        return 2
    unread, blocked, read = [], 0, 0
    site = site_of(argv[1])
    pages = list(dict.fromkeys(listed_pages(f"{address.scheme}://{address.netloc}", site, unread)))
    for page in pages:
        try:
            found = reasons(*fetch(page, site))
        except NotRead as e:
            unread.append(f"{page} {e}")
            continue
        read += 1
        if found:
            blocked += 1
            print(f"✗ {page} is told to stay out of search: {'; '.join(found)}")
    if not pages and not unread:
        unread.append("the sitemap lists no page")
    for line in unread:
        print(f"not checked: {line}")
    if blocked:
        return 1
    print(f"{'not checked' if unread else '✓'}: {read} of {len(pages)} listed pages read; none says noindex or none.")
    return 2 if unread else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
