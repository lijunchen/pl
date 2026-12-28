"""Build the Chinese TAPL, ATAPL, MPRI, MPRI exams, CwC, Oleg, EaC, SSA, GC and matklad readers with Typst and Python. Run from the repository root."""

import argparse
import hashlib
import html
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

import matklad_site
import oleg_targets

SOURCE = Path("tapl-cn")
TEMPLATE = Path(__file__).resolve().parent
CHAPTER = re.compile(r'^#include "([^"]+)"$', re.MULTILINE)


def chapter_name(path):
    return "book-index" if path.stem == "index" else path.stem


def format_rules(match):
    parts = re.split(r'\s+quad\s+\("([A-Za-z][\w-]*-[\w-]+)"\)', match[1])
    if len(parts) == 1 or parts[-1].strip():
        return match[0]
    rules = []
    for equation, name in zip(parts[::2], parts[1::2]):
        equation = re.sub(r"^\s*(?:quad|wide)\s+", "", equation).strip()
        rules.append(f'rule([$ {equation} $], "{name}")')
    return "#rule-row(" + ", ".join(rules) + ")"


def prepare(project, source=SOURCE):
    # ATAPL shares TAPL's layout: one Typst file per chapter, labels prefixed with the book's name.
    prefix = source.name.removesuffix("-cn")
    LABEL = rf"<({prefix}-[\w-]+)>"
    main = (source / f"{source.name}.typ").read_text()
    chapters = {path: (source / path).read_text() for path in CHAPTER.findall(main)}
    owners = {
        label: chapter_name(Path(path))
        for path, body in chapters.items()
        for label in re.findall(r"(?<!\()" + LABEL, body)
    }
    shutil.copy(TEMPLATE / "style.typ", project)
    shutil.copy(SOURCE / "heiti.typ", project)
    shutil.copytree(source / "content/figures", project / "figures")
    if not (project / "figures/drawing.typ").exists():
        shutil.copy(SOURCE / "content/figures/drawing.typ", project / "figures")

    def page(name, body):
        header = '#import "style.typ": web, rule-row, rule\n#import "heiti.typ": heiti-font\n'
        (project / f"{name}.typ").write_text(
            header + "#show: web\n" + body
        )

    cover = main[main.index("#align(center)"):main.index("#outline")]
    page("cover", cover.replace("#pagebreak()", ""))
    groups = {"cover": ""}
    group = ""
    for line in main.splitlines():
        if line.startswith("= "):
            group = line[2:]
        include = CHAPTER.fullmatch(line)
        if not include:
            continue
        path = include[1]
        body = chapters[path]
        name = chapter_name(Path(path))
        groups[name] = group

        def link(match):
            label = match[1]
            target = owners[label]
            prefix = "" if target == name else f"{target}.html"
            return f'html.elem("a", attrs: (href: "{prefix}#{label}"))'

        body = re.sub(r"\blink\(" + LABEL + r"\)", link, body)
        body = re.sub(LABEL, r'#html.elem("span", attrs: (id: "\1"))[]', body)
        body = re.sub(r"^\$ (.+?) \$$", format_rules, body, flags=re.MULTILINE)
        body = body.replace('#import "figures/drawing.typ": fit', '#import "style.typ": web-figure as fit')
        if name == "book-index":
            # #h(1em) indents a sub-entry in the PDF; HTML drops it, so mark the entry instead.
            body = re.sub(r"^#h\(1em\)", '#html.elem("span", attrs: (class: "idx-sub"))[]', body, flags=re.M)
        page(name, body)

    return groups


# Typst's highlighter writes inline colors from its light theme; give them classes the theme can
# recolor for dark mode.
HIGHLIGHT = {"d73948": "kw", "4b69c6": "fn", "198810": "str", "b60157": "num", "8b41b1": "ty", "74747c": "com"}


def highlight_classes(text):
    return re.sub(r'<span style="color: #([0-9a-f]{6})">',
                  lambda m: f'<span class="hl-{HIGHLIGHT[m[1]]}">' if m[1] in HIGHLIGHT else m[0], text)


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


def web_fonts(project):
    # The PDFs use SimSun and SimHei, which the Pages runner lacks; the page itself is set in the
    # system sans, so formulas and figures rendered by Typst use Noto Sans CJK SC to match it.
    for path in project.rglob("*.typ"):
        text = path.read_text()
        if '"SimSun"' in text or '"SimHei"' in text:
            path.write_text(text.replace('"SimSun"', '"Noto Sans CJK SC"').replace('"SimHei"', '"Noto Sans CJK SC"'))


def compile_chapter(entry, inputs=()):
    web_fonts(entry.parent)
    command = ["typst", "compile", "--features", "html", "--format", "html"]
    for value in inputs:
        command.extend(["--input", value])
    result = subprocess.run([*command, entry, "-"], capture_output=True, text=True)
    if result.returncode:
        raise RuntimeError(f"{entry.name}: {result.stderr}")
    head, body = result.stdout.split("<body>", 1)
    return head, body.split("</body>", 1)[0]


def build_tapl(project, output):
    groups = prepare(project)
    chapters = {}
    for name in groups:
        head, body = compile_chapter(project / f"{name}.typ")
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h3>注释</h3>')
    render_reader(head, chapters, "类型与程序设计语言", "Benjamin C. Pierce 著 · 中文译稿",
                  output, groups=groups, premise="Types and Programming Languages", tag="TAPL")
    return groups.keys()


def build_atapl(project, output):
    groups = prepare(project, Path("atapl-cn"))
    # The introduction to Part II has only a centered title in the PDF; the reader lists each page by its heading.
    part = project / "part2.typ"
    part.write_text(re.sub(r'#align\(center, text\([^)]*\)\[(.+?)\]\)\n#v\(1em\)',
                           r"= 第二部分导言：\1", part.read_text(), count=1))
    chapters = {}
    for name in groups:
        head, body = compile_chapter(project / f"{name}.typ")
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h3>注释</h3>')
    render_reader(head, chapters, "类型与程序设计语言高级专题", "Benjamin C. Pierce 主编 · 中文译稿",
                  output, groups=groups, premise="Advanced Topics in Types and Programming Languages", tag="ATAPL")


