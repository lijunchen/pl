// 对数刻度点图：每行标出各基准程序（l x y k s v m）、平均值 •、代码大小 □、编译时间 △。
// 数值是比率（1.0 = 标准运行）。位置重叠的记号在同一行内左右错开，簇的中心保持在原值处。
#let dotplot-paged(
  ticks,                // 刻度位置（比率）
  rows,                 // ((标签, "l 1.38 x 1.16 … • 1.17 □ 1.09"), …)
  labeled: auto,        // 带数字标注的刻度，默认全部
  top: true,            // 上轴：比率
  bottom: auto,         // 下轴：auto 为百分比；也可给 ((值, 内容), …)
  baseline: true,       // 在 1.0 处画竖线
  ypos: none,           // 各行的相对纵坐标（pt），默认等距
  step: 12pt,
  width: 100%,
  tick-size: 8.5pt,
) = layout(area => context {
  let mark-size = 8.5pt
  let gap = 0.5pt
  let labeled = if labeled == auto { ticks } else { labeled }
  let fmt(t) = {
    let s = str(calc.round(t, digits: 2))
    if not s.contains(".") { s += ".0" }
    s
  }
  let bottom = if bottom == auto {
    let first-pos = labeled.position(t => t > 1)
    let first-nz = labeled.position(t => calc.abs(t - 1) > 1e-9)
    labeled.enumerate().map(((i, t)) => {
      let p = calc.round((t - 1) * 100)
      let s = str(calc.abs(p))
      if p < 0 and i == 0 { s = "−" + s }
      if p > 0 and i == first-pos { s = "+" + s }
      if i == first-nz or i == labeled.len() - 1 { s += "%" }
      (t, s)
    })
  } else { bottom }

  // 解析数据
  let parsed = rows.map(((label, spec)) => {
    let parts = spec.split(" ")
    let marks = range(0, parts.len(), step: 2).map(i => (parts.at(i), float(parts.at(i + 1))))
    (label, marks)
  })
  let values = ticks + parsed.map(r => r.at(1).map(m => m.at(1))).flatten()
  let lo = calc.ln(calc.min(..values))
  let hi = calc.ln(calc.max(..values))

  let total = if type(width) == ratio { area.width * width } else { width }
  let label-w = calc.max(..parsed.map(r => measure(r.at(0)).width)) + 10pt
  let pad = 6pt
  let plot-l = label-w + pad
  let plot-w = total - plot-l - pad - 8pt
  let xof(v) = plot-l + (calc.ln(v) - lo) / (hi - lo) * plot-w

  let glyph(kind) = if kind == "•" {
    circle(radius: 2.1pt, fill: black, stroke: none)
  } else if kind == "□" {
    rect(width: 5.4pt, height: 5.4pt, stroke: 0.55pt, fill: white)
  } else if kind == "△" {
    polygon(stroke: 0.55pt, fill: white, (0pt, 5.6pt), (3.2pt, 0pt), (6.4pt, 5.6pt))
  } else {
    text(size: mark-size, top-edge: "x-height", bottom-edge: "baseline", kind)
  }

  // 同一行内的避让：按目标位置排序，重叠的记号合并成簇，簇以成员目标位置的均值为中心。
  let layout-row(marks) = {
    let items = marks.map(((k, v)) => {
      let g = glyph(k)
      (g: g, c: xof(v), w: measure(g).width, h: measure(g).height)
    }).sorted(key: it => it.c)
    let clusters = ()
    for it in items {
      clusters.push((items: (it,), w: it.w, sum: it.c))
      while clusters.len() > 1 {
        let b = clusters.pop()
        let a = clusters.pop()
        let al = a.sum / a.items.len() - a.w / 2
        let bl = b.sum / b.items.len() - b.w / 2
        if al + a.w + gap > bl {
          clusters.push((items: a.items + b.items, w: a.w + gap + b.w, sum: a.sum + b.sum))
        } else {
          clusters.push(a)
          clusters.push(b)
          break
        }
      }
    }
    let placed = ()
    for c in clusters {
      let x = c.sum / c.items.len() - c.w / 2
      for it in c.items {
        placed.push((x: x, it: it))
        x += it.w + gap
      }
    }
    placed
  }

  let ys = if ypos == none { range(parsed.len()).map(i => i * step) } else { ypos.map(y => y * 1pt) }
  let tick-h = 6pt
  let top-h = if top { tick-size * 1.3 + tick-h + 4pt } else { 0pt }
  let body-top = top-h + step * 0.5
  let body-h = ys.last() + step * 0.5
  let axis-b = body-top + body-h + 2pt
  let height = axis-b + tick-h + 3pt + tick-size * 1.3

  block(width: total, height: height, breakable: false, {
    set text(size: tick-size)
    // 刻度与标注
    for t in ticks {
      let x = xof(t)
      if top {
        place(dx: x, dy: top-h - tick-h - 1pt, line(length: tick-h, angle: 90deg, stroke: 0.6pt))
      }
      place(dx: x, dy: axis-b, line(length: tick-h, angle: 90deg, stroke: 0.6pt))
    }
    if top {
      for t in labeled {
        place(dx: xof(t) - 15pt, dy: 0pt, box(width: 30pt, align(center, fmt(t))))
      }
    }
    for (t, s) in bottom {
      place(dx: xof(t) - 20pt, dy: axis-b + tick-h + 3pt, box(width: 40pt, align(center, s)))
    }
    if baseline {
      let x = xof(1.0)
      place(dx: x - 0.3pt, dy: body-top - step * 0.5, line(length: body-h + step * 0.5, angle: 90deg, stroke: 0.5pt + luma(60%)))
    }
    // 各行
    for ((label, marks), y) in parsed.zip(ys) {
      let cy = body-top + y
      place(dx: 0pt, dy: cy - 0.5em, box(height: 1em, align(horizon, text(size: 9pt, label))))
      for p in layout-row(marks) {
        place(dx: p.x, dy: cy - p.it.h / 2, p.it.g)
      }
    }
  })
})

