"""Build the matklad reader: the original site's markup and stylesheet around the translated essays.

matklad-cn/common.typ emits the elements and classes that matklad.github.io uses, so the pages can
load that site's main.css unchanged (scripts/pages/matklad/css); chinese.css adds the Chinese fonts.
"""

from concurrent.futures import ThreadPoolExecutor
import html
import json
from pathlib import Path
import re
import shutil

ASSETS = Path(__file__).resolve().parent / "matklad"
TITLE = "matklad 文集"
# Pages of the original site that are not posts, and pages of the translation.
PAGES = ("about", "links-page", "style", "preface", "terms")

# “ ” … — are left to the Chinese fonts, which set them full-width.
FONTS = "".join(
    f"@font-face {{ font-family: '{family}'; src: url('css/{file}.woff2') format('woff2'); "
    f"font-weight: {weight}; font-style: {style}; "
    + ("" if "Mono" in family else "unicode-range: U+0-2013, U+2015-201B, U+201E-2025, U+2027-FFFF; ") + "}\n"
    for family, file, weight, style in (
        ("Open Sans", "OpenSans-300-Normal", 300, "normal"),
        ("JetBrains Mono", "JetBrainsMono-400-Normal", 400, "normal"),
        ("JetBrains Mono", "JetBrainsMono-700-Normal", 700, "normal"),
        ("EB Garamond", "EBGaramond-400-Normal", 400, "normal"),
        ("EB Garamond", "EBGaramond-400-Italic", 400, "italic"),
        ("EB Garamond", "EBGaramond-700-Normal", 700, "normal"),
        ("EB Garamond", "EBGaramond-700-Italic", 700, "italic"),
    ))


def icon(name):
    return f'<svg width="1rem" height="1rem"><use href="icons.svg#{name}"/></svg>'


def base(title, content, source="https://matklad.github.io/"):
    return f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<link rel="icon" href="favicon.svg" type="image/svg+xml">
