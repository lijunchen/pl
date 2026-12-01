#import "drawing.typ": *

#let dependencies = canvas(400, 456, {
  let chapters = (
    (14, 10), // 1
    (60, 10), // 2
    (106, 10), // 3
    (60, 64), // 4
    (106, 64), // 5
    (104, 118), // 6
    (60, 172), // 7
    (152, 64), // 8
    (152, 118), // 9
    (35, 226), // 10
    (150, 172), // 11
    (196, 172), // 12
    (81, 226), // 13
    (127, 226), // 14
    (173, 226), // 15
    (54, 280), // 16
    (33, 334), // 17
    (100, 280), // 18
    (192, 280), // 19
    (238, 280), // 20
    (244, 334), // 21
    (219, 226), // 22
    (324, 172), // 23
    (303, 226), // 24
    (146, 280), // 25
    (322, 280), // 26
    (263, 388), // 27
    (160, 334), // 28
    (144, 442), // 29
    (190, 442), // 30
    (265, 442), // 31
    (311, 442), // 32
  )
  // Each route starts at its prerequisite and runs back to the dependent chapter.
  let route(tip, points, optional: false) = {
    let pen = if optional { luma(70%) } else { black }
    let lengths(p) = p.map(n => n*1pt)
    let parts = (curve.move(lengths(tip)),)
    for (a,b,c) in points.chunks(3) {
      parts.push(curve.cubic(lengths(a), lengths(b), lengths(c)))
    }
    at(0,0,curve(..parts, stroke: 0.85pt + pen))
    head(tip, direction(points.first(),tip), size: 6, pen: 1pt + pen)
  }
  // Chapter 31 requires chapter 30.
  route((204, 442), ((226, 442), (238, 442), (251, 442)))
  // Chapter 32 requires chapter 31.
  route((279, 442), ((292, 442), (294, 442), (297, 442)))
  // Chapter 30 requires chapter 29.
  route((158, 442), ((168, 442), (172, 442), (176, 442)))
  // Chapter 3 requires chapter 2.
  route((74, 10), ((87, 10), (89, 10), (92, 10)))
  // Chapter 4 requires chapter 3.
  route((98, 19), ((84, 36), (74, 47), (68, 55)))
  // Chapter 5 requires chapter 3.
  route((106, 19), ((106, 37), (106, 48), (106, 55)))
  // Chapter 8 requires chapter 3.
  route((114, 19), ((128, 36), (138, 47), (144, 55)))
  // Chapter 7 requires chapter 4.
  route((60, 73), ((60, 104), (60, 144), (60, 163)))
  // Chapter 6 requires chapter 5.
  route((106, 73), ((105, 91), (105, 102), (104, 109)))
  // Chapter 9 requires chapter 5.
  route((114, 73), ((128, 90), (138, 101), (144, 109)))
  // Chapter 32 requires chapter 27.
  route((271, 397), ((286, 413), (296, 425), (303, 433)))
  // Chapter 7 requires chapter 6.
  route((96, 127), ((83, 144), (74, 155), (68, 163)))
  // Chapter 10 requires chapter 7.
  route((56, 181), ((48, 199), (43, 210), (39, 217)))
  // Chapter 9 requires chapter 8.
  route((152, 73), ((152, 91), (152, 102), (152, 109)))
  // Chapter 10 requires chapter 9.
  route((142, 127), ((110, 157), (65, 198), (45, 217)))
  // Chapter 11 requires chapter 9.
  route((152, 127), ((151, 145), (151, 156), (150, 163)))
  // Chapter 12 requires chapter 9.
  route((160, 127), ((173, 144), (182, 155), (188, 163)))
  // Chapter 20 requires chapter 9.
  route((166, 125), ((190, 139), (211, 152), (222, 163), (239, 182), (247, 210), (245, 235), (244, 242), (241, 260), (239, 271)))
  // Chapter 23 requires chapter 9.
  route((166, 122), ((208, 135), (279, 158), (310, 167)))
  // Chapter 17 requires chapter 10.
  route((33, 235), ((31, 251), (29, 263), (28, 271), (27, 286), (30, 311), (32, 325)))
  // Chapter 25 requires chapter 10.
  route((49, 233), ((78, 247), (112, 264), (132, 273)))
  // Chapter 13 requires chapter 11.
  route((138, 181), ((119, 196), (104, 209), (93, 217)))
  // Chapter 14 requires chapter 11.
  route((146, 181), ((139, 199), (134, 210), (131, 217)))
  // Chapter 15 requires chapter 11.
  route((154, 181), ((161, 199), (166, 210), (169, 217)))
  // Chapter 22 requires chapter 11.
  route((162, 181), ((181, 196), (196, 209), (207, 217)))
  // Chapter 18 requires chapter 13.
  route((84, 235), ((91, 253), (94, 264), (97, 271)))
  // Chapter 21 requires chapter 15.
  route((187, 234), ((219, 249), (244, 257), (264, 271), (277, 280), (261, 309), (251, 325)))
  // Chapter 16 requires chapter 15.
  route((159, 232), ((127, 247), (89, 264), (68, 274)))
  // Chapter 18 requires chapter 15.
  route((161, 235), ((141, 250), (124, 263), (113, 271)))
  // Chapter 19 requires chapter 15.
  route((176, 235), ((183, 253), (186, 264), (189, 271)))
  // Chapter 20 requires chapter 15.
  route((184, 235), ((203, 251), (217, 263), (227, 271)), optional: true)
  // Chapter 26 requires chapter 15.
  route((187, 232), ((228, 248), (263, 259), (297, 271), (300, 272), (304, 274), (308, 275)))
  // Chapter 17 requires chapter 16.
  route((50, 289), ((43, 307), (39, 318), (37, 325)))
  // Chapter 28 requires chapter 16.
  route((68, 287), ((96, 302), (128, 317), (146, 327)))
  // Chapter 27 requires chapter 18.
  route((114, 287), ((141, 300), (170, 314), (186, 325), (205, 339), (236, 365), (252, 379)))
  // Chapter 21 requires chapter 20.
  route((239, 289), ((241, 305), (242, 317), (243, 325)))
  // Chapter 29 requires chapter 23.
  route((332, 181), ((354, 210), (382, 251), (383, 280), (383, 280), (383, 334), (383, 334), (383, 334), (383, 280), (383, 334), (382, 415), (240, 410), (164, 433), (162, 434), (160, 435), (158, 436)))
  // Chapter 24 requires chapter 23.
  route((320, 181), ((313, 199), (309, 210), (307, 217)))
  // Chapter 26 requires chapter 23.
  route((325, 181), ((328, 204), (330, 224), (329, 235), (328, 242), (325, 260), (323, 271)))
  // Chapter 25 requires chapter 24.
  route((289, 231), ((253, 243), (198, 261), (166, 271), (164, 272), (162, 273), (160, 274)))
  // Chapter 26 requires chapter 24.
  route((306, 235), ((313, 253), (316, 264), (319, 271)), optional: true)
  // Chapter 31 requires chapter 26.
  route((320, 289), ((316, 312), (312, 332), (309, 343), (303, 362), (296, 380), (289, 397), (285, 407), (276, 423), (270, 433)))
  // Chapter 27 requires chapter 26.
  route((317, 289), ((301, 319), (278, 360), (268, 379)))
  // Chapter 28 requires chapter 26.
  route((308, 290), ((268, 298), (203, 320), (174, 329)))
  // Chapter 30 requires chapter 28.
  route((163, 343), ((171, 373), (183, 414), (187, 433)), optional: true)
  for (i,p) in chapters.enumerate() {
    label(..p, rect(width: 28pt, height: 18pt, stroke: 0.85pt, inset: 0pt,
      fill: white, align(center+horizon, text(11pt, str(i+1)))))
  }
})
