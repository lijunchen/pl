"""Write the shared English–Chinese term list (terms.tsv) into each book as an appendix.

Run from the repository root after editing terms.tsv:

    python3 scripts/terms/generate.py

It writes tapl-cn/content/appendix-d.typ, mpri-cn/content/terms.typ, cwc-cn/content/terms.typ,
oleg-cn/content/terms.typ, eac-cn/content/terms.typ, atapl-cn/content/terms.typ, ssa-cn/content/terms.typ,
gc-cn/content/terms.typ and matklad-cn/content/terms.typ.
For each term it also records which books use it, by searching each book's text for the Chinese rendering
(or, for a term kept in English, for the English word).
"""
import functools
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
SKIP = re.compile(r"references|bibliography|terms|appendix-d")


def book_text(directory):
    files = sorted((ROOT / directory / "content").glob("*.typ"))
    return "".join(f.read_text() for f in files if not SKIP.search(f.name))


def load():
    rows = []
    for line in (ROOT / "scripts/terms/terms.tsv").read_text().splitlines():
        if line.startswith("#") or not line.strip():
            continue
        english, chinese, note = (line.split("\t") + ["", ""])[:3]
        rows.append((english, chinese, note))
    return rows


lowercase = functools.cache(str.lower)


def used_in(text, english, chinese):
    if chinese:
        return chinese in text or chinese.removesuffix("的") in text
    word = re.sub(r"\s*[（(].*", "", english).split(" / ")[0]
    # A case-insensitive regex over every book takes minutes; look the word up in the lowercased text instead.
    lower = lowercase(text)
    for form in (word.lower(), word[:11].lower()):
        at = lower.find(form)
        while at >= 0:
            if at == 0 or not ("a" <= lower[at - 1] <= "z"):
                return True
            at = lower.find(form, at + 1)
    return False


def string(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


INTRO = (
    "本表收录《类型与程序设计语言》（TAPL）、《程序设计语言的类型系统》（MPRI 讲义）、"
    "《用 continuation 编译》（CwC）、Oleg 文集、《编译器设计》（EaC）、《类型与程序设计语言高级专题》（ATAPL）、"
    "《基于 SSA 的编译器设计》（SSA）、《垃圾回收手册》（GC）与 matklad 文集九部译稿共用的术语译名，各书均按此表统一用词。"
    "表中按英文字母顺序排列；译名一栏注明“保留英文”的，正文沿用英文原词。末栏标明该术语见于哪几部译稿（PDF 中依次缩写为 T、M、C、O、E、A、S、G、K）。"
)

TABLE = r"""
#{
  let terms = (
%s
  )
  set par(first-line-indent: 0pt, justify: false)
  set text(size: 8.5pt)
  // HTML export drops columns() together with its body, so lay out two columns only on paper.
  show: body => context if target() == "html" { body } else { columns(2, gutter: 1.2em, body) }
  let groups = (:)
  for t in terms {
    let k = upper(t.at(0).first())
    if k.match(regex("[A-Z]")) == none { k = "#" }
    groups.insert(k, groups.at(k, default: ()) + (t,))
  }
  for (letter, items) in groups {
    block(above: 0.9em, below: 0.4em, sticky: true, text(size: 10pt, strong(letter)))
    table(
      columns: (1fr, 1fr, auto),
      stroke: none, inset: (x: 2pt, y: 2.2pt),
      ..items.map(t => {
        let (en, zh, note, books) = t
        let name = if zh == "" { text(fill: luma(90), style: "italic")[保留英文] } else { zh }
        let shown = if note == "" or note == "保留英文" { name } else { [#name#linebreak()#text(size: 7.5pt, fill: luma(90), note.trim("保留英文；", at: start))] }
        // Paper columns are narrow, so print the books as T / M / C; the web page has room for the names.
        let books = context if target() == "html" { books } else { books.split(" ").filter(b => b != "").map(b => if b == "matklad" { "K" } else { b.first() }).join(" ") }
        (text(lang: "en", en), shown, text(size: 7pt, fill: luma(110), books))
      }).flatten(),
    )
  }
}
"""


def render(heading, rows, books):
    lines = []
    for english, chinese, note in rows:
        mark = " ".join(name for name, text in books if used_in(text, english, chinese))
        lines.append(f"    ({string(english)}, {string(chinese)}, {string(note)}, {string(mark)}),")
    return heading + "\n\n" + INTRO + "\n" + TABLE % "\n".join(lines)


def main():
    rows = load()
    books = [
        ("TAPL", book_text("tapl-cn")),
        ("MPRI", book_text("mpri-cn")),
        ("CwC", book_text("cwc-cn")),
        ("Oleg", book_text("oleg-cn")),
        ("EaC", book_text("eac-cn")),
        ("ATAPL", book_text("atapl-cn")),
        ("SSA", book_text("ssa-cn")),
        ("GC", book_text("gc-cn")),
        ("matklad", book_text("matklad-cn")),
    ]
    header = "// 由 scripts/terms/generate.py 依据 scripts/terms/terms.tsv 生成；请勿直接修改。\n"
    (ROOT / "tapl-cn/content/appendix-d.typ").write_text(
        header + render("= 附录 D　翻译术语表 <tapl-glossary>", rows, books))
    (ROOT / "mpri-cn/content/terms.typ").write_text(
        header + render("#heading(numbering: none)[附录　翻译术语表] <mpri-terms>", rows, books))
    (ROOT / "cwc-cn/content/terms.typ").write_text(
        header + render("= 附录 E　翻译术语表", rows, books))
    (ROOT / "oleg-cn/content/terms.typ").write_text(
        header + render("#heading(level: 1, numbering: none)[翻译术语表] <oleg-terms>", rows, books))
    (ROOT / "eac-cn/content/terms.typ").write_text(
        header + render("= 附录 C　翻译术语表", rows, books))
    (ROOT / "atapl-cn/content/terms.typ").write_text(
        header + render("= 附录 B　翻译术语表 <atapl-terms>", rows, books))
    (ROOT / "ssa-cn/content/terms.typ").write_text(
        header + render("= 翻译术语表 <ssa-terms>", rows, books))
    (ROOT / "gc-cn/content/terms.typ").write_text(
        header + render("= 翻译术语表 <gc-terms>", rows, books))
    (ROOT / "matklad-cn/content/terms.typ").write_text(
        header + render("#heading(level: 1, numbering: none)[翻译术语表] <matklad-terms>", rows, books))
    print(f"{len(rows)} terms written to all nine books")


if __name__ == "__main__":
    main()
