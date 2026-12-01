"""Build the Chinese TAPL reader with shiroa. Run from the repository root."""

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

    # Keep one copy of each glyph even when the same symbol occurs in many equations.
    glyphs = {}
    def collect(match):
        glyphs[match[1]] = match[0]
        return ""
    text = re.sub(r'<symbol id="([^"]+)".*?</symbol>', collect, text, flags=re.S)
    defs = '<svg width="0" height="0" aria-hidden="true" style="position:absolute"><defs>'
    text = text.replace("</body>", defs + "".join(glyphs.values()) + "</defs></svg></body>")
    path.write_text(text)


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
        subprocess.run([args.shiroa, "build", str(project), "--mode", "static-html",
                        "--package-path", str(project / "packages"),
                        "--path-to-root", args.base_path.rstrip("/") + "/tapl-cn/",
                        "--dest-dir", str(output)], check=True)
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
    shutil.copy(TEMPLATE / "index.html", site / "index.html")


if __name__ == "__main__":
    main()