// 网页版里，点图整个画成一张图（HTML 导出不支持 place 等绘图元素）。
#let dotplot(..args) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "tapl-figure"), html.frame(block(width: 448pt, dotplot-paged(..args))))
  } else { dotplot-paged(..args) }
}

// 以下数据由原书图中各记号的位置按对数刻度换算为比率（1.0 = 标准运行）。
// 原图中叠印的记号只能确定整组的范围：取首尾字形的边缘为锚点，中间按序插值，
// 再按正文的定义（• 为各程序比率的几何平均）微调叠印字母，使每行 • 与几何平均一致。
// 各图的标准配置行（n=2、rounds=10、C=20、reducemore=15）按定义取 1.0。

#let data-15-4 = (
    ([betacontract], "l 1.848 x 2.47 y 2.149 k 2.749 s 3.004 v 2.069 • 2.348 □ 1.998"),
    ([deadvars], "l 1.112 x 1.469 y 1.361 k 2.168 s 1.575 v 1.328 • 1.47 □ 1.316"),
    ([selectopt], "l 1.466 k 2.443 s 1.841 • 1.874 □ 1.422"),
)

#let data-15-5 = (
    ([eta], "l 1.382 x 1.162 y 1.142 k 1.145 s 1.066 v 1.142 • 1.169 □ 1.088"),
    ([etasplit], "l 0.988 x 1.006 y 0.995 k 1.051 s 0.974 • 1.003 □ 1.012"),
    ([uncurry], "l 0.774 x 1.245 y 0.989 k 1.533 s 1.001 v 1.039 • 1.073 □ 1.047"),
    ([dropargs], "l 1.594 x 1.141 y 1.003 k 1.492 s 1.019 v 1.047 • 1.194 □ 1.325"),
    ([flattenargs], "l 1.001 x 1.032 y 1.102 k 1.032 s 1.267 v 1.099 • 1.086 □ 1.049"),
    ([extraflatten], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([switchopt], "l 1.002 x 1.003 y 1.004 k 1.002 s 1.003 v 1.004 • 1.003 □ 1.003"),
    ([handlerfold], "l 1 x 1.006 y 1.001 k 1.003 s 0.996 v 0.998 • 1.001 □ 1.004"),
    ([branchfold], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([comparefold], "l 1 x 1.009 y 0.993 k 1.004 s 1.013 v 1.018 • 1.007 □ 1.084"),
    ([hoistup], "l 1.001 x 1.006 y 1.006 k 1.076 v 1.029 • 1.023 □ 1.015"),
    ([hoistdown], "l 1.001 x 1.004 y 0.996 k 1.033 s 0.994 v 1.034 • 1.01 □ 1.003"),
    ([rangeopt], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([arithopt], "l 1.002 x 1.047 y 1.026 k 0.987 s 1.06 v 1.034 • 1.025 □ 1.304"),
    ([cse], "l 1.001 x 1 y 0.994 k 0.995 s 1.005 v 1 • 0.999 □ 1.012"),
    ([csehoist], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([betaexpand], "l 0.89 x 1.393 y 1.185 k 1.522 s 1.322 v 1.278 • 1.248 □ 1.04"),
    ([callee-save†], "x 1.053 y 1.11 m 1.062 • 1.075"),
    ([cross-module], "l 1.001 x 0.98 y 1.018 k 1.69 s 0.992 v 1.004 • 1.091 □ 1.211"),
    ([argrep], "l 1.285 x 1.158 y 1.063 k 1.13 s 1.139 v 1.11 • 1.145 □ 1.096"),
    ([装入调度], "l 1.236 x 1.197 y 1.181 k 1.236 s 1.226 v 1.193 • 1.211 □ 1.196"),
    ([分支调度], "l 1.19 x 1.021 y 1.004 k 1.008 s 1.115 v 1.051 • 1.063 □ 1.048"),
)

#let data-15-6 = (
    ([假设值], "l 5.106 x 6.748 y 3.711 k 45.306 s 12.497 v 4.229 • 8.209 □ 7.329"),
    ([实测值], "l 3.692 x 3.972 y 3.511 k 4.208 s 4.535 v 3.162 • 3.825 □ 2.862"),
)

#let data-15-7 = (
    ([0], "l 0.774 x 1.241 y 0.987 k 1.538 s 1.004 v 1.041 • 1.072 □ 1.049"),
    ([1], "l 0.774 x 1.24 y 0.986 k 1.534 s 1.002 v 1.041 • 1.072 □ 1.046"),
    ([2], "l 1 x 1 y 1 k 1 s 1 v 1 • 1 □ 1"),
    ([3], "l 1 x 1 y 1.001 k 1 s 1.001 v 1.001 • 1.001 □ 0.998"),
    ([4], "l 1 x 1.001 y 1.002 k 1.001 s 1.001 v 1.002 • 1.002 □ 0.999"),
    ([5], "l 1 x 1.006 y 1.002 k 1.003 s 1 v 1.001 • 1.001 □ 1.003"),
)

#let data-15-8 = (
    ([maxregs=17], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([maxregs=16], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([maxregs=15], "l 1 x 1.001 y 1.002 k 1 s 1.001 v 1.001 • 1.003 □ 1.002"),
    ([maxregs=14], "l 1.003 x 1 y 1.005 k 1.052 s 1.001 v 1.003 • 1.009 □ 1.007"),
    ([maxregs=13], "l 1.003 x 1 y 1.005 k 1.052 s 1.001 v 1.003 • 1.009 □ 1.007"),
    ([maxregs=12], "l 1.003 x 1 y 1.005 k 1.052 s 1.001 v 1.003 • 1.009 □ 1.007"),
    ([maxregs=11], "l 1.014 x 0.994 y 1.005 k 1.115 s 0.997 v 1.001 • 1.02 □ 1.015"),
    ([maxregs=10], "l 1.014 x 0.995 y 1.006 k 1.115 s 0.998 v 1.002 • 1.021 □ 1.016"),
    ([maxregs=9], "l 1.014 x 1 y 0.996 k 1.115 s 1 v 1.001 • 1.02 □ 1.008"),
    ([maxregs=8], "l 0.774 x 1.244 y 1.018 k 1.533 s 1.007 v 1.045 • 1.079 □ 1.048"),
    ([maxregs=7], "l 0.774 x 1.248 y 1.02 k 1.533 s 1.004 v 1.045 • 1.08 □ 1.074"),
    ([maxregs=6], "l 0.774 x 1.276 y 1.115 k 1.534 s 1.138 v 1.139 • 1.139 □ 1.108"),
    ([maxregs=5], "l 0.774 x 1.276 y 1.114 k 1.534 s 1.138 v 1.139 • 1.139 □ 1.109"),
    ([maxregs=4], "l 0.774 x 1.276 y 1.114 k 1.534 s 1.138 v 1.139 • 1.139 □ 1.109"),
)

#let data-15-9 = (
    ([rounds=0], "l 0.905 x 1.403 y 1.181 k 1.674 s 1.358 v 1.344 • 1.288 □ 1.15"),
    ([rounds=1], "l 0.923 x 1.061 y 1.067 k 1.222 s 1.075 v 1.088 • 1.069 □ 1.051"),
    ([rounds=2], "l 0.99 x 1.013 y 1.002 k 1 s 1.061 v 1.039 • 1.018 □ 1.01"),
    ([rounds=3], "l 0.985 x 1.018 y 1.002 k 1.004 s 1.04 v 1.03 • 1.012 □ 1.001"),
    ([rounds=4], "l 0.994 x 1.02 y 1.001 k 1.005 s 1.033 v 1.026 • 1.013 □ 1.001"),
    ([rounds=5], "l 1 x 1.012 y 1.002 k 1.005 s 1.018 v 1.023 • 1.01 □ 1.006"),
    ([rounds=6], "l 1 x 1.008 y 1.001 k 1.003 s 1.012 v 1.016 • 1.007 □ 0.998"),
    ([rounds=7], "l 1 x 1.008 y 0.997 k 1.004 s 1.012 v 1.017 • 1.007 □ 1.002"),
    ([rounds=8], "l 1 x 1.012 y 0.998 k 1.005 s 1.018 v 1.007 • 1.005 □ 1.002"),
    ([rounds=9], "l 1 x 1.012 y 0.998 k 1.005 s 1.018 v 1.007 • 1.005 □ 1.002"),
    ([rounds=10], "l 1 x 1 y 1 k 1 s 1 v 1 • 1 □ 1"),
)

#let data-15-10 = (
    ([$C = −$∞$$], "l 0.89 x 1.393 y 1.185 k 1.525 s 1.322 v 1.278 • 1.249 □ 1.038"),
    ([$C = −25$], "l 1.004 x 1.31 y 1.035 k 1.516 s 1.171 v 1.088 • 1.175 □ 0.997"),
    ([$C = −20$], "l 1.003 x 1.302 y 1.026 k 1.522 s 1.171 v 1.073 • 1.17 □ 0.966"),
    ([$C = −15$], "l 0.999 x 1.308 y 1.03 k 1.522 s 1.173 v 1.073 • 1.171 □ 1.003"),
    ([$C = −10$], "l 0.999 x 1.047 y 1.036 k 1.001 s 1.165 v 1.036 • 1.045 □ 0.983"),
    ([$C = −5$], "l 1.003 x 1.06 y 1.027 k 1.115 s 1.169 v 1.024 • 1.065 □ 0.956"),
    ([$C = 0$], "l 1 x 1.051 y 1.023 k 1.005 s 1.158 v 1.027 • 1.043 □ 0.98"),
    ([$C = 5$], "l 1 x 1.04 y 1.016 k 1.004 s 1.147 v 1.023 • 1.037 □ 0.965"),
    ([$C = 10$], "l 0.992 x 1.02 y 1 k 1.004 s 1.034 v 1.014 • 1.01 □ 0.977"),
    ([$C = 15$], "l 0.993 x 1.022 y 1.003 k 1.005 s 1.037 v 1.014 • 1.012 □ 0.986"),
    ([$C = 20$], "l 1 x 1 y 1 k 1 s 1 v 1 • 1 □ 1"),
    ([$C = 25$], "l 1 x 0.992 y 0.994 k 0.987 s 0.958 v 0.979 • 0.985 □ 1.021"),
    ([$C = 30$], "l 1 x 1 y 0.95 k 1 v 0.98 • 0.984 □ 1.047"),
    ([$C = 35$], "l 0.998 x 0.998 y 0.949 k 0.998 s 0.864 v 0.96 • 0.958 □ 1.078"),
    ([$C = 40$], "l 0.998 x 0.991 y 0.936 k 0.999 s 0.796 v 0.981 • 0.948 □ 1.09"),
    ([$C = 45$], "l 0.999 x 0.985 y 0.93 k 0.999 s 0.756 • 0.928 □ 1.11"),
    ([$C = 50$], "l 0.999 x 0.987 y 0.932 k 0.991 s 0.795 v 0.931 • 0.936 □ 1.12"),
    ([$C = 55$], "l 0.998 x 0.987 y 0.926 k 0.998 v 0.9 • 0.96 □ 1.172"),
    ([$C = 60$], "l 0.998 x 0.981 y 0.928 k 0.998 • 0.974 □ 1.236"),
    ([$C = 65$], "l 0.998 x 0.978 y 0.915 k 0.989 s 0.781 • 0.928 □ 1.222"),
    ([$C = 70$], "l 0.998 x 0.976 y 0.914 k 0.989 s 0.761 • 0.923 □ 1.236"),
)

