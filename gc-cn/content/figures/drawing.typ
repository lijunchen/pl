// 矢量插图绘图基元（同 ssa-cn，末尾增加按路径字符串绘图的 pth 与 pic）。
// 缩放前的坐标单位均为 pt，所有图形保持原始纵横比。

#let fit(width, body) = layout(size => context {
  let factor = width * size.width / measure(body).width
  align(center, scale(factor * 100%, reflow: true, body))
})

#let canvas(w, h, body) = box(width: w * 1pt, height: h * 1pt, body)

// 统一封装：PDF 直接缩放至版心宽度，HTML 则按原始画布尺寸输出矢量帧。
#let diagram(w, h, body, width: 92%) = context {
  let pic = canvas(w, h, body)
  if target() == "html" {
    html.elem("div", attrs: (class: "eac-figure"), {
      set text(size: 11pt)
      html.frame(pic)
    })
  } else {
    fit(width, pic)
  }
}

#let at(x, y, body) = place(top + left, dx: x * 1pt, dy: y * 1pt, body)

#let label(x, y, body) = context {
  let size = measure(box(body))
  place(top + left, dx: x * 1pt - size.width / 2, dy: y * 1pt - size.height / 2, box(body))
}

#let offset(p, v, k) = (p.at(0) + k * v.at(0), p.at(1) + k * v.at(1))

#let direction(a, b) = {
  let (x, y) = (b.at(0) - a.at(0), b.at(1) - a.at(1))
  let length = calc.sqrt(x * x + y * y)
  if length == 0 { (1, 0) } else { (x / length, y / length) }
}

#let segment(a, b, pen: 0.65pt) = at(0, 0, line(
  start: a.map(x => x * 1pt),
  end: b.map(x => x * 1pt),
  stroke: pen,
))

#let head(tip, dir, pen: 0.65pt, size: 4.5, color: black) = {
  let base = offset(tip, dir, -size)
  let normal = (-dir.at(1), dir.at(0))
  for side in (-1, 1) {
    segment(tip, offset(base, normal, side * size * 0.42), pen: (thickness: pen, paint: color))
  }
}

#let arrow(a, b, gap: 0, dashed: false, double: false, triple: false, pen: 0.65pt, size: auto) = {
  let dir = direction(a, b)
  let start = offset(a, dir, gap)
  let tip = offset(b, dir, -gap)
  let shaft-pen = if triple { pen * 0.8 } else { pen }
  let shaft = if dashed {
    (thickness: shaft-pen, dash: if triple { (1.2pt, 1.2pt) } else { "dashed" })
  } else { shaft-pen }
  let normal = (-dir.at(1), dir.at(0))
  let head-size = if size == auto { if triple { 5 } else { 4.5 } } else { size }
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
  } else {
    segment(start, tip, pen: shaft)
  }
  head(tip, dir, pen: pen, size: head-size)
}

// 双向箭头。
#let bidir-arrow(a, b, gap: 0, pen: 0.65pt, size: 3.5) = {
  let dir = direction(a, b)
  let p1 = offset(a, dir, gap)
  let p2 = offset(b, dir, -gap)
  segment(p1, p2, pen: pen)
  head(p2, dir, pen: pen, size: size)
  head(p1, (-dir.at(0), -dir.at(1)), pen: pen, size: size)
}

// 弯曲箭头（二次贝塞尔曲线，bend > 0 向左法线弯曲）。
#let curved-arrow(a, b, bend: 15, gap: 0, dashed: false, pen: 0.65pt) = {
  let dir = direction(a, b)
  let start = offset(a, dir, gap)
  let tip = offset(b, dir, -gap)
  let mid = ((start.at(0) + tip.at(0)) / 2, (start.at(1) + tip.at(1)) / 2)
  let normal = (-dir.at(1), dir.at(0))
  let ctrl = offset(mid, normal, bend)
  let to-pt(p) = p.map(x => x * 1pt)
  let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
  at(0, 0, curve(stroke: st, curve.move(to-pt(start)), curve.quad(to-pt(ctrl), to-pt(tip))))
  head(tip, direction(ctrl, tip), pen: pen)
}

// 折线箭头（经过多个拐点，最后一段带箭头）。
#let poly-arrow(points, dashed: false, pen: 0.65pt) = {
  let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
  let to-pt(p) = p.map(x => x * 1pt)
  let elems = (curve.move(to-pt(points.first())),)
  for p in points.slice(1) {
    elems.push(curve.line(to-pt(p)))
  }
  at(0, 0, curve(stroke: st, ..elems))
  let n = points.len()
  head(points.at(n - 1), direction(points.at(n - 2), points.at(n - 1)), pen: pen)
}

