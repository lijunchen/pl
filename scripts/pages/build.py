"""Build the Chinese TAPL and MPRI readers with shiroa. Run from the repository root."""

import argparse
import html
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

SOURCE = Path("tapl-cn")
TEMPLATE = Path(__file__).resolve().parent
LABEL = r"<(tapl-[\w-]+)>"
CHAPTER = re.compile(r'^#include "([^"]+)"$', re.MULTILINE)


def chapter_name(path):
    return "book-index" if path.stem == "index" else path.stem


def format_rules(match):
    parts = re.split(r'\s+quad\s+\("([A-Za-z][\w-]*-[\w-]+)"\)', match[1])
    if len(parts) == 1 or parts[-1].strip():
        return match[0]
    rules = []
    for equation, name in zip(parts[::2], parts[1::2]):
        equation = re.sub(r"^\s*quad\s+", "", equation).strip()
        rules.append(f'rule([$ {equation} $], "{name}")')
    return "#rule-row(" + ", ".join(rules) + ")"


def prepare(project):
    main = (SOURCE / "tapl-cn.typ").read_text()
    chapters = {path: (SOURCE / path).read_text() for path in CHAPTER.findall(main)}
    owners = {
        label: chapter_name(Path(path))
        for path, body in chapters.items()
        for label in re.findall(r"(?<!\()" + LABEL, body)
    }
    shutil.copy(TEMPLATE / "style.typ", project)
    shutil.copytree(SOURCE / "content/figures", project / "figures")

    def page(name, title, body):
        header = '#import "style.typ": web, rule-row, rule\n'
        (project / f"{name}.typ").write_text(
            header + f"#show: web.with({json.dumps(title, ensure_ascii=False)})\n" + body
        )

    cover = main[main.index("#align(center)"):main.index("#outline")]
    page("cover", "扉页", cover.replace("#pagebreak()", ""))
    summary = ['#prefix-chapter("cover.typ")[扉页]']
    for line in main.splitlines():
        if line.startswith("= "):
            summary.append(line)
        include = CHAPTER.fullmatch(line)
        if not include:
            continue
        path = include[1]
        body = chapters[path]
        title = re.search(r"^= (.*?)(?: <[^>]+>)?$", body, re.MULTILINE)[1]
        name = chapter_name(Path(path))
        summary.append(f'- #chapter("{name}.typ")[{title}]')

        def link(match):
            label = match[1]
            target = owners[label]
            prefix = "" if target == name else f"{target}.html"
            return f'html.elem("a", attrs: (href: "{prefix}#{label}"))'

        body = re.sub(r"\blink\(" + LABEL + r"\)", link, body)
        body = re.sub(LABEL, r'#html.elem("span", attrs: (id: "\1"))[]', body)
        body = re.sub(r"^\$ (.+?) \$$", format_rules, body, flags=re.MULTILINE)
        body = body.replace('#import "figures/drawing.typ": fit', '#import "style.typ": web-figure as fit')
        page(name, title, body)

    (project / "book.typ").write_text(
        '#import "@preview/shiroa:0.4.0": *\n#show: book\n'
        '#book-meta(title: "类型与程序设计语言", language: "zh-CN", '
        'authors: ("Benjamin C. Pierce",), summary: [\n' + "\n".join(summary) + "\n])"
    )


def polish(path):
    text = path.read_text().replace('<html lang="en"', '<html lang="zh-CN"')
    text = text.replace("</head>", '<link rel="stylesheet" href="assets/reader.css"></head>')
    text = text.replace("On this page", "本章目录").replace("Skip to content", "跳至正文")
    nav, body = text.split("<main>", 1)
    nav = re.sub(r'<span id="tapl-[^"]+"></span>', "", nav)
    destinations = {}

    def heading_text(markup):
        # Shiroa omits math from the fragment names in the section outline.
        markup = re.sub(r"<(?:math|svg)\b.*?</(?:math|svg)>", "", markup, flags=re.S)
        return " ".join(html.unescape(re.sub("<[^>]+>", "", markup)).split())

    title = re.search(r"<h1>(.*?)</h1>", body, re.S)

    def heading(match):
        level, inner = match.groups()
        name = heading_text(inner)
        anchor = re.search(r'<span id="([^"]+)"></span>', inner)
        target = anchor[1] if anchor else f"section-{len(destinations) + 1}"
        destinations[name] = target
        inner = re.sub(r'<span id="[^"]+"></span>', "", inner)
        if level == "2" and title and name == heading_text(title[1]):
            return f'<span id="{target}"></span>'
        return f'<h{level} id="{target}">{inner}</h{level}>'

    body = re.sub(r"<h([2-6])>(.*?)</h\1>", heading, body, flags=re.S)
    nav = re.sub(r'href="#label-([^"]+)"',
                 lambda m: f'href="#{destinations[heading_text(m[1])]}"', nav)
    text = nav + "<main>" + body
    lines = text.splitlines()
    for i, line in enumerate(lines):
        if '<div style="text-align:center">图' not in line:
            continue
        lines[i] = line.replace('style="text-align:center"', 'class="figure-caption"')
        indent = len(line) - len(line.lstrip()) - 2
        for j in range(i - 1, -1, -1):
            if len(lines[j]) - len(lines[j].lstrip()) <= indent:
                if lines[j].strip() == "<div>":
                    lines[j] = lines[j].replace("<div>", '<div class="rule-figure">')
                break
    text = "\n".join(lines)

    path.write_text(deduplicate_glyphs(text))


