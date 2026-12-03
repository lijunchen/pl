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

# (family, weight, file name in the Noto CJK release, local names to try first)
FACES = (
    ("Reader Serif", 400, "NotoSerifCJK-Regular.ttc",
     ("Source Han Serif SC", "Source Han Serif SC Regular", "SourceHanSerifSC-Regular",
      "Noto Serif CJK SC", "Noto Serif CJK SC Regular", "NotoSerifCJKsc-Regular")),
    ("Reader Hei", 400, "NotoSansCJK-Regular.ttc",
     ("Source Han Sans SC", "Source Han Sans SC Regular", "SourceHanSansSC-Regular",
      "Noto Sans CJK SC", "Noto Sans CJK SC Regular", "NotoSansCJKsc-Regular")),
    ("Reader Hei", 700, "NotoSansCJK-Bold.ttc",
     ("Source Han Sans SC Bold", "SourceHanSansSC-Bold", "Noto Sans CJK SC Bold", "NotoSansCJKsc-Bold")),
    # Hei inside body text (.heiti: emphasis and bold) is set one step lighter than the headings,
    # so it sits evenly with the Song text: DemiLight for emphasis, Medium for bold.
    ("Reader Hei Body", 350, "NotoSansCJKsc-DemiLight.otf",
     ("Source Han Sans SC Normal", "SourceHanSansSC-Normal", "Noto Sans CJK SC DemiLight", "NotoSansCJKsc-DemiLight")),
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
    for family, weight, source, local_names in FACES:
        text = "".join(sorted((texts[family] | set(PUNCTUATION)) - set("\n\t\r")))
        temp = fonts / "face.woff2"
        subset(find_font(source), text, temp)
        digest = hashlib.sha256(temp.read_bytes()).hexdigest()[:10]
        name = f"{source.split('-')[0].replace('CJK', '').lower()}-{weight}-{digest}.woff2"
        temp.rename(fonts / name)
        sizes[name] = ((fonts / name).stat().st_size, len(text))
        sources = ", ".join([f'local("{n}")' for n in local_names] + [f'url("{name}") format("woff2")'])
        rules.append(f'@font-face {{ font-family: "{family}"; font-weight: {weight}; '
                     f'font-display: swap; src: {sources}; }}')

    css = "/* Generated by scripts/pages/webfonts.py */\n" + "\n".join(rules) + "\n"
    (fonts / "fonts.css").write_text(css)
    version = hashlib.sha256(css.encode()).hexdigest()[:10]
    for page in pages:
        text = page.read_text()
        if PLACEHOLDER in text:
            page.write_text(text.replace(PLACEHOLDER, version))
    return sizes
