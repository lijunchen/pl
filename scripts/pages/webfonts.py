"""Package Source Han Serif and Source Han Sans as web fonts cut down to the characters the site uses.

Readers who have the fonts installed load nothing: each @font-face tries local() first.
The others download one WOFF2 per face, holding only the glyphs that appear in that face.
"""

from html.parser import HTMLParser
import hashlib
import os
from pathlib import Path
import re

PLACEHOLDER = "__WEBFONTS__"

# Characters drawn in Chinese faces; everything else is "latin". Full-width punctuation and the
# general-punctuation block (quotes, dashes, ellipsis) go with the Chinese text.
CJK_RANGES = ((0x2010, 0x2027), (0x2E80, 0x9FFF), (0xF900, 0xFAFF), (0xFE30, 0xFE4F), (0xFF00, 0xFFEF), (0x20000, 0x2FFFF))


def is_cjk(c):
    return any(lo <= ord(c) <= hi for lo, hi in CJK_RANGES)


def unicode_range(script):
    spans = [f"U+{lo:X}-{hi:X}" for lo, hi in CJK_RANGES]
    if script == "cjk":
        return ", ".join(spans)
    edges = [0] + [x for lo, hi in CJK_RANGES for x in (lo, hi + 1)] + [0x10FFFF + 1]
    return ", ".join(f"U+{edges[i]:X}-{edges[i + 1] - 1:X}" for i in range(0, len(edges), 2) if edges[i] < edges[i + 1])


# (family, weight, file name in the Noto CJK release, local names to try first[, script])
# script limits a face to "cjk" or "latin" characters through unicode-range.
FACES = (
    # Body Song is SemiBold so the strokes are not too thin on screen, while Latin text in the
    # same family stays Regular (declared at 600 so it answers the body weight) and Bold.
    ("Reader Serif", 600, "NotoSerifCJKsc-SemiBold.otf",
     ("Source Han Serif SC SemiBold", "SourceHanSerifSC-SemiBold", "Noto Serif CJK SC SemiBold", "NotoSerifCJKsc-SemiBold"),
     "cjk"),
    ("Reader Serif", 600, "NotoSerifCJK-Regular.ttc",
     ("Source Han Serif SC", "Source Han Serif SC Regular", "SourceHanSerifSC-Regular",
      "Noto Serif CJK SC", "Noto Serif CJK SC Regular", "NotoSerifCJKsc-Regular"), "latin"),
    ("Reader Serif", 700, "NotoSerifCJK-Bold.ttc",
     ("Source Han Serif SC Bold", "SourceHanSerifSC-Bold", "Noto Serif CJK SC Bold", "NotoSerifCJKsc-Bold"), "latin"),
    ("Reader Hei", 400, "NotoSansCJK-Regular.ttc",
     ("Source Han Sans SC", "Source Han Sans SC Regular", "SourceHanSansSC-Regular",
      "Noto Sans CJK SC", "Noto Sans CJK SC Regular", "NotoSansCJKsc-Regular")),
    ("Reader Hei", 700, "NotoSansCJK-Bold.ttc",
     ("Source Han Sans SC Bold", "SourceHanSansSC-Bold", "Noto Sans CJK SC Bold", "NotoSansCJKsc-Bold")),
    # Emphasis Hei inside body text (.heiti) is Medium, matched to the SemiBold Song.
    ("Reader Hei Body", 500, "NotoSansCJKsc-Medium.otf",
     ("Source Han Sans SC Medium", "SourceHanSansSC-Medium", "Noto Sans CJK SC Medium", "NotoSansCJKsc-Medium")),
)
FONT_DIRS = ("/usr/share/fonts/opentype/noto", "/usr/share/fonts/noto-cjk", "/usr/share/fonts/google-noto-cjk",
             str(Path.home() / ".local/share/fonts"))

# Where reader.css sets text in Hei (headings, emphasis, labels, captions, quotes), plus code and
# the monospaced chapter numbers, whose Chinese falls back to Hei.
HEI_TAGS = {"h1", "h2", "h3", "h4", "h5", "h6", "blockquote", "th", "figcaption", "code", "pre"}
HEI_CLASSES = {"heiti", "figure-caption", "claim", "rule-box", "book-title", "chapter-number", "part-title", "books"}
SKIP_TAGS = {"script", "style", "svg", "math", "title"}
UI_CLASSES = {"book-sidebar", "page-nav"}  # set in the system UI font, not packaged
# Browsers trim adjacent full-width punctuation (text-spacing-trim) only after checking a set of
# punctuation glyphs in the font, so a subset must carry the whole blocks, used or not.
PUNCTUATION = "".join(chr(c) for start, end in ((0x2010, 0x2030), (0x3000, 0x3040), (0xFF00, 0xFF66))
                      for c in range(start, end))


