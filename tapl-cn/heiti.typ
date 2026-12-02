// 中文字体约定（与 mpri-cn/common.typ 相同）：正文宋体，凡需醒目之处用黑体。
// 强调（_…_）与加粗（*…*）中的汉字和中文标点改用直立的黑体，西文仍用正文字体的斜体或粗体。
// 不含 ‘’：它们在西文中兼作撇号（d’équations、Pierce’s），交给西文字体。
// 黑体与宋体用同一字号（通行做法），以保持每个字占满同样的方格。
#let heiti-font = "Noto Sans CJK SC"
#let upright-han(body) = {
  show regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”—…]+"): it => context {
    if target() == "html" {
      html.elem("span", attrs: (class: "heiti"), it)
    } else {
      text(font: heiti-font, style: "normal", it)
    }
  }
  body
}
