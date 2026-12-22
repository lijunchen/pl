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

// LaTeX 原书中的括号除非显式放大，否则保持常规大小；Typst 会按内容自动放大配对括号，
// 连下标、撇号、上划线、向量箭头也会让括号略微变大。内容不明显高于常规括号时，取消这种自动放大。
#let natural-delims(it) = context {
  // 显式给定大小的（如 lr(size: 120%, …)）保持不变。
  if it.size != 100% { return it }
  // lr(⟦ … ⟧) 内部的配对括号本身又成一层 lr。
  if it.body.func() == math.lr { return it.body }
  let ch = if it.body.has("children") { it.body.children } else { () }
  if ch.len() < 3 { return it }
  let inner = ch.slice(1, -1).join()
  // 按墨迹上下界量高：常规括号约 1em，行间分数约 1.8em，求和号约 2em。
  let ink = { set text(top-edge: "bounds", bottom-edge: "bounds"); $display(#inner)$ }
  if measure(ink).height <= 1.45em.to-absolute() { ch.join() } else { it }
}

// 指向已译文章的 okmij.org 链接改指本文集的译文：PDF 里跳到该文标题，网页版跳到该文的页面。
// 对照表 okmij-targets.json 由 scripts/pages/oleg_targets.py 根据各篇“原文：”说明生成，
// 增删或改名文章后重新运行（网页构建会自动运行；新增页面后加 --fetch 更新各页的小节锚点）。
// 只有译文所在页面上确有的小节才改指译文；本文集没有收录的页面和小节保持外链。
// 指向本篇自己原页面的链接（原文出处、同页各节）也保持不变。用法：#show link: okmij-links
#let okmij-targets = json("okmij-targets.json")
#let okmij-target(url, depth: 0) = {
  if type(url) != str or not url.starts-with(okmij-targets.prefix) { return none }
  let (page, ..rest) = url.slice(okmij-targets.prefix.len()).split("#")
  if page.ends-with("index.html") { page = page.slice(0, -"index.html".len()) }
  page = okmij-targets.aliases.at(page, default: page)
  let pages = okmij-targets.pages
  if rest.len() == 0 { return pages.at(page, default: none) }
  let fragment = rest.join("#")
  let key = page + "#" + fragment
  if key in pages { return pages.at(key) }
  // 原页面目录里指向别处的条目：顺着它走。
  if key in okmij-targets.forwards and depth < 3 {
    return okmij-target(okmij-targets.forwards.at(key), depth: depth + 1)
  }
  // 只有译文所在页面上确有的小节才改指译文。
  if page not in pages { return none }
  let known = okmij-targets.anchors.at(page, default: none)
  if known == none or fragment in known { pages.at(page) } else { none }
}
#let okmij-links(it) = {
  let stem = okmij-target(it.dest)
  if stem == none { return it }
  let target-label = label(okmij-targets.labels.at(stem))
  context {
    let titles = query(heading.where(level: 1).before(here()))
    let current = if titles.len() > 0 { titles.last().at("label", default: none) } else { none }
    if current == target-label { it }
    else if target() != "html" and query(target-label).len() == 0 { it }
    else if target() == "html" { link(stem + ".html", it.body) }
    else { link(target-label, it.body) }
  }
}