def build_mpri(project, output):
    source = Path("mpri-cn")
    paths = CHAPTER.findall((source / "mpri-cn.typ").read_text())
    chapters = {}
    targets = {}
    counts = {}
    rules = (TEMPLATE / "mpri.typ").read_text()
    shutil.copytree(source / "content", project / "content")
    shutil.copy(source / "common.typ", project)
    entry = project / "chapter.typ"
    for i, path in enumerate(paths, 1):
        name = Path(path).stem
        entry.write_text(f'{rules}\n#include "{path}"\n#chapter-index()')
        head, body = compile_chapter(entry, ["mpri-chapters=true", f"chapter={i}",
                                           f"counts={json.dumps(counts)}"])
        index = re.search(r'<aside data-mpri-counts="([^"]+)">(.*?)</aside>', body, re.S)
        if index is None:
            raise ValueError(f"Typst did not export an index for {name}")
        counts = json.loads(html.unescape(index[1]))
        for key, number, prefix, anchor in re.findall(
            r'<span data-id="([^"]+)" data-number(?:="([^"]*)")? data-prefix="([^"]*)"><a href="#([^"]+)">', index[2]
        ):
            if key in targets:
                raise ValueError(f"Duplicate MPRI label {key}")
            targets[key] = (f"{name}.html#{anchor}", number, prefix)
        content = body[:index.start()] + body[index.end():]
        chapters[name] = content.replace('<section role="doc-endnotes">',
                                         '<section role="doc-endnotes"><h2>注释</h2>')

    def resolve(match):
        key, mode, text = match.groups()
        if mode == "optional" and key not in targets:
            return ""
        url, number, prefix = targets[key]
        if mode in ("number", "ref"):
            if not number:
                raise ValueError(f"Missing number for {key}")
            text = number if mode == "number" else prefix + "&nbsp;" + number
        return f'<a href="{url}">{text}</a>'

    for name, body in chapters.items():
        chapters[name] = re.sub(r'<a data-mpri-target="([^"]+)" data-mpri-mode="([^"]+)">(.*?)</a>',
                                resolve, body, flags=re.S)
    render_reader(head, chapters, "程序设计语言的类型系统", "Didier Rémy · MPRI 讲义", output,
                  premise="Type systems for programming languages", tag="MPRI")


CWC_ENTRY = """#import "style.typ": web
#show: web
#set raw(theme: none)
// Grids (closure records, aligned CPS fragments) have no HTML form; draw each as a picture.
#show grid: it => context {
  if target() != "html" { return it }
  html.elem("div", attrs: (class: "tapl-figure"), html.frame(it))
}
"""
# CwC and the Oleg essays keep syntax highlighting for their SML, OCaml and Haskell listings.
CODE_ENTRY = CWC_ENTRY.replace("#set raw(theme: none)\n", "")
# EaC uses Typst grids for multi-panel figures and side-by-side comparisons; render them as
# responsive CSS grids rather than unbounded SVG frames (where fr tracks collapse to 0pt).
EAC_ENTRY = """#import "style.typ": web
#show: web
#set raw(theme: none)
#show grid: it => context {
  if target() != "html" { return it }
  let cols = if type(it.columns) == int { (auto,) * it.columns } else if type(it.columns) == array { it.columns } else { (it.columns,) }
  let all-auto = cols.all(c => c == auto)
  let tpl = cols.map(c => {
    if c == auto { "auto" }
    else if type(c) == fraction { "minmax(0, " + str(c / 1fr) + "fr)" }
    else { "minmax(0, 1fr)" }
  }).join(" ")
  let styles = ("--grid-cols:" + tpl,)
  if all-auto { styles.push("justify-content:center") }
  let al = if type(it.align) == alignment { it.align } else { auto }
  if al != auto {
    if al.y == horizon { styles.push("align-items:center") }
    else if al.y == bottom { styles.push("align-items:end") }
  }
  html.elem("div", attrs: (class: "eac-panels", style: styles.join(";")), {
    for cell in it.children {
      if cell.func() == grid.cell { html.elem("div", attrs: (class: "eac-panel"), cell.body) }
    }
  })
}
"""

SSA_ENTRY = EAC_ENTRY + """#let is-ssa-label(value) = type(value) == label and str(value).starts-with("ssa-")
#let anchor(it) = {
  if target() == "html" and it.has("label") and is-ssa-label(it.label) {
    html.elem("div", attrs: (id: str(it.label)), it)
  } else { it }
}
#show heading: it => context anchor(it)
#show figure: it => context anchor(it)
#show block: it => context anchor(it)
#show par: it => context anchor(it)
#show link: it => context {
  if target() == "html" and is-ssa-label(it.dest) {
    html.elem("a", attrs: (href: "#" + str(it.dest)), it.body)
  } else { it }
}
// Preserve the rows and indentation of the book's code displays in HTML.
#let em-size(length) = str(length.to-absolute() / text.size) + "em"
#show stack: it => context {
  if target() != "html" { return it }
  html.elem("div", attrs: (style: "display:grid;row-gap:" + em-size(it.spacing)), {
    for child in it.children { html.elem("div", child) }
  })
}
#show pad: it => context {
  if target() != "html" { return it }
  let css-length(value) = if value.ratio == 0% { em-size(value.length) } else {
    "calc(" + str(value.ratio) + " + " + em-size(value.length) + ")"
  }
  let style = "padding-inline:" + css-length(it.left) + " " + css-length(it.right)
  html.elem("div", attrs: (style: style), it.body)
}
#show h: it => context {
  if target() != "html" { return it }
  let amount = if type(it.amount) == fraction { 1em } else { it.amount }
  let property = if amount.to-absolute() < 0pt { "margin-inline-start:" } else { "width:" }
  html.elem("span", attrs: (style: "display:inline-block;" + property + em-size(amount)))[]
}
#show line: it => context {
  if target() == "html" { html.elem("hr", attrs: (style: "margin-block:.2em")) } else { it }
}
"""


