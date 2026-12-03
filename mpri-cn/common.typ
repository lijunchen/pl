// 中文字体约定（与 tapl-cn/heiti.typ 相同）：正文宋体，凡需醒目之处用黑体。
// 强调与加粗中的汉字和中文标点用直立的黑体，西文沿用正文字体的斜体或粗体。
// 黑体与宋体用同一字号（通行做法），以保持每个字占满同样的方格。
// 正文宋体用 SemiBold（600）；其中的黑体强调用 Medium（500），加粗用 Bold（700）——
// 黑体在同一字重下显得比宋体重，这样三者轻重协调。
// 加粗处传入 weight: 400：strong 会在其上再加 300，得到 700。
// Noto Serif CJK SC SemiBold 与 Noto Sans CJK SC Medium 需另行安装（见 README），否则会就近改用其他字重。
// 正文宋体用 SemiBold（600），西文仍用常规字重：字重只加在宋体汉字与中文标点上。
// 黑体（标题、强调、加粗）不受影响，由各自的规则定字重。
#let cjk-text = regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”—…／]+")
#let song-weight(it) = context {
  // 只处理以宋体排的文字：代码（等宽黑体）、标题与强调（黑体）都不在此列。
  let fonts = lower(repr(text.font))
  if fonts.contains("noto serif cjk sc") and not fonts.contains("noto sans cjk sc") { text(weight: 600, it) } else { it }
}
#let upright-han(body, weight: 500) = {
  show regex("[\\p{Han}、。〈〉《》「」『』【】〔〕（）［］，．：；？！“”‘’—…]+"): it => context {
    if lower(repr(text.font)).contains("math") {
      it
    } else if target() == "html" {
      html.elem("span", attrs: (class: "heiti"), it)
    } else {
      text(font: "Noto Sans CJK SC", style: "normal", weight: weight, it)
    }
  }
  body
}

// 引理与推论在原书中共用一套编号，其他环境各自连续编号。

#let mk-thm(kind, body-style: "italic") = (name: none, body) => {
  let series = if kind == "推论" { "引理" } else { kind }
  let thm-counter = counter("thm-" + series)
  thm-counter.step()
  block(width: 100%, above: 1em, below: 1em, breakable: true, {
    strong[#kind #context thm-counter.display()]
    if name != none { strong[（#name）] }
    h(0.5em)
    set text(style: body-style)
    if body-style == "italic" { upright-han(body) } else { body }
  })
}
#let lemma = mk-thm("引理")
#let theorem = mk-thm("定理")
#let corollary = mk-thm("推论")
#let proposition = mk-thm("命题")
#let definition = mk-thm("定义", body-style: "normal")
#let remark = mk-thm("注记", body-style: "normal")
#let example = mk-thm("例", body-style: "normal")

// The standalone HTML reader resolves these links after all chapters are indexed.
#let chapter-pages = sys.inputs.at("mpri-chapters", default: "") == "true"
#let chapter-ref(id, mode, body) = html.elem("a", attrs: (
  "data-mpri-target": id, "data-mpri-mode": mode,
), body)

