#!/usr/bin/env python3
"""Tests for the starter's scripts/generate_og_cards.py: its fonts and its layout (needs Pillow).

    python3 skills/new-website/scripts/tests/test_og_fonts.py

Why: with none of its fonts installed the generator once fell back to Pillow's default font,
which Pillow 12.2.0 draws ä, ö, ü, ß and — with as empty boxes, on cards that passed --check.
It must stop instead, before it writes a card, and name the files it looked for. Every run here
works on a copy of the generator in a temporary folder, so no card in the repo is touched.
OG_FONTS_REQUIRE_FONT=1 (CI) turns the one skip, "no font on this machine", into a failure.
"""
import contextlib, importlib.util, io, os, shutil, subprocess, sys, tempfile, unittest
from pathlib import Path

GENERATOR = Path(__file__).resolve().parents[2] / "templates/astro/scripts/generate_og_cards.py"

# The script run as `npm run og` runs it (as __main__), with every font file reported missing.
NO_FONTS_RUN = """
import pathlib, runpy, sys
real = pathlib.Path.exists
pathlib.Path.exists = lambda p: False if str(p).lower().endswith((".ttf", ".ttc")) else real(p)
sys.argv = [sys.argv[1], "--check"]
runpy.run_path(sys.argv[0], run_name="__main__")
"""


def site_copy(d: Path) -> Path:
    """The generator in a throwaway site folder: its ROOT, and so its OUT, is `d`."""
    (d / "scripts").mkdir()
    return Path(shutil.copy(GENERATOR, d / "scripts"))