def build_cwc(project, output):
    source = Path("cwc-cn")
    main = (source / "cwc-cn.typ").read_text()
    shutil.copytree(source / "content", project / "content")
    shutil.copy(source / "common.typ", project)
    shutil.copy(TEMPLATE / "style.typ", project)
    shutil.copy(SOURCE / "heiti.typ", project)
    (project / "figures").mkdir()
    shutil.copy(SOURCE / "content/figures/drawing.typ", project / "figures")

    # The front matter holds the title page, the outline and the acknowledgments. The reader
    # builds its own contents, so keep the title page and the acknowledgments as two pages.
    front = (source / "content/00-front-matter.typ").read_text()
    cover = front[:front.index("#pagebreak()\n#text(size: 0.9em)[目录列出")]
    cover = re.sub(r"#pagebreak\(\)|#v\(1fr\)", "", cover)
    thanks = front[front.index("#heading(level: 1, numbering: none)[致谢]"):]
    (project / "content/cover.typ").write_text('#import "../common.typ": *\n' + cover)
    (project / "content/thanks.typ").write_text('#import "../common.typ": *\n' + thanks)

    paths = ["content/cover.typ", "content/thanks.typ"] + [
        path for path in CHAPTER.findall(main) if not path.endswith("00-front-matter.typ")]
    chapters = {}
    for path in paths:
        name = Path(path).stem
        name = {"index": "book-index"}.get(name, name)
        entry = project / f"{name}.typ"
        entry.write_text(f'{CODE_ENTRY}#include "{path}"\n')
        head, body = compile_chapter(entry)
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h2>注释</h2>')
    render_reader(head, chapters, "用 continuation 编译", "Andrew W. Appel 著 · 中文译稿", output,
                  premise="Compiling with Continuations", tag="CwC")


def build_eac(project, output):
    source = Path("eac-cn")
    main = (source / "eac-cn.typ").read_text()
    shutil.copytree(source / "content", project / "content")
    shutil.copy(source / "common.typ", project)
    shutil.copy(TEMPLATE / "style.typ", project)
    shutil.copy(SOURCE / "heiti.typ", project)
    (project / "figures").mkdir()
    shutil.copy(SOURCE / "content/figures/drawing.typ", project / "figures")

    # Split front matter into separate reader pages (skipping the PDF-only #outline).
    front = (source / "content/00-front-matter.typ").read_text()
    idx_outline = front.index("#pagebreak()\n#text(size: 0.9em)[目录列出")
    idx_authors = front.index("#heading(level: 1, numbering: none)[关于作者]")
    idx_cover_about = front.index("#heading(level: 1, numbering: none)[关于封面]")
    idx_preface = front.index("#heading(level: 1, numbering: none)[前言]")
    cover = re.sub(r"#pagebreak\(\)|#v\(1fr\)", "", front[:idx_outline])
    (project / "content/cover.typ").write_text('#import "../common.typ": *\n' + cover)
    (project / "content/about-authors.typ").write_text('#import "../common.typ": *\n' + front[idx_authors:idx_cover_about])
    (project / "content/about-cover.typ").write_text('#import "../common.typ": *\n' + front[idx_cover_about:idx_preface])
    (project / "content/preface.typ").write_text('#import "../common.typ": *\n' + front[idx_preface:])

    paths = [
        "content/cover.typ",
        "content/about-authors.typ",
        "content/about-cover.typ",
        "content/preface.typ",
    ] + [path for path in CHAPTER.findall(main) if not path.endswith("00-front-matter.typ")]
    chapters = {}
    for path in paths:
        name = Path(path).stem
        name = {"index": "book-index"}.get(name, name)
        entry = project / f"{name}.typ"
        entry.write_text(f'{EAC_ENTRY}#include "{path}"\n')
        head, body = compile_chapter(entry)
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h2>注释</h2>')
    render_reader(head, chapters, "编译器设计", "Keith D. Cooper、Linda Torczon 著 · 第 3 版中文译稿", output,
                  premise="Engineering a Compiler", tag="EaC")


def build_oleg(project, output):
    source = Path("oleg-cn")
    main = (source / "oleg-cn.typ").read_text()
    shutil.copytree(source / "content", project / "content")
    shutil.copy(source / "common.typ", project)
    shutil.copy(oleg_targets.write(source), project)
    shutil.copy(TEMPLATE / "style.typ", project)
    shutil.copy(SOURCE / "heiti.typ", project)
    (project / "figures").mkdir()
    shutil.copy(SOURCE / "content/figures/drawing.typ", project / "figures")
    # The title page uses #v(1fr) for spacing, which HTML has no use for.
    cover = (project / "content/cover.typ").read_text()
    (project / "content/cover.typ").write_text(cover.replace("#v(1fr)", ""))

    chapters = {}
    for path in CHAPTER.findall(main):
        name = Path(path).stem
        entry = project / f"{name}.typ"
        # Links to translated okmij.org pages go to the translation's page.
        entry.write_text(f'{CODE_ENTRY}#import "common.typ": okmij-links\n#show link: okmij-links\n#include "{path}"\n')
        head, body = compile_chapter(entry)
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h2>注释</h2>')
    titles = render_reader(head, chapters, "Oleg 文集", "Oleg Kiselyov 著 · 中文译稿", output,
                           premise="Selected essays from okmij.org", tag="Oleg", contents_name="contents")
    render_oleg_index(source, titles, output)


