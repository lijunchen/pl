#import "drawing.typ": *

// 第 14 章第 1 部分（14.1–14.3 节，PDF pp. 739–761 / 原书 pp. 713–735）矢量插图。

#let _ch14-p1-lbl(s) = text(size: 8.0pt, s)
#let _ch14-p1-sm(s) = text(size: 7.2pt, s)
#let _ch14-p1-zh(s) = text(font: "Noto Sans CJK SC", size: 7.8pt, s)

// 圆角折线（可带可选终点箭头，内拐点用二次贝塞尔平滑圆角）。
#let _ch14-p1-round-poly(
  points,
  r: 6,
  dashed: false,
  pen: 0.6pt,
  size: 3.4,
  with-head: true,
) = {
  let n = points.len()
  if n < 2 { return }
  let to-pt(p) = p.map(v => v * 1pt)
  let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
  if n == 2 {
    if with-head {
      arrow(points.at(0), points.at(1), dashed: dashed, pen: pen, size: size)
    } else {
      segment(points.at(0), points.at(1), pen: st)
    }
    return
  }
  let elems = (curve.move(to-pt(points.first())),)
  for i in range(1, n - 1) {
    let p-prev = points.at(i - 1)
    let p-cur = points.at(i)
    let p-next = points.at(i + 1)
    let dx1 = p-cur.at(0) - p-prev.at(0)
    let dy1 = p-cur.at(1) - p-prev.at(1)
    let l1 = calc.sqrt(dx1 * dx1 + dy1 * dy1)
    let dx2 = p-next.at(0) - p-cur.at(0)
    let dy2 = p-next.at(1) - p-cur.at(1)
    let l2 = calc.sqrt(dx2 * dx2 + dy2 * dy2)
    let rr = calc.min(r, l1 / 2.1, l2 / 2.1)
    let d1 = direction(p-prev, p-cur)
    let d2 = direction(p-cur, p-next)
    let q1 = offset(p-cur, d1, -rr)
    let q2 = offset(p-cur, d2, rr)
    elems.push(curve.line(to-pt(q1)))
    elems.push(curve.quad(to-pt(p-cur), to-pt(q2)))
  }
  elems.push(curve.line(to-pt(points.last())))
  at(0, 0, curve(stroke: st, ..elems))
  if with-head {
    head(points.at(n - 1), direction(points.at(n - 2), points.at(n - 1)), pen: pen, size: size)
  }
}

// 绘制小正方形 / 三角形数据点标记（用于图 14.1）。
#let _ch14-p1-square(cx, cy, s: 3.4, fill: luma(55%)) = {
  at(cx - s / 2, cy - s / 2, rect(width: s * 1pt, height: s * 1pt, fill: fill, stroke: none))
}

#let _ch14-p1-triangle(cx, cy, r: 2.3, fill: black) = {
  let p1 = (cx * 1pt, (cy - r) * 1pt)
  let p2 = ((cx - r * 0.92) * 1pt, (cy + r * 0.72) * 1pt)
  let p3 = ((cx + r * 0.92) * 1pt, (cy + r * 0.72) * 1pt)
  at(0, 0, polygon(fill: fill, stroke: none, p1, p2, p3))
}

