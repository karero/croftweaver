"""Tests for check_live_noindex.py. Each test runs the script the way the launch check does,
`python3 check_live_noindex.py <address>`, against a local server. The sitemap files and the
page in tests/fixtures/noindex are from a build of the starter (2026-12-31; the page is cut to
its head), with the server's address put where the build wrote https://example.com. Standard
library only; no real requests.

    python3 -m unittest discover -s skills/website-launch-check/scripts/tests
"""
import subprocess
import sys
import threading
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCRIPT = HERE.parent / "check_live_noindex.py"
FIX = HERE / "fixtures" / "noindex"
sys.path.insert(0, str(HERE.parent))
import check_live_noindex as noindex  # noqa: E402

INDEX = (FIX / "sitemap-index.xml").read_text(encoding="utf-8")
URLSET = (FIX / "sitemap-0.xml").read_text(encoding="utf-8")
PAGE = (FIX / "privacy.html").read_text(encoding="utf-8")
ROBOTS_TAG = '<meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1">'
PATHS = ("/", "/legal-notice", "/privacy")


class Site:
    """The starter's sitemap and page on 127.0.0.1; `routes` replaces single answers."""

    def __init__(self, routes=None):
        outer = self

        class H(BaseHTTPRequestHandler):
            def do_GET(self):
                status, headers, body = outer.routes.get(self.path, (404, [], "not found"))
                data = body.encode("utf-8")
                self.send_response(status)
                for name, value in headers:
                    self.send_header(name, value)
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)

            def log_message(self, *a):
                pass

        self.httpd = ThreadingHTTPServer(("127.0.0.1", 0), H)
        self.address = f"http://127.0.0.1:{self.httpd.server_address[1]}"
        here = lambda text: text.replace("https://example.com", self.address)
        self.routes = {
            "/sitemap-index.xml": (200, [("Content-Type", "application/xml")], here(INDEX)),
            "/sitemap-0.xml": (200, [("Content-Type", "application/xml")], here(URLSET)),
        }
        for path in PATHS:
            self.routes[path] = page()
        for path, answer in (routes or {}).items():
            if answer is None:
                del self.routes[path]
            else:
                self.routes[path] = (answer[0], answer[1], here(answer[2]))
        threading.Thread(target=self.httpd.serve_forever, daemon=True).start()

    def close(self):
        self.httpd.shutdown()
        self.httpd.server_close()


def page(body=PAGE, status=200, headers=()):
    return (status, [("Content-Type", "text/html; charset=utf-8"), *headers], body)


def with_tag(tag):
    assert ROBOTS_TAG in PAGE
    return page(PAGE.replace(ROBOTS_TAG, tag))


def xml(body):
    return (200, [("Content-Type", "application/xml")], body)


def urlset(*addresses):
    return xml('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
               + "".join(f"<url><loc>{a}</loc></url>" for a in addresses) + "</urlset>")


