#import "cfg.typ": *
#import "../../common.typ": heiti-font

// 第 19 章插图（原书 pp. 268–277）：由原图矢量数据逐项转写（rawgen.py），文字按基线定位。
// bl(x, y, body)：文字水平居中于 x，基线位于 y。
#let bl(x, y, body) = at(x - 60, y, box(width: 120pt, height: 0pt, align(center, text(top-edge: "baseline", bottom-edge: "baseline", body))))

#let fig-19-1 = fig(340.0, 127.0, {
  at(33.6, 16.7, rect(width: 244.6pt, height: 109.0pt, fill: none, stroke: (paint: luma(0%), thickness: 1.20pt), radius: 3pt))
  at(44.2, 78.2, rect(width: 62.4pt, height: 36.9pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 1.20pt), radius: 3pt))
  at(124.7, 78.2, rect(width: 62.4pt, height: 36.9pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 1.20pt), radius: 3pt))
  at(124.7, 27.2, rect(width: 62.4pt, height: 36.9pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 1.20pt), radius: 3pt))
  at(205.3, 78.2, rect(width: 62.4pt, height: 36.9pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 1.20pt), radius: 3pt))
  sa(107.1, 96.7, 123.3, 96.7, head: true, pen: 0.40pt)
  sa(155.9, 64.7, 155.9, 76.8, head: true, pen: 0.40pt)
  sa(187.7, 96.7, 203.9, 96.7, head: true, pen: 0.40pt)
  sa(20.9, 96.7, 42.8, 96.7, head: true, pen: 0.40pt)
  sa(268.3, 96.7, 290.1, 96.7, head: true, pen: 0.40pt)
  label(75.3, 96.7, align(center, text(size: 9pt, font: heiti-font, [降低 \ （可选）])))
  label(155.9, 96.7, align(center, text(size: 9pt, font: heiti-font, [指令 \ 代码选择])))
  label(155.9, 45.6, align(center, text(size: 9pt, font: heiti-font, [机器描述])))
  label(236.5, 96.7, align(center, text(size: 9pt, font: heiti-font, [机器相关 \ 后端])))
  label(13.0, 96.7, align(center, text(size: 9pt, font: heiti-font, [IR])))
  label(312, 96.7, align(center, text(size: 9pt, font: heiti-font, [目标 \ 程序])))
  at(36, 2, text(size: 9pt, font: heiti-font)[代码生成器])
})