# Some shortcuts go through an intermediate index or point inside an essay.
# Match the reader heading rather than hard-coding a section number.
OLEG_SECTIONS = {
    "Computation/monads.html#LogicT": ("logict", "LogicT：带公平操作和剪枝的回溯单子变换器"),
    "Computation/monads.html#lazy-sharing-nondet": ("logict", "纯函数式的惰性非确定性程序设计"),
    "Haskell/types.html#HList": ("dependent-types", "强类型的异质汇集"),
    "Haskell/misc.html#perfect-shuffle": ("perfect-shuffle", ""),
    "continuations/PPYield/index.html#randoms": ("simple-generators", "随机数据流：惰性求值的一个陷阱"),
    "Streams.html#sdr-bench": ("streams", "软件定义无线电的完全流融合"),
    "continuations/undelimited.html#iter-recur": ("undelimited", "由迭代得到递归"),
    "Haskell/polyvariadic.html#fast-forth": ("polyvariadic", "终于有了真正能用的后缀语言嵌入"),
    "Denotational.html#exteff": ("denotational", "不只靠等式：用可扩展效应推理"),
    "continuations/index.html#tutorial": ("continuations", "用 shift 和 reset 编程入门"),
    "Scheme/xml.html#XML-parser": ("xml", "函数式 XML 解析框架"),
    "Computation/index.html#collaborative-PL": ("computation", "把程序设计看作协作指称"),
    "meta-programming/tutorial/genc.html#gen-c": ("generating-c", "生成 C 代码"),
    "meta-programming/tutorial/genc.html#tf": ("generating-c", "以 tagless-final 风格在 OCaml 中嵌入 C 的一个子集"),
    "Prolog/index.html#pure-arithm": ("prolog", "纯的、声明式的、构造性的全模式算术关系"),
    "kakuritu/logic-programming.html#vs-prolog": ("logic-programming", "重新思考 Prolog"),
    "NumMath.html#fast-atan": ("num-math", "快速且可向量化的 atan"),
}


def render_oleg_index(source, titles, output):
    # Only the source note identifies a translation. References elsewhere in
    # the article do not imply that their targets have been translated.
    targets = {}
    for path in sorted((source / "content").glob("*.typ")):
        note = re.search(r'^#note\[原文：#link\("https://okmij.org/ftp/([^"]+)"', path.read_text(), re.M)
        if note:
            key = note[1].removesuffix("index.html")
            if key not in targets or path.stem in titles:
                targets[key] = (path.stem, "")
    targets.update(OLEG_SECTIONS)

    # The template preserves every original URL, including repeated links with
    # different names. Count each URL once, keeping section fragments distinct.
    template = (TEMPLATE / "oleg.html").read_text()
    header, body = template.split("<main>")
    body, footer = body.split("</main>")
    link = re.compile(r'<a href="(https://okmij.org/ftp/[^"]+)">([^<]+)</a>')
    labels = {}
    for url, label in link.findall(body):
        labels.setdefault(url, []).append(label)

    anchors = {}
    groups = {"待译": [], "已有译稿，尚未收录": [], "已有对应译文": []}
    for url, names in labels.items():
        key = url.removeprefix("https://okmij.org/ftp/")
        name, heading = targets.get(key, (None, None))
        label = " / ".join(dict.fromkeys(names))
        entry = f'<a href="{url}" hreflang="en">{label}</a>'
        if name in titles:
            local = f"{name}.html"
            if heading:
                page = (output / local).read_text()
                section = re.search(r'<h3 id="([^"]+)">' + re.escape(heading) + '</h3>', page)
                if not section:
                    raise ValueError(f"Missing section in {local}: {heading}")
                local += "#" + section[1]
            status = "已有对应译文"
            title = heading or titles[name]
            title = html.escape(html.unescape(re.sub("<[^>]+>", "", title)))
            anchors[url] = f'<a href="{local}" data-original="{url}" title="{title}">'
            entry += f' · <a href="{local}">译文</a>'
        else:
            draft = name and (source / "content" / f"{name}.typ").is_file()
            status = "已有译稿，尚未收录" if draft else "待译"
            anchors[url] = f'<a href="{url}" hreflang="en" title="{status}，查看英文原文">'
        groups[status].append(f"<li>{entry}</li>")

    body = link.sub(lambda m: anchors[m[1]] + m[2] + "</a>", body)
    (output / "index.html").write_text(header + "<main>" + body + "</main>" + footer)

    sections = []
    for status, entries in groups.items():
        if entries:
            sections.extend([f"<h2>{status}（{len(entries)}）</h2>", "<ol>", *entries, "</ol>"])
    report = (TEMPLATE / "oleg-translations.html").read_text()
    report = report.replace("<!-- count -->", str(len(labels)))
    (output / "translations.html").write_text(report.replace("<!-- sections -->", "\n".join(sections)))


# Glossary terms short enough to look like everyday words but always technical in the GC book.
SHORT_TERMS = set("翻转 复活 晋升 颠簸 句柄 闭包 钉住 置灰 波面 余量 预取 拾取 迁移 纪元 活锁 小堆 灰包 桶队 终结".split())
# Longer ones too general to link, or usually an ordinary phrase.
PLAIN_TERMS = set("处理器 寄存器 调度器 虚拟机 安全性 直接回收 间接回收 主要回收 计算单元 任意整理 原子的加".split())
# A term is not a term when it is the head or tail of another word: 对象表|示, 更|新空间.
TERM_TAIL = {"对象表": "示明达", "工作组": "织", "对象片": "段", "标记位": "于图置", "大小类": "似", "缓存行": "为", "栈分配": "器",
             "预取": "出", "迁移": "率", "半空间复制": "到"}
TERM_HEAD = {"新空间": "更重／", "指针字段": "非", "托管代码": "非", "多线程": "更许", "小堆": "最缩", "对象表": "首", "终结": "未"}


