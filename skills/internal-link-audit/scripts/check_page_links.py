#!/usr/bin/env python3
"""Is one new page linked well enough? Reads the built site (dist/) and checks three things:

  L1  at least 2 other pages link to it, and at least 1 of them from its body: inside that page's
      <main>, and not inside a <header>, <nav>, <footer> or <aside>.
  L2  (with --hub) the hub links to it from the hub's body, and the page links back to the hub
      from an <a> inside the page's own <main> (a breadcrumb <nav> inside <main> counts).
  L3  it is at most 3 clicks from the home page.

  python3 check_page_links.py dist /new-page --site https://example.com (--hub /hub | --no-hub)

Exit 0: all met. Exit 1: each miss is listed, with the pages that link here. Exit 2: the check
cannot judge (no dist/, a --site with no host, no file for the page or the hub, neither --hub nor
--no-hub, --hub given and the page has no <main>, a folder it cannot read, two files that serve one
address, or a page with a <base> element, which it does not apply). An <a> with a `hidden`
attribute, or inside an element that has one or inside a <template>, is not counted, nor is one
with a backslash before its `?` or `#` (a browser reads it as a slash, so where it goes is not what
this check reads); CSS is not read. Standard library only; Python 3.9 or newer.
"""
import argparse
import os
import re
import sys
from html.parser import HTMLParser
from urllib.parse import unquote, urljoin, urlsplit

NEEDED = 2          # pages that must link here (L1)
MAX_DEPTH = 3       # clicks from home (L3)
LIST_MAX = 10       # inbound pages printed; a footer link makes every page one
NOT_BODY = {"header", "nav", "footer", "aside"}
VOID = {"br", "hr", "img", "input", "meta", "link", "wbr", "source", "col", "area", "base", "embed",
        "track", "param"}
# HTML's rules for an omitted </li>, </dt>, </dd> or </p> (the parsing section of the HTML standard): a
# new <li> ends the nearest open <li>, and a new <dt> or <dd> the nearest open one of either, unless a
# "special" element (address, div and p apart) is nearer, so a nested list's items never end the outer
# item; a block-starting tag ends an open <p> within button scope (<table> not in quirks mode; the doctype
# is not read, so here it always does). Not followed: SVG and MathML scope markers, a nested <form>,
# formatting elements the standard reopens, and misnested end tags.
SPECIAL = set(("address applet area article aside base basefont bgsound blockquote body br button caption "
               "center col colgroup dd details dir div dl dt embed fieldset figcaption figure footer form "
               "frame frameset h1 h2 h3 h4 h5 h6 head header hgroup hr html iframe img input keygen li link "
               "listing main marquee menu meta nav noembed noframes noscript object ol p param plaintext pre "
               "script search section select source style summary table tbody td template textarea tfoot th "
               "thead title tr track ul wbr xmp").split())
LI_STOPS = SPECIAL - {"address", "div", "p"}
P_STOPS = {"applet", "caption", "html", "table", "td", "th", "marquee", "object", "template", "button"}
P_ENDERS = set(("address article aside blockquote center details dialog dir div dl fieldset figcaption figure "
                "footer header hgroup main menu nav ol p search section summary ul h1 h2 h3 h4 h5 h6 pre "
                "listing form table hr xmp plaintext li dd dt").split())


def fold_host(host):
    host = (host or "").lower()
    return host[4:] if host.startswith("www.") else host


def fold_path(path, decode=False):
    """A page's key: leading slash, no closing slash (home is "/"). A link's path is also
    percent-decoded, so /caf%C3%A9 finds the file café.html. Letters are compared as written."""
    if decode:
        path = unquote(path)
    path = "/" + path.lstrip("/")
    return path.rstrip("/") or "/"


class Cannot(Exception):
    """The site is in a shape the check cannot judge: main() reports it as exit 2."""


