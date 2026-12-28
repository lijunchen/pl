#import "drawing.typ": *
#import "../../common.typ": it, b

// 第 6 章插图，按原书矢量图重绘，坐标单位 pt。

#let fig-6-1 = pic(398.5, 100.8, {
  show: b => place(top + left, dy: -60pt, box(width: 398.5pt, height: 160.8pt, b))
  pth(white, none, "M184.4 158.8 L130.4 158.8 L130.4 131.8 L184.4 131.8 L184.4 158.8")
  pth(none, 0.8pt, "M184.4 158.8 L184.4 131.8 L130.4 131.8 L130.4 158.8 Z")
  pth(none, (thickness: 0.5pt, paint: black, dash: (1.8pt, 1.8pt,)), "M157.4 131.8 L157.4 158.8")
  pth(white, none, "M274.4 158.8 L220.4 158.8 L220.4 131.8 L274.4 131.8 L274.4 158.8")
  pth(none, 0.8pt, "M274.4 158.8 L274.4 131.8 L220.4 131.8 L220.4 158.8 Z")
  pth(none, (thickness: 0.5pt, paint: black, dash: (1.8pt, 1.8pt,)), "M247.4 131.8 L247.4 158.8")
  pth(none, 0.5pt, "M261 145.3 C256.4 104.8 151.7 113.5 134 127.8")
  pth(black, none, "M131.2 130.1 L133.8 125.3 L134.2 127.7 L136.4 128.5 L131.2 130.1")
  pth(none, 0.5pt, "M184.4 145.3 L216.4 145.3")
  pth(black, none, "M220 145.3 L215 147.4 L216.2 145.3 L215 143.3 L220 145.3")
  lb(143.9, 144.9, [$rho$])
  lb(233.9, 144.9, [$rho$])
  lb(125.1, 133.9, [A])
  lb(215.9, 133.9, [B])
})
