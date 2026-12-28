// 各章共用的记法与中文字体约定（字体约定与 ssa-cn/common.typ 相同；网页阅读器沿用 eac-cn 的样式类名）。
//
// 正文汉字用宋体（SimSun），强调、加粗与标题中的汉字用直立的黑体（SimHei）。两者都只有常规字重，
// Typst 不会伪造粗体，所以强调与加粗中的汉字看上去相同。所用字体见 README。
#let heiti-font = "SimHei"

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
// 正文中的程序片段（标识符、关键字等）。
#let tt(body) = raw(if type(body) == str { body } else { body.text })
// 小型大写（算法名、集合名等）。
#let sc(body) = smallcaps(body)

// 参考文献引用。正文写 #cr("dijkstra-1976")[Dijkstra 等, 1976]，链接到参考文献中的条目。
#let cr(key, body) = link(label("gc-ref-" + key), body)

// 原书页码标记：#op(20) 表示原书第 20 页从此处开始。PDF 在页边排出原书页码，网页版在行内以灰色小字标出；索引据此跳转。
#let op(n) = {
  [#metadata(n)#label("gc-op-" + str(n))]
  context if target() == "html" {
    html.elem("span", attrs: (id: "gc-op-" + str(n), class: "gc-op", "data-page": str(n)))[]
  } else {
    let p = here().position()
    box(place(dx: 170mm - p.x - 13mm, dy: -0.62em, text(size: 7pt, fill: luma(55%), style: "normal", weight: "regular", str(n))))
  }
}

// 伪代码。正文写 #alg("2.1", [标题], ```…```)；关键字加粗，/* … */ 注释排在行尾，行号同原书。
// start 为首行行号；breakable 用于一页排不下的长算法。
#let gc-keywords = regex("\b(if|else|return|for|each|in|not|while|atomic|shared|loop|continue|until|repeat|break|do|goto|to|local|coroutine)\b")
#let code-line(txt) = {
  show gc-keywords: it => text(weight: "bold", it)
  text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.84em, ligatures: false, txt)
}
#let comment-text(txt) = text(size: 0.9em, fill: rgb("#2a3f8f"), txt.split("`").enumerate().map(((i, s)) => if calc.odd(i) { raw(s) } else { s }).join())
// gap：行距。行数略多于一页的算法收紧行距，使它排在一页之内。
#let pseudo(code, first: 1, numbered: true, gap: 0.46em) = context {
  let web = target() == "html"
  let src = code.text.split("\n")
  let rows = src.enumerate().map(((i, l)) => {
    // 单独一个“~”表示不编号的空行：原书在此换页，没有空行，连排时须把两个过程隔开。
    if l == "~" { return ("", 0, "", none) }
    let trimmed = l.trim(" ", at: start)
    let indent = l.len() - trimmed.len()
    let at = trimmed.position("/*")
    let (c, m) = if at == none { (trimmed, none) } else { (trimmed.slice(0, at).trim(" ", at: end), trimmed.slice(at)) }
    (i + first - src.slice(0, i).filter(x => x == "~").len(), indent, c, m)
  })
  if web {
    html.elem("div", attrs: (class: "eac-algo gc-algo"), {
      for (n, indent, c, m) in rows {
        if c == "" and m == none {
          html.elem("div", attrs: (class: "algo-gap"))[]
        } else {
          html.elem("div", attrs: (class: "algo-line", style: "--indent:" + str(indent * 0.42)), {
            html.elem("span", attrs: (class: "gc-ln"), if numbered { str(n) } else { "" })
            if c != "" {
              html.elem("code", {
                show gc-keywords: it => html.elem("b", it)
                c
              })
            }
            if m != none { [ ]; html.elem("span", attrs: (class: "gc-cm"), comment-text(m)) }
          })
        }
      }
    })
  } else {
    block(width: 100%, breakable: true, inset: (x: 0.3em, y: if gap < 0.25em { 0.4em } else { 0.55em }), stroke: (y: 0.6pt + luma(40%)), {
      set align(left)
      set par(first-line-indent: 0pt, leading: 0.5em, spacing: 0.3em, justify: false)
      grid(
        columns: (1.6em, 1fr), column-gutter: 0.6em, row-gutter: gap,
        ..rows.map(((n, indent, c, m)) => (
          align(right, text(size: 0.6em, fill: luma(45%), if numbered { str(n) } else { "" })),
          pad(left: indent * 0.44em, {
            if c != "" { code-line(c) }
            if m != none { h(1fr); box(comment-text(m)) } else if c == "" { sym.zws }
          }),
        )).flatten(),
      )
    })
  }
}
#let gc-alg-block(num, caption, body, long: false) = [#show figure.caption: set align(center)
#set figure.caption(position: top)
#show figure: set block(breakable: long)
#figure(
  body,
  placement: if long { none } else { auto },
  caption: [算法 #num　#caption],
  kind: "gc-alg",
  numbering: none,
  supplement: none,
) #label("gc-alg-" + num)]
#let alg(num, caption, ..codes, start: 1) = {
  let cs = codes.pos()
  let lines = cs.map(c => if type(c) == content and c.func() == raw { c.text.split("\n").len() } else { 1 }).sum()
  gc-alg-block(num, caption, long: lines > 56, {
    for c in cs { if type(c) == content and c.func() == raw { pseudo(c, first: start, gap: if lines <= 44 or lines > 56 { 0.46em } else if lines <= 50 { 0.37em } else if lines <= 53 { 0.29em } else { 0.24em }) } else { c } }
  })
}
// 正文中不编号的代码片段。
#let codebox(code) = block(width: 100%, inset: (left: 1.2em), pseudo(code, numbered: false))