<style>
{FONTS}</style>
<link rel="stylesheet" href="css/main.css">
<link rel="stylesheet" href="css/chinese.css">
<script type="module" src="js/reader.js"></script>
</head>
<body>
<header>
<nav>
<a class="title" href="index.html">matklad</a>
<a href="about.html">关于</a>
<a href="links-page.html">链接</a>
<a href="preface.html">译者说明</a>
<a href="terms.html">术语表</a>
<a href="../index.html">书目</a>
</nav>
</header>
<main>
{content}
</main>
<footer>
<p>
<a href="{source}" hreflang="en">英文原文</a>
<a href="https://matklad.github.io/feed.xml">{icon("rss")}订阅原站</a>
<a href="index.html">全部文章</a>
<a href="https://github.com/matklad">{icon("github")}matklad</a>
</p>
</footer>
</body>
</html>
"""


def sections(body, ids):
    """Wrap each heading and what follows it in <section id>, as the original does.

    The ids are the original page's own anchors (ids[0] is the title's).
    """
    out, stack, count = [], [], 0
    for part in re.split(r"(<h[2-6][^>]*>.*?</h[2-6]>)", body, flags=re.S):
        heading = re.fullmatch(r"<h([2-6])[^>]*>(.*)</h\1>", part, re.S)
        if not heading:
            out.append(part)
            continue
        level = int(heading[1])
        count += 1
        name = ids[count] if count < len(ids) else f"section-{count}"
        while stack and stack[-1] >= level:
            out.append("</section>")
            stack.pop()
        stack.append(level)
        out.append(f'<section id="{html.escape(name)}">'
                   f'<h{level}><a href="#{html.escape(name)}">{heading[2]}</a></h{level}>')
    if ids and count + 1 != len(ids):
        raise ValueError(f"{ids[0]}: {count} headings, but the original has {len(ids) - 1}")
    return "".join(out) + "</section>" * len(stack)


def build(project, output, compile_chapter):
    source = Path("matklad-cn")
    main = (source / "matklad-cn.typ").read_text()
    targets = json.loads((source / "matklad-targets.json").read_text())
    shutil.copytree(source / "content", project / "content")
    for name in ("common.typ", "matklad-targets.json"):
        shutil.copy(source / name, project)
    names = [Path(path).stem for path in re.findall(r'^#include "([^"]+)"$', main, re.M)]
    names.remove("cover")

    def render(name):
        entry = project / f"{name}.typ"
        entry.write_text(f'#import "common.typ": web\n#show: web\n#include "content/{name}.typ"\n')
        return compile_chapter(entry)[1]

    # Each page is its own Typst process; a few at a time keep the build to well under a minute.
    with ThreadPoolExecutor(4) as pool:
        bodies = dict(zip(names, pool.map(render, names)))

    output.mkdir(parents=True, exist_ok=True)
    shutil.copytree(ASSETS / "css", output / "css", dirs_exist_ok=True)
    shutil.copytree(ASSETS / "js", output / "js", dirs_exist_ok=True)
    shutil.copytree(source / "content/figures", output / "figures", dirs_exist_ok=True)
    for asset in ("icons.svg", "favicon.svg"):
        shutil.copy(ASSETS / asset, output)

    posts = []
    for name, body in bodies.items():
        title = re.search(r"<h1[^>]*>(.*?)</h1>", body, re.S)
        note = re.search(r'<div class="source">(.*?)</div>', body, re.S)
        body = body.replace(title[0], "", 1)
        if note:
            body = body.replace(note[0], "", 1)
        original = re.search(r'href="([^"]+)"', note[1])[1] if note else "https://matklad.github.io/"
        body = re.sub(r'<span class="icon" data-icon="(\w+)"></span>',
                      r'<svg class="icon"><use href="icons.svg#\1"/></svg>', body)
        body, *notes = body.split('<section role="doc-endnotes">')
        # Links within a page use the Typst label <matklad-page-n>; n counts the headings.
        ids = targets.get(name) or []
        body = sections(body, ids)
        body = re.sub(rf'href="#matklad-{re.escape(name)}-(\d+)"', lambda m: f'href="#{html.escape(ids[int(m[1])])}"', body)
        if notes:
            body += '<section role="doc-endnotes">' + notes[0]

        header = f"<h1>{title[1]}</h1>"
        day = re.search(r"(\d{4}) 年 (\d+) 月 (\d+) 日发布", note[1]) if note else None
        if day:
            time = (f'<time class="meta" datetime="{day[1]}-{int(day[2]):02}-{int(day[3]):02}">'
                    f"{day[1]} 年 {day[2]} 月 {day[3]} 日</time>")
            posts.append((name, title[1], time))
            header += "\n" + time
        elif name not in PAGES:
            raise ValueError(f"{name}: no publication date")
        if name == "about":
            # As on the original page: no title, and the portrait floats beside the text.
            content = re.sub(r"<figure><img ([^>]*)></figure>", r'<img class="about-ava" width="128" \1>', body)
        elif name == "links-page":
            content = body
        elif name == "terms":
            content = f'<header>{header}</header><div class="glossary">{body}</div>'
        else:
            content = f"<article><header>{header}</header>{body}</article>"
        plain = html.unescape(re.sub(r"<[^>]+>", "", title[1]))
        (output / f"{name}.html").write_text(base(plain if day else f"{plain} · {TITLE}", content, original))

    items = "\n".join(f'<li>{time}<h2><a href="{name}.html">{title}</a></h2></li>'
                      for name, title, time in reversed(posts))
    (output / "index.html").write_text(base(TITLE, f'<ul class="post-list">\n{items}\n</ul>'))

    # Every local link must lead to a page and, if it names one, to a section on it.
    pages = {path.name: path.read_text() for path in output.glob("*.html")}
    anchors = {name: set(re.findall(r'\bid="([^"]+)"', text)) for name, text in pages.items()}
    broken = []
    for name, text in pages.items():
        for href in re.findall(r'<a [^>]*?href="([^"]+)"', text):
            page, _, fragment = html.unescape(href).partition("#")
            if ":" in page or page.startswith("../"):
                continue
            page = page or name
            if page not in pages or (fragment and html.escape(fragment) not in anchors[page]):
                broken.append(f"{name}: {href}")
    if broken:
        raise ValueError("Broken links in matklad-cn:\n" + "\n".join(broken))