#let ex-counter = counter("exercise")
// #exercise(id: "foo")[...] is answered by #solution(id: "foo")[...].
#let exercise(id: none, name: none, auto-sol: true, body) = {
  ex-counter.step()
  block(width: 100%, above: 1.2em, below: 1.2em, breakable: true, {
    strong[习题 #context ex-counter.display()]
    if name != none { strong[（#name）] }
    if id != none { [#metadata(id)#label("ex-" + id)] }
    h(0.5em)
    emph(body)
    if auto-sol { h(1fr) }
    box({
      if id != none and auto-sol {
        context {
          let sols = query(label("sol-" + id))
          if sols.len() > 0 {
            let loc = sols.first().location()
            set text(size: 0.75em, style: "italic")
            link(loc, upright-han(
              if target() == "html" [（查看解答）] else [（解答见第 #loc.page() 页）]))
          } else if chapter-pages {
            chapter-ref("sol-" + id, "optional", upright-han[（查看解答）])
          }
        }
      }
      h(0.3em)
      box(width: 0.55em, height: 0.55em, stroke: 0.5pt)
    })
  })
}
#let solution(id: none, part: none, body) = block(width: 100%, above: 1.5em, below: 1.5em, breakable: true, {
  set par(first-line-indent: 0pt)
  block(below: 1em, text(size: 1.15em, weight: "bold", {
    [习题 ]
    context {
      let ex = query(label("ex-" + id))
      if ex.len() > 0 {
        let loc = ex.first().location()
        link(loc, str(ex-counter.at(loc).first()))
      } else if chapter-pages {
        chapter-ref("ex-" + id, "number", [])
      } else [?]
    }
    [ 的解答]
    if part != none [，#part]
    if part == none [#metadata(id)#label("sol-" + id)]
  }))
  body
  h(1fr)
  box(width: 0.55em, height: 0.55em, fill: black)
})
#let proof(name: none, body) = block(width: 100%, above: 1em, below: 1em, breakable: true,
  inset: (left: 1.2em, right: 1.2em, y: 0.5em),
  stroke: (left: 0.5pt + luma(120), right: 0.5pt + luma(120)), {
  set text(size: 0.95em)
  underline(if name == none [证明] else [证明（#name）])
  [：]
  body
})
// Author's working notes, rendered as in the original.
#let note(who, body) = text(fill: rgb("#1f3fd0"), weight: "bold")[XXX \[ #emph(who): #body \]]
// Displayed equation with a tag on the right margin.
#let tagged(tag, body) = block(width: 100%, above: 0.8em, below: 0.8em,
  grid(columns: (1fr, auto, 1fr), [], body, align(right, tag)))

// ---------------------------------------------------------------------------
// Inference rules.
//   #rule(name: "App", $prem_1$, $prem_2$, $concl$)
// Premises may themselves be rules (derivation trees).

#let rule-name(n) = text(font: ("New Computer Modern", "Noto Serif CJK SC"), size: 0.7em, fill: luma(90), smallcaps(n))
#let web-drawing(body) = context {
  if target() == "html" { html.elem("span", attrs: (class: "mpri-drawing"), html.frame(body)) } else { body }
}
#let rule(name: none, ..args) = {
  let a = args.pos()
  let concl = a.last()
  let prems = a.slice(0, a.len() - 1)
  let top = if prems.len() == 0 { none } else {
    grid(columns: prems.len(), column-gutter: 1.6em, align: bottom, ..prems)
  }
  web-drawing(box(baseline: 0.25em, context {
    let wb = measure(concl).width
    let wt = if top == none { 0pt } else { measure(top).width }
    let w = calc.max(wb, wt) + 0.4em
    let body = if top == none {
      box(width: w, align(center, concl))
    } else {
      stack(dir: ttb, spacing: 0.3em,
        box(width: w, align(center, top)),
        line(length: w, stroke: 0.45pt),
        box(width: w, align(center, concl)))
    }
    if name == none { body } else {
      if top == none {
        stack(dir: ttb, spacing: 0.3em, align(left, rule-name(name)), body)
      } else {
        grid(columns: 2, column-gutter: 0.3em, align: (right + bottom, bottom),
          stack(dir: ttb, rule-name(name), v(measure(concl).height + 0.2em)),
          body)
      }
    }
  }))
}
// A row of rules, bottom aligned, centered, wrapping when too wide.
#let rules(..rs, gutter: 2.5em) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "rule-row"),
      for r in rs.pos() { html.elem("div", r) })
  } else {
    align(center, block(above: 1em, below: 1em, {
      set par(justify: false, first-line-indent: 0pt, leading: 1.2em)
      rs.pos().join(h(gutter, weak: true))
    }))
  }
}
// Several rows of rules.
#let ruleblock(..rows) = context {
  if target() == "html" {
    for r in rows.pos() {
      html.elem("div", attrs: (class: "rule-row"),
        for item in r { html.elem("div", item) })
    }
  } else {
    align(center, block(above: 1em, below: 1em, {
      set par(justify: false, first-line-indent: 0pt)
      stack(dir: ttb, spacing: 1.2em, ..rows.pos().map(r => r.join(h(2.5em))))
    }))
  }
}

// Grammar display: rows of (lhs, "::=", rhs, comment)
#let grammar(..rows) = align(center, block(above: 1em, below: 1em,
  grid(columns: 4, column-gutter: 0.8em, row-gutter: 0.55em, align: (right, center, left, left),
    ..rows.pos().flatten())))