def link_glossary(chapters):
    """Link the first mention of each glossary term in a chapter to its entry, with the definition as the tooltip."""
    entries = {}
    redirects = {}
    count = 0

    def entry(match):
        nonlocal count
        count += 1
        anchor = f"gc-gloss-{count}"
        names = html.unescape(re.sub("<[^>]+>", "", match[1]))
        text = re.sub(r"[ \n]+", " ", html.unescape(re.sub("<[^>]+>", "", match[2])))
        english, definition = (part.strip() for part in text.split("　", 1))
        only = re.fullmatch("见“([^”]+)”。", definition)
        for name in re.split("[、；]", names):
            name = name.removesuffix("的").strip()
            if only:
                redirects[name] = only[1]
            else:
                entries.setdefault(name, (anchor, names, english + definition))
        return f'<p id="{anchor}"><strong>{match[1]}</strong>{match[2]}</p>'

    chapters["glossary"] = re.sub(r"<p><strong>(.*?)</strong>(（.*?|　.*?)</p>", entry, chapters["glossary"], flags=re.S)
    for name, target in redirects.items():
        if target.removesuffix("的") in entries:
            entries.setdefault(name, entries[target.removesuffix("的")])
    names = [name for name in entries if re.search("[一-鿿]", name) and name not in PLAIN_TERMS
             and (len(name) > 2 or name in SHORT_TERMS) and not re.search("[（）]", name)]
    names.sort(key=len, reverse=True)

    def pattern(name):
        head, tail = TERM_HEAD.get(name), TERM_TAIL.get(name)
        return (f"(?<![{head}])" if head else "") + re.escape(name) + (f"(?![{tail}])" if tail else "")

    # “并发回收器” is linked as a whole to “并发回收”.
    term = re.compile("(" + "|".join(map(pattern, names)) + ")(?:(?<=回收)器)?")
    skip = {"a", "code", "figure", "svg", "math", "table", "section", "h1", "h2", "h3", "h4", "h5", "sup"}
    for chapter, body in chapters.items():
        if not re.fullmatch(r"ch\d+", chapter):
            continue
        seen = set()

        def mark(match):
            anchor, title, definition = entries[match[1]]
            if anchor in seen:
                return match[0]
            seen.add(anchor)
            return (f'<a class="gc-term" href="#{anchor}" data-term="{html.escape(title)}" '
                    f'title="{html.escape(definition)}">{match[0]}</a>')

        out = []
        depth = paragraph = 0
        cut = False  # A page mark can fall inside a term: 顺序|存储缓冲区.
        for piece in re.split(r"(<[^>]+>)", body):
            tag = re.match(r"<(/?)([a-z0-9]+)", piece)
            if tag:
                cut = cut or 'class="gc-op"' in piece
                step = -1 if tag[1] else 1
                if tag[2] in skip:
                    depth += step
                elif tag[2] in ("p", "li"):
                    paragraph += step
            elif not depth and paragraph:
                piece = term.sub(lambda m: m[0] if cut and not m.start() else mark(m), piece)
                cut = cut and not piece
            out.append(piece)
        chapters[chapter] = "".join(out)


def build_labelled(project, output, book, title, credit, premise):
    """Build a reader (SSA, GC) whose label links are routed between pages by the exported anchors."""
    source = Path(f"{book}-cn")
    tag = book.upper()
    presentation = SSA_ENTRY.replace('"ssa-"', f'"{book}-"')
    shutil.copytree(source / "content", project / "content")
    shutil.copy(source / "common.typ", project)
    shutil.copy(TEMPLATE / "style.typ", project)
    shutil.copy(SOURCE / "heiti.typ", project)
    (project / "figures").mkdir()
    shutil.copy(SOURCE / "content/figures/drawing.typ", project / "figures")

    # The PDF title page and translator's note share a file with the PDF outline.
    front = (source / "content/front.typ").read_text()
    cover, note, _ = front.split("#pagebreak()", 2)
    (project / "content/cover.typ").write_text(cover.replace("#v(1fr)", ""))
    (project / "content/translator-note.typ").write_text(note)

    groups = {"cover": "", "translator-note": ""}
    paths = ["content/cover.typ", "content/translator-note.typ"]
    group = ""
    for line in (source / f"{book}-cn.typ").read_text().splitlines():
        if line.startswith("= "):
            group = line[2:]
        include = CHAPTER.fullmatch(line)
        if include and include[1] != "content/front.typ":
            path = include[1]
            name = chapter_name(Path(path))
            paths.append(path)
            groups[name] = "" if name in ("references", "terms", "book-index") else group

    chapters = {}
    targets = {}
    for path in paths:
        name = chapter_name(Path(path))
        entry = project / f"{name}.typ"
        entry.write_text(f'{presentation}#include "{path}"\n')
        head, body = compile_chapter(entry)
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h2>注释</h2>')
        for anchor in re.findall(rf'\bid="({book}-[^"]+)"', body):
            if anchor in targets:
                raise ValueError(f"Duplicate {tag} anchor {anchor} in {name} and {targets[anchor]}")
            targets[anchor] = name

    if book == "gc":  # Keep each footnote mark, and the punctuation around a formula, off the wrong line.
        note = (r'<span id="[^"]*" style="display:inline-block;width:0em"></span>'
                r'<sup role="doc-noteref">(?:(?!</sup>).)*</sup>')
        mark = re.compile(r'([^\s<>&;]{1,2}' + note + ')', re.S)
        formula = re.compile(r'([（“]?<span class="tapl-math"[^>]*><span class="math-semantic"><math>(?:(?!</math>).)*</math>'
                             r'</span><span class="math-ink"[^>]*>(?:(?!</svg>).)*</svg></span></span>(?:[，。、；：！？）”]+(?:'
                             + note + ')?|' + note + r')|（\u2060?<svg(?:(?!</svg>).)*</svg>）)', re.S)
        nobr = r'<span class="nobr">\1</span>'
        chapters = {name: mark.sub(nobr, formula.sub(nobr, body)) for name, body in chapters.items()}
        # On a phone, scroll wide figures and tables instead of shrinking them or breaking cells after every character.
        cell = re.compile(r'(<td[^>]*>|<br>)([^<>]{2,6}|\w+ → \w+)(?=<br>|</td>)')
        wide = re.compile(r'(<div class="eac-figure"><svg style=")([^"]*" viewBox="0 0 (?:4[3-9]|[5-9]\d)\d[ .])')
        chapters = {name: wide.sub(r'\1min-width: 36em; \2', cell.sub(r'\1<span class="nobr">\2</span>', body))
                    for name, body in chapters.items()}
        # The text speaks of black, grey and white objects, so the dark theme must not invert the drawings.
        icon = re.compile(r'<svg (style="overflow: visible; width: 0\.\d+em; height: 0\.\d+em;")')
        chapters = {name: icon.sub(r'<svg class="true-icon" \1', body.replace('<div class="eac-figure">', '<div class="eac-figure true-colour">'))
                    for name, body in chapters.items()}
        # The little pictures of a block's slots in chapter 14: black, grey and empty parts, from the start of the block.
        parts = {"#1f1f1f": "黑", "#a6a6a6": "灰", "#ffffff": "空"}

        def name_icon(match):
            fills = [parts[f] for f in re.findall(r'<path fill="(#\w+)"', match[0]) if f in parts]
            label = f"{'、'.join(fills)}的块" if len(fills) > 1 else f"全{fills[0]}的块"
            return match[0].replace("<svg ", f'<svg role="img" aria-label="{label}" ', 1)
        chapters = {name: re.sub(r'<svg class="true-icon"(?:(?!</svg>).)*</svg>', name_icon, body, flags=re.S)
                    for name, body in chapters.items()}

    if book == "gc":  # Give each drawing its caption as the text for screen readers.
        figure = re.compile(r'<figure>(?:(?!</figure>).)*</figure>', re.S)
        drawing = re.compile(r'(<div class="eac-figure[^"]*">)<svg ')
        for name, body in chapters.items():
            label = ""

            def describe(match):
                nonlocal label
                caption = re.search(r'<figcaption[^>]*>(.*?)</figcaption>', match[0], re.S)
                if caption:
                    label = re.sub(r'\s+', ' ', re.sub(r'<svg.*?</svg>|<[^>]*>', '', caption[1], flags=re.S)).strip().replace('"', "&quot;")
                text = label if caption else label + "（续）"
                return drawing.sub(lambda m: f'{m[1]}<svg role="img" aria-label="{text}" ', match[0]) if label else match[0]

            chapters[name] = figure.sub(describe, body)

    if book == "gc":
        link_glossary(chapters)
        # An apostrophe in a Latin word must not come from the Chinese font, where it is as wide as a character.
        apostrophe = re.compile(r"(<(svg|script|math|code)\b.*?</\2>|<[^>]*>)|(?<=[A-Za-z])’|’(?=[A-Za-z0-9])", re.S)
        for name, body in chapters.items():
            chapters[name] = apostrophe.sub(lambda m: m[1] or '<span class="latin">’</span>', body)
        targets.update((anchor, "glossary") for anchor in re.findall(r'\bid="(gc-gloss-\d+)"', chapters["glossary"]))

    # Typst compiles each reader page separately. Route label links using the exported anchors.
    for name, body in chapters.items():
        def link(match):
            anchor = match[1]
            target = targets.get(anchor)
            if target is None:
                raise ValueError(f"Missing {tag} anchor {anchor} linked from {name}")
            prefix = "" if target == name else f"{target}.html"
            return f'href="{prefix}#{anchor}"'

        chapters[name] = re.sub(rf'\bhref="#({book}-[^"]+)"', link, body)
    render_reader(head, chapters, title, credit, output, groups=groups, premise=premise, tag=tag,
                  follow=book == "gc")