def load(path: Path):
    spec = importlib.util.spec_from_file_location("generate_og_cards", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def exit_message(call):
    """What `call` passes to sys.exit; None if it returns or fails another way."""
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            call()
    except SystemExit as e:
        return str(e.code)
    except Exception:
        return None
    return None


class NoFont(unittest.TestCase):
    def test_the_run_stops_names_every_file_and_writes_no_card(self):
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            script = site_copy(d)
            r = subprocess.run([sys.executable, "-c", NO_FONTS_RUN, str(script)],
                               capture_output=True, text=True, timeout=60)
            self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
            self.assertIn("none of the fonts this script knows is installed", r.stderr)
            # The brand-kit installer reports only the last line, so it must say what to do on its own.
            last = r.stderr.strip().splitlines()[-1]
            self.assertTrue(last.startswith("No font for the share cards: install "), last)
            for reg, _, bold, _ in load(script)._FONT_CANDIDATES:
                self.assertIn(reg, r.stderr)
                self.assertIn(bold, r.stderr)
            self.assertFalse((d / "public").exists(), "a card was written before the stop")

    def test_font_stops_rather_than_return_a_default(self):
        with tempfile.TemporaryDirectory() as d:
            og = load(site_copy(Path(d)))
            og._REG = og._BOLD = None
            msg = exit_message(lambda: og.font(True, 40))
            self.assertIsNotNone(msg, "font() returned a font with nothing installed")
            self.assertIn("none of the fonts", msg)


class Resolver(unittest.TestCase):
    def test_the_first_pair_with_both_files_wins(self):
        with tempfile.TemporaryDirectory() as d:
            og = load(site_copy(Path(d)))
            f = {n: str(Path(d) / n) for n in ("a-reg", "a-bold", "b-reg", "b-bold", "c-reg")}
            for n in ("b-reg", "b-bold", "c-reg"):
                Path(f[n]).write_bytes(b"")
            og._FONT_CANDIDATES = [(f["a-reg"], 0, f["a-bold"], 1), (f["b-reg"], 0, f["b-bold"], 2)]
            self.assertEqual(og._resolve_fonts(), ((f["b-reg"], 0), (f["b-bold"], 2)))
            og._FONT_CANDIDATES = [(f["c-reg"], 0, f["a-bold"], 0)]
            self.assertEqual(og._resolve_fonts(), (None, None), "a regular file with no bold is no pair")


class WithAFont(unittest.TestCase):
    def test_a_run_says_which_font_it_used(self):
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            og = load(site_copy(d))
            if og._REG is None:
                if os.environ.get("OG_FONTS_REQUIRE_FONT") == "1":
                    self.fail("no font of the generator's list is installed here")
                self.skipTest("no font of the generator's list is installed here")
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                og.main()
            self.assertIn(f"  font: {og._REG[0]}", out.getvalue())
            self.assertTrue((d / "public/images/og/default.jpg").exists())


# The title wrapped to three lines at the largest size, with two subtitles under it.
LONG_TITLE = "Build a complete website with AI. Croftweaver is free."


class Layout(unittest.TestCase):
    """Why: a three-line title at full size pushed two subtitles into the footer url, and
    --check passed the card. The title must shrink until everything ends above the footer."""

    def boxes(self, title, subtitles):
        with tempfile.TemporaryDirectory() as d:
            og = load(site_copy(Path(d)))
            if og._REG is None:
                if os.environ.get("OG_FONTS_REQUIRE_FONT") == "1":
                    self.fail("no font of the generator's list is installed here")
                self.skipTest("no font of the generator's list is installed here")
            og.DEFAULT_TITLE, og.DEFAULT_SUBTITLES, og.SITE_URL_LABEL = title, subtitles, "example.com"
            drawn, real = [], og.ImageDraw.ImageDraw.text

            def record(draw, xy, text, *a, **k):
                drawn.append((text, draw.textbbox(xy, text, font=k.get("font")), k.get("font").size))
                return real(draw, xy, text, *a, **k)

            og.ImageDraw.ImageDraw.text = record
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    og.main()  # the path `npm run og` takes
            finally:
                og.ImageDraw.ImageDraw.text = real
            return drawn

    def test_a_long_title_and_two_subtitles_end_above_the_footer(self):
        drawn = self.boxes(LONG_TITLE, ["Weave websites that rank,", "on Google and in AI answers."])
        footer = [b for t, b, _ in drawn if t == "example.com"]
        self.assertEqual(len(footer), 1, drawn)
        lowest = max(b[3] for t, b, _ in drawn if t != "example.com")
        self.assertLess(lowest, footer[0][1], f"text reaches the footer: {drawn}")
        self.assertIn("Weave websites that rank,", [t for t, _, _ in drawn], "a subtitle was not drawn")

    def test_only_a_title_that_does_not_fit_shrinks(self):
        subs = ["One line,", "and another."]
        short = [z for t, _, z in self.boxes("Short title.", subs) if t == "Short title."]
        long = [z for t, _, z in self.boxes(LONG_TITLE, subs) if t.startswith("Build")]
        self.assertEqual(short, [84], "a title with room kept to the largest size")
        self.assertTrue(long and long[0] < 84, f"the long title did not shrink: {long}")

    def test_marks_below_a_letter_count_toward_the_height(self):
        dots = chr(0x323) * 8  # combining dots below: ink deeper than any plain letter
        drawn = self.boxes(LONG_TITLE + " More words.", ["first", "g" + dots])
        footer = [b for t, b, _ in drawn if t == "example.com"]
        lowest = max(b[3] for t, b, _ in drawn if t != "example.com")
        self.assertLess(lowest, footer[0][1], f"text reaches the footer: {drawn}")

    def test_a_card_with_no_title_or_subtitle_still_draws(self):
        drawn = self.boxes("", [])
        self.assertEqual([t for t, _, _ in drawn], ["Your Brand", "example.com"], drawn)

    def test_a_card_that_cannot_clear_the_footer_stops(self):
        with tempfile.TemporaryDirectory() as d:
            og = load(site_copy(Path(d)))
            if og._REG is None:
                self.skipTest("no font of the generator's list is installed here")
            # A shorter card, so no title fits at the smallest size on any font (stacked marks
            # grew the ink on macOS's font but not on DejaVu Sans, which CI uses).
            og.H = 420
            og.DEFAULT_TITLE, og.DEFAULT_SUBTITLES = LONG_TITLE, ["first", "second"]
            msg = exit_message(og.main)
            self.assertIsNotNone(msg, "the card was drawn over the footer")
            self.assertIn("reach the footer even at 52pt", msg)
            self.assertFalse((Path(d) / "public").exists(), "a card was written before the stop")

if __name__ == "__main__":
    unittest.main(verbosity=2)
