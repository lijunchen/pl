// 各章共用的记法与中文字体约定（字体约定与 eac-cn/common.typ 相同；网页阅读器沿用 eac-cn 的样式类名）。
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

// 参考文献引用：#cite-ref(94) 排作 [94]，链接到参考文献中的条目。
#let cite-ref(..nums) = {
  "["
  nums.pos().map(n => link(label("ssa-ref-" + str(n)), str(n))).join(", ")
  "]"
}

// 伪代码算法：每行接受 (缩进层数, 内容) 元组，或 none 表示空行分隔。
// numbered: true 时在行首加原书的行号；三元组 (缩进层数, 内容, "-") 表示不编号的行（输入、输出、注释等）。
#let algo(numbered: false, ..lines) = context {
  let items = lines.pos()
  if target() == "html" {
    html.elem("div", attrs: (class: "eac-algo"), {
      let n = 0
      for line in items {
        if line == none or line == "" {
          html.elem("div", attrs: (class: "algo-gap"))[]
        } else {
          let (indent, body) = line.slice(0, 2)
          let num = numbered and line.len() == 2
          if num { n += 1 }
          html.elem("div", attrs: (class: "algo-line", style: "--indent:" + str(indent)),
            if num { [#text(size: 0.8em, fill: luma(45%))[#n]#h(0.6em)#body] } else { body })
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
        set par(first-line-indent: 0pt, leading: 0.65em, spacing: 0.35em, justify: false)
        set text(size: 0.93em)
        let n = 0
        let cells = ()
        for line in items {
          if line == none or line == "" {
            cells += ([], v(0.1em))
          } else {
            let (indent, body) = line.slice(0, 2)
            let num = numbered and line.len() == 2
            if num { n += 1 }
            cells += (
              if num { align(right, text(size: 0.8em, fill: luma(45%), str(n))) } else { [] },
              pad(left: indent * 1.3em, body),
            )
          }
        }
        grid(columns: (if numbered { 1.4em } else { 0em }, 1fr), column-gutter: if numbered { 0.6em } else { 0em }, row-gutter: 0.55em, ..cells)
      },
    )
  }
}

// 多栏并排图面板（用于 (a) / (b) 等子图）。
#let panels(cols: 2, widths: none, ..items) = context {
  if target() == "html" {
    let style = if widths != none {
      "--grid-cols:" + widths.map(w => "minmax(0, " + str(w) + "fr)").join(" ")
    } else {
      "--cols:" + str(cols)
    }
    html.elem(
      "div",
      attrs: (class: "eac-panels", style: style),
      items.pos().map(p => html.elem("div", attrs: (class: "eac-panel"), p)).join(),
    )
  } else {
    grid(
      columns: if widths != none { widths.map(w => w * 1fr) } else { (1fr,) * cols },
      gutter: 1em,
      align: bottom + center,
      ..items.pos(),
    )
  }
}

// 子图：内容与其下方的 (a) 说明。
#let sub(caption, body) = {
  body
  v(0.3em)
  align(center, text(size: 0.86em, caption))
}

// 编号图与编号算法。num 形如 "2.3"，引用时写 #fig-ref("2.3")／#alg-ref("3.1")。
#let ssa-fig(num, caption, body) = [#figure(
  body,
  placement: auto,
  caption: [图 #num　#caption],
  numbering: none,
  supplement: none,
) #label("ssa-fig-" + num)]
#let ssa-alg(num, caption, body) = [#show figure.caption: set align(left)
#set figure.caption(position: top)
#figure(
  body,
  placement: auto,
  caption: [算法 #num　#caption],
  numbering: none,
  supplement: none,
) #label("ssa-alg-" + num)]
#let fig-ref(num, sub: none) = link(label("ssa-fig-" + num))[图 #num#if sub != none [(#sub)]]
#let alg-ref(num) = link(label("ssa-alg-" + num))[算法 #num]

// 章首作者行。
#let authors(names) = block(above: -0.6em, below: 1.6em, text(size: 0.95em, fill: luma(30%), names))

// 原书在部分正文前留的“待补”（TODO）说明不译；原书引文框。
#let quote-box(body) = block(width: 100%, inset: (x: 1.5em, y: 0.3em), text(style: "italic", body))

// 不编号的过程／函数框（原书的 Procedure、Function），标题置顶。
#let ssa-proc(caption, body) = [#show figure.caption: set align(left)
#set figure.caption(position: top)
#figure(body, caption: caption, numbering: none, supplement: none)]

// 带编号的代码陈列（原书的 (6.1) 等），右侧为编号；引用写 #eq-ref("6.1")。
#let code-disp(num, body) = {
  let row = grid(
    columns: (1fr, auto, 1fr),
    align: (left, left, right + horizon),
    [], text(size: 0.9em, body), [(#num)],
  )
  [#figure(
    context if target() == "html" {
      html.elem("div", attrs: (class: "eac-figure"), html.frame(row))
    } else { row },
    kind: "ssa-code",
    supplement: none,
    numbering: none,
  ) #label("ssa-eq-" + num)]
}
#let eq-ref(num) = link(label("ssa-eq-" + num))[(#num)]

// 索引锚点：#ix("词条号/页码槽")，槽号后缀 a／b 表示页码范围的起止。不产生任何版面输出。
#let ix(key) = [#metadata(key)<ssa-ix>]
// 索引页码：收集词条 id 的全部锚点，按槽归并（范围写成 a–b），去重后按页码排序并链接到锚点。
// HTML 无页码，改列锚点所在的节号。
#let pg(id) = context {
  let marks = query(<ssa-ix>).filter(m => m.value.starts-with(str(id) + "/"))
  let slots = (:)
  for m in marks {
    let s = m.value.split("/").at(1).trim("a", at: end).trim("b", at: end)
    slots.insert(s, slots.at(s, default: ()) + (m.location(),))
  }
  let out = ()
  if target() == "html" {
    for (s, locs) in slots {
      for loc in locs {
        // 锚点之前最近的章（一级）或节（二级）标题；章引言中的锚点归到该章。
        let hs = query(selector(heading).before(loc)).filter(h => h.level <= 2)
        let h = if hs.len() > 0 { hs.last() } else { none }
        if h != none {
          let t = h.body.at("children", default: (h.body,)).at(0)
          let first = if t.has("text") { t.text.split("　").at(0) } else { "" }
          let num = if h.level == 1 { first.replace(" ", "").replace("第", "第 ").replace("章", " 章") } else { "§" + first }
          if first != "" and out.all(x => x.at(0) != num) { out.push((num, h.location())) }
        }
      }
    }
    out.map(((num, loc)) => link(loc, num)).join(", ")
  } else {
    for (s, locs) in slots {
      let ps = locs.map(l => counter(page).at(l).first()).sorted()
      let txt = if ps.first() == ps.last() { str(ps.first()) } else { str(ps.first()) + "–" + str(ps.last()) }
      if out.all(x => x.at(1) != txt) { out.push((ps.first(), txt, locs.first())) }
    }
    out.sorted(key: x => x.at(0)).map(((p, txt, loc)) => link(loc, txt)).join(", ")
  }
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