def build_ssa(project, output):
    build_labelled(project, output, "ssa", "基于 SSA 的编译器设计", "Fabrice Rastello 等 著 · 中文译稿",
                   "SSA-based Compiler Design")


def build_gc(project, output):
    build_labelled(project, output, "gc", "垃圾回收手册", "Richard Jones、Antony Hosking、Eliot Moss 著 · 第 2 版中文译稿",
                   "The Garbage Collection Handbook")


def build_exams(project, output):
    source = Path("mpri-exams-cn")
    main = (source / "mpri-exams-cn.typ").read_text()
    shutil.copytree(source / "content", project / "content")
    shutil.copytree(source / "figs", project / "figs")
    shutil.copy(Path("mpri-cn/common.typ"), project)
    exam = (source / "exam.typ").read_text().replace('"../mpri-cn/common.typ"', '"common.typ"')
    (project / "exam.typ").write_text(exam)
    # The exams use the MPRI macros, so reuse the MPRI presentation rules, but not its
    # cross-chapter counters; sections are numbered within each exam.
    rules = (TEMPLATE / "mpri.typ").read_text()
    rules = rules[:rules.index("// Export the final counters")]
    rules += '#set heading(numbering: (..n) => if n.pos().len() > 1 { numbering("1.1", ..n.pos().slice(1)) })\n'
    chapters = {}
    for path in CHAPTER.findall(main):
        name = Path(path).stem
        entry = project / f"{name}.typ"
        entry.write_text(f'{rules}\n#include "{path}"\n')
        head, body = compile_chapter(entry)
        chapters[name] = body.replace('<section role="doc-endnotes">',
                                      '<section role="doc-endnotes"><h2>注释</h2>')
    render_reader(head, chapters, "MPRI 2-4 历年试题", "期中与期末考试（2017–2026）· 中文译稿", output,
                  premise="MPRI 2-4 exams", tag="Exams")


CLAIM_KINDS = {
    "习题": "exercise", "解": "solution", "证明": "proof",
    "定理": "theorem", "引理": "theorem", "命题": "theorem", "推论": "theorem", "事实": "theorem", "公理": "theorem",
    "定义": "definition", "例": "example", "注记": "remark", "说明": "remark",
}
CLAIM_LABEL = re.compile(r"(?:[A-Z]?[\d.]+[\s　])?(" + "|".join(CLAIM_KINDS) + r")(?=[\s　〔（(：:，,]|\d|$)")


def claim_kind(label):
    """Classify a statement by the keyword that opens its bold label (e.g. "9.3.1　引理〔…〕")."""
    match = CLAIM_LABEL.match(label.strip())
    if not match:
        return None
    if re.match(r"习题.{0,12}的解答", label.strip()):
        return "solution"
    return CLAIM_KINDS[match[1]]