// 编号插图与表格；引用写 #fig-ref("2.1")、#tab-ref("1.1")、#alg-ref("2.1")。
#let gc-fig(num, caption, body) = [#figure(
  body,
  placement: auto,
  caption: [图 #num　#caption],
  numbering: none,
  supplement: none,
) #label("gc-fig-" + num)]
// 跨页插图的后半部分。
#let gc-fig-cont(num, caption, body) = figure(
  body,
  placement: auto,
  caption: [图 #num（续）　#caption],
  numbering: none,
  supplement: none,
)
#let gc-tab(num, caption, body) = [#set figure.caption(position: top)
#figure(
  body,
  placement: auto,
  caption: [表 #num　#caption],
  kind: "gc-tab",
  numbering: none,
  supplement: none,
) #label("gc-tab-" + num)]
#let fig-ref(num, sub: none) = link(label("gc-fig-" + num))[图 #num#if sub != none [(#sub)]]
#let tab-ref(num) = link(label("gc-tab-" + num))[表 #num]
#let alg-ref(num, sub: none) = link(label("gc-alg-" + num))[算法 #num#if sub != none [(#sub)]]
// 算法的行：#line-ref("2.2", "16-17")[第 16～17 行] 链接到该算法，网页版还会标出这些行。
#let line-ref(num, lines, body) = context {
  let to = link(label("gc-alg-" + num), body)
  if target() == "html" { html.elem("span", attrs: (class: "gc-lines", data-lines: lines), to) } else { to }
}
// 章节引用：#ch-ref(3) 排作“第 3 章”，#sec-ref("2.6") 排作“2.6 节”。
#let ch-ref(n) = link(label("gc-ch" + str(n)))[第 #n 章]
#let sec-ref(num) = link(label("gc-sec-" + num.replace(".", "-")))[#num 节]

// 带名目的条目（原书的 description 列表）。
#let item(name, body) = block(inset: (left: 1.6em), above: 0.8em, below: 0.8em, par(hanging-indent: 0em)[#h(-1.6em)*#name*　#body])
// 章末“需要考虑的问题”等处的引文。
#let quote-box(body) = block(width: 100%, inset: (x: 1.5em, y: 0.3em), body)

// 索引：#pg(20) 给出原书页码并链接到正文中相应的标记；范围写 #pg("20–23")。
// 某些原书页整页都是算法或插图，正文中没有它的标记，这时用 at 指明前面最近的标记。
#let pg(p, at: none) = {
  let first = if at != none { at } else if type(p) == int { p } else { p.split("–").at(0) }
  link(label("gc-op-" + str(first)), str(p))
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

// 术语表和索引的字母标题；网页版在开头另排一行字母，供跳转。prefix 区分两处的锚点。
#let letter-id(prefix, l) = "gc-" + prefix + "-" + if l == "符号" { "symbols" } else { lower(l) }
#let letter-mark(prefix, l, size: 1.1em, ..spacing) = context if target() == "html" {
  html.elem("p", attrs: (class: "gc-letter", id: letter-id(prefix, l)), strong(l))
} else {
  block(sticky: true, ..spacing, text(size: size, strong(l)))
}
#let letter-bar(prefix, letters) = context if target() == "html" {
  html.elem("nav", attrs: (class: "gc-letters", aria-label: "按字母跳转"), for l in letters {
    html.elem("a", attrs: (href: "#" + letter-id(prefix, l)), l)
  })
}

// 块的着色状态小方块（第 14 章）：w 空，g 灰，b 黑；多个字母表示从左到右各占一部分。
#let blk(s) = {
  let colors = (w: white, g: luma(65%), b: luma(12%))
  let pic = box(width: 7.6pt, height: 7.6pt, stroke: 0.5pt + luma(12%), stack(dir: ltr, ..s.clusters().map(c => rect(width: 7.6pt / s.len(), height: 7.6pt, fill: colors.at(c), stroke: none))))
  context if target() == "html" { box(html.frame(pic)) } else { box(baseline: 0.6pt, pic) }
}

// 带编号的公式：#eq("19.1", $…$)。
#let eq(num, body) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "gc-eq", id: "gc-eq-" + num.replace(".", "-")), {
      math.equation(block: true, body.body)
      html.elem("span", attrs: (class: "gc-eq-no"), "(" + num + ")")
    })
  } else {
    math.equation(block: true, numbering: _ => "(" + num + ")", number-align: right + horizon, body.body)
  }
}
// 公式引用：#eq-ref("6.1") 排作“(6.1)”。
#let eq-ref(num) = context {
  let id = "gc-eq-" + num.replace(".", "-")
  if target() == "html" { html.elem("a", attrs: (href: "#" + id), "(" + num + ")") }
  else { link(query(math.equation).find(e => e.block and type(e.numbering) == function and (e.numbering)(1) == "(" + num + ")").location())[(#num)] }
}