class Links(HTMLParser):
    """Every <a href> of one page, each with whether it sits in the body (inside <main>, outside
    header, nav, footer and aside) and whether it sits inside <main> at all. Hidden ones are left out."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.stack = []             # (tag, hidden, in-main marker, not-body marker) of open tags
        self.has_main = False
        self.has_base = False
        self.links = []             # (href, in_main, body)

    def _state(self):
        hidden = any(h for _, h, _, _ in self.stack)
        in_main = any(m for _, _, m, _ in self.stack)
        not_body = any(n for _, _, _, n in self.stack)
        return hidden, in_main, in_main and not not_body

    def _end_open(self, names, stops):
        """End the nearest open element of `names`, and what is inside it, unless one of `stops` is nearer."""
        for i in range(len(self.stack) - 1, -1, -1):
            if self.stack[i][0] in names:
                del self.stack[i:]
                return
            if self.stack[i][0] in stops:
                return

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "base":                       # whatever its attributes: the check does not apply one
            self.has_base = True
        if tag == "a" and a.get("href") is not None and "hidden" not in a:
            hidden, in_main, body = self._state()
            if not hidden:
                self.links.append((a["href"], in_main, body))
        if tag == "li":
            self._end_open(("li",), LI_STOPS)
        if tag in ("dt", "dd"):
            self._end_open(("dt", "dd"), LI_STOPS)
        if tag in P_ENDERS:
            self._end_open(("p",), P_STOPS)
        if tag in VOID:
            return
        if tag == "main":
            self.has_main = True
        self.stack.append((tag, "hidden" in a or tag == "template", tag == "main", tag in NOT_BODY))

    def handle_endtag(self, tag):
        if tag in VOID or all(t != tag for t, _, _, _ in self.stack):
            return
        while self.stack:                       # close tags the markup left open inside this one
            if self.stack.pop()[0] == tag:
                break


def served_address(rel):
    """dist-relative file path -> (page key, the address the file is served at)."""
    p = "/" + rel.replace(os.sep, "/")
    p = p[:-len(".html")]
    if p == "/index":
        return "/", "/"
    if p.endswith("/index"):
        key = p[:-len("/index")]
        return key, key + "/"
    return p, p


def _raise(e):
    raise e                             # os.walk skips an unreadable folder unless told otherwise


def read_site(dist, site_host):
    """{page key: (has_main, [(target key, in_main, body)])} for every dist/**/*.html."""
    pages = {}
    for root, _, files in os.walk(dist, onerror=_raise):
        for name in sorted(files):
            if not name.endswith(".html"):
                continue
            full = os.path.join(root, name)
            key, address = served_address(os.path.relpath(full, dist))
            with open(full, encoding="utf-8", errors="replace") as f:
                parser = Links()
                parser.feed(f.read())
                parser.close()
            if parser.has_base:
                raise Cannot("%s has a <base> element, which this check does not apply" % key)
            if fold_path(key) in pages:
                raise Cannot("two files serve %s" % fold_path(key))
            base = "https://" + site_host + address
            edges = []
            for href, in_main, body in parser.links:
                if "\\" in re.split("[?#]", href, maxsplit=1)[0]:     # a browser reads it as "/": urlsplit names another host
                    print("warning: ignored the link %r on %s: a backslash in its address" % (href, key), file=sys.stderr)
                    continue
                try:
                    u = urlsplit(urljoin(base, href.strip()))
                    host = u.hostname
                except ValueError:      # such as https://[ : not a link a browser can follow
                    print("warning: ignored the malformed link %r on %s" % (href, key), file=sys.stderr)
                    continue
                if u.scheme not in ("http", "https") or fold_host(host) != site_host:
                    continue
                edges.append((fold_path(u.path, decode=True), in_main, body))
            pages[fold_path(key)] = (parser.has_main, edges)
    return pages


def depths(pages):
    """Clicks from home to each page (breadth first over every counted link)."""
    seen = {"/": 0}
    queue = ["/"]
    while queue:
        cur = queue.pop(0)
        for tgt, _, _ in pages.get(cur, (False, []))[1]:
            if tgt in pages and tgt not in seen:
                seen[tgt] = seen[cur] + 1
                queue.append(tgt)
    return seen


def plural(n, one, many):
    return "%d %s" % (n, one if n == 1 else many)


def main(argv=None):
    ap = argparse.ArgumentParser(description="Check that one new page is linked well enough.")
    ap.add_argument("dist", help="the built site folder")
    ap.add_argument("page", help="the page's path, such as /guides/new-page")
    ap.add_argument("--site", required=True, help="the site's address, such as https://example.com")
    grp = ap.add_mutually_exclusive_group()
    grp.add_argument("--hub", help="the page's hub, as a path")
    grp.add_argument("--no-hub", action="store_true", help="the page has no hub")
    args = ap.parse_args(argv)

    def cannot(msg):
        print("cannot judge: " + msg, file=sys.stderr)
        return 2

    site_host = fold_host(urlsplit(args.site).hostname)
    if not site_host:
        return cannot("--site %r has no host" % args.site)
    if not os.path.isdir(args.dist):
        return cannot("%s is not a folder (build the site first)" % args.dist)
    if not args.hub and not args.no_hub:
        return cannot("say --hub /path, or --no-hub if the page has no hub")
    page = fold_path(args.page)
    hub = fold_path(args.hub) if args.hub else None
    try:
        pages = read_site(args.dist, site_host)
    except Cannot as e:
        return cannot(str(e))
    if "/" not in pages:
        return cannot("no built file for the home page in %s (index.html)" % args.dist)
    if page not in pages:
        return cannot("no built file for %s in %s" % (page, args.dist))
    if hub and hub not in pages:
        return cannot("no built file for the hub %s in %s" % (hub, args.dist))
    if hub and not pages[page][0]:
        return cannot("%s has no <main>, so it cannot link back to its hub from one" % page)

    inbound = []                    # (source, in_main, body, source has main)
    for src, (has_main, edges) in sorted(pages.items()):
        if src == page:
            continue
        hits = [e for e in edges if e[0] == page]
        if hits:
            inbound.append((src, any(e[2] for e in hits), has_main))
    bodies = [s for s, body, _ in inbound if body]
    depth = depths(pages).get(page)

    print("%s: %s" % (page, "hub " + hub if hub else "no hub"))
    print("%s link here (%d needed), %d from their body:" % (
        plural(len(inbound), "page", "pages"), NEEDED, len(bodies)))
    shown = sorted(inbound, key=lambda i: (not i[1], i[0]))[:LIST_MAX]     # body links first
    for src, body, has_main in shown:
        note = "body" if body else ("not body (outside <main>, or in header, nav, footer, aside)" if has_main else "no <main> on that page")
        print("  %s  %s" % (src, note))
    if len(inbound) > LIST_MAX:
        print("  ... and %d more" % (len(inbound) - LIST_MAX))
    print("clicks from home: %s" % ("not reachable" if depth is None else depth))

    misses = []
    if len(inbound) < NEEDED:
        misses.append("only %s here, %d needed" % (
            "1 page links" if len(inbound) == 1 else "%d pages link" % len(inbound), NEEDED))
    if not bodies:
        misses.append("no body link: no page links here from inside its <main> "
                      "(outside header, nav, footer and aside)")
    if hub:
        hub_has_main, hub_edges = pages[hub]
        if not hub_has_main:
            misses.append("the hub %s has no <main>, so it has no body link to this page" % hub)
        elif not any(t == page and body for t, _, body in hub_edges):
            misses.append("the hub %s has no body link to this page" % hub)
        if not any(t == hub and in_main for t, in_main, _ in pages[page][1]):
            misses.append("does not link back to its hub %s from <main>" % hub)
    if depth is None:
        misses.append("cannot be reached from the home page")
    elif depth > MAX_DEPTH:
        misses.append("is %d clicks from the home page, %d allowed" % (depth, MAX_DEPTH))

    if misses:
        for m in misses:
            print("MISS: " + m)
        return 1
    print("OK: L1, L2 and L3 met" if hub else "OK: L1 and L3 met (no hub)")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except OSError as e:                # an unreadable file is "cannot judge", never "misses"
        print("cannot judge: %s" % e, file=sys.stderr)
        sys.exit(2)
