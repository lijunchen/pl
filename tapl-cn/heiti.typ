// 中文字体约定（与 mpri-cn/common.typ 相同）：正文宋体，凡需醒目之处用黑体。
// 强调（_…_）与加粗（*…*）中的汉字和中文标点改用直立的黑体，西文仍用正文字体的斜体或粗体。
// 不含 ‘’：它们在西文中兼作撇号（d’équations、Pierce’s），交给西文字体。
// 黑体与宋体用同一字号（通行做法），以保持每个字占满同样的方格。
// 正文宋体用 SemiBold（600）；其中的黑体强调用 Medium（500），加粗用 Bold（700）——
// 黑体在同一字重下显得比宋体重，这样三者轻重协调。
// 加粗处传入 weight: 400：strong 会在其上再加 300，得到 700。
// Noto Serif CJK SC SemiBold 与 Noto Sans CJK SC Medium 需另行安装（见 README），否则会就近改用其他字重。
#let heiti-font = "Noto Sans CJK SC"
// 正文宋体用 SemiBold（600），西文仍用常规字重：字重只加在宋体汉字与中文标点上。
// 黑体（标题、强调、加粗）不受影响，由各自的规则定字重。
#let cjk-text = regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”—…／]+")
#let song-weight(it) = context {
  // 只处理以宋体排的文字：代码（等宽黑体）、标题与强调（黑体）都不在此列。
  let fonts = lower(repr(text.font))
  if fonts.contains("noto serif cjk sc") and not fonts.contains("noto sans cjk sc") { text(weight: 600, it) } else { it }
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
