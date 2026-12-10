#import "heiti.typ": upright-han, natural-delims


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

#let web(body) = {
  show box: keep-fill
  show emph: upright-han
  show strong: upright-han
  set text(lang: "zh", font: ("Libertinus Serif", "Noto Sans CJK SC"))
  // Chinese inside formulas and figures matches the page, which is set in the system sans.
  show math.equation: set text(font: ("New Computer Modern Math", "Noto Sans CJK SC"))
  show math.lr: natural-delims
  show math.equation: it => context {
    if target() != "html" { return it }
    let attrs = (class: "tapl-math")
    if not it.block {
      let style = baseline-style(below-of(it))
      if style != none { attrs.insert("style", style) }
    }
    html.elem(if it.block { "div" } else { "span" }, attrs: attrs, {
      html.elem(if it.block { "div" } else { "span" }, attrs: (class: "math-semantic"), it)
      html.elem(if it.block { "div" } else { "span" }, attrs: (class: "math-ink", "aria-hidden": "true"), math-frame(it))
    })
  }
  show columns: it => it.body
  show pad: it => context {
    if target() == "html" { html.elem("div", attrs: (style: "padding-inline: 2em"), it.body) } else { it }
  }
  show align: it => context {
    if target() != "html" { return it }
    let x = it.alignment.x
    let ta = if x == right { "right" } else if x == left { "left" } else { "center" }
    html.elem("div", attrs: (style: "text-align:" + ta), it.body)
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
