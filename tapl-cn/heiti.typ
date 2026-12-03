// 中文字体约定（与 mpri-cn/common.typ 相同）：正文宋体，凡需醒目之处用黑体。
// 强调（_…_）与加粗（*…*）中的汉字和中文标点改用直立的黑体，西文仍用正文字体的斜体或粗体。
// 不含 ‘’：它们在西文中兼作撇号（d’équations、Pierce’s），交给西文字体。
// 黑体与宋体用同一字号（通行做法），以保持每个字占满同样的方格。
// 正文宋体用 Medium（500）；其中的黑体强调用 Regular（400），加粗用 Medium（500）——
// 黑体在同一字重下显得比宋体重，这样三者轻重协调。
// 加粗处传入 weight: 200：strong 会在其上再加 300，得到 500。
// Noto Serif CJK SC Medium 与 Noto Sans CJK SC Medium 需另行安装（见 README），否则会就近取 Regular。
#let heiti-font = "Noto Sans CJK SC"
#let upright-han(body, weight: 400) = {
  show regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”—…]+"): it => context {
    if target() == "html" {
      html.elem("span", attrs: (class: "heiti"), it)
    } else {
      text(font: heiti-font, style: "normal", weight: weight, it)
    }
  }
  body
}
