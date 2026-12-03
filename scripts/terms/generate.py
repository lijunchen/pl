"""Write the shared English–Chinese term list (terms.tsv) into both books as an appendix.

Run from the repository root after editing terms.tsv:

    python3 scripts/terms/generate.py

It writes tapl-cn/content/appendix-d.typ and mpri-cn/content/terms.typ. For each term it
also records which book uses it, by searching each book's text for the Chinese rendering
(or, for a term kept in English, for the English word).
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
SKIP = re.compile(r"references|terms|appendix-d")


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


def used_in(text, english, chinese):
    if chinese:
        return chinese in text or chinese.removesuffix("的") in text
    word = re.sub(r"\s*[（(].*", "", english).split(" / ")[0]
    for form in (word, word[:11]):
        if re.search(r"(?<![A-Za-z])" + re.escape(form), text, re.I):
            return True
    return False


def string(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


INTRO = (
    "本表收录《类型与程序设计语言》（TAPL）与《程序设计语言的类型系统》（MPRI 讲义）"
    "两部译稿共用的术语译名，两书均按此表统一用词。表中按英文字母顺序排列；"
    "译名一栏注明“保留英文”的，正文沿用英文原词。末栏标明该术语见于哪部译稿。"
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
        (text(lang: "en", en), shown, text(size: 7pt, fill: luma(110), books))
      }).flatten(),
    )
  }
}
"""


def render(heading, rows, tapl, mpri):
    lines = []
    for english, chinese, note in rows:
        books = [name for name, text in (("TAPL", tapl), ("MPRI", mpri)) if used_in(text, english, chinese)]
        mark = "两书" if len(books) == 2 else (books[0] if books else "")
        lines.append(f"    ({string(english)}, {string(chinese)}, {string(note)}, {string(mark)}),")
    return heading + "\n\n" + INTRO + "\n" + TABLE % "\n".join(lines)


def main():
    rows = load()
    tapl, mpri = book_text("tapl-cn"), book_text("mpri-cn")
    header = "// 由 scripts/terms/generate.py 依据 scripts/terms/terms.tsv 生成；请勿直接修改。\n"
    (ROOT / "tapl-cn/content/appendix-d.typ").write_text(
        header + render("= 附录 D　翻译术语表 <tapl-glossary>", rows, tapl, mpri))
    (ROOT / "mpri-cn/content/terms.typ").write_text(
        header + render("#heading(numbering: none)[附录　翻译术语表] <mpri-terms>", rows, tapl, mpri))
    print(f"{len(rows)} terms written to both books")


if __name__ == "__main__":
    main()