def deduplicate_glyphs(text):
    # Keep one copy of each glyph even when the same symbol occurs in many equations.
    glyphs = {}
    def collect(match):
        glyphs[match[1]] = match[0]
        return ""
    text = re.sub(r'<symbol id="([^"]+)".*?</symbol>', collect, text, flags=re.S)
    defs = '<svg width="0" height="0" aria-hidden="true" style="position:absolute"><defs>'
    text = text.replace("</body>", defs + "".join(glyphs.values()) + "</defs></svg></body>")
    return text


def render_mpri(args, project, output):
    source = Path("mpri-cn")
    main = (source / "mpri-cn.typ").read_text()
    shutil.copytree(source / "content", project / "content")
    shutil.copy(source / "common.typ", project)
    lecture = (TEMPLATE / "mpri.typ").read_text()
    for path in CHAPTER.findall(main):
        name = Path(path).stem
        lecture += f'\n#html.elem("hr", attrs: ("data-chapter": "{name}"))\n#include "{path}"\n'
    (project / "lecture.typ").write_text(lecture)
    title = "程序设计语言的类型系统"
    (project / "book.typ").write_text(
        '#import "@preview/shiroa:0.4.0": *\n#show: book\n'
        f'#book-meta(title: "{title}", language: "zh-CN", authors: ("Didier Rémy",), summary: [\n'
        '#prefix-chapter("lecture.typ")[目录]\n])'
    )
    rendered = project / output.name
    build_book(args, project, rendered)
    write_mpri_pages((rendered / "lecture.html").read_text(), title, output)


