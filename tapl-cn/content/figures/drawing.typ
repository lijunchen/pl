// Coordinates are in points before scaling. Each diagram keeps its aspect ratio.
#let fit(width, body) = layout(size => context {
  let factor = width * size.width / measure(body).width
  align(center, scale(factor * 100%, reflow: true, body))
})

#let canvas(w, h, body) = box(width: w * 1pt, height: h * 1pt, body)
#let at(x, y, body) = place(top + left, dx: x * 1pt, dy: y * 1pt, body)
#let label(x, y, body) = context {
  let size = measure(box(body))
  place(top + left, dx: x*1pt - size.width/2, dy: y*1pt - size.height/2, box(body))
}
#let offset(p, v, k) = (p.at(0) + k * v.at(0), p.at(1) + k * v.at(1))
#let direction(a, b) = {
  let (x, y) = (b.at(0) - a.at(0), b.at(1) - a.at(1))
  let length = calc.sqrt(x*x + y*y)
  (x/length, y/length)
}
#let segment(a, b, pen: 0.65pt) = at(0, 0, line(
  start: a.map(x => x * 1pt), end: b.map(x => x * 1pt), stroke: pen,
))
#let head(tip, dir, pen: 0.65pt, size: 4) = {
  let base = offset(tip, dir, -size)
  let normal = (-dir.at(1), dir.at(0))
  for side in (-1, 1) {
    segment(tip, offset(base, normal, side * size * 0.42), pen: pen)
  }
}
#let arrow(a, b, gap: 0, dashed: false, double: false, triple: false, pen: 0.65pt) = {
  let dir = direction(a, b)
  let start = offset(a, dir, gap)
  let tip = offset(b, dir, -gap)
  let shaft-pen = if triple { pen * 0.8 } else { pen }
  let shaft = if dashed {
    (thickness: shaft-pen, dash: if triple { (1.2pt, 1.2pt) } else { "dashed" })
  } else { shaft-pen }
  let normal = (-dir.at(1), dir.at(0))
  if triple {
    let sep = 1.25
    segment(start, offset(tip, dir, -0.4), pen: shaft)
    for side in (-1, 1) {
      segment(offset(start, normal, side * sep), offset(offset(tip, dir, -sep / 0.42), normal, side * sep), pen: shaft)
    }
  } else if double {
    for side in (-1, 1) {
      segment(offset(start, normal, side), offset(offset(tip, dir, -2), normal, side), pen: shaft)
    }
  } else { segment(start, tip, pen: shaft) }
  head(tip, dir, pen: pen, size: if triple { 5 } else { 4 })
}
