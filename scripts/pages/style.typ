#import "@preview/shiroa-starlight:0.4.0": starlight
#let web(title, body) = {
  show: starlight.with(include "book.typ", title: title)
  set text(lang: "zh", font: ("Libertinus Serif", "Noto Serif CJK SC"))
  show math.equation: it => context {
    if target() != "html" { return it }
    html.elem(if it.block { "div" } else { "span" }, attrs: (class: "tapl-math"), {
      html.elem(if it.block { "div" } else { "span" }, attrs: (class: "math-semantic"), it)
      html.elem(if it.block { "div" } else { "span" }, attrs: (class: "math-ink", "aria-hidden": "true"), html.frame(it))
    })
  }
  show columns: it => it.body
  show align: it => context {
    if target() == "html" { html.elem("div", attrs: (style: "text-align:center"), it.body) } else { it }
  }
  show footnote: it => context {
    let n = str(counter(footnote).at(it.location()).first())
    html.elem("sup", html.elem("a", attrs: (href: "#note-" + n, id: "ref-" + n), n))
  }
  body
  context {
    let notes = query(footnote)
    if notes.len() > 0 {
      heading(level: 2)[注释]
      for (i,n) in notes.enumerate() {
        let num = str(i+1)
        html.elem("p", attrs: (id: "note-" + num), [
          #html.elem("a", attrs: (href: "#ref-" + num), num)　#n.body
        ])
      }
    }
  }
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