def write_mpri_pages(text, title, output):
    head, body = text.split("<body>", 1)
    body = body.split("</body>", 1)[0]
    body, _, notes = body.partition('<section role="doc-endnotes">')
    parts = re.split(r'<hr data-chapter="([\w-]+)">', body)
    chapters = dict(zip(parts[1::2], parts[2::2]))
    # Return each native endnote to the chapter containing its reference.
    entries = dict(re.findall(r'<li id="([^"]+)">(.*?)</li>', notes, re.S))
    for name, content in chapters.items():
        refs = re.findall(r'role="doc-noteref"><a href="#([^"]+)">', content)
        if refs:
            local = "".join(f'<li id="{ref}">{entries.pop(ref)}</li>' for ref in refs)
            chapters[name] += f'<section role="doc-endnotes"><h2>注释</h2><ul>{local}</ul></section>'
    if entries:
        raise ValueError("MPRI endnotes without a chapter reference")
    owners = {anchor: name for name, content in chapters.items()
              for anchor in re.findall(r' id="([^"]+)"', content)}
    output.mkdir(parents=True, exist_ok=True)
    for css in ("reader.css", "mpri.css"):
        shutil.copy(TEMPLATE / css, output)
    head = head.replace("</head>", '<link rel="stylesheet" href="reader.css">'
                        '<link rel="stylesheet" href="mpri.css"></head>')

    def toc_label(heading):
        # Keep semantic math (including superscripts) in navigation labels.
        label = re.sub(r'<span class="math-ink".*?</svg>\s*</span>', "", heading, flags=re.S)
        return re.sub(r'</?(?:span|a)\b[^>]*>', "", label)

    labels = {name: toc_label(re.search(r"<h2[^>]*>(.*?)</h2>", content, re.S)[1])
              for name, content in chapters.items()}

    def chapter_items(current=None, sections=""):
        items = []
        for name, label in labels.items():
            active = ' aria-current="page"' if name == current else ""
            children = f"<ul>{sections}</ul>" if active and sections else ""
            items.append(f'<li><a href="{name}.html"{active}>{label}</a>{children}</li>')
        return "<ul>" + "".join(items) + "</ul>"

    def page(name, heading, nav, content, sections=""):
        markup = head.replace("</head>", f"<title>{heading}</title></head>")
        sidebar = ('<nav class="book-sidebar" aria-label="全书目录"><details open>'
                   '<summary>全书目录</summary>' + chapter_items(name, sections) + '</details></nav>')
        markup += (f'<body>{sidebar}<div class="reading-column"><nav class="page-nav">{nav}</nav>'
                   f'<main class="sl-markdown-content">{content}</main></div>'
                   '<script>const menu = document.querySelector(".book-sidebar details");'
                   'const desktop = matchMedia("(min-width: 60rem)");'
                   'function fitMenu() { menu.open = desktop.matches; }'
                   'fitMenu(); desktop.addEventListener("change", fitMenu);</script></body></html>')
        (output / f"{name}.html").write_text(deduplicate_glyphs(markup))

    catalog = '<a href="../">程序设计语言书目</a>'
    contents = '<a href="index.html">全书目录</a>'
    names = list(chapters)
    for i, (name, content) in enumerate(chapters.items()):
        # Keep SVG glyph references local. Only rewrite reader-facing links.
        def chapter_link(match):
            anchor = match[1]
            owner = owners[anchor]
            dest = "" if owner == name else owner + ".html"
            return f'<a href="{dest}#{anchor}"'

        content = re.sub(r'<a href="#([^"]+)"', chapter_link, content)
        sections = []

        def section_link(match):
            attrs, heading = match.groups()
            existing = re.search(r' id="([^"]+)"', attrs)
            anchor = existing[1] if existing else f"mpri-section-{len(sections) + 1}"
            sections.append(f'<li><a href="#{anchor}">{toc_label(heading)}</a></li>')
            if existing:
                return match[0]
            return f'<h3{attrs} id="{anchor}">{heading}</h3>'

        content = re.sub(r'<h3\b([^>]*)>(.*?)</h3>', section_link, content, flags=re.S)
        plain = re.sub("<[^>]+>", "", labels[name]).strip()
        nav = [catalog, contents]
        if i:
            nav.append(f'<a rel="prev" href="{names[i-1]}.html">上一章</a>')
        if i + 1 < len(names):
            nav.append(f'<a rel="next" href="{names[i+1]}.html">下一章</a>')
        page(name, plain + " · " + title, "".join(nav), content, "".join(sections))
    page("index", title, catalog, f"<h1>{title}</h1><p>Didier Rémy · MPRI 讲义</p>"
         + chapter_items())


def build_book(args, project, output):
    subprocess.run([args.shiroa, "build", str(project), "--mode", "static-html",
                    "--package-path", str(project / "packages"),
                    "--path-to-root", args.base_path.rstrip("/") + f"/{output.name}/",
                    "--dest-dir", str(output)], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--shiroa", default="shiroa")
    parser.add_argument("--base-path", default="")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    site = args.output.resolve()
    output = site / "tapl-cn"
    with tempfile.TemporaryDirectory() as temp:
        project = Path(temp)
        prepare(project)
        build_book(args, project, output)
    for path in output.glob("*.html"):
        polish(path)
        # Preserve existing chapter bookmarks when moving the reader below the catalog.
        if path.name != "index.html":
            target = f"tapl-cn/{path.name}"
            (site / path.name).write_text(
                '<!doctype html><html lang="zh-CN"><meta charset="utf-8">'
                '<title>章节已迁移</title>'
                f'<script>location.replace("{target}" + location.search + location.hash)</script>'
                f'<meta http-equiv="refresh" content="0;url={target}">'
                f'<a href="{target}">前往章节</a></html>'
            )
    (output / "assets").mkdir(exist_ok=True)
    shutil.copy(TEMPLATE / "reader.css", output / "assets")
    with tempfile.TemporaryDirectory() as temp:
        project = Path(temp)
        render_mpri(args, project, site / "mpri-cn")
    shutil.copy(TEMPLATE / "index.html", site / "index.html")


if __name__ == "__main__":
    main()