#let data-15-11 = (
    ([reducemore=0], "l 1.001 x 0.997 y 1 k 1.007 s 1.008 v 1 • 1.004 □ 1.001 △ 1.313"),
    ([reducemore=15], "l 1 x 1 y 1 k 1 s 1 v 1 • 1 □ 1 △ 1"),
    ([reducemore=30], "l 1.004 x 1.007 y 1.002 k 1.005 s 1.009 v 0.995 • 1.004 □ 1.001 △ 0.943"),
    ([reducemore=45], "l 1 x 1.004 y 0.996 k 1.001 s 1.006 v 0.992 • 1 □ 1.002 △ 0.935"),
    ([reducemore=60], "l 1.003 x 1.006 y 0.998 k 1.004 s 1.008 v 0.994 • 1.001 □ 1.015 △ 0.928"),
    ([reducemore=100], "l 1.006 x 0.942 y 1 k 0.99 s 1 v 1 • 0.989 □ 1.098 △ 0.975"),
    ([reducemore=200], "l 0.991 x 0.95 y 1.003 k 1.026 s 1.009 v 1.001 • 0.996 □ 1.095 △ 0.923"),
    ([reducemore=400], "l 1.026 x 0.95 y 0.992 k 1.222 s 1.013 v 1.02 • 1.034 □ 1.255 △ 1.012"),
    ([reducemore=800], "l 1.026 x 1.04 y 0.993 k 1.446 s 1.06 v 1.021 • 1.088 □ 1.186 △ 1.024"),
    ([reducemore=1600], "l 1.026 x 1.165 y 1.006 k 1.446 s 1.057 v 1.024 • 1.111 □ 1.098 △ 0.846"),
    ([reducemore=3200], "l 1.026 x 1.246 y 1.03 k 1.446 s 1.151 v 1.028 • 1.145 □ 1.149 △ 0.774"),
)