// ---------------------------------------------------------------------------
// 图 14.1（原书 p. 716）：一个 JAVA 应用程序的可扩展性
// ---------------------------------------------------------------------------
#let _ch14-p1-plot(
  xmin,
  xmax,
  ymin,
  ymax,
  xticks,
  yticks,
  pts-nojit,
  pts-jit,
) = diagram(228, 170, width: 98%, {
  let x0 = 40
  let y0 = 10
  let pw = 176
  let ph = 126
  let to-px(x, y) = (
    x0 + (x - xmin) / (xmax - xmin) * pw,
    y0 + ph - (y - ymin) / (ymax - ymin) * ph,
  )

  // 坐标轴外框
  at(x0, y0, rect(width: pw * 1pt, height: ph * 1pt, fill: white, stroke: 0.65pt))

  // X 轴刻度与标签
  for xt in xticks {
    let px = to-px(xt, ymin).at(0)
    segment((px, y0 + ph), (px, y0 + ph - 3.2), pen: 0.5pt)
    segment((px, y0), (px, y0 + 3.2), pen: 0.5pt)
    label(px, y0 + ph + 8, _ch14-p1-sm(str(xt)))
  }

  // Y 轴刻度与标签
  for (yt, lbl-str) in yticks {
    let py = to-px(xmin, yt).at(1)
    segment((x0, py), (x0 + 3.2, py), pen: 0.5pt)
    segment((x0 + pw, py), (x0 + pw - 3.2, py), pen: 0.5pt)
    label(x0 - 11, py, align(right, box(width: 18pt, _ch14-p1-sm(lbl-str))))
  }

  // 坐标轴标题
  label(x0 + pw / 2, y0 + ph + 22, _ch14-p1-zh("ILOC 输入规模（千条操作）"))
  label(10, y0 + ph / 2, rotate(-90deg, reflow: true, _ch14-p1-zh("秒")))

  // 折线：No JIT（灰色 + 方块）
  let nojit-px = pts-nojit.map(p => to-px(p.at(0), p.at(1)))
  for i in range(nojit-px.len() - 1) {
    segment(nojit-px.at(i), nojit-px.at(i + 1), pen: 0.7pt + luma(55%))
  }
  for p in nojit-px {
    _ch14-p1-square(p.at(0), p.at(1))
  }

  // 折线：JIT（黑色 + 三角形）
  let jit-px = pts-jit.map(p => to-px(p.at(0), p.at(1)))
  for i in range(jit-px.len() - 1) {
    segment(jit-px.at(i), jit-px.at(i + 1), pen: 0.7pt + black)
  }
  for p in jit-px {
    _ch14-p1-triangle(p.at(0), p.at(1))
  }

  // 左上角图例框
  let lx = x0 + 6
  let ly = y0 + 6
  at(lx, ly, rect(width: 56pt, height: 24pt, fill: white, stroke: 0.5pt))
  segment((lx + 5, ly + 7.5), (lx + 21, ly + 7.5), pen: 0.7pt + luma(55%))
  _ch14-p1-square(lx + 13, ly + 7.5)
  label(lx + 39, ly + 7.5, _ch14-p1-sm("无 JIT"))

  segment((lx + 5, ly + 17.5), (lx + 21, ly + 17.5), pen: 0.7pt + black)
  _ch14-p1-triangle(lx + 13, ly + 17.5)
  label(lx + 39, ly + 17.5, _ch14-p1-sm("JIT"))
})

#let ch14-p1-fig-14-1-a = _ch14-p1-plot(
  -8,
  140,
  -0.5,
  10.6,
  (0, 20, 40, 60, 80, 100, 120, 140),
  ((0, "0"), (2, "2"), (4, "4"), (6, "6"), (8, "8"), (10, "10")),
  ((1, 0.145), (2, 0.205), (4, 0.365), (8, 0.650), (16, 1.225), (32, 2.40), (64, 4.76), (128, 9.42)),
  ((1, 0.305), (2, 0.365), (4, 0.485), (8, 0.610), (16, 0.795), (32, 0.94), (64, 1.16), (128, 1.50)),
)

#let ch14-p1-fig-14-1-b = _ch14-p1-plot(
  -1.2,
  17.5,
  -0.06,
  1.32,
  (0, 5, 10, 15),
  ((0, "0"), (0.2, "0.2"), (0.4, "0.4"), (0.6, "0.6"), (0.8, "0.8"), (1.0, "1"), (1.2, "1.2")),
  ((1, 0.145), (2, 0.205), (4, 0.365), (8, 0.650), (16, 1.225)),
  ((1, 0.305), (2, 0.365), (4, 0.485), (8, 0.610), (16, 0.795)),
)

