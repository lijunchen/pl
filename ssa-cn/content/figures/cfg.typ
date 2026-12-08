// 控制流图一类插图的绘图基元：圆角基本块与块间连线（建立在 drawing.typ 之上）。
// 节点以中心坐标与宽高描述：nd(x, y, w, h)；坐标单位为 pt，y 轴向下。
#import "drawing.typ": *
#import "drawing.typ": head as drawing-head

#let nd(x, y, w, h) = (x: x, y: y, w: w, h: h)

// 节点边框上的锚点：n／s／e／w／ne／nw／se／sw，或相对中心的偏移 (dx, dy)。
#let anchor(n, a) = {
  if type(a) == array { return (n.x + a.at(0), n.y + a.at(1)) }
  let (hx, hy) = (n.w / 2, n.h / 2)
  let d = (
    n: (0, -hy), s: (0, hy), e: (hx, 0), w: (-hx, 0),
    ne: (hx, -hy), nw: (-hx, -hy), se: (hx, hy), sw: (-hx, hy), c: (0, 0),
  ).at(a)
  (n.x + d.at(0), n.y + d.at(1))
}

// 从节点中心射向 p 的射线与节点边框的交点。
#let border(n, p) = {
  let (dx, dy) = (p.at(0) - n.x, p.at(1) - n.y)
  if dx == 0 and dy == 0 { return (n.x, n.y) }
  let tx = if dx == 0 { 1e9 } else { (n.w / 2) / calc.abs(dx) }
  let ty = if dy == 0 { 1e9 } else { (n.h / 2) / calc.abs(dy) }
  let t = calc.min(tx, ty)
  (n.x + t * dx, n.y + t * dy)
}

// 竖排的若干行（代码或公式），左对齐。
#let lines(..ls, size: 8pt) = {
  set par(leading: 0.42em, spacing: 0.42em, first-line-indent: 0pt, justify: false)
  set text(size: size)
  ls.pos().join(linebreak())
}

// 圆角基本块。内容比框宽时，框以中心为准自动加宽，避免折行。
#let bb(n, body, radius: 3.5pt, fill: white, pen: 0.6pt, dashed: false, al: left, inset: 3.5pt) = context {
  let need = measure(body).width / 1pt + 2 * inset / 1pt + 1
  let w = calc.max(n.w, need)
  at(
    n.x - w / 2, n.y - n.h / 2,
    rect(width: w * 1pt, height: n.h * 1pt, radius: radius, fill: fill,
      stroke: if dashed { (thickness: pen, dash: "dashed") } else { pen },
      inset: (x: inset, y: 1pt), align(al + horizon, body)),
  )
}

// 按原书的绝对尺寸排图（译本版心约 374pt，原书约 345pt，故放大 8%）；容器较窄时缩小以适应。
// grow：(左, 上, 右, 下) 各向外扩的余量，用于收纳超出原画布的曲线或文字，以免越出版心。
#let fig(w, h, body, scale: 1, grow: (0, 0, 0, 0)) = context {
  let (gl, gt, gr, gb) = grow
  let (w, h) = (w + gl + gr, h + gt + gb)
  let pic = canvas(w, h, place(top + left, dx: gl * 1pt, dy: gt * 1pt, body))
  if target() == "html" {
    html.elem("div", attrs: (class: "eac-figure"), {
      set text(size: 11pt)
      html.frame(pic)
    })
  } else {
    layout(size => {
      let factor = calc.min(1.08 * scale, size.width / (w * 1pt))
      align(center, std.scale(factor * 100%, reflow: true, pic))
    })
  }
}

// 无边框的文字节点。
#let tn(n, body) = label(n.x, n.y, body)

// 圆形节点（图论中的顶点）。
#let cn(n, body, fill: white, pen: 0.6pt) = {
  label(n.x, n.y, circle(radius: n.w / 2 * 1pt, fill: fill, stroke: pen))
  label(n.x, n.y, body)
}