#let data-15-12 = (
    ([$R = 20$], "l 0.175 x 0.339 y 0.265 k 1.026 s 0.991 v 0.95 • 0.498"),
    ([$R = 15$], "l 0.413 x 0.351 y 0.265 k 1.008 s 0.901 v 0.922 • 0.564"),
    ([$R = 12$], "l 0.3 x 0.357 y 0.294 k 1.035 s 0.874 v 0.909 • 0.544"),
    ([$R = 10$], "l 0.437 x 0.374 y 0.334 k 1.095 s 0.938 v 0.913 • 0.609"),
    ([$R = 8$], "l 0.413 x 0.454 y 0.368 k 1.165 s 0.915 v 0.867 • 0.632"),
    ([$R = 6$], "l 0.362 x 0.528 y 0.427 k 1.226 s 1.023 v 0.95 • 0.678"),
    ([$R = 5$], "l 0.525 x 0.701 y 0.495 k 2.545 s 1 v 0.954 • 0.873"),
    ([$R = 4$], "l 0.638 x 1.086 y 0.584 k 2.243 s 1.012 v 2.365 • 1.138"),
    ([$R = 3$], "l 1.099 x 1.505 y 1.068 k 3.2 s 2.368 v 3.514 • 1.901"),
)

#let ypos-15-12 = (0.0, 22.7, 38.6, 50.4, 69.0, 100.2, 118.8, 150.0, 211.8)

