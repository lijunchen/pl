#import "drawing.typ": *

// 第 1 章正文三座无编号概览框图与 图 1.1、边注图

// 1.1 节：三阶段编译器的高层框图（PDF p.28 / 图 1.1 后的三阶段简化框图 p.35）
#let ch01-three-phase-box = diagram(320, 72, width: 78%, {
  arrow((4, 34), (56, 34))
  label(28, 26, text(size: 8.5pt)[源程序])
  at(56, 8, rect(width: 208pt, height: 58pt, stroke: 0.65pt, fill: white))
  label(245, 58, text(size: 8.5pt, weight: "bold")[编译器])
  node-box(64, 16, 48, 32, text(size: 8.5pt)[前端], fill: luma(91%))
  arrow((112, 32), (136, 32))
  label(124, 24, text(size: 8pt)[IR])
  node-box(136, 16, 48, 32, text(size: 8.5pt)[优化器], fill: luma(91%))
  arrow((184, 32), (208, 32))
  label(196, 24, text(size: 8pt)[IR])
  node-box(208, 16, 48, 32, text(size: 8.5pt)[后端], fill: luma(91%))
  arrow((256, 34), (314, 34))
  label(286, 26, text(size: 8.5pt)[目标程序])
})

// 1.1 节：不透明黑盒编译器（PDF p.29 上）
#let ch01-compiler-box = diagram(220, 56, width: 58%, {
  arrow((4, 28), (74, 28))
  label(36, 20, text(size: 8.5pt)[源程序])
  node-box(74, 8, 72, 40, text(size: 9pt)[编译器], fill: luma(91%))
  arrow((146, 28), (216, 28))
  label(184, 20, text(size: 8.5pt)[目标程序])
})

// 1.1 节：不透明黑盒解释器（PDF p.29 下）
#let ch01-interpreter-box = diagram(220, 56, width: 58%, {
  arrow((4, 28), (74, 28))
  label(36, 20, text(size: 8.5pt)[源程序])
  node-box(74, 8, 72, 40, text(size: 9pt)[解释器], fill: luma(91%))
  arrow((146, 28), (216, 28))
  label(182, 20, text(size: 8.5pt)[运行结果])
})

// 1.2 节：两阶段编译器框图（PDF p.33）
#let ch01-two-phase-box = diagram(260, 70, width: 68%, {
  arrow((4, 32), (62, 32))
  label(30, 24, text(size: 8.5pt)[源程序])
  at(62, 8, rect(width: 136pt, height: 54pt, stroke: 0.65pt, fill: white))
  label(178, 54, text(size: 8.5pt, weight: "bold")[编译器])
  node-box(70, 16, 48, 30, text(size: 8.5pt)[前端], fill: luma(91%))
  arrow((118, 31), (142, 31))
  label(130, 23, text(size: 8pt)[IR])
  node-box(142, 16, 48, 30, text(size: 8.5pt)[后端], fill: luma(91%))
  arrow((190, 32), (254, 32))
  label(224, 24, text(size: 8.5pt)[目标程序])
})

// 图 1.1：典型编译器的内部结构（PDF p.35）
#let ch01-fig-1-1 = diagram(340, 128, width: 92%, {
  // 外框：编译器
  at(22, 6, rect(width: 296pt, height: 116pt, stroke: 0.7pt, fill: white))
  label(296, 114, text(size: 8.5pt, weight: "bold")[编译器])

  // 三大阶段底框
  at(28, 12, rect(width: 90pt, height: 74pt, stroke: 0.55pt, fill: luma(86%)))
  label(50, 21, text(size: 8.5pt, weight: "bold")[前端])

  at(124, 12, rect(width: 98pt, height: 74pt, stroke: 0.55pt, fill: luma(86%)))
  label(148, 21, text(size: 8.5pt, weight: "bold")[优化器])

  at(228, 12, rect(width: 84pt, height: 74pt, stroke: 0.55pt, fill: luma(86%)))
  label(250, 21, text(size: 8.5pt, weight: "bold")[后端])

  // 共享基础设施
  node-box(28, 92, 284, 16, text(size: 8.5pt)[共享基础设施], fill: luma(89%))

  // 内部子遍竖框（垂直标注）
  let pass(x, w, txt) = {
    at(x, 30, rect(width: w * 1pt, height: 50pt, stroke: 0.55pt, fill: white))
    label(x + w / 2, 55, rotate(-90deg, reflow: true, text(size: 7.4pt, txt)))
    // 与共享基础设施间的双向箭头
    let mx = x + w / 2
    arrow((mx, 80), (mx, 92), pen: 0.5pt, size: 3.0)
    arrow((mx, 92), (mx, 80), pen: 0.5pt, size: 3.0)
  }

  pass(34, 20, [词法分析器])
  pass(61, 20, [语法分析器])
  pass(88, 22, [Elaborator])

  pass(130, 22, [优化 1])
  pass(159, 22, [优化 2])
  pass(194, 22, [优化 $n$])

  pass(234, 20, [指令选择器])
  pass(260, 20, [指令调度器])
  pass(286, 20, [寄存器分配器])

  // 优化 2 到 优化 n 之间的省略号
  label(187.5, 55, text(size: 9pt)[$dots.h$])

  // 横向流线箭头
  arrow((4, 55), (34, 55))
  arrow((54, 55), (61, 55))
  arrow((81, 55), (88, 55))
  arrow((110, 55), (130, 55))
  arrow((152, 55), (159, 55))
  arrow((216, 55), (234, 55))
  arrow((254, 55), (260, 55))
  arrow((280, 55), (286, 55))
  arrow((306, 55), (336, 55))
})

// 1.3.1 节边注图：前端内部控制结构（PDF p.37）
#let ch01-front-end-margin = diagram(180, 108, width: 54%, {
  at(24, 6, rect(width: 126pt, height: 96pt, stroke: 0.65pt, fill: luma(88%)))
  label(44, 15, text(size: 8.5pt, weight: "bold")[前端])
  node-box(64, 22, 66, 18, text(size: 7.8pt)[语法分析器], fill: white)
  node-box(36, 52, 62, 18, text(size: 7.8pt)[词法分析器], fill: white)
  node-box(64, 80, 66, 18, text(size: 7.8pt)[Elaborator], fill: white)
  // 字符流进入词法分析器
  arrow((4, 61), (36, 61))
  // 词法分析器 <-> 语法分析器
  arrow((81, 52), (81, 40), pen: 0.55pt, size: 3.2)
  arrow((81, 40), (81, 52), pen: 0.55pt, size: 3.2)
  // 语法分析器 <-> Elaborator
  arrow((116, 40), (116, 80), pen: 0.55pt, size: 3.2)
  arrow((116, 80), (116, 40), pen: 0.55pt, size: 3.2)
  // 语法分析器向右输出 IR
  poly-arrow(((130, 31), (140, 31), (140, 61), (176, 61)))
})