def decorate(content, book):
    """Add the theme's hooks: claim kinds, figure boxes, chapter and section numbers."""
    def label(match):
        return re.sub(r"<[^>]+>", "", match.string[match.start():match.start() + 400])

    def block(match):
        if match["div"]:
            kind = claim_kind(label(match))
            if kind:
                cls = f'claim claim-{kind}'
            elif book == "tapl" and match["p"]:
                cls = "rule-box"
            else:
                return match[0]
            return f'<div class="{cls}">' + match[0][len("<div>"):]
        kind = claim_kind(label(match))
        if not kind:
            return match[0]
        return f'<p class="claim claim-{kind}">' + match[0][len("<p>"):]

    # Keep closing punctuation on the line of the formula before it, so no line starts with "，".
    content = re.sub(r'(<span class="tapl-math"><span class="math-semantic"><math>(?:(?!</math>).)*</math></span>'
                     r'<span class="math-ink"[^>]*>(?:(?!</svg>).)*</svg></span></span>)([，。、；：！？）”])',
                     r'<span class="nobr">\1\2</span>', content, flags=re.S)
    # Typst splits code at markup boundaries (`λx`#added[`:T`]`.t`); rejoin the pieces.
    content = content.replace("</code><code>", "")
    content = re.sub(r"(?P<div><div>(?P<p><p>)?(?:<strong>|<div>))"
                     r"|<p><strong>", block, content)

    def chapter(match):
        attrs, number, rest = match.groups()
        if number.isdigit():
            number = f"第 {number} 章"
        return (f'<h2{attrs}><span class="chapter-number">{number}</span>'
                f'<span class="chapter-title">{rest}</span></h2>')

    content = re.sub(r"<h2([^>]*)>(第 \d+ 章|附录 [A-Z]|\d+)[\s　]+(.*?)</h2>", chapter, content,
                     count=1, flags=re.S)
    return re.sub(r"<h([34])([^>]*)>([A-Z]\.\d+(?:\.\d+)*|[A-Z]?\d+(?:\.\d+)+)[\s　]+",
                  r'<h\1\2><span class="section-number">\3</span>', content)


def search_entries(title, content):
    """Split a page into [anchor, heading, text] by section, as plain text for the search page."""
    content = re.sub(r'<(svg|nav|script)\b.*?</\1>|<sup role="doc-[^"]*">.*?</sup>|<span class="gc-ln">\d*</span>',
                     "", content, flags=re.S)
    content = re.sub(r'(<span class="section-number">[^<]*)</span>', r"\1　</span>", content)
    def plain(markup):
        markup = re.sub(r"</(?:p|li|div|figcaption|td|tr|h\d)>|<br>", "\n", markup)
        text = html.unescape(re.sub(r"<[^>]*>", "", markup)).replace("\u2060", "")
        return re.sub(r"\s*\n\s*", "\n", re.sub(r"[ \t]+", " ", text)).strip()
    def authors(entry):
        names = re.split(r"(?<!\b[A-Z])\. ", entry)[0]
        return names if names.count(", ") < 3 else names.split(", ")[0] + " 等"
    # Glossary and bibliography entries are found one by one.
    items = [[anchor, plain(name), plain(text)] for anchor, name, text in
             re.findall(r'<p id="(gc-gloss-\d+)"><strong>(.*?)</strong>(.*?)</p>', content, re.S)]
    items += [[anchor, authors(plain(text)), plain(text)] for anchor, text in
              re.findall(r'<div id="(gc-ref-[^"]+)"><p>(.*?)</p></div>', content, re.S)]
    if items:
        return items
    parts = re.split(r"<h([2-5])([^>]*)>(.*?)</h\1>", content, flags=re.S)
    entries = []
    for i, (before, attrs, heading, text) in enumerate(zip(parts[0::4], parts[2::4], parts[3::4], parts[4::4])):
        # The first heading is the page's title. Other anchors sit on the heading, on the element around it,
        # or, for the notes, on the first note.
        anchor = i and (re.search(r'\bid="([^"]+)"', attrs) or re.search(r'<div id="([^"]+)">\s*$', before)
                        or re.match(r'\s*<ol[^>]*>\s*<li id="([^"]+)"', text))
        entries.append([anchor[1] if anchor else "", plain(heading).replace("\n", " ") if i else title, plain(text)])
    return entries