// ---------------------------------------------------------------------------
// 14.2.1 节正文行内框图（原书 p. 719）：运行时系统与 JIT
// ---------------------------------------------------------------------------
#let ch14-p1-runtime-system-box = diagram(246, 62, width: 64%, {
  arrow((6, 31), (68, 31), pen: 0.65pt, size: 3.6)
  label(36, 22, _ch14-p1-zh("VM 代码"))

  at(68, 8, rect(width: 110pt, height: 46pt, fill: luma(87%), stroke: 0.65pt))
  label(123, 21, _ch14-p1-zh("运行时系统"))
  at(126, 31, rect(width: 34pt, height: 17pt, fill: white, stroke: 0.55pt, align(center + horizon, _ch14-p1-lbl("JIT"))))

  arrow((178, 31), (240, 31), pen: 0.65pt, size: 3.6)
  label(210, 22, _ch14-p1-zh("运行结果"))
})

// ---------------------------------------------------------------------------
// 14.3 节边注图（原书 p. 727）：正常执行（Normal Execution）
// ---------------------------------------------------------------------------
#let _ch14-p1-addr-space(x, y) = {
  // 总宽 132，高 46
  at(x, y, rect(width: 132pt, height: 46pt, fill: white, stroke: 0.65pt))
  for dx in (20, 40, 68, 108) {
    segment((x + dx, y), (x + dx, y + 46), pen: 0.55pt)
  }
  label(x + 10, y + 23, rotate(-90deg, reflow: true, text(size: 7.0pt)[代码]))
  label(x + 30, y + 23, rotate(-90deg, reflow: true, text(size: 7.0pt)[静态]))
  label(x + 54, y + 18, rotate(-90deg, reflow: true, text(size: 7.0pt)[堆]))
  arrow((x + 44, y + 38), (x + 66, y + 38), pen: 0.55pt, size: 2.8)
  label(x + 88, y + 23, rotate(-90deg, reflow: true, text(size: 6.8pt)[空闲空间]))
  label(x + 120, y + 18, rotate(-90deg, reflow: true, text(size: 7.0pt)[栈]))
  arrow((x + 128, y + 38), (x + 110, y + 38), pen: 0.55pt, size: 2.8)
}

#let ch14-p1-mfig-normal-exec = diagram(160, 88, width: 54%, {
  _ch14-p1-addr-space(14, 6)
  bidir-arrow((80, 52), (80, 65), pen: 0.65pt, size: 3.2)
  node-box(22, 65, 116, 17, _ch14-p1-zh("处理器"), fill: white, radius: 4pt)
})

// ---------------------------------------------------------------------------
// 14.3 节边注图（原书 p. 728）：由运行时优化器介导的执行
// ---------------------------------------------------------------------------
#let ch14-p1-mfig-mediated-exec = diagram(160, 112, width: 54%, {
  _ch14-p1-addr-space(14, 6)
  bidir-arrow((80, 52), (80, 64), pen: 0.65pt, size: 3.2)
  node-box(22, 64, 116, 15, _ch14-p1-zh("热踪迹优化器"), fill: white, radius: 7pt)
  bidir-arrow((80, 79), (80, 91), pen: 0.65pt, size: 3.2)
  node-box(22, 91, 116, 17, _ch14-p1-zh("处理器"), fill: white, radius: 4pt)
})

