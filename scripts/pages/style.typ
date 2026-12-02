// Typst sizes an inline equation by its line box, so tall content such as a fraction
// spills outside the HTML frame and gets clipped. Pad the frame to the real ink height.
#let math-frame(it) = {
  if it.block { return html.frame(it) }
  let spill = measure(math.equation(block: true, math.inline(it.body))).height - measure(it).height
  html.frame(if spill > 0.5pt { box(inset: (y: spill), it) } else { it })
}

#let web(body) = {
  set text(lang: "zh", font: ("Libertinus Serif", "Noto Serif CJK SC"))
  show math.equation: it => context {
    if target() != "html" { return it }
    html.elem(if it.block { "div" } else { "span" }, attrs: (class: "tapl-math"), {
      html.elem(if it.block { "div" } else { "span" }, attrs: (class: "math-semantic"), it)
      html.elem(if it.block { "div" } else { "span" }, attrs: (class: "math-ink", "aria-hidden": "true"), math-frame(it))
    })
  }
  show columns: it => it.body
  show align: it => context {
    if target() == "html" { html.elem("div", attrs: (style: "text-align:center"), it.body) } else { it }
  }
  body
}

#let rule-row(..rules) = html.elem("div", attrs: (class: "rule-row"), rules.pos().join())
#let rule(judgment, name) = html.elem("div", attrs: (class: "inference"), [
  #html.elem("div", attrs: (class: "judgment"), judgment)
  #html.elem("span", attrs: (class: "rule-name"), name)
])


// Provide a finite page width for the book's native drawings inside HTML frames.
#import "figures/drawing.typ": fit
#let web-figure(width, body) = html.elem("div", attrs: (class: "tapl-figure"),
  html.frame(box(width: 448pt, fit(width, body))))
