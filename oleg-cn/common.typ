// 各篇共用的记法与中文字体约定（字体约定与 tapl-cn/heiti.typ、mpri-cn/common.typ、cwc-cn/common.typ 相同）。
//
// 正文汉字用宋体（SimSun），强调、加粗与标题中的汉字用直立的黑体（SimHei）。两者都只有常规字重，
// Typst 不会伪造粗体，所以强调与加粗中的汉字看上去相同。所用字体见 README。
#let heiti-font = "SimHei"
#let upright-han(body, weight: 500) = {
  show regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”…]+"): it => context {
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
// 正文中的程序片段（标识符、关键字）。
#let tt(body) = raw(if type(body) == str { body } else { body.text })

// 篇首说明原文出处与版本。
#let note(body) = block(above: 0.4em, below: 1.4em, text(size: 0.88em, fill: luma(35%), body))
