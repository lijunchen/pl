// 中文字体约定（与 mpri-cn/common.typ 相同）：正文宋体，凡需醒目之处用黑体。
// 强调（_…_）与加粗（*…*）中的汉字和中文标点改用直立的黑体，西文仍用正文字体的斜体或粗体。
// 黑体与宋体的字面高度相同，但笔画更重、字面更满，同字号下显得偏大；缩到 0.92 倍后与正文协调。
#let heiti-scale = 0.92
#let heiti-font = "Noto Sans CJK SC"
#let upright-han(body) = {
  show regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”‘’—…]+"): it => context {
    if target() == "html" {
      html.elem("span", attrs: (class: "heiti"), it)
    } else {
      text(font: heiti-font, style: "normal", size: heiti-scale * 1em, it)
    }
  }
  body
}
