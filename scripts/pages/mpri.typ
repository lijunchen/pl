#import "common.typ": upright-han
#set text(lang: "zh", font: ("Libertinus Serif", "Noto Serif CJK SC"))
#show emph: upright-han
#show strong: upright-han
#set heading(numbering: "1.1.1")
#show heading.where(level: 4): set heading(numbering: none)
#show heading.where(level: 1): it => {
  counter(figure.where(kind: "fig")).update(0)
  counter(footnote).update(0)
  it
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
// Typst sizes an inline equation by its line box, so tall content such as a fraction
// spills outside the HTML frame and gets clipped. Pad the frame to the real ink height.
#let math-frame(it) = {
  if it.block { return html.frame(it) }
  let spill = measure(math.equation(block: true, math.inline(it.body))).height - measure(it).height
  html.frame(if spill > 0.5pt { box(inset: (y: spill), it) } else { it })
}
// Typst's HTML export drops a box's fill; keep it as a highlight the theme can recolor.
#let keep-fill(it) = context {
  if target() != "html" or it.fill == none { return it }
  if it.body != none and it.body.func() == math.equation and not it.body.block {
    // An inline frame is only a line tall; lay the body out as a block so the fill covers all of it.
    let full = math.equation(block: true, math.inline(it.body.body))
    return html.elem("span", attrs: (class: "tapl-math"), {
      html.elem("span", attrs: (class: "math-semantic"), it.body)
      html.elem("span", attrs: (class: "math-ink", "aria-hidden": "true"),
        html.frame(box(fill: it.fill, inset: it.inset, full)))
    })
  }
  html.elem("span", attrs: (class: "hl", style: "--hl:" + it.fill.to-hex()), it.body)
}
#show box: keep-fill
#show math.equation: it => context {
  if target() != "html" { return it }
  let tag = if it.block { "div" } else { "span" }
  html.elem(tag, attrs: (class: "tapl-math"), {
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