// ---------------------------------------------------------------------------
// 图 14.2(b)（原书 p. 729）：踪迹优化器的组件
// ---------------------------------------------------------------------------
#let ch14-p1-fig-14-2-b = diagram(196, 206, width: 88%, {
  // 顶部：应用程序内存与数据结构
  node-box(18, 6, 160, 28, align(center, _ch14-p1-zh("应用程序内存\n与数据结构")), fill: white, radius: 5pt)

  // 中部虚线框：热踪迹优化器
  at(18, 52, rect(
    width: 160pt,
    height: 88pt,
    fill: none,
    stroke: (thickness: 0.65pt, dash: (2pt, 2pt)),
  ))
  label(144, 148, text(size: 7.8pt, style: "italic")[热踪迹优化器])

  // 内部组件
  node-box(25, 58, 60, 76, _ch14-p1-zh("模拟器"), fill: white, radius: 5pt)
  node-box(112, 58, 58, 28, _ch14-p1-zh("入口表"), fill: white, radius: 5pt)
  node-box(112, 106, 58, 28, _ch14-p1-zh("踪迹缓存"), fill: white, radius: 5pt)

  // 底部：原始应用程序代码
  node-box(18, 166, 160, 28, _ch14-p1-zh("原始应用程序代码"), fill: white, radius: 5pt)

  // 双向箭头
  bidir-arrow((55, 34), (55, 58), pen: 0.65pt, size: 3.3)
  bidir-arrow((55, 134), (55, 166), pen: 0.65pt, size: 3.3)
  bidir-arrow((85, 72), (112, 72), pen: 0.65pt, size: 3.3)
  bidir-arrow((85, 120), (112, 120), pen: 0.65pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 图 14.3(a) 与 14.3.2 节边注图（原书 p. 732、p. 734）：示例 CFG
// ---------------------------------------------------------------------------
#let _ch14-p1-cfg-node(cx, cy, body, w: 22, h: 15) = {
  node-box(cx - w / 2, cy - h / 2, w, h, _ch14-p1-lbl(body), fill: white, radius: 3.5pt)
}

#let _ch14-p1-example-cfg-body = {
  // 节点坐标
  let b1 = (50, 28)
  let b2 = (28, 60)
  let b3 = (72, 60)
  let b4 = (18, 94)
  let b5 = (56, 94)
  let b6 = (38, 128)
  let b7 = (38, 158)

  _ch14-p1-cfg-node(b1.at(0), b1.at(1), [$B_1$])
  _ch14-p1-cfg-node(b2.at(0), b2.at(1), [$B_2$])
  _ch14-p1-cfg-node(b3.at(0), b3.at(1), [$B_3$])
  _ch14-p1-cfg-node(b4.at(0), b4.at(1), [$B_4$])
  _ch14-p1-cfg-node(b5.at(0), b5.at(1), [$B_5$])
  _ch14-p1-cfg-node(b6.at(0), b6.at(1), [$B_6$])
  _ch14-p1-cfg-node(b7.at(0), b7.at(1), [$B_7$])

  // 入口箭头
  arrow((46, 5), (46, 20.5), pen: 0.6pt, size: 3.3)

  // 前向边
  arrow((44, 35.5), (28, 52.5), pen: 0.6pt, size: 3.3)
  arrow((56, 35.5), (72, 52.5), pen: 0.6pt, size: 3.3)

  arrow((24, 67.5), (18, 86.5), pen: 0.6pt, size: 3.3)
  arrow((32, 67.5), (51, 86.5), pen: 0.6pt, size: 3.3)

  arrow((68, 67.5), (61, 86.5), pen: 0.6pt, size: 3.3)

  arrow((18, 101.5), (33, 120.5), pen: 0.6pt, size: 3.3)
  arrow((56, 101.5), (43, 120.5), pen: 0.6pt, size: 3.3)

  arrow((38, 135.5), (38, 150.5), pen: 0.6pt, size: 3.3)

  // B6 -> B1 循环回边（从 B6 下方引出并绕右侧返回 B1 顶部）
  _ch14-p1-round-poly(
    ((38, 141), (95, 141), (95, 10), (54, 10), (54, 20.5)),
    r: 6,
    pen: 0.6pt,
    size: 3.3,
  )
}

#let ch14-p1-fig-14-3-a = diagram(120, 172, width: 66%, {
  // 居中偏移 +4pt 以与面板 (b) 等宽对齐
  at(4, 0, _ch14-p1-example-cfg-body)
})

#let ch14-p1-mfig-example-cfg = diagram(112, 172, width: 42%, _ch14-p1-example-cfg-body)

