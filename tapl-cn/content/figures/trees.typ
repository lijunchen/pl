#import "drawing.typ": *

#let list-tree = canvas(217, 132, {
  for i in range(3) {
    let (x,y) = (30 + 69*i, 6 + 47*i)
    label(x,y, raw("<nil: ,cons: >"))
    segment((x - 4,y+6), (x - 13,y+17))
    label(x - 16,y+23, raw("Unit"))
    segment((x+23,y+6), (x+33,y+17))
    if i < 2 {
      label(x+39,y+23, raw("{ , }"))
      segment((x+36,y+29),(x+22,y+41))
      label(x+17,y+47, raw("Nat"))
      segment((x+44,y+29),(x+55,y+41))
    } else { label(x+38,y+24, $dots.v$) }
  }
})

#let recursive-subtyping = canvas(246, 183, {
  let compare(a, b, reverse: false) = {
    let (left, right) = if reverse { (b,a) } else { (a,b) }
    let dx = right.at(0) - left.at(0)
    let mid = (left.at(0) + dx/2, left.at(1) - 13)
    let to-pt(p) = p.map(x => x*1pt)
    at(0,0,curve(stroke: (thickness: 0.6pt, dash: "dotted"),
      curve.move(to-pt(left)), curve.quad(to-pt(mid), to-pt(right))))
    head(right, direction(mid,right), size: 3)
    label(mid.at(0), mid.at(1) - 2, if reverse { raw(":>") } else { raw("<:") })
  }
  compare((36,18),(140,18))
  for i in range(4) {
    let y = 25 + i*35
    let x = 28 + i*17
    let fn = calc.even(i)
    for side in (0,1) {
      let xx = x+126*side
      label(xx,y, if fn { $→$ } else { $times$ })
      segment((xx - 2,y+5),(xx - 15,y+27))
      segment((xx+2,y+5),(xx+15,y+27))
      label(xx - 17,y+35, if fn == (side == 0) { raw("Nat") } else { raw("Even") })
      if i == 3 { label(xx+17,y+36, $dots.v$) }
    }
    compare((x - 11,y+28),(x+103,y+28), reverse: fn)
    compare((x+21,y+28),(x+137,y+28))
  }
})

#let binary-tree(nodes, edges) = {
  for (parent, child, branch) in edges {
    let p = nodes.at(parent).first()
    let q = nodes.at(child).first()
    let dir = direction(p,q)
    segment(offset(p,dir,6), offset(q,dir,-7))
    label((p.at(0)+q.at(0))/2 + (if branch == 1 { -5 } else { 5 }),
      (p.at(1)+q.at(1))/2 - 2, text(8pt, str(branch)))
  }
  for (p,name) in nodes { label(..p, name) }
}

#let trees = canvas(360, 112, {
  label(40,25,$("Top" times "Top") → "Top"$)
  binary-tree((
    ((114,8),$→$), ((98,38),$times$), ((132,38),$"Top"$),
    ((80,69),$"Top"$), ((113,69),$"Top"$),
  ), ((0,1,1),(0,2,2),(1,3,1),(1,4,2)))
  label(301,25,$"Top" → ("Top" → ("Top" → dots.h))$)
  binary-tree((
    ((199,8),$→$), ((181,38),$"Top"$), ((217,38),$→$),
    ((198,69),$"Top"$), ((235,69),$→$), ((216,100),$"Top"$), ((252,100),$dots.v$),
  ), ((0,1,1),(0,2,2),(2,3,1),(2,4,2),(4,5,1),(4,6,2)))
})

#let treeof = canvas(287, 145, {
  label(69,23,$italic("treeof")(mu X. ((X times "Top") → X)) =$)
  binary-tree((
    ((205,8),$→$), ((160,43),$times$), ((250,43),$→$),
    ((145,73),$→$), ((179,73),$"Top"$), ((223,73),$times$), ((277,73),$dots.v$),
    ((117,104),$times$), ((169,104),$dots.v$), ((207,104),$dots.v$), ((242,104),$"Top"$),
    ((102,135),$dots.v$), ((134,135),$"Top"$),
  ), ((0,1,1),(0,2,2),(1,3,1),(1,4,2),(2,5,1),(2,6,2),
      (3,7,1),(3,8,2),(5,9,1),(5,10,2),(7,11,1),(7,12,2)))
})

#let support = canvas(205, 165, {
  let region(x,y,w,h,title) = {
    at(x,y,rect(width: w*1pt,height: h*1pt,radius: 6pt,
      stroke: (thickness: 0.65pt,dash: "dashed")))
    label(x+w - 15,y - 8,title)
  }
  region(52,57,147,104,$nu E$)
  region(132,92,57,59,$mu E$)
  let nodes = (((70,8),$h$),((12,66),$i$),((120,66),$a$),((91,99),$b$),
    ((160,99),$c$),((67,143),$d$),((116,143),$e$),((139,124),$f$),((177,143),$g$))
  for (a,b) in ((0,1),(0,2),(2,3),(2,4),(5,3),(3,6),(6,5),(4,7),(4,8),(7,8)) {
    arrow(nodes.at(a).first(), nodes.at(b).first(), gap: 7)
  }
  label(12,66,circle(radius: 7pt,stroke: 0.55pt))
  segment((7,71),(17,61),pen: 0.55pt)
  for (p,name) in nodes { label(..p,name) }
})
