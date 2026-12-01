// Compile the chapters together so Typst resolves counters and references globally.
#set text(lang: "zh", font: ("Libertinus Serif", "Noto Serif CJK SC"))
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
#show math.equation: it => context {
  if target() != "html" { return it }
  let tag = if it.block { "div" } else { "span" }
  html.elem(tag, attrs: (class: "tapl-math"), {
    html.elem(tag, attrs: (class: "math-semantic"), it)
    html.elem(tag, attrs: (class: "math-ink", "aria-hidden": "true"), html.frame(it))
  })
}
