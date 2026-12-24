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

#let is-web() = target() == "html"

// 原书的强调与术语用斜体：西文照排斜体，汉字改用黑体（见上）。
#let b(body) = strong(body)
#let it(body) = emph(body)
// 正文中的程序片段（标识符、关键字）。
#let tt(body) = raw(if type(body) == str { body } else { body.text })

// 篇首说明原文出处与发布日期。网页版的篇首仿原站只列日期（由构建脚本取出），出处放在页脚。
#let note(body) = context {
  if is-web() { html.elem("div", attrs: (class: "source"), body) }
  else { block(above: 0.4em, below: 1.4em, text(size: 0.88em, fill: luma(35%), body)) }
}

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

// ---- 原站的版式元素 ----
//
// PDF 用下面各函数的第二个分支排版；网页版输出与原站相同的元素和类名，由原站的 main.css 排版。

// 按键：#kbd("ctrl+c")。空格分开的是先后按下的键。
#let key(body) = box(inset: (x: 0.3em), outset: (y: 0.22em), radius: 2pt, stroke: 0.4pt + luma(65%), fill: luma(97%),
  text(font: ("DejaVu Sans Mono", heiti-font), size: 0.8em, body))
#let kbd(keys) = context {
  let parts = keys.split("+")
  if is-web() { html.elem("kbd", parts.map(k => html.elem("kbd", k)).join("+")) }
  else { box(parts.map(key).join(h(0.1em) + "+" + h(0.1em))) }
}
// 单独成行、居中的代码或链接。
#let display(body) = context {
  if is-web() { html.elem("span", attrs: (class: "display"), body) }
  else { block(width: 100%, above: 0.9em, below: 0.9em, align(center, body)) }
}
#let code(body) = context {
  if is-web() { html.elem("code", body) } else { text(font: ("DejaVu Sans Mono", heiti-font), size: 0.88em, body) }
}
#let dfn(body) = context { if is-web() { html.elem("dfn", body) } else { emph(body) } }
#let menu(body) = context { if is-web() { html.elem("span", attrs: (class: "menu"), body) } else { strong(body) } }
#let divider = context {
  if is-web() { html.elem("hr") } else { block(width: 100%, above: 1.4em, below: 1.4em, align(center, text(font: "DejaVu Sans", "❧"))) }
}

// 代码块。highlight 是要突出的行，如 "2,4-6"；代码中的 <1> 是标注，与其后的 #callouts 列表对应。
#let line-set(spec) = if spec == none { () } else {
  spec.split(",").map(s => {
    let ends = s.split("-").map(int)
    range(ends.first(), ends.last() + 1)
  }).flatten()
}
#let circled(n) = box(baseline: 0.12em, circle(radius: 0.48em, fill: black, inset: 0pt,
  align(center + horizon, text(size: 0.72em, fill: white, font: "DejaVu Sans Mono", weight: "bold", n))))
#let web-code(it, cap: none, highlight: none) = {
  let marked = line-set(highlight)
  let lines = it.text.split("\n").enumerate(start: 1).map(((i, line)) => {
    let marks = line.matches(regex("<(\\d)>")).map(m => html.elem("i", attrs: (class: "callout", data-value: m.captures.first())))
    html.elem("span", attrs: (class: if i in marked { "line hl-line" } else { "line" }),
      line.replace(regex("<\\d>"), "") + marks.join(" "))
  })
  html.elem("figure", attrs: (class: "code-block"), {
    if cap != none { html.elem("figcaption", attrs: (class: "title"), cap) }
    html.elem("pre", html.elem("code", attrs: if it.at("lang", default: none) != none { (data-lang: it.lang) } else { (:) }, lines.join("\n")))
  })
}
#let caption(body) = context {
  if is-web() { html.elem("figcaption", attrs: (class: "title"), body) }
  else { block(sticky: true, below: 0.6em, text(size: 0.92em, fill: rgb("#7a2518"), body)) }
}
#let listing(cap: none, highlight: none, body) = context {
  let it = if body.func() == raw { body } else { body.children.find(c => c.func() == raw) }
  if is-web() { web-code(it, cap: cap, highlight: highlight) }
  else {
    if cap != none { caption(cap) }
    let marked = line-set(highlight)
    show raw.line: l => if l.number in marked { box(fill: rgb("#ffffcc"), outset: (y: 0.22em), l.body) } else { l }
    it
  }
}
#let callouts(body) = context {
  let items = body.children.filter(c => c.func() == enum.item).map(c => c.body)
  if is-web() { html.elem("ol", attrs: (class: "callout"), items.map(i => html.elem("li", i)).join()) }
  else { grid(columns: (1.4em, 1fr), row-gutter: 0.9em, ..items.enumerate(start: 1).map(((n, i)) => (circled(str(n)), i)).flatten()) }
}

