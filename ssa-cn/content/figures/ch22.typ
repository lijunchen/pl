#import "cfg.typ": *

// 第 22 章插图（原书 pp. 317–336）。图 22.1、22.2、22.5 由原图矢量数据逐项转写（rawgen.py），
// 去掉了 TikZ 软阴影；图 22.3、22.4 原为手绘草图，按其内容重画。
#let bl(x, y, body) = at(x - 60, y, box(width: 120pt, height: 0pt, align(center, text(top-edge: "baseline", bottom-edge: "baseline", body))))

#let fig-22-1 = fig(340.0, 164.0, {
  at(27.0, 13.9, rect(width: 47.8pt, height: 43.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(29.8, 63.2, rect(width: 42.2pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(27.0, 93.5, rect(width: 47.8pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(27.0, 123.7, rect(width: 70.5pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(50.9, 57.4, 50.9, 60.0, head: true, pen: 0.40pt)
  cubic-arrow((26.8, 55.8), (18.0, 68.0), (22.7, 86.7), (33.6, 92.0), pen: 0.40pt, head: true)
  cubic-arrow((72.2, 80.4), (87.6, 87.3), (88.0, 116.1), (75.6, 122.2), pen: 0.40pt, head: true)
  sa(56.3, 117.8, 57.6, 120.8, head: true, pen: 0.40pt)
  sa(8.7, 23.7, 8.7, 113.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((8.7, 113.9), (8.7, 116.1), (8.7, 119.6), (8.7, 121.8), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(8.7, 121.8, 8.7, 119.5, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((8.7, 119.5), (8.7, 121.7), (8.8, 125.3), (8.8, 127.5), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(8.8, 127.5, 8.8, 129.6, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(12.6, 33.7, 12.6, 109.3, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(16.5, 43.6, 16.5, 99.3, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(24.7, 73.0, 24.4, 113.9, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((24.4, 113.9), (24.3, 116.1), (24.3, 119.6), (24.4, 121.8), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(24.4, 121.8, 24.3, 119.5, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((24.3, 119.5), (24.4, 121.7), (24.4, 125.3), (24.4, 127.5), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(24.4, 127.5, 24.4, 129.6, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(20.8, 83.0, 20.5, 113.9, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((20.5, 113.9), (20.4, 116.1), (20.4, 119.6), (20.5, 121.8), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(20.5, 121.8, 20.4, 119.5, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((20.4, 119.5), (20.5, 121.7), (20.5, 125.3), (20.5, 127.5), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(20.5, 127.5, 20.5, 129.6, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  at(152.4, 15.0, rect(width: 47.8pt, height: 43.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(118.4, 75.5, rect(width: 42.2pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(189.2, 75.5, rect(width: 47.8pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(141.0, 122.5, rect(width: 70.5pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(160.5, 58.4, 150.1, 72.9, head: true, pen: 0.40pt)
  sa(192.0, 58.4, 202.5, 72.9, head: true, pen: 0.40pt)
  sa(150.1, 99.9, 167.5, 120.0, head: true, pen: 0.40pt)
  sa(202.5, 99.9, 185.0, 120.0, head: true, pen: 0.40pt)
  sa(138.0, 24.7, 138.0, 54.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((138.0, 54.4), (138.0, 56.6), (136.4, 59.2), (134.4, 60.2), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(134.4, 60.2, 107.6, 73.5, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((107.6, 73.5), (105.6, 74.5), (104.0, 77.1), (104.0, 79.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(104.0, 79.3, 104.0, 95.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((104.0, 95.9), (104.0, 98.1), (105.3, 101.2), (106.8, 102.7), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(106.8, 102.7, 123.8, 119.5, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((123.8, 119.5), (125.4, 121.0), (126.7, 124.1), (126.7, 126.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(126.7, 126.3, 126.7, 128.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(138.0, 24.7, 138.0, 54.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((138.0, 54.4), (138.0, 56.6), (139.6, 59.1), (141.6, 60.1), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(141.6, 60.1, 171.2, 73.7, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((171.2, 73.7), (173.2, 74.6), (174.9, 77.1), (174.9, 79.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(174.9, 79.3, 174.9, 95.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((174.9, 95.9), (174.9, 98.1), (173.2, 100.6), (171.2, 101.6), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(171.2, 101.6, 130.3, 120.6, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((130.3, 120.6), (128.3, 121.5), (126.7, 124.1), (126.7, 126.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(126.7, 126.3, 126.7, 128.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(141.9, 34.7, 141.9, 54.4, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  cubic-arrow((141.9, 54.4), (141.9, 56.6), (143.5, 59.1), (145.5, 60.1), pen: 1.2pt, head: false, color: rgb("#fc8d62"))
  sa(145.5, 60.1, 175.1, 73.7, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  cubic-arrow((175.1, 73.7), (177.1, 74.6), (178.8, 77.1), (178.8, 79.3), pen: 1.2pt, head: false, color: rgb("#fc8d62"))
  sa(178.8, 79.3, 178.8, 91.4, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(145.8, 44.7, 145.8, 54.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((145.8, 54.4), (145.8, 56.6), (147.4, 59.1), (149.4, 60.1), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(149.4, 60.1, 179.0, 73.7, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((179.0, 73.7), (181.0, 74.6), (182.7, 77.1), (182.7, 79.3), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(182.7, 79.3, 182.7, 81.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(145.8, 44.7, 145.8, 54.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((145.8, 54.4), (145.8, 56.6), (144.2, 59.2), (142.2, 60.2), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(142.2, 60.2, 115.4, 73.5, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((115.4, 73.5), (113.4, 74.5), (111.8, 77.1), (111.8, 79.3), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(111.8, 79.3, 111.8, 91.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(115.7, 85.3, 115.7, 95.9, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((115.7, 95.9), (115.7, 98.1), (117.0, 101.2), (118.5, 102.7), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(118.5, 102.7, 135.5, 119.5, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((135.5, 119.5), (137.1, 121.0), (138.4, 124.1), (138.4, 126.3), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(138.4, 126.3, 138.4, 128.4, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(186.6, 85.3, 186.6, 95.9, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((186.6, 95.9), (186.6, 98.1), (184.9, 100.6), (182.9, 101.6), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(182.9, 101.6, 142.0, 120.6, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((142.0, 120.6), (140.0, 121.5), (138.4, 124.1), (138.4, 126.3), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(138.4, 126.3, 138.4, 128.4, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(111.8, 95.3, 111.8, 95.9, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((111.8, 95.9), (111.8, 98.1), (113.1, 101.2), (114.6, 102.7), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(114.6, 102.7, 131.6, 119.5, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((131.6, 119.5), (133.2, 121.0), (134.5, 124.1), (134.5, 126.3), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(134.5, 126.3, 134.5, 128.4, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  sa(182.7, 95.3, 182.7, 95.9, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((182.7, 95.9), (182.7, 98.1), (181.0, 100.6), (179.0, 101.6), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(179.0, 101.6, 138.1, 120.6, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((138.1, 120.6), (136.1, 121.5), (134.5, 124.1), (134.5, 126.3), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(134.5, 126.3, 134.5, 128.4, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  sa(311.8, 79.0, 296.1, 57.4, head: false, pen: 0.80pt)
  sa(296.1, 57.4, 270.8, 65.6, head: false, pen: 0.80pt)
  sa(270.8, 65.6, 270.8, 92.3, head: false, pen: 0.80pt)
  sa(270.8, 92.3, 296.1, 100.5, head: false, pen: 0.80pt)
  sa(296.1, 100.5, 311.8, 79.0, head: false, pen: 0.80pt)
  sa(296.2, 57.4, 296.2, 100.5, head: false, pen: 0.80pt)
  sa(296.2, 100.5, 270.8, 65.6, head: false, pen: 0.80pt)
  sa(270.8, 65.6, 311.8, 79.0, head: false, pen: 0.80pt)
  bl(40.2, 23.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(49.7, 23.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(59.9, 23.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(40.2, 33.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(49.6, 33.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(59.8, 33.5, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(40.2, 43.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(49.8, 43.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(60.0, 43.5, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(42.4, 53.5, text(size: 8.0pt, "if"))  // Utopia-Reg
  bl(55.0, 53.5, text(size: 8.0pt, "(...)"))  // Utopia-Reg
  bl(34.9, 72.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(43.5, 72.9, text(size: 8.0pt, "←"))  // MathDesign
  bl(53.1, 72.9, text(size: 8.0pt, "12"))  // Utopia-Reg
  bl(34.9, 82.8, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(43.7, 82.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(51.5, 82.8, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(32.1, 103.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(40.7, 103.1, text(size: 8.0pt, "←"))  // MathDesign
  bl(50.3, 103.1, text(size: 8.0pt, "42"))  // Utopia-Reg
  bl(57.9, 103.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(64.2, 103.1, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(32.1, 113.1, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(40.9, 113.1, text(size: 8.0pt, "←"))  // MathDesign
  bl(48.5, 113.1, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(41.0, 133.3, text(size: 8.0pt, "return"))  // Utopia-Reg
  bl(57.5, 133.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(63.5, 133.3, text(size: 8.0pt, "+"))  // MathDesign
  bl(70.2, 133.3, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(78.4, 133.3, text(size: 8.0pt, "+"))  // MathDesign
  bl(84.2, 133.3, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(8.3, 18.9, text(size: 6.6pt, fill: rgb("#66c2a5"), emph("p")))  // Utopia-Ita
  bl(12.2, 30.3, text(size: 6.6pt, fill: rgb("#fc8d62"), emph("a")))  // Utopia-Ita
  bl(16.1, 40.3, text(size: 6.6pt, fill: rgb("#8da0cb"), emph("b")))  // Utopia-Ita
  bl(24.4, 69.7, text(size: 6.6pt, fill: rgb("#e78ac3"), emph("x")))  // Utopia-Ita
  bl(20.4, 78.1, text(size: 6.6pt, fill: rgb("#a6d854"), emph("y")))  // Utopia-Ita
  bl(165.6, 24.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(175.1, 24.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(185.3, 24.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(165.5, 34.6, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(175.0, 34.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(185.2, 34.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(165.6, 44.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(175.1, 44.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(185.4, 44.5, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(167.8, 54.5, text(size: 8.0pt, "if"))  // Utopia-Reg
  bl(180.4, 54.5, text(size: 8.0pt, "(...)"))  // Utopia-Reg
  bl(123.5, 85.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(132.0, 85.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(141.7, 85.2, text(size: 8.0pt, "12"))  // Utopia-Reg
  bl(123.5, 95.1, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(132.2, 95.1, text(size: 8.0pt, "←"))  // MathDesign
  bl(140.1, 95.1, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(194.3, 85.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(202.9, 85.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(212.5, 85.2, text(size: 8.0pt, "42"))  // Utopia-Reg
  bl(220.1, 85.2, text(size: 8.0pt, "+"))  // MathDesign
  bl(226.5, 85.2, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(194.3, 95.1, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(203.1, 95.1, text(size: 8.0pt, "←"))  // MathDesign
  bl(210.7, 95.1, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(155.0, 132.1, text(size: 8.0pt, "return"))  // Utopia-Reg
  bl(171.5, 132.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(177.5, 132.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(184.2, 132.1, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(192.4, 132.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(198.2, 132.1, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(137.6, 19.9, text(size: 6.6pt, fill: rgb("#66c2a5"), emph("p")))  // Utopia-Ita
  bl(126.3, 134.9, text(size: 6.6pt, fill: rgb("#66c2a5"), emph("p")))  // Utopia-Ita
  bl(141.5, 31.4, text(size: 6.6pt, fill: rgb("#fc8d62"), emph("a")))  // Utopia-Ita
  bl(145.4, 41.3, text(size: 6.6pt, fill: rgb("#8da0cb"), emph("b")))  // Utopia-Ita
  bl(138.1, 134.9, text(size: 6.6pt, fill: rgb("#e78ac3"), emph("x")))  // Utopia-Ita
  bl(132.4, 134.9, text(size: 6.6pt, fill: rgb("#a6d854"), emph("y")))  // Utopia-Ita
  bl(297.8, 52.7, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(264.7, 62.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(264.7, 97.4, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(297.9, 109.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(318.3, 81.9, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(56.5, 157.9, text(size: 8pt, [(a) 线性扫描]))
  bl(164.7, 155.0, text(size: 8pt, [(b) 基于图]))
  bl(277.1, 155.0, text(size: 8pt, [(c) 冲突图]))
  at(309.5, 76.7, circle(radius: 2.3pt, fill: black))
  at(293.8, 55.1, circle(radius: 2.3pt, fill: black))
  at(268.5, 63.3, circle(radius: 2.3pt, fill: black))
  at(268.5, 90.0, circle(radius: 2.3pt, fill: black))
  at(293.8, 98.2, circle(radius: 2.3pt, fill: black))
})

#let fig-22-2 = fig(340.0, 180.0, {
  at(64.5, 26.4, rect(width: 47.8pt, height: 43.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(30.5, 87.0, rect(width: 42.2pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(101.4, 82.9, rect(width: 47.8pt, height: 32.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(53.2, 133.9, rect(width: 70.5pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(72.7, 69.8, 62.2, 84.4, head: true, pen: 0.40pt)
  sa(104.2, 69.8, 111.8, 80.3, head: true, pen: 0.40pt)
  sa(62.3, 111.3, 79.7, 131.5, head: true, pen: 0.40pt)
  sa(111.1, 115.4, 97.2, 131.5, head: true, pen: 0.40pt)
  sa(50.2, 36.2, 50.2, 65.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((50.2, 65.9), (50.2, 68.1), (48.6, 70.6), (46.6, 71.6), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(46.6, 71.6, 19.7, 85.0, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((19.7, 85.0), (17.8, 86.0), (16.2, 88.6), (16.2, 90.8), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(16.2, 90.8, 16.2, 107.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((16.2, 107.4), (16.2, 109.6), (17.4, 112.6), (19.0, 114.2), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(19.0, 114.2, 36.0, 130.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((36.0, 130.9), (37.6, 132.5), (38.8, 135.5), (38.8, 137.7), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(38.8, 137.7, 38.8, 139.8, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(50.2, 36.2, 50.2, 65.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((50.2, 65.9), (50.2, 68.1), (51.9, 70.4), (53.9, 71.2), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(53.9, 71.2, 83.3, 81.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((83.3, 81.4), (85.3, 82.1), (87.0, 84.5), (87.0, 86.7), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(87.0, 86.7, 87.0, 111.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((87.0, 111.4), (87.0, 113.6), (85.4, 116.0), (83.3, 116.8), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(83.3, 116.8, 42.6, 132.3, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((42.6, 132.3), (40.5, 133.1), (38.8, 135.5), (38.8, 137.7), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(38.8, 137.7, 38.8, 139.8, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(54.1, 46.1, 54.1, 65.9, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  cubic-arrow((54.1, 65.9), (54.1, 68.1), (55.8, 70.4), (57.8, 71.2), pen: 1.2pt, head: false, color: rgb("#fc8d62"))
  sa(57.8, 71.2, 87.2, 81.4, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  cubic-arrow((87.2, 81.4), (89.2, 82.1), (90.9, 84.5), (90.9, 86.7), pen: 1.2pt, head: false, color: rgb("#fc8d62"))
  sa(90.9, 86.7, 90.9, 98.7, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(58.0, 56.1, 58.0, 65.9, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((58.0, 65.9), (58.0, 68.1), (59.7, 70.4), (61.7, 71.2), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(61.7, 71.2, 91.1, 81.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((91.1, 81.4), (93.1, 82.1), (94.8, 84.5), (94.8, 86.7), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(94.8, 86.7, 94.8, 88.8, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(58.0, 56.1, 58.0, 65.9, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((58.0, 65.9), (58.0, 68.1), (56.4, 70.6), (54.4, 71.6), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(54.4, 71.6, 27.5, 85.0, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((27.5, 85.0), (25.6, 86.0), (24.0, 88.6), (24.0, 90.8), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(24.0, 90.8, 24.0, 102.8, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(27.9, 96.7, 27.9, 107.4, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((27.9, 107.4), (27.9, 109.6), (29.1, 112.6), (30.7, 114.2), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(30.7, 114.2, 47.7, 130.9, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((47.7, 130.9), (49.3, 132.5), (50.5, 135.5), (50.5, 137.7), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(50.5, 137.7, 50.5, 139.8, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(98.7, 112.6, 98.7, 111.4, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((98.7, 111.4), (98.7, 113.6), (97.1, 116.0), (95.0, 116.8), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(95.0, 116.8, 54.3, 132.3, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  cubic-arrow((54.3, 132.3), (52.2, 133.1), (50.5, 135.5), (50.5, 137.7), pen: 1.2pt, head: false, color: rgb("#e78ac3"))
  sa(50.5, 137.7, 50.5, 139.8, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(95.6, 92.7, 98.7, 108.7, head: false, pen: 1.20pt, color: rgb("#ffd92f"))
  sa(24.0, 106.7, 24.0, 107.4, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((24.0, 107.4), (24.0, 109.6), (25.2, 112.6), (26.8, 114.2), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(26.8, 114.2, 43.8, 130.9, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((43.8, 130.9), (45.4, 132.5), (46.6, 135.5), (46.6, 137.7), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(46.6, 137.7, 46.6, 139.8, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  sa(92.1, 102.6, 94.0, 111.5, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((94.0, 111.5), (94.5, 113.7), (93.2, 116.0), (91.1, 116.8), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(91.1, 116.8, 50.4, 132.3, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  cubic-arrow((50.4, 132.3), (48.3, 133.1), (46.6, 135.5), (46.6, 137.7), pen: 1.2pt, head: false, color: rgb("#a6d854"))
  sa(46.6, 137.7, 46.6, 139.8, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  at(255.4, 16.0, rect(width: 47.8pt, height: 43.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(187.4, 76.5, rect(width: 42.2pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(292.2, 76.5, rect(width: 47.8pt, height: 24.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(244.0, 114.0, rect(width: 70.5pt, height: 34.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(255.2, 54.9, 227.9, 74.6, head: true, pen: 0.40pt)
  sa(295.1, 59.4, 305.5, 73.9, head: true, pen: 0.40pt)
  sa(228.9, 100.9, 247.9, 112.3, head: true, pen: 0.40pt)
  sa(305.5, 100.9, 296.3, 111.6, head: true, pen: 0.40pt)
  sa(241.0, 25.7, 241.0, 55.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((241.0, 55.4), (241.0, 57.6), (239.3, 59.8), (237.1, 60.4), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(237.1, 60.4, 176.9, 75.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((176.9, 75.4), (174.7, 75.9), (173.0, 78.1), (173.0, 80.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(173.0, 80.3, 173.0, 100.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(241.0, 25.7, 241.0, 55.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((241.0, 55.4), (241.0, 57.6), (242.6, 60.1), (244.7, 61.1), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(244.7, 61.1, 274.2, 74.7, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((274.2, 74.7), (276.2, 75.6), (277.9, 78.1), (277.9, 80.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(277.9, 80.3, 277.9, 100.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(241.0, 25.7, 241.0, 55.4, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((241.0, 55.4), (241.0, 57.6), (240.7, 61.1), (240.2, 63.3), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(240.2, 63.3, 230.5, 109.9, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  cubic-arrow((230.5, 109.9), (230.0, 112.1), (229.7, 115.6), (229.7, 117.8), pen: 1.2pt, head: false, color: rgb("#66c2a5"))
  sa(229.7, 117.8, 229.7, 139.8, head: false, pen: 1.20pt, color: rgb("#66c2a5"))
  sa(244.9, 35.7, 244.9, 55.4, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  cubic-arrow((244.9, 55.4), (244.9, 57.6), (246.5, 60.1), (248.6, 61.1), pen: 1.2pt, head: false, color: rgb("#fc8d62"))
  sa(248.6, 61.1, 278.1, 74.7, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  cubic-arrow((278.1, 74.7), (280.1, 75.6), (281.8, 78.1), (281.8, 80.3), pen: 1.2pt, head: false, color: rgb("#fc8d62"))
  sa(281.8, 80.3, 281.8, 92.3, head: false, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(248.8, 45.7, 248.8, 55.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((248.8, 55.4), (248.8, 57.6), (250.4, 60.1), (252.5, 61.1), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(252.5, 61.1, 282.0, 74.7, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((282.0, 74.7), (284.0, 75.6), (285.7, 78.1), (285.7, 80.3), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(285.7, 80.3, 285.7, 82.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(248.8, 45.7, 248.8, 55.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((248.8, 55.4), (248.8, 57.6), (247.1, 59.8), (244.9, 60.4), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(244.9, 60.4, 184.7, 75.4, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  cubic-arrow((184.7, 75.4), (182.5, 75.9), (180.8, 78.1), (180.8, 80.3), pen: 1.2pt, head: false, color: rgb("#8da0cb"))
  sa(180.8, 80.3, 180.8, 92.3, head: false, pen: 1.20pt, color: rgb("#8da0cb"))
  sa(184.7, 86.3, 184.7, 100.9, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(289.6, 86.3, 289.6, 100.9, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(241.4, 113.8, 241.4, 139.8, head: false, pen: 1.20pt, color: rgb("#e78ac3"))
  sa(180.8, 96.2, 180.8, 100.9, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  sa(285.7, 96.2, 285.7, 100.9, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  sa(237.5, 113.8, 237.5, 139.8, head: false, pen: 1.20pt, color: rgb("#a6d854"))
  bl(77.7, 36.0, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(87.2, 36.0, text(size: 8.0pt, "←"))  // MathDesign
  bl(97.5, 36.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(77.7, 46.0, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(87.1, 46.0, text(size: 8.0pt, "←"))  // MathDesign
  bl(97.4, 46.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(77.7, 56.0, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(87.3, 56.0, text(size: 8.0pt, "←"))  // MathDesign
  bl(97.5, 56.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(80.0, 65.9, text(size: 8.0pt, "if"))  // Utopia-Reg
  bl(92.5, 65.9, text(size: 8.0pt, "(...)"))  // Utopia-Reg
  bl(35.6, 96.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(44.2, 96.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(53.8, 96.6, text(size: 8.0pt, "12"))  // Utopia-Reg
  bl(35.6, 106.6, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(44.4, 106.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(52.2, 106.6, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(106.5, 92.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(110.6, 89.6, text(size: 5.6pt, "′"))  // MathDesign
  bl(117.4, 92.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(127.0, 92.5, text(size: 8.0pt, "42"))  // Utopia-Reg
  bl(134.6, 92.5, text(size: 8.0pt, "+"))  // MathDesign
  bl(140.9, 92.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(106.5, 102.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(115.3, 102.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(122.9, 102.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(106.5, 112.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(115.1, 112.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(122.9, 112.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(127.0, 109.5, text(size: 5.6pt, "′"))  // MathDesign
  bl(67.2, 143.6, text(size: 8.0pt, "return"))  // Utopia-Reg
  bl(83.6, 143.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(89.6, 143.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(96.4, 143.6, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(104.6, 143.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(110.3, 143.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(49.8, 31.3, text(size: 6.6pt, fill: rgb("#66c2a5"), emph("p")))  // Utopia-Ita
  bl(38.4, 146.4, text(size: 6.6pt, fill: rgb("#66c2a5"), emph("p")))  // Utopia-Ita
  bl(53.7, 42.8, text(size: 6.6pt, fill: rgb("#fc8d62"), emph("a")))  // Utopia-Ita
  bl(57.6, 52.8, text(size: 6.6pt, fill: rgb("#8da0cb"), emph("b")))  // Utopia-Ita
  bl(50.2, 146.4, text(size: 6.6pt, fill: rgb("#e78ac3"), emph("x")))  // Utopia-Ita
  bl(96.9, 91.8, text(size: 6.6pt, fill: rgb("#ffd92f"), emph("x")))  // Utopia-Ita
  bl(100.2, 89.4, text(size: 4.7pt, fill: rgb("#ffd92f"), "′"))  // MathDesign
  bl(44.6, 146.4, text(size: 6.6pt, fill: rgb("#a6d854"), emph("y")))  // Utopia-Ita
  bl(267.5, 25.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(271.2, 27.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(279.2, 25.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(289.4, 25.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(267.2, 35.6, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(271.4, 37.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(279.4, 35.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(289.5, 35.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(267.5, 45.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(271.2, 47.1, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(279.3, 45.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(289.4, 45.5, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(270.8, 55.5, text(size: 8.0pt, "if"))  // Utopia-Reg
  bl(283.4, 55.5, text(size: 8.0pt, "(...)"))  // Utopia-Reg
  bl(192.5, 86.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(196.2, 87.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(202.6, 87.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(213.2, 86.1, text(size: 8.0pt, "12"))  // Utopia-Reg
  bl(192.5, 96.1, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(195.6, 97.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(202.0, 97.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(210.8, 96.1, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(214.5, 97.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(297.3, 86.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(301.1, 87.7, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(307.5, 87.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(318.0, 86.1, text(size: 7.9pt, "42"))  // Utopia-Reg
  bl(325.8, 86.1, text(size: 7.9pt, "+"))  // MathDesign
  bl(331.9, 86.1, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(335.6, 87.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(297.4, 96.1, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(300.5, 97.7, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(306.9, 97.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(315.5, 96.1, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(319.6, 97.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(249.2, 122.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(252.9, 124.3, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(259.3, 124.3, text(size: 8.0pt, "←"))  // MathDesign
  bl(268.7, 122.7, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(273.3, 122.7, text(size: 8.0pt, "("))  // MathDesign
  bl(277.0, 122.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(280.7, 124.3, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(283.8, 122.7, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(287.5, 122.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(291.9, 124.3, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(295.1, 122.7, text(size: 8.0pt, ")"))  // MathDesign
  bl(249.2, 132.6, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(252.3, 134.2, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(258.7, 134.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(268.1, 132.6, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(272.8, 132.6, text(size: 8.0pt, "("))  // MathDesign
  bl(276.4, 132.6, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(279.6, 134.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(282.6, 132.6, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(286.3, 132.6, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(290.1, 134.2, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(293.3, 132.6, text(size: 8.0pt, ")"))  // MathDesign
  bl(258.0, 142.6, text(size: 8.0pt, "return"))  // Utopia-Reg
  bl(274.5, 142.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(278.2, 144.2, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(283.3, 144.2, text(size: 8.0pt, "+"))  // MathDesign
  bl(289.7, 142.6, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(293.8, 144.2, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(298.9, 144.2, text(size: 8.0pt, "+"))  // MathDesign
  bl(305.5, 142.6, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(309.7, 144.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(239.6, 20.9, text(size: 6.6pt, fill: rgb("#66c2a5"), emph("p")))  // Utopia-Ita
  bl(242.6, 22.2, text(size: 4.7pt, fill: rgb("#66c2a5"), "1"))  // Utopia-Reg
  bl(243.3, 31.1, text(size: 6.6pt, fill: rgb("#fc8d62"), emph("a")))  // Utopia-Ita
  bl(246.7, 32.4, text(size: 4.7pt, fill: rgb("#fc8d62"), "1"))  // Utopia-Reg
  bl(247.4, 41.1, text(size: 6.6pt, fill: rgb("#8da0cb"), emph("b")))  // Utopia-Ita
  bl(250.5, 42.4, text(size: 4.7pt, fill: rgb("#8da0cb"), "1"))  // Utopia-Reg
  bl(183.3, 107.5, text(size: 6.6pt, fill: rgb("#e78ac3"), emph("x")))  // Utopia-Ita
  bl(186.4, 108.8, text(size: 4.7pt, fill: rgb("#e78ac3"), "1"))  // Utopia-Reg
  bl(288.2, 107.5, text(size: 6.6pt, fill: rgb("#e78ac3"), emph("x")))  // Utopia-Ita
  bl(291.3, 108.8, text(size: 4.7pt, fill: rgb("#e78ac3"), "2"))  // Utopia-Reg
  bl(240.0, 146.4, text(size: 6.6pt, fill: rgb("#e78ac3"), emph("x")))  // Utopia-Ita
  bl(243.1, 147.7, text(size: 4.7pt, fill: rgb("#e78ac3"), "3"))  // Utopia-Reg
  bl(175.7, 101.8, text(size: 6.6pt, fill: rgb("#a6d854"), emph("y")))  // Utopia-Ita
  bl(178.3, 103.1, text(size: 4.7pt, fill: rgb("#a6d854"), "1"))  // Utopia-Reg
  bl(280.6, 101.8, text(size: 6.6pt, fill: rgb("#a6d854"), emph("y")))  // Utopia-Ita
  bl(283.2, 103.1, text(size: 4.7pt, fill: rgb("#a6d854"), "2"))  // Utopia-Reg
  bl(233.9, 146.4, text(size: 6.6pt, fill: rgb("#a6d854"), emph("y")))  // Utopia-Ita
  bl(236.5, 147.7, text(size: 4.7pt, fill: rgb("#a6d854"), "3"))  // Utopia-Reg
  bl(86.8, 166.4, text(size: 8pt, [(a) 拆分变量 x]))
  bl(251.2, 166.4, text(size: 8pt, [(b) SSA 版本]))
})

// 原图为手绘草图，此处按其内容重画（按原作者的 TODO 备忘，循环 B 中为对 y 的使用，并去掉了 D 中的 z）。
#let c-blu = rgb("#1f5fbf")
#let c-red = rgb("#c62828")
#let c-grn = rgb("#1b7a2e")
#let blk(x, y, w, h) = at(x, y, rect(width: w * 1pt, height: h * 1pt, fill: none, stroke: 0.9pt))
#let pt-dot(x, y, name) = {
  at(x - 1.8, y - 1.8, circle(radius: 1.8pt, fill: c-blu, stroke: none))
  bl(x - 15, y + 3, text(size: 8pt, fill: c-blu, $#name$))
}
#let hp(x, y, h) = {
  sa(x, y, x, y + h, head: false, pen: 1.1pt, color: c-grn)
  bl(x + 9, y + h / 2 + 3, text(size: 8pt, fill: c-grn, [$+1$]))
}
#let ttl(x, y, name, fr) = at(x, y - 11, text(size: 8pt)[#text(fill: c-blu, $#name$)：#text(fill: c-red)[频率 #fr]])
#let fig-22-3 = fig(300.0, 245.0, {
  blk(110, 18, 85, 78)
  ttl(110, 18, "A", "1")
  bl(140, 36, text(size: 8.5pt, $x <-$))
  bl(140, 58, text(size: 8.5pt, $y <-$))
  pt-dot(122, 78, $p_0$)
  hp(172, 66, 20)
  sa(140, 96, 80, 126, head: true, pen: 0.7pt)
  sa(170, 96, 210, 126, head: true, pen: 0.7pt)
  blk(48, 128, 60, 50)
  ttl(48, 128, "B", "50")
  pt-dot(58, 142, $p_1$)
  bl(80, 160, text(size: 8.5pt, $... <- y$))
  cubic-arrow((50, 176), (14, 196), (12, 120), (60, 127), pen: 0.7pt, head: true)
  sa(78, 178, 78, 200, head: true, pen: 0.7pt)
  blk(48, 202, 60, 32)
  ttl(48, 202, "C", "0.5")
  pt-dot(58, 214, $p_2$)
  bl(80, 228, text(size: 8.5pt, $<- x$))
  blk(188, 128, 66, 58)
  ttl(188, 128, "D", "0.5")
  pt-dot(196, 142, $p_3$)
  bl(225, 152, text(size: 8.5pt, $... <- x + ...$))
  pt-dot(196, 166, $p_4$)
  bl(222, 178, text(size: 8.5pt, $<- y$))
  hp(262, 128, 16)
  hp(262, 154, 16)
  sa(221, 186, 221, 204, head: true, pen: 0.7pt)
})

// 原图为手绘草图，此处按其内容重画。
#let fig-22-4 = fig(330.0, 215.0, {
  // (a)
  blk(40, 8, 62, 46)
  bl(64, 22, text(size: 8.5pt, $x <-$))
  pt-dot(58, 40, $p_0$)
  hp(82, 30, 16)
  sa(70, 54, 70, 76, head: true, pen: 0.7pt)
  pt-dot(58, 66, $p_1$)
  blk(40, 78, 62, 82)
  bl(48, 90, text(size: 8pt, fill: c-blu, $B$))
  pt-dot(58, 108, $p_2$)
  bl(72, 124, text(size: 8.5pt, $<- x$))
  cubic-arrow((102, 150), (140, 170), (140, 62), (102, 82), pen: 0.7pt, head: true)
  sa(70, 160, 70, 180, head: true, pen: 0.7pt)
  bl(71, 200, text(size: 8pt, [(a) 在 $B$ 入口处 in_regs]))
  // (b)
  blk(218, 8, 52, 18)
  bl(240, 20, text(size: 8.5pt, $x <-$))
  sa(244, 26, 244, 60, head: true, pen: 0.7pt)
  pt-dot(232, 44, $p_0$)
  pt-dot(266, 44, $p_1$)
  blk(212, 62, 68, 14)
  bl(220, 73, text(size: 8pt, fill: c-blu, $B$))
  sa(244, 76, 244, 92, head: true, pen: 0.7pt)
  blk(214, 94, 64, 30)
  hp(240, 101, 16)
  cubic-arrow((278, 118), (318, 134), (318, 30), (262, 60), pen: 0.7pt, head: true)
  cubic-arrow((212, 72), (180, 92), (182, 150), (214, 152), pen: 0.7pt, head: true)
  blk(214, 144, 64, 24)
  pt-dot(236, 154, $p_2$)
  bl(248, 164, text(size: 8.5pt, $<- x$))
  sa(246, 168, 246, 180, head: true, pen: 0.7pt)
  bl(246, 200, text(size: 8pt, [(b) 不在 $B$ 入口处 in_regs]))
})

#let fig-22-5 = fig(340.0, 71.0, {
  at(106.2, 7.2, rect(width: 175.4pt, height: 48.2pt, fill: rgb("#f7e6e6"), stroke: (paint: rgb("#bf8080"), thickness: 1.20pt)))
  at(193.1, 7.3, rect(width: 76.2pt, height: 36.9pt, fill: rgb("#e3e3f7"), stroke: (paint: rgb("#bf8080"), thickness: 0.40pt)))
  at(59.6, 31.3, rect(width: 34.1pt, height: 17.0pt, fill: rgb("#f7e6e6"), stroke: (paint: rgb("#bf8080"), thickness: 1.20pt)))
  at(214.1, 25.3, rect(width: 34.1pt, height: 17.0pt, fill: rgb("#cdeccd"), stroke: (paint: rgb("#bf8080"), thickness: 0.20pt)))
  at(154.5, 31.4, rect(width: 29.7pt, height: 17.0pt, fill: rgb("#d5d5f2"), stroke: (paint: rgb("#bf8080"), thickness: 0.40pt)))
  at(118.6, 31.4, rect(width: 27.0pt, height: 17.0pt, fill: rgb("#d5d5f2"), stroke: (paint: rgb("#bf8080"), thickness: 0.40pt)))
  at(22.8, 31.3, rect(width: 24.3pt, height: 17.0pt, fill: rgb("#f7e6e6"), stroke: (paint: rgb("#bf8080"), thickness: 1.20pt)))
  at(294.1, 31.3, rect(width: 24.3pt, height: 17.0pt, fill: rgb("#f7e6e6"), stroke: (paint: rgb("#bf8080"), thickness: 1.20pt)))
  sa(10.8, 39.8, 16.5, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  sa(47.7, 39.8, 53.3, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  sa(76.6, 48.9, 76.6, 50.0, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((76.6, 50.0), (76.6, 52.2), (74.9, 53.9), (72.7, 53.9), pen: 0.80pt, head: false)
  sa(72.7, 53.9, 55.3, 53.9, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((55.3, 53.9), (53.1, 53.9), (51.4, 52.2), (51.4, 50.0), pen: 0.80pt, head: false)
  sa(51.4, 50.0, 51.4, 42.4, head: true, pen: 0.80pt, color: luma(50%))
  sa(94.3, 39.8, 100.0, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  sa(248.3, 33.9, 252.1, 33.9, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((252.1, 33.9), (254.3, 33.9), (256.1, 32.1), (256.1, 29.9), pen: 0.80pt, head: false)
  sa(256.1, 29.9, 256.1, 26.9, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((256.1, 26.9), (256.1, 24.7), (254.3, 22.9), (252.1, 22.9), pen: 0.80pt, head: false)
  sa(252.1, 22.9, 208.2, 22.9, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((208.2, 22.9), (206.0, 22.9), (204.2, 24.7), (204.2, 26.9), pen: 0.80pt, head: false)
  sa(204.2, 26.9, 204.2, 29.9, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((204.2, 29.9), (204.2, 32.1), (206.0, 33.9), (208.2, 33.9), pen: 0.80pt, head: true)
  sa(208.2, 33.9, 211.4, 33.9, head: true, pen: 0.80pt, color: luma(50%))
  sa(193.9, 56.0, 193.9, 55.6, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((193.9, 55.6), (193.9, 57.8), (192.1, 59.6), (189.9, 59.6), pen: 0.80pt, head: false)
  sa(189.9, 59.6, 55.3, 59.6, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((55.3, 59.6), (53.1, 59.6), (51.4, 57.8), (51.4, 55.6), pen: 0.80pt, head: false)
  sa(51.4, 55.6, 51.4, 42.4, head: true, pen: 0.80pt, color: luma(50%))
  sa(306.3, 48.9, 306.3, 50.0, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((306.3, 50.0), (306.3, 52.2), (304.5, 53.9), (302.3, 53.9), pen: 0.80pt, head: false)
  sa(302.3, 53.9, 289.9, 53.9, head: false, pen: 0.80pt, color: luma(50%))
  cubic-arrow((289.9, 53.9), (287.7, 53.9), (285.9, 52.2), (285.9, 50.0), pen: 0.80pt, head: false)
  sa(285.9, 50.0, 285.9, 42.4, head: true, pen: 0.80pt, color: luma(50%))
  sa(319.0, 39.8, 324.7, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  sa(324.7, 39.8, 330.4, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  sa(145.8, 39.9, 150.7, 39.9, head: true, pen: 0.80pt, color: luma(50%))
  sa(184.4, 39.9, 190.3, 39.9, head: true, pen: 0.80pt, color: luma(50%))
  sa(282.2, 39.8, 287.9, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  sa(100.0, 39.8, 103.0, 39.8, head: true, pen: 0.80pt, color: luma(50%))
  bl(34.9, 42.7, text(size: 8.0pt, [构建]))  // Utopia-Ita
  bl(76.6, 41.8, text(size: 8.0pt, [简化]))  // Utopia-Ita
  bl(152.1, 20.0, text(size: 8.0pt, [合并]))  // Utopia-Ita
  bl(132.1, 41.8, text(size: 8.0pt, emph("Briggs")))  // Utopia-Ita
  bl(169.3, 41.8, text(size: 8.0pt, emph("George")))  // Utopia-Ita
  bl(231.1, 24.8, text(size: 8.0pt, emph("Brute")))  // Utopia-Ita
  bl(231.1, 35.9, text(size: 8.0pt, [简化]))  // Utopia-Ita
  bl(306.3, 42.7, text(size: 8.0pt, [选择]))  // Utopia-Ita
})