class Run(unittest.TestCase):
    def run_check(self, routes=None, address=None):
        site = Site(routes)
        self.addCleanup(site.close)
        done = subprocess.run([sys.executable, str(SCRIPT), address or site.address],
                              capture_output=True, text=True, timeout=60)
        return done.returncode, done.stdout, site.address

    def assert_blocked(self, routes, said):
        code, out, address = self.run_check(routes)
        self.assertEqual(code, 1, out)
        lines = [line for line in out.splitlines() if line.startswith("✗")]
        self.assertEqual(len(lines), 1, out)
        self.assertIn(f"{address}/privacy ", lines[0])
        self.assertIn(said, lines[0])

    def test_clean_site(self):
        code, out, _ = self.run_check()
        self.assertEqual((code, out), (0, "✓: 3 of 3 listed pages read; none says noindex or none.\n"))

    def test_meta_tags_that_block(self):
        for tag, said in (
            ('<meta name="robots" content="noindex, follow">', 'meta robots "noindex, follow"'),
            ('<meta name="Robots" content="NONE">', 'meta robots "NONE"'),
            ('<meta name="robots" content="noindex nofollow">', 'meta robots "noindex nofollow"'),
            ('<meta content=noindex name=robots />', 'meta robots "noindex"'),
            ('<meta name="googlebot" content="noindex">', 'meta googlebot "noindex"'),
            (ROBOTS_TAG + '<meta name="robots" content="none">', 'meta robots "none"'),
        ):
            with self.subTest(tag=tag):
                self.assert_blocked({"/privacy": with_tag(tag)}, said)

    def test_headers_that_block(self):
        for value in ("noindex", "nofollow, noindex", "googlebot: noindex", "googlebot:noindex",
                      "GoogleBot: nofollow, noindex", "otherbot: nofollow, googlebot: none",
                      "max-snippet: -1, noindex"):
            with self.subTest(value=value):
                self.assert_blocked({"/privacy": page(headers=[("X-Robots-Tag", value)])}, f'header X-Robots-Tag "{value}"')

    def test_a_second_header_is_read(self):
        self.assert_blocked({"/privacy": page(headers=[("X-Robots-Tag", "nofollow"), ("X-Robots-Tag", "noindex")])},
                            'header X-Robots-Tag "noindex"')

    def test_a_header_on_a_file_that_is_no_page(self):
        pdf = (200, [("Content-Type", "application/pdf"), ("X-Robots-Tag", "noindex")], "%PDF")
        self.assert_blocked({"/privacy": pdf}, 'header X-Robots-Tag "noindex"')

    def test_what_does_not_block(self):
        for routes in (
            {"/privacy": with_tag('<meta name="robots" content="max-image-preview:none">')},
            {"/privacy": with_tag('<meta name="robots" content="max-image-preview: none, follow">')},
            {"/privacy": with_tag('<meta name="googlebot-news" content="noindex">')},
            {"/privacy": with_tag('<!-- <meta name="robots" content="noindex"> --><script>"<meta name=robots content=noindex>"</script>')},
            {"/privacy": page(headers=[("X-Robots-Tag", "max-image-preview: none")])},
            {"/privacy": page(headers=[("X-Robots-Tag", "otherbot: noindex, nofollow")])},
            {"/privacy": page(headers=[("X-Robots-Tag", "googlebot-news: noindex")])},
            {"/privacy": page(headers=[("X-Robots-Tag", "unavailable_after: 25 Jun 2030 15:00:00 PST")])},
        ):
            with self.subTest(routes=routes["/privacy"][1:]):
                code, out, _ = self.run_check(routes)
                self.assertEqual(code, 0, out)

    def test_an_unread_page_is_not_a_clean_one(self):
        for answer in (page(status=404), page(status=403), page(status=500)):
            with self.subTest(status=answer[0]):
                code, out, address = self.run_check({"/privacy": answer})
                self.assertEqual(code, 2, out)
                self.assertIn(f"not checked: {address}/privacy answered {answer[0]}", out)
                self.assertIn("2 of 3 listed pages read", out)
                self.assertNotIn("✓", out)

    def test_an_answer_that_cannot_be_read_is_not_a_clean_one(self):
        for answer, said in ((page(""), "answered with nothing in it"),
                             (page(headers=[("Content-Encoding", "gzip")]), "answered compressed (gzip)")):
            with self.subTest(said=said):
                code, out, address = self.run_check({"/privacy": answer})
                self.assertEqual(code, 2, out)
                self.assertIn(f"not checked: {address}/privacy {said}", out)

    def test_a_page_sent_with_no_type_is_read(self):
        tag = with_tag('<meta name="robots" content="noindex">')
        self.assert_blocked({"/privacy": (200, [], tag[2])}, 'meta robots "noindex"')

    def test_a_page_in_utf_16_is_not_a_clean_one(self):
        tagged = with_tag('<meta name="robots" content="noindex">')[2]
        code, out, address = self.run_check({"/privacy": page("".join(c + "\x00" for c in tagged))})
        self.assertEqual(code, 2, out)
        self.assertIn(f"not checked: {address}/privacy is in a text encoding", out)

    def rerun(self, site):
        done = subprocess.run([sys.executable, str(SCRIPT), site.address],
                              capture_output=True, text=True, timeout=60)
        return done.returncode, done.stdout

    def test_an_entry_with_no_address_is_said(self):
        site = Site()
        self.addCleanup(site.close)
        for entry in ("", "  "):
            with self.subTest(entry=entry):
                site.routes["/sitemap-0.xml"] = urlset(site.address + "/privacy", entry)
                code, out = self.rerun(site)
                self.assertEqual(code, 2, out)
                self.assertIn("/sitemap-0.xml has 1 entry(s) with no address", out)
                self.assertIn("1 of 1 listed pages read", out)

    def test_a_redirect_to_another_site_is_not_judged(self):
        site = Site()
        self.addCleanup(site.close)
        other = site.address.replace("127.0.0.1", "localhost")
        site.routes["/privacy"] = (301, [("Location", other + "/")], "")
        code, out = self.rerun(site)
        self.assertEqual(code, 2, out)
        self.assertIn(f"/privacy redirects to another site, {other}/", out)

    def test_a_domain_with_umlauts_is_asked_for_in_its_ascii_form(self):
        # Python would turn one such name (with a sharp s) into another domain.
        for address in ("https://m\u00fcller.invalid", "https://fa\u00df.invalid"):
            with self.subTest(address=address):
                code, out, _ = self.run_check(address=address)
                self.assertEqual(code, 2, out)
                self.assertIn("give the domain in its xn-- form", out)
                self.assertNotIn("sitemap", out)

    def test_www_is_the_same_site(self):
        self.assertEqual(noindex.site_of("https://www.example.com/"), noindex.site_of("https://example.com/a"))

    def test_an_unreadable_page_still_shows_its_header(self):
        tagged = "".join(c + "\x00" for c in PAGE)
        self.assert_blocked({"/privacy": page(tagged, headers=[("X-Robots-Tag", "noindex")])},
                            'header X-Robots-Tag "noindex"')

    def test_a_rule_after_another_crawlers_name_and_a_comma_is_not_a_clean_one(self):
        code, out, address = self.run_check(
            {"/privacy": page(headers=[("X-Robots-Tag", "otherbot: nofollow, noindex")])})
        self.assertEqual(code, 2, out)
        self.assertIn(f"not checked: {address}/privacy has X-Robots-Tag", out)

    def test_the_first_of_two_same_attributes_counts(self):
        self.assert_blocked({"/privacy": with_tag('<meta name="robots" content="noindex" content="index">')},
                            'meta robots "noindex"')

    def test_tags_in_a_file_that_is_no_page_do_not_count(self):
        text = (200, [("Content-Type", "text/plain")], '<meta name="robots" content="noindex">')
        code, out, _ = self.run_check({"/privacy": text})
        self.assertEqual(code, 0, out)

    def test_blocked_and_unread_are_both_named(self):
        code, out, address = self.run_check({
            "/privacy": page(headers=[("X-Robots-Tag", "noindex")]), "/legal-notice": page(status=500)})
        self.assertEqual(code, 1, out)
        self.assertIn(f"✗ {address}/privacy ", out)
        self.assertIn(f"not checked: {address}/legal-notice answered 500", out)

    def test_a_redirect_is_followed_and_judged(self):
        self.assert_blocked({"/privacy": (301, [("Location", "/privacy-2")], ""),
                             "/privacy-2": page(headers=[("X-Robots-Tag", "noindex")])},
                            'header X-Robots-Tag "noindex"')

    def test_sitemaps_that_cannot_be_read(self):
        for name, routes, said in (
            ("none at all", {"/sitemap-index.xml": None}, "/sitemap.xml answered 404"),
            ("server error", {"/sitemap-index.xml": (500, [], "")}, "/sitemap-index.xml answered 500"),
            ("a web page", {"/sitemap-index.xml": page("<!doctype html><p>hello")}, "is not a sitemap"),
            ("another XML file", {"/sitemap-index.xml": xml("<rss></rss>")}, "is not a sitemap (it starts with <rss>)"),
            ("empty", {"/sitemap-index.xml": urlset()}, "the sitemap lists no page"),
            ("missing child", {"/sitemap-0.xml": None}, "/sitemap-0.xml answered 404"),
            ("index in index", {"/sitemap-0.xml": xml(INDEX)}, "inside a sitemap index"),
        ):
            with self.subTest(name=name):
                code, out, _ = self.run_check(routes)
                self.assertEqual(code, 2, out)
                self.assertIn(said, out)
                self.assertNotIn("✓", out)

    def test_a_plain_sitemap_xml(self):
        routes = {"/sitemap-index.xml": None, "/sitemap.xml": xml(URLSET),
                  "/privacy": page(headers=[("X-Robots-Tag", "noindex")])}
        self.assert_blocked(routes, 'header X-Robots-Tag "noindex"')

    def test_addresses_on_another_site_are_not_followed(self):
        # A sitemap still naming the placeholder domain must not pass for this site.
        for address in ("https://elsewhere.invalid/", "file:///etc/hosts", "https://[abc"):
            with self.subTest(address=address):
                code, out, _ = self.run_check({"/sitemap-0.xml": urlset(address)})
                self.assertEqual(code, 2, out)
                self.assertIn(f"not checked: {address} is not an address on 127.0.0.1", out)

    def test_an_address_that_is_none(self):
        code, out, _ = self.run_check(address="example.com")
        self.assertEqual(code, 2, out)
        self.assertIn("is not an http(s) address", out)


if __name__ == "__main__":
    unittest.main()