// 插图与视频。网页版的图片用相对路径引用，不嵌入页面。
#let pic(it, link-to: none) = context {
  if is-web() {
    let file = str(it.source).split("/").last()
    html.elem("figure", html.elem("img", attrs: (src: "figures/" + file, alt: it.at("alt", default: ""))))
  } else {
    let natural = measure(it)
    layout(size => {
      let w = calc.min(natural.width, size.width)
      let h = natural.height * (w / natural.width)
      let limit = 120mm.to-absolute()
      if h > limit { w = w * (limit / h) }
      block(width: 100%, align(center, { set image(width: w); it }))
    })
  }
}
#let video(url, loop: false, alt: none) = context {
  if is-web() {
    let attrs = if loop { (src: url, autoplay: "", muted: "", loop: "") } else { (src: url, controls: "", muted: "") }
    html.elem("figure", html.elem("video", attrs: attrs))
  } else { link(url)[（视频#if alt != none [：#alt]）] }
}
// 用 place 画成的图，宽高固定。web 是网页版的替代内容，写成函数，只在输出网页时求值。
#let drawing(width, height, web: none, body) = context {
  let canvas = box(width: width, height: height, body)
  if is-web() and web != none { web() }
  else if is-web() { html.elem("figure", html.frame(canvas)) } else { block(width: 100%, align(center, canvas)) }
}

// 提示框：note（默认）、warn、quiz。
#let aside(kind: "note", body) = context {
  if is-web() {
    let icon = (note: "info", warn: "exclamation", quiz: "question").at(kind)
    html.elem("aside", attrs: (class: "admn " + kind), {
      html.elem("span", attrs: (class: "icon", data-icon: icon))
      html.elem("div", body)
    })
  } else {
    let (sign, color) = (note: ("i", rgb("#19407c")), warn: ("!", rgb("#ba3925")), quiz: ("?", rgb("#19407c"))).at(kind)
    grid(columns: (2.2em, 1fr), align: (center + horizon, left),
      circle(radius: 0.75em, fill: color, inset: 0pt, align(center + horizon, text(fill: white, weight: "bold", sign))),
      block(stroke: (left: 0.5pt + luma(80%)), inset: (left: 0.9em, y: 0.3em), body))
  }
}
#let boxed(title: none, body) = context {
  if is-web() {
    html.elem("aside", attrs: (class: "block"), { if title != none { html.elem("div", attrs: (class: "title"), title) }; body })
  } else {
    block(width: 100%, inset: 1em, radius: 3pt, stroke: 0.5pt + luma(82%), fill: luma(96%), {
      if title != none { align(center, text(size: 1.15em, fill: rgb("#7a2518"), font: heiti-font, title)) }
      body
    })
  }
}
#let details(title: none, body) = context {
  if is-web() { html.elem("details", { html.elem("summary", title); body }) }
  else { block(width: 100%, inset: (left: 1em), stroke: (left: 1.5pt + rgb("#19407c")), { strong(title); parbreak(); body }) }
}
#let two-col(..cols) = context {
  if is-web() { html.elem("div", attrs: (class: "two-col"), cols.pos().map(c => html.elem("div", c)).join()) }
  else { grid(columns: (1fr,) * cols.pos().len(), column-gutter: 1em, ..cols.pos()) }
}

