#import "cfg.typ": *

// 第 21 章插图（原书 pp. 299–309）：由原图矢量数据逐项转写（rawgen.py），文字按基线定位；子图说明译为中文。
// 图 21.5(c)(e) 的冲突图为手工重画。
#let bl(x, y, body) = at(x - 60, y, box(width: 120pt, height: 0pt, align(center, text(top-edge: "baseline", bottom-edge: "baseline", body))))

#let fig-21-1 = fig(340.0, 82.0, {
  at(54.4, 6.3, rect(width: 34.0pt, height: 22.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(106.9, 5.7, rect(width: 34.0pt, height: 23.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(57.6, 49.5, rect(width: 83.6pt, height: 17.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(79.1, 28.5, 92.2, 47.6, head: true, pen: 0.28pt)
  sa(60.4, 28.5, 49.3, 39.8, head: true, pen: 0.28pt)
  sa(116.9, 29.1, 105.9, 47.5, head: true, pen: 0.28pt)
  at(209.2, 6.7, rect(width: 34.0pt, height: 18.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(261.7, 3.6, rect(width: 34.0pt, height: 25.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(212.4, 47.2, rect(width: 83.6pt, height: 19.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(232.8, 25.7, 246.2, 45.3, head: true, pen: 0.28pt)
  sa(216.1, 25.7, 204.1, 37.1, head: true, pen: 0.28pt)
  sa(271.1, 28.9, 261.3, 45.2, head: true, pen: 0.28pt)
  bl(57.9, 25.2, text(size: 6.4pt, emph("c")))  // Utopia-Ita
  bl(63.5, 25.2, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(69.7, 25.2, text(size: 7.3pt, raw("br")))  // F41
  bl(79.1, 25.2, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(82.6, 26.1, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(46.9, 19.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(50.4, 20.0, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(122.7, 12.9, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(99.4, 19.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(102.9, 20.0, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(62.1, 56.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(65.7, 57.4, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(68.5, 57.4, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(72.5, 56.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(76.5, 56.4, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(82.0, 57.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(89.6, 56.4, text(size: 6.4pt, "φ"))  // MathDesign
  bl(93.4, 56.4, text(size: 6.4pt, "("))  // MathDesign
  bl(96.8, 56.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(100.3, 57.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(103.1, 57.4, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(107.2, 56.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(111.2, 56.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(114.0, 56.4, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(120.0, 56.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(123.6, 57.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(126.4, 57.4, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(130.4, 56.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(134.4, 56.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(137.4, 56.4, text(size: 6.4pt, ")"))  // MathDesign
  bl(50.1, 59.9, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(53.7, 60.9, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(213.1, 14.1, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(216.4, 11.6, text(size: 4.5pt, "′"))  // MathDesign
  bl(216.9, 16.0, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(222.8, 14.1, text(size: 6.4pt, "←"))  // MathDesign
  bl(228.9, 14.1, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(232.3, 14.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(212.7, 22.5, text(size: 6.4pt, emph("c")))  // Utopia-Ita
  bl(218.3, 22.5, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(224.5, 22.5, text(size: 7.3pt, raw("br")))  // F41
  bl(233.9, 22.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(237.4, 23.4, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(201.7, 17.9, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(205.2, 18.9, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(277.5, 10.8, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(265.6, 24.7, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(269.0, 22.2, text(size: 4.5pt, "′"))  // MathDesign
  bl(269.4, 26.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(275.3, 24.7, text(size: 6.4pt, "←"))  // MathDesign
  bl(281.4, 24.7, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(284.8, 24.7, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(254.2, 17.9, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(257.7, 18.9, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(216.9, 54.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(220.5, 55.5, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(223.3, 55.5, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(227.3, 54.5, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(231.2, 52.0, text(size: 4.5pt, "′"))  // MathDesign
  bl(231.7, 56.4, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(237.6, 54.5, text(size: 6.4pt, "←"))  // MathDesign
  bl(244.4, 54.5, text(size: 6.4pt, "φ"))  // MathDesign
  bl(248.2, 54.5, text(size: 6.4pt, "("))  // MathDesign
  bl(251.6, 54.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(255.1, 55.5, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(257.9, 55.5, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(262.0, 54.5, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(265.5, 54.5, text(size: 4.5pt, "′"))  // MathDesign
  bl(266.4, 56.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(268.8, 54.5, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(274.8, 54.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(278.4, 55.5, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(281.2, 55.5, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(285.2, 54.5, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(288.7, 54.5, text(size: 4.5pt, "′"))  // MathDesign
  bl(289.6, 56.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(292.2, 54.5, text(size: 6.4pt, ")"))  // MathDesign
  bl(216.4, 62.9, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(219.8, 62.9, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(225.3, 63.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(232.2, 62.9, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(235.5, 60.3, text(size: 4.5pt, "′"))  // MathDesign
  bl(236.0, 64.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(204.9, 58.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(208.5, 59.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(89.0, 78.7, text(size: 8pt, [(a) 初始代码]))
  bl(238.1, 78.7, text(size: 8pt, [(b) 隔离 φ 函数之后]))
})

#let fig-21-2 = fig(340.0, 169.0, {
  at(16.4, 16.5, rect(width: 47.9pt, height: 48.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(16.4, 79.7, rect(width: 47.9pt, height: 39.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(16.4, 133.4, rect(width: 47.9pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(40.4, 3.5, 40.4, 14.2, head: true, pen: 0.28pt)
  sa(40.4, 64.8, 40.4, 77.4, head: true, pen: 0.28pt)
  sa(40.4, 119.5, 40.4, 131.2, head: true, pen: 0.28pt)
  cubic-arrow((58.1, 119.5), (81.9, 139.5), (81.9, 59.5), (59.7, 78.2), pen: 0.28pt, head: true)
  at(139.6, 19.2, rect(width: 47.9pt, height: 41.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(139.6, 79.2, rect(width: 47.9pt, height: 39.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(139.6, 132.9, rect(width: 47.9pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(163.6, 6.3, 163.6, 17.0, head: true, pen: 0.28pt)
  sa(163.6, 61.0, 163.6, 76.9, head: true, pen: 0.28pt)
  sa(163.6, 119.0, 163.6, 130.7, head: true, pen: 0.28pt)
  cubic-arrow((181.3, 61.0), (202.6, 78.9), (202.6, 1.2), (182.9, 17.8), pen: 0.28pt, head: true)
  cubic-arrow((181.3, 119.0), (205.1, 139.0), (205.1, 59.0), (182.9, 77.7), pen: 0.28pt, head: true)
  at(268.3, 23.6, rect(width: 47.9pt, height: 24.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(280.2, 56.8, rect(width: 24.1pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(268.3, 79.2, rect(width: 47.9pt, height: 39.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(268.3, 132.9, rect(width: 47.9pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(292.3, 10.6, 292.3, 21.3, head: true, pen: 0.28pt)
  sa(292.3, 47.9, 292.3, 54.5, head: true, pen: 0.28pt)
  sa(292.3, 68.4, 292.3, 76.9, head: true, pen: 0.28pt)
  sa(292.3, 119.0, 292.3, 130.7, head: true, pen: 0.28pt)
  cubic-arrow((310.0, 47.9), (329.7, 64.5), (329.7, 6.8), (311.6, 22.1), pen: 0.28pt, head: true)
  cubic-arrow((310.0, 119.0), (333.8, 139.0), (333.8, 59.0), (311.6, 77.7), pen: 0.28pt, head: true)
  bl(20.5, 23.4, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(24.3, 24.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(29.4, 24.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(37.0, 23.4, text(size: 6.4pt, "φ"))  // MathDesign
  bl(40.8, 23.4, text(size: 6.4pt, "("))  // MathDesign
  bl(43.8, 23.4, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(47.7, 24.4, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(50.0, 23.4, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(53.6, 23.4, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(57.4, 24.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(60.0, 23.4, text(size: 6.4pt, ")"))  // MathDesign
  bl(32.2, 30.7, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(20.5, 44.7, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(24.3, 45.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(29.4, 45.6, text(size: 6.4pt, "←"))  // MathDesign
  bl(36.5, 44.7, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(40.4, 45.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(44.6, 45.6, text(size: 6.4pt, "−"))  // MathDesign
  bl(50.3, 44.7, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(19.6, 53.0, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(22.4, 54.0, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(27.5, 54.0, text(size: 6.4pt, "←"))  // MathDesign
  bl(34.6, 53.0, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(38.4, 54.0, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(20.5, 61.4, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(24.3, 62.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(26.3, 62.4, text(size: 6.4pt, "̸"))  // MathDesign
  bl(29.5, 61.4, text(size: 6.4pt, "="))  // MathDesign
  bl(34.2, 61.4, text(size: 6.4pt, "0"))  // Utopia-Reg
  bl(39.9, 61.4, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(46.0, 61.4, text(size: 7.3pt, raw("br")))  // F41
  bl(55.4, 61.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(59.0, 62.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(8.9, 42.3, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(12.4, 43.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(19.6, 86.6, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(22.4, 87.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(27.5, 87.6, text(size: 6.4pt, "←"))  // MathDesign
  bl(35.1, 86.6, text(size: 6.4pt, "φ"))  // MathDesign
  bl(38.9, 86.6, text(size: 6.4pt, "("))  // MathDesign
  bl(41.0, 86.6, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(43.8, 87.6, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(46.2, 86.6, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(48.8, 86.6, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(51.6, 87.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(54.2, 86.6, text(size: 6.4pt, ")"))  // MathDesign
  bl(32.2, 93.9, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(19.6, 107.9, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(22.4, 108.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(27.5, 108.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(33.7, 107.9, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(36.5, 108.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(40.7, 108.8, text(size: 6.4pt, "+"))  // MathDesign
  bl(46.0, 107.9, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(20.0, 116.2, text(size: 6.4pt, emph("c")))  // Utopia-Ita
  bl(25.6, 116.2, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(31.7, 116.2, text(size: 7.3pt, raw("br")))  // F41
  bl(41.1, 116.2, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(44.6, 117.2, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(8.9, 101.3, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(12.4, 102.2, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(21.8, 140.3, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(28.8, 140.3, text(size: 6.4pt, "←"))  // MathDesign
  bl(35.8, 140.3, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(39.6, 141.3, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(8.9, 140.9, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(12.4, 141.9, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(155.4, 35.5, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(153.2, 57.8, text(size: 7.3pt, raw("br_dec")))  // F41
  bl(168.9, 57.8, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(172.7, 57.8, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(176.1, 57.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(180.1, 58.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(132.1, 41.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(135.7, 42.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(142.9, 86.1, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(145.6, 87.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(150.7, 87.1, text(size: 6.4pt, "←"))  // MathDesign
  bl(158.3, 86.1, text(size: 6.4pt, "φ"))  // MathDesign
  bl(162.1, 86.1, text(size: 6.4pt, "("))  // MathDesign
  bl(165.1, 86.1, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(168.9, 86.1, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(171.6, 86.1, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(174.3, 87.1, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(176.9, 86.1, text(size: 6.4pt, ")"))  // MathDesign
  bl(155.4, 93.4, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(142.9, 107.4, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(145.6, 108.3, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(150.7, 108.3, text(size: 6.4pt, "←"))  // MathDesign
  bl(156.9, 107.4, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(159.7, 108.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(164.0, 108.3, text(size: 6.4pt, "+"))  // MathDesign
  bl(169.2, 107.4, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(143.2, 115.7, text(size: 6.4pt, emph("c")))  // Utopia-Ita
  bl(148.8, 115.7, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(154.9, 115.7, text(size: 7.3pt, raw("br")))  // F41
  bl(164.3, 115.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(167.8, 116.7, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(132.1, 100.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(135.7, 101.7, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(145.0, 139.8, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(152.0, 139.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(159.0, 139.8, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(162.8, 140.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(132.1, 140.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(135.7, 141.4, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(284.1, 30.7, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(281.9, 44.7, text(size: 7.3pt, raw("br_dec")))  // F41
  bl(297.6, 44.7, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(301.3, 44.7, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(304.7, 44.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(308.8, 45.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(260.8, 37.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(264.3, 38.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(283.4, 64.0, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(286.2, 65.0, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(291.3, 65.0, text(size: 6.4pt, "←"))  // MathDesign
  bl(298.4, 64.0, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(271.5, 86.1, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(274.3, 87.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(278.7, 87.1, text(size: 6.4pt, "="))  // MathDesign
  bl(284.9, 86.1, text(size: 6.4pt, "φ"))  // MathDesign
  bl(289.3, 86.1, text(size: 6.4pt, "("))  // MathDesign
  bl(291.5, 86.1, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(294.2, 87.1, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(296.6, 86.1, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(299.3, 86.1, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(302.1, 87.1, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(304.6, 86.1, text(size: 6.4pt, ")"))  // MathDesign
  bl(284.1, 93.4, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(271.5, 107.4, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(274.3, 108.3, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(278.7, 108.3, text(size: 6.4pt, "="))  // MathDesign
  bl(283.6, 107.4, text(size: 6.4pt, emph("t")))  // Utopia-Ita
  bl(286.9, 108.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(291.2, 108.3, text(size: 6.4pt, "+"))  // MathDesign
  bl(296.4, 107.4, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(271.9, 115.7, text(size: 6.4pt, emph("c")))  // Utopia-Ita
  bl(277.4, 115.7, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(283.6, 115.7, text(size: 7.3pt, raw("br")))  // F41
  bl(293.0, 115.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(296.5, 116.7, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(260.8, 100.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(264.3, 101.7, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(273.7, 139.8, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(280.7, 139.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(287.7, 139.8, text(size: 6.4pt, emph("u")))  // Utopia-Ita
  bl(291.5, 140.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(260.8, 140.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(264.3, 141.4, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(33.8, 156.2, text(size: 8pt, [(a) 初始 SSA 代码]))
  bl(148.9, 156.2, text(size: 8pt, [(b) 带递减的分支]))
  bl(279.3, 156.2, text(size: 8pt, [(c) 带额外边拆分的常规 SSA]))
})

#let fig-21-3 = fig(340.0, 102.0, {
  at(22.2, 14.0, rect(width: 53.9pt, height: 25.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(60.2, 48.9, rect(width: 34.0pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(7.4, 73.4, rect(width: 83.6pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(49.2, 39.4, 49.2, 71.2, head: true, pen: 0.28pt)
  sa(61.9, 39.4, 69.9, 47.3, head: true, pen: 0.28pt)
  sa(70.5, 60.6, 57.5, 71.9, head: true, pen: 0.28pt)
  at(145.7, 14.0, rect(width: 53.9pt, height: 25.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(130.8, 73.4, rect(width: 83.6pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(172.6, 39.4, 172.6, 71.2, head: true, pen: 0.28pt)
  cubic-arrow((187.8, 39.4), (198.3, 48.2), (190.1, 64.5), (181.3, 71.9), pen: 0.28pt, head: true)
  at(265.6, 5.6, rect(width: 53.9pt, height: 33.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(250.7, 65.1, rect(width: 83.6pt, height: 19.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(292.5, 39.4, 292.5, 62.8, head: true, pen: 0.28pt)
  cubic-arrow((312.8, 39.4), (320.8, 46.1), (312.5, 58.2), (306.1, 63.6), pen: 0.28pt, head: true)
  bl(26.2, 19.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(29.6, 19.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(35.1, 20.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(43.5, 19.4, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(26.0, 27.8, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(32.9, 27.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(40.5, 27.8, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(26.0, 36.1, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(32.2, 36.1, text(size: 6.4pt, ">"))  // MathDesign
  bl(37.0, 36.1, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(41.0, 36.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(46.3, 36.1, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(52.4, 36.1, text(size: 7.3pt, raw("br")))  // F41
  bl(61.8, 36.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(65.4, 37.1, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(14.8, 28.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(18.3, 29.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(64.2, 56.6, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(67.6, 56.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(73.1, 57.6, text(size: 6.4pt, "←"))  // MathDesign
  bl(79.8, 56.6, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(87.8, 45.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(91.3, 46.5, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(11.9, 80.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(15.4, 81.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(18.2, 81.8, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(22.2, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(26.2, 80.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(31.7, 81.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(39.3, 80.8, text(size: 6.4pt, "φ"))  // MathDesign
  bl(43.1, 80.8, text(size: 6.4pt, "("))  // MathDesign
  bl(46.5, 80.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(50.0, 81.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(52.9, 81.8, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(56.9, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(60.9, 80.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(63.7, 80.8, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(69.7, 80.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(73.3, 81.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(76.1, 81.8, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(80.1, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(84.1, 80.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(87.1, 80.8, text(size: 6.4pt, ")"))  // MathDesign
  bl(35.9, 70.0, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(39.5, 70.9, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(149.6, 19.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(153.0, 19.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(158.5, 20.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(166.9, 19.4, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(149.4, 27.8, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(156.3, 27.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(163.9, 27.8, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(149.4, 36.1, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(155.6, 36.1, text(size: 6.4pt, ">"))  // MathDesign
  bl(160.4, 36.1, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(164.4, 36.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(169.7, 36.1, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(175.9, 36.1, text(size: 7.3pt, raw("br")))  // F41
  bl(185.3, 36.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(188.8, 37.1, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(138.2, 28.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(141.7, 29.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(135.3, 80.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(138.8, 81.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(141.6, 81.8, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(145.7, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(149.7, 80.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(155.2, 81.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(162.7, 80.8, text(size: 6.4pt, "φ"))  // MathDesign
  bl(166.5, 80.8, text(size: 6.4pt, "("))  // MathDesign
  bl(169.9, 80.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(173.5, 81.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(176.3, 81.8, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(180.3, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(184.3, 80.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(187.1, 80.8, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(193.2, 80.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(196.7, 81.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(199.5, 81.8, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(203.5, 80.8, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(207.6, 80.8, text(size: 6.4pt, ")"))  // MathDesign
  bl(159.4, 70.0, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(162.9, 71.0, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(269.5, 11.0, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(272.9, 11.0, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(278.4, 12.0, text(size: 6.4pt, "←"))  // MathDesign
  bl(286.8, 11.0, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(269.4, 19.4, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(276.2, 19.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(283.9, 19.4, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(269.5, 27.7, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(272.9, 25.2, text(size: 4.5pt, "′"))  // MathDesign
  bl(273.3, 29.7, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(279.4, 27.7, text(size: 6.4pt, "←"))  // MathDesign
  bl(285.6, 27.7, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(289.0, 27.7, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(293.0, 28.7, text(size: 6.4pt, "∥"))  // MathDesign
  bl(298.3, 27.7, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(301.2, 27.7, text(size: 4.5pt, "′"))  // MathDesign
  bl(306.3, 25.7, text(size: 6.4pt, "←"))  // MathDesign
  bl(313.2, 27.7, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(269.4, 36.1, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(275.5, 36.1, text(size: 6.4pt, ">"))  // MathDesign
  bl(280.3, 36.1, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(284.3, 36.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(289.7, 36.1, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(295.8, 36.1, text(size: 7.3pt, raw("br")))  // F41
  bl(305.2, 36.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(308.7, 37.1, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(258.1, 24.2, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(261.6, 25.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(255.2, 72.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(258.7, 73.4, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(261.6, 73.4, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(265.6, 72.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(269.5, 69.9, text(size: 4.5pt, "′"))  // MathDesign
  bl(270.0, 74.3, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(275.9, 72.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(282.7, 72.4, text(size: 6.4pt, "φ"))  // MathDesign
  bl(286.5, 72.4, text(size: 6.4pt, "("))  // MathDesign
  bl(289.9, 72.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(293.4, 73.4, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(296.2, 73.4, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(300.2, 72.4, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(303.8, 72.4, text(size: 4.5pt, "′"))  // MathDesign
  bl(304.6, 74.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(307.0, 72.4, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(313.1, 72.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(316.6, 73.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(319.5, 73.4, text(size: 6.4pt, ":"))  // Utopia-Reg
  bl(323.4, 72.4, text(size: 6.4pt, emph("b")))  // Utopia-Ita
  bl(326.8, 72.4, text(size: 4.5pt, "′"))  // MathDesign
  bl(329.3, 72.4, text(size: 6.4pt, ")"))  // MathDesign
  bl(254.7, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(258.0, 80.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(263.5, 81.7, text(size: 6.4pt, "←"))  // MathDesign
  bl(270.5, 80.8, text(size: 6.4pt, emph("a")))  // Utopia-Ita
  bl(273.8, 78.2, text(size: 4.5pt, "′"))  // MathDesign
  bl(274.3, 82.7, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(275.1, 61.6, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(278.7, 62.6, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(40.5, 96.2, text(size: 8pt, [(a) 初始的常规 SSA 代码]))
  bl(168.4, 96.2, text(size: 8pt, [(b) 变换后的 SSA 代码]))
  bl(289.9, 96.2, text(size: 8pt, [(c) φ 隔离之后]))
}, grow: (5, 0, 0, 0))

#let fig-21-4 = fig(340.0, 108.0, {
  bl(58.7, 17.1, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(63.4, 13.0, text(size: 5.6pt, "↑"))  // MathDesign
  bl(66.4, 13.0, text(size: 5.6pt, emph("T")))  // Utopia-Ita
  bl(62.3, 19.5, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(75.1, 17.1, text(size: 8.0pt, "←"))  // MathDesign
  bl(82.8, 17.1, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(87.5, 13.0, text(size: 5.6pt, "↑"))  // MathDesign
  bl(90.5, 13.0, text(size: 5.6pt, emph("T")))  // Utopia-Ita
  bl(86.5, 19.5, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(97.8, 17.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(103.3, 17.1, text(size: 8.0pt, "1"))  // Utopia-Reg
  bl(220.9, 13.4, text(size: 8.0pt, emph("T")))  // Utopia-Ita
  bl(224.4, 15.0, text(size: 5.6pt, emph("p")))  // Utopia-Ita
  bl(227.0, 16.2, text(size: 4.0pt, "1"))  // Utopia-Reg
  bl(234.4, 13.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(242.2, 13.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(245.8, 15.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(220.9, 23.4, text(size: 8.0pt, emph("T")))  // Utopia-Ita
  bl(224.4, 25.0, text(size: 5.6pt, emph("p")))  // Utopia-Ita
  bl(227.0, 26.1, text(size: 4.0pt, "2"))  // Utopia-Reg
  bl(234.4, 23.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(242.2, 23.4, text(size: 8.0pt, emph("T")))  // Utopia-Ita
  bl(245.7, 25.0, text(size: 5.6pt, emph("p")))  // Utopia-Ita
  bl(248.3, 26.1, text(size: 4.0pt, "1"))  // Utopia-Reg
  bl(253.2, 26.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(259.8, 23.4, text(size: 8.0pt, "1"))  // Utopia-Reg
  bl(220.9, 33.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(224.5, 35.0, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(230.9, 35.0, text(size: 8.0pt, "←"))  // MathDesign
  bl(239.7, 33.4, text(size: 8.0pt, emph("T")))  // Utopia-Ita
  bl(243.2, 35.0, text(size: 5.6pt, emph("p")))  // Utopia-Ita
  bl(245.7, 36.1, text(size: 4.0pt, "2"))  // Utopia-Reg
  bl(39.2, 71.9, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(43.8, 69.0, text(size: 5.6pt, "↑"))  // MathDesign
  bl(46.9, 69.0, text(size: 5.6pt, emph("R")))  // Utopia-Ita
  bl(50.9, 69.0, text(size: 5.6pt, "0"))  // Utopia-Reg
  bl(58.3, 71.9, text(size: 8.0pt, "←"))  // MathDesign
  bl(65.7, 71.9, text(size: 8.0pt, emph("f")))  // Utopia-Ita
  bl(69.3, 71.9, text(size: 8.0pt, "("))  // MathDesign
  bl(74.1, 71.9, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(78.8, 69.0, text(size: 5.6pt, "↑"))  // MathDesign
  bl(82.0, 69.0, text(size: 5.6pt, emph("R")))  // Utopia-Ita
  bl(85.9, 69.0, text(size: 5.6pt, "0"))  // Utopia-Reg
  bl(89.0, 71.9, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(92.9, 71.9, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(97.3, 69.0, text(size: 5.6pt, "↑"))  // MathDesign
  bl(100.4, 69.0, text(size: 5.6pt, emph("R")))  // Utopia-Ita
  bl(104.4, 69.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(107.6, 71.9, text(size: 8.0pt, ")"))  // MathDesign
  bl(221.1, 69.1, text(size: 8.0pt, emph("R")))  // Utopia-Ita
  bl(226.8, 69.1, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(230.6, 70.7, text(size: 5.6pt, emph("b")))  // Utopia-Ita
  bl(233.2, 70.7, text(size: 4.0pt, "′"))  // MathDesign
  bl(239.5, 69.1, text(size: 8.0pt, "="))  // MathDesign
  bl(245.4, 69.1, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(254.8, 69.1, text(size: 8.0pt, "∥"))  // MathDesign
  bl(262.6, 69.1, text(size: 8.0pt, emph("R")))  // Utopia-Ita
  bl(268.2, 69.1, text(size: 8.0pt, "1"))  // Utopia-Reg
  bl(271.7, 70.7, text(size: 5.6pt, emph("c")))  // Utopia-Ita
  bl(274.1, 70.7, text(size: 4.0pt, "′"))  // MathDesign
  bl(280.5, 69.1, text(size: 8.0pt, "="))  // MathDesign
  bl(285.9, 69.1, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(221.1, 79.1, text(size: 8.0pt, emph("R")))  // Utopia-Ita
  bl(226.8, 79.1, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(230.4, 80.7, text(size: 5.6pt, emph("a")))  // Utopia-Ita
  bl(233.0, 80.7, text(size: 4.0pt, "′"))  // MathDesign
  bl(239.3, 79.1, text(size: 8.0pt, "="))  // MathDesign
  bl(244.4, 79.1, text(size: 8.0pt, emph("f")))  // Utopia-Ita
  bl(249.2, 79.1, text(size: 8.0pt, "("))  // MathDesign
  bl(254.1, 79.1, text(size: 8.0pt, emph("R")))  // Utopia-Ita
  bl(259.8, 79.1, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(263.6, 80.7, text(size: 5.6pt, emph("b")))  // Utopia-Ita
  bl(266.2, 80.7, text(size: 4.0pt, "′"))  // MathDesign
  bl(269.3, 79.1, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(273.8, 79.1, text(size: 8.0pt, emph("R")))  // Utopia-Ita
  bl(279.5, 79.1, text(size: 8.0pt, "1"))  // Utopia-Reg
  bl(282.9, 80.7, text(size: 5.6pt, emph("c")))  // Utopia-Ita
  bl(285.3, 80.7, text(size: 4.0pt, "′"))  // MathDesign
  bl(288.6, 79.1, text(size: 8.0pt, ")"))  // MathDesign
  bl(220.8, 89.0, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(228.3, 89.0, text(size: 8.0pt, "="))  // MathDesign
  bl(234.4, 89.0, text(size: 8.0pt, emph("R")))  // Utopia-Ita
  bl(240.8, 89.0, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(244.5, 90.6, text(size: 5.6pt, emph("a")))  // Utopia-Ita
  bl(247.0, 90.6, text(size: 4.0pt, "′"))  // MathDesign
  bl(52.0, 48.0, text(size: 8pt, [(a) 自增的操作数钉定]))
  bl(240.6, 47.3, text(size: 8pt, [(b) 相应的活跃范围钉定]))
  bl(47.8, 102.8, text(size: 8pt, [(c) 函数调用的操作数钉定]))
  bl(240.6, 101.6, text(size: 8pt, [(d) 相应的活跃范围钉定]))
})

#let fig-21-5 = fig(340.0, 192.0, {
  at(24.4, 5.2, rect(width: 44.0pt, height: 15.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(24.4, 27.4, rect(width: 44.0pt, height: 50.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(24.4, 86.8, rect(width: 44.0pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(46.3, 21.3, 46.3, 25.2, head: true, pen: 0.28pt)
  sa(46.3, 78.5, 46.3, 84.6, head: true, pen: 0.28pt)
  cubic-arrow((62.1, 78.5), (88.1, 100.3), (88.1, 5.4), (63.7, 25.9), pen: 0.28pt, head: true)
  at(126.6, 4.2, rect(width: 44.0pt, height: 17.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(125.5, 30.5, rect(width: 46.0pt, height: 44.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(126.6, 86.7, rect(width: 44.0pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(148.5, 22.1, 148.5, 28.3, head: true, pen: 0.28pt)
  sa(148.5, 75.2, 148.5, 84.5, head: true, pen: 0.28pt)
  cubic-arrow((165.2, 75.2), (188.0, 94.2), (188.0, 11.3), (166.9, 29.0), pen: 0.28pt, head: true)
  at(136.1, 133.0, rect(width: 30.4pt, height: 30.4pt, fill: luma(90%), stroke: (paint: luma(0%), thickness: 0.34pt), radius: 3pt))
  sa(127.3, 147.9, 139.0, 135.9, head: false, dashed: true, pen: 0.6pt)
  sa(174.7, 147.9, 163.4, 135.9, head: false, dashed: true, pen: 0.6pt)
  sa(175.8, 172.0, 139.0, 159.7, head: false, dashed: true, pen: 0.6pt)
  sa(175.8, 172.0, 163.4, 135.9, head: false, dashed: false, pen: 0.6pt)
  sa(175.8, 172.0, 174.7, 147.9, head: false, dashed: false, pen: 0.6pt)
  at(125.0, 145.6, circle(radius: 2.3pt, fill: black))
  at(136.7, 133.6, circle(radius: 2.3pt, fill: black))
  at(161.1, 133.6, circle(radius: 2.3pt, fill: black))
  at(172.4, 145.6, circle(radius: 2.3pt, fill: black))
  at(136.7, 157.4, circle(radius: 2.3pt, fill: black))
  at(173.5, 169.7, circle(radius: 2.3pt, fill: black))
  at(256.5, 6.0, rect(width: 44.0pt, height: 15.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(256.5, 34.0, rect(width: 44.0pt, height: 39.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(256.5, 87.6, rect(width: 44.0pt, height: 11.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(278.5, 22.0, 278.5, 31.7, head: true, pen: 0.28pt)
  sa(278.5, 73.4, 278.5, 85.3, head: true, pen: 0.28pt)
  cubic-arrow((294.2, 73.4), (314.3, 90.3), (314.3, 17.0), (295.8, 32.5), pen: 0.28pt, head: true)
  at(246.9, 143.3, rect(width: 54.5pt, height: 6.3pt, fill: luma(90%), stroke: (paint: luma(0%), thickness: 0.34pt), radius: 3pt))
  sa(250.3, 146.4, 273.9, 146.4, head: false, dashed: true, pen: 0.6pt)
  sa(273.9, 146.4, 298.3, 146.4, head: false, dashed: true, pen: 0.6pt)
  sa(298.3, 170.0, 273.9, 146.4, head: false, dashed: true, pen: 0.6pt)
  cubic-arrow((298.3, 170.0), (294.5, 158.3), (287.3, 151.2), (273.9, 146.4), pen: 0.6pt, head: false)
  sa(298.3, 170.0, 298.3, 146.4, head: false, dashed: false, pen: 0.6pt)
  at(248.0, 144.1, circle(radius: 2.3pt, fill: black))
  at(271.6, 144.1, circle(radius: 2.3pt, fill: black))
  at(296.0, 144.1, circle(radius: 2.3pt, fill: black))
  at(296.0, 167.7, circle(radius: 2.3pt, fill: black))
  bl(28.1, 10.6, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(31.4, 11.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(36.5, 11.6, text(size: 6.4pt, "←"))  // MathDesign
  bl(44.9, 10.6, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(16.9, 14.9, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(20.4, 15.9, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(28.1, 32.8, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(31.4, 33.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(39.5, 32.8, text(size: 6.4pt, "←"))  // MathDesign
  bl(28.9, 41.2, text(size: 6.4pt, "φ"))  // MathDesign
  bl(32.8, 41.2, text(size: 6.4pt, "("))  // MathDesign
  bl(35.4, 41.2, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(38.7, 42.1, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(41.1, 41.2, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(44.3, 41.2, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(47.6, 42.1, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(50.2, 41.2, text(size: 6.4pt, ")"))  // MathDesign
  bl(28.1, 57.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(31.4, 58.9, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(36.5, 58.9, text(size: 6.4pt, "←"))  // MathDesign
  bl(43.2, 57.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(46.6, 58.9, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(50.8, 58.9, text(size: 6.4pt, "+"))  // MathDesign
  bl(56.1, 57.9, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(28.4, 74.6, text(size: 6.4pt, emph("p")))  // Utopia-Ita
  bl(34.4, 74.6, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(40.6, 74.6, text(size: 7.3pt, raw("br")))  // F41
  bl(50.0, 74.6, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(53.5, 75.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(16.9, 54.6, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(20.4, 55.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(29.8, 93.7, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(36.8, 93.7, text(size: 6.4pt, "←"))  // MathDesign
  bl(43.3, 93.7, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(46.7, 94.7, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(16.9, 94.3, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(20.4, 95.3, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(130.3, 9.6, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(133.6, 10.5, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(138.7, 10.5, text(size: 6.4pt, "←"))  // MathDesign
  bl(147.1, 9.6, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(130.3, 17.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(133.4, 15.4, text(size: 4.5pt, "′"))  // MathDesign
  bl(133.6, 19.9, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(139.5, 17.9, text(size: 6.4pt, "←"))  // MathDesign
  bl(145.4, 17.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(148.7, 18.9, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(119.1, 14.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(122.6, 15.8, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(129.3, 37.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(132.4, 35.3, text(size: 4.5pt, "′"))  // MathDesign
  bl(132.6, 39.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(138.5, 37.9, text(size: 6.4pt, "←"))  // MathDesign
  bl(145.3, 37.9, text(size: 6.4pt, "φ"))  // MathDesign
  bl(149.1, 37.9, text(size: 6.4pt, "("))  // MathDesign
  bl(151.7, 37.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(154.5, 37.9, text(size: 4.5pt, "′"))  // MathDesign
  bl(155.0, 39.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(157.4, 37.9, text(size: 6.4pt, ","))  // Utopia-Reg
  bl(160.6, 37.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(163.4, 37.9, text(size: 4.5pt, "′"))  // MathDesign
  bl(163.9, 39.8, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(166.5, 37.9, text(size: 6.4pt, ")"))  // MathDesign
  bl(129.3, 46.2, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(132.6, 47.2, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(137.7, 47.2, text(size: 6.4pt, "←"))  // MathDesign
  bl(144.4, 46.2, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(147.6, 43.7, text(size: 4.5pt, "′"))  // MathDesign
  bl(147.7, 48.1, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(129.3, 54.6, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(132.6, 55.6, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(137.7, 55.6, text(size: 6.4pt, "←"))  // MathDesign
  bl(144.4, 54.6, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(147.7, 55.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(152.0, 55.6, text(size: 6.4pt, "+"))  // MathDesign
  bl(157.2, 54.6, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(129.3, 63.0, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(132.4, 60.4, text(size: 4.5pt, "′"))  // MathDesign
  bl(132.6, 64.9, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(138.5, 63.0, text(size: 6.4pt, "←"))  // MathDesign
  bl(144.4, 63.0, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(147.7, 63.9, text(size: 4.5pt, "3"))  // Utopia-Reg
  bl(129.6, 71.3, text(size: 6.4pt, emph("p")))  // Utopia-Ita
  bl(135.6, 71.3, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(141.7, 71.3, text(size: 7.3pt, raw("br")))  // F41
  bl(151.1, 71.3, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(154.7, 72.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(118.1, 54.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(121.6, 55.5, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(132.0, 93.6, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(139.0, 93.6, text(size: 6.4pt, "←"))  // MathDesign
  bl(145.5, 93.6, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(148.8, 94.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(119.1, 94.2, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(122.6, 95.2, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(137.4, 128.6, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(140.9, 126.3, text(size: 4.7pt, "′"))  // MathDesign
  bl(141.0, 131.0, text(size: 4.7pt, "1"))  // Utopia-Reg
  bl(161.5, 128.6, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(165.0, 126.3, text(size: 4.7pt, "′"))  // MathDesign
  bl(165.1, 131.0, text(size: 4.7pt, "3"))  // Utopia-Reg
  bl(137.4, 152.7, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(140.9, 150.4, text(size: 4.7pt, "′"))  // MathDesign
  bl(141.0, 155.1, text(size: 4.7pt, "2"))  // Utopia-Reg
  bl(125.4, 142.0, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(129.0, 143.1, text(size: 4.7pt, "1"))  // Utopia-Reg
  bl(173.6, 142.0, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(177.2, 143.0, text(size: 4.7pt, "3"))  // Utopia-Reg
  bl(165.1, 173.5, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(168.6, 174.5, text(size: 4.7pt, "2"))  // Utopia-Reg
  bl(260.3, 11.4, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(267.0, 11.4, text(size: 6.4pt, "←"))  // MathDesign
  bl(274.7, 11.4, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(249.0, 15.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(252.6, 16.6, text(size: 4.5pt, "0"))  // Utopia-Reg
  bl(260.3, 44.5, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(263.6, 45.5, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(268.7, 45.5, text(size: 6.4pt, "←"))  // MathDesign
  bl(275.4, 44.5, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(260.3, 52.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(267.0, 52.9, text(size: 6.4pt, "←"))  // MathDesign
  bl(273.0, 52.9, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(276.3, 53.8, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(280.6, 53.8, text(size: 6.4pt, "+"))  // MathDesign
  bl(285.8, 52.9, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(260.6, 69.6, text(size: 6.4pt, emph("p")))  // Utopia-Ita
  bl(266.6, 69.6, text(size: 6.4pt, "?"))  // Utopia-Reg
  bl(272.7, 69.6, text(size: 7.3pt, raw("br")))  // F41
  bl(282.1, 69.6, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(285.6, 70.6, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(249.0, 55.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(252.6, 56.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(261.9, 94.5, text(size: 6.4pt, "..."))  // Utopia-Reg
  bl(268.9, 94.5, text(size: 6.4pt, "←"))  // MathDesign
  bl(275.5, 94.5, text(size: 6.4pt, emph("x")))  // Utopia-Ita
  bl(278.8, 95.4, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(249.0, 95.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(252.6, 96.0, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(265.4, 156.0, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(259.6, 138.8, text(size: 7.0pt, "{"))  // MathDesign
  bl(262.8, 138.8, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(266.2, 136.6, text(size: 4.7pt, "′"))  // MathDesign
  bl(266.4, 141.3, text(size: 4.7pt, "1"))  // Utopia-Reg
  bl(269.0, 138.8, text(size: 7.0pt, ","))  // Utopia-Reg
  bl(272.4, 138.8, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(275.4, 138.8, text(size: 4.7pt, "′"))  // MathDesign
  bl(276.0, 141.3, text(size: 4.7pt, "2"))  // Utopia-Reg
  bl(278.6, 138.8, text(size: 7.0pt, ","))  // Utopia-Reg
  bl(282.0, 138.8, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(285.0, 138.8, text(size: 4.7pt, "′"))  // MathDesign
  bl(285.6, 141.3, text(size: 4.7pt, "3"))  // Utopia-Reg
  bl(288.7, 138.8, text(size: 7.0pt, "}"))  // MathDesign
  bl(240.5, 140.9, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(244.0, 142.0, text(size: 4.7pt, "1"))  // Utopia-Reg
  bl(304.4, 140.9, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(308.0, 142.0, text(size: 4.7pt, "3"))  // Utopia-Reg
  bl(288.0, 171.7, text(size: 7.0pt, emph("x")))  // Utopia-Ita
  bl(291.6, 172.8, text(size: 4.7pt, "2"))  // Utopia-Reg
  bl(49.0, 109.8, text(size: 8pt, [(a) 丢失复制问题]))
  bl(150.0, 109.4, text(size: 8pt, [(b) 常规 SSA]))
  bl(145.2, 186.2, text(size: 8pt, [(c) 冲突]))
  bl(278.0, 110.5, text(size: 8pt, [(d) 合并之后]))
  bl(268.0, 184.4, text(size: 8pt, [(e) 冲突]))
})

#let fig-21-6 = fig(340.0, 102.0, {
  sa(166.6, 21.5, 166.6, 31.3, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(166.6, 31.3, 138.0, 61.3, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(138.0, 61.3, 138.0, 66.7, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(145.9, 71.1, 145.9, 81.4, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(153.7, 86.3, 153.7, 96.7, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(166.6, 21.5, 166.6, 31.3, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(166.6, 31.3, 243.1, 61.3, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(243.1, 61.3, 243.1, 96.7, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(250.9, 71.1, 250.9, 81.4, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  sa(258.8, 86.3, 258.8, 96.7, head: false, pen: 5.31pt, color: rgb("#ffcccc"))
  at(133.1, 10.4, rect(width: 67.0pt, height: 17.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.43pt), radius: 3pt))
  at(80.6, 61.5, rect(width: 67.0pt, height: 39.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.43pt), radius: 3pt))
  at(185.7, 61.5, rect(width: 67.0pt, height: 39.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.43pt), radius: 3pt))
  sa(159.1, 28.1, 133.1, 58.9, head: true, pen: 0.43pt)
  sa(174.2, 28.1, 200.2, 58.9, head: true, pen: 0.43pt)
  bl(139.1, 21.5, text(size: 9.8pt, emph("a")))  // Utopia-Ita
  bl(149.7, 21.5, text(size: 9.8pt, "←"))  // MathDesign
  bl(161.3, 21.5, text(size: 9.8pt, "..."))  // Utopia-Reg
  bl(86.4, 72.1, text(size: 9.8pt, emph("b")))  // Utopia-Ita
  bl(96.8, 72.1, text(size: 9.8pt, "←"))  // MathDesign
  bl(106.2, 72.1, text(size: 9.8pt, emph("a")))  // Utopia-Ita
  bl(86.0, 84.8, text(size: 9.8pt, emph("c")))  // Utopia-Ita
  bl(96.0, 84.8, text(size: 9.8pt, "←"))  // MathDesign
  bl(105.1, 84.8, text(size: 9.8pt, emph("b")))  // Utopia-Ita
  bl(112.8, 84.8, text(size: 9.8pt, "+"))  // MathDesign
  bl(121.1, 84.8, text(size: 9.8pt, "2"))  // Utopia-Reg
  bl(88.9, 97.6, text(size: 9.8pt, "..."))  // Utopia-Reg
  bl(99.5, 97.6, text(size: 9.8pt, "←"))  // MathDesign
  bl(109.2, 97.6, text(size: 9.8pt, emph("c")))  // Utopia-Ita
  bl(116.4, 97.6, text(size: 9.8pt, "+"))  // MathDesign
  bl(124.7, 97.6, text(size: 9.8pt, "1"))  // Utopia-Reg
  bl(191.8, 72.1, text(size: 9.8pt, emph("d")))  // Utopia-Ita
  bl(202.9, 72.1, text(size: 9.8pt, "←"))  // MathDesign
  bl(212.2, 72.1, text(size: 9.8pt, emph("a")))  // Utopia-Ita
  bl(191.3, 84.8, text(size: 9.8pt, emph("e")))  // Utopia-Ita
  bl(201.5, 84.8, text(size: 9.8pt, "←"))  // MathDesign
  bl(211.0, 84.8, text(size: 9.8pt, emph("d")))  // Utopia-Ita
  bl(220.5, 84.8, text(size: 9.8pt, "+"))  // MathDesign
  bl(227.5, 84.8, text(size: 9.8pt, "1"))  // Utopia-Reg
  bl(193.9, 97.6, text(size: 9.8pt, "..."))  // Utopia-Reg
  bl(204.6, 97.6, text(size: 9.8pt, "←"))  // MathDesign
  bl(214.9, 97.6, text(size: 9.8pt, emph("a")))  // Utopia-Ita
  bl(222.7, 97.6, text(size: 9.8pt, "+"))  // MathDesign
  bl(230.7, 97.6, text(size: 9.8pt, emph("e")))  // Utopia-Ita
})

