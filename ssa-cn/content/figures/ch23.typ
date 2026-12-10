#import "cfg.typ": *

// 第 23 章插图（原书 pp. 344–355）。图 23.1–23.7 由原图矢量数据逐项转写（rawgen.py），去掉 TikZ 软阴影；
// 图 23.8 原为位图，按其内容重画。
#let bl(x, y, body) = at(x - 60, y, box(width: 120pt, height: 0pt, align(center, text(top-edge: "baseline", bottom-edge: "baseline", body))))

#let fig-23-1 = fig(340.0, 488.0, {
  sa(10.2, 28.6, 109.7, 28.6, head: false, pen: 0.80pt)
  sa(10.2, 33.3, 109.7, 33.3, head: false, pen: 0.80pt)
  sa(10.2, 87.9, 109.7, 87.9, head: false, pen: 0.80pt)
  at(124.3, 6.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(169.2, 6.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(214.2, 6.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(259.2, 6.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(304.1, 6.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(200.8, 24.4, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(290.7, 24.4, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(245.8, 48.3, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(155.8, 64.2, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(124.3, 93.5, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((141.4, 19.3), (141.4, 38.9), (142.5, 54.3), (155.2, 65.0), pen: 0.40pt, head: true)
  cubic-arrow((186.3, 19.3), (186.3, 24.2), (198.7, 24.0), (200.2, 25.2), pen: 0.40pt, head: true)
  cubic-arrow((231.3, 19.3), (231.3, 24.2), (218.8, 23.9), (217.3, 25.2), pen: 0.40pt, head: true)
  cubic-arrow((276.3, 19.3), (276.3, 24.2), (288.7, 24.0), (290.1, 25.2), pen: 0.40pt, head: true)
  cubic-arrow((321.3, 19.3), (321.2, 24.2), (308.8, 23.9), (307.3, 25.2), pen: 0.40pt, head: true)
  cubic-arrow((215.0, 37.7), (222.4, 43.8), (240.1, 44.8), (245.2, 49.1), pen: 0.40pt, head: true)
  cubic-arrow((293.5, 38.7), (287.2, 46.1), (267.5, 44.7), (262.3, 49.1), pen: 0.40pt, head: true)
  cubic-arrow((249.6, 63.4), (243.5, 74.0), (181.6, 61.9), (173.5, 66.6), pen: 0.40pt, head: true)
  cubic-arrow((159.7, 79.3), (154.6, 88.2), (150.3, 84.5), (146.7, 90.7), pen: 0.40pt, head: true)
  at(68.9, 135.7, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(111.4, 135.7, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(154.0, 135.7, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(196.6, 135.7, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(239.2, 135.7, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(140.5, 152.3, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(225.7, 152.3, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(68.9, 176.9, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(131.4, 176.6, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(216.6, 176.6, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(182.0, 193.2, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(94.0, 208.0, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(68.9, 232.6, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((128.6, 148.8), (128.5, 152.9), (139.1, 152.4), (139.9, 153.0), pen: 0.40pt, head: true)
  cubic-arrow((171.1, 148.8), (171.1, 153.6), (158.4, 151.9), (157.1, 153.0), pen: 0.40pt, head: true)
  cubic-arrow((213.7, 148.8), (213.7, 152.9), (224.3, 152.3), (225.1, 153.0), pen: 0.40pt, head: true)
  cubic-arrow((256.3, 148.8), (256.3, 153.6), (243.6, 151.9), (242.3, 153.0), pen: 0.40pt, head: true)
  sa(86.0, 148.8, 86.0, 173.7, head: true, pen: 0.40pt)
  sa(148.5, 168.4, 148.5, 173.4, head: true, pen: 0.40pt)
  sa(233.7, 168.4, 233.7, 173.4, head: true, pen: 0.40pt)
  cubic-arrow((156.5, 189.7), (162.3, 194.6), (177.9, 191.0), (181.4, 193.9), pen: 0.40pt, head: true)
  cubic-arrow((228.1, 189.7), (222.4, 196.5), (203.0, 190.2), (198.5, 193.9), pen: 0.40pt, head: true)
  cubic-arrow((86.0, 190.1), (86.0, 199.0), (88.8, 205.0), (93.4, 208.8), pen: 0.40pt, head: true)
  cubic-arrow((185.9, 208.2), (179.8, 218.7), (119.5, 205.9), (111.6, 210.4), pen: 0.40pt, head: true)
  cubic-arrow((97.9, 223.1), (94.7, 228.5), (93.0, 227.0), (91.3, 229.8), pen: 0.40pt, head: true)
  at(68.3, 274.8, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(110.8, 274.8, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(153.4, 274.8, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(196.0, 274.8, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(238.6, 274.8, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(68.3, 296.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(110.8, 296.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(153.4, 296.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(201.1, 338.8, 194.8, 327.9, head: false, pen: 0.40pt)
  sa(194.8, 327.9, 231.4, 327.9, head: false, pen: 0.40pt)
  sa(231.4, 327.9, 225.2, 338.8, head: true, pen: 0.40pt)
  sa(201.1, 338.8, 225.2, 338.8, head: true, pen: 0.40pt)
  sa(237.4, 327.9, 243.7, 338.8, head: true, pen: 0.40pt)
  sa(237.4, 327.9, 274.0, 327.9, head: false, pen: 0.40pt)
  sa(274.0, 327.9, 267.7, 338.8, head: false, pen: 0.40pt)
  sa(267.7, 338.8, 243.7, 338.8, head: true, pen: 0.40pt)
  at(226.2, 342.4, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(217.0, 366.7, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(68.3, 389.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(139.2, 389.1, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(217.0, 388.0, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(189.0, 405.7, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(106.1, 429.6, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(68.3, 454.2, rect(width: 34.2pt, height: 13.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(85.4, 287.9, 85.4, 292.9, head: true, pen: 0.40pt)
  sa(128.0, 287.9, 128.0, 292.9, head: true, pen: 0.40pt)
  sa(170.5, 287.9, 170.5, 292.9, head: true, pen: 0.40pt)
  cubic-arrow((128.0, 309.3), (128.0, 321.9), (206.8, 315.1), (206.8, 324.8), pen: 0.40pt, head: true)
  cubic-arrow((213.1, 287.9), (213.1, 303.7), (219.5, 312.0), (219.5, 324.8), pen: 0.40pt, head: true)
  cubic-arrow((170.5, 309.3), (170.5, 321.9), (249.4, 315.1), (249.4, 324.8), pen: 0.40pt, head: true)
  cubic-arrow((255.7, 287.9), (255.7, 303.7), (262.1, 312.0), (262.1, 324.8), pen: 0.40pt, head: true)
  cubic-arrow((213.1, 339.0), (213.1, 345.2), (223.1, 341.1), (225.5, 343.2), pen: 0.40pt, head: true)
  cubic-arrow((255.7, 339.0), (255.7, 345.4), (245.3, 341.0), (242.7, 343.2), pen: 0.40pt, head: true)
  sa(85.4, 309.3, 85.4, 385.9, head: true, pen: 0.40pt)
  sa(234.1, 358.5, 234.1, 363.5, head: true, pen: 0.40pt)
  cubic-arrow((255.7, 339.0), (255.7, 345.4), (245.3, 341.0), (242.7, 343.2), pen: 0.40pt, head: true)
  cubic-arrow((234.1, 358.5), (234.1, 364.5), (168.8, 385.1), (166.6, 387.0), pen: 0.40pt, head: true)
  sa(234.1, 379.9, 234.1, 384.8, head: true, pen: 0.40pt)
  cubic-arrow((85.4, 402.3), (85.4, 413.9), (98.9, 424.8), (105.5, 430.4), pen: 0.40pt, head: true)
  cubic-arrow((156.3, 402.3), (156.3, 407.7), (186.5, 404.9), (188.4, 406.5), pen: 0.40pt, head: true)
  cubic-arrow((234.1, 401.2), (234.1, 406.2), (207.0, 405.2), (205.5, 406.5), pen: 0.40pt, head: true)
  cubic-arrow((192.9, 420.8), (187.1, 430.7), (129.1, 424.9), (122.7, 430.4), pen: 0.40pt, head: true)
  cubic-arrow((110.0, 444.6), (104.9, 453.5), (85.4, 443.7), (85.4, 451.0), pen: 0.40pt, head: true)
  bl(15.6, 42.7, text(size: 5.5pt, "1"))  // Utopia-Bol
  bl(39.9, 42.7, text(size: 8.5pt, raw("variable")))  // LMMono9-Re
  bl(64.4, 42.7, text(size: 8.5pt, raw("X")))  // LMMono9-Re
  bl(75.5, 42.7, text(size: 8.5pt, raw("is")))  // LMMono9-Re
  bl(76.0, 52.7, text(size: 8.5pt, raw("std_logic_vector(0..7)")))  // LMMono9-Re
  bl(15.6, 72.6, text(size: 5.5pt, "2"))  // Utopia-Bol
  bl(26.2, 72.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(15.6, 82.6, text(size: 5.5pt, "3"))  // Utopia-Bol
  bl(24.3, 82.6, text(size: 8.5pt, raw("X")))  // LMMono9-Re
  bl(35.5, 82.6, text(size: 8.5pt, raw("<=")))  // LMMono9-Re
  bl(73.2, 82.6, text(size: 8.5pt, raw("(A*B)-(C*D)+F")))  // LMMono9-Re
  bl(141.4, 14.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(186.3, 14.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(231.3, 14.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(276.3, 14.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(321.2, 14.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(208.8, 34.7, text(size: 8.0pt, "×"))  // MathDesign
  bl(298.7, 34.7, text(size: 8.0pt, "×"))  // MathDesign
  bl(253.7, 58.6, text(size: 8.0pt, "−"))  // MathDesign
  bl(163.8, 74.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(141.4, 101.9, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(86.0, 144.0, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(128.5, 144.0, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(171.1, 144.0, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(213.7, 144.0, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(256.3, 144.0, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(148.5, 162.6, text(size: 8.0pt, "×"))  // MathDesign
  bl(233.7, 162.6, text(size: 8.0pt, "×"))  // MathDesign
  bl(86.0, 185.3, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(148.5, 184.9, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(233.7, 184.9, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(190.0, 203.5, text(size: 8.0pt, "−"))  // MathDesign
  bl(101.9, 218.2, text(size: 8.0pt, "+"))  // MathDesign
  bl(86.0, 241.0, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(85.4, 283.1, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(128.0, 283.1, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(170.5, 283.1, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(213.1, 283.1, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(255.7, 283.1, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(85.4, 304.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(128.0, 304.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(170.5, 304.5, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(213.1, 336.0, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(255.7, 336.0, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(234.1, 352.7, text(size: 8.0pt, "×"))  // MathDesign
  bl(234.1, 375.1, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(85.4, 397.4, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(156.3, 397.4, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(234.1, 396.4, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(197.0, 416.0, text(size: 8.0pt, "−"))  // MathDesign
  bl(114.1, 439.8, text(size: 8.0pt, "+"))  // MathDesign
  bl(85.4, 462.6, text(size: 8.0pt, [寄存器]))  // Utopia-Reg
  bl(49.1, 121.5, text(size: 8pt, [(a) VHDL 源代码]))
  bl(216.4, 121.5, text(size: 8pt, [(b) 简单的硬件设计]))
  bl(154.3, 260.6, text(size: 8pt, [(c) 流水线化的硬件设计]))
  bl(152.8, 482.2, text(size: 8pt, [(d) 共享资源的设计]))
})

#let fig-23-2 = fig(340.0, 154.0, {
  sa(10.0, 50.7, 109.5, 50.7, head: false, pen: 0.80pt)
  sa(10.0, 55.4, 109.5, 55.4, head: false, pen: 0.80pt)
  sa(27.2, 87.7, 27.2, 77.7, head: false, pen: 0.40pt)
  sa(27.2, 108.0, 27.2, 97.7, head: false, pen: 0.40pt)
  sa(27.4, 107.8, 31.3, 107.8, head: false, pen: 0.40pt)
  sa(10.0, 133.8, 109.5, 133.8, head: false, pen: 0.80pt)
  sa(116.7, 50.7, 216.2, 50.7, head: false, pen: 0.80pt)
  sa(116.7, 55.4, 216.2, 55.4, head: false, pen: 0.80pt)
  sa(133.8, 87.7, 133.8, 77.7, head: false, pen: 0.40pt)
  sa(133.8, 108.0, 133.8, 97.7, head: false, pen: 0.40pt)
  sa(134.0, 107.8, 138.0, 107.8, head: false, pen: 0.40pt)
  sa(116.7, 133.8, 216.2, 133.8, head: false, pen: 0.80pt)
  sa(266.7, 64.8, 260.4, 53.9, head: false, pen: 0.40pt)
  sa(260.4, 53.9, 297.0, 53.9, head: false, pen: 0.40pt)
  sa(297.0, 53.9, 290.8, 64.8, head: false, pen: 0.40pt)
  sa(290.8, 64.8, 266.7, 64.8, head: false, pen: 0.40pt)
  at(262.3, 29.8, rect(width: 12.1pt, height: 11.8pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(283.0, 29.8, rect(width: 12.1pt, height: 11.8pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(251.1, 59.3, 240.1, 48.3, head: false, pen: 0.40pt)
  sa(240.1, 48.3, 229.0, 59.3, head: false, pen: 0.40pt)
  sa(229.0, 59.3, 240.1, 70.4, head: false, pen: 0.40pt)
  sa(240.1, 70.4, 251.1, 59.3, head: false, pen: 0.40pt)
  at(263.0, 8.0, rect(width: 10.8pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(283.5, 6.1, rect(width: 11.1pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(272.7, 77.1, rect(width: 12.1pt, height: 11.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(295.2, 95.4, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(297.8, 123.7, rect(width: 10.7pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(268.4, 17.6, 268.4, 26.6, head: true, pen: 0.40pt)
  sa(289.1, 17.6, 289.1, 26.6, head: true, pen: 0.40pt)
  sa(278.7, 65.0, 278.7, 73.9, head: true, pen: 0.40pt)
  sa(251.4, 59.3, 260.3, 59.3, head: true, pen: 0.40pt)
  sa(303.2, 111.5, 303.2, 120.5, head: true, pen: 0.40pt)
  cubic-arrow((268.4, 41.8), (268.4, 46.7), (272.4, 48.8), (272.4, 50.7), pen: 0.40pt, head: true)
  cubic-arrow((289.1, 41.8), (289.1, 46.7), (285.1, 48.8), (285.1, 50.7), pen: 0.40pt, head: true)
  cubic-arrow((278.7, 89.2), (278.7, 97.3), (292.7, 90.9), (296.0, 94.8), pen: 0.40pt, head: true)
  cubic-arrow((324.2, 89.2), (324.2, 96.1), (312.9, 91.8), (310.4, 94.8), pen: 0.40pt, head: true)
  bl(15.4, 64.8, text(size: 5.5pt, "1"))  // Utopia-Bol
  bl(24.3, 64.8, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(33.1, 64.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(42.5, 64.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(15.4, 74.8, text(size: 5.5pt, "2"))  // Utopia-Bol
  bl(24.6, 74.8, text(size: 8.0pt, "if"))  // Utopia-Bol
  bl(30.5, 74.8, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(45.1, 74.8, text(size: 8.0pt, "then"))  // Utopia-Bol
  bl(15.4, 84.7, text(size: 5.5pt, "3"))  // Utopia-Bol
  bl(38.9, 84.7, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(47.1, 84.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(54.8, 84.7, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(15.4, 94.7, text(size: 5.5pt, "4"))  // Utopia-Bol
  bl(29.1, 94.7, text(size: 8.0pt, "else"))  // Utopia-Bol
  bl(15.4, 104.6, text(size: 5.5pt, "5"))  // Utopia-Bol
  bl(38.9, 104.6, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(47.1, 104.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(55.0, 104.6, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(15.4, 118.4, text(size: 5.5pt, "6"))  // Utopia-Bol
  bl(15.4, 128.4, text(size: 5.5pt, "7"))  // Utopia-Bol
  bl(24.2, 128.4, text(size: 8.0pt, emph("v")))  // Utopia-Ita
  bl(32.8, 128.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(39.7, 128.4, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(46.6, 128.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(54.0, 128.4, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(122.1, 64.8, text(size: 5.5pt, "1"))  // Utopia-Bol
  bl(131.0, 64.8, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(139.8, 64.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(149.2, 64.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(122.1, 74.8, text(size: 5.5pt, "2"))  // Utopia-Bol
  bl(131.3, 74.8, text(size: 8.0pt, "if"))  // Utopia-Bol
  bl(137.2, 74.8, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(151.8, 74.8, text(size: 8.0pt, "then"))  // Utopia-Bol
  bl(122.1, 84.7, text(size: 5.5pt, "3"))  // Utopia-Bol
  bl(145.6, 84.7, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(148.8, 86.3, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(155.2, 86.3, text(size: 8.0pt, "←"))  // MathDesign
  bl(163.8, 84.7, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(122.1, 94.7, text(size: 5.5pt, "4"))  // Utopia-Bol
  bl(135.8, 94.7, text(size: 8.0pt, "else"))  // Utopia-Bol
  bl(122.1, 104.6, text(size: 5.5pt, "5"))  // Utopia-Bol
  bl(145.6, 104.6, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(148.8, 106.2, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(155.2, 106.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(164.0, 104.6, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(122.1, 118.4, text(size: 5.5pt, "6"))  // Utopia-Bol
  bl(130.2, 118.4, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(133.5, 120.0, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(139.8, 120.0, text(size: 8.0pt, "←"))  // MathDesign
  bl(149.3, 118.4, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(153.9, 118.4, text(size: 8.0pt, "("))  // MathDesign
  bl(156.7, 118.4, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(159.9, 120.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(162.9, 118.4, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(166.4, 118.4, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(169.7, 120.0, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(172.9, 118.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(122.1, 128.4, text(size: 5.5pt, "7"))  // Utopia-Bol
  bl(130.9, 128.4, text(size: 8.0pt, emph("v")))  // Utopia-Ita
  bl(139.5, 128.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(146.4, 128.4, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(149.7, 130.0, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(154.8, 130.0, text(size: 8.0pt, "+"))  // MathDesign
  bl(163.1, 128.4, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(278.7, 61.9, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(266.6, 37.3, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(269.8, 38.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(287.2, 37.3, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(290.5, 38.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(239.6, 60.4, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(267.9, 14.7, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(288.6, 14.7, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(276.9, 84.6, text(size: 8.0pt, emph("t")))  // Utopia-Ita
  bl(280.1, 86.2, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(303.2, 105.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(302.7, 130.4, text(size: 8.0pt, emph("v")))  // Utopia-Ita
  bl(54.0, 148.1, text(size: 8pt, [(a) 原始代码]))
  bl(164.2, 148.1, text(size: 8pt, [(b) SSA 形式]))
  bl(266.1, 148.1, text(size: 8pt, [(c) 硬件映射]))
})

#let fig-23-3 = fig(340.0, 329.0, {
  at(60.9, 61.4, rect(width: 62.0pt, height: 13.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(21.2, 98.3, rect(width: 62.0pt, height: 21.6pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(100.6, 98.3, rect(width: 62.0pt, height: 13.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(60.9, 143.0, rect(width: 62.0pt, height: 13.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(85.0, 75.4, 65.0, 96.0, head: true, pen: 0.40pt)
  sa(99.6, 75.4, 121.8, 96.1, head: true, pen: 0.40pt)
  sa(62.9, 120.1, 82.9, 140.6, head: true, pen: 0.40pt)
  sa(125.3, 112.4, 100.2, 140.5, head: true, pen: 0.40pt)
  at(245.3, 17.1, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(224.9, 17.1, rect(width: 63.1pt, height: 29.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(245.3, 22.8, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(252.0, 12.0, 252.0, 19.6, head: true, pen: 0.40pt)
  at(217.8, 69.3, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(224.5, 80.4, 224.5, 90.6, head: true, pen: 0.40pt)
  at(202.1, 84.0, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(208.8, 73.2, 208.8, 80.8, head: true, pen: 0.40pt)
  at(185.9, 66.7, rect(width: 61.5pt, height: 30.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(281.6, 69.3, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(257.6, 66.7, rect(width: 61.5pt, height: 30.8pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(244.4, 127.9, 238.2, 117.0, head: false, pen: 0.40pt)
  sa(238.2, 117.0, 274.7, 117.0, head: false, pen: 0.40pt)
  sa(274.7, 117.0, 268.5, 127.9, head: false, pen: 0.40pt)
  sa(268.5, 127.9, 244.4, 127.9, head: false, pen: 0.40pt)
  sa(230.1, 122.5, 238.1, 122.5, head: true, pen: 0.40pt)
  at(249.7, 143.0, rect(width: 13.5pt, height: 11.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(225.4, 114.2, rect(width: 62.0pt, height: 42.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  cubic-arrow((252.0, 34.0), (252.0, 53.6), (288.4, 49.4), (288.4, 66.1), pen: 0.40pt, head: true)
  cubic-arrow((252.0, 34.0), (252.0, 51.4), (224.5, 51.6), (224.5, 66.1), pen: 0.40pt, head: true)
  cubic-arrow((208.8, 95.1), (208.8, 113.3), (250.1, 98.7), (250.1, 113.9), pen: 0.40pt, head: true)
  cubic-arrow((288.4, 80.4), (288.4, 97.8), (262.8, 99.5), (262.8, 113.9), pen: 0.40pt, head: true)
  sa(256.4, 128.1, 256.4, 139.8, head: true, pen: 0.40pt)
  at(115.3, 231.1, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(122.1, 220.2, 122.1, 227.9, head: true, pen: 0.40pt)
  at(94.1, 209.9, rect(width: 64.7pt, height: 36.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(222.4, 214.1, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(229.1, 225.2, 229.1, 235.3, head: true, pen: 0.40pt)
  at(206.6, 232.0, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(213.4, 221.1, 213.4, 228.8, head: true, pen: 0.40pt)
  at(188.9, 209.9, rect(width: 64.7pt, height: 37.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(115.3, 268.6, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(94.1, 264.4, rect(width: 64.7pt, height: 19.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(209.6, 268.6, rect(width: 13.5pt, height: 11.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(188.5, 264.4, rect(width: 64.7pt, height: 19.4pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(270.4, 190.9, 270.4, 307.7, head: false, pen: 0.40pt)
  sa(270.4, 307.7, 286.4, 307.7, head: false, pen: 0.40pt)
  sa(286.4, 307.7, 286.4, 190.9, head: false, pen: 0.40pt)
  sa(286.4, 190.9, 270.4, 190.9, head: false, pen: 0.40pt)
  sa(54.1, 186.0, 54.1, 302.8, head: false, pen: 0.40pt)
  sa(54.1, 302.8, 67.7, 302.8, head: false, pen: 0.40pt)
  sa(67.7, 302.8, 67.7, 186.0, head: false, pen: 0.40pt)
  sa(67.7, 186.0, 54.1, 186.0, head: false, pen: 0.40pt)
  sa(270.3, 196.6, 83.2, 196.6, head: true, pen: 0.60pt, color: luma(100%))
  sa(270.3, 261.0, 83.2, 261.0, head: true, pen: 0.60pt, color: luma(100%))
  sa(80.2, 254.0, 267.3, 254.0, head: true, pen: 0.60pt, color: luma(100%))
  sa(80.2, 302.0, 267.3, 302.0, head: true, pen: 0.60pt, color: luma(100%))
  sa(229.1, 196.6, 229.1, 210.9, head: true, pen: 0.40pt)
  sa(122.1, 242.2, 122.1, 251.0, head: true, pen: 0.40pt)
  sa(213.4, 243.1, 213.4, 251.0, head: true, pen: 0.40pt)
  sa(122.1, 261.0, 122.1, 265.4, head: true, pen: 0.40pt)
  sa(216.4, 261.0, 216.4, 265.4, head: true, pen: 0.40pt)
  sa(122.1, 279.7, 122.1, 299.0, head: true, pen: 0.40pt)
  sa(216.4, 279.8, 216.4, 299.0, head: true, pen: 0.40pt)
  bl(66.0, 69.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(69.7, 71.1, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(76.1, 71.1, text(size: 8.0pt, "←"))  // MathDesign
  bl(86.6, 69.5, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(71.6, 58.2, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(27.9, 105.7, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(36.6, 105.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(45.2, 105.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(49.0, 107.3, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(54.1, 107.3, text(size: 8.0pt, "+"))  // MathDesign
  bl(62.4, 105.7, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(26.3, 115.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(30.0, 117.2, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(36.4, 117.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(46.9, 115.6, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(26.4, 95.3, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(107.4, 106.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(116.1, 106.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(124.7, 106.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(128.4, 108.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(133.5, 108.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(141.8, 106.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(148.9, 95.3, text(size: 8.0pt, "BB2"))  // Utopia-Reg
  bl(66.0, 151.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(69.7, 153.5, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(76.1, 153.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(85.6, 151.9, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(90.2, 151.9, text(size: 8.0pt, "("))  // MathDesign
  bl(93.9, 151.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(97.6, 153.5, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(100.6, 151.9, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(104.4, 151.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(108.7, 153.5, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(111.9, 151.9, text(size: 8.0pt, ")"))  // MathDesign
  bl(69.5, 139.8, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(250.4, 23.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(254.1, 25.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(225.3, 13.9, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(250.4, 29.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(254.1, 31.1, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(222.9, 76.0, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(226.6, 77.6, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(207.2, 90.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(210.9, 92.3, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(184.2, 63.6, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(286.7, 76.0, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(290.5, 77.6, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(314.1, 63.6, text(size: 8.0pt, "BB2"))  // Utopia-Reg
  bl(256.4, 125.0, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(254.8, 149.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(258.6, 151.3, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(288.1, 111.0, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(120.4, 237.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(124.2, 239.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(83.8, 213.2, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(227.5, 220.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(231.2, 222.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(211.7, 238.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(215.5, 240.3, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(178.6, 213.8, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(120.4, 275.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(124.2, 276.9, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(83.8, 285.1, text(size: 8.0pt, "BB2"))  // Utopia-Reg
  bl(214.7, 275.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(218.5, 276.9, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(178.2, 285.2, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(92.0, 171.9, text(size: 8pt, [(a) CFG]))
  bl(241.1, 171.9, text(size: 8pt, [(b) 空间映射]))
  bl(159.6, 322.7, text(size: 8pt, [(c) 时间映射]))
  at(270.4, 190.9, rect(width: 16.0pt, height: 116.8pt, fill: white, stroke: 0.4pt, radius: 2pt))
  at(270.4, 190.9, box(width: 16pt, height: 116.8pt, align(center + horizon, rotate(-90deg, reflow: true, text(size: 9pt)[存储]))))
  at(52.5, 184.4, rect(width: 16.0pt, height: 116.8pt, fill: white, stroke: 0.4pt, radius: 2pt))
  at(52.5, 184.4, box(width: 16pt, height: 116.8pt, align(center + horizon, rotate(-90deg, reflow: true, text(size: 9pt)[执行控制器]))))
  sa(70.0, 254.2, 270.0, 254.2, head: true, pen: 0.6pt)
  sa(270.0, 256.8, 70.0, 256.8, head: true, pen: 0.6pt)
  sa(70.0, 299.2, 270.0, 299.2, head: true, pen: 0.6pt)
  sa(270.0, 301.8, 70.0, 301.8, head: true, pen: 0.6pt)
})

#let fig-23-4 = fig(340.0, 347.0, {
  at(145.2, 7.2, rect(width: 62.0pt, height: 21.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(105.4, 51.5, rect(width: 62.0pt, height: 31.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(184.9, 51.5, rect(width: 62.0pt, height: 21.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(145.2, 106.4, rect(width: 62.0pt, height: 23.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(167.5, 28.6, 151.2, 49.0, head: true, pen: 0.40pt)
  sa(185.8, 28.6, 204.0, 49.0, head: true, pen: 0.40pt)
  sa(149.1, 83.6, 165.1, 103.9, head: true, pen: 0.40pt)
  sa(207.9, 73.6, 186.3, 103.8, head: true, pen: 0.40pt)
  at(63.8, 184.5, rect(width: 10.9pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(86.3, 183.6, rect(width: 11.1pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(69.2, 173.6, 69.2, 181.3, head: true, pen: 0.40pt)
  sa(91.9, 172.7, 91.9, 180.4, head: true, pen: 0.40pt)
  at(49.9, 171.2, rect(width: 61.5pt, height: 26.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(45.3, 220.5, rect(width: 10.9pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(50.8, 230.2, 50.8, 240.3, head: true, pen: 0.40pt)
  at(64.7, 219.6, rect(width: 11.1pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(28.3, 235.2, rect(width: 10.9pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(33.8, 223.7, 33.8, 232.1, head: true, pen: 0.40pt)
  at(21.3, 217.0, rect(width: 61.5pt, height: 30.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(113.0, 220.5, rect(width: 10.9pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(132.4, 219.6, rect(width: 11.1pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(97.5, 217.0, rect(width: 61.5pt, height: 30.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(57.2, 279.6, 50.9, 268.8, head: false, pen: 0.40pt)
  sa(50.9, 268.8, 87.5, 268.8, head: false, pen: 0.40pt)
  sa(87.5, 268.8, 81.3, 279.6, head: false, pen: 0.40pt)
  sa(81.3, 279.6, 57.2, 279.6, head: false, pen: 0.40pt)
  sa(103.7, 279.6, 97.5, 268.8, head: false, pen: 0.40pt)
  sa(97.5, 268.8, 134.1, 268.8, head: false, pen: 0.40pt)
  sa(134.1, 268.8, 127.8, 279.6, head: false, pen: 0.40pt)
  sa(127.8, 279.6, 103.7, 279.6, head: false, pen: 0.40pt)
  sa(42.8, 274.2, 50.8, 274.2, head: true, pen: 0.40pt)
  at(63.8, 294.7, rect(width: 10.9pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(110.2, 294.7, rect(width: 11.1pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(38.4, 266.2, rect(width: 108.3pt, height: 59.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  cubic-arrow((69.2, 194.1), (69.2, 215.9), (118.4, 198.6), (118.4, 217.3), pen: 0.40pt, head: true)
  cubic-arrow((91.9, 195.1), (91.9, 215.3), (137.9, 199.2), (137.9, 216.4), pen: 0.40pt, head: true)
  cubic-arrow((69.2, 194.1), (69.2, 206.6), (50.8, 207.8), (50.8, 217.3), pen: 0.40pt, head: true)
  cubic-arrow((91.9, 195.1), (91.9, 207.8), (70.3, 206.7), (70.3, 216.4), pen: 0.40pt, head: true)
  cubic-arrow((33.8, 244.9), (33.8, 259.5), (62.9, 253.9), (62.9, 265.6), pen: 0.40pt, head: true)
  cubic-arrow((118.4, 230.2), (118.4, 252.6), (75.6, 246.1), (75.6, 265.6), pen: 0.40pt, head: true)
  cubic-arrow((70.3, 231.1), (70.3, 252.2), (109.4, 247.5), (109.4, 265.6), pen: 0.40pt, head: true)
  cubic-arrow((137.9, 231.1), (137.9, 247.0), (122.2, 252.7), (122.2, 265.6), pen: 0.40pt, head: true)
  sa(69.2, 279.8, 69.2, 291.5, head: true, pen: 0.40pt)
  sa(115.8, 279.8, 115.8, 291.5, head: true, pen: 0.40pt)
  sa(115.8, 306.2, 115.8, 320.0, head: true, pen: 0.40pt)
  sa(84.6, 274.2, 100.4, 274.2, head: false, pen: 0.40pt)
  at(229.6, 183.1, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(252.5, 183.0, rect(width: 12.9pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(236.3, 172.2, 236.3, 180.0, head: true, pen: 0.40pt)
  sa(259.0, 172.0, 259.0, 179.8, head: true, pen: 0.40pt)
  at(216.8, 169.8, rect(width: 61.5pt, height: 27.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(209.7, 219.9, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(216.4, 231.1, 216.4, 241.2, head: true, pen: 0.40pt)
  at(229.4, 219.8, rect(width: 12.9pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(193.9, 234.6, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(200.6, 223.8, 200.6, 231.4, head: true, pen: 0.40pt)
  at(187.4, 217.2, rect(width: 61.5pt, height: 31.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(287.8, 219.9, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(307.6, 219.8, rect(width: 12.9pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(273.4, 217.2, rect(width: 61.5pt, height: 31.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(224.3, 279.7, 218.0, 268.9, head: false, pen: 0.40pt)
  sa(218.0, 268.9, 254.6, 268.9, head: false, pen: 0.40pt)
  sa(254.6, 268.9, 248.3, 279.7, head: false, pen: 0.40pt)
  sa(248.3, 279.7, 224.3, 279.7, head: false, pen: 0.40pt)
  at(260.5, 268.7, rect(width: 12.9pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(209.9, 274.3, 217.9, 274.3, head: true, pen: 0.40pt)
  at(229.6, 294.8, rect(width: 13.5pt, height: 11.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(205.1, 266.1, rect(width: 84.4pt, height: 59.3pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  cubic-arrow((236.3, 194.3), (236.3, 219.0), (294.5, 195.0), (294.5, 216.7), pen: 0.40pt, head: true)
  cubic-arrow((259.0, 194.4), (259.0, 218.0), (314.0, 196.0), (314.0, 216.6), pen: 0.40pt, head: true)
  cubic-arrow((236.3, 194.3), (236.3, 206.9), (216.4, 207.1), (216.4, 216.7), pen: 0.40pt, head: true)
  cubic-arrow((259.0, 194.4), (259.0, 207.7), (235.9, 206.3), (235.9, 216.6), pen: 0.40pt, head: true)
  cubic-arrow((200.6, 245.8), (200.6, 260.3), (229.9, 254.2), (229.9, 265.7), pen: 0.40pt, head: true)
  cubic-arrow((294.5, 231.1), (294.5, 256.0), (242.7, 243.7), (242.7, 265.7), pen: 0.40pt, head: true)
  cubic-arrow((259.0, 194.4), (259.0, 223.5), (266.9, 239.4), (266.9, 265.5), pen: 0.40pt, head: true)
  cubic-arrow((259.0, 194.4), (259.0, 223.5), (266.9, 239.4), (266.9, 265.5), pen: 0.40pt, head: true)
  sa(236.3, 279.9, 236.3, 291.7, head: true, pen: 0.40pt)
  sa(266.9, 280.2, 266.9, 294.0, head: true, pen: 0.40pt)
  bl(150.3, 13.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(154.0, 15.5, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(160.4, 15.5, text(size: 8.0pt, "←"))  // MathDesign
  bl(170.9, 13.9, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(150.3, 23.8, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(153.4, 25.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(159.8, 25.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(170.3, 23.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(150.6, 4.0, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(112.2, 58.9, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(120.9, 58.9, text(size: 8.0pt, "←"))  // MathDesign
  bl(129.5, 58.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(133.2, 60.5, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(138.3, 60.5, text(size: 8.0pt, "+"))  // MathDesign
  bl(146.6, 58.9, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(110.5, 68.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(114.3, 70.4, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(120.7, 70.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(131.1, 68.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(112.2, 78.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(120.9, 78.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(129.5, 78.8, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(132.6, 80.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(137.8, 80.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(146.1, 78.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(103.3, 48.4, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(191.6, 58.9, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(200.3, 58.9, text(size: 8.0pt, "←"))  // MathDesign
  bl(208.9, 58.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(212.7, 60.5, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(217.8, 60.5, text(size: 8.0pt, "+"))  // MathDesign
  bl(226.1, 58.9, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(191.6, 68.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(200.3, 68.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(208.9, 68.8, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(212.1, 70.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(217.2, 70.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(225.5, 68.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(237.1, 48.4, text(size: 8.0pt, "BB2"))  // Utopia-Reg
  bl(150.3, 115.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(154.0, 116.7, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(160.4, 116.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(169.8, 115.1, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(174.4, 115.1, text(size: 8.0pt, "("))  // MathDesign
  bl(178.1, 115.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(181.8, 116.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(184.9, 115.1, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(188.6, 115.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(193.0, 116.7, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(196.2, 115.1, text(size: 8.0pt, ")"))  // MathDesign
  bl(151.9, 125.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(160.6, 125.0, text(size: 8.0pt, "←"))  // MathDesign
  bl(169.2, 125.0, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(172.4, 126.6, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(177.5, 126.6, text(size: 8.0pt, "+"))  // MathDesign
  bl(185.8, 125.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(145.6, 103.2, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(68.9, 191.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(91.5, 190.3, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(51.5, 168.0, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(50.4, 227.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(69.8, 226.3, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(33.4, 241.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(20.1, 214.0, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(118.1, 227.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(137.5, 226.3, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(153.7, 214.0, text(size: 8.0pt, "BB2"))  // Utopia-Reg
  bl(69.2, 276.8, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(115.8, 276.8, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(68.9, 301.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(115.3, 301.4, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(154.3, 263.0, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(234.7, 189.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(238.4, 191.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(257.7, 189.7, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(260.8, 191.3, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(217.8, 166.6, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(214.8, 226.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(218.5, 228.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(234.6, 226.4, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(237.7, 228.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(199.0, 241.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(202.7, 242.9, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(185.6, 214.1, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(292.9, 226.6, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(296.6, 228.2, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(312.7, 226.4, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(315.8, 228.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(330.0, 214.1, text(size: 8.0pt, "BB2"))  // Utopia-Reg
  bl(236.3, 276.9, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(265.6, 275.4, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(268.8, 277.0, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(234.7, 301.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(238.4, 303.1, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(299.7, 268.3, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(172.6, 144.6, text(size: 8pt, [(a) CFG]))
  at(55.2 - 90, 340.5, box(width: 180pt, height: 0pt, align(center, text(size: 8pt, top-edge: "baseline", bottom-edge: "baseline")[(b) 基于活跃性的朴素多路选择器放置])))
  bl(255.9, 340.5, text(size: 8pt, [(c) 基于 ϕ 函数的多路选择器放置]))
}, grow: (12, 3, 0, 0))

#let fig-23-5 = fig(340.0, 235.0, {
  sa(8.4, 36.1, 107.9, 36.1, head: false, pen: 0.80pt)
  sa(8.4, 40.9, 107.9, 40.9, head: false, pen: 0.80pt)
  sa(25.5, 63.2, 25.5, 53.3, head: false, pen: 0.40pt)
  sa(25.5, 83.5, 25.5, 73.2, head: false, pen: 0.40pt)
  sa(25.7, 83.3, 29.7, 83.3, head: false, pen: 0.40pt)
  sa(8.4, 99.3, 107.9, 99.3, head: false, pen: 0.80pt)
  sa(8.4, 131.0, 107.9, 131.0, head: false, pen: 0.80pt)
  sa(8.4, 135.8, 107.9, 135.8, head: false, pen: 0.80pt)
  sa(25.5, 168.1, 25.5, 158.1, head: false, pen: 0.40pt)
  sa(25.5, 188.4, 25.5, 178.0, head: false, pen: 0.40pt)
  sa(25.7, 188.2, 29.7, 188.2, head: false, pen: 0.40pt)
  sa(8.4, 214.1, 107.9, 214.1, head: false, pen: 0.80pt)
  at(241.3, 28.7, rect(width: 13.5pt, height: 11.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(248.0, 17.9, 248.0, 25.5, head: true, pen: 0.40pt)
  at(221.7, 9.1, rect(width: 61.5pt, height: 33.2pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(202.8, 85.2, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(209.5, 70.9, 209.5, 82.1, head: true, pen: 0.40pt)
  at(178.7, 62.8, rect(width: 61.5pt, height: 36.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(288.7, 85.2, rect(width: 13.5pt, height: 10.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(295.4, 70.9, 295.4, 82.1, head: true, pen: 0.40pt)
  at(264.7, 62.8, rect(width: 61.5pt, height: 36.0pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(272.2, 139.9, 266.0, 129.1, head: false, pen: 0.40pt)
  sa(266.0, 129.1, 302.6, 129.1, head: false, pen: 0.40pt)
  sa(302.6, 129.1, 296.3, 139.9, head: false, pen: 0.40pt)
  sa(296.3, 139.9, 272.2, 139.9, head: false, pen: 0.40pt)
  at(235.8, 124.6, ellipse(width: 19.8pt, height: 19.8pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(255.8, 134.5, 265.9, 134.5, head: true, pen: 0.40pt)
  at(277.6, 155.0, rect(width: 13.5pt, height: 11.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(276.3, 175.2, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(278.9, 201.2, rect(width: 10.7pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(225.2, 121.8, rect(width: 84.9pt, height: 91.7pt, fill: none, stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  cubic-arrow((248.0, 39.9), (248.0, 73.0), (245.7, 91.3), (245.7, 121.4), pen: 0.40pt, head: true)
  cubic-arrow((209.5, 96.4), (209.5, 125.9), (277.9, 99.3), (277.9, 125.9), pen: 0.40pt, head: true)
  cubic-arrow((295.4, 96.4), (295.4, 109.2), (290.7, 116.1), (290.7, 125.9), pen: 0.40pt, head: true)
  sa(297.5, 170.0, 292.2, 175.3, head: true, pen: 0.40pt)
  sa(284.3, 140.1, 284.3, 151.8, head: true, pen: 0.40pt)
  sa(284.3, 166.2, 284.3, 172.0, head: true, pen: 0.40pt)
  sa(284.3, 191.4, 284.3, 198.0, head: true, pen: 0.40pt)
  bl(13.8, 50.3, text(size: 5.5pt, "1"))  // Utopia-Bol
  bl(22.9, 50.3, text(size: 8.0pt, "if"))  // Utopia-Bol
  bl(28.7, 50.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(37.3, 50.3, text(size: 8.0pt, ">"))  // MathDesign
  bl(42.9, 50.3, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(55.3, 50.3, text(size: 8.0pt, "then"))  // Utopia-Bol
  bl(13.8, 60.2, text(size: 5.5pt, "2"))  // Utopia-Bol
  bl(38.1, 60.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(46.7, 60.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(56.2, 60.2, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(13.8, 70.2, text(size: 5.5pt, "3"))  // Utopia-Bol
  bl(27.5, 70.2, text(size: 8.0pt, "else"))  // Utopia-Bol
  bl(13.8, 80.2, text(size: 5.5pt, "4"))  // Utopia-Bol
  bl(38.1, 80.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(46.7, 80.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(56.2, 80.2, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(13.8, 93.9, text(size: 5.5pt, "5"))  // Utopia-Bol
  bl(22.5, 93.9, text(size: 8.0pt, emph("v")))  // Utopia-Ita
  bl(31.1, 93.9, text(size: 8.0pt, "←"))  // MathDesign
  bl(39.0, 93.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(45.0, 93.9, text(size: 8.0pt, "+"))  // MathDesign
  bl(53.6, 93.9, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(13.8, 145.2, text(size: 5.5pt, "1"))  // Utopia-Bol
  bl(22.7, 145.2, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(31.4, 145.2, text(size: 8.0pt, "←"))  // MathDesign
  bl(38.0, 145.2, text(size: 8.0pt, "("))  // MathDesign
  bl(41.7, 145.2, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(45.4, 146.8, text(size: 5.6pt, "0"))  // Utopia-Reg
  bl(50.7, 146.8, text(size: 8.0pt, ">"))  // MathDesign
  bl(57.3, 145.2, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(61.4, 145.2, text(size: 8.0pt, ")"))  // MathDesign
  bl(13.8, 155.1, text(size: 5.5pt, "2"))  // Utopia-Bol
  bl(22.9, 155.1, text(size: 8.0pt, "if"))  // Utopia-Bol
  bl(28.8, 155.1, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(43.4, 155.1, text(size: 8.0pt, "then"))  // Utopia-Bol
  bl(13.8, 165.1, text(size: 5.5pt, "3"))  // Utopia-Bol
  bl(38.1, 165.1, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(41.8, 166.7, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(48.2, 166.7, text(size: 8.0pt, "←"))  // MathDesign
  bl(58.7, 165.1, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(13.8, 175.0, text(size: 5.5pt, "4"))  // Utopia-Bol
  bl(27.5, 175.0, text(size: 8.0pt, "else"))  // Utopia-Bol
  bl(13.8, 185.0, text(size: 5.5pt, "5"))  // Utopia-Bol
  bl(38.1, 185.0, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(41.8, 186.6, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(48.2, 186.6, text(size: 8.0pt, "←"))  // MathDesign
  bl(58.7, 185.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(13.8, 198.8, text(size: 5.5pt, "6"))  // Utopia-Bol
  bl(22.8, 198.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(26.5, 200.4, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(32.9, 200.4, text(size: 8.0pt, "←"))  // MathDesign
  bl(42.3, 198.8, text(size: 8.0pt, "ϕ"))  // MathDesign
  bl(47.1, 200.4, text(size: 5.6pt, emph("if")))  // Utopia-Ita
  bl(50.6, 198.8, text(size: 8.0pt, "("))  // MathDesign
  bl(54.1, 198.8, text(size: 8.0pt, emph("p")))  // Utopia-Ita
  bl(58.4, 198.8, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(62.1, 198.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(66.5, 200.4, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(69.5, 198.8, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(73.3, 198.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(77.7, 200.4, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(80.8, 198.8, text(size: 8.0pt, ")"))  // MathDesign
  bl(13.8, 208.8, text(size: 5.5pt, "7"))  // Utopia-Bol
  bl(22.5, 208.8, text(size: 8.0pt, emph("v")))  // Utopia-Ita
  bl(31.1, 208.8, text(size: 8.0pt, "←"))  // MathDesign
  bl(39.0, 208.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(42.7, 210.4, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(47.8, 210.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(56.1, 208.8, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(246.4, 35.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(250.1, 37.0, text(size: 5.6pt, "0"))  // Utopia-Reg
  bl(218.4, 5.9, text(size: 8.0pt, "BB0"))  // Utopia-Reg
  bl(207.9, 91.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(211.6, 93.5, text(size: 5.6pt, "1"))  // Utopia-Reg
  bl(173.4, 59.7, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(293.8, 91.9, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(297.5, 93.5, text(size: 5.6pt, "2"))  // Utopia-Reg
  bl(259.3, 59.7, text(size: 8.0pt, "BB1"))  // Utopia-Reg
  bl(284.3, 137.1, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(242.8, 137.2, text(size: 8.0pt, ">"))  // MathDesign
  bl(248.5, 137.2, text(size: 8.0pt, "0"))  // Utopia-Reg
  bl(282.7, 161.7, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(286.4, 163.3, text(size: 5.6pt, "3"))  // Utopia-Reg
  bl(284.3, 185.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(283.8, 207.8, text(size: 8.0pt, emph("v")))  // Utopia-Ita
  bl(320.4, 122.0, text(size: 8.0pt, "BB3"))  // Utopia-Reg
  bl(51.4, 113.7, text(size: 8pt, [(a) 原始代码]))
  bl(48.9, 228.5, text(size: 8pt, [(b) 门控 SSA 形式]))
  bl(187.4, 228.5, text(size: 8pt, [(c) 采用空间映射的硬件电路实现]))
})

#let fig-23-6 = fig(340.0, 289.0, {
  sa(23.6, 7.3, 123.1, 7.3, head: false, pen: 0.80pt)
  sa(23.6, 12.1, 123.1, 12.1, head: false, pen: 0.80pt)
  sa(40.8, 78.1, 40.8, 24.5, head: false, pen: 0.40pt)
  sa(56.1, 54.4, 56.1, 44.4, head: false, pen: 0.40pt)
  sa(56.1, 74.7, 56.1, 64.3, head: false, pen: 0.40pt)
  sa(56.3, 74.5, 60.3, 74.5, head: false, pen: 0.40pt)
  sa(40.8, 99.4, 40.8, 89.1, head: false, pen: 0.40pt)
  sa(41.0, 99.2, 45.0, 99.2, head: false, pen: 0.40pt)
  sa(23.6, 105.3, 123.1, 105.3, head: false, pen: 0.80pt)
  at(67.9, 162.8, rect(width: 53.8pt, height: 26.8pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(32.0, 199.9, rect(width: 54.2pt, height: 27.0pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(31.3, 243.6, rect(width: 14.3pt, height: 13.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  at(72.6, 243.6, rect(width: 14.3pt, height: 13.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt), radius: 3pt))
  sa(94.8, 139.1, 94.8, 157.6, head: true, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(85.4, 186.0, 71.5, 200.6, head: true, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(102.6, 186.8, 114.2, 202.8, head: true, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(52.8, 224.9, 44.5, 239.8, head: true, pen: 1.20pt, color: rgb("#fc8d62"))
  sa(65.5, 224.9, 73.8, 239.8, head: true, pen: 1.20pt, color: rgb("#fc8d62"))
  at(132.3, 125.1, rect(width: 10.9pt, height: 9.4pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(154.9, 125.1, rect(width: 11.1pt, height: 11.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(186.5, 147.8, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(185.9, 170.4, ellipse(width: 17.2pt, height: 17.2pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 1.36pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 1.36pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 1.20pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 1.20pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 1.04pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 1.04pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.88pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.88pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.72pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.72pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.56pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.56pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.40pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.40pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.24pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.24pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 1.36pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 1.36pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 1.20pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 1.20pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 1.04pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 1.04pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.88pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.88pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.72pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.72pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.56pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.56pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.40pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.40pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.24pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.24pt, head: false)
  cubic-arrow((239.6, 172.0), (243.4, 172.0), (246.6, 175.1), (246.6, 179.0), pen: 0.08pt, head: false)
  cubic-arrow((246.6, 179.0), (246.6, 182.8), (243.4, 186.0), (239.6, 186.0), pen: 0.08pt, head: false)
  cubic-arrow((237.6, 170.1), (241.5, 170.1), (244.6, 173.2), (244.6, 177.0), pen: 0.40pt, head: false)
  cubic-arrow((244.6, 177.0), (244.6, 180.9), (241.5, 184.0), (237.6, 184.0), pen: 0.40pt, head: false)
  sa(237.6, 184.0, 227.2, 184.0, head: false, pen: 0.40pt)
  sa(227.2, 184.0, 227.2, 170.1, head: false, pen: 0.40pt)
  sa(227.2, 170.1, 237.6, 170.1, head: false, pen: 0.40pt)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 1.36pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 1.36pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 1.36pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 1.36pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 1.36pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 1.36pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 1.20pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 1.20pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 1.20pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 1.20pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 1.20pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 1.20pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 1.04pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 1.04pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 1.04pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 1.04pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 1.04pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 1.04pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.88pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.88pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.88pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.88pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.88pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.88pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.72pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.72pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.72pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.72pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.72pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.72pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.56pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.56pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.56pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.56pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.56pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.56pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.40pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.40pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.40pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.40pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.40pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.40pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.24pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.24pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.24pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.24pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.24pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.24pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 1.36pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 1.36pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 1.36pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 1.36pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 1.36pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 1.36pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 1.20pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 1.20pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 1.20pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 1.20pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 1.20pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 1.20pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 1.04pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 1.04pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 1.04pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 1.04pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 1.04pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 1.04pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.88pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.88pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.88pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.88pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.88pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.88pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.72pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.72pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.72pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.72pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.72pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.72pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.56pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.56pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.56pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.56pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.56pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.56pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.40pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.40pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.40pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.40pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.40pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.40pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.24pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.24pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.24pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.24pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.24pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.24pt, head: false)
  cubic-arrow((239.6, 194.7), (243.4, 194.7), (246.6, 197.8), (246.6, 201.7), pen: 0.08pt, head: false)
  cubic-arrow((246.6, 201.7), (246.6, 205.5), (243.4, 208.6), (239.6, 208.6), pen: 0.08pt, head: false)
  cubic-arrow((229.0, 204.0), (229.0, 203.2), (228.3, 202.6), (227.6, 202.6), pen: 0.08pt, head: false)
  cubic-arrow((227.6, 202.6), (226.8, 202.6), (226.2, 203.2), (226.2, 204.0), pen: 0.08pt, head: false)
  cubic-arrow((226.2, 204.0), (226.2, 204.8), (226.8, 205.4), (227.6, 205.4), pen: 0.08pt, head: false)
  cubic-arrow((227.6, 205.4), (228.3, 205.4), (229.0, 204.8), (229.0, 204.0), pen: 0.08pt, head: false)
  cubic-arrow((237.6, 192.7), (241.5, 192.7), (244.6, 195.9), (244.6, 199.7), pen: 0.40pt, head: false)
  cubic-arrow((244.6, 199.7), (244.6, 203.6), (241.5, 206.7), (237.6, 206.7), pen: 0.40pt, head: false)
  sa(237.6, 206.7, 227.2, 206.7, head: false, pen: 0.40pt)
  sa(227.2, 206.7, 227.2, 192.7, head: false, pen: 0.40pt)
  sa(227.2, 192.7, 237.6, 192.7, head: false, pen: 0.40pt)
  cubic-arrow((227.0, 202.0), (227.0, 201.3), (226.4, 200.7), (225.6, 200.7), pen: 0.40pt, head: false)
  cubic-arrow((225.6, 200.7), (224.8, 200.7), (224.2, 201.3), (224.2, 202.0), pen: 0.40pt, head: false)
  cubic-arrow((224.2, 202.0), (224.2, 202.8), (224.8, 203.4), (225.6, 203.4), pen: 0.40pt, head: false)
  cubic-arrow((225.6, 203.4), (226.4, 203.4), (227.0, 202.8), (227.0, 202.0), pen: 0.40pt, head: false)
  sa(284.5, 159.8, 278.2, 149.0, head: false, pen: 0.40pt)
  sa(278.2, 149.0, 314.8, 149.0, head: false, pen: 0.40pt)
  sa(314.8, 149.0, 308.6, 159.8, head: false, pen: 0.40pt)
  sa(308.6, 159.8, 284.5, 159.8, head: false, pen: 0.40pt)
  at(289.4, 170.4, rect(width: 14.3pt, height: 6.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(284.5, 205.1, 278.2, 194.3, head: false, pen: 0.40pt)
  sa(278.2, 194.3, 314.8, 194.3, head: false, pen: 0.40pt)
  sa(314.8, 194.3, 308.6, 205.1, head: false, pen: 0.40pt)
  sa(308.6, 205.1, 284.5, 205.1, head: false, pen: 0.40pt)
  at(289.4, 215.8, rect(width: 14.3pt, height: 6.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(284.5, 250.5, 278.2, 239.7, head: false, pen: 0.40pt)
  sa(278.2, 239.7, 314.8, 239.7, head: false, pen: 0.40pt)
  sa(314.8, 239.7, 308.6, 250.5, head: false, pen: 0.40pt)
  sa(308.6, 250.5, 284.5, 250.5, head: false, pen: 0.40pt)
  at(289.4, 261.1, rect(width: 14.3pt, height: 6.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((137.8, 134.7), (137.8, 155.2), (169.7, 141.4), (184.8, 150.1), pen: 0.40pt, head: true)
  cubic-arrow((160.5, 136.5), (160.5, 149.9), (174.2, 163.1), (184.0, 159.5), pen: 0.40pt, head: true)
  cubic-arrow((137.8, 134.7), (137.8, 159.4), (165.4, 162.3), (184.2, 173.1), pen: 0.40pt, head: true)
  cubic-arrow((160.5, 136.5), (160.5, 156.9), (167.1, 189.0), (183.4, 183.1), pen: 0.40pt, head: true)
  sa(202.7, 155.6, 278.3, 154.6, head: true, pen: 0.40pt)
  sa(296.6, 160.0, 296.5, 167.2, head: true, pen: 0.40pt)
  sa(296.6, 205.3, 296.5, 212.6, head: true, pen: 0.40pt)
  sa(296.6, 250.7, 296.5, 258.0, head: true, pen: 0.40pt)
  cubic-arrow((202.7, 155.7), (214.7, 155.7), (215.0, 174.7), (227.0, 174.7), pen: 0.40pt, head: false)
  cubic-arrow((203.3, 179.0), (212.6, 179.0), (217.7, 179.4), (227.0, 179.4), pen: 0.40pt, head: false)
  cubic-arrow((202.7, 155.7), (221.5, 155.7), (208.2, 197.4), (227.0, 197.4), pen: 0.40pt, head: false)
  cubic-arrow((203.3, 179.0), (215.4, 179.0), (212.0, 202.0), (224.1, 202.0), pen: 0.40pt, head: false)
  cubic-arrow((244.8, 177.0), (261.5, 177.0), (264.4, 199.7), (278.2, 199.7), pen: 0.40pt, head: true)
  cubic-arrow((244.8, 199.7), (267.5, 199.7), (258.4, 245.1), (278.2, 245.1), pen: 0.40pt, head: true)
  sa(290.2, 139.2, 290.2, 145.8, head: true, pen: 0.40pt)
  sa(302.9, 139.2, 302.9, 145.8, head: true, pen: 0.40pt)
  sa(290.2, 184.5, 290.2, 191.1, head: true, pen: 0.40pt)
  sa(302.9, 184.5, 302.9, 191.1, head: true, pen: 0.40pt)
  sa(290.2, 229.9, 290.2, 236.5, head: true, pen: 0.40pt)
  sa(302.9, 229.9, 302.9, 236.5, head: true, pen: 0.40pt)
  bl(29.1, 21.5, text(size: 5.5pt, "1"))  // Utopia-Bol
  bl(38.2, 21.5, text(size: 8.0pt, "if"))  // Utopia-Bol
  bl(44.2, 21.5, text(size: 8.0pt, emph("P")))  // Utopia-Ita
  bl(49.4, 21.5, text(size: 8.0pt, "("))  // MathDesign
  bl(53.6, 21.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(57.9, 21.5, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(61.5, 21.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(66.1, 21.5, text(size: 8.0pt, ")"))  // MathDesign
  bl(77.5, 21.5, text(size: 8.0pt, "then"))  // Utopia-Bol
  bl(29.1, 31.5, text(size: 5.5pt, "2"))  // Utopia-Bol
  bl(55.0, 31.5, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(29.1, 41.4, text(size: 5.5pt, "3"))  // Utopia-Bol
  bl(53.6, 41.4, text(size: 8.0pt, "if"))  // Utopia-Bol
  bl(59.9, 41.4, text(size: 8.0pt, emph("Q")))  // Utopia-Ita
  bl(65.8, 41.4, text(size: 8.0pt, "("))  // MathDesign
  bl(69.4, 41.4, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(73.7, 41.4, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(77.3, 41.4, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(81.9, 41.4, text(size: 8.0pt, ")"))  // MathDesign
  bl(93.3, 41.4, text(size: 8.0pt, "then"))  // Utopia-Bol
  bl(29.1, 51.4, text(size: 5.5pt, "4"))  // Utopia-Bol
  bl(70.3, 51.4, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(29.1, 61.3, text(size: 5.5pt, "5"))  // Utopia-Bol
  bl(58.1, 61.3, text(size: 8.0pt, "else"))  // Utopia-Bol
  bl(29.1, 71.3, text(size: 5.5pt, "6"))  // Utopia-Bol
  bl(70.3, 71.3, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(29.1, 86.1, text(size: 5.5pt, "7"))  // Utopia-Bol
  bl(42.7, 86.1, text(size: 8.0pt, "else"))  // Utopia-Bol
  bl(29.1, 96.1, text(size: 5.5pt, "8"))  // Utopia-Bol
  bl(55.0, 96.1, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(84.5, 178.3, text(size: 8.0pt, emph("P")))  // Utopia-Ita
  bl(88.8, 178.3, text(size: 8.0pt, "("))  // MathDesign
  bl(93.1, 178.3, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(97.3, 178.3, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(101.0, 178.3, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(105.6, 178.3, text(size: 8.0pt, ")"))  // MathDesign
  bl(48.8, 215.5, text(size: 8.0pt, emph("Q")))  // Utopia-Ita
  bl(54.0, 215.5, text(size: 8.0pt, "("))  // MathDesign
  bl(57.7, 215.5, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(61.9, 215.5, text(size: 8.0pt, ","))  // Utopia-Reg
  bl(65.6, 215.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(70.1, 215.5, text(size: 8.0pt, ")"))  // MathDesign
  bl(38.0, 251.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(79.4, 251.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(66.5, 197.2, text(size: 8.5pt, fill: rgb("#fc8d62"), "true"))  // LMSans9-Re
  bl(120.9, 199.4, text(size: 8.5pt, fill: rgb("#fc8d62"), "false"))  // LMSans9-Re
  bl(37.1, 236.5, text(size: 8.5pt, fill: rgb("#fc8d62"), "true"))  // LMSans9-Re
  bl(82.0, 237.1, text(size: 8.5pt, fill: rgb("#fc8d62"), "false"))  // LMSans9-Re
  bl(137.4, 131.8, text(size: 8.0pt, emph("x")))  // Utopia-Ita
  bl(160.0, 131.8, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(193.9, 158.5, text(size: 8.0pt, emph("P")))  // Utopia-Ita
  bl(193.8, 181.1, text(size: 8.0pt, emph("Q")))  // Utopia-Ita
  bl(296.5, 157.0, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(296.1, 174.0, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(296.5, 202.3, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(296.1, 219.4, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(296.5, 247.7, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(296.1, 264.7, text(size: 8.0pt, "..."))  // Utopia-Reg
  bl(67.7, 119.6, text(size: 8pt, [(a) 源代码]))
  bl(60.0, 272.5, text(size: 8pt, [(b) PDG 骨架（略去区域节点）]))
  bl(199.8, 282.5, text(size: 8pt, [(c) 硬件设计实现]))
})

#let fig-23-7 = fig(340.0, 390.0, {
  at(40.8, 4.8, rect(width: 10.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(69.0, 4.8, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(97.7, 4.8, rect(width: 10.4pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(125.7, 4.8, rect(width: 11.2pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(52.5, 32.9, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(62.5, 74.6, 56.3, 63.8, head: false, pen: 0.40pt)
  sa(56.3, 63.8, 92.9, 63.8, head: false, pen: 0.40pt)
  sa(92.9, 63.8, 86.6, 74.6, head: false, pen: 0.40pt)
  sa(86.6, 74.6, 62.5, 74.6, head: false, pen: 0.40pt)
  at(69.0, 89.9, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((60.4, 49.0), (60.4, 55.6), (64.3, 58.9), (66.9, 61.5), pen: 0.40pt, head: true)
  sa(74.6, 74.8, 74.6, 86.7, head: true, pen: 0.40pt)
  cubic-arrow((46.2, 20.3), (46.2, 26.9), (50.0, 30.4), (52.5, 32.9), pen: 0.40pt, head: true)
  cubic-arrow((74.6, 20.3), (74.6, 26.9), (70.8, 30.4), (68.3, 32.9), pen: 0.40pt, head: true)
  cubic-arrow((102.9, 20.3), (102.9, 39.3), (93.6, 50.1), (82.3, 61.5), pen: 0.40pt, head: true)
  cubic-arrow((131.3, 20.3), (131.3, 45.3), (115.0, 69.2), (93.0, 69.2), pen: 0.40pt, head: true)
  at(177.0, 4.8, rect(width: 10.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(131.3, 64.6, 131.3, 64.6, head: false, pen: 0.40pt)
  cubic-arrow((131.3, 64.6), (132.0, 64.6), (132.3, 63.5), (133.1, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((133.1, 63.5), (133.6, 63.5), (134.0, 64.1), (134.5, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((134.5, 64.6), (134.9, 65.2), (135.4, 65.8), (135.9, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((135.9, 65.8), (136.4, 65.8), (136.9, 65.2), (137.3, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((137.3, 64.6), (137.8, 64.1), (138.2, 63.5), (138.7, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((138.7, 63.5), (139.2, 63.5), (139.7, 64.1), (140.1, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((140.1, 64.6), (140.6, 65.2), (141.0, 65.8), (141.6, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((141.6, 65.8), (142.1, 65.8), (142.5, 65.2), (143.0, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((143.0, 64.6), (143.4, 64.1), (143.9, 63.5), (144.4, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((144.4, 63.5), (144.9, 63.5), (145.4, 64.1), (145.8, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((145.8, 64.6), (146.3, 65.2), (146.7, 65.8), (147.2, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((147.2, 65.8), (147.7, 65.8), (148.2, 65.2), (148.6, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((148.6, 64.6), (149.1, 64.1), (149.5, 63.5), (150.1, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((150.1, 63.5), (150.6, 63.5), (151.0, 64.1), (151.5, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((151.5, 64.6), (151.9, 65.2), (152.4, 65.8), (152.9, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((152.9, 65.8), (153.4, 65.8), (153.9, 65.2), (154.3, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((154.3, 64.6), (154.8, 64.1), (155.2, 63.5), (155.7, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((155.7, 63.5), (156.2, 63.5), (156.7, 64.1), (157.1, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((157.1, 64.6), (157.6, 65.2), (158.0, 65.8), (158.6, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((158.6, 65.8), (159.1, 65.8), (159.5, 65.2), (160.0, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((160.0, 64.6), (160.4, 64.1), (160.9, 63.5), (161.4, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((161.4, 63.5), (161.9, 63.5), (162.4, 64.1), (162.8, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((162.8, 64.6), (163.3, 65.2), (163.7, 65.8), (164.2, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((164.2, 65.8), (164.8, 65.8), (165.2, 65.2), (165.7, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((165.7, 64.6), (166.1, 64.1), (166.6, 63.5), (167.1, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((167.1, 63.5), (167.6, 63.5), (168.0, 64.1), (168.5, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((168.5, 64.6), (168.9, 65.2), (169.4, 65.8), (169.9, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((169.9, 65.8), (170.4, 65.8), (170.9, 65.2), (171.3, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((171.3, 64.6), (171.8, 64.1), (172.2, 63.5), (172.7, 63.5), pen: 0.40pt, head: false)
  cubic-arrow((172.7, 63.5), (173.3, 63.5), (173.7, 64.1), (174.2, 64.6), pen: 0.40pt, head: false)
  cubic-arrow((174.2, 64.6), (174.6, 65.2), (175.1, 65.8), (175.6, 65.8), pen: 0.40pt, head: false)
  cubic-arrow((175.6, 65.8), (176.3, 65.8), (176.6, 64.6), (177.3, 64.6), pen: 0.40pt, head: true)
  sa(177.3, 64.6, 180.4, 64.6, head: true, pen: 0.40pt)
  at(205.6, 4.8, rect(width: 10.4pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(233.6, 4.8, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(259.1, 4.8, rect(width: 16.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(290.2, 4.8, rect(width: 11.2pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(184.6, 46.2, 178.3, 35.4, head: false, pen: 0.40pt)
  sa(178.3, 35.4, 214.9, 35.4, head: false, pen: 0.40pt)
  sa(214.9, 35.4, 208.6, 46.2, head: false, pen: 0.40pt)
  sa(208.6, 46.2, 184.6, 46.2, head: false, pen: 0.40pt)
  sa(241.3, 46.2, 235.0, 35.4, head: false, pen: 0.40pt)
  sa(235.0, 35.4, 271.6, 35.4, head: false, pen: 0.40pt)
  sa(271.6, 35.4, 265.3, 46.2, head: false, pen: 0.40pt)
  sa(265.3, 46.2, 241.3, 46.2, head: false, pen: 0.40pt)
  at(217.0, 63.7, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((182.4, 20.3), (182.4, 27.0), (186.3, 30.5), (188.9, 33.1), pen: 0.40pt, head: true)
  cubic-arrow((210.8, 20.3), (210.8, 27.0), (207.0, 30.5), (204.3, 33.1), pen: 0.40pt, head: true)
  cubic-arrow((239.1, 20.3), (239.1, 27.0), (243.0, 30.5), (245.6, 33.1), pen: 0.40pt, head: true)
  cubic-arrow((267.5, 20.3), (267.5, 27.0), (263.7, 30.5), (261.0, 33.1), pen: 0.40pt, head: true)
  cubic-arrow((295.8, 20.3), (295.8, 33.6), (282.0, 40.8), (271.7, 40.8), pen: 0.40pt, head: true)
  sa(212.0, 40.8, 237.9, 40.8, head: false, pen: 0.40pt)
  cubic-arrow((196.6, 46.4), (196.6, 58.1), (210.9, 57.6), (217.1, 63.8), pen: 0.40pt, head: true)
  cubic-arrow((253.3, 46.4), (253.3, 58.1), (239.0, 57.7), (232.8, 63.8), pen: 0.40pt, head: true)
  at(219.4, 92.4, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(225.0, 79.8, 225.0, 89.2, head: true, pen: 0.40pt)
  at(76.0, 136.8, rect(width: 10.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(104.2, 136.8, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(132.9, 136.8, rect(width: 10.4pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(87.6, 164.8, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(69.4, 206.6, 63.1, 195.7, head: false, pen: 0.40pt)
  sa(63.1, 195.7, 99.7, 195.7, head: false, pen: 0.40pt)
  sa(99.7, 195.7, 93.5, 206.6, head: false, pen: 0.40pt)
  sa(93.5, 206.6, 69.4, 206.6, head: false, pen: 0.40pt)
  at(75.9, 221.9, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((95.6, 181.0), (95.6, 187.5), (91.7, 190.9), (89.2, 193.4), pen: 0.40pt, head: true)
  sa(81.4, 206.8, 81.4, 218.7, head: true, pen: 0.40pt)
  cubic-arrow((81.4, 152.3), (81.4, 158.9), (85.2, 162.4), (87.7, 164.9), pen: 0.40pt, head: true)
  cubic-arrow((81.4, 152.3), (81.4, 169.3), (63.8, 183.5), (73.7, 193.4), pen: 0.40pt, head: true)
  cubic-arrow((109.8, 152.3), (109.8, 158.9), (106.0, 162.4), (103.5, 164.9), pen: 0.40pt, head: true)
  cubic-arrow((138.1, 152.3), (138.1, 177.3), (121.8, 201.1), (99.8, 201.1), pen: 0.40pt, head: true)
  at(183.5, 136.8, rect(width: 10.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(138.1, 196.6, 138.1, 196.6, head: false, pen: 0.40pt)
  cubic-arrow((138.1, 196.6), (138.8, 196.6), (139.2, 195.5), (139.9, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((139.9, 195.5), (140.4, 195.5), (140.9, 196.0), (141.3, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((141.3, 196.6), (141.8, 197.2), (142.2, 197.7), (142.7, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((142.7, 197.7), (143.2, 197.7), (143.7, 197.2), (144.1, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((144.1, 196.6), (144.6, 196.0), (145.0, 195.5), (145.6, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((145.6, 195.5), (146.1, 195.5), (146.5, 196.0), (147.0, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((147.0, 196.6), (147.4, 197.2), (147.9, 197.7), (148.4, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((148.4, 197.7), (148.9, 197.7), (149.4, 197.2), (149.8, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((149.8, 196.6), (150.3, 196.0), (150.7, 195.5), (151.2, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((151.2, 195.5), (151.7, 195.5), (152.2, 196.0), (152.6, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((152.6, 196.6), (153.1, 197.2), (153.5, 197.7), (154.1, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((154.1, 197.7), (154.6, 197.7), (155.0, 197.2), (155.5, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((155.5, 196.6), (155.9, 196.0), (156.4, 195.5), (156.9, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((156.9, 195.5), (157.4, 195.5), (157.9, 196.0), (158.3, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((158.3, 196.6), (158.8, 197.2), (159.2, 197.7), (159.7, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((159.7, 197.7), (160.3, 197.7), (160.7, 197.2), (161.2, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((161.2, 196.6), (161.6, 196.0), (162.1, 195.5), (162.6, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((162.6, 195.5), (163.1, 195.5), (163.5, 196.0), (164.0, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((164.0, 196.6), (164.4, 197.2), (164.9, 197.7), (165.4, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((165.4, 197.7), (165.9, 197.7), (166.4, 197.2), (166.8, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((166.8, 196.6), (167.3, 196.0), (167.7, 195.5), (168.2, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((168.2, 195.5), (168.8, 195.5), (169.2, 196.0), (169.7, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((169.7, 196.6), (170.1, 197.2), (170.6, 197.7), (171.1, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((171.1, 197.7), (171.6, 197.7), (172.0, 197.2), (172.5, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((172.5, 196.6), (172.9, 196.0), (173.4, 195.5), (173.9, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((173.9, 195.5), (174.4, 195.5), (174.9, 196.0), (175.3, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((175.3, 196.6), (175.8, 197.2), (176.2, 197.7), (176.7, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((176.7, 197.7), (177.3, 197.7), (177.7, 197.2), (178.2, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((178.2, 196.6), (178.6, 196.0), (179.1, 195.5), (179.6, 195.5), pen: 0.40pt, head: false)
  cubic-arrow((179.6, 195.5), (180.1, 195.5), (180.5, 196.0), (181.0, 196.6), pen: 0.40pt, head: false)
  cubic-arrow((181.0, 196.6), (181.4, 197.2), (181.9, 197.7), (182.4, 197.7), pen: 0.40pt, head: false)
  cubic-arrow((182.4, 197.7), (183.1, 197.7), (183.5, 196.6), (184.2, 196.6), pen: 0.40pt, head: true)
  sa(184.2, 196.6, 186.9, 196.6, head: true, pen: 0.40pt)
  at(208.8, 136.8, rect(width: 16.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(240.0, 136.8, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(268.7, 136.8, rect(width: 10.4pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(219.4, 178.2, 213.1, 167.4, head: false, pen: 0.40pt)
  sa(213.1, 167.4, 249.7, 167.4, head: false, pen: 0.40pt)
  sa(249.7, 167.4, 243.4, 178.2, head: false, pen: 0.40pt)
  sa(243.4, 178.2, 219.4, 178.2, head: false, pen: 0.40pt)
  at(209.3, 193.2, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(211.7, 221.9, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((217.2, 152.3), (217.2, 159.0), (221.1, 162.5), (223.7, 165.1), pen: 0.40pt, head: true)
  cubic-arrow((231.4, 178.4), (231.4, 185.8), (228.2, 190.2), (225.1, 193.3), pen: 0.40pt, head: true)
  sa(217.2, 209.3, 217.2, 218.7, head: true, pen: 0.40pt)
  cubic-arrow((188.9, 152.3), (188.9, 171.2), (198.1, 182.0), (209.4, 193.3), pen: 0.40pt, head: true)
  cubic-arrow((245.6, 152.3), (245.6, 159.0), (241.8, 162.5), (239.1, 165.1), pen: 0.40pt, head: true)
  cubic-arrow((273.9, 152.3), (273.9, 165.5), (260.1, 172.8), (249.8, 172.8), pen: 0.40pt, head: true)
  at(55.4, 266.3, rect(width: 10.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(83.6, 266.3, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(111.9, 266.3, rect(width: 11.2pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(140.6, 266.3, rect(width: 10.4pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(62.9, 307.7, 56.7, 296.9, head: false, pen: 0.40pt)
  sa(56.7, 296.9, 93.3, 296.9, head: false, pen: 0.40pt)
  sa(93.3, 296.9, 87.0, 307.7, head: false, pen: 0.40pt)
  sa(87.0, 307.7, 62.9, 307.7, head: false, pen: 0.40pt)
  sa(119.6, 307.7, 113.4, 296.9, head: false, pen: 0.40pt)
  sa(113.4, 296.9, 150.0, 296.9, head: false, pen: 0.40pt)
  sa(150.0, 296.9, 143.7, 307.7, head: false, pen: 0.40pt)
  sa(143.7, 307.7, 119.6, 307.7, head: false, pen: 0.40pt)
  at(95.4, 325.2, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((60.8, 281.8), (60.8, 288.5), (64.6, 291.9), (67.3, 294.6), pen: 0.40pt, head: true)
  cubic-arrow((89.2, 281.8), (89.2, 288.5), (85.3, 291.9), (82.7, 294.6), pen: 0.40pt, head: true)
  cubic-arrow((117.5, 281.8), (117.5, 288.5), (121.3, 291.9), (124.0, 294.6), pen: 0.40pt, head: true)
  cubic-arrow((66.4, 279.5), (86.6, 299.7), (157.5, 276.5), (139.4, 294.6), pen: 0.40pt, head: true)
  cubic-arrow((150.4, 281.8), (158.5, 295.8), (163.3, 302.3), (150.1, 302.3), pen: 0.40pt, head: true)
  sa(90.4, 302.3, 116.3, 302.3, head: false, pen: 0.40pt)
  cubic-arrow((75.0, 307.9), (75.0, 319.6), (89.3, 319.1), (95.4, 325.2), pen: 0.40pt, head: true)
  cubic-arrow((131.7, 307.9), (131.7, 319.6), (117.3, 319.1), (111.2, 325.2), pen: 0.40pt, head: true)
  at(97.8, 353.8, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(103.3, 341.3, 103.3, 350.7, head: true, pen: 0.40pt)
  at(191.2, 266.3, rect(width: 10.8pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(145.8, 326.1, 145.8, 326.1, head: false, pen: 0.40pt)
  cubic-arrow((145.8, 326.1), (146.6, 326.1), (146.9, 325.0), (147.6, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((147.6, 325.0), (148.1, 325.0), (148.6, 325.5), (149.0, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((149.0, 326.1), (149.5, 326.7), (149.9, 327.2), (150.5, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((150.5, 327.2), (151.0, 327.2), (151.4, 326.7), (151.9, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((151.9, 326.1), (152.3, 325.5), (152.8, 325.0), (153.3, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((153.3, 325.0), (153.8, 325.0), (154.3, 325.5), (154.7, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((154.7, 326.1), (155.2, 326.7), (155.6, 327.2), (156.1, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((156.1, 327.2), (156.6, 327.2), (157.1, 326.7), (157.5, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((157.5, 326.1), (158.0, 325.5), (158.4, 325.0), (159.0, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((159.0, 325.0), (159.5, 325.0), (159.9, 325.5), (160.4, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((160.4, 326.1), (160.8, 326.7), (161.3, 327.2), (161.8, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((161.8, 327.2), (162.3, 327.2), (162.8, 326.7), (163.2, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((163.2, 326.1), (163.7, 325.5), (164.1, 325.0), (164.6, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((164.6, 325.0), (165.1, 325.0), (165.6, 325.5), (166.0, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((166.0, 326.1), (166.5, 326.7), (166.9, 327.2), (167.5, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((167.5, 327.2), (168.0, 327.2), (168.4, 326.7), (168.9, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((168.9, 326.1), (169.3, 325.5), (169.8, 325.0), (170.3, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((170.3, 325.0), (170.8, 325.0), (171.3, 325.5), (171.7, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((171.7, 326.1), (172.2, 326.7), (172.6, 327.2), (173.1, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((173.1, 327.2), (173.6, 327.2), (174.1, 326.7), (174.5, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((174.5, 326.1), (175.0, 325.5), (175.4, 325.0), (176.0, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((176.0, 325.0), (176.5, 325.0), (176.9, 325.5), (177.4, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((177.4, 326.1), (177.8, 326.7), (178.3, 327.2), (178.8, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((178.8, 327.2), (179.3, 327.2), (179.8, 326.7), (180.2, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((180.2, 326.1), (180.7, 325.5), (181.1, 325.0), (181.6, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((181.6, 325.0), (182.1, 325.0), (182.6, 325.5), (183.1, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((183.1, 326.1), (183.5, 326.7), (184.0, 327.2), (184.5, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((184.5, 327.2), (185.0, 327.2), (185.4, 326.7), (185.9, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((185.9, 326.1), (186.3, 325.5), (186.8, 325.0), (187.3, 325.0), pen: 0.40pt, head: false)
  cubic-arrow((187.3, 325.0), (187.8, 325.0), (188.3, 325.5), (188.7, 326.1), pen: 0.40pt, head: false)
  cubic-arrow((188.7, 326.1), (189.2, 326.7), (189.6, 327.2), (190.1, 327.2), pen: 0.40pt, head: false)
  cubic-arrow((190.1, 327.2), (190.8, 327.2), (191.2, 326.1), (191.9, 326.1), pen: 0.40pt, head: true)
  sa(191.9, 326.1, 194.6, 326.1, head: true, pen: 0.40pt)
  at(219.4, 266.3, rect(width: 11.2pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(247.7, 266.3, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(276.5, 266.3, rect(width: 10.4pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  sa(227.1, 307.7, 220.8, 296.9, head: false, pen: 0.40pt)
  sa(220.8, 296.9, 257.4, 296.9, head: false, pen: 0.40pt)
  sa(257.4, 296.9, 251.2, 307.7, head: false, pen: 0.40pt)
  sa(251.2, 307.7, 227.1, 307.7, head: false, pen: 0.40pt)
  at(217.0, 322.7, ellipse(width: 15.9pt, height: 15.9pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  at(219.4, 351.3, rect(width: 11.1pt, height: 15.3pt, fill: luma(100%), stroke: (paint: luma(0%), thickness: 0.40pt)))
  cubic-arrow((225.0, 281.8), (225.0, 288.5), (228.8, 291.9), (231.4, 294.6), pen: 0.40pt, head: true)
  cubic-arrow((239.1, 307.9), (239.1, 315.3), (236.0, 319.6), (232.8, 322.7), pen: 0.40pt, head: true)
  sa(225.0, 338.8, 225.0, 348.2, head: true, pen: 0.40pt)
  cubic-arrow((196.6, 281.8), (196.6, 300.7), (205.8, 311.5), (217.1, 322.7), pen: 0.40pt, head: true)
  cubic-arrow((253.3, 281.8), (253.3, 288.5), (249.5, 291.9), (246.9, 294.6), pen: 0.40pt, head: true)
  cubic-arrow((281.7, 281.8), (281.7, 295.0), (267.8, 302.3), (257.5, 302.3), pen: 0.40pt, head: true)
  bl(45.7, 14.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(74.1, 14.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(102.3, 14.5, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(130.7, 14.5, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(60.4, 43.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(74.6, 71.8, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(74.1, 99.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(181.9, 14.5, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(210.2, 14.5, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(238.6, 14.5, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(267.5, 14.5, text(size: 8.0pt, "“0”"))  // Utopia-Reg
  bl(295.2, 14.5, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(196.6, 43.4, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(253.3, 43.4, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(225.0, 73.9, text(size: 8.0pt, "+"))  // MathDesign
  bl(224.5, 102.0, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(80.9, 146.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(109.3, 146.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(137.5, 146.4, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(95.6, 175.1, text(size: 8.0pt, "+"))  // MathDesign
  bl(81.4, 203.8, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(81.0, 231.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(188.4, 146.4, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(217.2, 146.4, text(size: 8.0pt, "“0”"))  // Utopia-Reg
  bl(245.1, 146.4, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(273.3, 146.4, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(231.4, 175.4, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(217.2, 203.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(216.8, 231.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(60.3, 275.9, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(88.7, 275.9, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(116.9, 275.9, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(145.3, 275.9, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(75.0, 304.9, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(131.7, 304.9, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(103.3, 335.4, text(size: 8.0pt, "+"))  // MathDesign
  bl(102.9, 363.5, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(196.1, 275.9, text(size: 8.0pt, emph("a")))  // Utopia-Ita
  bl(224.4, 275.9, text(size: 8.0pt, emph("d")))  // Utopia-Ita
  bl(252.8, 275.9, text(size: 8.0pt, emph("b")))  // Utopia-Ita
  bl(281.1, 275.9, text(size: 8.0pt, emph("c")))  // Utopia-Ita
  bl(239.1, 304.9, text(size: 8.0pt, "MUX"))  // Utopia-Reg
  bl(225.0, 332.9, text(size: 8.0pt, "+"))  // MathDesign
  bl(224.5, 361.0, text(size: 8.0pt, emph("y")))  // Utopia-Ita
  bl(175.3, 122.7, text(size: 8pt, [(a) ]))
  bl(175.3, 252.1, text(size: 8pt, [(b) ]))
  bl(175.3, 384.1, text(size: 8pt, [(c) ]))
})

// 原图为位图，此处按其内容重画（坐标取自原图像素，按 0.5 缩放）。
#let k5 = 0.5
#let rb(x0, y0, x1, y1, pen: 0.6pt) = at(x0 * k5, y0 * k5, rect(width: (x1 - x0) * k5 * 1pt, height: (y1 - y0) * k5 * 1pt, fill: none, stroke: pen))
#let ln(x0, y0, x1, y1, pen: 0.5pt, head: false) = sa(x0 * k5, y0 * k5, x1 * k5, y1 * k5, head: head, pen: pen)
#let tx(x, y, body, size: 7pt) = bl(x * k5, y * k5, text(size: size, body))
#let bbx(x0, y0, x1, y1, name, ..lines) = {
  rb(x0, y0, x1, y1)
  at(x1 * k5 - 22, y0 * k5 + 2, box(width: 20pt, align(right, text(size: 6.5pt, name))))
  for (i, l) in lines.pos().enumerate() { at(x0 * k5 + 4, y1 * k5 - 4 - 9 * (lines.pos().len() - i), text(size: 6.5pt, l)) }
}
#let fig-23-8 = fig(345.0, 280.0, {
  rb(0, 0, 690, 545, pen: 0.8pt)
  // (a)
  bbx(26, 26, 98, 66, "BB2", $x_2 = ...$)
  bbx(120, 26, 200, 66, "BB3", $x_3 = ...$)
  bbx(222, 26, 302, 66, "BB4", $x_4 = ...$)
  bbx(88, 110, 230, 148, "BB5", $x_5 = phi.alt(x_2, x_3, x_4)$)
  bbx(107, 188, 222, 226, "BB6", $y_1 = K x_5$)
  ln(62, 66, 105, 110, head: true)
  ln(160, 66, 160, 110, head: true)
  ln(262, 66, 212, 110, head: true)
  ln(160, 148, 160, 188, head: true)
  rb(26, 262, 330, 500, pen: 0.8pt)
  ln(26, 338, 330, 338)
  ln(88, 338, 88, 500)
  ln(88, 440, 330, 440)
  ln(228, 338, 228, 440)
  tx(160, 312, [BB4]); tx(58, 414, [BB2]); tx(160, 402, [BB6]); tx(275, 396, [BB5]); tx(190, 471, [BB3])
  ln(198, 318, 242, 356, pen: 1.4pt)
  ln(84, 372, 240, 372, pen: 1.4pt)
  ln(204, 388, 246, 388, pen: 1.4pt)
  ln(196, 478, 242, 430, pen: 1.4pt)
  tx(178, 530, [(a)], size: 8pt)
  // (b)
  bbx(373, 26, 446, 66, "BB2", $x_2 = ...$)
  bbx(468, 26, 548, 66, "BB3", $x_3 = ...$)
  bbx(570, 26, 650, 66, "BB4", $x_4 = ...$)
  bbx(432, 110, 578, 148, "BB5")
  bbx(432, 188, 578, 248, "BB6", $x_5 = phi.alt(x_2, x_3, x_4)$, $y_1 = K x_5$)
  ln(410, 66, 455, 110, head: true)
  ln(508, 66, 508, 110, head: true)
  ln(610, 66, 560, 110, head: true)
  ln(505, 148, 505, 188, head: true)
  rb(374, 262, 678, 500, pen: 0.8pt)
  ln(374, 338, 678, 338)
  ln(440, 338, 440, 500)
  ln(588, 338, 588, 440)
  ln(440, 440, 588, 440)
  tx(525, 312, [BB4]); tx(408, 414, [BB2]); tx(517, 402, [BB6]); tx(632, 396, [BB5]); tx(545, 471, [BB3])
  ln(432, 372, 462, 372, pen: 1.4pt)
  ln(550, 330, 550, 350, pen: 1.4pt)
  ln(550, 428, 550, 452, pen: 1.4pt)
  tx(525, 530, [(b)], size: 8pt)
})

