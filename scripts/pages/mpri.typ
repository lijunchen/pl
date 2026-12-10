#import "common.typ": upright-han, natural-delims
#set text(lang: "zh", font: ("Libertinus Serif", "Noto Sans CJK SC"))
#show emph: upright-han
#show strong: upright-han
#set heading(numbering: "1.1.1")
#show heading.where(level: 4): set heading(numbering: none)
#show heading.where(level: 1): it => {
  counter(figure.where(kind: "fig")).update(0)
  counter(footnote).update(0)
  it
}
#show align: it => context {
  if target() != "html" { return it }
  let x = it.alignment.x
  let ta = if x == right { "right" } else if x == left { "left" } else { "center" }
  html.elem("div", attrs: (style: "text-align:" + ta), it.body)
}
#show pad: it => context {
  if target() == "html" { html.elem("div", attrs: (style: "padding-inline: 2em"), it.body) } else { it }
}
#show grid: it => context {
  if target() != "html" { return it }
  let cols = if type(it.columns) == int { it.columns } else { it.columns.len() }
  html.elem("div", attrs: (class: "mpri-grid", style: "--cols:" + str(cols)), {
    for cell in it.children { html.elem("div", cell.body) }
  })
}
#show stack: it => context {
  if target() == "html" { html.frame(it) } else { it }
}
// Lower an inline HTML frame so the formula's baseline meets the text baseline. An inline
// equation's frame ends at the baseline; math-frame pads it below by below-of (and the
// highlight box by its own inset), so shift it down by exactly that much.
#let baseline-style(pad) = if pad > 0.5pt { "vertical-align:-" + str(calc.round(pad / text.size, digits: 3)) + "em" } else { none }
#let spill-of(it) = {
  let spill = measure(math.equation(block: true, math.inline(it.body))).height - measure(it).height
  if spill > 0.5pt { spill } else { 0pt }
}
// Room kept below an inline frame's baseline so subscripts and descenders are not clipped
// (the frame otherwise ends exactly at the baseline).
#let below-of(it) = calc.max(spill-of(it), 0.3em.to-absolute())
// Typst sizes an inline equation by its line box, so tall content such as a fraction
// spills outside the HTML frame and gets clipped. Pad the frame to the real ink height.
#let math-frame(it) = context {
  if it.block { return html.frame(it) }
  html.frame(box(inset: (top: spill-of(it), bottom: below-of(it)), it))
}
// Typst's HTML export drops a box's fill; keep it as a highlight the theme can recolor.
#let keep-fill(it) = context {
  if target() != "html" or it.fill == none { return it }
  if it.body != none and it.body.func() == math.equation and not it.body.block {
    // Pad the inline equation to its full ink height inside the highlight, then lower the
    // frame by the padding below its baseline.
    let eq = it.body
    let spill = spill-of(eq)
    let inset = if type(it.inset) == dictionary { it.inset } else { (bottom: it.inset) }
    let below = inset.at("bottom", default: inset.at("y", default: inset.at("rest", default: 0pt)))
    let below = if below == auto { 0pt } else { measure(box(height: below)).height }
    let attrs = (class: "tapl-math")
    let style = baseline-style(below-of(eq) + below)
    if style != none { attrs.insert("style", style) }
    return html.elem("span", attrs: attrs, {
      html.elem("span", attrs: (class: "math-semantic"), eq)
      html.elem("span", attrs: (class: "math-ink", "aria-hidden": "true"),
        html.frame(box(fill: it.fill, inset: it.inset, box(inset: (top: spill, bottom: below-of(eq)), eq))))
    })
  }
  html.elem("span", attrs: (class: "hl", style: "--hl:" + it.fill.to-hex()), it.body)
}
#show box: keep-fill
// Chinese inside formulas and figures matches the page, which is set in the system sans.
#show math.equation: set text(font: ("New Computer Modern Math", "Noto Sans CJK SC"))
#show math.lr: natural-delims
#show math.equation: it => context {
  if target() != "html" { return it }
  let tag = if it.block { "div" } else { "span" }
  let attrs = (class: "tapl-math")
  if not it.block {
    let style = baseline-style(below-of(it))
    if style != none { attrs.insert("style", style) }
  }
  html.elem(tag, attrs: attrs, {
    html.elem(tag, attrs: (class: "math-semantic"), it)
    html.elem(tag, attrs: (class: "math-ink", "aria-hidden": "true"), math-frame(it))
  })
}

// Export the final counters and local targets beside the chapter body.
// Typst assigns native HTML IDs to destinations reached by a link.
#let series = ("exercise", "thm-引理", "thm-定理", "thm-命题", "thm-定义", "thm-注记", "thm-例")
#let initial = json(bytes(sys.inputs.at("counts")))
#counter(heading).update(int(sys.inputs.at("chapter")) - 1)
#for key in series { counter(key).update(initial.at(key, default: 0)) }

#import "common.typ": chapter-ref
#show ref: it => context {
  if query(it.target).len() > 0 { return it }
  let mode = if it.supplement == none { "number" } else { "ref" }
  chapter-ref(str(it.target), mode, [])
}
#show link: it => context {
  if type(it.dest) == label and query(it.dest).len() == 0 {
    chapter-ref(str(it.dest), "link", it.body)
  } else { it }
}

#let chapter-index() = context {
  let counts = (:)
  for key in series { counts.insert(key, counter(key).final().first()) }
  html.elem("aside", attrs: ("data-mpri-counts": json.encode(counts)), {
    for it in query(selector(heading).or(figure, metadata)) {
      if not it.has("label") { continue }
      let id = str(it.label)
      let loc = it.location()
      let num = if it.func() == heading and it.numbering != none {
        numbering(it.numbering, ..counter(heading).at(loc))
      } else if it.func() == figure and it.numbering != none {
        numbering("1.1", counter(heading).at(loc).first(), counter(figure.where(kind: it.kind)).at(loc).first())
      } else if id.starts-with("ex-") {
        str(counter("exercise").at(loc).first())
      } else { "" }
      let prefix = if it.func() == figure { "图" } else { "节" }
      html.elem("span", attrs: ("data-id": id, "data-number": num, "data-prefix": prefix), link(loc)[·])
    }
  })
}
