#import "cfg.typ": *

// 第 20 章插图（原书 pp. 281–294）：由原图矢量数据逐项转写（rawgen.py），文字按基线定位；子图说明译为中文。
// bl(x, y, body)：文字水平居中于 x，基线位于 y。
#let bl(x, y, body) = at(x - 60, y, box(width: 120pt, height: 0pt, align(center, text(top-edge: "baseline", bottom-edge: "baseline", body))))

#let fig-20-1 = fig(340.0, 265.0, {
  at(65.9, 29.2, rect(width: 56.5pt, height: 23.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(29.4, 83.6, rect(width: 56.5pt, height: 34.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(102.4, 83.6, rect(width: 56.5pt, height: 24.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(65.9, 149.0, rect(width: 56.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(86.9, 52.8, 69.7, 81.1, head: true, pen: 0.36pt)
  sa(102.1, 52.8, 120.9, 81.2, head: true, pen: 0.36pt)
  sa(69.1, 118.2, 87.7, 146.6, head: true, pen: 0.36pt)
  sa(123.2, 108.2, 100.1, 146.5, head: true, pen: 0.36pt)
  sa(164.0, 20.0, 314.2, 20.0, head: false, pen: 0.49pt)
  at(174.3, 25.6, rect(width: 132.5pt, height: 24.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(174.3, 63.4, rect(width: 132.5pt, height: 24.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(174.3, 101.2, rect(width: 132.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(174.3, 129.1, rect(width: 132.5pt, height: 34.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  cubic-arrow((307.0, 163.9), (322.7, 145.1), (322.7, 119.8), (308.7, 103.1), pen: 0.36pt, head: true)
  sa(240.5, 50.5, 240.5, 60.5, head: true, pen: 0.36pt)
  sa(240.5, 88.3, 240.5, 98.3, head: true, pen: 0.36pt)
  cubic-arrow((307.0, 50.5), (326.7, 73.9), (326.7, 105.5), (308.7, 126.9), pen: 0.36pt, head: true)
  sa(83.9, 198.8, 257.1, 198.8, head: false, pen: 0.49pt)
  at(84.0, 204.4, rect(width: 170.8pt, height: 44.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  bl(70.7, 37.2, text(size: 8.2pt, emph("q")))  // Utopia-Ita
  bl(77.4, 37.2, text(size: 8.2pt, "="))  // MathDesign
  bl(92.3, 37.2, text(size: 9.4pt, "test"))  // SFTT1000
  bl(70.7, 47.9, text(size: 8.2pt, emph("q")))  // Utopia-Ita
  bl(78.3, 47.9, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(86.2, 47.9, text(size: 9.4pt, "br"))  // SFTT1000
  bl(96.5, 47.9, text(size: 8.2pt, emph("l")))  // Utopia-Ita
  bl(100.1, 49.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(19.4, 92.5, text(size: 8.2pt, emph("l")))  // Utopia-Ita
  bl(23.0, 93.8, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(26.7, 93.8, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(41.8, 92.5, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(49.6, 92.5, text(size: 8.2pt, "="))  // MathDesign
  bl(55.8, 92.5, text(size: 8.2pt, emph("a")))  // Utopia-Ita
  bl(42.1, 103.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(49.6, 103.3, text(size: 8.2pt, "="))  // MathDesign
  bl(55.6, 103.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(62.7, 103.3, text(size: 8.2pt, "+"))  // MathDesign
  bl(69.4, 103.3, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(45.3, 114.1, text(size: 9.4pt, "br"))  // SFTT1000
  bl(54.3, 114.1, text(size: 8.2pt, emph("l")))  // Utopia-Ita
  bl(57.9, 115.3, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(107.2, 92.5, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(115.0, 92.5, text(size: 8.2pt, "="))  // MathDesign
  bl(121.0, 92.5, text(size: 8.2pt, emph("b")))  // Utopia-Ita
  bl(106.8, 103.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(114.3, 103.3, text(size: 8.2pt, "="))  // MathDesign
  bl(120.2, 103.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(126.2, 103.3, text(size: 8.2pt, "∗"))  // MathDesign
  bl(132.4, 103.3, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(55.9, 158.9, text(size: 8.2pt, emph("l")))  // Utopia-Ita
  bl(59.5, 160.1, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(63.1, 160.1, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(77.9, 158.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(85.4, 158.9, text(size: 8.2pt, "="))  // MathDesign
  bl(90.9, 158.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(97.7, 158.9, text(size: 8.2pt, "+"))  // MathDesign
  bl(104.8, 158.9, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(191.0, 16.8, text(size: 7.4pt, "ALU1"))  // Utopia-Reg
  bl(237.5, 16.8, text(size: 7.4pt, "ALU2"))  // Utopia-Reg
  bl(271.6, 16.8, text(size: 7.4pt, "ALU3"))  // Utopia-Reg
  bl(300.2, 16.8, text(size: 7.4pt, "ALU4"))  // Utopia-Reg
  bl(184.0, 35.0, text(size: 7.4pt, emph("q")))  // Utopia-Ita
  bl(190.0, 35.0, text(size: 7.4pt, "="))  // MathDesign
  bl(203.5, 35.0, text(size: 8.4pt, "test"))  // SFTT0900
  bl(237.5, 35.0, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(273.8, 35.0, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(302.4, 35.0, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(184.0, 44.9, text(size: 7.4pt, emph("q")))  // Utopia-Ita
  bl(190.8, 44.9, text(size: 7.4pt, "?"))  // Utopia-Reg
  bl(198.0, 44.9, text(size: 8.4pt, "br"))  // SFTT0900
  bl(207.2, 44.9, text(size: 7.4pt, emph("l")))  // Utopia-Ita
  bl(210.4, 46.0, text(size: 4.9pt, "1"))  // Utopia-Reg
  bl(237.5, 44.9, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(273.8, 44.9, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(302.4, 44.9, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(184.0, 72.8, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(191.0, 72.8, text(size: 7.4pt, "="))  // MathDesign
  bl(196.5, 72.8, text(size: 7.4pt, emph("b")))  // Utopia-Ita
  bl(237.5, 72.8, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(273.8, 72.8, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(302.4, 72.8, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(183.6, 82.7, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(190.4, 82.7, text(size: 7.4pt, "="))  // MathDesign
  bl(195.8, 82.7, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(201.1, 82.7, text(size: 7.4pt, "∗"))  // MathDesign
  bl(206.7, 82.7, text(size: 7.4pt, emph("y")))  // Utopia-Ita
  bl(237.5, 82.7, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(273.8, 82.7, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(302.4, 82.7, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(165.5, 110.6, text(size: 7.4pt, emph("l")))  // Utopia-Ita
  bl(168.7, 111.7, text(size: 4.9pt, "2"))  // Utopia-Reg
  bl(171.9, 111.7, text(size: 7.4pt, ":"))  // Utopia-Reg
  bl(182.7, 110.6, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(189.5, 110.6, text(size: 7.4pt, "="))  // MathDesign
  bl(194.4, 110.6, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(200.5, 110.6, text(size: 7.4pt, "+"))  // MathDesign
  bl(206.9, 110.6, text(size: 7.4pt, "1"))  // Utopia-Reg
  bl(234.9, 110.6, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(271.2, 110.6, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(299.8, 110.6, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(165.5, 138.5, text(size: 7.4pt, emph("l")))  // Utopia-Ita
  bl(168.7, 139.6, text(size: 4.9pt, "1"))  // Utopia-Reg
  bl(171.9, 139.6, text(size: 7.4pt, ":"))  // Utopia-Reg
  bl(183.0, 138.5, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(190.1, 138.5, text(size: 7.4pt, "="))  // MathDesign
  bl(195.6, 138.5, text(size: 7.4pt, emph("a")))  // Utopia-Ita
  bl(235.0, 138.5, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(271.2, 138.5, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(299.8, 138.5, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(183.6, 148.4, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(190.4, 148.4, text(size: 7.4pt, "="))  // MathDesign
  bl(195.8, 148.4, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(202.2, 148.4, text(size: 7.4pt, "+"))  // MathDesign
  bl(208.3, 148.4, text(size: 7.4pt, emph("y")))  // Utopia-Ita
  bl(235.0, 148.4, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(271.2, 148.4, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(299.8, 148.4, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(186.6, 158.2, text(size: 8.4pt, "br"))  // SFTT0900
  bl(194.6, 158.2, text(size: 7.4pt, emph("l")))  // Utopia-Ita
  bl(197.8, 159.4, text(size: 4.9pt, "2"))  // Utopia-Reg
  bl(235.0, 158.2, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(271.2, 158.2, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(299.8, 158.2, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(110.9, 195.6, text(size: 7.4pt, "ALU1"))  // Utopia-Reg
  bl(160.0, 195.6, text(size: 7.4pt, "ALU2"))  // Utopia-Reg
  bl(201.5, 195.6, text(size: 7.4pt, "ALU3"))  // Utopia-Reg
  bl(240.3, 195.6, text(size: 7.4pt, "ALU4"))  // Utopia-Reg
  bl(93.7, 213.8, text(size: 7.4pt, emph("q")))  // Utopia-Ita
  bl(99.7, 213.8, text(size: 7.4pt, "="))  // MathDesign
  bl(113.2, 213.8, text(size: 8.4pt, "test"))  // SFTT0900
  bl(150.4, 213.8, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(154.2, 214.9, text(size: 4.9pt, "1"))  // Utopia-Reg
  bl(159.2, 214.9, text(size: 7.4pt, "="))  // MathDesign
  bl(165.6, 213.8, text(size: 7.4pt, emph("b")))  // Utopia-Ita
  bl(196.8, 213.8, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(200.6, 214.9, text(size: 4.9pt, "2"))  // Utopia-Reg
  bl(205.7, 214.9, text(size: 7.4pt, "="))  // MathDesign
  bl(212.1, 213.8, text(size: 7.4pt, emph("a")))  // Utopia-Ita
  bl(240.2, 213.8, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(93.3, 223.7, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(96.3, 224.8, text(size: 4.9pt, "1"))  // Utopia-Reg
  bl(101.4, 224.8, text(size: 7.4pt, "="))  // MathDesign
  bl(107.6, 223.7, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(112.1, 224.8, text(size: 4.9pt, "1"))  // Utopia-Reg
  bl(115.9, 224.8, text(size: 7.4pt, "∗"))  // MathDesign
  bl(121.3, 223.7, text(size: 7.4pt, emph("y")))  // Utopia-Ita
  bl(150.0, 223.7, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(153.0, 224.8, text(size: 4.9pt, "2"))  // Utopia-Reg
  bl(158.0, 224.8, text(size: 7.4pt, "="))  // MathDesign
  bl(164.3, 223.7, text(size: 7.4pt, emph("x")))  // Utopia-Ita
  bl(168.8, 224.8, text(size: 4.9pt, "2"))  // Utopia-Reg
  bl(173.6, 224.8, text(size: 7.4pt, "+"))  // MathDesign
  bl(179.5, 223.7, text(size: 7.4pt, emph("y")))  // Utopia-Ita
  bl(203.9, 223.7, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(240.2, 223.7, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(93.3, 233.5, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(100.1, 233.5, text(size: 7.4pt, "="))  // MathDesign
  bl(105.6, 233.5, text(size: 7.4pt, emph("q")))  // Utopia-Ita
  bl(113.0, 233.5, text(size: 7.4pt, "?"))  // Utopia-Reg
  bl(118.4, 233.5, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(121.4, 234.7, text(size: 4.9pt, "1"))  // Utopia-Reg
  bl(124.6, 234.7, text(size: 7.4pt, ":"))  // Utopia-Reg
  bl(128.7, 233.5, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(132.4, 234.7, text(size: 4.9pt, "2"))  // Utopia-Reg
  bl(157.4, 233.5, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(203.9, 233.5, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(240.2, 233.5, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(93.3, 243.4, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(100.1, 243.4, text(size: 7.4pt, "="))  // MathDesign
  bl(105.1, 243.4, text(size: 7.4pt, emph("r")))  // Utopia-Ita
  bl(111.2, 243.4, text(size: 7.4pt, "+"))  // MathDesign
  bl(117.6, 243.4, text(size: 7.4pt, "1"))  // Utopia-Reg
  bl(157.4, 243.4, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(203.9, 243.4, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(240.2, 243.4, text(size: 7.4pt, "-"))  // Utopia-Reg
  bl(84.0, 175.8, text(size: 8pt, [(a) 控制流]))
  bl(226.4, 175.8, text(size: 8pt, [(b) 按基本块顺序]))
  bl(159.7, 260.1, text(size: 8pt, [(c) if 转换之后]))
})

#let fig-20-2 = fig(340.0, 51.0, {
  sa(8.1, 17.0, 13.7, 17.0, head: false, pen: 0.42pt)
  bl(10.4, 12.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(17.1, 12.6, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(21.8, 12.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(30.4, 12.6, text(size: 8.0pt, "="))  // MathDesign
  bl(36.1, 12.6, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(43.0, 12.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(49.8, 12.6, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(10.4, 22.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(17.1, 22.5, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(21.8, 22.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(30.4, 22.5, text(size: 8.0pt, "="))  // MathDesign
  bl(36.1, 22.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(42.1, 22.5, text(size: 8.0pt, "∗"))  // MathDesign
  bl(48.7, 22.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(115.8, 12.6, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(119.0, 14.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(124.3, 14.2, text(size: 8.0pt, "="))  // MathDesign
  bl(131.0, 12.6, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(137.9, 12.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(144.7, 12.6, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(115.8, 22.5, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(119.0, 24.1, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(124.3, 24.1, text(size: 8.0pt, "="))  // MathDesign
  bl(131.0, 22.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(137.0, 22.5, text(size: 8.0pt, "∗"))  // MathDesign
  bl(143.6, 22.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(116.7, 32.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(124.1, 32.5, text(size: 8.0pt, "="))  // MathDesign
  bl(130.0, 32.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(137.4, 32.5, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(141.3, 32.5, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(145.6, 34.1, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(149.1, 34.1, text(size: 8.0pt, ":"))  // Utopia-Reg
  bl(153.4, 32.5, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(157.5, 34.1, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(246.0, 12.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(253.5, 12.6, text(size: 8.0pt, "="))  // MathDesign
  bl(259.3, 12.6, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(266.1, 12.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(273.0, 12.6, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(245.1, 22.5, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(252.3, 22.5, text(size: 8.0pt, "="))  // MathDesign
  bl(258.0, 22.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(264.0, 22.5, text(size: 8.0pt, "∗"))  // MathDesign
  bl(270.7, 22.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(246.0, 32.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(253.5, 32.5, text(size: 8.0pt, "="))  // MathDesign
  bl(265.9, 32.5, text(size: 8.5pt, raw("cmov")))  // LMMono9-Re
  bl(278.8, 32.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(283.9, 32.5, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(287.5, 32.5, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(33.2, 46.5, text(size: 8pt, [(a) 完全谓词化]))
  bl(160.1, 46.5, text(size: 8pt, [(b) 使用 select 的推测]))
  bl(289.4, 46.5, text(size: 8pt, [(c) 使用 cmov 的推测]))
})

#let fig-20-3 = fig(340.0, 101.0, {
  bl(8.1, 13.8, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(15.3, 13.8, text(size: 8.0pt, "="))  // MathDesign
  bl(29.9, 13.8, text(size: 8.5pt, raw("ld.s(")))  // LMMono9-Re
  bl(50.7, 13.8, text(size: 8.5pt, raw("addr")))  // LMMono10-I
  bl(62.5, 13.8, text(size: 8.5pt, raw(")")))  // LMMono9-Re
  bl(17.7, 23.8, text(size: 8.5pt, raw("chk.s")))  // LMMono9-Re
  bl(39.9, 23.8, text(size: 8.5pt, raw("(t)")))  // LMMono9-Re
  bl(8.9, 33.7, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(15.6, 33.7, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(20.3, 33.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(28.9, 33.7, text(size: 8.0pt, "="))  // MathDesign
  bl(33.9, 33.7, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(230.0, 13.8, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(237.2, 13.8, text(size: 8.0pt, "="))  // MathDesign
  bl(254.1, 13.8, text(size: 8.5pt, raw("ldw.d(")))  // LMMono9-Re
  bl(277.0, 13.8, text(size: 8.5pt, raw("addr")))  // LMMono10-I
  bl(288.9, 13.8, text(size: 8.5pt, raw(")")))  // LMMono9-Re
  bl(230.9, 23.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(238.4, 23.8, text(size: 8.0pt, "="))  // MathDesign
  bl(255.3, 23.8, text(size: 8.5pt, raw("select")))  // LMMono9-Re
  bl(272.3, 23.8, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(279.6, 23.8, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(283.5, 23.8, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(289.9, 23.8, text(size: 8.0pt, ":"))  // Utopia-Reg
  bl(294.0, 23.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(277.3, 44.7, text(size: 8.0pt, "/"))  // MathDesign
  bl(9.0, 74.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(16.5, 74.5, text(size: 8.0pt, "="))  // MathDesign
  bl(33.3, 74.5, text(size: 8.5pt, raw("select")))  // LMMono9-Re
  bl(50.4, 74.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(57.7, 74.5, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(68.6, 74.5, text(size: 8.0pt, emph("addr")))  // Utopia-Ita
  bl(79.8, 74.5, text(size: 8.0pt, ":"))  // Utopia-Reg
  bl(96.3, 74.5, text(size: 8.0pt, emph("dummy")))  // Utopia-Ita
  bl(13.2, 84.5, text(size: 8.5pt, raw("stw")))  // LMMono9-Re
  bl(21.1, 84.5, text(size: 8.0pt, "("))  // MathDesign
  bl(24.8, 84.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(29.0, 84.5, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(40.7, 84.5, text(size: 8.0pt, emph("value")))  // Utopia-Ita
  bl(51.6, 84.5, text(size: 8.0pt, ")"))  // MathDesign
  bl(238.4, 74.5, text(size: 8.0pt, emph("index")))  // Utopia-Ita
  bl(251.8, 74.5, text(size: 8.0pt, "="))  // MathDesign
  bl(269.4, 74.5, text(size: 8.5pt, raw("select")))  // LMMono9-Re
  bl(286.4, 74.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(293.7, 74.5, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(297.4, 74.5, text(size: 8.0pt, emph("i")))  // Utopia-Ita
  bl(303.2, 74.5, text(size: 8.0pt, ":"))  // Utopia-Reg
  bl(308.0, 74.5, text(size: 8.0pt, emph("j")))  // Utopia-Ita
  bl(235.2, 84.5, text(size: 8.5pt, raw("stw")))  // LMMono9-Re
  bl(243.0, 84.5, text(size: 8.0pt, "("))  // MathDesign
  bl(246.7, 84.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(251.0, 84.5, text(size: 8.0pt, "["))  // MathDesign
  bl(262.1, 84.5, text(size: 8.0pt, emph("index")))  // Utopia-Ita
  bl(273.2, 84.5, text(size: 8.0pt, "]"))  // MathDesign
  bl(275.4, 84.5, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(287.1, 84.5, text(size: 8.0pt, emph("value")))  // Utopia-Ita
  bl(298.0, 84.5, text(size: 8.0pt, ")"))  // MathDesign
  bl(43.2, 46.6, text(size: 8pt, [(a) IA64 推测加载]))
  bl(280.5, 44.7, text(size: 8pt, [(b) Multiflow/ST231]))
  bl(280.5, 54.7, text(size: 8pt, [可忽略异常的加载]))
  bl(50.4, 97.0, text(size: 8pt, [(c) 基址存储提升]))
  bl(269.9, 97.0, text(size: 8pt, [(d) 下标存储提升]))
})

#let fig-20-4 = fig(340.0, 86.0, {
  at(66.8, 14.3, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(39.8, 41.4, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(93.9, 41.4, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(60.5, 68.5, rect(width: 56.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(81.1, 29.3, 71.1, 39.3, head: true, pen: 0.36pt)
  sa(96.3, 29.3, 106.3, 39.3, head: true, pen: 0.36pt)
  sa(69.2, 56.4, 79.2, 66.4, head: true, pen: 0.36pt)
  sa(108.2, 56.4, 98.2, 66.4, head: true, pen: 0.36pt)
  at(151.3, 46.0, rect(width: 5.5pt, height: 5.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(152.8, 4.4, rect(width: 56.5pt, height: 34.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(205.4, 46.0, rect(width: 5.5pt, height: 5.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(152.8, 68.5, rect(width: 56.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(163.6, 39.3, 158.9, 44.0, head: true, pen: 0.36pt)
  sa(198.6, 39.3, 203.3, 44.0, head: true, pen: 0.36pt)
  sa(157.0, 51.7, 171.6, 66.4, head: true, pen: 0.36pt)
  sa(205.2, 51.7, 190.6, 66.4, head: true, pen: 0.36pt)
  at(242.4, 31.5, rect(width: 59.1pt, height: 34.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  bl(72.0, 23.6, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(79.8, 23.6, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(87.6, 23.6, text(size: 9.4pt, raw("br")))  // F41
  bl(68.9, 11.2, text(size: 8.2pt, emph("head")))  // Utopia-Ita
  bl(44.2, 50.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(47.6, 51.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(53.2, 51.9, text(size: 8.2pt, "="))  // MathDesign
  bl(60.3, 50.6, text(size: 8.2pt, emph("g")))  // Utopia-Ita
  bl(69.2, 50.6, text(size: 8.2pt, "+"))  // MathDesign
  bl(75.1, 50.6, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(98.3, 50.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(101.7, 51.5, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(107.3, 51.5, text(size: 8.2pt, "="))  // MathDesign
  bl(114.3, 50.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(64.9, 78.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(72.4, 78.0, text(size: 8.2pt, "="))  // MathDesign
  bl(79.4, 78.0, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(85.1, 78.0, text(size: 8.2pt, "("))  // MathDesign
  bl(88.1, 78.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(91.5, 79.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(94.5, 78.0, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(98.2, 78.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(101.6, 79.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(104.9, 78.0, text(size: 8.2pt, ")"))  // MathDesign
  bl(50.2, 78.8, text(size: 8.2pt, emph("exit")))  // Utopia-Ita
  bl(157.2, 12.8, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(160.6, 14.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(166.3, 14.1, text(size: 8.2pt, "="))  // MathDesign
  bl(173.4, 12.8, text(size: 8.2pt, emph("g")))  // Utopia-Ita
  bl(182.2, 12.8, text(size: 8.2pt, "+"))  // MathDesign
  bl(188.1, 12.8, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(157.2, 23.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(160.6, 24.8, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(166.3, 24.8, text(size: 8.2pt, "="))  // MathDesign
  bl(173.2, 23.6, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(158.0, 34.3, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(165.8, 34.3, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(173.7, 34.3, text(size: 9.4pt, raw("br")))  // F41
  bl(157.2, 78.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(164.8, 78.0, text(size: 8.2pt, "="))  // MathDesign
  bl(171.8, 78.0, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(177.5, 78.0, text(size: 8.2pt, "("))  // MathDesign
  bl(180.5, 78.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(183.9, 79.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(186.9, 78.0, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(190.6, 78.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(194.0, 79.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(197.3, 78.0, text(size: 8.2pt, ")"))  // MathDesign
  bl(246.8, 39.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(250.2, 41.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(255.8, 41.1, text(size: 8.2pt, "="))  // MathDesign
  bl(263.0, 39.9, text(size: 8.2pt, emph("g")))  // Utopia-Ita
  bl(271.8, 39.9, text(size: 8.2pt, "+"))  // MathDesign
  bl(277.7, 39.9, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(246.8, 50.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(250.2, 51.9, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(255.8, 51.9, text(size: 8.2pt, "="))  // MathDesign
  bl(262.8, 50.6, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(246.8, 61.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(254.3, 61.4, text(size: 8.2pt, "="))  // MathDesign
  bl(260.6, 61.4, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(269.1, 61.4, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(275.2, 61.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(278.6, 62.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(282.2, 62.6, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(286.7, 61.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(290.9, 62.6, text(size: 5.8pt, "2"))  // Utopia-Reg
})

#let fig-20-5 = fig(340.0, 104.0, {
  at(39.3, 32.5, rect(width: 31.0pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(5.8, 59.6, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(59.9, 59.6, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(20.1, 86.6, rect(width: 69.3pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(75.0, 32.5, rect(width: 36.1pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  cubic-arrow((102.1, 47.5), (114.7, 58.1), (105.8, 85.0), (91.7, 87.5), pen: 0.36pt, head: true)
  sa(47.2, 47.5, 36.8, 57.9, head: true, pen: 0.36pt)
  sa(62.3, 47.5, 72.7, 57.9, head: true, pen: 0.36pt)
  sa(35.3, 74.5, 45.7, 84.9, head: true, pen: 0.36pt)
  sa(74.2, 74.5, 63.9, 84.9, head: true, pen: 0.36pt)
  at(117.1, 32.5, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(150.5, 5.4, rect(width: 31.0pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(171.2, 32.5, rect(width: 43.8pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(137.7, 59.6, rect(width: 56.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(164.8, 86.6, rect(width: 56.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(186.2, 5.4, rect(width: 36.1pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(158.4, 20.4, 148.4, 30.4, head: true, pen: 0.36pt)
  sa(173.6, 20.4, 183.6, 30.4, head: true, pen: 0.36pt)
  sa(146.5, 47.5, 156.5, 57.5, head: true, pen: 0.36pt)
  sa(185.5, 47.5, 175.5, 57.5, head: true, pen: 0.36pt)
  sa(173.6, 74.5, 183.6, 84.5, head: true, pen: 0.36pt)
  cubic-arrow((213.3, 20.4), (233.5, 37.4), (216.4, 66.2), (201.4, 84.1), pen: 0.36pt, head: true)
  at(266.9, 86.6, rect(width: 56.5pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(233.4, 24.1, rect(width: 69.3pt, height: 34.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(304.1, 59.6, rect(width: 36.1pt, height: 14.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(277.1, 59.0, 290.2, 84.5, head: true, pen: 0.36pt)
  sa(314.6, 74.5, 304.2, 84.9, head: true, pen: 0.36pt)
  bl(44.4, 41.8, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(52.2, 41.8, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(60.1, 41.8, text(size: 9.4pt, raw("br")))  // F41
  bl(10.2, 68.8, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(13.6, 70.0, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(19.2, 70.0, text(size: 8.2pt, "="))  // MathDesign
  bl(26.4, 68.8, text(size: 8.2pt, emph("g")))  // Utopia-Ita
  bl(35.2, 68.8, text(size: 8.2pt, "+"))  // MathDesign
  bl(41.1, 68.8, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(10.7, 55.2, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(15.2, 56.5, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(64.3, 68.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(67.7, 69.7, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(73.4, 69.7, text(size: 8.2pt, "="))  // MathDesign
  bl(80.3, 68.4, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(95.3, 55.2, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(99.9, 56.5, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(24.5, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(32.0, 96.1, text(size: 8.2pt, "="))  // MathDesign
  bl(39.1, 96.1, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(44.7, 96.1, text(size: 8.2pt, "("))  // MathDesign
  bl(47.7, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(51.1, 97.4, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(54.2, 96.1, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(57.9, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(61.3, 97.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(64.4, 96.1, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(68.0, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(71.4, 97.4, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(74.8, 96.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(10.5, 96.2, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(15.0, 97.5, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(79.4, 41.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(82.8, 42.6, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(88.4, 42.6, text(size: 8.2pt, "="))  // MathDesign
  bl(97.5, 41.3, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(121.5, 41.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(124.9, 43.0, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(130.5, 43.0, text(size: 8.2pt, "="))  // MathDesign
  bl(137.6, 41.7, text(size: 8.2pt, emph("g")))  // Utopia-Ita
  bl(146.5, 41.7, text(size: 8.2pt, "+"))  // MathDesign
  bl(152.4, 41.7, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(121.9, 28.1, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(126.5, 29.4, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(155.7, 14.7, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(163.4, 14.7, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(171.3, 14.7, text(size: 9.4pt, raw("br")))  // F41
  bl(175.6, 41.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(179.0, 42.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(184.6, 42.6, text(size: 8.2pt, "="))  // MathDesign
  bl(191.6, 41.4, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(206.6, 28.1, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(211.1, 29.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(142.2, 69.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(147.1, 70.3, text(size: 5.8pt, "12"))  // Utopia-Reg
  bl(154.2, 70.3, text(size: 8.2pt, "="))  // MathDesign
  bl(162.3, 69.1, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(167.9, 69.1, text(size: 8.2pt, "("))  // MathDesign
  bl(170.9, 69.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(174.3, 70.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(177.4, 69.1, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(181.1, 69.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(184.5, 70.3, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(187.8, 69.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(125.0, 69.2, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(131.1, 70.4, text(size: 5.8pt, "12"))  // Utopia-Reg
  bl(169.2, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(176.7, 96.1, text(size: 8.2pt, "="))  // MathDesign
  bl(183.7, 96.1, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(189.4, 96.1, text(size: 8.2pt, "("))  // MathDesign
  bl(192.4, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(197.3, 97.4, text(size: 5.8pt, "12"))  // Utopia-Reg
  bl(201.9, 96.1, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(205.6, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(209.0, 97.4, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(212.4, 96.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(155.2, 96.2, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(159.7, 97.5, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(190.6, 14.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(194.0, 15.5, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(199.6, 15.5, text(size: 8.2pt, "="))  // MathDesign
  bl(208.7, 14.3, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(271.3, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(278.8, 96.1, text(size: 8.2pt, "="))  // MathDesign
  bl(285.8, 96.1, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(291.5, 96.1, text(size: 8.2pt, "("))  // MathDesign
  bl(294.5, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(299.4, 97.4, text(size: 5.8pt, "12"))  // Utopia-Reg
  bl(304.0, 96.1, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(307.7, 96.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(311.1, 97.4, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(314.4, 96.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(237.8, 32.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(241.2, 33.8, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(246.8, 33.8, text(size: 8.2pt, "="))  // MathDesign
  bl(254.0, 32.5, text(size: 8.2pt, emph("g")))  // Utopia-Ita
  bl(262.8, 32.5, text(size: 8.2pt, "+"))  // MathDesign
  bl(268.7, 32.5, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(237.8, 43.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(241.2, 44.5, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(246.8, 44.5, text(size: 8.2pt, "="))  // MathDesign
  bl(253.8, 43.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(237.8, 54.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(242.7, 55.3, text(size: 5.8pt, "12"))  // Utopia-Reg
  bl(249.9, 55.3, text(size: 8.2pt, "="))  // MathDesign
  bl(257.2, 54.0, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(265.7, 54.0, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(271.7, 54.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(275.1, 55.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(278.8, 55.3, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(283.3, 54.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(287.5, 55.3, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(308.5, 68.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(311.9, 69.6, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(317.5, 69.6, text(size: 8.2pt, "="))  // MathDesign
  bl(326.6, 68.4, text(size: 8.2pt, "..."))  // Utopia-Reg
})

#let fig-20-6 = fig(340.0, 300.0, {
  at(26.1, 14.8, rect(width: 30.2pt, height: 22.4pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(73.6, 19.4, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(119.4, 19.4, rect(width: 27.2pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(11.8, 76.6, rect(width: 26.8pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(58.5, 46.2, rect(width: 63.2pt, height: 24.5pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(119.6, 65.3, rect(width: 26.9pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(60.5, 79.0, rect(width: 55.0pt, height: 23.8pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(30.0, 116.5, rect(width: 51.1pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  sa(37.9, 37.7, 28.2, 72.4, head: true, pen: 1.08pt)
  sa(56.9, 36.4, 67.8, 43.6, head: true, pen: 1.08pt)
  sa(87.8, 32.8, 88.7, 43.0, head: true, pen: 0.36pt)
  sa(124.1, 32.8, 109.2, 44.0, head: true, pen: 0.36pt)
  sa(89.3, 71.2, 89.1, 74.7, head: true, pen: 1.08pt)
  sa(119.4, 77.7, 118.5, 78.0, head: true, pen: 0.36pt)
  sa(30.6, 90.4, 47.7, 113.0, head: true, pen: 1.08pt)
  sa(75.6, 103.3, 65.6, 113.3, head: true, pen: 1.08pt)
  at(186.6, 4.3, rect(width: 30.2pt, height: 22.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(239.3, 8.9, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(290.2, 8.9, rect(width: 27.2pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(152.3, 45.0, rect(width: 26.8pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(199.6, 40.4, rect(width: 43.4pt, height: 22.4pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(302.7, 59.9, rect(width: 26.9pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(248.6, 39.4, rect(width: 52.5pt, height: 24.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(207.2, 76.4, rect(width: 30.2pt, height: 22.6pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(245.8, 75.8, rect(width: 55.0pt, height: 23.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(172.1, 116.9, rect(width: 61.2pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(190.4, 26.9, 174.4, 42.9, head: true, pen: 0.36pt)
  sa(208.0, 26.9, 213.7, 37.5, head: true, pen: 0.36pt)
  sa(257.0, 22.3, 265.9, 36.9, head: true, pen: 0.36pt)
  sa(298.4, 22.3, 286.5, 37.1, head: true, pen: 0.36pt)
  sa(274.3, 64.0, 273.9, 72.9, head: true, pen: 0.36pt)
  sa(221.7, 63.4, 221.9, 72.1, head: true, pen: 1.08pt)
  sa(302.5, 73.3, 300.2, 74.4, head: true, pen: 0.36pt)
  sa(169.2, 58.4, 197.9, 114.3, head: true, pen: 0.36pt)
  sa(249.7, 99.7, 218.9, 115.5, head: true, pen: 0.36pt)
  sa(215.8, 99.5, 208.3, 113.4, head: true, pen: 1.08pt)
  at(25.5, 156.1, rect(width: 30.2pt, height: 22.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(78.1, 160.7, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(129.0, 160.7, rect(width: 27.2pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(7.6, 196.8, rect(width: 26.8pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(38.5, 190.7, rect(width: 43.4pt, height: 25.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(141.5, 211.7, rect(width: 26.9pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(87.4, 191.2, rect(width: 52.5pt, height: 24.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(46.0, 232.2, rect(width: 30.2pt, height: 14.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(84.6, 227.6, rect(width: 55.0pt, height: 23.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(10.9, 268.3, rect(width: 61.2pt, height: 14.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(34.4, 178.7, 26.0, 194.2, head: true, pen: 0.36pt)
  sa(46.8, 178.7, 51.9, 188.2, head: true, pen: 0.36pt)
  sa(95.8, 174.1, 104.7, 188.7, head: true, pen: 0.36pt)
  sa(137.2, 174.1, 125.3, 188.9, head: true, pen: 0.36pt)
  sa(113.1, 215.8, 112.8, 224.7, head: true, pen: 0.36pt)
  sa(60.5, 216.3, 60.8, 229.3, head: true, pen: 0.36pt)
  sa(141.4, 225.1, 139.0, 226.2, head: true, pen: 0.36pt)
  sa(22.9, 210.2, 38.7, 265.5, head: true, pen: 0.36pt)
  sa(88.5, 251.6, 58.5, 266.9, head: true, pen: 0.36pt)
  sa(57.0, 247.0, 46.8, 265.8, head: true, pen: 0.36pt)
  at(174.1, 192.5, rect(width: 71.5pt, height: 65.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(247.3, 167.8, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(298.3, 167.8, rect(width: 27.2pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(310.8, 218.8, rect(width: 26.9pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(258.3, 198.3, rect(width: 52.5pt, height: 24.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(255.6, 234.7, rect(width: 55.0pt, height: 23.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(199.3, 269.6, rect(width: 54.2pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(220.5, 258.5, 223.2, 266.9, head: true, pen: 0.36pt)
  sa(265.3, 181.2, 274.9, 195.8, head: true, pen: 0.36pt)
  sa(306.7, 181.2, 295.6, 195.9, head: true, pen: 0.36pt)
  sa(284.1, 222.9, 283.7, 231.8, head: true, pen: 0.36pt)
  sa(311.0, 232.2, 309.0, 233.3, head: true, pen: 0.36pt)
  sa(260.2, 258.7, 242.1, 268.2, head: true, pen: 0.36pt)
  bl(30.5, 21.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(33.9, 22.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(39.5, 22.9, text(size: 8.2pt, "="))  // MathDesign
  bl(47.6, 21.7, text(size: 8.2pt, emph("w")))  // Utopia-Ita
  bl(31.3, 32.5, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(39.0, 32.5, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(46.9, 32.5, text(size: 9.4pt, raw("br")))  // F41
  bl(41.1, 11.2, text(size: 8.2pt, emph("head")))  // Utopia-Ita
  bl(78.0, 27.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(81.4, 28.7, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(87.0, 28.7, text(size: 8.2pt, "="))  // MathDesign
  bl(94.0, 27.4, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(123.8, 27.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(127.2, 28.3, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(132.8, 28.3, text(size: 8.2pt, "="))  // MathDesign
  bl(139.7, 27.1, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(16.2, 84.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(19.6, 85.9, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(25.2, 85.9, text(size: 8.2pt, "="))  // MathDesign
  bl(32.0, 84.6, text(size: 8.2pt, emph("z")))  // Utopia-Ita
  bl(62.9, 55.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(66.3, 56.4, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(72.0, 56.4, text(size: 8.2pt, "="))  // MathDesign
  bl(80.0, 55.2, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(85.7, 55.2, text(size: 8.2pt, "("))  // MathDesign
  bl(88.7, 55.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(92.1, 56.4, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(95.1, 55.2, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(98.8, 55.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(102.2, 56.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(105.3, 55.2, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(109.0, 55.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(112.4, 56.4, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(115.7, 55.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(62.7, 65.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(66.3, 67.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(71.9, 67.2, text(size: 8.2pt, "="))  // MathDesign
  bl(78.8, 65.9, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(85.9, 65.9, text(size: 8.2pt, "+"))  // MathDesign
  bl(92.7, 65.9, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(44.4, 60.9, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(53.1, 62.1, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(123.7, 73.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(127.3, 75.1, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(132.9, 75.1, text(size: 8.2pt, "="))  // MathDesign
  bl(139.9, 73.8, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(64.6, 88.0, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(68.2, 89.2, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(73.8, 89.2, text(size: 8.2pt, "="))  // MathDesign
  bl(81.8, 88.0, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(87.5, 88.0, text(size: 8.2pt, "("))  // MathDesign
  bl(90.3, 88.0, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(93.8, 89.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(96.9, 88.0, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(100.3, 88.0, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(103.9, 89.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(107.2, 88.0, text(size: 8.2pt, ")"))  // MathDesign
  bl(67.2, 98.8, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(75.0, 98.8, text(size: 8.2pt, "="))  // MathDesign
  bl(81.1, 98.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(85.4, 100.0, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(46.3, 93.4, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(55.0, 94.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(34.4, 125.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(37.8, 126.7, text(size: 5.8pt, "5"))  // Utopia-Reg
  bl(43.4, 126.7, text(size: 8.2pt, "="))  // MathDesign
  bl(51.4, 125.5, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(57.1, 125.5, text(size: 8.2pt, "("))  // MathDesign
  bl(60.1, 125.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(63.5, 126.7, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(66.6, 125.5, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(70.2, 125.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(73.6, 126.7, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(77.0, 125.5, text(size: 8.2pt, ")"))  // MathDesign
  bl(19.3, 126.3, text(size: 8.2pt, emph("exit")))  // Utopia-Ita
  bl(191.1, 11.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(194.5, 12.5, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(200.1, 12.5, text(size: 8.2pt, "="))  // MathDesign
  bl(208.2, 11.2, text(size: 8.2pt, emph("w")))  // Utopia-Ita
  bl(191.8, 22.0, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(199.6, 22.0, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(207.5, 22.0, text(size: 9.4pt, raw("br")))  // F41
  bl(174.2, 18.6, text(size: 8.2pt, emph("head")))  // Utopia-Ita
  bl(243.7, 17.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(247.1, 18.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(252.7, 18.2, text(size: 8.2pt, "="))  // MathDesign
  bl(259.7, 17.0, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(294.6, 16.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(298.0, 17.9, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(303.6, 17.9, text(size: 8.2pt, "="))  // MathDesign
  bl(310.4, 16.6, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(156.7, 53.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(160.1, 54.3, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(165.7, 54.3, text(size: 8.2pt, "="))  // MathDesign
  bl(172.5, 53.0, text(size: 8.2pt, emph("z")))  // Utopia-Ita
  bl(204.0, 47.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(207.4, 48.6, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(213.1, 48.6, text(size: 8.2pt, "="))  // MathDesign
  bl(219.6, 47.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(223.8, 48.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(203.8, 58.1, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(207.3, 59.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(213.0, 59.3, text(size: 8.2pt, "="))  // MathDesign
  bl(219.9, 58.1, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(227.0, 58.1, text(size: 8.2pt, "+"))  // MathDesign
  bl(233.8, 58.1, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(195.2, 35.6, text(size: 8.2pt, emph("side’")))  // Utopia-Ita
  bl(204.7, 36.9, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(306.9, 68.5, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(310.4, 69.7, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(316.1, 69.7, text(size: 8.2pt, "="))  // MathDesign
  bl(323.0, 68.5, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(253.0, 48.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(256.4, 49.6, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(262.0, 49.6, text(size: 8.2pt, "="))  // MathDesign
  bl(270.0, 48.3, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(275.7, 48.3, text(size: 8.2pt, "("))  // MathDesign
  bl(278.7, 48.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(282.1, 49.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(285.2, 48.3, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(288.9, 48.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(292.3, 49.6, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(295.6, 48.3, text(size: 8.2pt, ")"))  // MathDesign
  bl(252.7, 59.1, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(256.3, 60.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(261.9, 60.3, text(size: 8.2pt, "="))  // MathDesign
  bl(268.9, 59.1, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(276.0, 59.1, text(size: 8.2pt, "+"))  // MathDesign
  bl(282.8, 59.1, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(248.8, 35.0, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(257.5, 36.2, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(211.3, 84.2, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(214.9, 85.4, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(220.5, 85.4, text(size: 8.2pt, "="))  // MathDesign
  bl(226.8, 84.2, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(231.1, 85.4, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(213.9, 94.9, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(221.7, 94.9, text(size: 8.2pt, "="))  // MathDesign
  bl(227.8, 94.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(232.1, 96.2, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(196.0, 71.6, text(size: 8.2pt, emph("side’")))  // Utopia-Ita
  bl(205.5, 72.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(250.0, 84.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(253.5, 86.0, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(259.1, 86.0, text(size: 8.2pt, "="))  // MathDesign
  bl(267.2, 84.8, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(272.8, 84.8, text(size: 8.2pt, "("))  // MathDesign
  bl(275.6, 84.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(279.1, 86.0, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(282.2, 84.8, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(285.6, 84.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(289.2, 86.0, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(292.5, 84.8, text(size: 8.2pt, ")"))  // MathDesign
  bl(252.5, 95.5, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(260.4, 95.5, text(size: 8.2pt, "="))  // MathDesign
  bl(266.4, 95.5, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(270.7, 96.8, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(247.6, 71.4, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(256.3, 72.7, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(176.5, 125.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(179.9, 127.1, text(size: 5.8pt, "5"))  // Utopia-Reg
  bl(185.5, 127.1, text(size: 8.2pt, "="))  // MathDesign
  bl(193.5, 125.9, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(199.2, 125.9, text(size: 8.2pt, "("))  // MathDesign
  bl(202.2, 125.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(205.6, 127.1, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(208.7, 125.9, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(212.3, 125.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(215.7, 127.1, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(218.8, 125.9, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(222.5, 125.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(225.9, 127.1, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(229.2, 125.9, text(size: 8.2pt, ")"))  // MathDesign
  bl(161.8, 126.7, text(size: 8.2pt, emph("exit")))  // Utopia-Ita
  bl(29.9, 163.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(33.3, 164.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(38.9, 164.3, text(size: 8.2pt, "="))  // MathDesign
  bl(47.0, 163.0, text(size: 8.2pt, emph("w")))  // Utopia-Ita
  bl(30.7, 173.8, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(38.4, 173.8, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(46.3, 173.8, text(size: 9.4pt, raw("br")))  // F41
  bl(82.5, 168.8, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(85.9, 170.0, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(91.5, 170.0, text(size: 8.2pt, "="))  // MathDesign
  bl(98.5, 168.8, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(133.4, 168.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(136.8, 169.7, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(142.5, 169.7, text(size: 8.2pt, "="))  // MathDesign
  bl(149.3, 168.4, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(12.0, 204.8, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(15.4, 206.1, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(21.0, 206.1, text(size: 8.2pt, "="))  // MathDesign
  bl(27.8, 204.8, text(size: 8.2pt, emph("z")))  // Utopia-Ita
  bl(42.9, 200.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(46.6, 196.9, text(size: 5.8pt, "′"))  // MathDesign
  bl(46.3, 202.5, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(52.9, 200.1, text(size: 8.2pt, "="))  // MathDesign
  bl(58.4, 200.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(62.6, 201.4, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(42.6, 210.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(46.5, 207.7, text(size: 5.8pt, "′"))  // MathDesign
  bl(46.2, 213.4, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(52.8, 210.9, text(size: 8.2pt, "="))  // MathDesign
  bl(58.8, 210.9, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(65.9, 210.9, text(size: 8.2pt, "+"))  // MathDesign
  bl(72.6, 210.9, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(58.4, 186.3, text(size: 8.2pt, emph("side’")))  // Utopia-Ita
  bl(67.9, 187.5, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(145.7, 220.3, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(149.3, 221.5, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(154.9, 221.5, text(size: 8.2pt, "="))  // MathDesign
  bl(161.8, 220.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(91.8, 200.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(95.2, 201.4, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(100.8, 201.4, text(size: 8.2pt, "="))  // MathDesign
  bl(108.9, 200.1, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(114.5, 200.1, text(size: 8.2pt, "("))  // MathDesign
  bl(117.5, 200.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(120.9, 201.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(124.0, 200.1, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(127.7, 200.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(131.1, 201.4, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(134.4, 200.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(91.6, 210.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(95.1, 212.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(100.8, 212.1, text(size: 8.2pt, "="))  // MathDesign
  bl(107.7, 210.9, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(114.8, 210.9, text(size: 8.2pt, "+"))  // MathDesign
  bl(121.6, 210.9, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(52.7, 241.6, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(60.5, 241.6, text(size: 8.2pt, "="))  // MathDesign
  bl(66.6, 241.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(71.2, 238.4, text(size: 5.8pt, "′"))  // MathDesign
  bl(70.9, 244.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(39.2, 227.8, text(size: 8.2pt, emph("side’")))  // Utopia-Ita
  bl(48.7, 229.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(88.8, 236.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(92.3, 237.8, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(98.0, 237.8, text(size: 8.2pt, "="))  // MathDesign
  bl(106.0, 236.6, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(111.7, 236.6, text(size: 8.2pt, "("))  // MathDesign
  bl(114.4, 236.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(118.0, 237.8, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(121.0, 236.6, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(124.5, 236.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(128.0, 237.8, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(131.4, 236.6, text(size: 8.2pt, ")"))  // MathDesign
  bl(91.3, 247.3, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(99.2, 247.3, text(size: 8.2pt, "="))  // MathDesign
  bl(105.2, 247.3, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(109.6, 248.6, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(15.3, 277.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(18.7, 279.0, text(size: 5.8pt, "5"))  // Utopia-Reg
  bl(24.3, 279.0, text(size: 8.2pt, "="))  // MathDesign
  bl(32.3, 277.7, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(38.0, 277.7, text(size: 8.2pt, "("))  // MathDesign
  bl(41.0, 277.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(44.4, 279.0, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(47.5, 277.7, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(51.2, 277.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(54.9, 274.5, text(size: 5.8pt, "′"))  // MathDesign
  bl(54.6, 280.1, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(57.6, 277.7, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(61.3, 277.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(64.7, 279.0, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(68.0, 277.7, text(size: 8.2pt, ")"))  // MathDesign
  bl(97.4, 294.6, text(size: 8.0pt, "/"))  // MathDesign
  bl(178.5, 199.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(181.9, 200.7, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(187.5, 200.7, text(size: 8.2pt, "="))  // MathDesign
  bl(195.6, 199.5, text(size: 8.2pt, emph("w")))  // Utopia-Ita
  bl(178.5, 210.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(181.9, 211.5, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(187.5, 211.5, text(size: 8.2pt, "="))  // MathDesign
  bl(194.3, 210.2, text(size: 8.2pt, emph("z")))  // Utopia-Ita
  bl(178.5, 221.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(182.3, 217.8, text(size: 5.8pt, "′"))  // MathDesign
  bl(181.9, 223.3, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(188.5, 221.0, text(size: 8.2pt, "="))  // MathDesign
  bl(194.1, 221.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(198.2, 222.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(178.2, 231.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(182.1, 228.5, text(size: 5.8pt, "′"))  // MathDesign
  bl(181.8, 234.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(188.4, 231.8, text(size: 8.2pt, "="))  // MathDesign
  bl(194.4, 231.8, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(201.5, 231.8, text(size: 8.2pt, "+"))  // MathDesign
  bl(208.3, 231.8, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(180.8, 242.5, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(188.6, 242.5, text(size: 8.2pt, "="))  // MathDesign
  bl(194.7, 242.5, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(199.3, 239.3, text(size: 5.8pt, "′"))  // MathDesign
  bl(199.0, 245.0, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(178.5, 253.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(183.4, 254.5, text(size: 5.8pt, "04"))  // Utopia-Reg
  bl(190.6, 254.5, text(size: 8.2pt, "="))  // MathDesign
  bl(197.9, 253.3, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(206.4, 253.3, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(212.4, 253.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(215.8, 254.5, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(219.4, 254.5, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(224.0, 253.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(228.5, 250.0, text(size: 5.8pt, "′"))  // MathDesign
  bl(228.1, 255.6, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(251.7, 175.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(255.1, 177.1, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(260.8, 177.1, text(size: 8.2pt, "="))  // MathDesign
  bl(267.7, 175.9, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(302.7, 175.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(306.1, 176.8, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(311.7, 176.8, text(size: 8.2pt, "="))  // MathDesign
  bl(318.5, 175.5, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(314.9, 227.4, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(318.5, 228.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(324.1, 228.6, text(size: 8.2pt, "="))  // MathDesign
  bl(331.1, 227.4, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(262.7, 207.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(266.1, 208.5, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(271.7, 208.5, text(size: 8.2pt, "="))  // MathDesign
  bl(279.7, 207.2, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(285.4, 207.2, text(size: 8.2pt, "("))  // MathDesign
  bl(288.4, 207.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(291.8, 208.5, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(294.9, 207.2, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(298.6, 207.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(302.0, 208.5, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(305.3, 207.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(262.5, 218.0, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(266.0, 219.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(271.6, 219.2, text(size: 8.2pt, "="))  // MathDesign
  bl(278.6, 218.0, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(285.7, 218.0, text(size: 8.2pt, "+"))  // MathDesign
  bl(292.5, 218.0, text(size: 8.2pt, emph("y")))  // Utopia-Ita
  bl(258.5, 193.9, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(267.2, 195.1, text(size: 5.8pt, "0"))  // Utopia-Reg
  bl(259.8, 243.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(263.3, 244.9, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(269.0, 244.9, text(size: 8.2pt, "="))  // MathDesign
  bl(277.0, 243.7, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(282.7, 243.7, text(size: 8.2pt, "("))  // MathDesign
  bl(285.4, 243.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(289.0, 244.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(292.0, 243.7, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(295.5, 243.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(299.0, 244.9, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(302.4, 243.7, text(size: 8.2pt, ")"))  // MathDesign
  bl(262.3, 254.4, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(270.2, 254.4, text(size: 8.2pt, "="))  // MathDesign
  bl(276.2, 254.4, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(280.6, 255.7, text(size: 5.8pt, "3"))  // Utopia-Reg
  bl(257.4, 230.3, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(266.2, 231.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(203.7, 278.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(207.1, 279.8, text(size: 5.8pt, "5"))  // Utopia-Reg
  bl(212.7, 279.8, text(size: 8.2pt, "="))  // MathDesign
  bl(220.7, 278.6, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(226.4, 278.6, text(size: 8.2pt, "("))  // MathDesign
  bl(229.4, 278.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(234.3, 279.8, text(size: 5.8pt, "04"))  // Utopia-Reg
  bl(238.9, 278.6, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(242.6, 278.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(246.0, 279.8, text(size: 5.8pt, "4"))  // Utopia-Reg
  bl(249.3, 278.6, text(size: 8.2pt, ")"))  // MathDesign
  bl(65.4, 141.9, text(size: 8pt, [(a) 近似菱形 DAG]))
  bl(226.9, 141.9, text(size: 8pt, [(b) 路径复制之后]))
  bl(82.9, 294.6, text(size: 8pt, [(c) 重命名／复制折叠之后]))
  bl(253.1, 294.6, text(size: 8pt, [(d) ϕ 归约之后]))
})

#let fig-20-7 = fig(340.0, 118.0, {
  at(75.4, 4.2, rect(width: 28.1pt, height: 13.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(54.2, 40.6, rect(width: 5.5pt, height: 5.5pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(11.0, 69.2, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(64.0, 69.0, rect(width: 50.9pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(32.7, 101.4, rect(width: 48.6pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(82.6, 17.7, 62.7, 37.6, head: true, pen: 1.08pt)
  sa(53.7, 46.6, 32.8, 67.5, head: true, pen: 0.36pt)
  sa(60.2, 46.6, 79.6, 66.0, head: true, pen: 1.08pt)
  sa(58.2, 49.2, 62.4, 49.2, head: false, pen: 0.35pt)
  sa(89.4, 17.7, 89.4, 65.0, head: true, pen: 1.08pt)
  sa(81.5, 27.6, 86.1, 27.6, head: false, pen: 0.35pt)
  sa(31.3, 82.6, 48.4, 99.7, head: true, pen: 0.36pt)
  sa(82.0, 83.2, 65.5, 99.7, head: true, pen: 0.36pt)
  at(200.9, 4.3, rect(width: 22.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(176.7, 40.6, rect(width: 5.5pt, height: 5.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(197.1, 48.8, rect(width: 5.5pt, height: 5.5pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(133.4, 69.2, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(186.4, 69.0, rect(width: 50.9pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(155.1, 101.4, rect(width: 48.6pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(205.1, 17.7, 183.9, 38.9, head: true, pen: 0.36pt)
  sa(209.9, 17.7, 201.8, 45.0, head: true, pen: 1.08pt)
  sa(195.5, 37.8, 199.8, 37.8, head: false, pen: 0.35pt)
  sa(176.5, 46.3, 155.3, 67.5, head: true, pen: 0.36pt)
  sa(201.5, 54.9, 206.7, 65.3, head: true, pen: 1.08pt)
  sa(211.9, 17.7, 211.9, 65.0, head: true, pen: 1.08pt)
  sa(215.2, 27.5, 219.8, 27.5, head: false, pen: 0.35pt)
  sa(153.7, 82.6, 170.9, 99.7, head: true, pen: 0.36pt)
  sa(204.5, 83.2, 188.0, 99.7, head: true, pen: 0.36pt)
  at(260.2, 4.3, rect(width: 46.3pt, height: 21.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(244.3, 69.2, rect(width: 27.0pt, height: 13.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(276.9, 69.2, rect(width: 53.8pt, height: 13.3pt, fill: none, stroke: (paint: luma(0%), thickness: 1.08pt), radius: 3pt))
  at(266.0, 101.4, rect(width: 48.6pt, height: 13.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(278.8, 25.8, 261.5, 67.0, head: true, pen: 0.36pt)
  sa(287.0, 25.8, 300.2, 65.4, head: true, pen: 1.08pt)
  sa(264.6, 82.6, 281.7, 99.7, head: true, pen: 0.36pt)
  sa(300.8, 83.0, 294.0, 99.3, head: true, pen: 0.36pt)
  bl(80.6, 12.8, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(87.4, 12.8, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(94.9, 12.8, text(size: 9.4pt, raw("br")))  // F41
  bl(63.0, 13.9, text(size: 8.2pt, emph("head")))  // Utopia-Ita
  bl(43.4, 37.1, text(size: 8.2pt, emph("side")))  // Utopia-Ita
  bl(15.4, 77.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(18.8, 78.5, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(24.4, 78.5, text(size: 8.2pt, "="))  // MathDesign
  bl(31.4, 77.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(22.7, 64.8, text(size: 8.2pt, emph("B")))  // Utopia-Ita
  bl(26.9, 66.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(68.4, 77.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(71.8, 79.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(77.4, 79.2, text(size: 8.2pt, "="))  // MathDesign
  bl(85.4, 77.9, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(91.1, 77.9, text(size: 8.2pt, "("))  // MathDesign
  bl(93.9, 77.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(97.4, 79.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(100.5, 77.9, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(103.9, 77.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(107.5, 79.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(110.8, 77.9, text(size: 8.2pt, ")"))  // MathDesign
  bl(53.3, 78.7, text(size: 8.2pt, emph("exit")))  // Utopia-Ita
  bl(37.1, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(44.6, 110.4, text(size: 8.2pt, "="))  // MathDesign
  bl(51.6, 110.4, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(57.3, 110.4, text(size: 8.2pt, "("))  // MathDesign
  bl(60.3, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(63.7, 111.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(66.8, 110.4, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(70.4, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(73.8, 111.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(77.2, 110.4, text(size: 8.2pt, ")"))  // MathDesign
  bl(71.0, 24.2, text(size: 6.6pt, emph("p")))  // Utopia-Ita
  bl(42.6, 53.2, text(size: 6.6pt, emph("q")))  // Utopia-Ita
  bl(59.9, 53.9, text(size: 6.6pt, emph("q")))  // Utopia-Ita
  bl(83.4, 32.1, text(size: 6.6pt, emph("p")))  // Utopia-Ita
  bl(208.6, 13.7, text(size: 9.4pt, raw("br")))  // F41
  bl(137.8, 77.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(141.2, 78.5, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(146.9, 78.5, text(size: 8.2pt, "="))  // MathDesign
  bl(153.8, 77.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(190.8, 77.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(194.2, 79.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(199.9, 79.2, text(size: 8.2pt, "="))  // MathDesign
  bl(207.9, 77.9, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(213.6, 77.9, text(size: 8.2pt, "("))  // MathDesign
  bl(216.3, 77.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(219.9, 79.2, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(222.9, 77.9, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(226.4, 77.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(229.9, 79.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(233.2, 77.9, text(size: 8.2pt, ")"))  // MathDesign
  bl(159.5, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(167.0, 110.4, text(size: 8.2pt, "="))  // MathDesign
  bl(174.1, 110.4, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(179.7, 110.4, text(size: 8.2pt, "("))  // MathDesign
  bl(182.7, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(186.1, 111.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(189.2, 110.4, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(192.9, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(196.3, 111.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(199.6, 110.4, text(size: 8.2pt, ")"))  // MathDesign
  bl(183.3, 24.5, text(size: 6.6pt, emph("p")))  // Utopia-Ita
  bl(188.3, 24.5, text(size: 6.6pt, "∧"))  // MathDesign
  bl(193.9, 24.5, text(size: 6.6pt, emph("q")))  // Utopia-Ita
  bl(186.6, 42.5, text(size: 6.6pt, emph("p")))  // Utopia-Ita
  bl(191.6, 42.5, text(size: 6.6pt, "∧"))  // MathDesign
  bl(197.2, 42.5, text(size: 6.6pt, emph("q")))  // Utopia-Ita
  bl(217.1, 32.1, text(size: 6.6pt, emph("p")))  // Utopia-Ita
  bl(264.5, 12.0, text(size: 8.2pt, emph("s")))  // Utopia-Ita
  bl(271.9, 12.0, text(size: 8.2pt, "="))  // MathDesign
  bl(278.2, 12.0, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(285.1, 12.0, text(size: 8.2pt, "∧"))  // MathDesign
  bl(292.2, 12.0, text(size: 8.2pt, emph("q")))  // Utopia-Ita
  bl(264.5, 22.7, text(size: 8.2pt, emph("s")))  // Utopia-Ita
  bl(271.6, 22.7, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(279.5, 22.7, text(size: 9.4pt, raw("br")))  // F41
  bl(248.7, 77.3, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(252.1, 78.5, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(257.7, 78.5, text(size: 8.2pt, "="))  // MathDesign
  bl(264.7, 77.3, text(size: 8.2pt, emph("x")))  // Utopia-Ita
  bl(281.3, 77.7, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(284.7, 79.0, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(290.3, 79.0, text(size: 8.2pt, "="))  // MathDesign
  bl(297.6, 77.7, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(305.2, 77.7, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(309.2, 77.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(313.6, 79.0, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(317.3, 79.0, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(321.6, 77.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(325.9, 79.0, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(270.4, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(277.9, 110.4, text(size: 8.2pt, "="))  // MathDesign
  bl(284.9, 110.4, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(290.6, 110.4, text(size: 8.2pt, "("))  // MathDesign
  bl(293.6, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(297.0, 111.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(300.1, 110.4, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(303.8, 110.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(307.2, 111.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(310.5, 110.4, text(size: 8.2pt, ")"))  // MathDesign
  bl(269.2, 38.2, text(size: 6.6pt, emph("s")))  // Utopia-Ita
  bl(285.9, 38.6, text(size: 6.6pt, "¯"))  // Utopia-Reg
  bl(285.1, 38.7, text(size: 6.6pt, emph("s")))  // Utopia-Ita
})

#let fig-20-8 = fig(340.0, 107.0, {
  at(38.9, 6.8, rect(width: 28.1pt, height: 13.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(7.6, 25.4, rect(width: 43.8pt, height: 22.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(55.8, 25.4, rect(width: 41.2pt, height: 22.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(27.2, 55.7, rect(width: 51.4pt, height: 34.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(46.1, 20.2, 42.6, 23.7, head: true, pen: 0.36pt)
  sa(59.7, 20.2, 63.2, 23.7, head: true, pen: 0.36pt)
  sa(37.0, 48.5, 40.4, 53.7, head: true, pen: 0.36pt)
  sa(68.8, 48.5, 65.5, 53.7, head: true, pen: 0.36pt)
  at(99.1, 13.8, rect(width: 56.5pt, height: 76.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(214.8, 5.0, rect(width: 28.1pt, height: 13.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(179.9, 27.2, rect(width: 43.8pt, height: 22.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(235.3, 27.2, rect(width: 41.2pt, height: 22.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  at(203.2, 66.5, rect(width: 51.4pt, height: 24.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  sa(222.1, 18.4, 215.0, 25.5, head: true, pen: 0.36pt)
  sa(235.7, 18.4, 242.8, 25.5, head: true, pen: 0.36pt)
  sa(209.7, 50.3, 219.4, 64.5, head: true, pen: 0.36pt)
  sa(248.0, 50.3, 238.4, 64.5, head: true, pen: 0.36pt)
  at(280.0, 21.0, rect(width: 54.0pt, height: 65.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.36pt), radius: 3pt))
  bl(44.1, 15.3, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(50.9, 15.3, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(58.4, 15.3, text(size: 9.4pt, raw("br")))  // F41
  bl(11.7, 33.2, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(15.3, 34.5, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(20.9, 34.5, text(size: 8.2pt, "="))  // MathDesign
  bl(30.0, 33.2, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(12.0, 44.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(15.4, 45.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(21.0, 45.3, text(size: 8.2pt, "="))  // MathDesign
  bl(28.4, 44.0, text(size: 9.4pt, raw("f")))  // F41
  bl(33.0, 44.0, text(size: 8.2pt, "("))  // MathDesign
  bl(35.7, 44.0, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(39.3, 45.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(42.6, 44.0, text(size: 8.2pt, ")"))  // MathDesign
  bl(59.9, 33.2, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(63.5, 34.5, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(69.1, 34.5, text(size: 8.2pt, "="))  // MathDesign
  bl(78.2, 33.2, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(60.2, 44.0, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(63.6, 45.3, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(69.2, 45.3, text(size: 8.2pt, "="))  // MathDesign
  bl(76.5, 44.0, text(size: 9.4pt, raw("f")))  // F41
  bl(81.1, 44.0, text(size: 8.2pt, "("))  // MathDesign
  bl(83.9, 44.0, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(87.4, 45.3, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(90.8, 44.0, text(size: 8.2pt, ")"))  // MathDesign
  bl(31.4, 64.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(39.0, 64.6, text(size: 8.2pt, "="))  // MathDesign
  bl(46.0, 64.6, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(51.7, 64.6, text(size: 8.2pt, "("))  // MathDesign
  bl(54.4, 64.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(58.0, 65.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(61.1, 64.6, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(64.5, 64.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(68.0, 65.9, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(71.4, 64.6, text(size: 8.2pt, ")"))  // MathDesign
  bl(31.6, 75.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(39.1, 75.4, text(size: 8.2pt, "="))  // MathDesign
  bl(46.2, 75.4, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(51.8, 75.4, text(size: 8.2pt, "("))  // MathDesign
  bl(54.8, 75.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(58.2, 76.6, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(61.3, 75.4, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(65.0, 75.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(68.4, 76.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(71.7, 75.4, text(size: 8.2pt, ")"))  // MathDesign
  bl(33.9, 86.2, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(41.8, 86.2, text(size: 8.2pt, "="))  // MathDesign
  bl(48.9, 86.2, text(size: 9.4pt, raw("f")))  // F41
  bl(53.5, 86.2, text(size: 8.2pt, "("))  // MathDesign
  bl(56.5, 86.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(60.7, 86.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(103.3, 21.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(106.9, 22.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(112.5, 22.9, text(size: 8.2pt, "="))  // MathDesign
  bl(121.6, 21.7, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(103.5, 32.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(106.9, 33.7, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(112.6, 33.7, text(size: 8.2pt, "="))  // MathDesign
  bl(119.9, 32.4, text(size: 9.4pt, raw("f")))  // F41
  bl(124.5, 32.4, text(size: 8.2pt, "("))  // MathDesign
  bl(127.3, 32.4, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(130.8, 33.7, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(134.1, 32.4, text(size: 8.2pt, ")"))  // MathDesign
  bl(103.3, 43.2, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(106.9, 44.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(112.5, 44.4, text(size: 8.2pt, "="))  // MathDesign
  bl(121.6, 43.2, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(103.5, 53.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(106.9, 55.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(112.6, 55.2, text(size: 8.2pt, "="))  // MathDesign
  bl(119.9, 53.9, text(size: 9.4pt, raw("f")))  // F41
  bl(124.5, 53.9, text(size: 8.2pt, "("))  // MathDesign
  bl(127.3, 53.9, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(130.8, 55.2, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(134.1, 53.9, text(size: 8.2pt, ")"))  // MathDesign
  bl(103.3, 64.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(110.9, 64.7, text(size: 8.2pt, "="))  // MathDesign
  bl(117.2, 64.7, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(125.7, 64.7, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(131.5, 64.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(135.0, 65.9, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(138.7, 65.9, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(142.9, 64.7, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(147.3, 65.9, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(103.5, 75.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(111.1, 75.5, text(size: 8.2pt, "="))  // MathDesign
  bl(117.4, 75.5, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(125.9, 75.5, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(131.9, 75.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(135.3, 76.7, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(138.9, 76.7, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(143.4, 75.5, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(147.6, 76.7, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(105.9, 86.2, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(113.7, 86.2, text(size: 8.2pt, "="))  // MathDesign
  bl(120.8, 86.2, text(size: 9.4pt, raw("f")))  // F41
  bl(125.4, 86.2, text(size: 8.2pt, "("))  // MathDesign
  bl(128.4, 86.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(132.6, 86.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(220.0, 13.5, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(226.9, 13.5, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(234.3, 13.5, text(size: 9.4pt, raw("br")))  // F41
  bl(184.1, 35.1, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(187.7, 36.3, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(193.3, 36.3, text(size: 8.2pt, "="))  // MathDesign
  bl(202.4, 35.1, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(184.4, 45.8, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(187.8, 47.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(193.4, 47.1, text(size: 8.2pt, "="))  // MathDesign
  bl(200.7, 45.8, text(size: 9.4pt, raw("f")))  // F41
  bl(205.3, 45.8, text(size: 8.2pt, "("))  // MathDesign
  bl(208.1, 45.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(211.6, 47.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(214.9, 45.8, text(size: 8.2pt, ")"))  // MathDesign
  bl(239.5, 35.1, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(243.1, 36.3, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(248.7, 36.3, text(size: 8.2pt, "="))  // MathDesign
  bl(257.8, 35.1, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(239.8, 45.8, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(243.1, 47.1, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(248.8, 47.1, text(size: 8.2pt, "="))  // MathDesign
  bl(256.1, 45.8, text(size: 9.4pt, raw("f")))  // F41
  bl(260.7, 45.8, text(size: 8.2pt, "("))  // MathDesign
  bl(263.5, 45.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(267.0, 47.1, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(270.3, 45.8, text(size: 8.2pt, ")"))  // MathDesign
  bl(207.6, 75.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(215.1, 75.4, text(size: 8.2pt, "="))  // MathDesign
  bl(222.1, 75.4, text(size: 8.2pt, "ϕ"))  // MathDesign
  bl(227.8, 75.4, text(size: 8.2pt, "("))  // MathDesign
  bl(230.8, 75.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(234.2, 76.7, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(237.3, 75.4, text(size: 8.2pt, ","))  // Utopia-Reg
  bl(240.9, 75.4, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(244.3, 76.7, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(247.7, 75.4, text(size: 8.2pt, ")"))  // MathDesign
  bl(209.9, 86.2, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(217.7, 86.2, text(size: 8.2pt, "="))  // MathDesign
  bl(224.8, 86.2, text(size: 9.4pt, raw("f")))  // F41
  bl(229.4, 86.2, text(size: 8.2pt, "("))  // MathDesign
  bl(232.4, 86.2, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(236.7, 86.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(284.1, 28.8, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(287.7, 30.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(293.3, 30.1, text(size: 8.2pt, "="))  // MathDesign
  bl(302.4, 28.8, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(284.4, 39.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(287.8, 40.8, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(293.4, 40.8, text(size: 8.2pt, "="))  // MathDesign
  bl(300.8, 39.6, text(size: 9.4pt, raw("f")))  // F41
  bl(305.3, 39.6, text(size: 8.2pt, "("))  // MathDesign
  bl(308.1, 39.6, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(311.7, 40.8, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(315.0, 39.6, text(size: 8.2pt, ")"))  // MathDesign
  bl(284.1, 50.4, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(287.7, 51.6, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(293.3, 51.6, text(size: 8.2pt, "="))  // MathDesign
  bl(302.4, 50.4, text(size: 8.2pt, "..."))  // Utopia-Reg
  bl(284.4, 61.1, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(287.8, 62.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(293.4, 62.4, text(size: 8.2pt, "="))  // MathDesign
  bl(300.8, 61.1, text(size: 9.4pt, raw("f")))  // F41
  bl(305.3, 61.1, text(size: 8.2pt, "("))  // MathDesign
  bl(308.1, 61.1, text(size: 8.2pt, emph("t")))  // Utopia-Ita
  bl(311.7, 62.4, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(315.0, 61.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(284.4, 71.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(291.9, 71.9, text(size: 8.2pt, "="))  // MathDesign
  bl(298.2, 71.9, text(size: 8.2pt, emph("p")))  // Utopia-Ita
  bl(306.7, 71.9, text(size: 8.2pt, "?"))  // Utopia-Reg
  bl(312.7, 71.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(316.1, 73.1, text(size: 5.8pt, "1"))  // Utopia-Reg
  bl(319.8, 73.1, text(size: 8.2pt, ":"))  // Utopia-Reg
  bl(324.3, 71.9, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(328.5, 73.1, text(size: 5.8pt, "2"))  // Utopia-Reg
  bl(286.7, 82.6, text(size: 8.2pt, $dots.c$))  // MathDesign
  bl(294.5, 82.6, text(size: 8.2pt, "="))  // MathDesign
  bl(301.7, 82.6, text(size: 9.4pt, raw("f")))  // F41
  bl(306.2, 82.6, text(size: 8.2pt, "("))  // MathDesign
  bl(309.3, 82.6, text(size: 8.2pt, emph("r")))  // Utopia-Ita
  bl(313.5, 82.6, text(size: 8.2pt, ")"))  // MathDesign
  bl(60.5, 102.1, text(size: 8pt, [(a) 在最小 SSA 上进行 if 转换]))
  bl(237.0, 102.1, text(size: 8pt, [(b) 在剪枝 SSA 上进行 if 转换]))
})

#let fig-20-9 = fig(340.0, 59.0, {
  sa(20.7, 25.9, 26.4, 25.9, head: false, pen: 0.42pt)
  sa(66.9, 35.8, 72.6, 35.8, head: false, pen: 0.42pt)
  sa(147.0, 35.8, 152.7, 35.8, head: false, pen: 0.42pt)
  sa(180.9, 25.9, 186.5, 25.9, head: false, pen: 0.42pt)
  sa(227.8, 35.8, 233.5, 35.8, head: false, pen: 0.42pt)
  sa(269.4, 25.9, 275.1, 25.9, head: false, pen: 0.42pt)
  bl(23.1, 11.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(32.7, 11.4, text(size: 8.0pt, "= ("))  // MathDesign
  bl(39.7, 11.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(47.2, 11.4, text(size: 8.0pt, "<"))  // MathDesign
  bl(46.7, 11.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(51.5, 11.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(57.1, 11.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(23.1, 21.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(29.8, 21.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(34.5, 21.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(39.3, 23.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(44.6, 23.0, text(size: 8.0pt, "="))  // MathDesign
  bl(51.3, 21.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(58.2, 21.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(65.0, 21.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(23.1, 31.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(29.8, 31.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(34.5, 31.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(39.3, 33.0, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(44.6, 33.0, text(size: 8.0pt, "="))  // MathDesign
  bl(51.0, 31.4, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(23.2, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(30.6, 41.3, text(size: 7.9pt, "="))  // MathDesign
  bl(37.4, 41.3, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(42.8, 41.3, text(size: 7.9pt, "("))  // MathDesign
  bl(46.3, 41.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(52.7, 41.3, text(size: 7.9pt, "?"))  // Utopia-Reg
  bl(57.2, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(61.9, 42.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(65.0, 41.3, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(69.3, 41.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(75.7, 41.3, text(size: 7.9pt, "?"))  // Utopia-Reg
  bl(80.2, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(84.9, 42.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(88.1, 41.3, text(size: 7.9pt, ")"))  // MathDesign
  bl(103.1, 11.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(112.7, 11.4, text(size: 8.0pt, "= ("))  // MathDesign
  bl(119.7, 11.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(127.2, 11.4, text(size: 8.0pt, "<"))  // MathDesign
  bl(126.8, 11.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(131.6, 11.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(136.6, 11.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(103.2, 21.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(107.0, 23.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(112.2, 23.0, text(size: 8.0pt, "="))  // MathDesign
  bl(119.0, 21.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(125.9, 21.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(132.7, 21.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(103.2, 31.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(107.0, 33.0, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(112.2, 33.0, text(size: 8.0pt, "="))  // MathDesign
  bl(118.6, 31.4, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(103.2, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(110.7, 41.3, text(size: 7.9pt, "="))  // MathDesign
  bl(117.5, 41.3, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(122.8, 41.3, text(size: 7.9pt, "("))  // MathDesign
  bl(126.3, 41.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(132.8, 41.3, text(size: 7.9pt, "?"))  // Utopia-Reg
  bl(137.3, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(142.0, 42.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(145.0, 41.3, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(149.3, 41.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(155.7, 41.3, text(size: 7.9pt, "?"))  // Utopia-Reg
  bl(160.3, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(165.0, 42.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(168.1, 41.3, text(size: 7.9pt, ")"))  // MathDesign
  bl(183.2, 11.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(192.8, 11.4, text(size: 8.0pt, "= ("))  // MathDesign
  bl(199.8, 11.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(207.3, 11.4, text(size: 8.0pt, "<"))  // MathDesign
  bl(206.9, 11.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(211.6, 11.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(217.3, 11.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(183.3, 21.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(187.0, 23.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(192.3, 23.0, text(size: 8.0pt, "="))  // MathDesign
  bl(199.1, 21.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(206.0, 21.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(212.8, 21.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(183.2, 31.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(189.9, 31.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(194.6, 31.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(199.4, 33.0, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(204.7, 33.0, text(size: 8.0pt, "="))  // MathDesign
  bl(211.1, 31.4, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(183.3, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(190.8, 41.3, text(size: 8.0pt, "="))  // MathDesign
  bl(197.7, 41.3, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(203.0, 41.3, text(size: 8.0pt, "("))  // MathDesign
  bl(206.6, 41.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(213.3, 41.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(218.0, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(222.8, 42.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(225.8, 41.3, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(230.1, 41.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(236.8, 41.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(241.5, 41.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(246.3, 42.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(249.5, 41.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(271.8, 11.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(281.4, 11.4, text(size: 8.0pt, "= ("))  // MathDesign
  bl(288.3, 11.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(295.9, 11.4, text(size: 8.0pt, "<"))  // MathDesign
  bl(295.4, 11.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(300.2, 11.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(305.2, 11.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(271.9, 21.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(279.3, 21.4, text(size: 8.0pt, "="))  // MathDesign
  bl(285.1, 21.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(292.0, 21.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(298.8, 21.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(271.8, 31.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(278.5, 31.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(283.2, 31.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(291.7, 31.4, text(size: 8.0pt, "="))  // MathDesign
  bl(297.1, 31.4, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(39.2, 54.2, text(size: 8pt, [(a) 谓词化代码]))
  bl(126.7, 54.2, text(size: 8pt, [(b) 完全推测]))
  bl(207.8, 54.2, text(size: 8pt, [(c) 部分推测]))
  bl(294.0, 52.3, text(size: 8pt, [(d) 合并之后]))
})

#let fig-20-10 = fig(340.0, 148.0, {
  sa(16.0, 64.7, 21.7, 64.7, head: false, pen: 0.42pt)
  sa(50.5, 74.7, 56.2, 74.7, head: false, pen: 0.42pt)
  sa(121.0, 64.8, 126.7, 64.8, head: false, pen: 0.42pt)
  sa(155.5, 74.8, 161.2, 74.8, head: false, pen: 0.42pt)
  sa(121.0, 104.5, 126.5, 104.5, head: false, pen: 0.42pt)
  sa(168.3, 124.4, 173.8, 124.4, head: false, pen: 0.42pt)
  sa(275.5, 44.9, 281.2, 44.9, head: false, pen: 0.42pt)
  sa(249.6, 104.5, 255.1, 104.5, head: false, pen: 0.42pt)
  sa(296.9, 124.4, 302.4, 124.4, head: false, pen: 0.42pt)
  bl(12.5, 20.4, text(size: 8.5pt, raw("if")))  // LMMono9-Re
  bl(22.6, 20.4, text(size: 8.0pt, "("))  // MathDesign
  bl(26.0, 20.4, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(30.5, 20.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(16.9, 30.4, text(size: 8.5pt, raw("then")))  // LMMono9-Re
  bl(18.4, 40.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(28.0, 40.3, text(size: 8.0pt, "= ("))  // MathDesign
  bl(34.9, 40.3, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(42.5, 40.3, text(size: 8.0pt, "<"))  // MathDesign
  bl(42.0, 40.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(46.8, 40.3, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(51.8, 40.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(18.5, 60.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(22.2, 61.8, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(27.5, 61.8, text(size: 8.0pt, "="))  // MathDesign
  bl(34.2, 60.2, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(41.1, 60.2, text(size: 8.0pt, "+"))  // MathDesign
  bl(47.9, 60.2, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(18.4, 70.2, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(25.1, 70.2, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(29.8, 70.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(34.6, 71.8, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(39.9, 71.8, text(size: 8.0pt, "="))  // MathDesign
  bl(46.2, 70.2, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(18.5, 80.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(25.9, 80.2, text(size: 8.0pt, "="))  // MathDesign
  bl(32.8, 80.2, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(38.2, 80.2, text(size: 8.0pt, "("))  // MathDesign
  bl(41.8, 80.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(45.6, 81.8, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(48.6, 80.2, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(52.9, 80.2, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(59.6, 80.2, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(64.3, 80.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(69.1, 81.8, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(72.3, 80.2, text(size: 8.0pt, ")"))  // MathDesign
  bl(18.4, 90.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(22.6, 91.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(27.8, 91.7, text(size: 8.0pt, "="))  // MathDesign
  bl(34.6, 90.1, text(size: 8.5pt, raw("f")))  // LMMono9-Re
  bl(38.8, 90.1, text(size: 8.0pt, "("))  // MathDesign
  bl(42.4, 90.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(46.8, 90.1, text(size: 8.0pt, ")"))  // MathDesign
  bl(16.9, 100.1, text(size: 8.5pt, raw("else")))  // LMMono9-Re
  bl(18.4, 110.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(22.6, 111.7, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(27.8, 111.7, text(size: 8.0pt, "="))  // MathDesign
  bl(34.5, 110.1, text(size: 8.0pt, "3"))  // Utopia-Reg
  bl(14.7, 120.0, text(size: 8.5pt, raw("end")))  // LMMono9-Re
  bl(10.4, 130.0, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(18.2, 130.0, text(size: 8.0pt, "="))  // MathDesign
  bl(24.8, 130.0, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(30.2, 130.0, text(size: 8.0pt, "("))  // MathDesign
  bl(33.7, 130.0, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(37.9, 131.6, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(41.0, 130.0, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(45.2, 130.0, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(49.5, 131.6, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(52.6, 130.0, text(size: 8.0pt, ")"))  // MathDesign
  bl(123.3, 40.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(132.9, 40.5, text(size: 8.0pt, "= ("))  // MathDesign
  bl(139.9, 40.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(147.4, 40.5, text(size: 8.0pt, "<"))  // MathDesign
  bl(147.0, 40.5, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(151.8, 40.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(156.8, 40.5, text(size: 8.0pt, ")"))  // MathDesign
  bl(123.4, 60.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(127.2, 62.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(132.4, 62.0, text(size: 8.0pt, "="))  // MathDesign
  bl(139.2, 60.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(146.1, 60.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(152.9, 60.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(123.3, 70.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(130.0, 70.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(134.7, 70.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(139.6, 71.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(144.8, 71.9, text(size: 8.0pt, "="))  // MathDesign
  bl(151.2, 70.3, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(123.4, 80.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(130.9, 80.3, text(size: 8.0pt, "="))  // MathDesign
  bl(137.8, 80.3, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(143.1, 80.3, text(size: 8.0pt, "("))  // MathDesign
  bl(146.8, 80.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(150.5, 81.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(153.6, 80.3, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(157.9, 80.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(164.5, 80.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(169.2, 80.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(174.1, 81.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(177.3, 80.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(123.3, 90.3, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(127.5, 91.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(132.8, 91.9, text(size: 8.0pt, "="))  // MathDesign
  bl(139.6, 90.3, text(size: 8.5pt, raw("f")))  // LMMono9-Re
  bl(143.7, 90.3, text(size: 8.0pt, "("))  // MathDesign
  bl(147.4, 90.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(151.8, 90.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(123.2, 110.2, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(129.8, 110.2, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(134.6, 110.2, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(139.7, 111.8, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(145.0, 111.8, text(size: 8.0pt, "="))  // MathDesign
  bl(151.6, 110.2, text(size: 8.0pt, "3"))  // Utopia-Reg
  bl(123.3, 130.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(131.1, 130.1, text(size: 8.0pt, "="))  // MathDesign
  bl(138.1, 130.1, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(143.4, 130.1, text(size: 8.0pt, "("))  // MathDesign
  bl(146.8, 130.1, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(153.5, 130.1, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(158.2, 130.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(163.3, 131.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(166.4, 130.1, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(170.6, 130.1, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(177.2, 130.1, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(182.0, 130.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(187.1, 131.7, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(190.3, 130.1, text(size: 8.0pt, ")"))  // MathDesign
  bl(251.9, 40.5, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(261.5, 40.5, text(size: 8.0pt, "= ("))  // MathDesign
  bl(268.5, 40.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(276.0, 40.5, text(size: 8.0pt, "<"))  // MathDesign
  bl(275.6, 40.5, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(280.4, 40.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(286.0, 40.5, text(size: 8.0pt, ")"))  // MathDesign
  bl(251.3, 50.4, text(size: 8.0pt, emph("s")))  // Utopia-Ita
  bl(258.2, 50.4, text(size: 8.0pt, "="))  // MathDesign
  bl(264.0, 50.4, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(270.7, 50.4, text(size: 8.0pt, "∧"))  // MathDesign
  bl(277.9, 50.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(251.8, 60.4, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(258.4, 60.4, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(263.1, 60.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(268.0, 62.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(273.2, 62.0, text(size: 8.0pt, "="))  // MathDesign
  bl(280.0, 60.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(286.9, 60.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(293.7, 60.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(251.3, 70.3, text(size: 8.0pt, emph("s")))  // Utopia-Ita
  bl(257.3, 70.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(262.0, 70.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(266.8, 71.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(272.1, 71.9, text(size: 8.0pt, "="))  // MathDesign
  bl(278.5, 70.3, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(252.0, 80.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(259.5, 80.3, text(size: 8.0pt, "="))  // MathDesign
  bl(266.4, 80.3, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(271.7, 80.3, text(size: 8.0pt, "("))  // MathDesign
  bl(275.2, 80.3, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(281.8, 80.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(286.5, 80.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(291.3, 81.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(294.4, 80.3, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(298.1, 80.3, text(size: 8.0pt, emph("s")))  // Utopia-Ita
  bl(304.0, 80.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(308.7, 80.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(313.5, 81.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(316.7, 80.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(251.8, 90.3, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(258.4, 90.3, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(263.2, 90.3, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(268.3, 91.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(273.6, 91.9, text(size: 8.0pt, "="))  // MathDesign
  bl(280.4, 90.3, text(size: 8.5pt, raw("f")))  // LMMono9-Re
  bl(284.5, 90.3, text(size: 8.0pt, "("))  // MathDesign
  bl(288.2, 90.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(292.6, 90.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(251.8, 110.2, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(258.4, 110.2, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(263.2, 110.2, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(268.3, 111.8, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(273.6, 111.8, text(size: 8.0pt, "="))  // MathDesign
  bl(280.2, 110.2, text(size: 8.0pt, "3"))  // Utopia-Reg
  bl(251.9, 130.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(259.7, 130.1, text(size: 8.0pt, "="))  // MathDesign
  bl(266.7, 130.1, text(size: 8.0pt, "ψ"))  // MathDesign
  bl(272.0, 130.1, text(size: 8.0pt, "("))  // MathDesign
  bl(275.4, 130.1, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(282.0, 130.1, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(286.8, 130.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(291.9, 131.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(295.0, 130.1, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(299.1, 130.1, text(size: 8.0pt, emph("q")))  // Utopia-Ita
  bl(305.8, 130.1, text(size: 8.0pt, "?"))  // Utopia-Reg
  bl(310.6, 130.1, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(315.7, 131.7, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(318.9, 130.1, text(size: 8.0pt, ")"))  // MathDesign
  bl(33.2, 141.1, text(size: 8pt, [(a) 嵌套的 if]))
  bl(148.1, 143.0, text(size: 8pt, [(b) 推测 then 分支]))
  bl(266.6, 143.0, text(size: 8pt, [(c) 把两个分支都谓词化]))
})

#let fig-20-11 = fig(340.0, 191.0, {
  at(50.9, 25.8, rect(width: 78.6pt, height: 148.6pt, fill: luma(90%), stroke: none))
  at(169.4, 111.8, rect(width: 37.9pt, height: 64.0pt, fill: luma(90%), stroke: none))
  at(257.7, 104.4, rect(width: 55.8pt, height: 71.6pt, fill: luma(90%), stroke: none))
  at(55.0, 4.8, rect(width: 16.1pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(54.9, 28.6, rect(width: 16.2pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(71.8, 45.4, rect(width: 16.1pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(28.3, 45.3, rect(width: 16.1pt, height: 8.9pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(54.9, 62.2, rect(width: 16.3pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(28.2, 79.0, rect(width: 16.3pt, height: 8.9pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(71.6, 79.0, rect(width: 16.6pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(88.6, 95.9, rect(width: 16.2pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(70.1, 112.8, rect(width: 19.6pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(105.5, 112.7, rect(width: 16.2pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(86.9, 129.5, rect(width: 19.6pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(53.2, 129.6, rect(width: 19.7pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(107.4, 129.5, rect(width: 19.7pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(103.7, 146.4, rect(width: 19.6pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(86.8, 163.2, rect(width: 19.7pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(63.0, 13.7, 63.0, 25.9, head: true, pen: 0.28pt)
  sa(55.2, 37.9, 45.4, 44.1, head: true, pen: 0.28pt)
  sa(68.0, 37.9, 73.9, 43.8, head: true, pen: 0.28pt)
  sa(43.6, 54.4, 53.3, 60.5, head: true, pen: 0.28pt)
  sa(75.3, 54.3, 69.5, 60.1, head: true, pen: 0.28pt)
  sa(55.1, 71.6, 45.4, 77.8, head: true, pen: 0.28pt)
  sa(68.1, 71.6, 73.4, 77.0, head: true, pen: 0.28pt)
  sa(84.9, 88.5, 90.2, 93.8, head: true, pen: 0.28pt)
  cubic-arrow((75.7, 88.5), (73.9, 90.6), (79.9, 109.4), (79.9, 109.8), pen: 0.28pt, head: true)
  sa(91.7, 105.3, 86.3, 110.7, head: true, pen: 0.28pt)
  sa(101.7, 105.3, 107.0, 110.6, head: true, pen: 0.28pt)
  sa(114.7, 122.2, 115.8, 127.3, head: true, pen: 0.28pt)
  sa(74.9, 122.1, 69.1, 128.0, head: true, pen: 0.28pt)
  sa(84.8, 122.1, 90.2, 127.5, head: true, pen: 0.28pt)
  sa(101.7, 139.0, 107.1, 144.4, head: true, pen: 0.28pt)
  sa(96.7, 139.0, 96.7, 161.0, head: true, pen: 0.28pt)
  sa(67.6, 138.5, 90.6, 161.6, head: true, pen: 0.28pt)
  sa(108.6, 155.8, 102.8, 161.6, head: true, pen: 0.28pt)
  cubic-arrow((117.8, 122.2), (136.4, 144.4), (91.1, 9.4), (70.8, 26.5), pen: 0.28pt, head: true)
  cubic-arrow((121.1, 138.6), (148.9, 171.7), (94.9, -5.1), (68.7, 26.2), pen: 0.28pt, head: true)
  cubic-arrow((118.5, 155.8), (164.3, 201.6), (98.3, -28.1), (67.1, 25.9), pen: 0.28pt, head: true)
  cubic-arrow((106.6, 172.3), (180.8, 206.9), (92.9, -49.0), (65.7, 25.8), pen: 0.28pt, head: true)
  at(171.8, 90.3, rect(width: 16.1pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(171.7, 114.1, rect(width: 16.2pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(188.6, 131.0, rect(width: 16.1pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(148.4, 130.9, rect(width: 16.1pt, height: 8.9pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(171.7, 147.7, rect(width: 16.3pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(148.3, 164.6, rect(width: 16.3pt, height: 8.9pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(188.4, 164.6, rect(width: 16.6pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(179.8, 99.2, 179.8, 111.9, head: true, pen: 0.28pt)
  sa(173.5, 123.0, 164.5, 129.5, head: true, pen: 0.28pt)
  sa(184.4, 123.0, 190.6, 129.3, head: true, pen: 0.28pt)
  sa(162.8, 139.9, 171.7, 146.4, head: true, pen: 0.28pt)
  sa(192.1, 139.9, 185.9, 146.1, head: true, pen: 0.28pt)
  sa(173.4, 156.8, 164.5, 163.2, head: true, pen: 0.28pt)
  sa(184.4, 156.8, 190.6, 162.9, head: true, pen: 0.28pt)
  cubic-arrow((199.9, 173.6), (210.9, 189.4), (199.9, 101.6), (187.0, 112.5), pen: 0.28pt, head: true)
  at(260.5, 83.3, rect(width: 16.1pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(260.5, 107.1, rect(width: 16.2pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(277.3, 124.0, rect(width: 16.1pt, height: 8.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(237.1, 123.9, rect(width: 16.1pt, height: 8.9pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(237.0, 147.7, rect(width: 16.3pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(237.5, 164.5, rect(width: 16.3pt, height: 8.9pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(220.0, 164.5, rect(width: 16.6pt, height: 8.9pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(276.5, 147.5, rect(width: 17.9pt, height: 9.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(293.3, 164.3, rect(width: 17.9pt, height: 9.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(268.6, 92.2, 268.6, 104.5, head: true, pen: 0.28pt)
  sa(261.7, 116.5, 253.3, 122.5, head: true, pen: 0.28pt)
  sa(273.5, 116.5, 279.4, 122.3, head: true, pen: 0.28pt)
  sa(285.4, 132.9, 285.4, 145.2, head: true, pen: 0.28pt)
  sa(245.2, 132.9, 245.2, 145.5, head: true, pen: 0.28pt)
  sa(245.3, 156.8, 245.5, 162.3, head: true, pen: 0.28pt)
  sa(240.6, 156.8, 234.4, 162.9, head: true, pen: 0.28pt)
  sa(276.3, 156.0, 255.8, 164.7, head: true, pen: 0.28pt)
  sa(290.2, 157.0, 295.9, 162.7, head: true, pen: 0.28pt)
  cubic-arrow((228.7, 164.4), (229.7, 141.8), (239.8, 126.0), (257.8, 116.6), pen: 0.28pt, head: true)
  cubic-arrow((302.2, 164.2), (303.1, 143.2), (295.0, 127.7), (279.2, 117.7), pen: 0.28pt, head: true)
  bl(63.0, 11.4, text(size: 6.6pt, emph("BB1")))  // Utopia-Ita
  bl(63.0, 35.2, text(size: 6.6pt, emph("BB2")))  // Utopia-Ita
  bl(79.9, 52.0, text(size: 6.6pt, emph("BB4")))  // Utopia-Ita
  bl(36.4, 51.9, text(size: 6.6pt, emph("BB3")))  // Utopia-Ita
  bl(63.0, 68.8, text(size: 6.6pt, emph("BB5")))  // Utopia-Ita
  bl(36.3, 85.6, text(size: 6.6pt, emph("BB6")))  // Utopia-Ita
  bl(79.6, 85.6, text(size: 6.6pt, emph("BB7")))  // Utopia-Ita
  bl(96.7, 102.5, text(size: 6.6pt, emph("BB8")))  // Utopia-Ita
  bl(79.9, 119.4, text(size: 6.6pt, emph("BB11")))  // Utopia-Ita
  bl(113.5, 119.3, text(size: 6.6pt, emph("BB9")))  // Utopia-Ita
  bl(96.7, 136.1, text(size: 6.6pt, emph("BB13")))  // Utopia-Ita
  bl(63.0, 136.2, text(size: 6.6pt, emph("BB12")))  // Utopia-Ita
  bl(117.2, 136.1, text(size: 6.6pt, emph("BB10")))  // Utopia-Ita
  bl(113.5, 153.0, text(size: 6.6pt, emph("BB14")))  // Utopia-Ita
  bl(96.6, 169.8, text(size: 6.6pt, emph("BB15")))  // Utopia-Ita
  bl(179.8, 96.9, text(size: 6.6pt, emph("BB1")))  // Utopia-Ita
  bl(179.8, 120.7, text(size: 6.6pt, emph("BB2")))  // Utopia-Ita
  bl(196.7, 137.6, text(size: 6.6pt, emph("BB4")))  // Utopia-Ita
  bl(156.4, 137.5, text(size: 6.6pt, emph("BB3")))  // Utopia-Ita
  bl(179.8, 154.3, text(size: 6.6pt, emph("BB5")))  // Utopia-Ita
  bl(156.4, 171.2, text(size: 6.6pt, emph("BB6")))  // Utopia-Ita
  bl(196.4, 171.2, text(size: 6.6pt, emph("BB7")))  // Utopia-Ita
  bl(268.6, 89.9, text(size: 6.6pt, emph("BB1")))  // Utopia-Ita
  bl(268.5, 113.7, text(size: 6.6pt, emph("BB2")))  // Utopia-Ita
  bl(285.4, 130.6, text(size: 6.6pt, emph("BB4")))  // Utopia-Ita
  bl(245.2, 130.5, text(size: 6.6pt, emph("BB3")))  // Utopia-Ita
  bl(245.1, 154.3, text(size: 6.6pt, emph("BB5")))  // Utopia-Ita
  bl(245.6, 171.1, text(size: 6.6pt, emph("BB6")))  // Utopia-Ita
  bl(228.1, 171.1, text(size: 6.6pt, emph("BB7")))  // Utopia-Ita
  bl(285.2, 154.6, text(size: 6.6pt, emph("BB5’")))  // Utopia-Ita
  bl(302.1, 171.4, text(size: 6.6pt, emph("BB7’")))  // Utopia-Ita
  bl(82.3, 187.1, text(size: 8pt, [(a) 初始]))
  bl(171.6, 187.1, text(size: 8pt, [(b) if 转换]))
  bl(258.3, 187.1, text(size: 8pt, [(c) 尾复制]))
})

#let fig-20-12 = fig(340.0, 275.0, {
  at(40.1, 70.0, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(23.3, 86.8, rect(width: 15.8pt, height: 8.6pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(57.0, 86.8, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(40.1, 103.7, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(57.0, 120.4, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(40.1, 137.3, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  cubic-arrow((53.4, 146.1), (83.0, 171.0), (82.9, 45.0), (54.6, 68.8), pen: 0.28pt, head: true)
  sa(43.6, 78.7, 36.8, 85.5, head: true, pen: 0.28pt)
  sa(52.5, 78.7, 59.2, 85.4, head: true, pen: 0.28pt)
  sa(35.6, 95.6, 42.0, 101.9, head: true, pen: 0.28pt)
  sa(60.4, 95.6, 54.1, 101.9, head: true, pen: 0.28pt)
  sa(52.9, 112.8, 59.2, 119.1, head: true, pen: 0.28pt)
  sa(60.4, 129.3, 53.7, 135.9, head: true, pen: 0.28pt)
  sa(48.0, 112.8, 48.0, 135.5, head: true, pen: 0.28pt)
  at(170.1, 37.7, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(153.3, 54.6, rect(width: 15.8pt, height: 8.6pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(170.1, 61.5, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(170.1, 85.3, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(187.0, 102.1, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(170.1, 119.0, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(135.6, 71.1, rect(width: 17.6pt, height: 9.1pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(151.1, 87.9, rect(width: 17.6pt, height: 9.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(134.3, 104.8, rect(width: 17.6pt, height: 9.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(153.3, 135.8, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  cubic-arrow((166.6, 144.7), (208.6, 180.0), (225.4, 2.3), (183.6, 37.4), pen: 0.28pt, head: false)
  cubic-arrow((184.9, 37.7), (184.6, 37.4), (183.6, 37.4), (183.4, 37.5), pen: 0.17pt, head: false)
  cubic-arrow((183.4, 37.5), (183.5, 37.3), (183.7, 36.3), (183.5, 36.0), pen: 0.17pt, head: false)
  sa(173.6, 46.5, 166.8, 53.2, head: true, pen: 0.28pt)
  sa(178.0, 46.5, 178.0, 59.7, head: true, pen: 0.28pt)
  sa(156.8, 63.3, 150.7, 69.4, head: true, pen: 0.28pt)
  sa(178.0, 70.3, 178.0, 83.1, head: true, pen: 0.28pt)
  sa(182.9, 94.5, 189.2, 100.8, head: true, pen: 0.28pt)
  sa(149.1, 80.8, 154.4, 86.6, head: true, pen: 0.28pt)
  sa(190.4, 111.0, 183.7, 117.6, head: true, pen: 0.28pt)
  sa(155.2, 97.3, 149.0, 103.4, head: true, pen: 0.28pt)
  sa(178.0, 94.5, 178.0, 117.1, head: true, pen: 0.28pt)
  sa(144.2, 80.8, 143.3, 103.0, head: true, pen: 0.28pt)
  sa(145.9, 114.1, 157.7, 134.2, head: true, pen: 0.28pt)
  sa(173.5, 127.8, 166.9, 134.5, head: true, pen: 0.28pt)
  at(294.2, 68.4, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(277.4, 85.2, rect(width: 15.8pt, height: 8.6pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(294.2, 92.2, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(294.2, 107.6, rect(width: 15.8pt, height: 25.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(266.3, 103.3, rect(width: 17.1pt, height: 26.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(294.2, 139.8, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  cubic-arrow((307.5, 148.6), (321.9, 160.7), (321.8, 56.2), (307.7, 68.1), pen: 0.28pt, head: false)
  cubic-arrow((309.0, 68.4), (308.7, 68.1), (307.7, 68.1), (307.5, 68.2), pen: 0.17pt, head: false)
  cubic-arrow((307.5, 68.2), (307.6, 68.0), (307.8, 67.0), (307.6, 66.7), pen: 0.17pt, head: false)
  sa(297.7, 77.1, 290.9, 83.9, head: true, pen: 0.28pt)
  sa(302.1, 77.1, 302.1, 90.3, head: true, pen: 0.28pt)
  sa(283.5, 94.0, 280.6, 101.6, head: true, pen: 0.28pt)
  sa(302.1, 101.0, 302.1, 105.8, head: true, pen: 0.28pt)
  sa(283.5, 125.2, 296.5, 138.4, head: true, pen: 0.28pt)
  sa(302.1, 133.2, 302.1, 138.0, head: true, pen: 0.28pt)
  at(40.1, 179.6, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(23.3, 196.4, rect(width: 15.8pt, height: 8.6pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(57.0, 196.4, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(40.1, 213.3, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 1.12pt), radius: 3pt))
  at(57.0, 230.0, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(40.1, 246.9, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  cubic-arrow((53.4, 255.7), (83.0, 280.6), (82.9, 154.6), (54.6, 178.4), pen: 0.28pt, head: true)
  sa(43.6, 188.3, 36.8, 195.1, head: true, pen: 0.28pt)
  sa(52.5, 188.3, 59.2, 195.0, head: true, pen: 0.28pt)
  sa(35.6, 205.2, 42.0, 211.5, head: true, pen: 0.28pt)
  sa(60.4, 205.2, 54.1, 211.5, head: true, pen: 0.28pt)
  sa(52.9, 222.4, 59.2, 228.7, head: true, pen: 0.28pt)
  sa(60.4, 238.9, 53.7, 245.5, head: true, pen: 0.28pt)
  sa(48.0, 222.4, 48.0, 245.1, head: true, pen: 0.28pt)
  at(162.3, 195.7, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(145.5, 212.6, rect(width: 15.8pt, height: 8.6pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(179.2, 212.5, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(161.7, 230.9, rect(width: 17.1pt, height: 25.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  cubic-arrow((178.9, 254.0), (202.4, 282.0), (203.5, 172.1), (175.8, 195.4), pen: 0.28pt, head: false)
  cubic-arrow((177.1, 195.7), (176.8, 195.4), (175.8, 195.4), (175.6, 195.5), pen: 0.17pt, head: false)
  cubic-arrow((175.6, 195.5), (175.7, 195.3), (175.9, 194.4), (175.7, 194.0), pen: 0.17pt, head: false)
  sa(165.8, 204.5, 159.0, 211.2, head: true, pen: 0.28pt)
  sa(174.7, 204.5, 181.4, 211.2, head: true, pen: 0.28pt)
  sa(156.2, 221.3, 161.2, 229.3, head: true, pen: 0.28pt)
  sa(184.2, 221.4, 179.2, 229.3, head: true, pen: 0.28pt)
  at(294.2, 178.0, rect(width: 15.8pt, height: 8.6pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(277.4, 194.8, rect(width: 15.8pt, height: 8.6pt, fill: luma(85%), stroke: (paint: luma(0%), thickness: 0.28pt)))
  at(294.2, 201.8, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(294.2, 217.2, rect(width: 15.8pt, height: 25.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(266.3, 212.9, rect(width: 17.1pt, height: 26.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(294.2, 249.4, rect(width: 15.8pt, height: 8.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  cubic-arrow((307.5, 258.2), (321.9, 270.3), (321.8, 165.8), (307.7, 177.7), pen: 0.28pt, head: false)
  cubic-arrow((309.0, 178.0), (308.7, 177.7), (307.7, 177.7), (307.5, 177.8), pen: 0.17pt, head: false)
  cubic-arrow((307.5, 177.8), (307.6, 177.6), (307.8, 176.6), (307.6, 176.3), pen: 0.17pt, head: false)
  sa(297.7, 186.8, 290.9, 193.5, head: true, pen: 0.28pt)
  sa(302.1, 186.8, 302.1, 200.0, head: true, pen: 0.28pt)
  sa(283.5, 203.6, 280.6, 211.2, head: true, pen: 0.28pt)
  sa(302.1, 210.6, 302.1, 215.4, head: true, pen: 0.28pt)
  sa(283.5, 234.8, 296.5, 248.0, head: true, pen: 0.28pt)
  sa(302.1, 242.8, 302.1, 247.6, head: true, pen: 0.28pt)
  bl(46.3, 76.4, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(52.1, 76.4, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(29.5, 93.3, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(35.3, 93.3, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(63.2, 93.2, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(68.9, 93.2, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(46.3, 110.1, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(52.1, 110.1, text(size: 6.4pt, "4"))  // Utopia-Reg
  bl(63.2, 126.9, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(68.9, 126.9, text(size: 6.4pt, "5"))  // Utopia-Reg
  bl(46.3, 143.7, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(52.1, 143.7, text(size: 6.4pt, "6"))  // Utopia-Reg
  bl(176.3, 44.2, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(182.1, 44.2, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(159.5, 61.0, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(165.3, 61.0, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(176.3, 67.9, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(182.1, 67.9, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(176.3, 91.8, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(182.1, 91.8, text(size: 6.4pt, "4"))  // Utopia-Reg
  bl(193.2, 108.6, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(198.9, 108.6, text(size: 6.4pt, "5"))  // Utopia-Reg
  bl(176.3, 125.4, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(182.1, 125.4, text(size: 6.4pt, "6"))  // Utopia-Reg
  bl(141.8, 78.1, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(148.4, 78.1, text(size: 6.4pt, "4’"))  // Utopia-Reg
  bl(157.3, 94.9, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(164.0, 94.9, text(size: 6.4pt, "5’"))  // Utopia-Reg
  bl(140.5, 111.7, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(147.2, 111.7, text(size: 6.4pt, "6’"))  // Utopia-Reg
  bl(159.5, 142.3, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(165.3, 142.3, text(size: 6.4pt, "7"))  // Utopia-Reg
  bl(300.4, 74.9, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 74.9, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(283.6, 91.7, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(289.3, 91.7, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(300.4, 98.6, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 98.6, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(300.4, 114.1, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 114.1, text(size: 6.4pt, "4"))  // Utopia-Reg
  bl(300.4, 122.4, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 122.4, text(size: 6.4pt, "5"))  // Utopia-Reg
  bl(300.4, 130.8, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 130.8, text(size: 6.4pt, "6"))  // Utopia-Reg
  bl(272.5, 110.3, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(279.2, 110.3, text(size: 6.4pt, "4’"))  // Utopia-Reg
  bl(272.5, 118.6, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(279.2, 118.6, text(size: 6.4pt, "5’"))  // Utopia-Reg
  bl(272.5, 127.0, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(279.2, 127.0, text(size: 6.4pt, "6’"))  // Utopia-Reg
  bl(300.4, 146.2, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 146.2, text(size: 6.4pt, "7"))  // Utopia-Reg
  bl(46.3, 186.0, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(52.1, 186.0, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(29.5, 202.9, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(35.3, 202.9, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(63.2, 202.8, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(68.9, 202.8, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(46.3, 219.7, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(52.1, 219.7, text(size: 6.4pt, "4"))  // Utopia-Reg
  bl(63.2, 236.5, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(68.9, 236.5, text(size: 6.4pt, "5"))  // Utopia-Reg
  bl(46.3, 253.3, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(52.1, 253.3, text(size: 6.4pt, "6"))  // Utopia-Reg
  bl(168.5, 202.2, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(174.3, 202.2, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(151.7, 219.0, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(157.5, 219.0, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(185.4, 219.0, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(191.1, 219.0, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(167.9, 237.4, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(173.7, 237.4, text(size: 6.4pt, "4"))  // Utopia-Reg
  bl(167.9, 245.7, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(173.7, 245.7, text(size: 6.4pt, "5"))  // Utopia-Reg
  bl(167.9, 254.1, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(173.7, 254.1, text(size: 6.4pt, "6"))  // Utopia-Reg
  bl(300.4, 184.5, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 184.5, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(283.6, 201.3, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(289.3, 201.3, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(300.4, 208.2, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 208.2, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(300.4, 223.7, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 223.7, text(size: 6.4pt, "4"))  // Utopia-Reg
  bl(300.4, 232.0, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 232.0, text(size: 6.4pt, "5"))  // Utopia-Reg
  bl(300.4, 240.4, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 240.4, text(size: 6.4pt, "6"))  // Utopia-Reg
  bl(272.5, 219.9, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(279.2, 219.9, text(size: 6.4pt, "4’"))  // Utopia-Reg
  bl(272.5, 228.2, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(279.2, 228.2, text(size: 6.4pt, "5’"))  // Utopia-Reg
  bl(272.5, 236.6, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(279.2, 236.6, text(size: 6.4pt, "6’"))  // Utopia-Reg
  bl(300.4, 255.8, text(size: 6.4pt, emph("BB")))  // Utopia-Ita
  bl(306.2, 255.8, text(size: 6.4pt, "7"))  // Utopia-Reg
  bl(50.2, 160.7, text(size: 8pt, [(a) 初始]))
  bl(163.3, 160.7, text(size: 8pt, [(b) 尾复制]))
  bl(286.1, 160.7, text(size: 8pt, [(c) if 转换]))
  bl(50.3, 270.3, text(size: 8pt, [(d) 初始]))
  bl(164.9, 270.3, text(size: 8pt, [(e) if 转换]))
  bl(284.2, 270.3, text(size: 8pt, [(f) 尾复制]))
})

#let fig-20-13 = fig(340.0, 92.0, {
  at(77.1, 5.2, rect(width: 18.6pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(80.5, 40.9, rect(width: 11.7pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(126.5, 28.1, rect(width: 11.7pt, height: 11.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(124.8, 53.3, rect(width: 11.7pt, height: 11.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(97.9, 79.1, rect(width: 15.1pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(84.9, 66.2, 97.8, 77.6, head: true, pen: 0.28pt)
  sa(86.4, 15.9, 86.4, 37.6, head: true, pen: 0.84pt)
  sa(96.1, 15.3, 123.5, 29.3, head: true, pen: 0.84pt)
  sa(101.3, 22.2, 105.9, 22.2, head: false, pen: 0.34pt)
  sa(128.7, 7.1, 131.2, 25.6, head: true, pen: 0.28pt)
  sa(161.8, 6.9, 140.2, 26.6, head: true, pen: 0.28pt)
  sa(131.9, 39.9, 131.3, 50.0, head: true, pen: 0.84pt)
  sa(89.2, 51.6, 101.5, 76.4, head: true, pen: 0.84pt)
  sa(124.5, 65.1, 112.8, 76.9, head: true, pen: 0.84pt)
  at(177.4, 5.9, rect(width: 23.5pt, height: 36.1pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(228.9, 28.5, rect(width: 11.7pt, height: 11.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(227.3, 53.8, rect(width: 11.7pt, height: 11.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(200.3, 79.6, rect(width: 15.1pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(187.3, 66.6, 200.3, 78.0, head: true, pen: 0.28pt)
  sa(194.8, 42.4, 205.4, 76.6, head: true, pen: 0.84pt)
  sa(231.4, 7.8, 233.8, 26.3, head: true, pen: 0.28pt)
  sa(264.5, 7.5, 242.3, 27.4, head: true, pen: 0.28pt)
  sa(234.4, 40.0, 233.6, 51.5, head: true, pen: 0.28pt)
  sa(227.3, 65.3, 214.6, 77.9, head: true, pen: 0.28pt)
  bl(86.3, 12.7, text(size: 6.4pt, emph("head")))  // Utopia-Ita
  bl(85.0, 47.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(88.6, 48.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(131.0, 35.4, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(134.4, 32.9, text(size: 4.5pt, "′"))  // MathDesign
  bl(134.5, 37.3, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(129.3, 60.7, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(132.7, 58.2, text(size: 4.5pt, "′"))  // MathDesign
  bl(132.8, 62.6, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(105.2, 86.6, text(size: 6.4pt, emph("exit")))  // Utopia-Ita
  bl(81.2, 22.9, text(size: 6.4pt, emph("p")))  // Utopia-Ita
  bl(103.2, 26.6, text(size: 6.4pt, emph("p")))  // Utopia-Ita
  bl(186.6, 12.8, text(size: 6.4pt, emph("head")))  // Utopia-Ita
  bl(181.8, 21.2, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(185.4, 22.2, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(181.8, 29.6, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(185.2, 27.0, text(size: 4.5pt, "′"))  // MathDesign
  bl(185.4, 31.5, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(181.8, 37.9, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(185.2, 35.4, text(size: 4.5pt, "′"))  // MathDesign
  bl(185.4, 39.9, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(233.4, 35.8, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(236.8, 33.3, text(size: 4.5pt, "′"))  // MathDesign
  bl(237.0, 37.8, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(231.7, 61.1, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(235.1, 58.6, text(size: 4.5pt, "′"))  // MathDesign
  bl(235.3, 63.0, text(size: 4.5pt, "2"))  // Utopia-Reg
  bl(207.6, 87.0, text(size: 6.4pt, emph("exit")))  // Utopia-Ita
})

#let fig-20-14 = fig(340.0, 66.0, {
  at(150.2, 3.1, rect(width: 18.6pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(132.1, 31.4, rect(width: 4.3pt, height: 4.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(103.1, 53.6, rect(width: 11.7pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(152.0, 53.6, rect(width: 15.1pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(153.9, 13.8, 138.7, 29.0, head: true, pen: 0.84pt)
  sa(131.7, 36.1, 116.2, 51.6, head: true, pen: 0.84pt)
  sa(136.8, 36.1, 152.3, 51.6, head: true, pen: 0.84pt)
  sa(135.3, 38.2, 138.6, 38.2, head: false, pen: 0.27pt)
  sa(159.5, 13.8, 159.5, 50.8, head: true, pen: 0.84pt)
  sa(153.3, 21.5, 156.9, 21.5, head: false, pen: 0.27pt)
  at(208.9, 3.1, rect(width: 20.3pt, height: 17.5pt, fill: none, stroke: (paint: luma(0%), thickness: 0.84pt), radius: 3pt))
  at(189.4, 53.6, rect(width: 11.7pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  at(223.4, 53.6, rect(width: 15.1pt, height: 10.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.28pt), radius: 3pt))
  sa(214.4, 21.0, 199.1, 51.1, head: true, pen: 0.84pt)
  sa(221.4, 21.0, 228.9, 50.9, head: true, pen: 0.84pt)
  sa(226.0, 26.7, 237.7, 26.7, head: false, pen: 0.27pt)
  bl(159.4, 10.6, text(size: 6.4pt, emph("head")))  // Utopia-Ita
  bl(123.7, 28.6, text(size: 6.4pt, emph("side")))  // Utopia-Ita
  bl(107.6, 60.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(111.2, 61.5, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(159.3, 61.0, text(size: 6.4pt, emph("exit")))  // Utopia-Ita
  bl(145.0, 18.8, text(size: 5.1pt, emph("p")))  // Utopia-Ita
  bl(122.8, 41.1, text(size: 5.1pt, emph("q")))  // Utopia-Ita
  bl(136.6, 41.8, text(size: 5.1pt, emph("q")))  // Utopia-Ita
  bl(154.8, 25.1, text(size: 5.1pt, emph("p")))  // Utopia-Ita
  bl(218.1, 10.0, text(size: 6.4pt, emph("head")))  // Utopia-Ita
  bl(216.6, 18.4, text(size: 6.4pt, emph("side")))  // Utopia-Ita
  bl(193.9, 60.5, text(size: 6.4pt, emph("B")))  // Utopia-Ita
  bl(197.4, 61.5, text(size: 4.5pt, "1"))  // Utopia-Reg
  bl(230.7, 61.0, text(size: 6.4pt, emph("exit")))  // Utopia-Ita
  bl(197.5, 30.0, text(size: 5.1pt, emph("p")))  // Utopia-Ita
  bl(201.3, 30.0, text(size: 5.1pt, "∧"))  // MathDesign
  bl(205.7, 30.0, text(size: 5.1pt, emph("q")))  // Utopia-Ita
  bl(227.5, 30.7, text(size: 5.1pt, emph("p")))  // Utopia-Ita
  bl(231.3, 30.7, text(size: 5.1pt, "∧"))  // MathDesign
  bl(235.7, 30.7, text(size: 5.1pt, emph("q")))  // Utopia-Ita
})