// ---------------------------------------------------------------------------
// 图 14.3(b)（原书 p. 732）：对应 <B_1, B_2, B_5, B_6> 的踪迹缓冲区
// ---------------------------------------------------------------------------
#let _ch14-p1-trace-stack(cx, y0, labels, w: 22, h: 14.5) = {
  for (i, lbl) in labels.enumerate() {
    let yy = y0 + i * h
    at(cx - w / 2, yy, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.6pt,
      align(center + horizon, _ch14-p1-lbl(lbl)),
    ))
  }
}

#let ch14-p1-fig-14-3-b = diagram(120, 172, width: 66%, {
  let cx = 62
  let w = 22
  let h = 14.5

  // 主踪迹块：B1, B2, B5, B6
  _ch14-p1-trace-stack(cx, 24, ([$B_1$], [$B_2$], [$B_5$], [$B_6$]), w: w, h: h)
  // 退出桩：B7*, B4*, B3*
  _ch14-p1-trace-stack(cx, 97, ([$B_7^*$], [$B_4^*$], [$B_3^*$]), w: w, h: h)

  // 入口箭头与 B6 -> B7* 箭头
  arrow((cx - 4, 6), (cx - 4, 24), pen: 0.6pt, size: 3.2)
  arrow((cx, 82), (cx, 97), pen: 0.6pt, size: 3.2)

  // 回边：B6 -> B1
  _ch14-p1-round-poly(
    ((cx + 11, 74.75), (cx + 24, 74.75), (cx + 24, 13), (cx + 4, 13), (cx + 4, 24)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  // 侧出口：B2 -> B4* 与 B1 -> B3*
  _ch14-p1-round-poly(
    ((cx + 11, 45.75), (cx + 33, 45.75), (cx + 33, 118.75), (cx + 11, 118.75)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )
  _ch14-p1-round-poly(
    ((cx + 11, 31.25), (cx + 42, 31.25), (cx + 42, 133.25), (cx + 11, 133.25)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  // 转到模拟器的退出箭头
  for sy in (104.25, 118.75, 133.25) {
    arrow((cx - 11, sy), (cx - 24, sy + 14), pen: 0.6pt, size: 3.1)
  }
  label(cx - 41, 128, rotate(-49deg, reflow: true, text(size: 7.4pt, style: "italic")[转到模拟器]))
})

// ---------------------------------------------------------------------------
// 图 14.4（原书 p. 734）：添加第二条踪迹（(a), (b), (c) 三面板）
// ---------------------------------------------------------------------------
#let ch14-p1-fig-14-4-a = diagram(96, 158, width: 64%, {
  let cx = 42
  let w = 22
  let h = 14.5

  _ch14-p1-trace-stack(cx, 22, ([$B_1$], [$B_2$], [$B_5$], [$B_6$]), w: w, h: h)
  _ch14-p1-trace-stack(cx, 95, ([$B_7^*$], [$B_4^*$], [$B_3^*$]), w: w, h: h)

  arrow((cx - 4, 5), (cx - 4, 22), pen: 0.6pt, size: 3.2)
  arrow((cx, 80), (cx, 95), pen: 0.6pt, size: 3.2)

  _ch14-p1-round-poly(
    ((cx + 11, 72.75), (cx + 23, 72.75), (cx + 23, 12), (cx + 4, 12), (cx + 4, 22)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )
  _ch14-p1-round-poly(
    ((cx + 11, 43.75), (cx + 32, 43.75), (cx + 32, 116.75), (cx + 11, 116.75)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )
  _ch14-p1-round-poly(
    ((cx + 11, 29.25), (cx + 41, 29.25), (cx + 41, 131.25), (cx + 11, 131.25)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  for sy in (102.25, 116.75, 131.25) {
    arrow((cx - 11, sy), (cx - 23, sy + 13), pen: 0.6pt, size: 3.0)
  }
})

#let ch14-p1-fig-14-4-b = diagram(150, 158, width: 100%, {
  let c1 = 36
  let c2 = 108
  let w = 22
  let h = 14.5

  // 左列：原始踪迹
  _ch14-p1-trace-stack(c1, 22, ([$B_1$], [$B_2$], [$B_5$], [$B_6$]), w: w, h: h)
  _ch14-p1-trace-stack(c1, 95, ([$B_7^*$], [$B_4^*$], [$B_3^*$]), w: w, h: h)

  arrow((c1 - 4, 5), (c1 - 4, 22), pen: 0.6pt, size: 3.2)
  arrow((c1, 80), (c1, 95), pen: 0.6pt, size: 3.2)

  _ch14-p1-round-poly(
    ((c1 + 11, 72.75), (c1 + 21, 72.75), (c1 + 21, 12), (c1 + 4, 12), (c1 + 4, 22)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )
  _ch14-p1-round-poly(
    ((c1 + 11, 43.75), (c1 + 29, 43.75), (c1 + 29, 116.75), (c1 + 11, 116.75)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )
  _ch14-p1-round-poly(
    ((c1 + 11, 29.25), (c1 + 37, 29.25), (c1 + 37, 131.25), (c1 + 11, 131.25)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  for sy in (102.25, 116.75, 131.25) {
    arrow((c1 - 11, sy), (c1 - 22, sy + 13), pen: 0.6pt, size: 3.0)
  }

  // 右列：踪迹 <B3, B5, B6>
  _ch14-p1-trace-stack(c2, 36.5, ([$B_3$], [$B_5$], [$B_6$]), w: w, h: h)
  _ch14-p1-trace-stack(c2, 95, ([$B_7^*$], [$B_1^*$]), w: w, h: h)

  arrow((c2, 20), (c2, 36.5), pen: 0.6pt, size: 3.2)
  arrow((c2, 80), (c2, 95), pen: 0.6pt, size: 3.2)

  _ch14-p1-round-poly(
    ((c2 + 11, 72.75), (c2 + 24, 72.75), (c2 + 24, 116.75), (c2 + 11, 116.75)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  for sy in (102.25, 116.75) {
    arrow((c2 - 11, sy), (c2 - 22, sy + 13), pen: 0.6pt, size: 3.0)
  }
})

#let ch14-p1-fig-14-4-c = diagram(150, 158, width: 100%, {
  let c1 = 36
  let c2 = 108
  let w = 22
  let h = 14.5

  // 左列：B1, B2, B5, B6 -> B7*, B4*
  _ch14-p1-trace-stack(c1, 22, ([$B_1$], [$B_2$], [$B_5$], [$B_6$]), w: w, h: h)
  _ch14-p1-trace-stack(c1, 95, ([$B_7^*$], [$B_4^*$]), w: w, h: h)

  // 右列：B3, B5, B6 -> B7*
  _ch14-p1-trace-stack(c2, 36.5, ([$B_3$], [$B_5$], [$B_6$]), w: w, h: h)
  _ch14-p1-trace-stack(c2, 95, ([$B_7^*$],), w: w, h: h)

  // 入口箭头进入 B1
  arrow((c1 - 6, 5), (c1 - 6, 22), pen: 0.6pt, size: 3.2)

  // 左列 B6 -> B7* 与 右列 B6 -> B7*
  arrow((c1, 80), (c1, 95), pen: 0.6pt, size: 3.2)
  arrow((c2, 80), (c2, 95), pen: 0.6pt, size: 3.2)

  // 左列回边：B6 -> B1
  _ch14-p1-round-poly(
    ((c1 + 11, 72.75), (c1 + 21, 72.75), (c1 + 21, 13), (c1 + 1, 13), (c1 + 1, 22)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  // 左列 B2 -> B4*
  _ch14-p1-round-poly(
    ((c1 + 11, 43.75), (c1 + 29, 43.75), (c1 + 29, 116.75), (c1 + 11, 116.75)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  // 链接：左列 B1 -> 右列 B3 顶部
  _ch14-p1-round-poly(
    ((c1 + 11, 28.5), (c2, 28.5), (c2, 36.5)),
    r: 5,
    pen: 0.6pt,
    size: 3.2,
  )

  // 链接：右列 B6 -> 左列 B1 顶部（从上方绕回）
  _ch14-p1-round-poly(
    ((c2 + 11, 72.75), (c2 + 24, 72.75), (c2 + 24, 6), (c1 + 7, 6), (c1 + 7, 22)),
    r: 6,
    pen: 0.6pt,
    size: 3.2,
  )

  // 退出箭头（至模拟器）
  for sy in (102.25, 116.75) {
    arrow((c1 - 11, sy), (c1 - 22, sy + 13), pen: 0.6pt, size: 3.0)
  }
  arrow((c2 - 11, 102.25), (c2 - 22, 115.25), pen: 0.6pt, size: 3.0)
})

// 第 14 章第 2 部分（14.4–14.6 节与习题，原书 pp. 736–755 / PDF pp. 762–781）矢量插图。

// ---------------------------------------------------------------------------
// 图 14.5：JAVA 运行时环境（原书 p. 736 / PDF p. 762）
// ---------------------------------------------------------------------------
#let ch14-p2-fig-14-5 = diagram(356, 222, width: 88%, {
  let rbox(x, y, w, h, body, radius: 6pt, pen: 0.65pt, fill: white) = at(x, y, rect(
    width: w * 1pt,
    height: h * 1pt,
    radius: radius,
    fill: fill,
    stroke: pen,
    body,
  ))

  // JVM 虚线外框
  at(10, 42, rect(
    width: 336pt,
    height: 158pt,
    stroke: (thickness: 0.75pt, dash: (1.6pt, 1.8pt)),
    fill: white,
  ))
  at(246, 204, box(width: 100pt, align(right, text(size: 8.2pt)[#emph[JAVA 虚拟机]])))

  // 类加载器
  rbox(18, 6, 82, 22, align(center + horizon, text(size: 8.2pt)[类加载器]), radius: 5pt)
  bidir-arrow((59, 28), (59, 54), pen: 0.65pt, size: 3.6)

  // 字节码 / 方法存储区
  rbox(22, 54, 74, 84, none, radius: 8pt)
  label(59, 67, text(size: 7.8pt, fill: luma(25%))[#emph[字节码]])
  label(59, 102, text(size: 8.4pt)[方法存储区])

  // 线程上下文与堆
  label(140, 61, text(size: 7.8pt)[#emph[线程 0]])
  rbox(116, 70, 48, 28, align(center + horizon, text(size: 8pt)[上下文]), radius: 5pt)

  label(201, 61, text(size: 7.8pt)[#emph[线程 1]])
  rbox(177, 70, 48, 28, align(center + horizon, text(size: 8pt)[上下文]), radius: 5pt)

  label(256, 84, text(size: 9pt)[$dots.h$])

  label(310, 61, text(size: 7.8pt)[#emph[线程 $n$]])
  rbox(286, 70, 48, 28, align(center + horizon, text(size: 8pt)[上下文]), radius: 5pt)

  rbox(116, 110, 218, 28, align(center + horizon, text(size: 8.4pt)[堆]), radius: 6pt)

  // 底层引擎与本地接口
  rbox(22, 160, 94, 28, align(center + horizon, text(size: 8.2pt)[字节码引擎]), radius: 6pt)
  bidir-arrow((59, 138), (59, 160), pen: 0.65pt, size: 3.6)

  rbox(136, 160, 92, 28, align(center + horizon, text(size: 8.2pt)[本地方法接口]), radius: 6pt)
  bidir-arrow((116, 174), (136, 174), pen: 0.65pt, size: 3.6)

  rbox(248, 160, 86, 28, align(center + horizon, text(size: 8.2pt)[本地方法库]), radius: 6pt)
  bidir-arrow((228, 174), (248, 174), pen: 0.65pt, size: 3.6)
})

// ---------------------------------------------------------------------------
// 图 14.6：向 JAVA 运行时环境添加 JIT（原书 p. 737 / PDF p. 763）
// ---------------------------------------------------------------------------
#let ch14-p2-fig-14-6 = diagram(468, 222, width: 96%, {
  let rbox(x, y, w, h, body, radius: 6pt, pen: 0.65pt, fill: white) = at(x, y, rect(
    width: w * 1pt,
    height: h * 1pt,
    radius: radius,
    fill: fill,
    stroke: pen,
    body,
  ))

  // JVM 虚线外框
  at(10, 42, rect(
    width: 448pt,
    height: 158pt,
    stroke: (thickness: 0.75pt, dash: (1.6pt, 1.8pt)),
    fill: white,
  ))
  at(338, 204, box(width: 120pt, align(right, text(size: 8.2pt)[#emph[带 JIT 的 JAVA 虚拟机]])))

  // 新增组件：本地代码缓存与 JIT 编译器（加粗显示）
  rbox(22, 54, 78, 84, none, radius: 8pt)
  label(61, 67, text(size: 7.8pt, fill: luma(25%))[#emph[本地代码]])
  label(61, 102, align(center, text(size: 8.2pt)[#strong[本地代码#linebreak()缓存]]))

  rbox(22, 160, 78, 28, align(center + horizon, text(size: 8.2pt)[#strong[JIT 编译器]]), radius: 6pt)
  bidir-arrow((46, 138), (46, 160), pen: 0.65pt, size: 3.6)

  // 类加载器与方法存储区
  rbox(130, 6, 82, 22, align(center + horizon, text(size: 8.2pt)[类加载器]), radius: 5pt)
  bidir-arrow((171, 28), (171, 54), pen: 0.65pt, size: 3.6)

  rbox(134, 54, 74, 84, none, radius: 8pt)
  label(171, 67, text(size: 7.8pt, fill: luma(25%))[#emph[字节码]])
  label(171, 102, text(size: 8.4pt)[方法存储区])

  // 字节码引擎
  rbox(134, 160, 94, 28, align(center + horizon, text(size: 8.2pt)[字节码引擎]), radius: 6pt)
  bidir-arrow((182, 138), (182, 160), pen: 0.65pt, size: 3.6)
  bidir-arrow((100, 174), (134, 174), pen: 0.65pt, size: 3.6)

  // 交叉双向连线：本地代码缓存 <-> 字节码引擎；JIT 编译器 <-> 方法存储区
  let to-pt(p) = p.map(x => x * 1pt)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((84, 138))),
    curve.cubic(to-pt((84, 151)), to-pt((148, 147)), to-pt((148, 160))),
  ))
  head((84, 138), (0, -1), pen: 0.65pt, size: 3.6)
  head((148, 160), (0, 1), pen: 0.65pt, size: 3.6)

  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((84, 160))),
    curve.cubic(to-pt((84, 147)), to-pt((148, 151)), to-pt((148, 138))),
  ))
  head((84, 160), (0, 1), pen: 0.65pt, size: 3.6)
  head((148, 138), (0, -1), pen: 0.65pt, size: 3.6)

  // 线程上下文与堆
  label(252, 61, text(size: 7.8pt)[#emph[线程 0]])
  rbox(228, 70, 48, 28, align(center + horizon, text(size: 8pt)[上下文]), radius: 5pt)

  label(313, 61, text(size: 7.8pt)[#emph[线程 1]])
  rbox(289, 70, 48, 28, align(center + horizon, text(size: 8pt)[上下文]), radius: 5pt)

  label(368, 84, text(size: 9pt)[$dots.h$])

  label(422, 61, text(size: 7.8pt)[#emph[线程 $n$]])
  rbox(398, 70, 48, 28, align(center + horizon, text(size: 8pt)[上下文]), radius: 5pt)

  rbox(228, 110, 218, 28, align(center + horizon, text(size: 8.4pt)[堆]), radius: 6pt)

  // 本地方法接口与本地方法库
  rbox(248, 160, 92, 28, align(center + horizon, text(size: 8.2pt)[本地方法接口]), radius: 6pt)
  bidir-arrow((228, 174), (248, 174), pen: 0.65pt, size: 3.6)

  rbox(360, 160, 86, 28, align(center + horizon, text(size: 8.2pt)[本地方法库]), radius: 6pt)
  bidir-arrow((340, 174), (360, 174), pen: 0.65pt, size: 3.6)
})