#let fig-19-2 = fig(390.0, 170.0, {
  at(211.0, 5.7, ellipse(width: 48.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(269.2, 5.7, ellipse(width: 45.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(325.4, 5.7, ellipse(width: 46.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(299.1, 54.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(277.8, 91.6, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(277.8, 134.1, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(298.4, 28.1, 313.6, 54.4, head: true, pen: 0.40pt)
  sa(342.3, 28.1, 327.1, 54.4, head: true, pen: 0.40pt)
  cubic-arrow((317.3, 77.5), (315.8, 84.1), (313.8, 87.8), (309.8, 92.1), pen: 0.40pt, head: true)
  cubic-arrow((239.8, 28.4), (251.0, 57.7), (262.6, 73.6), (286.4, 92.8), pen: 0.40pt, head: true)
  sa(299.1, 114.5, 299.1, 133.1, head: true, pen: 0.40pt)
  at(5.5, 38.5, rect(width: 232.9pt, height: 127.2pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(32.5, 52.5, 32.5, 41.5, head: false, pen: 0.54pt)
  sa(210.2, 52.5, 210.2, 41.5, head: false, pen: 0.54pt)
  sa(8.5, 52.7, 237.4, 52.7, head: false, pen: 0.54pt)
  sa(32.5, 64.0, 32.5, 53.0, head: false, pen: 0.54pt)
  sa(210.2, 64.0, 210.2, 53.0, head: false, pen: 0.54pt)
  sa(32.5, 74.9, 32.5, 64.0, head: false, pen: 0.54pt)
  sa(210.2, 74.9, 210.2, 64.0, head: false, pen: 0.54pt)
  sa(32.5, 85.9, 32.5, 74.9, head: false, pen: 0.54pt)
  sa(210.2, 85.9, 210.2, 74.9, head: false, pen: 0.54pt)
  sa(32.5, 96.8, 32.5, 85.9, head: false, pen: 0.54pt)
  sa(210.2, 96.8, 210.2, 85.9, head: false, pen: 0.54pt)
  sa(32.5, 107.8, 32.5, 96.8, head: false, pen: 0.54pt)
  sa(210.2, 107.8, 210.2, 96.8, head: false, pen: 0.54pt)
  sa(32.5, 118.8, 32.5, 107.8, head: false, pen: 0.54pt)
  sa(210.2, 118.8, 210.2, 107.8, head: false, pen: 0.54pt)
  sa(32.5, 129.7, 32.5, 118.8, head: false, pen: 0.54pt)
  sa(210.2, 129.7, 210.2, 118.8, head: false, pen: 0.54pt)
  sa(32.5, 140.7, 32.5, 129.7, head: false, pen: 0.54pt)
  sa(210.2, 140.7, 210.2, 129.7, head: false, pen: 0.54pt)
  sa(32.5, 151.6, 32.5, 140.7, head: false, pen: 0.54pt)
  sa(210.2, 151.6, 210.2, 140.7, head: false, pen: 0.54pt)
  sa(32.5, 162.6, 32.5, 151.6, head: false, pen: 0.54pt)
  sa(210.2, 162.6, 210.2, 151.6, head: false, pen: 0.54pt)
  bl(232.1, 20.1, text(size: 10.4pt, raw("VAR:")))  // F18
  bl(245.7, 20.1, text(size: 9.2pt, emph("a")))  // Utopia-Ita
  bl(289.9, 20.2, text(size: 10.4pt, raw("VAR:")))  // F18
  bl(302.3, 20.2, text(size: 9.2pt, emph("i")))  // Utopia-Ita
  bl(346.2, 20.2, text(size: 10.4pt, raw("CST:")))  // F18
  bl(359.6, 20.2, text(size: 9.2pt, "2"))  // Utopia-Reg
  bl(320.3, 69.3, text(size: 10.4pt, raw("SHL")))  // F18
  bl(299.1, 106.1, text(size: 10.4pt, raw("ADD")))  // F18
  bl(299.1, 148.6, text(size: 10.4pt, raw("LD")))  // F18
  bl(45.9, 49.2, text(size: 8.2pt, "rule"))  // Utopia-Reg
  bl(223.8, 49.2, text(size: 8.2pt, "cost"))  // Utopia-Reg
  bl(17.1, 60.7, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 61.9, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(40.9, 60.7, text(size: 9.4pt, raw("s")))  // F59
  bl(62.2, 60.7, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 60.7, text(size: 9.4pt, raw("reg")))  // F59
  bl(218.3, 60.7, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 71.6, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 72.9, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(45.8, 71.6, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 71.6, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 71.6, text(size: 9.4pt, raw("imm")))  // F59
  bl(218.3, 71.6, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 82.6, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 83.8, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(45.8, 82.6, text(size: 9.4pt, raw("imm")))  // F59
  bl(62.2, 82.6, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 82.6, text(size: 9.4pt, raw("CST")))  // F59
  bl(218.3, 82.6, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 93.6, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 94.8, text(size: 5.5pt, "4"))  // Utopia-Reg
  bl(45.8, 93.6, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 93.6, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 93.6, text(size: 9.4pt, raw("VAR")))  // F59
  bl(218.3, 93.6, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 104.5, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 105.8, text(size: 5.5pt, "5"))  // Utopia-Reg
  bl(45.8, 104.5, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 104.5, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 104.5, text(size: 9.4pt, raw("SHL(reg,")))  // F59
  bl(125.3, 104.5, text(size: 9.4pt, raw("reg)")))  // F59
  bl(218.3, 104.5, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 115.5, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 116.7, text(size: 5.5pt, "6"))  // Utopia-Reg
  bl(45.8, 115.5, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 115.5, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 115.5, text(size: 9.4pt, raw("SHL(reg,")))  // F59
  bl(125.3, 115.5, text(size: 9.4pt, raw("imm)")))  // F59
  bl(218.3, 115.5, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 126.4, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 127.7, text(size: 5.5pt, "7"))  // Utopia-Reg
  bl(45.8, 126.4, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 126.4, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 126.4, text(size: 9.4pt, raw("ADD(reg,")))  // F59
  bl(125.3, 126.4, text(size: 9.4pt, raw("reg)")))  // F59
  bl(218.3, 126.4, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 137.4, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 138.6, text(size: 5.5pt, "8"))  // Utopia-Reg
  bl(45.8, 137.4, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 137.4, text(size: 8.2pt, "←"))  // MathDesign
  bl(88.4, 137.4, text(size: 9.4pt, raw("LD(reg)")))  // F59
  bl(218.3, 137.4, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 148.4, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 149.6, text(size: 5.5pt, "9"))  // Utopia-Reg
  bl(45.8, 148.4, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 148.4, text(size: 8.2pt, "←"))  // MathDesign
  bl(98.2, 148.4, text(size: 9.4pt, raw("LD(ADD(reg,")))  // F59
  bl(142.5, 148.4, text(size: 9.4pt, raw("reg))")))  // F59
  bl(218.3, 148.4, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 159.3, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(23.1, 160.6, text(size: 5.5pt, "10"))  // Utopia-Reg
  bl(45.8, 159.3, text(size: 9.4pt, raw("reg")))  // F59
  bl(62.2, 159.3, text(size: 8.2pt, "←"))  // MathDesign
  bl(98.2, 159.3, text(size: 9.4pt, raw("LD(ADD(reg,")))  // F59
  bl(149.9, 159.3, text(size: 9.4pt, raw("SHL(reg,")))  // F59
  bl(189.2, 159.3, text(size: 9.4pt, raw("imm)))")))  // F59
  bl(218.3, 159.3, text(size: 8.2pt, "1"))  // Utopia-Reg
})

#let fig-19-3 = fig(400.0, 317.0, {
  at(213.4, 0.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#33ff33"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(213.4, 42.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#33ff33"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(213.4, 85.3, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(213.4, 127.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(270.1, 127.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(308.2, 167.9, ellipse(width: 46.5pt, height: 22.7pt, fill: rgb("#fffde9"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(234.6, 127.6, 234.6, 109.0, head: true, pen: 0.40pt)
  sa(234.6, 85.1, 234.6, 66.4, head: true, pen: 0.40pt)
  sa(234.6, 42.6, 234.6, 23.9, head: true, pen: 0.40pt)
  at(165.2, 170.3, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(125.1, 210.4, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(79.5, 252.9, ellipse(width: 48.7pt, height: 22.7pt, fill: rgb("#fffde9"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(167.6, 252.9, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(114.3, 253.8, 135.6, 232.5, head: true, pen: 0.40pt)
  sa(178.7, 254.1, 157.1, 232.5, head: true, pen: 0.40pt)
  sa(156.5, 211.5, 175.7, 192.4, head: true, pen: 0.40pt)
  cubic-arrow((196.2, 171.4), (205.5, 161.6), (211.1, 156.5), (221.3, 149.0), pen: 0.40pt, head: true)
  cubic-arrow((167.8, 221.7), (224.5, 221.7), (238.7, 306.8), (201.0, 274.6), pen: 0.40pt, head: true)
  at(261.6, 170.3, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(301.6, 210.4, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(256.4, 252.9, ellipse(width: 47.9pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(344.2, 252.9, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(290.8, 253.8, 312.1, 232.5, head: true, pen: 0.40pt)
  sa(355.2, 254.1, 333.7, 232.5, head: true, pen: 0.40pt)
  sa(312.7, 211.5, 293.6, 192.4, head: true, pen: 0.40pt)
  cubic-arrow((273.0, 171.4), (263.8, 161.6), (258.1, 156.5), (248.0, 149.0), pen: 0.40pt, head: true)
  cubic-arrow((344.4, 221.7), (401.1, 221.7), (415.2, 306.8), (377.5, 274.6), pen: 0.40pt, head: true)
  at(139.3, 82.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(99.2, 122.9, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#fffde9"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(91.3, 165.5, ellipse(width: 58.2pt, height: 22.7pt, fill: rgb("#fffde9"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((129.3, 123.7), (136.3, 115.3), (140.6, 111.0), (148.3, 104.4), pen: 0.40pt, head: true)
  cubic-arrow((100.4, 252.8), (77.9, 176.8), (77.9, 176.8), (109.7, 145.0), pen: 0.40pt, head: true)
  sa(120.4, 165.3, 120.4, 146.6, head: true, pen: 0.40pt)
  cubic-arrow((146.6, 210.2), (147.6, 169.1), (150.1, 146.0), (158.1, 106.5), pen: 0.40pt, head: true)
  cubic-arrow((280.2, 129.2), (268.8, 118.8), (261.8, 113.6), (249.4, 105.8), pen: 0.40pt, head: true)
  cubic-arrow((256.1, 96.6), (312.8, 96.6), (369.5, 167.5), (309.9, 145.9), pen: 0.40pt, head: true)
  cubic-arrow((338.0, 168.1), (355.3, 139.1), (355.3, 139.1), (248.3, 63.7), pen: 0.40pt, head: true)
  cubic-arrow((322.5, 168.5), (315.5, 160.2), (311.2, 155.9), (303.5, 149.4), pen: 0.40pt, head: true)
  bl(234.6, 14.5, text(size: 10.4pt, raw("ret")))  // F18
  bl(234.4, 56.4, text(size: 9.2pt, "φ"))  // MathDesign
  bl(234.6, 99.8, text(size: 10.4pt, raw("ADD")))  // F18
  bl(234.6, 142.3, text(size: 10.4pt, raw("MUL")))  // F18
  bl(291.1, 141.4, text(size: 9.2pt, "φ"))  // MathDesign
  bl(329.0, 182.4, text(size: 10.4pt, raw("CST:")))  // F18
  bl(342.4, 182.4, text(size: 9.2pt, "0"))  // Utopia-Reg
  bl(186.4, 184.8, text(size: 10.4pt, raw("LD")))  // F18
  bl(146.1, 224.1, text(size: 9.2pt, "φ"))  // MathDesign
  bl(100.6, 266.3, text(size: 10.4pt, raw("VAR:")))  // F18
  bl(114.3, 266.3, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(188.9, 267.4, text(size: 10.4pt, raw("INC")))  // F18
  bl(21.5, 22.8, text(size: 10.4pt, raw("fp_")))  // F18
  bl(76.2, 22.8, text(size: 10.4pt, raw("dot_product(fp_")))  // F18
  bl(125.4, 22.8, text(size: 10.4pt, raw("*")))  // F18
  bl(131.0, 22.8, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(137.5, 22.8, text(size: 10.4pt, raw(",")))  // F18
  bl(153.9, 22.8, text(size: 10.4pt, raw("fp_")))  // F18
  bl(170.3, 22.8, text(size: 10.4pt, raw("*")))  // F18
  bl(175.4, 22.8, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(181.7, 22.8, text(size: 10.4pt, raw(")")))  // F18
  bl(192.6, 22.8, text(size: 10.4pt, raw("{")))  // F18
  bl(30.7, 34.8, text(size: 10.4pt, raw("fp_")))  // F18
  bl(46.1, 34.8, text(size: 9.2pt, emph("s")))  // Utopia-Ita
  bl(54.3, 34.8, text(size: 9.2pt, "="))  // MathDesign
  bl(62.3, 34.8, text(size: 9.2pt, "0,"))  // Utopia-Reg
  bl(75.4, 34.8, text(size: 9.2pt, "∗"))  // MathDesign
  bl(79.8, 34.8, text(size: 9.2pt, emph("e")))  // Utopia-Ita
  bl(88.3, 34.8, text(size: 9.2pt, "="))  // MathDesign
  bl(95.3, 34.8, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(103.5, 34.8, text(size: 9.2pt, "+"))  // MathDesign
  bl(112.4, 34.8, text(size: 9.2pt, emph("N")))  // Utopia-Ita
  bl(120.6, 34.8, text(size: 10.4pt, raw(";")))  // F18
  bl(36.1, 46.7, text(size: 10.4pt, raw("while")))  // F18
  bl(56.8, 46.7, text(size: 9.2pt, "("))  // MathDesign
  bl(61.0, 46.7, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(69.9, 46.7, text(size: 9.2pt, "<"))  // MathDesign
  bl(76.4, 46.7, text(size: 9.2pt, emph("e")))  // Utopia-Ita
  bl(82.2, 46.7, text(size: 9.2pt, ")"))  // MathDesign
  bl(91.9, 46.7, text(size: 10.4pt, raw("{")))  // F18
  bl(33.4, 58.7, text(size: 9.2pt, emph("s")))  // Utopia-Ita
  bl(41.6, 58.7, text(size: 9.2pt, "="))  // MathDesign
  bl(47.7, 58.7, text(size: 9.2pt, emph("s")))  // Utopia-Ita
  bl(57.2, 58.7, text(size: 9.2pt, "+ ("))  // MathDesign
  bl(66.3, 58.7, text(size: 9.2pt, "∗"))  // MathDesign
  bl(71.2, 58.7, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(76.4, 58.7, text(size: 9.2pt, ")"))  // MathDesign
  bl(80.8, 58.7, text(size: 9.2pt, "∗"))  // MathDesign
  bl(88.6, 58.7, text(size: 9.2pt, "("))  // MathDesign
  bl(92.2, 58.7, text(size: 9.2pt, "∗"))  // MathDesign
  bl(96.7, 58.7, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(101.8, 58.7, text(size: 9.2pt, ")"))  // MathDesign
  bl(104.5, 58.7, text(size: 9.2pt, ";"))  // Utopia-Reg
  bl(34.3, 70.7, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(43.3, 70.7, text(size: 9.2pt, "="))  // MathDesign
  bl(50.3, 70.7, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(58.5, 70.7, text(size: 9.2pt, "+"))  // MathDesign
  bl(67.5, 70.7, text(size: 9.2pt, "1;"))  // Utopia-Reg
  bl(34.0, 82.6, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(41.3, 82.6, text(size: 9.2pt, "="))  // MathDesign
  bl(49.4, 82.6, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(57.4, 82.6, text(size: 9.2pt, "+"))  // MathDesign
  bl(66.3, 82.6, text(size: 9.2pt, "1;"))  // Utopia-Reg
  bl(24.4, 94.6, text(size: 9.2pt, "}"))  // MathDesign
  bl(38.9, 106.5, text(size: 10.4pt, raw("return")))  // F18
  bl(62.6, 106.5, text(size: 9.2pt, emph("s")))  // Utopia-Ita
  bl(68.3, 106.5, text(size: 10.4pt, raw(";")))  // F18
  bl(15.2, 118.5, text(size: 9.2pt, "}"))  // MathDesign
  bl(282.8, 184.8, text(size: 10.4pt, raw("LD")))  // F18
  bl(322.7, 224.1, text(size: 9.2pt, "φ"))  // MathDesign
  bl(277.4, 266.3, text(size: 10.4pt, raw("VAR:")))  // F18
  bl(290.7, 266.3, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(365.4, 267.4, text(size: 10.4pt, raw("INC")))  // F18
  bl(160.5, 97.1, text(size: 10.4pt, raw("<")))  // F18
  bl(120.4, 137.5, text(size: 10.4pt, raw("ADD")))  // F18
  bl(113.8, 180.0, text(size: 10.4pt, raw("CST:")))  // F18
  bl(127.2, 180.0, text(size: 9.2pt, "2"))  // Utopia-Reg
  bl(133.2, 180.0, text(size: 9.2pt, emph("N")))  // Utopia-Ita
})

#let fig-19-4 = fig(430.0, 400.0, {
  at(5.5, 236.3, rect(width: 164.9pt, height: 149.1pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(32.5, 250.3, 32.5, 239.4, head: false, pen: 0.54pt)
  sa(141.2, 250.3, 141.2, 239.4, head: false, pen: 0.54pt)
  sa(8.5, 250.6, 168.4, 250.6, head: false, pen: 0.54pt)
  sa(32.5, 261.8, 32.5, 250.9, head: false, pen: 0.54pt)
  sa(141.2, 261.8, 141.2, 250.9, head: false, pen: 0.54pt)
  sa(32.5, 272.8, 32.5, 261.8, head: false, pen: 0.54pt)
  sa(141.2, 272.8, 141.2, 261.8, head: false, pen: 0.54pt)
  sa(32.5, 283.8, 32.5, 272.8, head: false, pen: 0.54pt)
  sa(141.2, 283.8, 141.2, 272.8, head: false, pen: 0.54pt)
  sa(32.5, 294.7, 32.5, 283.8, head: false, pen: 0.54pt)
  sa(141.2, 294.7, 141.2, 283.8, head: false, pen: 0.54pt)
  sa(32.5, 305.7, 32.5, 294.7, head: false, pen: 0.54pt)
  sa(141.2, 305.7, 141.2, 294.7, head: false, pen: 0.54pt)
  sa(32.5, 316.6, 32.5, 305.7, head: false, pen: 0.54pt)
  sa(141.2, 316.6, 141.2, 305.7, head: false, pen: 0.54pt)
  sa(32.5, 327.6, 32.5, 316.6, head: false, pen: 0.54pt)
  sa(141.2, 327.6, 141.2, 316.6, head: false, pen: 0.54pt)
  sa(32.5, 338.5, 32.5, 327.6, head: false, pen: 0.54pt)
  sa(141.2, 338.5, 141.2, 327.6, head: false, pen: 0.54pt)
  sa(32.5, 349.5, 32.5, 338.5, head: false, pen: 0.54pt)
  sa(141.2, 349.5, 141.2, 338.5, head: false, pen: 0.54pt)
  sa(32.5, 360.5, 32.5, 349.5, head: false, pen: 0.54pt)
  sa(141.2, 360.5, 141.2, 349.5, head: false, pen: 0.54pt)
  sa(32.5, 371.4, 32.5, 360.5, head: false, pen: 0.54pt)
  sa(141.2, 371.4, 141.2, 360.5, head: false, pen: 0.54pt)
  sa(32.5, 382.4, 32.5, 371.4, head: false, pen: 0.54pt)
  sa(141.2, 382.4, 141.2, 371.4, head: false, pen: 0.54pt)
  at(40.9, 11.5, ellipse(width: 43.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(92.6, 23.1, 111.6, 23.1, head: false, pen: 0.54pt)
  at(147.9, 11.5, ellipse(width: 43.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(200.5, 23.1, 219.6, 23.1, head: false, pen: 0.54pt)
  at(289.7, 11.5, ellipse(width: 43.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(342.2, 23.1, 361.3, 23.1, head: false, pen: 0.54pt)
  at(251.4, 118.1, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(302.5, 129.7, 359.7, 129.7, head: false, pen: 0.54pt)
  at(202.9, 251.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(254.0, 262.9, 311.2, 262.9, head: false, pen: 0.54pt)
  at(202.9, 364.6, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(254.0, 376.2, 320.0, 376.2, head: false, pen: 0.54pt)
  cubic-arrow((175.8, 33.9), (198.1, 75.0), (218.4, 96.4), (257.1, 120.1), pen: 0.80pt, head: true)
  at(134.9, 65.2, rect(width: 105.1pt, height: 36.9pt, fill: luma(100%), stroke: none))
  sa(162.7, 83.3, 162.7, 72.4, head: false, pen: 0.54pt)
  sa(137.9, 83.6, 236.9, 83.6, head: false, pen: 0.54pt)
  sa(162.7, 94.8, 162.7, 83.9, head: false, pen: 0.54pt)
  cubic-arrow((310.4, 34.4), (307.5, 69.2), (300.1, 89.8), (281.0, 117.4), pen: 0.80pt, head: true)
  at(267.2, 60.3, rect(width: 105.1pt, height: 36.9pt, fill: luma(100%), stroke: none))
  sa(295.0, 78.5, 295.0, 67.5, head: false, pen: 0.54pt)
  sa(270.3, 78.8, 369.2, 78.8, head: false, pen: 0.54pt)
  sa(295.0, 90.0, 295.0, 79.0, head: false, pen: 0.54pt)
  cubic-arrow((271.6, 140.9), (267.8, 186.8), (258.0, 214.0), (232.5, 250.6), pen: 0.80pt, head: true)
  at(230.6, 174.1, rect(width: 100.2pt, height: 50.5pt, fill: luma(100%), stroke: none))
  sa(258.4, 188.1, 258.4, 177.2, head: false, pen: 0.54pt)
  sa(233.6, 188.4, 327.7, 188.4, head: false, pen: 0.54pt)
  sa(258.4, 199.6, 258.4, 188.7, head: false, pen: 0.54pt)
  sa(258.4, 210.6, 258.4, 199.6, head: false, pen: 0.54pt)
  sa(258.4, 221.6, 258.4, 210.6, head: false, pen: 0.54pt)
  cubic-arrow((66.6, 34.2), (99.7, 131.5), (135.5, 185.0), (211.8, 251.8), pen: 0.80pt, head: true)
  at(70.6, 136.1, rect(width: 105.1pt, height: 36.9pt, fill: luma(100%), stroke: none))
  sa(98.4, 154.3, 98.4, 143.3, head: false, pen: 0.54pt)
  sa(73.6, 154.6, 172.6, 154.6, head: false, pen: 0.54pt)
  sa(98.4, 165.8, 98.4, 154.8, head: false, pen: 0.54pt)
  sa(224.1, 274.1, 224.1, 363.1, head: true, pen: 0.80pt)
  at(226.5, 294.0, rect(width: 95.2pt, height: 50.5pt, fill: luma(100%), stroke: none))
  sa(254.3, 308.0, 254.3, 297.1, head: false, pen: 0.54pt)
  sa(229.6, 308.3, 318.7, 308.3, head: false, pen: 0.54pt)
  sa(254.3, 319.5, 254.3, 308.6, head: false, pen: 0.54pt)
  sa(254.3, 330.5, 254.3, 319.5, head: false, pen: 0.54pt)
  sa(254.3, 341.5, 254.3, 330.5, head: false, pen: 0.54pt)
  bl(45.9, 247.0, text(size: 8.2pt, "rule"))  // Utopia-Reg
  bl(154.8, 247.0, text(size: 8.2pt, "cost"))  // Utopia-Reg
  bl(17.1, 258.5, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 259.8, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(45.8, 258.5, text(size: 9.4pt, raw("imm")))  // F43
  bl(62.2, 258.5, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 258.5, text(size: 9.4pt, raw("CST")))  // F43
  bl(149.4, 258.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 269.5, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 270.8, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(45.8, 269.5, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 269.5, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 269.5, text(size: 9.4pt, raw("VAR")))  // F43
  bl(149.4, 269.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 280.5, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 281.7, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(45.8, 280.5, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 280.5, text(size: 8.2pt, "←"))  // MathDesign
  bl(78.5, 280.5, text(size: 9.4pt, raw("imm")))  // F43
  bl(149.4, 280.5, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 291.4, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 292.7, text(size: 5.5pt, "4"))  // Utopia-Reg
  bl(45.8, 291.4, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 291.4, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 291.4, text(size: 9.4pt, raw("SHL(reg,")))  // F43
  bl(125.3, 291.4, text(size: 9.4pt, raw("reg)")))  // F43
  bl(149.4, 291.4, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 302.4, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 303.6, text(size: 5.5pt, "5"))  // Utopia-Reg
  bl(45.8, 302.4, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 302.4, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 302.4, text(size: 9.4pt, raw("SHL(reg,")))  // F43
  bl(125.3, 302.4, text(size: 9.4pt, raw("imm)")))  // F43
  bl(149.4, 302.4, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 313.3, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 314.6, text(size: 5.5pt, "6"))  // Utopia-Reg
  bl(43.4, 313.3, text(size: 9.4pt, raw("t1")))  // F43
  bl(62.2, 313.3, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 313.3, text(size: 9.4pt, raw("SHL(reg,")))  // F43
  bl(125.3, 313.3, text(size: 9.4pt, raw("imm)")))  // F43
  bl(149.4, 313.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 324.3, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 325.5, text(size: 5.5pt, "7"))  // Utopia-Reg
  bl(45.8, 324.3, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 324.3, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 324.3, text(size: 9.4pt, raw("ADD(reg,")))  // F43
  bl(125.3, 324.3, text(size: 9.4pt, raw("reg)")))  // F43
  bl(149.4, 324.3, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 335.3, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 336.5, text(size: 5.5pt, "8"))  // Utopia-Reg
  bl(43.4, 335.3, text(size: 9.4pt, raw("t2")))  // F43
  bl(62.2, 335.3, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 335.3, text(size: 9.4pt, raw("ADD(reg,")))  // F43
  bl(122.8, 335.3, text(size: 9.4pt, raw("t1)")))  // F43
  bl(149.4, 335.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 346.2, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(21.6, 347.5, text(size: 5.5pt, "9"))  // Utopia-Reg
  bl(43.4, 346.2, text(size: 9.4pt, raw("t3")))  // F43
  bl(62.2, 346.2, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 346.2, text(size: 9.4pt, raw("ADD(reg,")))  // F43
  bl(125.3, 346.2, text(size: 9.4pt, raw("reg)")))  // F43
  bl(149.4, 346.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(17.1, 357.2, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(23.1, 358.4, text(size: 5.5pt, "10"))  // Utopia-Reg
  bl(45.8, 357.2, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 357.2, text(size: 8.2pt, "←"))  // MathDesign
  bl(90.8, 357.2, text(size: 9.4pt, raw("LDW(reg)")))  // F43
  bl(149.4, 357.2, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 368.1, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(23.1, 369.4, text(size: 5.5pt, "11"))  // Utopia-Reg
  bl(45.8, 368.1, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 368.1, text(size: 8.2pt, "←"))  // MathDesign
  bl(88.4, 368.1, text(size: 9.4pt, raw("LDW(t2)")))  // F43
  bl(149.4, 368.1, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(17.1, 379.1, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(23.1, 380.3, text(size: 5.5pt, "12"))  // Utopia-Reg
  bl(45.8, 379.1, text(size: 9.4pt, raw("reg")))  // F43
  bl(62.2, 379.1, text(size: 8.2pt, "←"))  // MathDesign
  bl(88.4, 379.1, text(size: 9.4pt, raw("LDW(t3)")))  // F43
  bl(149.4, 379.1, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(62.7, 25.7, text(size: 9.4pt, raw("VAR:a")))  // F43
  bl(100.2, 19.6, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("R")))  // Utopia-Ita
  bl(104.7, 20.8, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(86.2, 30.5, text(size: 8.2pt, "("))  // MathDesign
  bl(102.1, 30.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(117.9, 30.5, text(size: 8.2pt, ")"))  // MathDesign
  bl(169.6, 25.7, text(size: 9.4pt, raw("VAR:i")))  // F43
  bl(208.1, 19.6, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("R")))  // Utopia-Ita
  bl(212.6, 20.8, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(194.2, 30.5, text(size: 8.2pt, "("))  // MathDesign
  bl(210.0, 30.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(225.9, 30.5, text(size: 8.2pt, ")"))  // MathDesign
  bl(311.4, 25.7, text(size: 9.4pt, raw("CST:2")))  // F43
  bl(349.8, 19.6, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("R")))  // Utopia-Ita
  bl(354.4, 20.8, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1"))  // Utopia-Reg
  bl(335.9, 30.5, text(size: 8.2pt, "("))  // MathDesign
  bl(351.8, 30.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(367.6, 30.5, text(size: 8.2pt, ")"))  // MathDesign
  bl(272.6, 132.3, text(size: 9.4pt, raw("SHL")))  // F43
  bl(310.1, 126.1, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(314.6, 127.4, text(size: 5.5pt, "4"))  // Utopia-Reg
  bl(329.2, 126.1, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(333.7, 127.4, text(size: 5.5pt, "5"))  // Utopia-Reg
  bl(348.2, 126.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("R")))  // Utopia-Ita
  bl(352.7, 127.4, text(size: 5.5pt, fill: rgb("#ff4d4d"), "6"))  // Utopia-Reg
  bl(296.2, 137.1, text(size: 8.2pt, "("))  // MathDesign
  bl(312.0, 137.1, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(331.1, 137.1, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(350.2, 137.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(366.0, 137.1, text(size: 8.2pt, ")"))  // MathDesign
  bl(224.1, 265.5, text(size: 9.4pt, raw("ADD")))  // F43
  bl(261.6, 259.3, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(266.1, 260.5, text(size: 5.5pt, "7"))  // Utopia-Reg
  bl(280.7, 259.3, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("R")))  // Utopia-Ita
  bl(285.2, 260.5, text(size: 5.5pt, fill: rgb("#ff4d4d"), "8"))  // Utopia-Reg
  bl(299.8, 259.3, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(304.3, 260.5, text(size: 5.5pt, "9"))  // Utopia-Reg
  bl(247.7, 270.3, text(size: 8.2pt, "("))  // MathDesign
  bl(263.5, 270.3, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(282.6, 270.3, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(301.7, 270.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(317.5, 270.3, text(size: 8.2pt, ")"))  // MathDesign
  bl(224.1, 378.8, text(size: 9.4pt, raw("LDW")))  // F43
  bl(261.6, 372.7, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(267.6, 373.9, text(size: 5.5pt, "10"))  // Utopia-Reg
  bl(283.6, 372.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("R")))  // Utopia-Ita
  bl(289.6, 373.9, text(size: 5.5pt, fill: rgb("#ff4d4d"), "11"))  // Utopia-Reg
  bl(305.6, 372.7, text(size: 8.2pt, emph("R")))  // Utopia-Ita
  bl(311.6, 373.9, text(size: 5.5pt, "12"))  // Utopia-Reg
  bl(247.7, 383.6, text(size: 8.2pt, "("))  // MathDesign
  bl(265.0, 383.6, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(287.0, 383.6, text(size: 8.2pt, fill: rgb("#ff4d4d"), "1"))  // Utopia-Reg
  bl(309.0, 383.6, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(326.3, 383.6, text(size: 8.2pt, ")"))  // MathDesign
  bl(155.5, 80.0, text(size: 8.2pt, "↱"))  // MathDesign
  bl(175.0, 80.0, text(size: 9.4pt, raw("reg")))  // F43
  bl(199.7, 80.0, text(size: 9.4pt, raw("reg")))  // F43
  bl(224.5, 80.0, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("reg")))  // F43
  bl(150.3, 91.5, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("reg")))  // F43
  bl(175.0, 91.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(199.8, 91.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(224.5, 91.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(287.9, 75.2, text(size: 8.2pt, "↱"))  // MathDesign
  bl(307.4, 75.2, text(size: 9.4pt, raw("reg")))  // F43
  bl(332.1, 75.2, text(size: 9.4pt, raw("imm")))  // F43
  bl(356.8, 75.2, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("imm")))  // F43
  bl(282.6, 86.7, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("imm")))  // F43
  bl(307.4, 86.7, text(size: 8.2pt, "1"))  // Utopia-Reg
  bl(332.1, 86.7, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(356.9, 86.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(251.2, 184.9, text(size: 8.2pt, "↱"))  // MathDesign
  bl(270.7, 184.9, text(size: 9.4pt, raw("reg")))  // F43
  bl(293.0, 184.9, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("t1")))  // F43
  bl(315.3, 184.9, text(size: 9.4pt, raw("reg")))  // F43
  bl(246.0, 196.4, text(size: 9.4pt, raw("reg")))  // F43
  bl(270.8, 196.4, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(293.0, 196.4, text(size: 8.2pt, "∞"))  // MathDesign
  bl(315.3, 196.4, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(246.0, 207.3, text(size: 9.4pt, raw("reg")))  // F43
  bl(270.8, 207.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(293.0, 207.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(315.3, 207.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(248.5, 218.3, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("t1")))  // F43
  bl(270.8, 218.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(293.0, 218.3, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(315.3, 218.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(91.2, 151.0, text(size: 8.2pt, "↱"))  // MathDesign
  bl(110.7, 151.0, text(size: 9.4pt, raw("reg")))  // F43
  bl(135.5, 151.0, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("reg")))  // F43
  bl(160.2, 151.0, text(size: 9.4pt, raw("reg")))  // F43
  bl(86.0, 162.5, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("reg")))  // F43
  bl(110.8, 162.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(135.5, 162.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(160.2, 162.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(247.2, 304.8, text(size: 8.2pt, "↱"))  // MathDesign
  bl(266.7, 304.8, text(size: 9.4pt, raw("reg")))  // F43
  bl(289.0, 304.8, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("t2")))  // F43
  bl(308.8, 304.8, text(size: 9.4pt, raw("t3")))  // F43
  bl(241.9, 316.3, text(size: 9.4pt, raw("reg")))  // F43
  bl(266.7, 316.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(289.0, 316.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(308.8, 316.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(244.4, 327.2, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("t2")))  // F43
  bl(266.7, 327.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(289.0, 327.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(308.8, 327.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(244.4, 338.2, text(size: 9.4pt, raw("t3")))  // F43
  bl(266.7, 338.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(289.0, 338.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(308.8, 338.2, text(size: 8.2pt, "0"))  // Utopia-Reg
})

#let fig-19-5 = fig(430.0, 186.0, {
  at(59.9, 114.6, rect(width: 111.7pt, height: 39.0pt, fill: luma(60%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(68.1, 122.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(121.0, 122.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(199.4, 114.6, rect(width: 111.7pt, height: 39.0pt, fill: luma(60%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(207.6, 122.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(260.5, 122.8, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(115.5, 41.0, rect(width: 111.7pt, height: 39.0pt, fill: luma(60%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(123.7, 49.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(176.5, 49.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(143.1, 6.7, ellipse(width: 56.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(163.7, 134.1, 206.6, 134.1, head: true, pen: 0.40pt)
  cubic-arrow((274.5, 123.2), (257.1, 96.4), (242.1, 82.9), (214.4, 68.7), pen: 0.40pt, head: true)
  cubic-arrow((132.7, 70.1), (112.7, 86.1), (103.2, 99.0), (94.2, 122.1), pen: 0.40pt, head: true)
  cubic-arrow((124.1, 165.6), (129.6, 158.1), (132.4, 153.6), (136.2, 146.0), pen: 0.40pt, head: true)
  cubic-arrow((107.5, 165.6), (101.9, 158.1), (99.2, 153.6), (95.3, 146.0), pen: 0.40pt, head: true)
  cubic-arrow((247.0, 165.6), (241.5, 158.1), (238.7, 153.6), (234.9, 146.0), pen: 0.40pt, head: true)
  cubic-arrow((263.6, 165.6), (269.1, 158.1), (271.9, 153.6), (275.7, 146.0), pen: 0.40pt, head: true)
  cubic-arrow((163.1, 29.0), (157.5, 36.5), (154.7, 41.0), (150.9, 48.7), pen: 0.40pt, head: true)
  cubic-arrow((179.7, 29.0), (185.2, 36.5), (188.0, 41.0), (191.8, 48.7), pen: 0.40pt, head: true)
  bl(35.0, 31.0, text(size: 9.2pt, "∗"))  // MathDesign
  bl(39.9, 31.0, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(48.8, 31.0, text(size: 9.2pt, "="))  // MathDesign
  bl(55.0, 31.0, text(size: 9.2pt, emph("r")))  // Utopia-Ita
  bl(62.5, 31.0, text(size: 9.2pt, "+"))  // MathDesign
  bl(71.6, 31.0, text(size: 9.2pt, "1;"))  // Utopia-Reg
  bl(35.0, 42.9, text(size: 9.2pt, "∗"))  // MathDesign
  bl(39.5, 42.9, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(46.9, 42.9, text(size: 9.2pt, "="))  // MathDesign
  bl(55.3, 42.9, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(63.5, 42.9, text(size: 9.2pt, "+"))  // MathDesign
  bl(72.5, 42.9, text(size: 9.2pt, "1;"))  // Utopia-Reg
  bl(35.0, 54.9, text(size: 9.2pt, "∗"))  // MathDesign
  bl(39.0, 54.9, text(size: 9.2pt, emph("r")))  // Utopia-Ita
  bl(47.4, 54.9, text(size: 9.2pt, "="))  // MathDesign
  bl(54.1, 54.9, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(62.1, 54.9, text(size: 9.2pt, "+"))  // MathDesign
  bl(71.0, 54.9, text(size: 9.2pt, "1;"))  // Utopia-Reg
  bl(89.3, 137.3, text(size: 10.4pt, raw("ST")))  // F41
  bl(142.2, 137.3, text(size: 10.4pt, raw("INC")))  // F41
  bl(228.8, 137.3, text(size: 10.4pt, raw("ST")))  // F41
  bl(281.7, 137.3, text(size: 10.4pt, raw("INC")))  // F41
  bl(144.9, 63.7, text(size: 10.4pt, raw("INC")))  // F41
  bl(197.8, 63.7, text(size: 10.4pt, raw("ST")))  // F41
  bl(110.1, 178.7, text(size: 10.4pt, raw("VAR:")))  // F41
  bl(128.9, 178.7, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(250.0, 179.8, text(size: 10.4pt, raw("VAR:")))  // F41
  bl(268.3, 179.8, text(size: 9.2pt, emph("r")))  // Utopia-Ita
  bl(165.4, 20.1, text(size: 10.4pt, raw("VAR:")))  // F41
  bl(184.5, 20.1, text(size: 9.2pt, emph("p")))  // Utopia-Ita
})

#let fig-19-6 = fig(625.0, 525.0, {
  at(243.9, 184.9, rect(width: 130.7pt, height: 40.4pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(245.9, 199.1, 372.7, 199.1, head: false, pen: 0.54pt)
  at(101.0, 279.5, rect(width: 130.7pt, height: 40.4pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(103.0, 293.7, 229.8, 293.7, head: false, pen: 0.54pt)
  at(386.8, 279.5, rect(width: 130.7pt, height: 40.4pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(388.8, 293.7, 515.6, 293.7, head: false, pen: 0.54pt)
  at(120.0, 430.5, rect(width: 126.9pt, height: 65.0pt, fill: luma(60%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(131.1, 438.7, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(127.9, 463.1, rect(width: 30.6pt, height: 24.5pt, fill: luma(100%), stroke: none, radius: 3pt))
  sa(128.9, 475.3, 157.5, 475.3, head: false, pen: 0.54pt)
  at(184.0, 438.7, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(208.3, 463.1, rect(width: 30.6pt, height: 24.5pt, fill: luma(100%), stroke: none, radius: 3pt))
  sa(209.3, 475.3, 237.9, 475.3, head: false, pen: 0.54pt)
  at(370.9, 430.0, rect(width: 128.6pt, height: 66.0pt, fill: luma(60%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(382.0, 438.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(378.9, 462.6, rect(width: 30.6pt, height: 24.5pt, fill: luma(100%), stroke: none, radius: 3pt))
  sa(379.9, 474.8, 408.4, 474.8, head: false, pen: 0.54pt)
  at(434.9, 438.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(457.6, 461.6, rect(width: 33.9pt, height: 26.4pt, fill: luma(100%), stroke: none, radius: 3pt))
  sa(458.5, 474.8, 490.5, 474.8, head: false, pen: 0.54pt)
  at(248.7, 36.1, rect(width: 121.1pt, height: 66.0pt, fill: luma(60%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(256.9, 44.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(270.4, 67.6, rect(width: 33.9pt, height: 26.4pt, fill: luma(100%), stroke: none, radius: 3pt))
  sa(271.4, 80.9, 303.3, 80.9, head: false, pen: 0.54pt)
  at(319.1, 44.2, ellipse(width: 42.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(314.3, 67.6, rect(width: 33.9pt, height: 26.4pt, fill: luma(100%), stroke: none, radius: 3pt))
  sa(315.3, 80.9, 347.2, 80.9, head: false, pen: 0.54pt)
  at(155.6, 502.7, ellipse(width: 55.7pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(408.0, 502.7, ellipse(width: 54.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(281.0, 6.7, ellipse(width: 56.5pt, height: 22.7pt, fill: rgb("#d9d9ff"), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(187.3, 502.7, 201.1, 462.2, head: true, pen: 0.40pt)
  sa(177.9, 502.7, 158.1, 461.9, head: true, pen: 0.40pt)
  sa(429.6, 502.8, 409.2, 461.4, head: true, pen: 0.40pt)
  sa(438.9, 502.6, 452.2, 461.7, head: true, pen: 0.40pt)
  sa(300.2, 28.9, 287.4, 44.3, head: true, pen: 0.40pt)
  sa(318.4, 28.9, 331.2, 44.3, head: true, pen: 0.40pt)
  sa(226.7, 450.0, 381.0, 449.5, head: true, pen: 0.40pt)
  at(271.9, 430.0, rect(width: 64.8pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(297.1, 444.0, 297.1, 433.1, head: false, pen: 0.54pt)
  sa(274.9, 444.3, 333.6, 444.3, head: false, pen: 0.54pt)
  sa(297.1, 455.5, 297.1, 444.6, head: false, pen: 0.54pt)
  sa(297.1, 466.5, 297.1, 455.5, head: false, pen: 0.54pt)
  cubic-arrow((477.7, 449.5), (614.9, 381.5), (482.1, 123.6), (362.6, 55.9), pen: 0.40pt, head: true)
  at(437.4, 144.8, rect(width: 64.8pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(462.7, 158.8, 462.7, 147.9, head: false, pen: 0.54pt)
  sa(440.5, 159.1, 499.2, 159.1, head: false, pen: 0.54pt)
  sa(462.7, 170.3, 462.7, 159.4, head: false, pen: 0.54pt)
  sa(462.7, 181.3, 462.7, 170.3, head: false, pen: 0.54pt)
  cubic-arrow((256.7, 55.5), (136.4, 123.6), (5.0, 382.0), (130.2, 449.6), pen: 0.40pt, head: true)
  at(116.3, 144.9, rect(width: 64.8pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(141.6, 158.9, 141.6, 147.9, head: false, pen: 0.54pt)
  sa(119.4, 159.2, 178.1, 159.2, head: false, pen: 0.54pt)
  sa(141.6, 170.4, 141.6, 159.4, head: false, pen: 0.54pt)
  sa(141.6, 181.4, 141.6, 170.4, head: false, pen: 0.54pt)
  sa(232.0, 299.7, 385.8, 299.7, head: true, pen: 0.40pt)
  at(256.0, 269.0, rect(width: 106.6pt, height: 61.4pt, fill: luma(100%), stroke: none))
  sa(283.8, 283.0, 283.8, 272.0, head: false, pen: 0.54pt)
  sa(259.0, 283.3, 359.5, 283.3, head: false, pen: 0.54pt)
  sa(283.8, 294.5, 283.8, 283.5, head: false, pen: 0.54pt)
  sa(283.8, 305.5, 283.8, 294.5, head: false, pen: 0.54pt)
  sa(283.8, 316.4, 283.8, 305.5, head: false, pen: 0.54pt)
  sa(283.8, 327.4, 283.8, 316.4, head: false, pen: 0.54pt)
  cubic-arrow((460.6, 279.3), (466.0, 244.2), (431.6, 214.4), (375.6, 205.2), pen: 0.40pt, head: true)
  at(387.7, 201.8, rect(width: 106.6pt, height: 61.4pt, fill: luma(100%), stroke: none))
  sa(415.5, 215.8, 415.5, 204.8, head: false, pen: 0.54pt)
  sa(390.8, 216.1, 491.3, 216.1, head: false, pen: 0.54pt)
  sa(415.5, 227.3, 415.5, 216.3, head: false, pen: 0.54pt)
  sa(415.5, 238.3, 415.5, 227.3, head: false, pen: 0.54pt)
  sa(415.5, 249.2, 415.5, 238.3, head: false, pen: 0.54pt)
  sa(415.5, 260.2, 415.5, 249.2, head: false, pen: 0.54pt)
  cubic-arrow((243.7, 205.1), (187.0, 214.4), (152.6, 244.2), (157.9, 278.5), pen: 0.40pt, head: true)
  at(124.2, 201.8, rect(width: 106.6pt, height: 61.4pt, fill: luma(100%), stroke: none))
  sa(152.1, 215.8, 152.1, 204.8, head: false, pen: 0.54pt)
  sa(127.3, 216.1, 227.8, 216.1, head: false, pen: 0.54pt)
  sa(152.1, 227.3, 152.1, 216.3, head: false, pen: 0.54pt)
  sa(152.1, 238.3, 152.1, 227.3, head: false, pen: 0.54pt)
  sa(152.1, 249.2, 152.1, 238.3, head: false, pen: 0.54pt)
  sa(152.1, 260.2, 152.1, 249.2, head: false, pen: 0.54pt)
  cubic-arrow((270.6, 66.4), (236.4, 107.9), (240.6, 146.2), (283.0, 184.2), pen: 0.40pt, head: true)
  at(196.1, 106.9, rect(width: 104.1pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(221.4, 120.9, 221.4, 110.0, head: false, pen: 0.54pt)
  sa(199.2, 121.2, 297.1, 121.2, head: false, pen: 0.54pt)
  sa(221.4, 132.4, 221.4, 121.5, head: false, pen: 0.54pt)
  sa(221.4, 143.4, 221.4, 132.4, head: false, pen: 0.54pt)
  cubic-arrow((348.0, 66.4), (382.2, 107.9), (377.9, 146.2), (335.6, 184.2), pen: 0.40pt, head: true)
  at(318.4, 106.9, rect(width: 104.1pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(343.6, 120.9, 343.6, 110.0, head: false, pen: 0.54pt)
  sa(321.4, 121.2, 419.4, 121.2, head: false, pen: 0.54pt)
  sa(343.6, 132.4, 343.6, 121.5, head: false, pen: 0.54pt)
  sa(343.6, 143.4, 343.6, 132.4, head: false, pen: 0.54pt)
  cubic-arrow((215.5, 439.9), (262.6, 402.4), (258.4, 354.4), (205.9, 320.5), pen: 0.40pt, head: true)
  at(195.9, 359.1, rect(width: 104.1pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(221.2, 373.1, 221.2, 362.1, head: false, pen: 0.54pt)
  sa(199.0, 373.3, 296.9, 373.3, head: false, pen: 0.54pt)
  sa(221.2, 384.6, 221.2, 373.6, head: false, pen: 0.54pt)
  sa(221.2, 395.5, 221.2, 384.6, head: false, pen: 0.54pt)
  cubic-arrow((148.4, 438.7), (131.0, 393.4), (132.6, 364.5), (154.9, 320.8), pen: 0.40pt, head: true)
  at(84.8, 359.3, rect(width: 104.1pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(110.0, 373.3, 110.0, 362.4, head: false, pen: 0.54pt)
  sa(87.8, 373.6, 185.8, 373.6, head: false, pen: 0.54pt)
  sa(110.0, 384.8, 110.0, 373.9, head: false, pen: 0.54pt)
  sa(110.0, 395.8, 110.0, 384.8, head: false, pen: 0.54pt)
  cubic-arrow((460.9, 438.3), (481.1, 393.8), (481.4, 364.7), (462.2, 320.8), pen: 0.40pt, head: true)
  at(424.3, 359.5, rect(width: 104.1pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(449.5, 373.5, 449.5, 362.5, head: false, pen: 0.54pt)
  sa(427.3, 373.7, 525.3, 373.7, head: false, pen: 0.54pt)
  sa(449.5, 385.0, 449.5, 374.0, head: false, pen: 0.54pt)
  sa(449.5, 395.9, 449.5, 385.0, head: false, pen: 0.54pt)
  cubic-arrow((393.8, 439.2), (348.9, 401.1), (355.5, 353.2), (409.4, 320.5), pen: 0.40pt, head: true)
  at(312.6, 358.0, rect(width: 104.1pt, height: 39.5pt, fill: luma(100%), stroke: none))
  sa(337.8, 372.0, 337.8, 361.1, head: false, pen: 0.54pt)
  sa(315.6, 372.3, 413.6, 372.3, head: false, pen: 0.54pt)
  sa(337.8, 383.5, 337.8, 372.6, head: false, pen: 0.54pt)
  sa(337.8, 394.5, 337.8, 383.5, head: false, pen: 0.54pt)
  bl(309.3, 195.3, text(size: 9.2pt, [7：实例 $chevron.l 2, 1 chevron.r$]))
  bl(272.1, 207.8, text(size: 10.4pt, raw("off")))  // F41
  bl(295.7, 207.8, text(size: 10.4pt, raw("on")))  // F41
  bl(302.9, 209.2, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(320.5, 207.8, text(size: 10.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F41
  bl(327.7, 209.2, text(size: 6.4pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(345.3, 207.8, text(size: 10.4pt, raw("on")))  // F41
  bl(352.5, 209.2, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(252.4, 219.7, text(size: 9.2pt, "("))  // MathDesign
  bl(272.1, 219.7, text(size: 9.2pt, "0"))  // Utopia-Reg
  bl(297.0, 219.7, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(321.9, 219.7, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("k")))  // Utopia-Ita
  bl(346.7, 219.7, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(366.2, 219.7, text(size: 9.2pt, ")"))  // MathDesign
  bl(166.4, 289.9, text(size: 9.2pt, [8：实例 $chevron.l 3, 4 chevron.r$]))
  bl(129.2, 302.4, text(size: 10.4pt, raw("off")))  // F41
  bl(152.8, 302.4, text(size: 10.4pt, raw("on")))  // F41
  bl(160.0, 303.8, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(177.6, 302.4, text(size: 10.4pt, raw("on")))  // F41
  bl(184.8, 303.8, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(202.4, 302.4, text(size: 10.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F41
  bl(209.6, 303.8, text(size: 6.4pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(109.5, 314.3, text(size: 9.2pt, "("))  // MathDesign
  bl(129.2, 314.3, text(size: 9.2pt, "0"))  // Utopia-Reg
  bl(154.1, 314.3, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(179.0, 314.3, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(203.8, 314.3, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("k")))  // Utopia-Ita
  bl(223.3, 314.3, text(size: 9.2pt, ")"))  // MathDesign
  bl(452.2, 289.9, text(size: 9.2pt, [9：实例 $chevron.l 5, 6 chevron.r$]))
  bl(415.0, 302.4, text(size: 10.4pt, fill: rgb("#ff4d4d"), raw("off")))  // F41
  bl(438.6, 302.4, text(size: 10.4pt, raw("on")))  // F41
  bl(445.8, 303.8, text(size: 6.4pt, "1"))  // Utopia-Reg
  bl(463.4, 302.4, text(size: 10.4pt, raw("on")))  // F41
  bl(470.6, 303.8, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(488.2, 302.4, text(size: 10.4pt, raw("on")))  // F41
  bl(495.4, 303.8, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(395.3, 314.3, text(size: 9.2pt, "("))  // MathDesign
  bl(415.0, 314.3, text(size: 9.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(439.9, 314.3, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(464.8, 314.3, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(489.6, 314.3, text(size: 9.2pt, emph("k")))  // Utopia-Ita
  bl(509.1, 314.3, text(size: 9.2pt, ")"))  // MathDesign
  bl(145.6, 453.1, text(size: 9.2pt, "3:"))  // Utopia-Reg
  bl(156.0, 453.1, text(size: 10.4pt, raw("ST")))  // F41
  bl(131.6, 471.7, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(134.9, 473.0, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(147.7, 471.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(153.2, 473.0, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,1"))  // Utopia-Reg
  bl(130.3, 483.2, text(size: 8.2pt, "("))  // MathDesign
  bl(134.7, 483.2, text(size: 8.2pt, "2"))  // Utopia-Reg
  bl(149.0, 483.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("M")))  // Utopia-Ita
  bl(155.1, 483.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(195.8, 453.1, text(size: 9.2pt, "4:"))  // Utopia-Reg
  bl(208.9, 453.1, text(size: 10.4pt, raw("INC")))  // F41
  bl(212.0, 471.7, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(215.3, 473.0, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(228.1, 471.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(233.6, 473.0, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,2"))  // Utopia-Reg
  bl(210.7, 483.2, text(size: 8.2pt, "("))  // MathDesign
  bl(215.1, 483.2, text(size: 8.2pt, "2"))  // Utopia-Reg
  bl(229.4, 483.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("M")))  // Utopia-Ita
  bl(235.5, 483.2, text(size: 8.2pt, ")"))  // MathDesign
  bl(396.6, 452.6, text(size: 9.2pt, "5:"))  // Utopia-Reg
  bl(406.9, 452.6, text(size: 10.4pt, raw("ST")))  // F41
  bl(382.5, 471.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(385.9, 472.5, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(398.6, 471.2, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(404.2, 472.5, text(size: 5.5pt, "1,1"))  // Utopia-Reg
  bl(381.2, 482.7, text(size: 8.2pt, "("))  // MathDesign
  bl(385.7, 482.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(399.9, 482.7, text(size: 8.2pt, emph("M")))  // Utopia-Ita
  bl(406.1, 482.7, text(size: 8.2pt, ")"))  // MathDesign
  bl(446.7, 452.6, text(size: 9.2pt, "6:"))  // Utopia-Reg
  bl(459.8, 452.6, text(size: 10.4pt, raw("INC")))  // F41
  bl(461.4, 470.9, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(465.2, 472.3, text(size: 6.4pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(479.4, 470.9, text(size: 9.2pt, emph("P")))  // Utopia-Ita
  bl(485.7, 472.3, text(size: 6.4pt, "1,2"))  // Utopia-Reg
  bl(460.2, 483.4, text(size: 9.2pt, "("))  // MathDesign
  bl(465.1, 483.4, text(size: 9.2pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(480.9, 483.4, text(size: 9.2pt, emph("M")))  // Utopia-Ita
  bl(487.8, 483.4, text(size: 9.2pt, ")"))  // MathDesign
  bl(268.7, 58.7, text(size: 9.2pt, "1:"))  // Utopia-Reg
  bl(281.8, 58.7, text(size: 10.4pt, raw("INC")))  // F41
  bl(274.2, 77.0, text(size: 9.2pt, emph("P")))  // Utopia-Ita
  bl(278.0, 78.4, text(size: 6.4pt, "3"))  // Utopia-Reg
  bl(292.2, 77.0, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(298.6, 78.4, text(size: 6.4pt, fill: rgb("#ff4d4d"), "1,2"))  // Utopia-Reg
  bl(273.0, 89.5, text(size: 9.2pt, "("))  // MathDesign
  bl(277.9, 89.5, text(size: 9.2pt, "2"))  // Utopia-Reg
  bl(293.7, 89.5, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("M")))  // Utopia-Ita
  bl(300.6, 89.5, text(size: 9.2pt, ")"))  // MathDesign
  bl(333.6, 58.7, text(size: 9.2pt, "2:"))  // Utopia-Reg
  bl(344.0, 58.7, text(size: 10.4pt, raw("ST")))  // F41
  bl(318.1, 77.0, text(size: 9.2pt, emph("P")))  // Utopia-Ita
  bl(321.9, 78.4, text(size: 6.4pt, "2"))  // Utopia-Reg
  bl(336.1, 77.0, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(342.5, 78.4, text(size: 6.4pt, fill: rgb("#ff4d4d"), "1,1"))  // Utopia-Reg
  bl(316.9, 89.5, text(size: 9.2pt, "("))  // MathDesign
  bl(321.8, 89.5, text(size: 9.2pt, "2"))  // Utopia-Reg
  bl(337.6, 89.5, text(size: 9.2pt, fill: rgb("#ff4d4d"), emph("M")))  // Utopia-Ita
  bl(344.5, 89.5, text(size: 9.2pt, ")"))  // MathDesign
  bl(177.7, 516.1, text(size: 10.4pt, raw("VAR:")))  // F41
  bl(196.5, 516.1, text(size: 9.2pt, emph("q")))  // Utopia-Ita
  bl(429.9, 517.2, text(size: 10.4pt, raw("VAR:")))  // F41
  bl(448.2, 517.2, text(size: 9.2pt, emph("r")))  // Utopia-Ita
  bl(303.3, 20.1, text(size: 10.4pt, raw("VAR:")))  // F41
  bl(322.4, 20.1, text(size: 9.2pt, emph("p")))  // Utopia-Ita
  bl(290.0, 440.7, text(size: 8.2pt, "↱"))  // MathDesign
  bl(307.0, 440.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(310.4, 442.0, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(319.0, 440.7, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(324.5, 442.0, text(size: 5.5pt, "1,1"))  // Utopia-Reg
  bl(286.8, 452.2, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(290.2, 453.5, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(304.3, 452.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(322.5, 452.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(282.4, 463.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(288.0, 464.4, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,2"))  // Utopia-Reg
  bl(304.3, 463.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(322.5, 463.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(455.5, 155.5, text(size: 8.2pt, "↱"))  // MathDesign
  bl(472.6, 155.5, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(475.9, 156.8, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(484.5, 155.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(490.1, 156.8, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,1"))  // Utopia-Reg
  bl(452.4, 167.0, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(455.7, 168.3, text(size: 5.5pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(469.8, 167.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(488.1, 167.0, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(448.0, 178.0, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(453.6, 179.2, text(size: 5.5pt, "1,2"))  // Utopia-Reg
  bl(469.8, 178.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(488.1, 178.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(134.4, 155.6, text(size: 8.2pt, "↱"))  // MathDesign
  bl(151.5, 155.6, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(154.9, 156.9, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(163.4, 155.6, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(169.0, 156.9, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,1"))  // Utopia-Reg
  bl(131.3, 167.1, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(134.7, 168.4, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(148.8, 167.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(167.0, 167.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(126.9, 178.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(132.5, 179.3, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,2"))  // Utopia-Reg
  bl(148.8, 178.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(167.0, 178.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(276.6, 279.7, text(size: 8.2pt, "↱"))  // MathDesign
  bl(296.1, 279.7, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("off")))  // F63
  bl(311.7, 279.7, text(size: 9.4pt, raw("on")))  // F63
  bl(318.1, 281.0, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(329.7, 279.7, text(size: 9.4pt, raw("on")))  // F63
  bl(336.1, 281.0, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(346.2, 279.7, text(size: 9.4pt, raw("on")))  // F63
  bl(352.6, 281.0, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(271.4, 291.2, text(size: 9.4pt, raw("off")))  // F63
  bl(292.0, 291.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(309.3, 291.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(327.3, 291.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(347.9, 291.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(270.5, 302.2, text(size: 9.4pt, raw("on")))  // F63
  bl(276.8, 303.4, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(292.0, 302.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(309.3, 302.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(327.3, 302.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(347.9, 302.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(270.5, 313.1, text(size: 9.4pt, raw("on")))  // F63
  bl(276.8, 314.4, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(292.0, 313.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(309.3, 313.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(327.3, 313.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(347.9, 313.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(270.5, 324.1, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(276.8, 325.3, text(size: 5.5pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(292.0, 324.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(309.3, 324.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(327.3, 324.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(347.9, 324.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(408.4, 212.5, text(size: 8.2pt, "↱"))  // MathDesign
  bl(427.9, 212.5, text(size: 9.4pt, raw("off")))  // F63
  bl(443.4, 212.5, text(size: 9.4pt, raw("on")))  // F63
  bl(449.8, 213.8, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(461.4, 212.5, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(467.8, 213.8, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(477.9, 212.5, text(size: 9.4pt, raw("on")))  // F63
  bl(484.3, 213.8, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(403.1, 224.0, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("off")))  // F63
  bl(423.8, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(441.0, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(459.0, 224.0, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(479.7, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(402.2, 235.0, text(size: 9.4pt, raw("on")))  // F63
  bl(408.6, 236.2, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(423.8, 235.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(441.0, 235.0, text(size: 8.2pt, "∞"))  // MathDesign
  bl(459.0, 235.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(479.7, 235.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(402.2, 245.9, text(size: 9.4pt, raw("on")))  // F63
  bl(408.6, 247.2, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(423.8, 245.9, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(441.0, 245.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(459.0, 245.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(479.7, 245.9, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(402.2, 256.9, text(size: 9.4pt, raw("on")))  // F63
  bl(408.6, 258.1, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(423.8, 256.9, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(441.0, 256.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(459.0, 256.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(479.7, 256.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(144.9, 212.5, text(size: 8.2pt, "↱"))  // MathDesign
  bl(164.4, 212.5, text(size: 9.4pt, raw("off")))  // F63
  bl(179.9, 212.5, text(size: 9.4pt, raw("on")))  // F63
  bl(186.4, 213.8, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(198.0, 212.5, text(size: 9.4pt, raw("on")))  // F63
  bl(204.4, 213.8, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(214.5, 212.5, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(220.9, 213.8, text(size: 5.5pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(139.7, 224.0, text(size: 9.4pt, raw("off")))  // F63
  bl(160.3, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(177.6, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(195.6, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(216.2, 224.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(138.7, 235.0, text(size: 9.4pt, raw("on")))  // F63
  bl(145.1, 236.2, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(160.3, 235.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(177.6, 235.0, text(size: 8.2pt, "∞"))  // MathDesign
  bl(195.6, 235.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(216.2, 235.0, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(138.7, 245.9, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(145.1, 247.2, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(160.3, 245.9, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(177.6, 245.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(195.6, 245.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(216.2, 245.9, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(138.7, 256.9, text(size: 9.4pt, raw("on")))  // F63
  bl(145.1, 258.1, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(160.3, 256.9, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(177.6, 256.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(195.6, 256.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(216.2, 256.9, text(size: 8.2pt, "∞"))  // MathDesign
  bl(214.2, 117.6, text(size: 8.2pt, "↱"))  // MathDesign
  bl(233.7, 117.6, text(size: 9.4pt, raw("off")))  // F63
  bl(249.3, 117.6, text(size: 9.4pt, raw("on")))  // F63
  bl(255.7, 118.9, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(267.3, 117.6, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(273.7, 118.9, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(283.8, 117.6, text(size: 9.4pt, raw("on")))  // F63
  bl(290.2, 118.9, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(211.1, 129.1, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(214.4, 130.4, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(229.6, 129.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(246.9, 129.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(264.9, 129.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(285.5, 129.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(206.7, 140.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(212.3, 141.3, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,2"))  // Utopia-Reg
  bl(229.6, 140.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(246.9, 140.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(264.9, 140.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(285.5, 140.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(336.5, 117.6, text(size: 8.2pt, "↱"))  // MathDesign
  bl(356.0, 117.6, text(size: 9.4pt, raw("off")))  // F63
  bl(371.5, 117.6, text(size: 9.4pt, raw("on")))  // F63
  bl(377.9, 118.9, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(389.6, 117.6, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(396.0, 118.9, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(406.1, 117.6, text(size: 9.4pt, raw("on")))  // F63
  bl(412.5, 118.9, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(333.3, 129.1, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(336.7, 130.4, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(351.9, 129.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(369.1, 129.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(387.2, 129.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(407.8, 129.1, text(size: 8.2pt, "∞"))  // MathDesign
  bl(329.0, 140.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(334.5, 141.3, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,1"))  // Utopia-Reg
  bl(351.9, 140.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(369.1, 140.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(387.1, 140.1, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(407.8, 140.1, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(214.0, 369.8, text(size: 8.2pt, "↱"))  // MathDesign
  bl(233.6, 369.8, text(size: 9.4pt, raw("off")))  // F63
  bl(249.1, 369.8, text(size: 9.4pt, raw("on")))  // F63
  bl(255.5, 371.0, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(267.1, 369.8, text(size: 9.4pt, raw("on")))  // F63
  bl(273.5, 371.0, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(283.6, 369.8, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(290.0, 371.0, text(size: 5.5pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(210.9, 381.3, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(214.3, 382.5, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(229.4, 381.3, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(246.7, 381.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(264.7, 381.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(285.3, 381.3, text(size: 8.2pt, "∞"))  // MathDesign
  bl(206.5, 392.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(212.1, 393.5, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,2"))  // Utopia-Reg
  bl(229.4, 392.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(246.7, 392.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(264.7, 392.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(285.3, 392.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(102.9, 370.0, text(size: 8.2pt, "↱"))  // MathDesign
  bl(122.4, 370.0, text(size: 9.4pt, raw("off")))  // F63
  bl(137.9, 370.0, text(size: 9.4pt, raw("on")))  // F63
  bl(144.3, 371.3, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(156.0, 370.0, text(size: 9.4pt, raw("on")))  // F63
  bl(162.4, 371.3, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(172.5, 370.0, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("on")))  // F63
  bl(178.9, 371.3, text(size: 5.5pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(99.7, 381.5, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(103.1, 382.8, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(118.3, 381.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(135.5, 381.5, text(size: 8.2pt, "∞"))  // MathDesign
  bl(153.6, 381.5, text(size: 8.2pt, "∞"))  // MathDesign
  bl(174.2, 381.5, text(size: 8.2pt, "∞"))  // MathDesign
  bl(95.4, 392.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(100.9, 393.7, text(size: 5.5pt, fill: rgb("#ff4d4d"), "1,1"))  // Utopia-Reg
  bl(118.3, 392.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(135.5, 392.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(153.5, 392.5, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(174.2, 392.5, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(442.4, 370.2, text(size: 8.2pt, "↱"))  // MathDesign
  bl(461.9, 370.2, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("off")))  // F63
  bl(477.4, 370.2, text(size: 9.4pt, raw("on")))  // F63
  bl(483.8, 371.4, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(495.4, 370.2, text(size: 9.4pt, raw("on")))  // F63
  bl(501.8, 371.4, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(511.9, 370.2, text(size: 9.4pt, raw("on")))  // F63
  bl(518.3, 371.4, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(439.2, 381.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(442.6, 382.9, text(size: 5.5pt, fill: rgb("#ff4d4d"), "3"))  // Utopia-Reg
  bl(457.8, 381.7, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(475.0, 381.7, text(size: 8.2pt, "∞"))  // MathDesign
  bl(493.0, 381.7, text(size: 8.2pt, "∞"))  // MathDesign
  bl(513.7, 381.7, text(size: 8.2pt, "∞"))  // MathDesign
  bl(434.8, 392.6, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(440.4, 393.9, text(size: 5.5pt, "1,2"))  // Utopia-Reg
  bl(457.8, 392.6, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(475.0, 392.6, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(493.0, 392.6, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(513.7, 392.6, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(330.7, 368.7, text(size: 8.2pt, "↱"))  // MathDesign
  bl(350.2, 368.7, text(size: 9.4pt, fill: rgb("#ff4d4d"), raw("off")))  // F63
  bl(365.7, 368.7, text(size: 9.4pt, raw("on")))  // F63
  bl(372.1, 370.0, text(size: 5.5pt, "1"))  // Utopia-Reg
  bl(383.8, 368.7, text(size: 9.4pt, raw("on")))  // F63
  bl(390.2, 370.0, text(size: 5.5pt, "2"))  // Utopia-Reg
  bl(400.3, 368.7, text(size: 9.4pt, raw("on")))  // F63
  bl(406.7, 370.0, text(size: 5.5pt, "3"))  // Utopia-Reg
  bl(327.5, 380.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), emph("P")))  // Utopia-Ita
  bl(330.9, 381.5, text(size: 5.5pt, fill: rgb("#ff4d4d"), "2"))  // Utopia-Reg
  bl(346.1, 380.2, text(size: 8.2pt, fill: rgb("#ff4d4d"), "0"))  // Utopia-Reg
  bl(363.3, 380.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(381.4, 380.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(402.0, 380.2, text(size: 8.2pt, "∞"))  // MathDesign
  bl(323.2, 391.2, text(size: 8.2pt, emph("P")))  // Utopia-Ita
  bl(328.7, 392.5, text(size: 5.5pt, "1,1"))  // Utopia-Reg
  bl(346.1, 391.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(363.3, 391.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(381.4, 391.2, text(size: 8.2pt, "0"))  // Utopia-Reg
  bl(402.0, 391.2, text(size: 8.2pt, "0"))  // Utopia-Reg
})