class Collector(HTMLParser):
    """Sort the text of a page into what is drawn in Song and what is drawn in Hei."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.stack = []
        self.serif, self.hei, self.body_hei = set(), set(), set()

    def handle_starttag(self, tag, attrs):
        if tag in ("br", "img", "meta", "link", "input", "hr", "source", "wbr"):
            return
        classes = set((dict(attrs).get("class") or "").split())
        style = dict(attrs).get("style") or ""
        self.stack.append((tag, classes, "text-align:center" in style))

    def handle_endtag(self, tag):
        for i in range(len(self.stack) - 1, -1, -1):
            if self.stack[i][0] == tag:
                del self.stack[i:]
                return

    def handle_data(self, data):
        if not data.strip() or not any(t == "main" or "catalog" in c for t, c, _ in self.stack):
            return
        if any(t in SKIP_TAGS or c & (UI_CLASSES | {"math-semantic"}) for t, c, _ in self.stack):
            return
        # Song gets everything (the classes above over-approximate Hei, e.g. a whole theorem card);
        # Hei gets only what sits in a Hei context.
        self.serif.update(data)
        if any(t in HEI_TAGS or c & HEI_CLASSES or centered for t, c, centered in self.stack):
            self.hei.update(data)
        if any("heiti" in c for _, c, _ in self.stack):
            self.body_hei.update(data)


def css_content(css):
    """Characters that the stylesheet itself inserts (⊢, ≜, ←, …)."""
    return set("".join(re.findall(r'content:\s*(?:var\(--mark\)\s*)?"([^"]*)"', css))
               + "".join(re.findall(r'--mark:\s*"([^"]*)"', css)))


def find_font(name):
    dirs = [d for d in os.environ.get("TYPST_FONT_PATHS", "").split(os.pathsep) if d] + list(FONT_DIRS)
    for d in dirs:
        for path in Path(d).rglob(name):
            return path
    raise FileNotFoundError(f"{name} not found in {dirs}")


def subset(path, text, out):
    from fontTools import subset as ftsubset
    from fontTools.ttLib import TTCollection

    index = 0
    if path.suffix.lower() == ".ttc":
        collection = TTCollection(path)
        index = next(i for i, f in enumerate(collection.fonts) if f["name"].getDebugName(1).endswith(" SC"))
    options = ftsubset.Options()
    options.flavor = "woff2"
    options.font_number = index
    options.hinting = False
    # Keep every OpenType feature: browsers trim adjacent full-width punctuation with halt/chws.
    options.layout_features = ["*"]
    options.desubroutinize = True
    font = ftsubset.load_font(str(path), options)
    subsetter = ftsubset.Subsetter(options)
    subsetter.populate(text=text)
    subsetter.subset(font)
    ftsubset.save_font(font, str(out), options)


def build(site, stylesheet):
    """Write site/fonts/ and point every page at it. Returns {file: size} for the report."""
    serif, hei, body_hei = set(), set(), set()
    pages = sorted(site.rglob("*.html"))
    for page in pages:
        collector = Collector()
        collector.feed(page.read_text())
        serif |= collector.serif
        hei |= collector.hei
        body_hei |= collector.body_hei
    extra = css_content(stylesheet.read_text())
    texts = {"Reader Serif": serif, "Reader Hei": hei | extra, "Reader Hei Body": body_hei}

    fonts = site / "fonts"
    fonts.mkdir(exist_ok=True)
    for old in fonts.glob("*.woff2"):  # names carry a content hash; drop earlier builds
        old.unlink()
    rules, sizes = [], {}
    for family, weight, source, local_names, *script in FACES:
        script = script[0] if script else None
        chars = (texts[family] | set(PUNCTUATION)) - set("\n\t\r")
        if script:
            chars = {c for c in chars if is_cjk(c) == (script == "cjk")}
        text = "".join(sorted(chars))
        temp = fonts / "face.woff2"
        subset(find_font(source), text, temp)
        digest = hashlib.sha256(temp.read_bytes()).hexdigest()[:10]
        stem = source.split('-')[0].replace('CJK', '').lower()
        name = f"{stem}-{weight}{'-' + script if script else ''}-{digest}.woff2"
        temp.rename(fonts / name)
        sizes[name] = ((fonts / name).stat().st_size, len(text))
        sources = ", ".join([f'local("{n}")' for n in local_names] + [f'url("{name}") format("woff2")'])
        limit = f"unicode-range: {unicode_range(script)}; " if script else ""
        rules.append(f'@font-face {{ font-family: "{family}"; font-weight: {weight}; '
                     f'font-display: swap; {limit}src: {sources}; }}')

    css = "/* Generated by scripts/pages/webfonts.py */\n" + "\n".join(rules) + "\n"
    (fonts / "fonts.css").write_text(css)
    version = hashlib.sha256(css.encode()).hexdigest()[:10]
    for page in pages:
        text = page.read_text()
        if PLACEHOLDER in text:
            page.write_text(text.replace(PLACEHOLDER, version))
    return sizes