// ---------------------------------------------------------------------------
// Notations

#let dom = math.op(math.sans("dom"))
#let ftv = math.op(math.sans("ftv"))
#let fv = math.op(math.sans("fv"))
#let kw(s) = math.bold(math.upright(s))
#let tlet = math.sans("let")
#let tin = math.sans("in")
#let tsub(x, v) = $[#x |-> #v]$
#let sem(..xs) = $lr(⟦ #xs.pos().join($, $) ⟧)$
#let fresh = math.class("relation", "#")
#let sf(body) = text(font: "DejaVu Sans", size: 0.88em, body)

// Figures numbered per chapter.
#let fig(body, caption: none) = figure(body, caption: caption, kind: "fig", supplement: [图],
  numbering: n => numbering("1.1", counter(heading).get().first(), n))
// Previously defined material, shown in gray.
#let old(x) = text(fill: luma(150), x)
// Cross references to arbitrary anchors: #anchor("x") ... #pref("x") gives its page.
#let anchor(id) = [#metadata(id)#label(id)]
#let pref(id) = context {
  let r = query(label(id))
  if r.len() > 0 { let loc = r.first().location(); link(loc, if target() == "html" [此处] else [第 #loc.page() 页]) } else if chapter-pages { chapter-ref(id, "link", [此处]) } else [??]
}
#let details(id) = [#h(1fr) #box(text(size: 0.8em)[（证明细节见#pref(id)）])]

// Tiny diagram helper: place content and arrows on a canvas (coordinates in cm).
#let diagram(width, height, ..items) = web-drawing(box(width: width * 1cm, height: height * 1cm,
  items.pos().join()))
#let dnode(x, y, body) = context {
  let sz = measure(body)
  place(top + left, dx: x * 1cm - sz.width / 2, dy: y * 1cm - sz.height / 2, body)
}
#let darrow(x1, y1, x2, y2, paint: black, dash: none, label: none, lx: 0, ly: -0.3) = {
  let st = (paint: paint, thickness: 0.6pt, dash: dash)
  place(top + left, line(start: (x1 * 1cm, y1 * 1cm), end: (x2 * 1cm, y2 * 1cm), stroke: st))
  let dx = x2 - x1
  let dy = y2 - y1
  let n = calc.sqrt(dx * dx + dy * dy)
  let (ux, uy) = (dx / n, dy / n)
  let hx = x2 - 0.15 * ux
  let hy = y2 - 0.15 * uy
  place(top + left, line(start: (x2 * 1cm, y2 * 1cm), end: ((hx - 0.07 * uy) * 1cm, (hy + 0.07 * ux) * 1cm), stroke: (paint: paint, thickness: 0.6pt)))
  place(top + left, line(start: (x2 * 1cm, y2 * 1cm), end: ((hx + 0.07 * uy) * 1cm, (hy - 0.07 * ux) * 1cm), stroke: (paint: paint, thickness: 0.6pt)))
  if label != none { dnode((x1 + x2) / 2 + lx, (y1 + y2) / 2 + ly, text(size: 0.85em, label)) }
}
// Section header for an omitted proof, with an anchor that #details(id) points to.
#let proofsec(id, title) = block(above: 1.5em, below: 1em,
  text(size: 1.15em, weight: "bold", title) + anchor(id))

// 跨章节使用的标题样式与类型重建记号。
#let slide-hdr(body) = block(width: 100%, above: 1.1em, below: 0.5em, sticky: true, { set par(first-line-indent: 0pt); body })
#let tru = text(style: "normal", math.sans("true"))
#let fls = text(style: "normal", math.sans("false"))
#let gt = math.bold("t")
#let sch(x) = $lr(⦇ #x ⦈)$
