#import "heiti.typ": upright-han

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

#let web(body) = {
  show box: keep-fill
  show emph: upright-han
  show strong: upright-han
  set text(lang: "zh", font: ("Libertinus Serif", "Noto Serif CJK SC"))
  show math.equation: set text(font: ("New Computer Modern Math", "Noto Serif CJK SC"))
  show math.equation: it => context {
    if target() != "html" { return it }
    let attrs = (class: "tapl-math")
    if not it.block {
      // An inline frame's bottom edge is the text baseline (Typst sizes it by the text's
      // edges). math-frame may pad it by `spill` below; lower the frame by that much so
      // the formula's baseline meets the text's.
      let spill = measure(math.equation(block: true, math.inline(it.body))).height - measure(it).height
      if spill > 0.5pt {
        attrs.insert("style", "vertical-align:-" + str(calc.round(spill / text.size, digits: 3)) + "em")
      }
    }
    html.elem(if it.block { "div" } else { "span" }, attrs: attrs, {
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