// 节点间连线。from／to 为锚点名、偏移或 auto（沿两中心连线与边框求交）。
// bend 非零时画二次曲线；via 给出折线拐点。
#let edge(a, b, from: auto, to: auto, bend: 0, via: (), dashed: false, pen: 0.6pt, head: true, gap: 0) = {
  let p = if from == auto { none } else { anchor(a, from) }
  let q = if to == auto { none } else { anchor(b, to) }
  if via.len() > 0 {
    let p = if p == none { border(a, via.first()) } else { p }
    let q = if q == none { border(b, via.last()) } else { q }
    if head { poly-arrow((p, ..via, q), dashed: dashed, pen: pen) } else {
      let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
      at(0, 0, curve(stroke: st, curve.move(p.map(x => x * 1pt)), ..(..via, q).map(v => curve.line(v.map(x => x * 1pt)))))
    }
  } else {
    let p = if p == none { border(a, if q == none { (b.x, b.y) } else { q }) } else { p }
    let q = if q == none { border(b, p) } else { q }
    if bend != 0 { curved-arrow(p, q, bend: bend, gap: gap, dashed: dashed, pen: pen) }
    else if head { arrow(p, q, gap: gap, dashed: dashed, pen: pen, size: 3.6) }
    else { segment(p, q, pen: if dashed { (thickness: pen, dash: "dashed") } else { pen }) }
  }
}

// 以左上角坐标描述的节点（便于照原图量取的坐标）。
#let bx(x, y, w, h) = nd(x + w / 2, y + h / 2, w, h)

// 三次贝塞尔曲线箭头（照原图量取的四个控制点）。
#let cubic-arrow(p0, c1, c2, p3, dashed: false, pen: 0.6pt, head: true, color: black) = {
  let to-pt(p) = p.map(x => x * 1pt)
  let st = (thickness: pen, paint: color, dash: if dashed { "dashed" } else { none })
  at(0, 0, curve(stroke: st, curve.move(to-pt(p0)), curve.cubic(to-pt(c1), to-pt(c2), to-pt(p3))))
  if head { drawing-head(p3, direction(c2, p3), pen: pen, size: 3.6, color: color) }
}

// 折线（可带圆角之外的直角拐点），末段带箭头。
#let path-arrow(..pts, dashed: false, pen: 0.6pt, head: true, color: black) = {
  let points = pts.pos()
  let st = (thickness: pen, paint: color, dash: if dashed { "dashed" } else { none })
  let to-pt(p) = p.map(x => x * 1pt)
  at(0, 0, curve(stroke: st, curve.move(to-pt(points.first())), ..points.slice(1).map(p => curve.line(to-pt(p)))))
  if head { drawing-head(points.last(), direction(points.at(-2), points.last()), pen: pen, size: 3.6, color: color) }
}

// 照原图坐标画的直线箭头（可虚线、着色）；ox、oy 为整体平移量。
#let sa(x1, y1, x2, y2, ox: 0, oy: 0, dashed: false, color: black, pen: 0.55pt, head: true) = {
  let p = (x1 + ox, y1 + oy)
  let q = (x2 + ox, y2 + oy)
  let st = (thickness: pen, paint: color, dash: if dashed { "dashed" } else { none })
  at(0, 0, line(start: p.map(v => v * 1pt), end: q.map(v => v * 1pt), stroke: st))
  if head {
    let d = direction(p, q)
    let base = offset(q, d, -3.6)
    let nrm = (-d.at(1), d.at(0))
    for side in (-1, 1) {
      at(0, 0, line(start: q.map(v => v * 1pt), end: offset(base, nrm, side * 1.5).map(v => v * 1pt), stroke: (thickness: pen, paint: color)))
    }
  }
}

// 无箭头的折线（着色）。
#let polyline(..pts, color: black, pen: 0.6pt, dashed: false) = {
  let points = pts.pos()
  at(0, 0, curve(stroke: (thickness: pen, paint: color, dash: if dashed { "dashed" } else { none }),
    curve.move(points.first().map(v => v * 1pt)), ..points.slice(1).map(p => curve.line(p.map(v => v * 1pt)))))
}

// 子图说明文字（置于图下）。
#let subcap(x, y, body) = label(x, y, text(size: 8pt, body))
