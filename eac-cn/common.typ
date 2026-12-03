// 各章共用的记法与中文字体约定（字体约定与 tapl-cn/heiti.typ、cwc-cn/common.typ 相同）。
//
// 正文宋体汉字用 SemiBold（600），西文仍用常规字重；强调中的汉字用直立的黑体 Medium（500），
// 加粗用黑体 Bold（强调规则传入 400，strong 再加 300）。所需字重的安装方法见 README。
#let heiti-font = "Noto Sans CJK SC"
#let cjk-text = regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”—…／]+")

#let song-weight(it) = context {
  let fonts = lower(repr(text.font))
  if fonts.contains("noto serif cjk sc") and not fonts.contains("noto sans cjk sc") {
    text(weight: 600, it)
  } else {
    it
  }
}

#let upright-han(body, weight: 500) = {
  show regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”—…]+"): it => context {
    if lower(repr(text.font)).contains("math") {
      it
    } else if target() == "html" {
      html.elem("span", attrs: (class: "heiti"), it)
    } else {
      text(font: heiti-font, style: "normal", weight: weight, it)
    }
  }
  body
}

// 原书的强调与术语用斜体：西文照排斜体，汉字改用黑体（见上）。
#let b(body) = strong(body)
#let it(body) = emph(body)
// 正文中的程序片段（标识符、关键字、词素等）。
#let tt(body) = raw(if type(body) == str { body } else { body.text })
// 小型大写标识符（如 SSA、CFG 中的集合名 LiveOut、Dom、VarKill）。
#let sc(body) = smallcaps(body)

// 章首摘要与关键词。
#let ch-abstract(abstract, keywords) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "eac-abstract"), {
      html.elem("p", attrs: (class: "eac-abstract-title"))[摘要]
      abstract
      html.elem("p", attrs: (class: "eac-keywords"))[*关键词：*#keywords]
    })
  } else {
    block(
      width: 100%,
      above: 0.4em,
      below: 1.4em,
      inset: (left: 0.9em, right: 0.6em, y: 0.65em),
      stroke: (left: 1.8pt + luma(35%)),
      fill: luma(97%),
      {
        set align(left)
        set par(first-line-indent: 0pt)
        set text(size: 0.93em)
        [*摘要*　#abstract]
        v(0.35em)
        [*关键词：*#keywords]
      },
    )
  }
}

// 边注术语定义。
#let margin-term(term, body) = context {
  if target() == "html" {
    html.elem("aside", attrs: (class: "eac-margin eac-term"), {
      html.elem("p", attrs: (class: "eac-margin-head"), strong(term))
      body
    })
  } else {
    block(
      width: 100%,
      breakable: false,
      above: 0.8em,
      below: 0.8em,
      inset: (left: 0.85em, right: 0.6em, y: 0.5em),
      stroke: (left: 1.6pt + luma(40%)),
      fill: luma(97%),
      {
        set align(left)
        set par(first-line-indent: 0pt)
        set text(size: 0.89em)
        [*#term*：#body]
      },
    )
  }
}

// 边注附记。
#let margin-note(body) = context {
  if target() == "html" {
    html.elem("aside", attrs: (class: "eac-margin eac-note"), body)
  } else {
    block(
      width: 100%,
      breakable: false,
      above: 0.8em,
      below: 0.8em,
      inset: (left: 0.85em, right: 0.6em, y: 0.5em),
      stroke: (left: 1.2pt + luma(60%)),
      fill: luma(98%),
      {
        set align(left)
        set par(first-line-indent: 0pt)
        set text(size: 0.89em)
        body
      },
    )
  }
}