def render_reader(head, chapters, title, credit, output, groups=None, premise="", tag="", contents_name="index",
                  follow=False):
    """Write the pages. With follow, the contents menu indents subsections and keeps the current section in view."""
    output.mkdir(parents=True, exist_ok=True)
    # Pages caches assets for ten minutes; a content hash makes each deploy load its own CSS and JS.
    version = {asset: hashlib.sha256((TEMPLATE / asset).read_bytes()).hexdigest()[:10]
               for asset in ("reader.css", "reader.js")}
    for asset in ("reader.css", "reader.js"):
        shutil.copy(TEMPLATE / asset, output)
    head = head.replace("</head>", '<meta name="color-scheme" content="light dark">'
                        f'<link rel="stylesheet" href="reader.css?v={version['reader.css']}"></head>')

    def toc_label(heading):
        # Keep math as in the text: hidden MathML for the title and screen readers, drawn
        # glyphs on screen, so labels do not depend on a math font. Drop links and anchors.
        label = re.sub(r'<span id="[^"]*"></span>', "", heading)
        return re.sub(r'</?a\b[^>]*>', "", label)

    labels = {name: "扉页" if name == "cover" else toc_label(re.search(r"<h2[^>]*>(.*?)</h2>", content, re.S)[1])
              for name, content in chapters.items()}

    def chapter_items(current=None, sections=""):
        items = []
        group = ""
        for name, label in labels.items():
            if groups and group != groups[name]:
                group = groups[name]
                if group:
                    items.append(f'<li class="part-title">{html.escape(group)}</li>')
            active = ' aria-current="page"' if name == current else ""
            children = f"<ul>{sections}</ul>" if active and sections else ""
            items.append(f'<li><a href="{name}.html"{active}>{label}</a>{children}</li>')
        return "<ul>" + "".join(items) + "</ul>"

    def page(name, heading, nav, content, sections=""):
        markup = head.replace("</head>", f"<title>{heading}</title></head>")
        search = ('<form class="book-search" role="search" action="search.html"><input type="search" name="q" '
                  'placeholder="搜索全书" aria-label="搜索全书"></form>') if follow and name != "search" else ""
        sidebar = (f'<nav class="book-sidebar{" follow" if follow else ""}" aria-label="全书目录">{search}<details open>'
                   '<summary>全书目录</summary>' + chapter_items(name, sections) + '</details></nav>')
        markup += (f'<body>{sidebar}<div class="reading-column"><nav class="page-nav">{nav}</nav>'
                   f'<main class="sl-markdown-content">{content}</main></div>'
                   f'<script src="reader.js?v={version["reader.js"]}"></script></body></html>')
        (output / f"{name}.html").write_text(highlight_classes(deduplicate_glyphs(markup)))

    catalog = '<a href="../index.html">程序设计语言书目</a>'
    if contents_name != "index":
        catalog += '<a href="index.html">首页索引</a>'
    contents = f'<a href="{contents_name}.html">全书目录</a>'
    names = list(chapters)
    corpus = []
    for i, (name, content) in enumerate(chapters.items()):
        sections = []

        def section_link(match):
            level, attrs, heading = match.groups()
            existing = re.search(r' id="([^"]+)"', attrs)
            mark = re.search(r'<span id="(tapl-[^"]+)"></span>', heading)
            anchor_ref = existing or mark
            prefix = "section" if groups else "mpri-section"
            anchor = anchor_ref[1] if anchor_ref else f"{prefix}-{len(sections) + 1}"
            if level == "2" and not anchor_ref:
                return match[0]
            if int(level) > 2:
                sub = ' class="sub"' if follow and int(level) > 3 else ""
                sections.append(f'<li{sub}><a href="#{anchor}">{toc_label(heading)}</a></li>')
            if existing:
                return match[0]
            if mark:
                heading = heading.replace(mark[0], "")
            return f'<h{level}{attrs} id="{anchor}">{heading}</h{level}>'

        levels = "[2-6]" if groups else "3"
        content = re.sub(rf'<h({levels})\b([^>]*)>(.*?)</h\1>', section_link, content, flags=re.S)
        content = decorate(content, "tapl" if groups else "mpri")
        if name == "book-index":
            # The row of letters stays in view while scrolling, so it cannot sit inside the columns.
            intro, letters, entries = content.rpartition("</nav>")
            content = f'{intro}{letters}<div class="book-index">{entries}</div>'
        plain = re.sub("<[^>]+>", "", labels[name]).strip()
        nav = [catalog, contents]
        if i:
            nav.append(f'<a rel="prev" href="{names[i-1]}.html">上一章</a>')
        if i + 1 < len(names):
            nav.append(f'<a rel="next" href="{names[i+1]}.html">下一章</a>')
        if follow and name not in ("cover", "terms", "book-index"):
            corpus.append([name, plain, search_entries(plain, content)])
        if follow:  # Chapters are long: repeat the way on, by title, at the end.
            ends = [f'<a rel="{rel}" href="{names[j]}.html">{labels[names[j]]}</a>'
                    for rel, j in (("prev", i - 1), ("next", i + 1)) if 0 <= j < len(names)]
            content += f'<nav class="page-end" aria-label="前后章">{"".join(ends)}</nav>'
        page(name, plain + " · " + title, "".join(nav), content, "".join(sections))
    if follow:
        (output / "search.json").write_text(json.dumps(corpus, ensure_ascii=False, separators=(",", ":")))
        page("search", "搜索 · " + title, catalog + contents,
             '<h2>搜索全书</h2><form class="book-search" role="search"><input type="search" name="q" aria-label="搜索全书">'
             '</form><p class="search-status" role="status">可输入多个词，以空格分隔；中英文皆可。</p>'
             '<ol class="search-results"></ol>')
    # The title page reads as an inference rule: the original title over the bar, the translation below.
    page(contents_name, title, catalog,
         f'<header class="book-title"><div class="inference-head"><p class="premise" lang="en">{premise}</p>'
         f'<h1>{title}</h1></div><span class="rule-name">{tag}</span><p class="credit">{credit}</p></header>'
         f'<div class="book-contents">{chapter_items()}</div>')
    return labels


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    site = args.output.resolve()
    output = site / "tapl-cn"
    site.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=site) as temp:
        chapters = build_tapl(Path(temp), output)
    # Keep the chapter URLs used before the catalog was introduced.
    for name in chapters:
        target = f"tapl-cn/{name}.html"
        (site / f"{name}.html").write_text(
            '<!doctype html><html lang="zh-CN"><meta charset="utf-8">'
            '<title>章节已迁移</title>'
            f'<script>location.replace("{target}" + location.search + location.hash)</script>'
            f'<meta http-equiv="refresh" content="0;url={target}">'
            f'<a href="{target}">前往章节</a></html>'
        )
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_atapl(Path(temp), site / "atapl-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_mpri(Path(temp), site / "mpri-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_exams(Path(temp), site / "mpri-exams-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_cwc(Path(temp), site / "cwc-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_oleg(Path(temp), site / "oleg-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_eac(Path(temp), site / "eac-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_ssa(Path(temp), site / "ssa-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        build_gc(Path(temp), site / "gc-cn")
    with tempfile.TemporaryDirectory(dir=site) as temp:
        matklad_site.build(Path(temp), site / "matklad-cn", compile_chapter)
    css = hashlib.sha256((TEMPLATE / "reader.css").read_bytes()).hexdigest()[:10]
    catalog = (TEMPLATE / "index.html").read_text()
    (site / "index.html").write_text(catalog.replace('href="tapl-cn/reader.css"', f'href="tapl-cn/reader.css?v={css}"'))


if __name__ == "__main__":
    main()
