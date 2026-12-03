#import "drawing.typ": *

// 第 2 章（Part 1: 2.1–2.3）插图与内嵌状态转移图

// 2.2 节边注图：错误状态 s_e（PDF p.56 / p.30）
#let ch02-mfig-error-state = diagram(114, 70, width: 42%, {
  state(36, 50, text(size: 8.5pt)[$s_e$])
  self-loop(36, 50, r: 12, angle: -100deg, spread: 25deg, loop-dist: 27)
  label(70, 22, text(size: 8pt)[#emph[任意字符]])
})

// 图 2.1(b)：识别单词 "new" 的状态转移图（PDF p.57 / p.31）
#let ch02-fig-2-1-b = diagram(100, 158, width: 55%, {
  arrow((50, 4), (50, 18))
  state(50, 30, text(size: 8.5pt)[$s_0$])
  arrow((50, 42), (50, 56))
  label(61, 49, text(size: 8.2pt)[#raw("n")])
  state(50, 68, text(size: 8.5pt)[$s_1$])
  arrow((50, 80), (50, 94))
  label(61, 87, text(size: 8.2pt)[#raw("e")])
  state(50, 106, text(size: 8.5pt)[$s_2$])
  arrow((50, 118), (50, 132))
  label(61, 125, text(size: 8.2pt)[#raw("w")])
  state(50, 144, text(size: 8.5pt)[$s_3$], accept: true)
})

// 2.2 节内嵌图：识别 while 的状态转移图（PDF p.57 / p.31）
#let ch02-fa-while = diagram(274, 44, width: 74%, {
  state(34, 26, text(size: 8.5pt)[$s_0$], start: true, start-len: 16)
  state(78, 26, text(size: 8.5pt)[$s_1$])
  state(122, 26, text(size: 8.5pt)[$s_2$])
  state(166, 26, text(size: 8.5pt)[$s_3$])
  state(210, 26, text(size: 8.5pt)[$s_4$])
  state(254, 26, text(size: 8.5pt)[$s_5$], accept: true)
  arrow((34, 26), (78, 26), gap: 12)
  label(56, 15, text(size: 8.2pt)[#raw("w")])
  arrow((78, 26), (122, 26), gap: 12)
  label(100, 15, text(size: 8.2pt)[#raw("h")])
  arrow((122, 26), (166, 26), gap: 12)
  label(144, 15, text(size: 8.2pt)[#raw("i")])
  arrow((166, 26), (210, 26), gap: 12)
  label(188, 15, text(size: 8.2pt)[#raw("l")])
  arrow((210, 26), (254, 26), gap: 12)
  label(232, 15, text(size: 8.2pt)[#raw("e")])
})

// 2.2 节内嵌图：识别 new 与 not 的状态转移图（PDF p.57 / p.31）
#let ch02-fa-new-not = diagram(210, 88, width: 58%, {
  state(36, 44, text(size: 8.5pt)[$s_0$], start: true, start-len: 16)
  state(80, 44, text(size: 8.5pt)[$s_1$])
  arrow((36, 44), (80, 44), gap: 12)
  label(58, 34, text(size: 8.2pt)[#raw("n")])

  state(128, 22, text(size: 8.5pt)[$s_2$])
  state(176, 22, text(size: 8.5pt)[$s_3$], accept: true)
  arrow((80, 44), (128, 22), gap: 12)
  label(99, 25, text(size: 8.2pt)[#raw("e")])
  arrow((128, 22), (176, 22), gap: 12)
  label(152, 12, text(size: 8.2pt)[#raw("w")])

  state(128, 66, text(size: 8.5pt)[$s_4$])
  state(176, 66, text(size: 8.5pt)[$s_5$], accept: true)
  arrow((80, 44), (128, 66), gap: 12)
  label(99, 63, text(size: 8.2pt)[#raw("o")])
  arrow((128, 66), (176, 66), gap: 12)
  label(152, 56, text(size: 8.2pt)[#raw("t")])
})

// 2.2 节内嵌图：合并后的 new、not 与 while 识别器（PDF p.58 / p.32）
#let ch02-fa-new-not-while = diagram(292, 124, width: 80%, {
  state(36, 44, text(size: 8.5pt)[$s_0$], start: true, start-len: 16)
  state(82, 44, text(size: 8.5pt)[$s_1$])
  arrow((36, 44), (82, 44), gap: 12)
  label(59, 34, text(size: 8.2pt)[#raw("n")])

  state(128, 22, text(size: 8.5pt)[$s_2$])
  state(174, 22, text(size: 8.5pt)[$s_3$], accept: true)
  arrow((82, 44), (128, 22), gap: 12)
  label(100, 25, text(size: 8.2pt)[#raw("e")])
  arrow((128, 22), (174, 22), gap: 12)
  label(151, 12, text(size: 8.2pt)[#raw("w")])

  state(128, 66, text(size: 8.5pt)[$s_4$])
  state(174, 66, text(size: 8.5pt)[$s_5$], accept: true)
  arrow((82, 44), (128, 66), gap: 12)
  label(100, 63, text(size: 8.2pt)[#raw("o")])
  arrow((128, 66), (174, 66), gap: 12)
  label(151, 56, text(size: 8.2pt)[#raw("t")])

  state(82, 104, text(size: 8.5pt)[$s_6$])
  arrow((36, 44), (82, 104), gap: 12)
  label(66, 68, text(size: 8.2pt)[#raw("w")])
  state(128, 104, text(size: 8.5pt)[$s_7$])
  state(174, 104, text(size: 8.5pt)[$s_8$])
  state(220, 104, text(size: 8.5pt)[$s_9$])
  state(266, 104, text(size: 7.8pt)[$s_10$], accept: true)
  arrow((82, 104), (128, 104), gap: 12)
  label(105, 94, text(size: 8.2pt)[#raw("h")])
  arrow((128, 104), (174, 104), gap: 12)
  label(151, 94, text(size: 8.2pt)[#raw("i")])
  arrow((174, 104), (220, 104), gap: 12)
  label(197, 94, text(size: 8.2pt)[#raw("l")])
  arrow((220, 104), (266, 104), gap: 12)
  label(243, 94, text(size: 8.2pt)[#raw("e")])
})

// 2.2.2 节内嵌图：识别特定数值 113.4 的状态转移图（PDF p.60 / p.34）
#let ch02-fa-113-4 = diagram(274, 44, width: 74%, {
  state(34, 26, text(size: 8.5pt)[$s_0$], start: true, start-len: 16)
  state(78, 26, text(size: 8.5pt)[$s_1$])
  state(122, 26, text(size: 8.5pt)[$s_2$])
  state(166, 26, text(size: 8.5pt)[$s_3$])
  state(210, 26, text(size: 8.5pt)[$s_4$])
  state(254, 26, text(size: 8.5pt)[$s_5$], accept: true)
  arrow((34, 26), (78, 26), gap: 12)
  label(56, 15, text(size: 8.2pt)[#raw("1")])
  arrow((78, 26), (122, 26), gap: 12)
  label(100, 15, text(size: 8.2pt)[#raw("1")])
  arrow((122, 26), (166, 26), gap: 12)
  label(144, 15, text(size: 8.2pt)[#raw("3")])
  arrow((166, 26), (210, 26), gap: 12)
  label(188, 15, text(size: 8.2pt)[#raw("'.'")])
  arrow((210, 26), (254, 26), gap: 12)
  label(232, 15, text(size: 8.2pt)[#raw("4")])
})

// 2.2.2 节内嵌图：无循环的无穷整数路径尝试（PDF p.60 / p.34）
#let ch02-fa-int-infinite = diagram(318, 98, width: 84%, {
  state(36, 52, text(size: 8.5pt)[$s_0$], start: true, start-len: 16)
  state(88, 78, text(size: 8.5pt)[$s_1$], accept: true)
  arrow((36, 52), (88, 78), gap: 12)
  label(66, 56, text(size: 8pt)[#raw("0")])

  state(88, 26, text(size: 8.5pt)[$s_2$], accept: true)
  arrow((36, 52), (88, 26), gap: 12)
  label(52, 29, text(size: 7.8pt)[#raw("1...9")])
  state(140, 26, text(size: 8.5pt)[$s_3$], accept: true)
  state(192, 26, text(size: 8.5pt)[$s_4$], accept: true)
  state(244, 26, text(size: 8.5pt)[$s_5$], accept: true)
  arrow((88, 26), (140, 26), gap: 12)
  label(114, 14, text(size: 7.8pt)[#raw("0...9")])
  arrow((140, 26), (192, 26), gap: 12)
  label(166, 14, text(size: 7.8pt)[#raw("0...9")])
  arrow((192, 26), (244, 26), gap: 12)
  label(218, 14, text(size: 7.8pt)[#raw("0...9")])
  arrow((256, 26), (288, 26))
  label(272, 14, text(size: 7.8pt)[#raw("0...9")])
  label(301, 26, text(size: 9pt)[$dots.h$])
})

// 2.2.2 节与 2.3 节边注图：无符号整数的有限自动机（PDF p.60 / p.34 与 p.63 / p.37）
#let ch02-mfig-uint = diagram(140, 120, width: 42%, {
  state(38, 74, text(size: 8.5pt)[$s_0$], start: true, start-len: 16)
  state(82, 48, text(size: 8.5pt)[$s_2$], accept: true)
  arrow((38, 74), (82, 48), gap: 12)
  label(49, 53, text(size: 7.8pt)[#raw("1...9")])
  self-loop(82, 48, r: 12, angle: -90deg, spread: 24deg, loop-dist: 24)
  label(113, 20, text(size: 7.8pt)[#raw("0...9")])
  state(82, 100, text(size: 8.5pt)[$s_1$], accept: true)
  arrow((38, 74), (82, 100), gap: 12)
  label(66, 80, text(size: 8pt)[#raw("0")])
})

// 2.2.2 节边注图：标识符的 FA（PDF p.61 / p.35）
#let ch02-mfig-ident = diagram(166, 92, width: 48%, {
  state(36, 56, text(size: 8.5pt)[$s_0$], start: true, start-len: 14)
  state(96, 56, text(size: 8.5pt)[$s_1$], accept: true)
  arrow((36, 56), (96, 56), gap: 12)
  label(66, 72, align(center, text(size: 7.5pt)[#raw("a...z,")\ #raw("A...Z")]))
  self-loop(96, 56, r: 12, angle: -90deg, spread: 24deg, loop-dist: 24)
  label(134, 28, align(left, text(size: 7.5pt)[#raw("a...z,")\ #raw("A...Z,")\ #raw("0...9")]))
})

// 2.3 节内嵌双面板图(a)：由 bow | row 导出的 FA（PDF p.63 / p.37）
#let ch02-fa-bow-row-a = diagram(184, 92, width: 92%, {
  state(32, 46, text(size: 8.5pt)[$s_0$], start: true, start-len: 14)
  state(74, 24, text(size: 8.5pt)[$s_1$])
  state(118, 24, text(size: 8.5pt)[$s_2$])
  state(162, 24, text(size: 8.5pt)[$s_3$], accept: true)
  arrow((32, 46), (74, 24), gap: 12)
  label(49, 27, text(size: 8pt)[#raw("b")])
  arrow((74, 24), (118, 24), gap: 12)
  label(96, 14, text(size: 8pt)[#raw("o")])
  arrow((118, 24), (162, 24), gap: 12)
  label(140, 14, text(size: 8pt)[#raw("w")])

  state(74, 68, text(size: 8.5pt)[$s_4$])
  state(118, 68, text(size: 8.5pt)[$s_5$])
  state(162, 68, text(size: 8.5pt)[$s_6$], accept: true)
  arrow((32, 46), (74, 68), gap: 12)
  label(49, 65, text(size: 8pt)[#raw("r")])
  arrow((74, 68), (118, 68), gap: 12)
  label(96, 58, text(size: 8pt)[#raw("o")])
  arrow((118, 68), (162, 68), gap: 12)
  label(140, 58, text(size: 8pt)[#raw("w")])
})

// 2.3 节内嵌双面板图(b)：由 (b | r) ow 导出的 FA（PDF p.63 / p.37）
#let ch02-fa-bow-row-b = diagram(184, 92, width: 92%, {
  state(32, 46, text(size: 8.5pt)[$s_0$], start: true, start-len: 14)
  state(74, 24, text(size: 8.5pt)[$s_1$])
  state(74, 68, text(size: 8.5pt)[$s_4$])
  state(118, 46, text(size: 8.5pt)[$s_2$])
  state(162, 46, text(size: 8.5pt)[$s_3$], accept: true)

  arrow((32, 46), (74, 24), gap: 12)
  label(49, 27, text(size: 8pt)[#raw("b")])
  arrow((32, 46), (74, 68), gap: 12)
  label(49, 65, text(size: 8pt)[#raw("r")])
  arrow((74, 24), (118, 46), gap: 12)
  label(100, 27, text(size: 8pt)[#raw("o")])
  arrow((74, 68), (118, 46), gap: 12)
  label(100, 65, text(size: 8pt)[#raw("o")])
  arrow((118, 46), (162, 46), gap: 12)
  label(140, 36, text(size: 8pt)[#raw("w")])
})

// 2.3.2 节内嵌图：C/C++/JAVA 多行注释 /* ... */ 的 FA（PDF p.66 / p.40）
#let ch02-fa-comment = diagram(252, 96, width: 70%, {
  state(36, 48, text(size: 8.5pt)[$s_0$], start: true, start-len: 14)
  state(82, 48, text(size: 8.5pt)[$s_1$])
  state(128, 48, text(size: 8.5pt)[$s_2$])
  state(174, 48, text(size: 8.5pt)[$s_3$])
  state(220, 48, text(size: 8.5pt)[$s_4$], accept: true)

  arrow((36, 48), (82, 48), gap: 12)
  label(59, 38, text(size: 8.2pt)[#raw("/")])
  arrow((82, 48), (128, 48), gap: 12)
  label(105, 38, text(size: 8.2pt)[#raw("*")])
  arrow((128, 48), (174, 48), gap: 12)
  label(151, 38, text(size: 8.2pt)[#raw("*")])
  arrow((174, 48), (220, 48), gap: 12)
  label(197, 38, text(size: 8.2pt)[#raw("/")])

  self-loop(128, 48, r: 12, angle: -90deg, spread: 24deg, loop-dist: 24)
  label(150, 20, text(size: 8pt)[#raw("^*")])

  self-loop(174, 48, r: 12, angle: -90deg, spread: 24deg, loop-dist: 24)
  label(194, 20, text(size: 8pt)[#raw("*")])

  curved-arrow((168, 58.4), (134, 58.4), bend: -18, gap: 0)
  label(166, 82, text(size: 8pt)[#raw("^(*|/)")])
})

// 2.3.2 节边注图：寄存器名的 FA（PDF p.67 / p.41）
#let ch02-mfig-register = diagram(114, 134, width: 34%, {
  arrow((44, 6), (44, 20))
  state(44, 32, text(size: 8.5pt)[$s_0$])
  arrow((44, 44), (44, 58))
  label(53, 51, text(size: 8.2pt)[#raw("r")])
  state(44, 70, text(size: 8.5pt)[$s_1$])
  arrow((44, 82), (44, 96))
  label(24, 89, text(size: 7.8pt)[#raw("0...9")])
  state(44, 108, text(size: 8.5pt)[$s_2$], accept: true)
  self-loop(44, 108, r: 12, angle: 0deg, spread: 26deg, loop-dist: 24)
  label(76, 88, text(size: 7.8pt)[#raw("0...9")])
})

// 2.3.2 节内嵌图：限定编号范围 [0, 31] 的寄存器名 FA（PDF p.67 / p.41）
#let ch02-fa-reg32 = diagram(210, 120, width: 58%, {
  state(36, 60, text(size: 8.5pt)[$s_0$], start: true, start-len: 14)
  state(80, 60, text(size: 8.5pt)[$s_1$])
  arrow((36, 60), (80, 60), gap: 12)
  label(58, 50, text(size: 8.2pt)[#raw("r")])

  state(130, 24, text(size: 8.5pt)[$s_2$], accept: true)
  state(182, 24, text(size: 8.5pt)[$s_3$], accept: true)
  arrow((80, 60), (130, 24), gap: 12)
  label(96, 32, text(size: 7.8pt)[#raw("0...2")])
  arrow((130, 24), (182, 24), gap: 12)
  label(156, 13, text(size: 7.8pt)[#raw("0...9")])

  state(130, 60, text(size: 8.5pt)[$s_5$], accept: true)
  state(182, 60, text(size: 8.5pt)[$s_6$], accept: true)
  arrow((80, 60), (130, 60), gap: 12)
  label(105, 51, text(size: 8pt)[#raw("3")])
  arrow((130, 60), (182, 60), gap: 12)
  label(156, 50, text(size: 7.8pt)[#raw("0,1")])

  state(130, 96, text(size: 8.5pt)[$s_4$], accept: true)
  arrow((80, 60), (130, 96), gap: 12)
  label(96, 88, text(size: 7.8pt)[#raw("4...9")])
})

// 第 2 章第 2 部分（2.4 节）插图与边注图：图 2.3 至图 2.11 及所有正文中/边注小图

// 内部辅助：带标签的直线状态转移箭头（连接圆周，避免穿过节点圆心）
#let trans(a, b, r: 12, lbl: none, lx: 0, ly: -8, pen: 0.6pt) = {
  arrow(a, b, gap: r, pen: pen, size: 4)
  if lbl != none {
    let mx = (a.at(0) + b.at(0)) / 2 + lx
    let my = (a.at(1) + b.at(1)) / 2 + ly
    label(mx, my, text(size: 8.2pt, lbl))
  }
}

// 图 2.3：构造循环（PDF p.71）
#let ch02-fig-2-3 = diagram(340, 120, width: 88%, {
  // 三个核心概念标签
  label(56, 56, text(size: 9.5pt, weight: "bold")[RE])
  label(134, 96, text(size: 9.5pt, weight: "bold")[NFA])
  label(212, 56, text(size: 9.5pt, weight: "bold")[DFA])

  let to-pt(p) = p.map(x => x * 1pt)

  // Kleene 构造：DFA -> RE（顶部大弧线）
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((210, 46))),
    curve.cubic(to-pt((196, 15)), to-pt((70, 15)), to-pt((56, 46))),
  ))
  head((56, 46), direction((64, 24), (56, 46)), pen: 0.65pt, size: 4.5)
  label(134, 11, text(size: 8.5pt)[Kleene 构造])

  // Thompson 构造：RE -> NFA（左下弧线）
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((56, 65))),
    curve.quad(to-pt((62, 96)), to-pt((116, 96))),
  ))
  head((116, 96), (1, 0), pen: 0.65pt, size: 4.5)
  label(44, 96, align(center, text(size: 8.5pt)[Thompson\ 构造]))

  // 子集构造：NFA -> DFA（右下弧线）
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((152, 96))),
    curve.quad(to-pt((206, 96)), to-pt((212, 65))),
  ))
  head((212, 65), (0, -1), pen: 0.65pt, size: 4.5)
  label(234, 96, text(size: 8.5pt)[子集构造])

  // DFA 最小化：DFA 左侧自环
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((206, 46))),
    curve.cubic(to-pt((178, 25)), to-pt((178, 87)), to-pt((206, 66))),
  ))
  head((206, 66), direction((190, 80), (206, 66)), pen: 0.65pt, size: 4.5)
  label(144, 56, text(size: 8.5pt)[DFA 最小化])

  // 词法分析器代码：DFA 向右上引出
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((216, 46))),
    curve.quad(to-pt((222, 22)), to-pt((258, 22))),
  ))
  head((258, 22), (1, 0), pen: 0.65pt, size: 4.5)
  label(296, 22, text(size: 8.5pt)[词法分析器代码])
})

// 2.4.1 行间小图（PDF p.71 下）：FA_m 与 FA_n
#let ch02-p2-fa-mn-pair = diagram(228, 44, width: 62%, {
  state(36, 24, text(size: 8.5pt)[$n_0$], r: 11, start: true, start-len: 16)
  state(84, 24, text(size: 8.5pt)[$n_1$], r: 11, accept: true)
  trans((36, 24), (84, 24), r: 11, lbl: [m], lx: 0, ly: -8)

  state(152, 24, text(size: 8.5pt)[$n_0$], r: 11, start: true, start-len: 16)
  state(200, 24, text(size: 8.5pt)[$n_1$], r: 11, accept: true)
  trans((152, 24), (200, 24), r: 11, lbl: [n], lx: 0, ly: -8)
})

// 2.4.1 行间小图（PDF p.72 上）：mn 的 FA
#let ch02-p2-fa-mn-concat = diagram(216, 44, width: 58%, {
  state(34, 24, text(size: 8.5pt)[$n_0$], r: 11, start: true, start-len: 16)
  state(82, 24, text(size: 8.5pt)[$n_1$], r: 11)
  state(130, 24, text(size: 8.5pt)[$n_2$], r: 11)
  state(178, 24, text(size: 8.5pt)[$n_3$], r: 11, accept: true)
  trans((34, 24), (82, 24), r: 11, lbl: [m], lx: 0, ly: -8)
  trans((82, 24), (130, 24), r: 11, lbl: [$epsilon$], lx: 0, ly: -8)
  trans((130, 24), (178, 24), r: 11, lbl: [n], lx: 0, ly: -8)
})

// 2.4.1 行间小图（PDF p.72 中）：a^* 与 ab 的 FA
#let ch02-p2-fa-astar-ab-pair = diagram(228, 62, width: 62%, {
  state(36, 44, text(size: 8.5pt)[$n_0$], r: 11, start: true, start-len: 16, accept: true)
  self-loop(36, 44, r: 11, angle: -90deg, loop-dist: 20, label-body: text(size: 8.2pt)[a], label-offset: 6)

  state(108, 44, text(size: 8.5pt)[$n_0$], r: 11, start: true, start-len: 16)
  state(154, 44, text(size: 8.5pt)[$n_1$], r: 11)
  state(200, 44, text(size: 8.5pt)[$n_2$], r: 11, accept: true)
  trans((108, 44), (154, 44), r: 11, lbl: [a], lx: 0, ly: -8)
  trans((154, 44), (200, 44), r: 11, lbl: [b], lx: 0, ly: -8)
})

// 2.4.1 行间小图（PDF p.72 下）：a^*ab 的 NFA
#let ch02-p2-fa-astarab = diagram(216, 62, width: 58%, {
  state(34, 44, text(size: 8.5pt)[$n_0$], r: 11, start: true, start-len: 16)
  self-loop(34, 44, r: 11, angle: -90deg, loop-dist: 20, label-body: text(size: 8.2pt)[a], label-offset: 6)
  state(82, 44, text(size: 8.5pt)[$n_1$], r: 11)
  state(130, 44, text(size: 8.5pt)[$n_2$], r: 11)
  state(178, 44, text(size: 8.5pt)[$n_3$], r: 11, accept: true)
  trans((34, 44), (82, 44), r: 11, lbl: [$epsilon$], lx: 0, ly: -8)
  trans((82, 44), (130, 44), r: 11, lbl: [a], lx: 0, ly: -8)
  trans((130, 44), (178, 44), r: 11, lbl: [b], lx: 0, ly: -8)
})

// 图 2.4：正则表达式算子的平凡 NFA（PDF p.74）
#let ch02-fig-2-4 = diagram(430, 214, width: 96%, {
  let r = 11
  let st(x, y, name, ..kw) = state(x, y, text(size: 8.2pt, name), r: r, ..kw)

  // (a) a 的 NFA
  st(36, 24, [$n_0$], start: true, start-len: 15)
  st(82, 24, [$n_1$], accept: true)
  trans((36, 24), (82, 24), r: r, lbl: [a], ly: -8)
  label(59, 52, text(size: 8.5pt)[(a) $a$ 的 NFA])

  // (b) b 的 NFA
  st(152, 24, [$n_2$], start: true, start-len: 15)
  st(198, 24, [$n_3$], accept: true)
  trans((152, 24), (198, 24), r: r, lbl: [b], ly: -8)
  label(175, 52, text(size: 8.5pt)[(b) $b$ 的 NFA])

  // (c) ab 的 NFA
  st(260, 24, [$n_0$], start: true, start-len: 15)
  st(306, 24, [$n_1$])
  st(352, 24, [$n_2$])
  st(398, 24, [$n_3$], accept: true)
  trans((260, 24), (306, 24), r: r, lbl: [a], ly: -8)
  trans((306, 24), (352, 24), r: r, lbl: [$epsilon$], ly: -8)
  trans((352, 24), (398, 24), r: r, lbl: [b], ly: -8)
  label(329, 52, text(size: 8.5pt)[(c) $a b$ 的 NFA])

  // (d) a | b 的 NFA
  st(38, 132, [$n_4$], start: true, start-len: 15)
  st(84, 102, [$n_0$])
  st(130, 102, [$n_1$])
  st(84, 162, [$n_2$])
  st(130, 162, [$n_3$])
  st(176, 132, [$n_5$], accept: true)
  trans((38, 132), (84, 102), r: r, lbl: [$epsilon$], lx: -4, ly: -7)
  trans((38, 132), (84, 162), r: r, lbl: [$epsilon$], lx: -4, ly: 7)
  trans((84, 102), (130, 102), r: r, lbl: [a], ly: -8)
  trans((84, 162), (130, 162), r: r, lbl: [b], ly: -8)
  trans((130, 102), (176, 132), r: r, lbl: [$epsilon$], lx: 4, ly: -7)
  trans((130, 162), (176, 132), r: r, lbl: [$epsilon$], lx: 4, ly: 7)
  label(107, 196, text(size: 8.5pt)[(d) $a | b$ 的 NFA])

  // (e) a^* 的 NFA
  st(250, 132, [$n_6$], start: true, start-len: 15)
  st(298, 132, [$n_0$])
  st(346, 132, [$n_1$])
  st(394, 132, [$n_7$], accept: true)
  trans((250, 132), (298, 132), r: r, lbl: [$epsilon$], ly: -8)
  trans((298, 132), (346, 132), r: r, lbl: [a], ly: -8)
  trans((346, 132), (394, 132), r: r, lbl: [$epsilon$], ly: -8)
  // 顶部反向 epsilon 弧：n_1 -> n_0
  curved-arrow((346, 132 - r), (298, 132 - r), bend: 36, pen: 0.6pt)
  label(322, 95, text(size: 8.2pt)[$epsilon$])
  // 底部前向 epsilon 弧：n_6 -> n_7
  curved-arrow((250, 132 + r), (394, 132 + r), bend: 44, pen: 0.6pt)
  label(322, 173, text(size: 8.2pt)[$epsilon$])
  label(322, 196, text(size: 8.5pt)[(e) $a^*$ 的 NFA])
})

// 2.4.1 边注图（PDF p.74）：aa^*b 的 DFA
#let ch02-p2-mfig-p74 = diagram(96, 140, width: 28%, {
  let r = 11
  arrow((38, 6), (38, 21), pen: 0.6pt, size: 4)
  state(38, 32, text(size: 8.5pt)[$d_0$], r: r)
  arrow((38, 43), (38, 67), pen: 0.6pt, size: 4)
  label(47, 55, text(size: 8.2pt)[a])
  state(38, 78, text(size: 8.5pt)[$d_1$], r: r)
  self-loop(38, 78, r: r, angle: 0deg, loop-dist: 20, label-body: text(size: 8.2pt)[a], label-offset: 6)
  arrow((38, 89), (38, 113), pen: 0.6pt, size: 4)
  label(47, 101, text(size: 8.2pt)[b])
  state(38, 124, text(size: 8.5pt)[$d_2$], r: r, accept: true)
})

// 图 2.5：将 Thompson 构造应用于 a(b | c)^*（PDF p.75）
#let ch02-fig-2-5 = diagram(440, 376, width: 96%, {
  let r = 10.5
  let st(x, y, name, ..kw) = state(x, y, text(size: 8pt, name), r: r, ..kw)

  // (a) a、b 和 c 的 NFA
  st(74, 22, [$n_0$], start: true, start-len: 14)
  st(118, 22, [$n_1$], accept: true)
  trans((74, 22), (118, 22), r: r, lbl: [a], ly: -8)

  st(198, 22, [$n_2$], start: true, start-len: 14)
  st(242, 22, [$n_3$], accept: true)
  trans((198, 22), (242, 22), r: r, lbl: [b], ly: -8)

  st(322, 22, [$n_4$], start: true, start-len: 14)
  st(366, 22, [$n_5$], accept: true)
  trans((322, 22), (366, 22), r: r, lbl: [c], ly: -8)

  label(220, 48, text(size: 8.5pt)[(a) $a$、$b$ 和 $c$ 的 NFA])

  // (b) (b | c) 的 NFA
  let y1 = 130
  st(30, y1, [$n_6$], start: true, start-len: 14)
  st(70, y1 - 26, [$n_2$])
  st(114, y1 - 26, [$n_3$])
  st(70, y1 + 26, [$n_4$])
  st(114, y1 + 26, [$n_5$])
  st(154, y1, [$n_7$], accept: true)
  trans((30, y1), (70, y1 - 26), r: r, lbl: [$epsilon$], lx: -4, ly: -7)
  trans((30, y1), (70, y1 + 26), r: r, lbl: [$epsilon$], lx: -4, ly: 7)
  trans((70, y1 - 26), (114, y1 - 26), r: r, lbl: [b], ly: -8)
  trans((70, y1 + 26), (114, y1 + 26), r: r, lbl: [c], ly: -8)
  trans((114, y1 - 26), (154, y1), r: r, lbl: [$epsilon$], lx: 4, ly: -7)
  trans((114, y1 + 26), (154, y1), r: r, lbl: [$epsilon$], lx: 4, ly: 7)
  label(92, y1 + 74, text(size: 8.5pt)[(b) $(b | c)$ 的 NFA])

  // (c) (b | c)^* 的 NFA
  st(210, y1, [$n_8$], start: true, start-len: 14)
  st(252, y1, [$n_6$])
  st(292, y1 - 26, [$n_2$])
  st(336, y1 - 26, [$n_3$])
  st(292, y1 + 26, [$n_4$])
  st(336, y1 + 26, [$n_5$])
  st(376, y1, [$n_7$])
  st(418, y1, [$n_9$], accept: true)
  trans((210, y1), (252, y1), r: r, lbl: [$epsilon$], ly: -8)
  trans((252, y1), (292, y1 - 26), r: r, lbl: [$epsilon$], lx: -4, ly: -7)
  trans((252, y1), (292, y1 + 26), r: r, lbl: [$epsilon$], lx: -4, ly: 7)
  trans((292, y1 - 26), (336, y1 - 26), r: r, lbl: [b], ly: -8)
  trans((292, y1 + 26), (336, y1 + 26), r: r, lbl: [c], ly: -8)
  trans((336, y1 - 26), (376, y1), r: r, lbl: [$epsilon$], lx: 4, ly: -7)
  trans((336, y1 + 26), (376, y1), r: r, lbl: [$epsilon$], lx: 4, ly: 7)
  trans((376, y1), (418, y1), r: r, lbl: [$epsilon$], ly: -8)
  // 顶部反向 epsilon 弧：n_7 -> n_6
  curved-arrow((376, y1 - r), (252, y1 - r), bend: 80, pen: 0.6pt)
  label(314, y1 - 59, text(size: 8pt)[$epsilon$])
  // 底部前向 epsilon 弧：n_8 -> n_9
  curved-arrow((210, y1 + r), (418, y1 + r), bend: 84, pen: 0.6pt)
  label(314, y1 + 59, text(size: 8pt)[$epsilon$])
  label(314, y1 + 74, text(size: 8.5pt)[(c) $(b | c)^*$ 的 NFA])

  // (d) a(b | c)^* 的 NFA
  let dx = 42
  let y0 = 286
  st(32 + dx, y0, [$n_0$], start: true, start-len: 14)
  st(76 + dx, y0, [$n_1$])
  st(120 + dx, y0, [$n_8$])
  st(164 + dx, y0, [$n_6$])
  st(204 + dx, y0 - 26, [$n_2$])
  st(248 + dx, y0 - 26, [$n_3$])
  st(204 + dx, y0 + 26, [$n_4$])
  st(248 + dx, y0 + 26, [$n_5$])
  st(288 + dx, y0, [$n_7$])
  st(332 + dx, y0, [$n_9$], accept: true)

  trans((32 + dx, y0), (76 + dx, y0), r: r, lbl: [a], ly: -8)
  trans((76 + dx, y0), (120 + dx, y0), r: r, lbl: [$epsilon$], ly: -8)
  trans((120 + dx, y0), (164 + dx, y0), r: r, lbl: [$epsilon$], ly: -8)
  trans((164 + dx, y0), (204 + dx, y0 - 26), r: r, lbl: [$epsilon$], lx: -4, ly: -7)
  trans((164 + dx, y0), (204 + dx, y0 + 26), r: r, lbl: [$epsilon$], lx: -4, ly: 7)
  trans((204 + dx, y0 - 26), (248 + dx, y0 - 26), r: r, lbl: [b], ly: -8)
  trans((204 + dx, y0 + 26), (248 + dx, y0 + 26), r: r, lbl: [c], ly: -8)
  trans((248 + dx, y0 - 26), (288 + dx, y0), r: r, lbl: [$epsilon$], lx: 4, ly: -7)
  trans((248 + dx, y0 + 26), (288 + dx, y0), r: r, lbl: [$epsilon$], lx: 4, ly: 7)
  trans((288 + dx, y0), (332 + dx, y0), r: r, lbl: [$epsilon$], ly: -8)
  // 顶部反向 epsilon 弧：n_7 -> n_6
  curved-arrow((288 + dx, y0 - r), (164 + dx, y0 - r), bend: 80, pen: 0.6pt)
  label(226 + dx, y0 - 59, text(size: 8pt)[$epsilon$])
  // 底部前向 epsilon 弧：n_8 -> n_9
  curved-arrow((120 + dx, y0 + r), (332 + dx, y0 + r), bend: 84, pen: 0.6pt)
  label(226 + dx, y0 + 59, text(size: 8pt)[$epsilon$])
  label(220, y0 + 78, text(size: 8.5pt)[(d) $a(b | c)^*$ 的 NFA])
})

// 2.4.2 与 2.4.4 边注图（PDF p.75, p.85）：a(b | c)^* 的最小 DFA
#let ch02-p2-mfig-a-bc-star = diagram(132, 60, width: 38%, {
  let r = 11
  state(34, 40, text(size: 8.5pt)[$d_0$], r: r, start: true, start-len: 16)
  state(82, 40, text(size: 8.5pt)[$d_1$], r: r, accept: true)
  trans((34, 40), (82, 40), r: r, lbl: [a], ly: -8)
  self-loop(82, 40, r: r, angle: -70deg, loop-dist: 20, label-body: none)
  label(108, 16, text(size: 8.2pt)[b, c])
})
#let ch02-p2-mfig-p75 = ch02-p2-mfig-a-bc-star
#let ch02-p2-mfig-p85 = ch02-p2-mfig-a-bc-star

// 图 2.7(a)：重新编号后的原始 NFA（PDF p.78 上）
#let ch02-fig-2-7a = diagram(376, 138, width: 92%, {
  let r = 10.5
  let st(x, y, name, ..kw) = state(x, y, text(size: 8pt, name), r: r, ..kw)
  let y0 = 70
  st(34, y0, [$n_0$], start: true, start-len: 14)
  st(78, y0, [$n_1$])
  st(122, y0, [$n_2$])
  st(166, y0, [$n_3$])
  st(206, y0 - 24, [$n_4$])
  st(250, y0 - 24, [$n_5$])
  st(206, y0 + 24, [$n_6$])
  st(250, y0 + 24, [$n_7$])
  st(290, y0, [$n_8$])
  st(334, y0, [$n_9$], accept: true)

  trans((34, y0), (78, y0), r: r, lbl: [a], ly: -8)
  trans((78, y0), (122, y0), r: r, lbl: [$epsilon$], ly: -8)
  trans((122, y0), (166, y0), r: r, lbl: [$epsilon$], ly: -8)
  trans((166, y0), (206, y0 - 24), r: r, lbl: [$epsilon$], lx: -4, ly: -7)
  trans((166, y0), (206, y0 + 24), r: r, lbl: [$epsilon$], lx: -4, ly: 7)
  trans((206, y0 - 24), (250, y0 - 24), r: r, lbl: [b], ly: -8)
  trans((206, y0 + 24), (250, y0 + 24), r: r, lbl: [c], ly: -8)
  trans((250, y0 - 24), (290, y0), r: r, lbl: [$epsilon$], lx: 4, ly: -7)
  trans((250, y0 + 24), (290, y0), r: r, lbl: [$epsilon$], lx: 4, ly: 7)
  trans((290, y0), (334, y0), r: r, lbl: [$epsilon$], ly: -8)

  curved-arrow((290, y0 - r), (166, y0 - r), bend: 80, pen: 0.6pt)
  label(228, y0 - 59, text(size: 8pt)[$epsilon$])
  curved-arrow((122, y0 + r), (334, y0 + r), bend: 84, pen: 0.6pt)
  label(228, y0 + 59, text(size: 8pt)[$epsilon$])
})

// 图 2.7(c)：子集构造所得 DFA（PDF p.78 下）
#let ch02-fig-2-7c = diagram(196, 104, width: 52%, {
  let r = 11.5
  let st(x, y, name, ..kw) = state(x, y, text(size: 8.5pt, name), r: r, ..kw)
  st(36, 52, [$d_0$], start: true, start-len: 15)
  st(82, 52, [$d_1$], accept: true)
  st(128, 25, [$d_2$], accept: true)
  st(128, 79, [$d_3$], accept: true)

  trans((36, 52), (82, 52), r: r, lbl: [a], ly: -8)
  trans((82, 52), (128, 25), r: r, lbl: [b], lx: -4, ly: -7)
  trans((82, 52), (128, 79), r: r, lbl: [c], lx: -4, ly: 7)

  self-loop(128, 25, r: r, angle: 0deg, loop-dist: 20, label-body: text(size: 8.2pt)[b], label-offset: 6)
  self-loop(128, 79, r: r, angle: 0deg, loop-dist: 20, label-body: text(size: 8.2pt)[c], label-offset: 6)

  // d_2 与 d_3 之间的双向垂直边
  arrow((123, 35.5), (123, 68.5), pen: 0.6pt, size: 3.8)
  label(116, 52, text(size: 8.2pt)[c])
  arrow((133, 68.5), (133, 35.5), pen: 0.6pt, size: 3.8)
  label(140, 52, text(size: 8.2pt)[b])
})

// 图 2.8：围绕 a 拆分集合（PDF p.81）
#let ch02-fig-2-8 = diagram(420, 146, width: 96%, {
  let r = 9.5
  let nd(x, y, name) = state(x, y, text(size: 8pt, name), r: r, fill: white)
  let boxp(x, y, w, h, lbl, lx, ly) = {
    at(x, y, rect(width: w * 1pt, height: h * 1pt, stroke: 0.6pt, radius: 8pt, fill: none))
    label(lx, ly, text(size: 8pt, fill: luma(25%), lbl))
  }

  // (a) a 未拆分 p_1
  boxp(16, 8, 30, 108, [$p_1$], 31, 106)
  boxp(84, 8, 30, 108, [$p_2$], 99, 106)
  for (yy, l1, l2) in ((24, [$d_i$], [$d_x$]), (52, [$d_j$], [$d_y$]), (80, [$d_k$], [$d_z$])) {
    nd(31, yy, l1)
    nd(99, yy, l2)
    trans((31, yy), (99, yy), r: r, lbl: [a], ly: -7)
  }
  label(65, 134, text(size: 8.5pt)[(a) `a` 未拆分 $p_1$])

  // (b) a 拆分了 p_1
  boxp(148, 8, 30, 108, [$p_1$], 163, 106)
  boxp(216, 8, 30, 38, [$p_2$], 231, 39)
  boxp(216, 50, 30, 66, [$p_3$], 231, 106)
  for (yy, l1, l2) in ((22, [$d_i$], [$d_x$]), (62, [$d_j$], [$d_y$]), (88, [$d_k$], [$d_z$])) {
    nd(163, yy, l1)
    nd(231, yy, l2)
    trans((163, yy), (231, yy), r: r, lbl: [a], ly: -7)
  }
  label(197, 134, text(size: 8.5pt)[(b) `a` 拆分了 $p_1$])

  // (c) 拆分后图 (b) 中的集合
  boxp(288, 8, 30, 38, [$p_4$], 303, 39)
  boxp(356, 8, 30, 38, [$p_2$], 371, 39)
  boxp(288, 50, 30, 66, [$p_5$], 303, 106)
  boxp(356, 50, 30, 66, [$p_3$], 371, 106)
  for (yy, l1, l2) in ((22, [$d_i$], [$d_x$]), (62, [$d_j$], [$d_y$]), (88, [$d_k$], [$d_z$])) {
    nd(303, yy, l1)
    nd(371, yy, l2)
    trans((303, yy), (371, yy), r: r, lbl: [a], ly: -7)
  }
  label(337, 134, text(size: 8.5pt)[(c) 拆分后图 (b) 中的集合])
})

// 图 2.10(b)：“fee | fie”的原 DFA（PDF p.83 下左）
#let ch02-fig-2-10b = diagram(184, 78, width: 100%, {
  let r = 10.5
  let st(x, y, name, ..kw) = state(x, y, text(size: 8.2pt, name), r: r, ..kw)
  st(30, 39, [$s_0$], start: true, start-len: 14)
  st(72, 39, [$s_1$])
  st(114, 18, [$s_2$])
  st(158, 18, [$s_3$], accept: true)
  st(114, 60, [$s_4$])
  st(158, 60, [$s_5$], accept: true)

  trans((30, 39), (72, 39), r: r, lbl: [f], ly: -8)
  trans((72, 39), (114, 18), r: r, lbl: [e], lx: -4, ly: -7)
  trans((72, 39), (114, 60), r: r, lbl: [i], lx: -4, ly: 7)
  trans((114, 18), (158, 18), r: r, lbl: [e], ly: -8)
  trans((114, 60), (158, 60), r: r, lbl: [e], ly: -8)
})

// 图 2.10(c)：“fee | fie”的最小 DFA（PDF p.83 下右）
#let ch02-fig-2-10c = diagram(184, 78, width: 100%, {
  let r = 10.5
  let st(x, y, name, ..kw) = state(x, y, text(size: 8.2pt, name), r: r, ..kw)
  st(30, 39, [$d_0$], start: true, start-len: 14)
  st(74, 39, [$d_1$])
  st(118, 39, [$d_2$])
  st(162, 39, [$d_3$], accept: true)

  trans((30, 39), (74, 39), r: r, lbl: [f], ly: -8)
  trans((74, 39), (118, 39), r: r, lbl: [e, i], ly: -8)
  trans((118, 39), (162, 39), r: r, lbl: [e], ly: -8)
})

// 图 2.11：a(b | c)^* 的 DFA（PDF p.84）
#let ch02-fig-2-11 = diagram(360, 120, width: 92%, {
  let r = 11
  let st(x, y, name, ..kw) = state(x, y, text(size: 8.2pt, name), r: r, ..kw)

  // 辅助绘制三态核心图（dx 偏移）
  let draw-core(dx, start-len: 14) = {
    st(30 + dx, 52, [$s_0$], start: true, start-len: start-len)
    st(74 + dx, 52, [$s_1$], accept: true)
    st(118 + dx, 26, [$s_2$], accept: true)
    st(118 + dx, 78, [$s_3$], accept: true)

    trans((30 + dx, 52), (74 + dx, 52), r: r, lbl: [a], ly: -8)
    trans((74 + dx, 52), (118 + dx, 26), r: r, lbl: [b], lx: -4, ly: -7)
    trans((74 + dx, 52), (118 + dx, 78), r: r, lbl: [c], lx: -4, ly: 7)

    self-loop(118 + dx, 26, r: r, angle: 0deg, loop-dist: 18, label-body: text(size: 8pt)[b], label-offset: 6)
    self-loop(118 + dx, 78, r: r, angle: 0deg, loop-dist: 18, label-body: text(size: 8pt)[c], label-offset: 6)

    arrow((113 + dx, 36), (113 + dx, 68), pen: 0.6pt, size: 3.6)
    label(106 + dx, 52, text(size: 8pt)[c])
    arrow((123 + dx, 68), (123 + dx, 36), pen: 0.6pt, size: 3.6)
    label(130 + dx, 52, text(size: 8pt)[b])
  }

  // (a) 原 DFA
  draw-core(6)
  label(84, 110, text(size: 8.5pt)[(a) 原 DFA])

  // (b) 初始划分（先画框再画节点）
  let dx = 188
  at(200, 32, rect(width: 36pt, height: 50pt, stroke: 0.6pt, radius: 7pt, fill: none))
  label(218, 73, text(size: 8pt)[$p_1$])
  at(244, 8, rect(width: 110pt, height: 88pt, stroke: 0.6pt, radius: 8pt, fill: none))
  label(262, 85, text(size: 8pt)[$p_0$])
  draw-core(dx, start-len: 18)
  label(272, 110, text(size: 8.5pt)[(b) 初始划分])
})

// 2.4 复习题 2 边注图（PDF p.89）：here | there 的 DFA
#let ch02-p2-mfig-rq2 = diagram(120, 218, width: 34%, {
  let r = 10.5
  let st(x, y, name, ..kw) = state(x, y, text(size: 8pt, name), r: r, ..kw)

  arrow((60, 4), (60, 17.5), pen: 0.6pt, size: 4)
  st(60, 28, [$s_0$])

  // 左分支：here
  st(34, 62, [$s_1$])
  st(34, 96, [$s_2$])
  st(34, 130, [$s_3$])
  st(34, 164, [$s_4$], accept: true)
  trans((60, 28), (34, 62), r: r, lbl: [h], lx: -8, ly: -3)
  trans((34, 62), (34, 96), r: r, lbl: [e], lx: -8, ly: 0)
  trans((34, 96), (34, 130), r: r, lbl: [r], lx: -8, ly: 0)
  trans((34, 130), (34, 164), r: r, lbl: [e], lx: -8, ly: 0)

  // 右分支：there
  st(86, 62, [$s_5$])
  st(86, 96, [$s_6$])
  st(86, 130, [$s_7$])
  st(86, 164, [$s_8$])
  st(86, 198, [$s_9$], accept: true)
  trans((60, 28), (86, 62), r: r, lbl: [t], lx: 8, ly: -3)
  trans((86, 62), (86, 96), r: r, lbl: [h], lx: 8, ly: 0)
  trans((86, 96), (86, 130), r: r, lbl: [e], lx: 8, ly: 0)
  trans((86, 130), (86, 164), r: r, lbl: [r], lx: 8, ly: 0)
  trans((86, 164), (86, 198), r: r, lbl: [e], lx: 8, ly: 0)
})

// 第 2 章第 3 部分（2.5–2.7、习题，PDF pp. 89–110）所有矢量插图与边注自动机

// p. 89 边注图：第 2.4 节复习题 2 所用的 DFA（here | there）
#let ch02-mfig-p89 = diagram(120, 218, width: 34%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  arrow((60, 3), (60, 28 - r))
  st(60, 28, $s_0$)

  st(32, 62, $s_1$)
  st(32, 96, $s_2$)
  st(32, 130, $s_3$)
  st(32, 164, $s_4$, accept: true)

  st(88, 62, $s_5$)
  st(88, 96, $s_6$)
  st(88, 130, $s_7$)
  st(88, 164, $s_8$)
  st(88, 198, $s_9$, accept: true)

  arrow((60, 28), (32, 62), gap: r)
  lbl(39, 41, $h$)
  arrow((32, 62), (32, 96), gap: r)
  lbl(23, 79, $e$)
  arrow((32, 96), (32, 130), gap: r)
  lbl(23, 113, $r$)
  arrow((32, 130), (32, 164), gap: r)
  lbl(23, 147, $e$)

  arrow((60, 28), (88, 62), gap: r)
  lbl(81, 41, $t$)
  arrow((88, 62), (88, 96), gap: r)
  lbl(97, 79, $h$)
  arrow((88, 96), (88, 130), gap: r)
  lbl(97, 113, $e$)
  arrow((88, 130), (88, 164), gap: r)
  lbl(97, 147, $r$)
  arrow((88, 164), (88, 198), gap: r)
  lbl(97, 181, $e$)
})

// p. 90 图 2.12(e)：底层 DFA（r[0...9]+）
#let ch02-fig-2-12e = diagram(186, 66, width: 90%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(30, 42, $s_0$, start: true)
  st(74, 42, $s_1$)
  st(122, 42, $s_2$, accept: true)

  arrow((30, 42), (74, 42), gap: r)
  lbl(52, 33, $r$)
  arrow((74, 42), (122, 42), gap: r)
  lbl(98, 33, $0 dots.h 9$)
  self-loop(122, 42, r: r, angle: -25deg, spread: 24deg, loop-dist: 24)
  lbl(162, 22, $0 dots.h 9$)
})

// p. 90 行内概览图：词法模式 -> 词法分析器生成器 -> 表 <-> 解释器
#let ch02-inline-p90 = diagram(300, 76, width: 78%, {
  arrow((8, 38), (76, 38))
  label(42, 29, text(size: 8.2pt)[词法模式])
  node-box(76, 18, 76, 40, text(size: 8pt)[词法分析器\ 生成器], fill: luma(94%))
  arrow((152, 38), (186, 38))
  at(186, 8, rect(width: 96pt, height: 60pt, stroke: 0.65pt, fill: luma(94%)))
  node-box(200, 14, 68, 18, text(size: 8pt)[表], fill: luma(86%))
  node-box(200, 44, 68, 18, text(size: 8pt)[解释器], fill: luma(86%))
  arrow((226, 44), (226, 32), size: 3.5)
  arrow((242, 32), (242, 44), size: 3.5)
})

// p. 91 边注图：ab | (ab)*c 的 DFA
#let ch02-mfig-p91 = diagram(128, 174, width: 36%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  arrow((76, 4), (76, 26 - r))
  st(76, 26, $s_0$)
  st(76, 64, $s_1$)
  st(76, 102, $s_2$, accept: true)
  st(32, 102, $s_3$)
  st(32, 148, $s_4$)
  st(76, 148, $s_5$, accept: true)

  arrow((76, 26), (76, 64), gap: r)
  lbl(85, 45, $a$)
  arrow((76, 64), (76, 102), gap: r)
  lbl(85, 83, $b$)
  arrow((76, 102), (32, 102), gap: r)
  lbl(54, 93, $a$)
  arrow((76, 102), (76, 148), gap: r)
  lbl(85, 125, $c$)

  arrow((36, 102 + r - 1), (36, 148 - r + 1))
  lbl(44, 125, $b$)
  arrow((28, 148 - r + 1), (28, 102 + r - 1))
  lbl(20, 125, $a$)

  arrow((32, 148), (76, 148), gap: r)
  lbl(54, 139, $c$)

  curved-arrow((86, 30), (86, 144), bend: -30)
  lbl(110, 87, $c$)
})

// p. 94 边注图：r[0...9]+ 的 DFA
#let ch02-mfig-p94 = diagram(114, 140, width: 32%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  arrow((36, 4), (36, 28 - r))
  st(36, 28, $s_0$)
  st(36, 68, $s_1$)
  st(36, 112, $s_2$, accept: true)

  arrow((36, 28), (36, 68), gap: r)
  lbl(44, 48, $r$)
  arrow((36, 68), (36, 112), gap: r)
  lbl(20, 90, $0 dots.h 9$)
  self-loop(36, 112, r: r, angle: 0deg, spread: 24deg, loop-dist: 24)
  lbl(72, 86, $0 dots.h 9$)
})

// p. 97 行内图：双重缓冲方案
#let ch02-inline-p97 = diagram(340, 74, width: 88%, {
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  lbl(95, 13, [缓冲区 0])
  lbl(245, 13, [缓冲区 1])

  at(20, 24, rect(width: 300pt, height: 14pt, fill: white, stroke: 0.65pt))
  // 垂直分隔虚线
  at(0, 0, line(start: (170pt, 6pt), end: (170pt, 54pt), stroke: (thickness: 0.65pt, dash: (1.5pt, 1.5pt))))

  // 左侧三格
  for x in (32, 44, 56) {
    segment((x, 24), (x, 38))
  }
  // 中间边界附近格子
  for x in (146, 158, 182, 194, 206) {
    segment((x, 24), (x, 38))
  }
  // 右侧三格
  for x in (284, 296, 308) {
    segment((x, 24), (x, 38))
  }

  lbl(26, 47, $0$)
  lbl(157, 47, $n - 1$)
  lbl(178, 47, $n$)
  lbl(312, 47, $2n - 1$)

  arrow((200, 64), (200, 38), size: 4)
  lbl(240, 61, [输入指针])
})

// p. 98 边注图：0 | [1...9][0...9]* 的 DFA
#let ch02-mfig-p98 = diagram(138, 114, width: 38%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(34, 64, $s_0$, start: true)
  st(82, 40, $s_2$, accept: true)
  st(82, 88, $s_1$, accept: true)

  arrow((34, 64), (82, 40), gap: r)
  lbl(49, 41, $1 dots.h 9$)
  arrow((34, 64), (82, 88), gap: r)
  lbl(61, 68, $0$)
  self-loop(82, 40, r: r, angle: -45deg, spread: 24deg, loop-dist: 24)
  lbl(116, 26, $0 dots.h 9$)
})

// p. 100 边注图：第 2.5 节复习题 1 所用的 DFA（abc | bca | cab）
#let ch02-mfig-p100 = diagram(136, 158, width: 38%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  arrow((68, 4), (68, 28 - r))
  st(68, 28, $s_0$)

  st(28, 64, $s_1$)
  st(28, 100, $s_4$)
  st(28, 136, $s_7$, accept: true)

  st(68, 64, $s_2$)
  st(68, 100, $s_5$)
  st(68, 136, $s_8$, accept: true)

  st(108, 64, $s_3$)
  st(108, 100, $s_6$)
  st(108, 136, $s_9$, accept: true)

  arrow((68, 28), (28, 64), gap: r)
  lbl(40, 41, $a$)
  arrow((28, 64), (28, 100), gap: r)
  lbl(19, 82, $b$)
  arrow((28, 100), (28, 136), gap: r)
  lbl(19, 118, $c$)

  arrow((68, 28), (68, 64), gap: r)
  lbl(76, 46, $b$)
  arrow((68, 64), (68, 100), gap: r)
  lbl(76, 82, $c$)
  arrow((68, 100), (68, 136), gap: r)
  lbl(76, 118, $a$)

  arrow((68, 28), (108, 64), gap: r)
  lbl(96, 41, $c$)
  arrow((108, 64), (108, 100), gap: r)
  lbl(117, 82, $a$)
  arrow((108, 100), (108, 136), gap: r)
  lbl(117, 118, $b$)
})

// p. 103 边注图：deed | feed | seed 的 DFA
#let ch02-mfig-p103 = diagram(138, 194, width: 38%, {
  let r = 11.5
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 7.4pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(72, 22, $s_0$, start: true)

  st(30, 58, $s_1$)
  st(30, 94, $s_2$)
  st(30, 130, $s_3$)
  st(30, 168, $s_4$, accept: true)

  st(72, 58, $s_5$)
  st(72, 94, $s_6$)
  st(72, 130, $s_7$)
  st(72, 168, $s_8$, accept: true)

  st(114, 58, $s_9$)
  st(114, 94, $s_(10)$)
  st(114, 130, $s_(11)$)
  st(114, 168, $s_(12)$, accept: true)

  arrow((72, 22), (30, 58), gap: r)
  lbl(43, 34, $d$)
  arrow((30, 58), (30, 94), gap: r)
  lbl(21, 76, $e$)
  arrow((30, 94), (30, 130), gap: r)
  lbl(21, 112, $e$)
  arrow((30, 130), (30, 168), gap: r)
  lbl(21, 149, $d$)

  arrow((72, 22), (72, 58), gap: r)
  lbl(80, 40, $f$)
  arrow((72, 58), (72, 94), gap: r)
  lbl(80, 76, $e$)
  arrow((72, 94), (72, 130), gap: r)
  lbl(80, 112, $e$)
  arrow((72, 130), (72, 168), gap: r)
  lbl(80, 149, $d$)

  arrow((72, 22), (114, 58), gap: r)
  lbl(101, 34, $s$)
  arrow((114, 58), (114, 94), gap: r)
  lbl(123, 76, $e$)
  arrow((114, 94), (114, 130), gap: r)
  lbl(123, 112, $e$)
  arrow((114, 130), (114, 168), gap: r)
  lbl(123, 149, $d$)
})

// p. 104 图 2.19(a)–(e)：对 a(b|c)* 的 DFA 应用 Brzozowski 算法
#let ch02-fig-2-19a = diagram(182, 116, width: 92%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(32, 58, $d_0$, start: true)
  st(76, 58, $d_1$, accept: true)
  st(122, 28, $d_2$, accept: true)
  st(122, 88, $d_3$, accept: true)

  arrow((32, 58), (76, 58), gap: r)
  lbl(54, 50, $a$)
  arrow((76, 58), (122, 28), gap: r)
  lbl(94, 36, $b$)
  arrow((76, 58), (122, 88), gap: r)
  lbl(94, 80, $c$)

  arrow((118, 28 + r - 1), (118, 88 - r + 1))
  lbl(110, 58, $c$)
  arrow((126, 88 - r + 1), (126, 28 + r - 1))
  lbl(134, 58, $b$)

  self-loop(122, 28, r: r, angle: 0deg, spread: 24deg, loop-dist: 24)
  lbl(164, 28, $b$)
  self-loop(122, 88, r: r, angle: 0deg, spread: 24deg, loop-dist: 24)
  lbl(164, 88, $c$)
})

#let ch02-fig-2-19b = diagram(224, 122, width: 96%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  st(32, 61, $n_4$, accept: true)
  st(80, 61, $n_3$)
  st(126, 33, $n_1$)
  st(126, 89, $n_2$)
  st(188, 61, $n_0$)
  arrow((214, 61), (188 + r, 61))

  arrow((80, 61), (32, 61), gap: r)
  lbl(56, 53, $a$)
  arrow((126, 33), (80, 61), gap: r)
  lbl(98, 40, $b$)
  arrow((126, 89), (80, 61), gap: r)
  lbl(98, 82, $c$)

  arrow((122, 89 - r + 1), (122, 33 + r - 1))
  lbl(114, 70, $c$)
  arrow((130, 33 + r - 1), (130, 89 - r + 1))
  lbl(138, 52, $b$)

  self-loop(126, 33, r: r, angle: 0deg, spread: 22deg, loop-dist: 20)
  lbl(159, 36, $b$)
  self-loop(126, 89, r: r, angle: 0deg, spread: 22deg, loop-dist: 20)
  lbl(159, 86, $c$)

  arrow((188, 61), (80, 61), gap: r)
  lbl(156, 53, $epsilon$)

  curved-arrow((183, 51), (126, 22), bend: 18)
  lbl(168, 17, $epsilon$)
  curved-arrow((183, 71), (126, 100), bend: -18)
  lbl(168, 105, $epsilon$)
})

#let ch02-fig-2-19c = diagram(162, 88, width: 95%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  st(24, 64, $d_2$, accept: true)
  st(72, 64, $d_1$)
  st(120, 64, $d_0$)
  arrow((146, 64), (120 + r, 64))

  arrow((120, 64), (72, 64), gap: r)
  lbl(96, 75, $b, c$)
  arrow((72, 64), (24, 64), gap: r)
  lbl(48, 56, $a$)

  self-loop(72, 64, r: r, angle: -42deg, spread: 22deg, loop-dist: 18)
  lbl(94, 41, $b, c$)

  curved-arrow((120, 53), (24, 53), bend: 68)
  lbl(98, 15, $a$)
})

#let ch02-fig-2-19d = diagram(182, 88, width: 95%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(32, 64, $n_0$, start: true)
  st(72, 64, $n_1$)
  st(114, 64, $n_2$)
  st(158, 64, $n_3$, accept: true)

  arrow((32, 64), (72, 64), gap: r)
  lbl(52, 56, $epsilon$)
  arrow((72, 64), (114, 64), gap: r)
  lbl(93, 56, $a$)
  arrow((114, 64), (158, 64), gap: r)
  lbl(136, 75, $b, c$)

  self-loop(114, 64, r: r, angle: -42deg, spread: 22deg, loop-dist: 18)
  lbl(136, 41, $b, c$)

  curved-arrow((72, 53), (158, 53), bend: -66)
  lbl(94, 15, $a$)
})

#let ch02-fig-2-19e = diagram(114, 80, width: 88%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(32, 58, $d_0$, start: true)
  st(74, 58, $d_1$, accept: true)

  arrow((32, 58), (74, 58), gap: r)
  lbl(53, 50, $a$)
  self-loop(74, 58, r: r, angle: -42deg, spread: 22deg, loop-dist: 20)
  lbl(96, 34, $b, c$)
})

// p. 105 图 2.20(a)–(c)：对图 2.5 的 NFA 应用 Brzozowski 算法
#let ch02-fig-2-20a = diagram(336, 126, width: 92%, {
  let r = 10
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 7.5pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(28, 63, $n_0$, start: true)
  st(62, 63, $n_1$)
  st(96, 63, $n_8$)
  st(130, 63, $n_6$)
  st(172, 41, $n_2$)
  st(210, 41, $n_3$)
  st(172, 85, $n_4$)
  st(210, 85, $n_5$)
  st(252, 63, $n_7$)
  st(294, 63, $n_9$, accept: true)

  arrow((28, 63), (62, 63), gap: r)
  lbl(45, 55, $a$)
  arrow((62, 63), (96, 63), gap: r)
  lbl(79, 55, $epsilon$)
  arrow((96, 63), (130, 63), gap: r)
  lbl(113, 55, $epsilon$)
  arrow((130, 63), (172, 41), gap: r)
  lbl(146, 44, $epsilon$)
  arrow((172, 41), (210, 41), gap: r)
  lbl(191, 33, $b$)
  arrow((210, 41), (252, 63), gap: r)
  lbl(236, 44, $epsilon$)
  arrow((130, 63), (172, 85), gap: r)
  lbl(146, 82, $epsilon$)
  arrow((172, 85), (210, 85), gap: r)
  lbl(191, 77, $c$)
  arrow((210, 85), (252, 63), gap: r)
  lbl(236, 82, $epsilon$)
  arrow((252, 63), (294, 63), gap: r)
  lbl(273, 55, $epsilon$)

  curved-arrow((252, 53), (130, 53), bend: 64)
  lbl(191, 13, $epsilon$)
  curved-arrow((96, 73), (294, 73), bend: 64)
  lbl(195, 113, $epsilon$)
})

#let ch02-fig-2-20b = diagram(196, 134, width: 88%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept)

  st(32, 74, $d_3$, accept: true)
  st(82, 46, $d_1$)
  st(82, 102, $d_2$)
  st(140, 74, $d_0$)
  arrow((166, 74), (140 + r, 74))

  arrow((140, 74), (82, 46), gap: r)
  lbl(117, 53, $b$)
  arrow((140, 74), (82, 102), gap: r)
  lbl(117, 95, $c$)
  arrow((82, 46), (32, 74), gap: r)
  lbl(51, 53, $a$)
  arrow((82, 102), (32, 74), gap: r)
  lbl(51, 95, $a$)

  arrow((78, 46 + r - 1), (78, 102 - r + 1))
  lbl(70, 74, $c$)
  arrow((86, 102 - r + 1), (86, 46 + r - 1))
  lbl(94, 74, $b$)

  self-loop(82, 46, r: r, angle: -25deg, spread: 20deg, loop-dist: 18)
  lbl(116, 37, $b$)
  self-loop(82, 102, r: r, angle: 25deg, spread: 20deg, loop-dist: 18)
  lbl(116, 111, $c$)

  curved-arrow((140, 63), (32, 63), bend: 90)
  lbl(112, 15, $a$)
})

#let ch02-fig-2-20c = diagram(114, 80, width: 66%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(32, 56, $d_0$, start: true)
  st(74, 56, $d_1$, accept: true)

  arrow((32, 56), (74, 56), gap: r)
  lbl(53, 48, $a$)
  self-loop(74, 56, r: r, angle: -42deg, spread: 22deg, loop-dist: 20)
  lbl(96, 32, $b, c$)
})

// p. 108 习题 1(a), (b), (c)
#let ch02-ex-1a = diagram(156, 92, width: 46%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(34, 46, $s_0$, start: true)
  st(80, 22, $s_1$)
  st(80, 70, $s_2$, accept: true)

  arrow((34, 46), (80, 22), gap: r)
  lbl(53, 27, $a$)
  arrow((34, 46), (80, 70), gap: r)
  lbl(53, 65, $b$)
  arrow((80, 22), (80, 70), gap: r)
  lbl(71, 46, $a$)

  self-loop(80, 22, r: r, angle: 0deg, spread: 22deg, loop-dist: 22)
  lbl(122, 22, $a, b$)
  self-loop(80, 70, r: r, angle: 0deg, spread: 22deg, loop-dist: 22)
  lbl(118, 70, $b$)
})

#let ch02-ex-1b = diagram(176, 96, width: 52%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(34, 48, $s_0$, start: true)
  st(82, 22, $s_1$)
  st(82, 74, $s_2$)
  st(130, 48, $s_3$, accept: true)

  curved-arrow((43, 41), (72, 26), bend: -6)
  lbl(52, 24, $0$)
  curved-arrow((74, 30), (45, 45), bend: -6)
  lbl(66, 44, $1$)

  curved-arrow((43, 55), (72, 70), bend: 6)
  lbl(52, 72, $1$)
  curved-arrow((74, 66), (45, 51), bend: 6)
  lbl(66, 52, $0$)

  arrow((82, 22), (130, 48), gap: r)
  lbl(110, 26, $0$)
  arrow((82, 74), (130, 48), gap: r)
  lbl(110, 70, $1$)

  self-loop(130, 48, r: r, angle: -42deg, spread: 22deg, loop-dist: 20)
  lbl(154, 22, $0, 1$)
})

#let ch02-ex-1c = diagram(340, 86, width: 92%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(34, 46, $s_0$, start: true)
  st(78, 46, $s_1$)
  st(122, 46, $s_2$)
  st(166, 46, $s_3$)
  st(210, 46, $s_4$)
  st(254, 46, $s_5$)
  st(298, 46, $s_6$, accept: true)

  self-loop(34, 46, r: r, angle: -65deg, spread: 22deg, loop-dist: 20)
  lbl(54, 18, $b$)
  self-loop(122, 46, r: r, angle: -65deg, spread: 22deg, loop-dist: 20)
  lbl(142, 18, $a$)
  self-loop(166, 46, r: r, angle: -65deg, spread: 22deg, loop-dist: 20)
  lbl(186, 18, $a$)
  self-loop(210, 46, r: r, angle: -65deg, spread: 22deg, loop-dist: 20)
  lbl(230, 18, $b$)
  self-loop(298, 46, r: r, angle: -45deg, spread: 22deg, loop-dist: 20)
  lbl(324, 22, $a, b$)

  curved-arrow((45, 43), (67, 43), bend: -6)
  lbl(56, 33, $a$)
  curved-arrow((67, 49), (45, 49), bend: -6)
  lbl(56, 61, $b$)

  arrow((78, 46), (122, 46), gap: r)
  lbl(100, 38, $a$)
  arrow((122, 46), (166, 46), gap: r)
  lbl(144, 38, $b$)
  arrow((166, 46), (210, 46), gap: r)
  lbl(188, 38, $b$)

  curved-arrow((221, 43), (243, 43), bend: -6)
  lbl(232, 33, $a$)
  curved-arrow((243, 49), (221, 49), bend: -6)
  lbl(232, 61, $b$)

  arrow((254, 46), (298, 46), gap: r)
  lbl(276, 38, $a$)
})

// p. 109 习题 8：用于 Hopcroft 最小化算法的 DFA
#let ch02-ex-8 = diagram(184, 114, width: 52%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 8pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(34, 56, $s_0$, start: true)
  st(74, 56, $s_1$)
  st(114, 22, $s_2$, accept: true)
  st(114, 56, $s_3$)
  st(156, 56, $s_4$, accept: true)
  st(74, 92, $s_5$)
  st(114, 92, $s_6$, accept: true)

  arrow((34, 56), (74, 56), gap: r)
  lbl(54, 48, $a$)
  arrow((34, 56), (74, 92), gap: r)
  lbl(47, 80, $b$)
  arrow((74, 56), (114, 22), gap: r)
  lbl(88, 33, $d$)
  arrow((74, 56), (114, 56), gap: r)
  lbl(94, 48, $b$)
  arrow((114, 56), (156, 56), gap: r)
  lbl(135, 48, $c$)
  arrow((74, 92), (114, 92), gap: r)
  lbl(94, 84, $c$)
})

// p. 110 习题 14：应用 Brzozowski 算法的 NFA
#let ch02-ex-14 = diagram(210, 114, width: 58%, {
  let r = 11
  let lbl(x, y, body) = label(x, y, text(size: 8pt, body))
  let st(x, y, body, accept: false, start: false) = state(x, y, text(size: 7.4pt, body), r: r, accept: accept, start: start, start-len: 14)

  st(32, 57, $s_0$, start: true)

  st(72, 22, $s_1$)
  st(110, 22, $s_2$)
  st(148, 22, $s_3$)
  st(186, 22, $s_4$, accept: true)

  st(72, 57, $s_5$)
  st(110, 57, $s_6$)
  st(148, 57, $s_7$, accept: true)

  st(72, 92, $s_8$)
  st(110, 92, $s_9$)
  st(148, 92, $s_(10)$, accept: true)

  arrow((32, 57), (72, 22), gap: r)
  lbl(45, 34, $epsilon$)
  arrow((32, 57), (72, 57), gap: r)
  lbl(52, 49, $epsilon$)
  arrow((32, 57), (72, 92), gap: r)
  lbl(45, 80, $epsilon$)

  arrow((72, 22), (110, 22), gap: r)
  lbl(91, 14, $a$)
  arrow((110, 22), (148, 22), gap: r)
  lbl(129, 14, $b$)
  arrow((148, 22), (186, 22), gap: r)
  lbl(167, 14, $c$)

  arrow((72, 57), (110, 57), gap: r)
  lbl(91, 49, $b$)
  arrow((110, 57), (148, 57), gap: r)
  lbl(129, 49, $c$)

  arrow((72, 92), (110, 92), gap: r)
  lbl(91, 84, $a$)
  arrow((110, 92), (148, 92), gap: r)
  lbl(129, 84, $d$)
})
