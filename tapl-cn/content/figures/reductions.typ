#import "drawing.typ": *

#let diamond(stage) = canvas(186, 109, {
  let p(i, j) = (93 + (2*j - i)*21, 6 + i*24)
  for i in range(5) {
    for j in range(i+1) {
      let outer = j == 0 or j == i
      if outer or i <= stage {
        let name = if i == 0 { $r$ } else if not outer {
          if i == 2 { $u_2$ }
        } else if i == 4 { if j == 0 { $s$ } else { $t$ } }
        else if i == 3 { $dots.h$ } else if j == 0 { $s_#i$ } else { $t_#i$ }
        label(..p(i,j), name)
      }
      if i < 4 {
        for k in (j, j+1) {
          let side = k == 0 or k == i+1
          if side or i+1 <= stage {
            arrow(p(i,j), p(i+1,k), gap: 7, dashed: not side)
          }
        }
      }
    }
  }
})

// Integer lattice coordinates keep parallel reductions aligned across views.
#let lattice(nodes, edges, w, h) = canvas(w, h, {
  let pt(p) = (9 + 23*p.at(0), 8 + 23*p.at(1))
  for (a, b, dashed) in edges {
    arrow(pt(a), pt(b), gap: 6, double: true, dashed: dashed)
  }
  for (p, name) in nodes { label(..pt(p), name) }
})

#let confluence(filled: false) = {
  let nodes = ()
  let edges = ()
  for row in range(if filled { 7 } else { 4 }) {
    let span = calc.min(row, 6 - row)
    for x in range(3 - span, 4+span, step: 2) {
      let side = x == 3 - row or x == 3+row
      if side or filled {
        let name = if row == 0 { $S$ } else if x == 0 { $T$ }
          else if x == 6 { $U$ } else if row == 6 { $V$ }
          else if (x,row) in ((1,2),(5,2),(2,3),(4,3),(1,4),(5,4)) { $dots.h$ }
          else { $dot.c$ }
        nodes.push(((x,row), name))
        for dx in (-1,1) {
          let nx = x+dx
          let outer = row < 3 and calc.abs(nx - 3) == row+1
          if outer or (filled and calc.abs(nx - 3) <= 5 - row) {
            edges.push(((x,row),(nx,row+1),not outer))
          }
        }
      }
    }
  }
  lattice(nodes, edges, 156, if filled { 155 } else { 86 })
}

#let zigzag(filled: false) = {
  let path = ((0,2),(1,3),(2,2),(3,1),(4,2),(5,1),(6,0),(7,1))
  let nodes = path.enumerate().map(((i,p)) => (p, if i == 0 { $S$ } else if i == 7 { $T$ } else { $dot.c$ }))
  let edges = ()
  for (a,b) in path.windows(2) {
    edges.push(if a.at(1) < b.at(1) { (a,b,false) } else { (b,a,false) })
  }
  if filled {
    for (p, a, b) in (
      ((6,2),(5,1),(7,1)), ((5,3),(4,2),(6,2)), ((3,3),(2,2),(4,2)),
      ((2,4),(1,3),(3,3)), ((4,4),(3,3),(5,3)), ((3,5),(2,4),(4,4)),
    ) {
      nodes.push((p,$dot.c$))
      edges.push((a,p,true))
      edges.push((b,p,true))
    }
  }
  lattice(nodes, edges, 179, if filled { 132 } else { 86 })
}

#let cube = canvas(128, 124, {
  let nodes = (
    ((12,115), $lambda_(→)$), ((82,115), $L F$), ((12,45), $upright(F)$),
    ((82,45), $dot.c$), ((46,80), $lambda_omega$), ((117,80), $dot.c$),
    ((46,10), $upright(F)_omega$), ((117,10), $C C$),
  )
  for (a,b) in ((4,5),(4,6),(5,7),(6,7),(0,4),(1,5),(2,6),(3,7),
    (0,1),(0,2),(1,3),(2,3)) {
    let p = nodes.at(a).first()
    let q = nodes.at(b).first()
    let dir = direction(p,q)
    // Interrupt the rear edges where they pass behind a front edge.
    if (a,b) == (4,6) {
      segment(offset(p,dir,10), (46,48))
      segment((46,42), offset(q,dir,-10))
    } else if (a,b) == (4,5) {
      segment(offset(p,dir,10), (79,80))
      segment((85,80), offset(q,dir,-10))
    } else {
      segment(offset(p,dir,10), offset(q,dir,-10))
    }
  }
  for (p,name) in nodes { label(..p, box(fill: white, inset: 1pt, name)) }
})