#let data-15-13 = (
    ([Life], "l 1 l 1.077 l 1.126 l 1.138"),
    ([Lex], "x 0.734 x 1 x 1.008 x 1.023"),
    ([Yacc], "y 0.957 y 0.961 y 0.967 y 0.997 y 0.998"),
    ([Knuth–B], "k 0.97 k 0.977 k 0.992 k 1"),
    ([Simple], "s 0.998 s 1.002 s 1.005"),
    ([VLIW], "v 1 v 1.007 v 1.038 v 1.057"),
)

#let data-15-14 = (
    ([betacontract], "l 0.699 x 0.607 y 0.912 k 0.811 s 1.327 v 0.968 • 0.859"),
    ([deadvars], "l 0.923 x 0.748 y 0.968 k 1.276 s 1.011 v 1.008 • 0.977"),
    ([selectopt], "l 0.828 k 0.917 s 0.98 • 0.906"),
    ([dropargs], "l 0.786 x 0.873 y 1.041 k 0.963 s 0.982 v 1.026 • 0.941"),
    ([eta], "l 0.853 x 0.879 y 0.991 k 0.947 s 1.051 v 1.026 • 0.955"),
    ([uncurry], "l 1.18 x 0.855 y 1.015 k 0.918 s 1.113 v 0.981 • 1.003"),
    ([betaexpand], "l 1.08 x 0.77 y 0.991 k 0.925 s 0.923 v 0.91 • 0.928"),
    ([cross-module], "l 1.003 x 0.937 y 1.037 k 1.232 s 1.009 v 0.978 • 1.029"),
    ([argrep], "l 0.847 x 0.854 y 0.996 k 0.942 s 1.07 v 0.988 • 0.946"),
    ([（η 前的 β 轮数）$=1$], "l 0.838 x 1.222 y 0.964 k 1.084 s 0.935 v 1.037 • 1.006"),
    ([rounds=0], "l 0.938 x 1.268 y 1.013 k 1.032 s 1.083 v 1.075 • 1.064"),
    ([rounds=3], "l 1.008 x 1.108 y 0.964 k 1 s 1.04 v 0.988 • 1.017"),
    ([rounds=6], "l 1.001 x 1.07 y 0.965 k 1.009 s 0.902 v 0.951 • 0.981"),
    ([maxregs=19], "l 1.002 x 1.069 y 0.98 k 1.067 s 1.002 v 0.86 • 0.993"),
    ([maxregs=16], "l 1.003 x 1.073 y 0.973 k 1.065 s 1.003 v 0.843 • 0.99"),
    ([maxregs=8], "l 0.842 x 1.223 y 0.977 k 1.089 s 1.002 v 0.999 • 1.016"),
    ([maxregs=7], "l 0.838 x 1.202 y 0.97 k 1.085 s 0.906 v 0.96 • 0.987"),
    ([maxregs=6], "l 0.839 x 1.23 y 1.01 k 1.108 s 1.052 v 1.037 • 1.039"),
    ([maxregs=5], "l 0.845 x 1.215 y 1.004 k 1.112 s 1.051 v 1.003 • 1.032"),
    ([maxregs=4], "l 0.848 x 1.187 y 1.023 k 1.12 s 1.048 v 1.011 • 1.034"),
    ([$C = −25$], "l 1.004 x 1.276 y 0.964 k 1.104 s 1.028 v 1.087 • 1.073"),
    ([$C = −20$], "l 1.002 x 1.246 y 0.957 k 1.106 s 1.033 v 1.04 • 1.06"),
    ([$C = −15$], "l 0.997 x 1.242 y 1.004 k 0.977 s 1.027 v 1.064 • 1.049"),
    ([$C = 0$], "l 0.991 x 1.092 y 1.006 k 1.04 s 0.863 v 1.006 • 0.997"),
    ([$C = 5$], "l 1.003 x 1.081 y 1 k 1.036 s 0.901 v 0.989 • 1"),
    ([$C = 40$], "l 0.99 x 1.059 y 0.896 k 1.056 s 0.957 v 0.994 • 0.99"),
    ([调度], "l 0.869 x 0.833 y 0.967 k 0.896 s 0.909 v 0.907 • 0.896"),
)

#let data-15-15 = (
    ([$R = 3$], "l 1.159 x 0.985 y 0.97 k 0.943 s 0.997 v 1.009 • 1.008"),
    ([$R = 4$], "l 1.161 x 0.981 y 0.989 k 1.02 s 1.014 v 1.084 • 1.039"),
    ([$R = 5$], "l 1.152 x 1.048 y 0.996 k 0.987 s 1.009 v 1.134 • 1.052"),
    ([$R = 6$], "l 1.137 x 1.037 y 0.975 k 1.059 s 1.009 v 1.093 • 1.051"),
    ([$R = 8$], "l 1.125 x 1.067 y 0.98 k 1.054 s 1.012 v 1.079 • 1.052"),
    ([$R = 10$], "l 1.113 x 1.048 y 0.971 k 1.04 s 1.009 v 1.082 • 1.043"),
    ([$R = 12$], "l 1.103 x 1.034 y 0.978 k 1.031 s 0.975 v 1.061 • 1.029"),
    ([$R = 15$], "l 1.087 x 1.075 y 0.952 k 1.024 s 0.963 v 1.066 • 1.026"),
    ([$R = 20$], "l 1.074 x 1.049 y 0.868 k 0.957 s 0.959 v 1.074 • 0.994"),
)