// 边注小图。
#let margin-figure(caption: none, body) = context {
  if target() == "html" {
    html.elem("aside", attrs: (class: "eac-margin eac-mfig"), {
      body
      if caption != none {
        html.elem("p", attrs: (class: "figure-caption"), caption)
      }
    })
  } else {
    block(
      width: 100%,
      breakable: false,
      above: 0.8em,
      below: 0.8em,
      inset: (x: 0.85em, y: 0.55em),
      stroke: (left: 1.2pt + luma(60%)),
      fill: luma(98.5%),
      align(center, {
        body
        if caption != none {
          v(0.35em)
          text(size: 0.86em, fill: luma(35%), caption)
        }
      }),
    )
  }
}

// 专题旁白（灰底专题框）。
#let digression(title, body) = context {
  if target() == "html" {
    html.elem("aside", attrs: (class: "eac-digression"), {
      html.elem("p", attrs: (class: "eac-digression-title"), strong(title))
      body
    })
  } else {
    block(
      width: 100%,
      breakable: true,
      above: 1.1em,
      below: 1.1em,
      inset: 0.85em,
      fill: luma(95%),
      stroke: (top: 2pt + black, rest: 0.4pt + luma(80%)),
      {
        set align(left)
        set par(first-line-indent: 0pt)
        text(size: 0.95em, weight: "bold", title)
        v(0.45em)
        set text(size: 0.92em)
        body
      },
    )
  }
}

// 节末回顾与复习题。
#let section-review(summary, questions) = context {
  if target() == "html" {
    html.elem("section", attrs: (class: "eac-review"), {
      html.elem("p", attrs: (class: "eac-review-title"))[本节回顾]
      summary
      if questions != none {
        html.elem("p", attrs: (class: "eac-review-qtitle"))[复习题]
        questions
      }
    })
  } else {
    block(
      width: 100%,
      breakable: true,
      above: 1.2em,
      below: 1.2em,
      inset: (y: 0.7em, x: 0.85em),
      stroke: (top: 1.6pt + black, bottom: 0.8pt + black),
      fill: luma(98.5%),
      {
        set align(left)
        set par(first-line-indent: 0pt)
        text(size: 0.92em, weight: "bold")[本节回顾]
        v(0.35em)
        set text(size: 0.92em)
        summary
        if questions != none {
          v(0.55em)
          text(size: 0.88em, weight: "bold")[复习题]
          v(0.25em)
          questions
        }
      },
    )
  }
}

// 伪代码算法框：每行接受 (缩进层数, 内容) 元组，或 none 表示空行分隔。
#let algo(..lines) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "eac-algo"), {
      for line in lines.pos() {
        if line == none or line == "" {
          html.elem("div", attrs: (class: "algo-gap"))[]
        } else {
          let (indent, body) = line
          html.elem("div", attrs: (class: "algo-line", style: "--indent:" + str(indent)), body)
        }
      }
    })
  } else {
    block(
      width: 100%,
      breakable: true,
      inset: (x: 0.85em, y: 0.65em),
      fill: luma(97.5%),
      stroke: (left: 1.5pt + luma(65%)),
      radius: (right: 2pt),
      {
        set align(left)
        set par(first-line-indent: 0pt, leading: 0.65em, spacing: 0.35em)
        set text(size: 0.93em)
        for line in lines.pos() {
          if line == none or line == "" {
            v(0.35em)
          } else {
            let (indent, body) = line
            block(inset: (left: indent * 1.3em), above: 0.34em, below: 0.34em, body)
          }
        }
      },
    )
  }
}

// 多栏并排图面板（用于 (a) / (b) 等子图）。
#let panels(cols: 2, ..items) = context {
  if target() == "html" {
    html.elem(
      "div",
      attrs: (class: "eac-panels", style: "--cols:" + str(cols)),
      items.pos().map(p => html.elem("div", attrs: (class: "eac-panel"), p)).join(),
    )
  } else {
    grid(
      columns: (1fr,) * cols,
      gutter: 1em,
      align: bottom + center,
      ..items.pos(),
    )
  }
}

// 编号图包装。
#let eac-fig(num, caption, body) = figure(
  body,
  caption: [图 #num　#caption],
  numbering: none,
  supplement: none,
)
