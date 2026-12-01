#import "drawing.typ": *

// The width of each inference bar follows its premises and conclusion.
#let rule(premises, conclusion, name: none) = context {
  let above = box(premises)
  let width = calc.max(measure(above).width, measure(conclusion).width) + 3pt
  let tree = stack(dir: ttb, spacing: 2pt,
    align(center, above), line(length: width, stroke: 0.45pt), align(center, conclusion))
  let drawn = box(width: width, tree)
  if name == none { return drawn }
  let caption = box(smallcaps(name))
  let height = measure(drawn).height
  let rule-y = height - measure(conclusion).height - 2pt
  box(width: width + 2pt + measure(caption).width, height: height, {
    place(top + left, drawn)
    place(top + left, dx: width + 2pt, dy: rule-y - measure(caption).height/2, caption)
  })
}
#let pair(a,b) = box[#a #h(8pt) #b]
#let omitted = $dots.v$
#let judgment(s) = raw(s)
#let derive(p,s,name: none) = rule(p,judgment(s),name: name)

#let deriv-a = {
  let perm = rule([], stack(dir: ttb,spacing: 2pt,raw("{x:Nat,y:Nat,z:Nat}"),
    raw("<: {y:Nat,x:Nat,z:Nat}")), name: [S-RcdPerm])
  let width = rule([],stack(dir: ttb,spacing: 2pt,raw("{y:Nat,x:Nat,z:Nat}"),
    raw("<: {y:Nat}")), name: [S-RcdWidth])
  derive(pair(perm,width),"{x:Nat,y:Nat,z:Nat} <: {y:Nat}",name: [S-Trans])
}
#let deriv-b = {
  let field = derive([],"Rxy <: Rx",name: [S-RcdWidth])
  let res = derive([],"Nat <: Nat",name: [S-Refl])
  let arr = derive(pair(field,res),"Rx→Nat <: Rxy→Nat",name: [S-Arrow])
  let fun = derive(pair(derive(omitted,"⊢ f : Rx→Nat"),arr),"⊢ f : Rxy→Nat",name: [T-Sub])
  derive(pair(fun,derive(omitted,"⊢ xy : Rxy")),"⊢ f xy : Nat",name: [T-App])
}
#let deriv-c = {
  let trans = derive(pair(derive([],"Rxy <: Rx",name: [S-RcdWidth]),
    derive([],"Rx <: Rx",name: [S-Refl])),"Rxy <: Rx",name: [S-Trans])
  let arg = derive(pair(derive(omitted,"⊢ xy : Rxy",name: [T-Rcd]),trans),"⊢ xy : Rx",name: [T-Sub])
  derive(pair(derive(omitted,"⊢ f : Rx→Nat"),arg),"⊢ f xy : Nat",name: [T-App])
}
#let deriv-d = {
  let trans = derive(pair(derive(omitted,"S <: U"),derive(omitted,"U <: T")),"S <: T",name: [S-Trans])
  derive(pair(derive(omitted,"Γ ⊢ t : S"),trans),"Γ ⊢ t : T",name: [T-Sub])
}
#let deriv-e = {
  let first = derive(pair(derive(omitted,"Γ ⊢ t : S"),derive(omitted,"S <: U")),"Γ ⊢ t : U",name: [T-Sub])
  derive(pair(first,derive(omitted,"U <: T")),"Γ ⊢ t : T",name: [T-Sub])
}
#let support-rules = box({
  for (premises, conclusion) in (
    ($i quad a$, $h$), ($b quad c$, $a$), ($b$, $d$), ($d$, $e$),
    ($e$, $b$), ($f quad g$, $c$), ($g$, $f$), ([], $g$),
  ) {
    rule(premises, conclusion)
    h(5pt)
  }
})
#let store-pair = canvas(160, 49, {
  for (x,name,shared) in ((28,"a",false),(123,"b",true)) {
    label(x,8,raw(name + " =  { , }"))
    let xs = if shared { (x+13,x+13) } else { (x+1,x+32) }
    for (i,tx) in xs.enumerate() {
      arrow((x+10+i*12,13),(tx,31))
      if i == 0 or not shared {
        label(tx,39,rect(width: 18pt,height: 14pt,radius: 5pt,stroke: 0.5pt,
          inset: 0pt,align(center+horizon, raw("0"))))
      }
    }
  }
})