// 状态圆环的自环（用于有限自动机 NFA / DFA）。
// angle 为自环朝向（0deg 向右，-90deg 向上，90deg 向下，180deg 向左）。
#let self-loop(cx, cy, r: 12, angle: -90deg, spread: 24deg, loop-dist: 24, label-body: none, label-offset: 6, pen: 0.65pt) = {
  let a1 = angle - spread
  let a2 = angle + spread
  let p1 = (cx + r * calc.cos(a1), cy + r * calc.sin(a1))
  let p2 = (cx + r * calc.cos(a2), cy + r * calc.sin(a2))
  let c1 = (cx + (r + loop-dist) * calc.cos(a1 - 12deg), cy + (r + loop-dist) * calc.sin(a1 - 12deg))
  let c2 = (cx + (r + loop-dist) * calc.cos(a2 + 12deg), cy + (r + loop-dist) * calc.sin(a2 + 12deg))
  let to-pt(p) = p.map(x => x * 1pt)
  at(0, 0, curve(stroke: pen, curve.move(to-pt(p1)), curve.cubic(to-pt(c1), to-pt(c2), to-pt(p2))))
  head(p2, direction(c2, p2), pen: pen, size: 4)
  if label-body != none {
    let lp = (cx + (r + loop-dist * 0.78 + label-offset) * calc.cos(angle), cy + (r + loop-dist * 0.78 + label-offset) * calc.sin(angle))
    label(lp.at(0), lp.at(1), label-body)
  }
}

// 有限自动机状态节点。
#let state(x, y, name, r: 12, accept: false, start: false, start-len: 16, fill: white, pen: 0.65pt) = {
  label(x, y, circle(radius: r * 1pt, fill: fill, stroke: pen))
  if accept {
    label(x, y, circle(radius: (r - 2.4) * 1pt, fill: none, stroke: pen * 0.9))
  }
  if start {
    arrow((x - r - start-len, y), (x - r, y), pen: pen)
  }
  label(x, y, name)
}

// 矩形节点（编译器阶段、AST 节点等）。
#let node-box(x, y, w, h, body, fill: luma(96%), radius: 3pt, pen: 0.65pt) = {
  at(x, y, rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: fill,
    stroke: pen,
    radius: radius,
    align(center + horizon, box(inset: 3pt, body)),
  ))
}

// 控制流图基本块（左上角坐标 x, y，含标题栏与代码区）。
#let cfg-block(x, y, w, h, header, body, header-h: 15, fill: white, header-fill: luma(92%), pen: 0.65pt) = {
  at(x, y, rect(width: w * 1pt, height: h * 1pt, fill: fill, stroke: pen, radius: 2pt))
  at(x, y, rect(
    width: w * 1pt,
    height: header-h * 1pt,
    fill: header-fill,
    stroke: pen,
    radius: (top: 2pt),
    align(center + horizon, text(size: 8.5pt, weight: "bold", header)),
  ))
  at(x + 4, y + header-h + 3, box(width: (w - 8) * 1pt, align(left, text(size: 8.2pt, body))))
}

// 垂直存储槽位栈（活动记录、数组布局、散列表等）。
#let mem-stack(x, y, w, cells, cell-h: 18, pen: 0.65pt) = {
  for (i, cell) in cells.enumerate() {
    let yy = y + i * cell-h
    let (content, fill-color) = if type(cell) == array { cell } else { (cell, white) }
    at(x, yy, rect(
      width: w * 1pt,
      height: cell-h * 1pt,
      fill: fill-color,
      stroke: pen,
      align(center + horizon, text(size: 8.5pt, content)),
    ))
  }
}

// 路径字符串绘图：指令 M x y（移动）、L x y（直线）、C x1 y1 x2 y2 x y（三次贝塞尔）、R x y w h（矩形）、Z（闭合）。
#let pth(fill, stroke, d) = {
  let elems = ()
  for seg in d.matches(regex("([MLCRZ])([^MLCRZ]*)")) {
    let (op, args) = seg.captures
    let v = args.split(" ").filter(s => s != "").map(s => float(s) * 1pt)
    if op == "M" { elems.push(curve.move((v.at(0), v.at(1)))) }
    else if op == "L" { elems.push(curve.line((v.at(0), v.at(1)))) }
    else if op == "C" { elems.push(curve.cubic((v.at(0), v.at(1)), (v.at(2), v.at(3)), (v.at(4), v.at(5)))) }
    else if op == "Z" { elems.push(curve.close(mode: "straight")) }
    else {
      let (x, y, w, h) = v
      elems += (curve.move((x, y)), curve.line((x + w, y)), curve.line((x + w, y + h)), curve.line((x, y + h)), curve.close(mode: "straight"))
    }
  }
  place(top + left, curve(fill: fill, stroke: stroke, ..elems))
}

// 图中文字：以 (x, y) 为中心（al 为 left／right 时以该侧中点为准）；宽度取自身宽度，比画布宽时也不折行。
#let lb(x, y, body, size: 8, al: center, w: auto, angle: 0deg, fill: black) = context {
  let it = text(size: size * 1pt, fill: fill, body)
  let b = if w == auto { box(width: measure(box(it)).width + 0.01pt, it) } else { box(width: w * 1pt, { set par(justify: false, leading: 0.55em); align(al, it) }) }
  let r = if angle == 0deg { b } else { rotate(angle, reflow: true, b) }
  let s = measure(r)
  let dx = if al == left { 0pt } else if al == right { s.width } else { s.width / 2 }
  place(top + left, dx: x * 1pt - dx, dy: y * 1pt - s.height / 2, r)
}
#let mono(body) = text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.85em, body)

// 插图封装：按原书版心（390pt 宽）的比例缩放。
#let pic(w, h, k: 1, body) = diagram(w, h, { set text(font: ("New Computer Modern", "SimSun"), lang: "zh"); body }, width: calc.min(100%, calc.max(w / 390 * 100%, 40%)) * k)