// ---- 链接 ----
//
// 指向已译文章的 matklad.github.io 链接改指本文集的译文：PDF 里跳到该文或该节，网页版跳到该文的页面。
// matklad-targets.json 记录各篇原文的小节锚点（按出现次序，第一个是标题）；有标签 <matklad-篇名-序号> 的
// 小节可以在 PDF 里直接跳到。增删文章时要同时改这个对照表。
#let matklad-targets = json("matklad-targets.json")
#let matklad-target(url) = {
  if type(url) != str { return none }
  let m = url.match(regex("^https://matklad\\.github\\.io/(\\d{4}/\\d\\d/\\d\\d/)?([\\w-]+?)(?:\\.html)?(?:#(.+))?$"))
  if m == none { return none }
  let (date, stem, fragment) = m.captures
  // 有一篇文章也叫 links，网站的“链接”页另取名 links-page。
  if date == none and stem == "links" { stem = "links-page" }
  if stem in matklad-targets { (stem, fragment) } else { none }
}
#let matklad-links(it) = {
  if type(it.dest) == label {
    // 对本篇小节或（在译者说明中）对别篇的引用。
    return context {
      if not is-web() { it }
      else if str(it.dest).trim("matklad-", at: start) in matklad-targets {
        html.elem("a", attrs: (href: str(it.dest).trim("matklad-", at: start) + ".html"), it.body)
      }
      else { html.elem("a", attrs: (href: "#" + str(it.dest)), it.body) }
    }
  }
  if type(it.dest) != str { return it }
  let found = matklad-target(it.dest)
  let bare = it.body.func() == text and it.body.text == it.dest.trim("mailto:", at: start)
  context {
    let titles = query(heading.where(level: 1).before(here()))
    let current = if titles.len() > 0 { titles.last().at("label", default: none) } else { none }
    let page = if found != none { "matklad-" + found.first() }
    // 指向本篇自己原页面的链接（原文出处，以及原页面上的互动部件）保持不变；指向别篇而小节已不存在的，改指全篇。
    let known = found != none and found.last() in matklad-targets.at(found.first())
    let target = if found != none and not known {
      if current != none and str(current) == page { none } else { (found.first(), none) }
    } else { found }
    if is-web() {
      let href = if target == none { it.dest } else { target.first() + ".html" + if target.last() != none { "#" + target.last() } }
      let attrs = (href: href)
      if bare { attrs.insert("class", "url") }
      html.elem("a", attrs: attrs, it.body)
    } else if target == none { it }
    else {
      let (stem, fragment) = target
      let place = label(page)
      if fragment != none {
        let i = matklad-targets.at(stem).position(id => id == fragment)
        if i != none and query(label(page + "-" + str(i))).len() > 0 { place = label(page + "-" + str(i)) }
      }
      if query(place).len() == 0 { it } else { link(place, it.body) }
    }
  }
}

// 网页版的整体设置，由 scripts/pages/build.py 套用。
#let web(body) = {
  set text(lang: "zh", font: ("Libertinus Serif", "Noto Sans CJK SC"))
  show emph: upright-han
  show link: matklad-links
  show raw.where(block: true): it => web-code(it)
  show align: it => it.body
  show quote.where(block: true): it => html.elem("figure", attrs: (class: "blockquote"), {
    html.elem("blockquote", it.body)
    if it.attribution != none { html.elem("figcaption", html.elem("cite", it.attribution)) }
  })
  show enum: it => {
    if it.numbering in ("1.", auto) { return it }
    let kind = str(it.numbering).first()
    html.elem("ol", attrs: (type: kind), it.children.map(c => html.elem("li", c.body)).join())
  }
  // 标题的标签改作 id，供本篇内的链接使用。
  show heading: it => {
    let id = it.at("label", default: none)
    html.elem("h" + str(it.level), attrs: if id == none { (:) } else { (id: str(id)) }, it.body)
  }
  body
}
