// 程序设计语言的类型系统 — Didier Rémy
// mpri.typ（cours-mpri.pdf 的 Typst 转写，2025 年 12 月 17 日版本）的简体中文译本。

#set document(title: "程序设计语言的类型系统", author: "Didier Rémy")
#set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm), numbering: "1",
  header: context {
    let p = here().page()
    let starts = query(heading.where(level: 1)).filter(x => x.location().page() == p)
    if starts.len() > 0 { return }
    let chs = query(selector(heading.where(level: 1)).before(here()))
    if chs.len() == 0 { return }
    let ch = chs.last()
    set text(style: "italic", size: 0.9em)
    if calc.even(p) {
      let t = if ch.numbering != none [第 #counter(heading).at(ch.location()).first() 章　#ch.body] else { ch.body }
      [#p #h(1fr) #t]
    } else {
      let secs = query(heading.where(level: 2))
        .filter(x => ch.location().page() <= x.location().page() and x.location().page() <= p)
      let t = if secs.len() > 0 {
        let sc = secs.find(x => x.location().page() == p)
        if sc == none { sc = secs.last() }
        if sc.numbering == none { sc.body } else {
          [#numbering("1.1", ..counter(heading).at(sc.location()))　#sc.body]
        }
      } else { ch.body }
      [#t #h(1fr) #p]
    }
  },
  footer: context {
    let p = here().page()
    if query(heading.where(level: 1)).any(h => h.location().page() == p) {
      align(center, str(p))
    }
  })
#set text(font: ("New Computer Modern", "Noto Serif CJK SC"), size: 11pt, lang: "zh", region: "cn")
#show emph: set text(font: ("New Computer Modern", "Noto Sans CJK SC"))
#show strong: set text(font: ("New Computer Modern", "Noto Sans CJK SC"))
#set par(justify: true, first-line-indent: (amount: 2em, all: false), spacing: 0.9em, leading: 0.8em)
#show math.equation: set text(font: "New Computer Modern Math")
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.85em)
#show raw.where(block: true): it => block(inset: (left: 1.5em, y: 0.3em), width: 100%, it)
#set heading(numbering: "1.1.1")
#show heading: set text(font: ("New Computer Modern", "Noto Sans CJK SC"))
#set figure.caption(separator: [　])
#show heading.where(level: 1): it => {
  set par(first-line-indent: 0pt)
  counter(figure.where(kind: "fig")).update(0)
  counter(footnote).update(0)
  pagebreak(weak: true, to: "odd")
  v(3em)
  if it.numbering != none {
    text(size: 1.6em, weight: "bold")[第 #counter(heading).display("1") 章]
    v(1em)
  }
  text(size: 2em, weight: "bold", it.body)
  v(2em)
}
#show heading.where(level: 2): set text(size: 1.4em)
#show heading.where(level: 3): set text(size: 1.15em)
#show heading.where(level: 4): set heading(numbering: none, outlined: false, bookmarked: false)
#show heading.where(level: 4): it => block(width: 100%, above: 1.1em, below: 0.6em, sticky: true, {
  set par(first-line-indent: 0pt)
  text(weight: "bold", it.body)
})
#set list(indent: 1em)
#set enum(indent: 1em)
#show link: set text(fill: rgb("#1a4b8c"))
#set footnote.entry(separator: line(length: 30%, stroke: 0.5pt))

// ---------------------------------------------------------------------------
// 引理与推论在原书中共用一套编号，其他环境各自连续编号。

#let mk-thm(kind, body-style: "italic") = (name: none, body) => {
  let series = if kind == "推论" { "引理" } else { kind }
  let thm-counter = counter("thm-" + series)
  thm-counter.step()
  block(width: 100%, above: 1em, below: 1em, breakable: true, {
    strong[#kind #context thm-counter.display()]
    if name != none { strong[（#name）] }
    h(0.5em)
    text(style: body-style, body)
  })
}
#let lemma = mk-thm("引理")
#let theorem = mk-thm("定理")
#let corollary = mk-thm("推论")
#let proposition = mk-thm("命题")
#let definition = mk-thm("定义", body-style: "normal")
#let remark = mk-thm("注记", body-style: "normal")
#let example = mk-thm("例", body-style: "normal")

#let ex-counter = counter("exercise")
// #exercise(id: "foo")[...] is answered by #solution(id: "foo")[...].
#let exercise(id: none, name: none, auto-sol: true, body) = {
  ex-counter.step()
  block(width: 100%, above: 1.2em, below: 1.2em, breakable: true, {
    strong[习题 #context ex-counter.display()]
    if name != none { strong[（#name）] }
    if id != none { [#metadata(id)#label("ex-" + id)] }
    h(0.5em)
    emph(body)
    if auto-sol { h(1fr) }
    box({
      if id != none and auto-sol {
        context {
          let sols = query(label("sol-" + id))
          if sols.len() > 0 {
            let loc = sols.first().location()
            link(loc, text(size: 0.75em, style: "italic")[（解答见第 #loc.page() 页）])
          }
        }
      }
      h(0.3em)
      box(width: 0.55em, height: 0.55em, stroke: 0.5pt)
    })
  })
}
#let solution(id: none, part: none, body) = block(width: 100%, above: 1.5em, below: 1.5em, breakable: true, {
  set par(first-line-indent: 0pt)
  block(below: 1em, text(size: 1.15em, weight: "bold", {
    [习题 ]
    context {
      let ex = query(label("ex-" + id))
      if ex.len() > 0 {
        let loc = ex.first().location()
        link(loc, str(ex-counter.at(loc).first()))
      } else [?]
    }
    [ 的解答]
    if part != none [，#part]
    if part == none [#metadata(id)#label("sol-" + id)]
  }))
  body
  h(1fr)
  box(width: 0.55em, height: 0.55em, fill: black)
})
#let proof(name: none, body) = block(width: 100%, above: 1em, below: 1em, breakable: true,
  inset: (left: 1.2em, right: 1.2em, y: 0.5em),
  stroke: (left: 0.5pt + luma(120), right: 0.5pt + luma(120)), {
  set text(size: 0.95em)
  underline(if name == none [证明] else [证明（#name）])
  [：]
  body
})
// Author's working notes, rendered as in the original.
#let note(who, body) = text(fill: rgb("#1f3fd0"), weight: "bold")[XXX \[ #emph(who): #body \]]
// Displayed equation with a tag on the right margin.
#let tagged(tag, body) = block(width: 100%, above: 0.8em, below: 0.8em,
  grid(columns: (1fr, auto, 1fr), [], body, align(right, tag)))

// ---------------------------------------------------------------------------
// Inference rules.
//   #rule(name: "App", $prem_1$, $prem_2$, $concl$)
// Premises may themselves be rules (derivation trees).

#let rule-name(n) = text(size: 0.7em, fill: luma(90), smallcaps(n))
#let rule(name: none, ..args) = {
  let a = args.pos()
  let concl = a.last()
  let prems = a.slice(0, a.len() - 1)
  let top = if prems.len() == 0 { none } else {
    grid(columns: prems.len(), column-gutter: 1.6em, align: bottom, ..prems)
  }
  box(baseline: 0.25em, context {
    let wb = measure(concl).width
    let wt = if top == none { 0pt } else { measure(top).width }
    let w = calc.max(wb, wt) + 0.4em
    let body = if top == none {
      box(width: w, align(center, concl))
    } else {
      stack(dir: ttb, spacing: 0.3em,
        box(width: w, align(center, top)),
        line(length: w, stroke: 0.45pt),
        box(width: w, align(center, concl)))
    }
    if name == none { body } else {
      if top == none {
        stack(dir: ttb, spacing: 0.3em, align(left, rule-name(name)), body)
      } else {
        grid(columns: 2, column-gutter: 0.3em, align: (right + bottom, bottom),
          stack(dir: ttb, rule-name(name), v(measure(concl).height + 0.2em)),
          body)
      }
    }
  })
}
// A row of rules, bottom aligned, centered, wrapping when too wide.
#let rules(..rs, gutter: 2.5em) = align(center, block(above: 1em, below: 1em, {
  set par(justify: false, first-line-indent: 0pt, leading: 1.2em)
  rs.pos().join(h(gutter, weak: true))
}))
// Several rows of rules.
#let ruleblock(..rows) = align(center, block(above: 1em, below: 1em, {
  set par(justify: false, first-line-indent: 0pt)
  stack(dir: ttb, spacing: 1.2em, ..rows.pos().map(r => r.join(h(2.5em))))
}))

// Grammar display: rows of (lhs, "::=", rhs, comment)
#let grammar(..rows) = align(center, block(above: 1em, below: 1em,
  grid(columns: 4, column-gutter: 0.8em, row-gutter: 0.55em, align: (right, center, left, left),
    ..rows.pos().flatten())))

// ---------------------------------------------------------------------------
// Notations

#let dom = math.op(math.sans("dom"))
#let ftv = math.op(math.sans("ftv"))
#let fv = math.op(math.sans("fv"))
#let kw(s) = math.bold(math.upright(s))
#let tlet = math.sans("let")
#let tin = math.sans("in")
#let tsub(x, v) = $[#x |-> #v]$
#let sem(..xs) = $lr(⟦ #xs.pos().join($, $) ⟧)$
#let fresh = math.class("relation", "#")
#let sf(body) = text(font: "DejaVu Sans", size: 0.88em, body)

// Figures numbered per chapter.
#let fig(body, caption: none) = figure(body, caption: caption, kind: "fig", supplement: [图],
  numbering: n => numbering("1.1", counter(heading).get().first(), n))
// Previously defined material, shown in gray.
#let old(x) = text(fill: luma(150), x)
// Cross references to arbitrary anchors: #anchor("x") ... #pref("x") gives its page.
#let anchor(id) = [#metadata(id)#label(id)]
#let pref(id) = context {
  let r = query(label(id))
  if r.len() > 0 { let loc = r.first().location(); link(loc, str(loc.page())) } else [??]
}
#let details(id) = [#h(1fr) #box(text(size: 0.8em)[（证明细节见第 #pref(id) 页）])]

// Tiny diagram helper: place content and arrows on a canvas (coordinates in cm).
#let diagram(width, height, ..items) = box(width: width * 1cm, height: height * 1cm,
  items.pos().join())
#let dnode(x, y, body) = context {
  let sz = measure(body)
  place(top + left, dx: x * 1cm - sz.width / 2, dy: y * 1cm - sz.height / 2, body)
}
#let darrow(x1, y1, x2, y2, paint: black, dash: none, label: none, lx: 0, ly: -0.3) = {
  let st = (paint: paint, thickness: 0.6pt, dash: dash)
  place(top + left, line(start: (x1 * 1cm, y1 * 1cm), end: (x2 * 1cm, y2 * 1cm), stroke: st))
  let dx = x2 - x1
  let dy = y2 - y1
  let n = calc.sqrt(dx * dx + dy * dy)
  let (ux, uy) = (dx / n, dy / n)
  let hx = x2 - 0.15 * ux
  let hy = y2 - 0.15 * uy
  place(top + left, line(start: (x2 * 1cm, y2 * 1cm), end: ((hx - 0.07 * uy) * 1cm, (hy + 0.07 * ux) * 1cm), stroke: (paint: paint, thickness: 0.6pt)))
  place(top + left, line(start: (x2 * 1cm, y2 * 1cm), end: ((hx + 0.07 * uy) * 1cm, (hy - 0.07 * ux) * 1cm), stroke: (paint: paint, thickness: 0.6pt)))
  if label != none { dnode((x1 + x2) / 2 + lx, (y1 + y2) / 2 + ly, text(size: 0.85em, label)) }
}
// Section header for an omitted proof, with an anchor that #details(id) points to.
#let proofsec(id, title) = block(above: 1.5em, below: 1em,
  text(size: 1.15em, weight: "bold", title) + anchor(id))

// ---------------------------------------------------------------------------
// 标题页与目录

#page(header: none, numbering: none)[
  #set par(first-line-indent: 0pt)
  #v(6cm)
  #align(center)[
    #text(size: 24pt)[程序设计语言的类型系统]
    #v(0.6em)
    #text(size: 14pt, style: "italic")[Type systems for programming languages]
    #v(1.5em)
    #text(size: 14pt)[Didier Rémy]
    #v(1em)
    #text(size: 12pt)[2020–2021 学年]
    #v(0.5em)
    #text(size: 12pt)[2025 年 12 月 17 日版本]
    #v(0.5em)
    #text(size: 11pt)[（简体中文译本）]
  ]
]
#pagebreak(to: "odd")
#{
  set par(first-line-indent: 0pt)
  show outline.entry.where(level: 1): it => { v(0.8em); strong(it) }
  outline(title: [目录], indent: auto, depth: 3)
}

// ---------------------------------------------------------------------------
= 引言

本讲义涵盖 MPRI（巴黎计算机科学研究型硕士项目#footnote[#link("https://mpri-master.ens.fr/doku.php?id=start")[Master Parisien de Recherche en Informatique]。（译注　原文作“Master Parisian de Recherche en Informatique”，且无链接；译文按该项目的法文正式名称更正，并补充了网址。）]）课程《函数式程序设计语言的类型与语义》的部分内容。该课程于 2010、2011 和 2012 年讲授。

本课程旨在为学生提供理解现代程序设计语言、为现有语言设计扩展或设计新语言所需的基础知识。课程侧重于程序设计语言的语义。

我们以形式化的方式介绍程序设计语言，包括其语法、类型系统和操作语义。然后我们证明语义的可靠性，_即_良类型的程序不会出错。我们不研究完整的语言，而是研究它们的核心演算，在此基础上可以很容易地加入其他构造。底层计算语言由无类型 $lambda$-演算加上原语、存储等构成。

== 课程概览

本讲义只覆盖课程的一部分，即下文_有类型语言_一段所描述的内容。这里我们对整门课程作一个简要概览，以便将_有类型语言_的学习置于整体背景之中。

#[*无类型语言*] 尽管我们所研究的程序设计语言都是有类型的，但它们底层的计算模型是无类型
$lambda$-演算。也就是说，类型在类型检查之后、求值之前可以被丢弃。

因此，尽管默认读者已经掌握无类型 $lambda$-演算，课程仍从回顾它的若干要点开始。我们展示如何用常量、原语以及若干其他构造扩展纯 $lambda$-演算，使之成为一个小型程序设计语言。这也是介绍源程序变换和函数式语言编译技术的机会，这些技术并不太依赖于类型。这一部分由 Xavier Leroy 讲授。

#[*有类型语言*] 类型在现代程序设计语言的设计中扮演着核心角色，因此在本课程中也起着关键作用。事实上，一旦我们将研究限制在函数式语言上，语言之间的主要差异往往更多地体现在它们类型系统的差异上，而不是设计的其他方面。

因此，本课程主要围绕类型系统来组织。我们回顾简单类型 $lambda$-演算——函数式语言中最简单的类型系统——并展示如何用程序设计语言的其他基本构造来扩展它。

我们通过 System #sf[F] 引入多态。我们将 ML 介绍为 System #sf[F] 的一个受限版本，其类型重建简单而高效。实际上，我们引入了 ML 的一个轻微推广 HM(X)，以便简化并推广对 ML 类型重建的研究。我们还讨论 System
#sf[F] 中的类型重建技术，但不对其细节作形式化处理。

我们介绍存在类型：先在 System #sf[F] 中引入，再讨论如何将其融入 ML。

最后，我们研究重载问题。重载不同于其他语言构造，因为源程序的语义依赖于它们的类型，尽管类型在运行时应当被擦除！我们以重载为例介绍 _elaboration_，即把语义依赖类型的源项翻译为内部语言中的项，使其求值无需再查阅类型。

#[*走向程序证明*] 类型（如 ML 或 System #sf[F] 中的类型）保证了类型可靠性，_即_程序不会出错。然而，无论多么有用，这仍然是程序的一个弱性质。人们常常希望为程序的实际行为写出更精确的规范，并证明实现相对于这些规范是正确的。数据结构更精细的不变式可以通过广义代数数据类型（GADT）在类型中表达；更进一步则可以使用依赖类型。不过，也可以在类型本身之外描述程序的行为，通过写出作为前置和后置条件的逻辑公式，并机械地验证它们，_例如_使用证明助手。这一系列解决方案将由 Yann Regis-Gianas 介绍。

#[*子类型与递归类型*] 课程的最后一部分由 Giuseppe Castagna 讲授，重点是子类型，尤其是语义子类型。这使得可以使用非常精确的类型来描述半结构化数据。递归类型也在这一背景下介绍，它们在其中起着关键作用。

== 预备知识

我们假定读者熟悉程序设计语言的概念。具备一些用 ML 或 Haskell 等有类型函数式语言编程的经验会很有帮助。

需要一些关于操作语义、$lambda$-演算、项和代换的知识。缺少相关背景的读者可以在 Pierce (2002) 的
_Types And Programming Languages_ 一书中找到相关章节。

== 关于函数式程序设计

_函数式程序设计_一词有多种含义。函数式程序设计将函数视为普通数据，特别地，函数可以作为参数传给其他函数，也可以存储在数据结构中。

函数式程序设计背后的一个常见思想是，重复的模式可以抽象为可多次调用的函数，从而避免代码重复。因此，函数式程序设计通常鼓励以无副作用的变换处理数据，并在不同程度上避免使用可变数据。（与之相反，主流的面向对象程序设计语言将对象视为主要的数据种类，并鼓励使用可变数据。）

函数式程序设计语言传统上是有类型的（Scheme 和 Erlang 是例外），并与逻辑有着密切联系。我们将关注有类型语言。函数式程序设计强调在不同上下文中复用同一段代码，因此这些语言需要并广泛使用多态；在大规模编程时，对实现细节的抽象依赖于富有表达力的模块系统。正如下文所述，类型无疑起着核心作用。

函数式程序设计语言通常被赋予一个源自 $lambda$-演算的精确而形式化的语义。有些语言采用严格求值（如 ML），有些采用惰性求值（如 Haskell，见 Hughes (1989)）。这一差异对语言设计和编程风格有很大影响，但通常对定型影响不大。

函数式程序设计语言通常是顺序语言，其求值模型不是并发的，尽管核心语言之后可以扩展原语以支持并发。

== 关于类型

类型是对程序片段行为的简洁而形式化的描述。例如，$sans("int")$ 描述一个求值为整数的表达式；$sans("int") -> sans("bool")$ 描述一个将整数参数映射为布尔结果的函数；$(sans("int") -> sans("bool")) -> (sans("list") sans("int") -> sans("list") sans("int"))$
描述一个将整数谓词映射为整数列表变换器的函数。

类型必须是_可靠的_。也就是说，程序的行为必须符合其类型的规定。因此，必须对类型进行检查，并拒绝类型错误的程序。

类型之所以有用，原因多种多样：首先，它们是可由机器检查的文档。更重要的是，它们提供安全性保证。正如
Milner (1978) 所言：“良类型的表达式不会出错。”（“Well-typed expressions do not go wrong.”）更强的类型系统还能对信息安全、资源用量和计算复杂度等给出保证。类型促进分离编译、模块化和抽象。Reynolds (1983)
说过：“类型结构是一种用来维护抽象层次的语法约束。”类型可以是抽象的。即使看似非抽象的类型也提供了一定程度的抽象。例如，函数类型并不说明函数在机器层面上是如何表示的。类型还可以用来驱动编译器优化。

类型检查是组合式的：对一个应用的类型检查取决于函数的类型和参数的类型，而不取决于它们的代码。这是模块化和代码维护的关键：用另一个同类型的函数替换一个函数，将保持整个程序的良类型性。

#[*保类型编译*] 类型在低级程序设计语言中同样有意义——即使是汇编语言也可以是静态类型的！这一观点最早由
Morrisett et al. (1999) 推广开来。在保类型的编译器中，每个中间语言都是有类型的，每个编译阶段都把有类型的程序映射为有类型的程序。保持类型有助于理解变换、帮助调试变换，并为语义保持的证明铺平道路
(Chlipala, 2007)。有趣的是，较低级的程序设计语言往往比其高级对应物需要更丰富的类型系统。

#[*有类型还是无类型？*] Reynolds (1985) 很好地总结了一场漫长而相当激烈的争论：“一方声称无类型语言无法进行编译期错误检查，并且简洁到难以理解的地步；另一方则声称有类型语言排除了多种强大的编程技术，并且冗长到难以理解的地步。”一个具有可判定类型检查（或许还有可判定的类型推断）的可靠类型系统必然是保守的。

后来，Reynolds 也为这场争论下了结论：“从理论家的角度看，双方都是对的，他们的论点正是寻求比现有有类型语言中所用的更灵活、更简洁的类型系统的动机。”

如今，问题更多在于是使用基本类型（_例如_ ML 或 System #sf[F] 中的类型），还是使用复杂类型（_例如_
依赖类型、逻辑断言、仿射类型、能力与所有权等），抑或像 CompCert 项目 (Leroy, 2006) 那样进行完整的程序证明！

#[*显式类型还是隐式类型？*] 程序设计语言是有类型还是无类型的问题，不应与该语言的类型是显式还是隐式的问题相混淆。

为程序标注类型可能导致大量冗余。当类型必须被显式地、重复地给出时，它们甚至可能变得极其繁琐。在一些病态情形下，它们甚至可能使源项的大小非线性地增长。这就需要一定程度的_类型重建_（也称_类型推断_），即源程序可以包含部分——而非全部——类型信息。

如果求值不依赖类型，即便语言本身有类型，原则上也可以完全省略类型标注。此时，一个程序是良类型的，当且仅当它可以由某个良类型的显式类型程序擦除类型得到。然而，对于表达力强的类型系统，完全的类型重建不可判定，因此需要部分类型重建算法。

类型重建的一个重要问题是：它对程序的微小改动是否足够稳健。由于类型系统是组合式的，类型推断问题常常可以表述为约束求解问题，其中约束由关于类型的谓词、合取和存在量化构成。

== 致谢

本讲义基于 #link("http://cristal.inria.fr/~fpottier")[François Pottier] 多年讲授的一门早期课程，并仍包含其中的大量材料。

// ---------------------------------------------------------------------------
= 无类型 $lambda$-演算

在本课程中，$lambda$-演算是底层的计算语言。$lambda$-演算支持对许多程序设计语言的_自然_编码
(Landin, 1965)，因此为研究类型系统提供了合适的环境。根据 Church 论题，任何图灵完备的语言都可以用来编码任何程序设计语言。然而，要借助编码来理解被编码语言的类型规则，所用的编码还得足够自然、简单。借助
$lambda$-演算，我们的大部分结果也可以应用于其他语言（Java、汇编语言_等_）。

无类型 $lambda$-演算及其用程序设计语言主要构造进行的扩展，已在 Xavier Leroy 讲授的课程第一部分中介绍过。下面我们只回顾本部分课程中用到的一些记号和概念。

== 语法 <gloss-hoas>

设项变量构成一个可数无限集，用字母 $x$ 代表任意项变量。于是 _$lambda$-项_（也称_项_和_表达式_）由如下文法给出：
$ a ::= x | lambda x. a | a space a | dots $
这个定义表示，表达式 $a$ 是变量 $x$、抽象 $lambda x. a$ 或应用 $a_1 space a_2$。“$dots$”只是一个占位符，代表稍后将引入的更多项构造。形式上，在当前的表达式定义中“$dots$”取为空。不过，我们以后可以扩展表达式，例如用元记号加入 let 绑定：
$ a ::= dots | tlet x = a tin a $
这意味着新的表达式集合应理解为：
$ a ::= #old($x | lambda x. a | a space a$) | tlet x = a tin a $

表达式 $lambda x. a$ 在 $a$ 中_绑定_变量 $x$。我们用 $[x |-> a_0] a$ 表示在 $a$ 中用 $a_0$ 对 $x$ 进行避免捕获的代换。仅在约束变量的命名上有差别的项视为相等。也就是说，$lambda x_1. lambda x_2. x_1 space (x_1 space x_2)$ 与 $lambda y. lambda x. y space (y space x)$ 实际上是同一个项。而当 $y$ 不在 $a$ 中_自由_出现时，$lambda x. lambda x. a$ 等于 $lambda y. lambda x. a$。

在考察项的结构时，我们常常需要打开一个 $lambda$-抽象 $lambda x. a$，以考察其函数体 $a$。此时 $a$ 通常含有
$x$ 的自由出现（它们在 $lambda x. a$ 中是受约束的）。给定任意有限的变量集，我们总可以_不失一般性地_#footnote[英文常缩写为 w.l.o.g.，即 without loss of generality。（译注　原脚注只有“without lost of generality.”一句，拼写有误；此处改正并作了说明。）]选取对该集合_新鲜_的约束变量 $x$，即 $x$ 不在该集合中。

#[*具体语法与抽象语法*] 在元理论研究中，我们关心的是表达式的抽象语法，而不是其具体语法。因此，我们倾向于把表达式看作它们的_抽象语法树_。不过，我们仍需要在纸上书写表达式，_即_字符串，因此需要某种项的具体语法。折中的办法是采用一种与抽象语法一一对应的具体语法。

#grid(columns: (1fr, auto), column-gutter: 1.5em,
[
具体记号下的表达式，_例如_ $lambda x. lambda y. x space y$，必须理解为它的抽象语法树（见右侧）。

为方便起见，我们有时会引入语法糖作为简写；此时应按照其展开后的某种原始形式来理解它。例如，我们可以引入多参数函数 $lambda x y. a$ 作为 $lambda x. lambda y. a$ 的简写，这只是为了纸面记号的简洁或例子的可读性，而并没有在抽象语法中引入新的表达式形式。（尽管研究多参数函数也是可能的，那时它就不再是语法糖了，但这不是我们在此采取的路线。）
],
box(width: 4.2cm, height: 4.6cm, {
  let node(x, y, body) = place(top + left, dx: x - 0.6cm, dy: y - 0.25cm,
    box(width: 1.2cm, height: 0.5cm, align(center + horizon, body)))
  let edge(x1, y1, x2, y2) = place(top + left, line(start: (x1, y1), end: (x2, y2), stroke: 0.4pt))
  node(1.2cm, 0.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $lambda \_ . \_$))
  edge(1.0cm, 0.55cm, 0.4cm, 1.1cm); node(0.3cm, 1.3cm, $x$)
  edge(1.4cm, 0.55cm, 2.2cm, 1.1cm)
  node(2.4cm, 1.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $lambda \_ . \_$))
  edge(2.2cm, 1.55cm, 1.6cm, 2.1cm); node(1.5cm, 2.3cm, $y$)
  edge(2.6cm, 1.55cm, 3.3cm, 2.1cm)
  node(3.4cm, 2.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $\_ space \_$))
  edge(3.2cm, 2.55cm, 2.6cm, 3.1cm); edge(3.6cm, 2.55cm, 4.0cm, 3.1cm)
  node(2.6cm, 3.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $dot$))
  node(4.0cm, 3.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $dot$))
  edge(2.6cm, 3.55cm, 2.6cm, 4.0cm); edge(4.0cm, 3.55cm, 4.0cm, 4.0cm)
  node(2.6cm, 4.25cm, $x$); node(4.0cm, 4.25cm, $y$)
}))

在形式化地研究程序设计语言时，核心语言通常保持尽可能小，避免引入那些已能用现有构造表达——或只是现有构造的平凡变体——的新构造。事实上，冗余的构造常常会掩盖语言语义的本质。

#exercise(id: "term")[
  定义一个数据类型 `term` 来表示无类型 $lambda$-演算的抽象语法。
]

#exercise(id: "hoas", auto-sol: false)[
  高阶抽象语法（HOAS）利用宿主语言（这里是 OCaml）的绑定和 $alpha$-变换机制，来实现所表示语言的绑定和 $alpha$-变换。#footnote[译注　原文作“of the concrete language”，指被表示的对象语言，此处按原意译出。]HOAS 的参数化版本还以变量的类型作为参数。
  ```ocaml
  type 'a pterm =
    | PVar of 'a
    | PFun of ('a -> 'a pterm)
    | PApp of 'a pterm * 'a pterm
  ```
  例如，我们可以定义
  ```ocaml
  let h = PApp (PFun (fun f -> PApp (PVar f, PVar f)), PFun (fun x -> PVar x))
  ```
  注意 $h$ 对项变量的类型是多态的。它表示 $lambda$-演算的哪个项？#h(1fr)#box(link(label("sol-hoas"), text(size: 0.75em, style: "italic")[（解答见第 #pref("sol-hoas") 页）]))

  写一个函数 `to_term`，把以 HOAS 表示的项（类型为 `pterm`）转换成以具体语法表示的项（类型为 `term`）。#h(1fr)#box(link(label("sol-hoas-2"), text(size: 0.75em, style: "italic")[（解答见第 #pref("sol-hoas-2") 页）]))
]

== 语义

$lambda$-演算的语义由_小步操作_语义给出，_即_ $lambda$-项之间的一个归约关系。它也被称为_动态_语义，因为它描述了程序在_运行时_的行为，_即_程序执行时的行为。

=== 强归约策略与弱归约策略

对于纯 $lambda$-演算，可以允许_完全_归约，_即_归约可以在任何上下文中进行，特别是在 $lambda$-抽象之下。这意味着一个项可以按许多不同的方式归约，取决于先归约哪个可约式。尽管如此，$lambda$-演算的归约是合流的。特别地，若一个项是强规范化的（_即_不存在从它出发的无限归约路径），则不论按什么次序归约到底，最终都会得到同一个范式。

与之相反，程序设计语言通常采用_弱_归约策略，_即_不在抽象之下进行归约。做出这一选择的主要原因是归约的简单性和效率。

最常用的策略是_传值调用_（call-by-value），即先把实参归约为值，再用这个值代换函数的形参。有些语言使用_传名调用_（call-by-name）策略，将实参的求值推迟到实际使用时。在实现这种延迟求值时，人们通常采用_按需调用_（call-by-need）。它像传名调用一样推迟求值，又像传值调用一样共享求值结果。第一次用到实参时才对它求值，以后再用到它时可以直接使用这个结果。按需调用在形式化上更为微妙，人们常用传名调用语义作为它的近似。

虽然程序设计语言实现的是弱归约策略，但也可以分两步定义其语义，先使用完全归约，再限制归约路径以得到实际的策略。完全归约可以用来刻画某些在编译期进行的程序变换，例如部分求值。这种两步方法的另一个好处是，弱归约策略是完全归约的特例。对于限制归约路径后仍然成立的性质，#footnote[译注　原文作“(positive) properties”，此处按其含义（限制归约路径后仍保持成立的性质）意译。]只需针对完全归约证明一次，就可以将结论用于传值调用、传名调用等弱归约策略。

然而，类型可靠性之类的元理论性质，对于弱归约策略往往更容易建立。尽管用两步法定义程序设计语言的语义有一些优点，我们在此并不采用它，而是直接从弱归约策略开始。不过，我们会在某些地方非形式地讨论：如果采用了更一般的方法，哪些性质会成立。

=== 传值调用语义

我们选择_传值调用_语义。在涉及_引用_、异常或其他形式的副作用时，这一选择至关重要；除此之外，大部分类型论的机制同样适用于传名调用或按需调用——实际上适用于任何弱归约策略。

在纯 $lambda$-演算中，_值_就是函数：
$ v ::= lambda x. a | dots $
在传值调用 $lambda$-演算中，变量不是值。我们只对闭项求值，因此变量永远不会出现在求值位置上。注意在
_传值调用_ $lambda$-演算中任何函数都是值，其中 $a$ 可以是任意项。若允许强归约，函数体 $a$ 也可以继续归约，因此一个已达范式的函数，其函数体不含任何 $beta$-可约式。#footnote[译注　原文作“In a strong reduction setting, we could also evaluate the body of the function $a$, and then, $a$ should thus not contain any $beta$-redex”，表述含糊，此处按其意图解释性译出。]

_归约关系_ $a_1 --> a_2$ 归纳定义如下：
#rules(
  rule(name: $beta_v$, $(lambda x. a) space v --> [x |-> v] a$),
  rule(name: "Context", $a --> a'$, $e[a] --> e[a']$),
)
$[x |-> V]$ 是用 $V$ 代换 $x$ 的避免捕获的代换。我们用 $[x |-> V] a$ 表示它作用于项 $a$。求值只能在
_传值调用求值上下文_中进行，其定义如下：
$ e ::= [thin] space a | v space [thin] | dots $
注意，由于可以反复应用规则 #rule-name("Context")，我们只需要深度为一的求值上下文。任意深度的求值上下文可以定义为单洞上下文的栈：
$ macron(e) ::= [thin] | e[macron(e)] $

#exercise(id: "cbn")[定义传名调用 $lambda$-演算的语义。]

#exercise(id: "bigstep")[
  给出传值调用 $lambda$-演算的大步操作语义，并将其与小步语义比较。对于不终止的程序，你能说些什么？如何改进？
]

#exercise[
  为传值调用 $lambda$-演算写一个解释器。修改解释器使其具有传名调用语义；再修改为按需调用语义。你可以对求值进行插桩以统计求值步数。
]

==== 递归

递归是 $lambda$-演算固有的，因此归约可能不终止。例如，称为 $Delta$ 的项
$(lambda x. x space x) space (lambda x. x space x)$ 归约到它自身，因而可能永远归约下去。

$Delta$ 的一个轻微变体是不动点组合子 $Y$，定义为
$ lambda g. (lambda x. x space x) space (lambda z. g space (z space z)) $
将它应用于泛函 $G$，几步归约后，所得展开式在 $beta$-等价的意义下可写成 $G space (Y space G)$，这还不是一个值。在传值调用下，为了求出实参的值，递归会不断展开，甚至无法进入 $G$ 的函数体。#footnote[译注　原文这两句作“it reduces in a few steps to $G space (Y space G)$, which is not yet a value. In a call-by-value setting, this term actually reduces forever—before even performing any interesting computation step”，即“几步归约到 $G space (Y space G)$……在传值调用下，这个项实际上会永远归约下去——甚至在执行任何有意义的计算步骤之前”。严格说 $Y space G$ 只是与 $G space (Y space G)$ $beta$-等价，并不归约到它，故此处按 $beta$-等价译出，并对后一句作了解释性意译。]因此，我们改用它的 $eta$-展开版本 $Z$，用一个 $lambda$-抽象推迟递归调用：#footnote[译注　原文作“that guards the duplication of the generator $G$”（它保护（推迟）了生成元 $G$ 的复制），此处意译。]
$ lambda g. (lambda x. x space x) space (lambda z. g space (lambda v. z space z space v)) $

#exercise[
  验证 $Y space G$ 会永远归约下去，而 $Z space G$ 不会。再验证 $Z space G space v$ 的行为符合预期，即在对 $G$ 的函数体求值之后才展开递归。
]

#exercise(id: "zfix")[
  在 OCaml 中定义不动点组合子 $Z$——不使用 `let rec`。为什么需要 `-rectypes` 选项？#footnote[译注　原文误作 `-rectype`。]用 $Z$ 定义阶乘函数（仍不使用 `let rec`）。
]

#pagebreak(weak: true)
== 习题解答

#solution(id: "term")[
  ```ocaml
  type var = string
  type term =
    | Var of var
    | Fun of var * term
    | App of term * term
  ```
  用这一抽象语法定义项 $f u n a a$。#footnote[译注　原书将此项连写为“funaa”，没有进一步说明。]
]

#solution(id: "hoas")[
  $(lambda f. f space f) (lambda x. x)$。
]

#solution(id: "hoas", part: "问题 2")[
  #anchor("sol-hoas-2")
  ```ocaml
  let gensym = let n = ref 0 in fun () -> incr n; "x" ^ string_of_int !n;;
  let rec to_term = function
    | PFun f -> let x = gensym() in Fun (x, to_term (f x))
    | PApp (f, g) -> App (to_term f, to_term g)
    | PVar x -> Var x
  let t = to_term h

  val t : term = App (Fun ("x2", App (Var "x2", Var "x2")), Fun ("x1", Var "x1"))
  ```
]

#solution(id: "cbn")[
  值保持不变。求值上下文只允许在函数位置求值：
  $ e ::= [thin] space a $
  相应地，$beta$-归约不能要求其参数已被求值。因此传名调用的 $beta_n$ 规则为：
  #tagged($(beta_n)$, $(lambda x. a_0) space a --> [x |-> a] a_0$)
]

#solution(id: "bigstep")[
  #note("PED")[求值上下文不是必需的。我同时做了两处修改……需修正/解释] 大步语义定义了一个求值关系
  $cal(E) tack a ~> v$，其中求值环境 $cal(E)$ 把变量映射到值。该关系由以下推理规则定义。
  #rules(
    rule(name: "Eval-Fun", $cal(E) tack lambda x. a ~> lambda x. a$),
    rule(name: "Eval-Var", $x |-> v in cal(E)$, $cal(E) tack x ~> v$),
    rule(name: "Eval-App", $cal(E) tack a_1 ~> lambda x. a$, $cal(E) tack a_2 ~> v_2$,
      $cal(E), x |-> v_2 tack a ~> v$, $cal(E) tack a_1 space a_2 ~> v$),
  )
  规则 #rule-name("Eval-Fun") 表明函数是值，求值结果就是它自身。规则 #rule-name("Eval-App") 对应用的两边求值。如果左边求值为函数 $lambda x. a$，右边求值为 $v_2$，就在原环境中加入绑定 $x |-> v_2$，并在扩展后的环境中对 $a$ 求值。$a$ 的求值结果就是整个应用的求值结果。#footnote[译注　原讲义的规则在调用处的环境中求值函数体，因此采用动态作用域。要与前文的避免捕获代换一致，函数值应携带定义时的环境（即形成闭包），或者应直接把实参的值代入函数体。]

  注意这一定义是部分定义的：如果左边不求值为函数（_例如_它可能是一个自由变量），那么应用的求值就没有定义。类似地，对环境中未绑定的变量的求值也没有定义。

  此外，对于会循环的程序，例如 $(lambda x. x space x) space (lambda x. x space x)$，求值同样没有定义：人们会试图构造一个无限的求值推导，但由于这一过程永不结束，我们在形式上无法对其求值作出任何断言。
]

#solution(id: "zfix")[
  在 `fun x -> x x` 中，由 $lambda$ 绑定的变量 $x$ 被应用于自身。在 OCaml 的默认设置下，这会导致类型错误，因为 $x$ 必须同时具有类型 $alpha$ 和 $alpha -> beta$，也就是说，$alpha$ 必须满足递归类型方程 $alpha = (alpha -> beta)$。#footnote[译注　原文此处写作“这只有在 $alpha$ 是递归类型 $(dots (alpha -> dots) -> alpha)$ 时才可能”，所给形式有误。]使用 `-rectypes` 选项即可定义以下函数。#footnote[译注　原文将该选项误拼为 `-rectype`。]
  ```ocaml
  let zfix g = (fun x -> x x) (fun z -> g (fun v -> z z v))
  let gfact f n = if n > 0 then n * f (n-1) else 1
  let fact = zfix gfact;;
  let six = fact 3;;
  ```
  因此，`six` 的值为整数 6。
]

// ---------------------------------------------------------------------------
= 简单类型 $lambda$-演算

本章是对有类型语言的入门介绍。下一章对 System #sf[F] 的形式化也涵盖这里的演算。出于教学目的，我们仍在这个较简单的设定下给出全部定义和主要结果的证明；这样，后面在更一般的 System #sf[F] 中推广这些结论时会更容易理解。

== 语法

我们给出简单类型 $lambda$-演算的显式类型版本。因此，我们修改 $lambda$-演算的语法，为函数的参数加上类型标注。为避免混淆，对于显式类型的表达式，我们用 $M$ 而非 $a$ 来书写。
$ M ::= x | lambda x : tau. M | M space M | dots $
与之前一样，“$dots$”是语言后续扩展的占位符。类型用字母 $tau$ 表示，由如下文法定义：
$ tau ::= alpha | tau -> tau | dots $
其中 $alpha$ 表示类型变量。我们假定给定一个可数无限的类型变量集合。这个定义表示，类型 $tau$ 要么是类型变量
$alpha$，要么是箭头类型 $tau_1 -> tau_2$。

== 动态语义

给函数参数加上类型标注后，只需稍加修改就可沿用 $lambda$-演算的动态语义。归约时直接忽略这些标注。值和求值上下文变为：
$ V ::= lambda x : tau. M | dots #h(4em) E ::= [thin] space M | V space [thin] | dots $
_归约关系_ $M_1 --> M_2$ 归纳定义如下：
#rules(
  rule(name: $beta_v$, $(lambda x : tau. M) space V --> [x |-> V] M$),
  rule(name: "Context", $M --> M'$, $E[M] --> E[M']$),
)
显然，简单类型 $lambda$-演算的语义是类型擦除的，下一节（§3.3）将说明这一点。

== 类型系统

在有类型的 $lambda$-演算中，并非所有语法上良构的程序都被接受——只有良类型的程序才被接受。良类型性被定义为一个三元谓词 $Gamma tack M : tau$，称为_类型判断_。

_类型上下文_ $Gamma$（也称类型环境）是从程序变量到类型的绑定所组成的有限序列。空上下文记为 $emptyset$。类型上下文 $Gamma$ 可以用记号 $Gamma, x : tau$ 扩展一个新的绑定（$x$ 绑定到 $tau$）。为避免新绑定与 $Gamma$
中可能出现的其他绑定相混淆，我们不允许类型上下文多次绑定同一个变量。这并不构成限制，因为在源程序中总可以重命名约束变量以避免名字冲突。于是类型上下文可以看作从程序变量到其类型的有限函数。我们用 $dom(Gamma)$
表示 $Gamma$ 所绑定的变量集合，用 $Gamma(x)$ 表示 $Gamma$ 中绑定到 $x$ 的类型 $tau$，这意味着 $x$ 属于
$dom(Gamma)$。我们用 $x : tau in Gamma$ 表示 $Gamma$ 把 $x$ 映射到 $tau$，用 $x fresh dom(Gamma)$ 表示
$x in.not dom(Gamma)$。

类型判断由如下推理规则归纳定义：
#rules(
  rule(name: "Var", $Gamma tack x : Gamma(x)$),
  rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
  rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$, $Gamma tack M_1 space M_2 : tau_2$),
)
根据我们关于类型上下文良构性的约定，规则 #rule-name("Abs") 的前提隐含假设 $x fresh dom(Gamma)$。这一条件总能被满足，因为 $x$ 在表达式 $lambda x : tau. M$ 中是约束的，必要时可以重命名。

注意这一规范极其简单。在简单类型 $lambda$-演算中，该定义是_语法制导的_。也就是说，对一个表达式至多只有一条规则适用；因此证明判断 $Gamma tack M : tau$ 的推导树的形状完全由表达式 $M$ 的形状决定。并非所有类型系统都是如此。

类型推导是见证某个类型判断有效性的证明树：每个结点都是某条类型规则的应用。证明树要么是单个公理结点（即一条没有前提的类型规则），要么由一条类型规则及其子树构成，每个类型判断前提对应一棵子树。

例如，下面是复合函数在空环境中的一个_类型推导_，其中 $Gamma$ 代表
$f : tau_1 -> tau_2; g : tau_0 -> tau_1; x : tau_0$。
#rules(
  rule(name: "Abs",
    rule(name: "Abs",
      rule(name: "Abs",
        rule(name: "App",
          rule(name: "Var", $Gamma tack f : tau_1 -> tau_2$),
          rule(name: "App",
            rule(name: "Var", $Gamma tack g : tau_0 -> tau_1$),
            rule(name: "Var", $Gamma tack x : tau_0$),
            $Gamma tack g space x : tau_1$),
          $Gamma tack f space (g space x) : tau_2$),
        $f : tau_1 -> tau_2, g : tau_0 -> tau_1 tack lambda x : tau_0. f space (g space x) : tau_0 -> tau_2$),
      $f : tau_1 -> tau_2 tack lambda g : tau_0 -> tau_1. lambda x : tau_0. f space (g space x) : (tau_0 -> tau_1) -> tau_0 -> tau_2$),
    $emptyset tack lambda f : tau_1 -> tau_2. lambda g : tau_0 -> tau_1. lambda x : tau_0. f space (g space x) : (tau_1 -> tau_2) -> (tau_0 -> tau_1) -> tau_0 -> tau_2$),
)
任取 $tau_0$、$tau_1$ 和 $tau_2$，这一推导都有效。反过来，这个项的任何推导都必定具有上述形状，其中 $tau_0$、$tau_1$ 和 $tau_2$ 为某些类型。#footnote[译注　原文列举类型参数时漏了 $tau_0$。]

这提示了一种类型推断的过程：先根据表达式的形状构造推导的形状，再求解类型上的约束，使推导有效。这一寻找可能推导的非形式过程，可以由_反演_引理加以形式化论证；该引理刻画了良类型项的子项可以如何被定型。

#lemma(name: "类型规则的反演")[
  设 $Gamma tack M : tau$。
  - 若 $M$ 是变量 $x$，则 $x in dom(Gamma)$ 且 $Gamma(x) = tau$。
  - 若 $M$ 是 $M_1 space M_2$，则对某个类型 $tau_2$ 有 $Gamma tack M_1 : tau_2 -> tau$ 且
    $Gamma tack M_2 : tau_2$。
  - 若 $M$ 是 $lambda x : tau_0. M_1$，则 $tau$ 具有形式 $tau_0 -> tau_1$，且
    $Gamma, x : tau_0 tack M_1 : tau_1$。
]

反演引理是一个基本性质，在许多对项进行归纳推理的地方都会用到。尽管在我们这个简单的设定中它是平凡的，但明确地陈述它可以避免证明中的非形式推理；在更一般的设定中，它可能是一个需要重组类型推导的困难引理。

在我们的设定中，类型规则是_语法制导的_，也就是说，对任何给定的良构表达式，至多只有一条类型规则可能适用。于是类型推导树的形状是唯一的，并完全由项的形状决定。

此外，在给定的类型上下文中，每个良类型项都只有一个类型。因此，它的类型推导也是唯一的。证明是对项的结构作直接归纳。

因此，显式类型的项可以精确而简洁地描述类型推导（类型上下文除外），因为语言的项有具体语法。这使得可以对项进行归纳推理，而这往往比对类型推导进行归纳推理更轻松，因为项是具体对象，而推导则处于数学的元语言之中。

这也使得类型检查成为一个平凡的递归函数，它对每个表达式检查唯一的候选类型规则能否被正确实例化。

当然，语法制导的类型规则的存在依赖于源项中的类型信息。如果某些类型信息被隐式省略，类型推导的唯一性就很容易丧失。在极端情形下，类型可以完全隐式，只出现在类型推导中；此时同一个项会有许多不同的推导。

#[*显式类型与隐式类型？*] 我们对简单类型 $lambda$-演算的表述是_显式类型的_（也称 _Church 风格_），因为抽象的参数都标注了类型。简单类型 $lambda$-演算也可以是_隐式类型的_（也称 _Curry 风格_），即抽象的参数不加标注，就像普通 $lambda$-演算那样。

我们可以通过丢弃类型标注，轻松地把显式类型的表达式翻译为隐式类型的表达式。这称为_类型擦除_。我们用
$ceil(M)$ 表示 $M$ 的类型擦除，它按 $M$ 的结构归纳定义：
$
  ceil(x) & eq.delta x \
  ceil(lambda x : tau. M) & eq.delta lambda x. ceil(M) \
  ceil(M_1 space M_2) & eq.delta ceil(M_1) space ceil(M_2)
$
擦除简单类型演算中项 $M$ 的类型标注，得到的是一个无类型 $lambda$-项 $a$。#footnote[译注　原文此处写作 System #sf[F]。本节给出的擦除定义针对简单类型 $lambda$-演算。]

反过来，我们能否把隐式类型的表达式转换回显式类型的表达式，也就是说，能否重建缺失的类型信息？这等价于为隐式类型的项寻找类型推导。这称为_类型重建_（或_类型推断_），它比单纯检查显式类型项的类型要复杂得多——参见类型推断一章（§9）。

#[*无类型语义*] 注意，尽管归约在运行时携带着类型，类型实际上并不参与归约。直观上，项的语义与其类型擦除的语义相同。

形式上我们必须更加小心，因为项与其擦除并不处于同一个世界。我们可以通过在两者之间建立对应来说明两种语义是一致的。

如果源项上的任何归约步骤都可以在无类型语言中由其类型擦除重现（正向模拟），并且反过来，类型擦除之后的归约步骤也可以在有类型语言中追溯为相关源项之间的归约步骤（逆向模拟），则称该语义是_无类型的_或_类型擦除的_。形式上，这可以陈述如下：

#lemma(name: "正向模拟")[若 $M_1 --> M_2$，则 $ceil(M_1) --> ceil(M_2)$。]

#lemma(name: "逆向模拟")[
  若 $ceil(M) --> a$，则存在 $M'$ 使得 $M --> M'$ 且 $ceil(M') = a$。
]

用图示表示即为
#let simdiag(direct, caption) = box(width: 2.8cm, height: 3.2cm, {
  let at(x, y, body) = place(top + left, dx: x, dy: y, body)
  dnode(1.4, 0.15, $beta$)
  at(0.3cm, 0.4cm, $M_1$); at(2.0cm, 0.4cm, $M_2$)
  at(0.3cm, 1.8cm, $a_1$); at(2.0cm, 1.8cm, $a_2$)
  dnode(1.4, 2.4, $beta$)
  at(0cm, 1.1cm, $ceil(space)$); at(2.4cm, 1.1cm, $ceil(space)$)
  darrow(0.85, 0.55, 1.95, 0.55, paint: red, dash: if not direct { "dashed" })
  darrow(0.85, 1.95, 1.95, 1.95, paint: blue, dash: if direct { "dashed" })
  darrow(0.5, 0.9, 0.5, 1.7, paint: green.darken(20%), dash: if direct { "dashed" })
  darrow(2.2, 0.9, 2.2, 1.7, paint: green.darken(20%), dash: "dashed")
  at(0cm, 2.75cm, box(width: 2.8cm, align(center, caption)))
})
#align(center, grid(columns: 2, column-gutter: 4cm,
  simdiag(true)[正向模拟], simdiag(false)[逆向模拟]))

两个引理结合起来，就在显式类型的项与隐式类型的项之间建立了_双模拟_。

在这个简单演算中，两侧的归约步骤一一对应，证明也很直接，没有多少趣味。证明将在 System #sf[F] 这一更一般的情形中给出。一般而言（System #sf[F] 中就会如此），源项上可能存在只涉及类型、在编译后的项上没有对应物的归约步骤。此时可以把归约关系拆分为两部分：$-->_iota$ 处理这些在类型擦除上没有对应的步骤，其他步骤（例如
$-->_beta$）则在类型擦除上得以重现。$iota$-归约必须是终止的（见 §4.4.5 关于 System #sf[F] 双模拟的陈述）。

#exercise(id: "iota", name: "简短但困难")[
  在存在 $iota$-步骤的情况下，你会如何写出前面两个引理？如果 $iota$-归约不终止，会发生什么？
]

具有_类型擦除语义_是语言的一个重要性质：它简化了语言的元理论研究，因为语义不依赖于类型。这也意味着在运行时可以忽略类型。

要注意，隐式类型的语言并不一定具有类型擦除语义。例如在 #sf[Haskell] 中，尽管类型是推断出来的，类型仍通过类型类实例的选择决定运算的含义。#sf[Haskell] 的 elaboration 将表层程序翻译到一种带类型的内部语言中。类型类在翻译过程中被消去，该内部语言本身具有类型擦除语义。

== 类型可靠性

人们常用 Milner 的一句话概括类型可靠性：“良类型的表达式不会出错”（“Well-typed expressions do not go wrong”）。它的形式化陈述是什么？按定义，若一个闭项 $M$ 在空环境中具有某个类型 $tau$，则称它是_良类型的_。按定义，一个闭的、不可归约的项要么是值，要么是_卡住的_。一个闭项必定要么_收敛_到一个值，要么_发散_，要么通过归约到一个卡住的项而_出错_。于是 Milner 的口号有了形式意义：

#theorem(name: "类型可靠性")[良类型的表达式不会出错。]

类型可靠性的证明由_主体归约_（定理 2）和_进展性_（定理 3）组合而成。#footnote[译注　原文此处误作“引理 2”“引理 3”。]这一语法证明方法源自 Wright 和
Felleisen (1994)。

#theorem(name: "主体归约")[
  归约保持类型：若 $M_1 --> M_2$，则对任何使 $emptyset tack M_1 : tau$ 成立的类型 $tau$，也有
  $emptyset tack M_2 : tau$。
]

#theorem(name: "进展性")[
  良类型的闭项要么可归约，要么是值：若 $emptyset tack M : tau$，则存在 $M'$ 使得 $M --> M'$，或者 $M$
  是一个值。
]

由进展性可知，_卡住的闭项不可能是良类型的_。#footnote[译注　原文作“no stuck term is well-typed”，未出现“闭”字；按前文“卡住”只针对闭项的定义，此处译作“卡住的闭项”。]我们有时使用进展性的一个等价表述：_一个闭的、良类型的不可归约项是值，即_若 $emptyset tack M : tau$ 且 $M arrow.r.not$，则 $M$ 是一个值。

=== 主体归约的证明

主体归约通过对假设 $M_1 --> M_2$ 进行_归纳_来证明。因此，每条归约规则对应一种情形。在纯的简单类型
$lambda$-演算中，只有两条这样的规则：$beta$-归约和求值上下文下的归约。

==== $beta$-归约保持类型。

在主体归约证明的 $beta$-归约情形中，假设为
$
  (lambda x : tau. M) space V --> [x |-> V] M quad bold((1)) #h(4em)
  emptyset tack (lambda x : tau. M) space V : tau_0 quad bold((2))
$
目标是 $emptyset tack [x |-> V] M : tau_0$ *(3)*。

为了继续推进，我们_分解_假设 (2)：根据反演（引理 1），(2) 的推导必定具有如下形式：
#rules(
  rule(name: "App",
    rule(name: "Abs", $x : tau tack M : tau_0 #h(0.3em) bold((4))$,
      $emptyset tack (lambda x : tau. M) : tau -> tau_0$),
    $emptyset tack V : tau #h(0.3em) bold((5))$,
    $emptyset tack (lambda x : tau. M) space V : tau_0 #h(0.3em) (2)$),
)
我们预期结论 (3) 可由 (4) 和 (5) 得出。事实上，借助下面的引理即可得出结论：

#lemma(name: "值代换")[
  若 $x : tau tack M : tau_0$ 且 $emptyset tack V : tau$，则 $emptyset tack [x |-> V] M : tau_0$。
]

通俗地说：用一个类型相容的实际参数替换形式参数，类型保持不变。不出所料，这个引理必须适当推广，才能通过对 $M$ 的类型推导进行_结构归纳_来证明：

#lemma(name: "值代换，加强形式")[
  若 $x : tau, Gamma tack M : tau_0$ 且 $emptyset tack V : tau$，则 $Gamma tack [x |-> V] M : tau_0$。
]

只要我们有一个用于变量情形的_弱化_引理（陈述如下），证明就是直接的。（在抽象的情形中，参数的变量可以——并且必须——选得与变量 $x$ 不同。）这就完成了类型保持证明中 $beta$-归约的情形。

#exercise[写出值代换证明的全部细节。]

我们在 $beta$-归约的类型保持证明中用到的弱化引理是：

#lemma(name: "弱化")[若 $emptyset tack V : tau_1$，则 $Gamma tack V : tau_1$。]

我们实际上可以证明一个每次只添加一个绑定的简化版本，一般情形作为推论随之得出。不过，这个引理也必须加强。

#remark[
  本课程关心的性质常常需要加强。这些性质针对显式类型的项（或等价地，类型推导），通过_结构归纳_——_即_
  对项（或其推导）的_结构_进行_归纳_和情形分析——来证明；而子项的良类型性可能要用到比外围项更大的类型上下文。因此，对项 $M$ 陈述的性质必须不仅在 $M$ 被定型的某个特定上下文中成立，而且在该上下文的所有扩展中都成立。
]

#lemma(name: "弱化，加强形式")[
  若 $Gamma tack M : tau$ 且 $y in.not dom(Gamma)$，则 $Gamma, y : tau' tack M : tau$。
]

#proof[
  对 $M$ 作结构归纳，并应用反演引理：

  _情形 $M$ 为 $x$_：此时 $x$ 必定在 $Gamma$ 中绑定到 $tau$。因此它在 $Gamma, y : tau'$ 中也绑定到 $tau$。由规则 #rule-name("Var") 得出结论。

  _情形 $M$ 为 $lambda x : tau_2. M_1$_：_不失一般性_，我们可以选择 $x in.not dom(Gamma)$ 且 $x != y$。我们有 $Gamma, x : tau_2 tack M_1 : tau_1$，其中 $tau_2 -> tau_1$ 等于 $tau$。由归纳假设，有
  $Gamma, x : tau_2, y : tau' tack M_1 : tau_1$。借助一个_置换_引理，有
  $Gamma, y : tau', x : tau_2 tack M_1 : tau_1$，再由规则 #rule-name("Abs") 得出结论。

  _情形 $M$ 为 $M_1 space M_2$_：容易。
]

#exercise(id: "weak-app")[写出弱化引理中应用情形的细节。]

#exercise(id: "weak-unstrengthened")[
  尝试证明未加强的版本，看看会在哪里卡住。
]

#lemma(name: "置换引理")[
  若 $Gamma tack M : tau$ 且 $Gamma'$ 是 $Gamma$ 的一个置换，则 $Gamma' tack M : tau$。
]

这个结果是显然的：$Gamma$ 的置换不改变它作为有限函数的解释，而到目前为止类型规则所依赖的也只有这一点（当我们用类型变量声明扩展 $Gamma$ 时，情况就不再如此了）。形式上，证明是对 $M$ 进行归纳。

==== 求值上下文下的归约保持类型。

第一个假设是 $M --> M'$ *(1)*，由归纳假设，这一归约保持类型 *(2)*。第二个假设是
$emptyset tack E[M] : tau$ *(3)*，其中 $E$ 是一个_求值上下文_。目标是 $emptyset tack E[M'] : tau$ *(4)*。

注意类型检查是_组合式的_：只有洞中子表达式的类型才重要，而不是其确切形式，如下面的组合性引理所述。上下文情形直接由组合性得出，这就完成了主体归约的证明。

#lemma(name: "组合性")[
  若 $emptyset tack E[M] : tau$，则存在 $tau'$ 使得：
  - $emptyset tack M : tau'$，并且
  - 对每个满足 $emptyset tack M' : tau'$ 的项 $M'$，有 $emptyset tack E[M'] : tau$。
]

证明是对 $E$ 进行情形分析；每种情形都是直接的。

#remark[
  非形式地说，$tau'$ 是上下文 $E$（其本身类型为 $tau$）中洞的类型；我们可以写出伪判断
  $emptyset tack E[tau'] : tau$。（当然，这个判断也可以用形式的类型规则来定义。）
]

=== 进展性的证明 <gloss-typing>

进展性（定理 3）是说（闭的）良类型项要么可归约，要么是值。它通过对项 $M$ 进行_结构归纳_来证明。因此，项语法中的每个构造对应一种情形。

在纯 $lambda$-演算中只有三种情形：变量；$lambda$-抽象；应用。变量的情形是空的，因为变量在空环境中永远不是良类型的。$lambda$-抽象的情形是直接的，因为 $lambda$-抽象是一个值。在仅剩的应用情形中，我们证明 $M$
总是可归约的。

设 $emptyset tack M : tau_1$ 且 $M$ 是一个应用 $M_1 space M_2$。由类型规则的反演，存在类型 $tau_2$#footnote[译注　原文作“there exist types $tau_1$ and $tau_2$”；$tau_1$ 已在前面给定，此处只保留 $tau_2$。]使得 $emptyset tack M_1 : tau_2 -> tau_1$ 且 $emptyset tack M_2 : tau_2$。由归纳假设，$M_1$ 要么可归约，要么是一个值 $V_1$。如果 $M_1$ 可归约，那么 $M$ 也可归约，因为 $[thin] space M_2$ 是一个求值上下文，证毕。否则，由归纳假设，$M_2$ 要么可归约，要么是一个值 $V_2$。如果 $M_2$ 可归约，那么 $M$ 也可归约，因为 $V_1 space [thin]$ 是一个求值上下文，证毕。否则，由于 $V_1$ 是类型为 $tau_2 -> tau_1$#footnote[译注　原文此处作 $tau_1 -> tau_2$，与前文 $M_1 : tau_2 -> tau_1$ 不一致，据上下文改正。]的值，根据值分类（下面的引理 10），它必定是一个 $lambda$-抽象，因此 $V_1 space V_2$ 是一个 $beta$-可约式，从而可归约。

有趣的是，这个证明是构造性的：它对应于一个在良类型项中寻找当前活跃可约式的算法。

在最后一种情形中，我们用到了下面的性质：

#lemma(name: "值的分类")[
  设 $emptyset tack V : tau$。则
  - 若 $tau$ 是箭头类型，则 $V$ 是一个 $lambda$-抽象；
  - $dots$
]

#proof[
  对 $V$ 进行情形分析：
  - 若 $V$ 是 $lambda$-抽象，则 $tau$ 必定是箭头类型；
  - $dots$

  由于不同种类的值所获得的类型具有不同的头部构造子，这一分类是单射的，因而可以求逆，求逆的结果恰好就是引理的结论。
]

在纯 $lambda$-演算中，分类是平凡的，因为_每个值都是 $lambda$-抽象_。即使没有良类型性假设，进展性也成立，_即_在无类型 $lambda$-演算中也成立，因为_闭项不会卡住！_#footnote[译注　原文作“no term is ever stuck!”（没有项会卡住！），未限定为闭项；此处加上“闭”字，因为含自由变量的项（如 $x space M$）是不可归约的非值。]

然而，随着程序设计语言及其类型系统用新特性加以扩展，类型可靠性就不再平凡了。大多数类型可靠性证明都不深但篇幅庞大。作者们常常想跳过“容易”的情形，但其中可能暗藏陷阱！

这就需要机械化证明：既确保覆盖所有情形，又能自动处理平凡的情形。

#[*警告！*] 有时，两个特性的_组合_是_不可靠的_，尽管每个特性单独来看都是可靠的。这是个麻烦，因为研究者喜欢孤立地研究每个特性，未必能预见到组合起来会出什么问题。本课程将用 ML 中引用与多态的交互来说明这一点。

事实上，有一些这样的组合已经被实现、部署和使用了一段时间之后，才被发现是不可靠的！例如，SML/NJ 中的
call/cc + 多态（Harper and Lillibridge, 1991），以及 Cyclone 中带存在量化的可变记录（Grossman, 2006）就是如此。

#[*可靠性与完备性*] 由于 $lambda$-演算是一个图灵完备的程序设计语言，一个程序是否会出错是一个_不可判定的_
性质。（这里假定确实可能出错，_即_该演算不是纯 $lambda$-演算，因为如上所述，在 $lambda$-演算中即使对无类型程序进展性也成立。）因此，_任何可靠且可判定的类型系统都必定是不完备的_，也就是说，它必定会拒绝某些有效的程序。

类型系统可以通过编码相互_比较_，因此有时可以证明一个类型系统比另一个更有表达力。然而，一个类型系统是否“在实践中足够有表达力”，只能通过_经验_手段来评估。要判断一个类型系统在实践中是否足够有表达力，可能需要大量的直觉和经验。

#exercise(id: "typings")[
  主体归约常常被表述为“#text(style: "normal")[归约保持 typing]”。项 $M$ 的一个 typing 是使
  $Gamma tack M : tau$ 成立的一对 $(Gamma, tau)$。利用 typing 定义项之间的关系 $subset.eq.sq$，使得
  $M subset.eq.sq M'$ 表示 $M$ 的每个 typing 也都是 $M'$ 的 typing。用关系 $subset.eq.sq$ 重新陈述主体归约并证明它。#footnote[译注　原文作“Define a relation $subset.eq.sq$ on typings such that $M subset.eq.sq M'$ means …”，字面上把关系定义在 typing 上，随后却用它来比较项 $M$ 和 $M'$。此处按其实际用法译出。]
]

== 简单扩展

在本节中，我们为演算引入一些简单的扩展，主要是添加新的常量和新的原语。这些扩展彼此非常相似，我们将看到在 System #sf[F] 中如何统一地处理它们。

=== 单位类型

这是最简单的扩展之一。我们只引入一个新类型 $sans("unit")$ 以及该类型的一个常量值 $()$。
$ tau ::= dots | sans("unit") #h(3em) V ::= dots | () #h(3em) M ::= dots | () $
归约规则不变，因为 $()$ 已经是一个值。引入如下类型规则：
#rules(rule(name: "Unit", [], $Gamma tack () : sans("unit")$))

#exercise(id: "unit")[验证类型可靠性得以保持。]

注意，值的分类引理不再是退化的了。

=== 布尔类型

$
  V ::= dots | sans("true") | sans("false") #h(3em)
  M ::= dots | sans("true") | sans("false") | sans("if") M sans("then") M sans("else") M
$
我们只增加一个求值上下文，因为只有条件部分需要被归约：
$ E ::= dots | sans("if") [thin] sans("then") M sans("else") M $
特别地，$sans("if") V sans("then") E sans("else") M$ 或 $sans("if") V sans("then") M sans("else") E$ 都不是求值上下文，因为只有在条件的值确定之后，才对选中的分支求值。#footnote[译注　原文把两个上下文都写作 $sans("if") V sans("then") E sans("else") M$，并称两个分支为“$M$ 和 $N$”，此处据上下文改正。]取而代之的是，一旦条件是一个值，就可以通过两条新归约规则之一，把条件式归约为相应的分支并丢弃另一个分支：
$
  sans("if") sans("true") sans("then") M_1 sans("else") M_2 --> M_1 #h(4em)
  sans("if") sans("false") sans("then") M_1 sans("else") M_2 --> M_2
$
我们还引入一个新类型 $sans("bool")$ 来对布尔值进行分类。
$ tau ::= dots | sans("bool") $
新的类型规则为：
#rules(
  rule(name: "True", [], $Gamma tack sans("true") : sans("bool")$),
  rule(name: "False", [], $Gamma tack sans("false") : sans("bool")$),
  rule(name: "IfThenElse", $Gamma tack M_0 : sans("bool")$, $Gamma tack M_1 : tau$,
    $Gamma tack M_2 : tau$, $Gamma tack sans("if") M_0 sans("then") M_1 sans("else") M_2 : tau$),
)

#exercise(id: "bool-classif")[
  给出值的分类引理的新情形（无需证明）。验证进展性得以保持。
]

#exercise(id: "arith")[
  说明如何为 $lambda$-演算加入整数、加法和乘法。（我们不要求重新检查元理论，只要求像上面对布尔类型那样，给出对语法以及静态和动态语义的修改。）
]

=== 序对

为了用序对扩展简单类型 $lambda$-演算，我们按如下方式扩展值、表达式和求值上下文：
$
  i & ::= 1 | 2 & #h(4em) V & ::= dots | (V, V) \
  M & ::= dots | (M, M) | sans("proj")_i M & E & ::= dots | ([thin], M) | (V, [thin]) | sans("proj")_i [thin]
$
注意序对的分量是从左到右求值的。在现阶段，由于语言是纯的，这一点可以不作规定。然而，当我们之后用副作用扩展语言时就必须确定下来——即使用户应当避免在求值序对分量时产生副作用。选择从左到右有些任意——但比相反的顺序更直观！

我们引入一条新的归约规则（如果把 $i$ 内联，实际上是两条规则）：
$ sans("proj")_i (V_1, V_2) --> V_i $
引入积类型来对序对进行分类，并附带两条新的类型规则：
#rules(
  $tau ::= dots | tau times tau$,
  rule(name: "Pair", $Gamma tack M_1 : tau_1$, $Gamma tack M_2 : tau_2$,
    $Gamma tack (M_1, M_2) : tau_1 times tau_2$),
  rule(name: "Proj", $Gamma tack M : tau_1 times tau_2$, $Gamma tack sans("proj")_i M : tau_i$),
)

#exercise(id: "pairs-sr")[验证添加序对时主体归约得以保持。]

#exercise(id: "pairs-rl")[
  修改语义，使序对从右到左求值。这样是可靠的吗？它仍是传值调用吗？
]

=== 和类型

扩展值、表达式和求值上下文：
$
  M ::= dots | sans("inj")_i M | sans("case") M sans("of") V diamond.small V #h(3em)
  V & ::= dots | sans("inj")_i V \
  E & ::= dots | sans("inj")_i [thin] | sans("case") [thin] sans("of") V diamond.small V
$
引入一条新的归约规则：
$ sans("case") sans("inj")_i V sans("of") V_1 diamond.small V_2 --> V_i space V $
添加和类型来对和进行分类：
$ tau ::= dots | tau + tau $
引入两条新的类型规则：
#rules(
  rule(name: "Inj", $Gamma tack M : tau_i$, $Gamma tack sans("inj")_i M : tau_1 + tau_2$),
  rule(name: "Case", $Gamma tack M : tau_1 + tau_2$, $Gamma tack V_1 : tau_1 -> tau$,
    $Gamma tack V_2 : tau_2 -> tau$,
    $Gamma tack sans("case") M sans("of") V_1 diamond.small V_2 : tau$),
)

#[*注意*] 简单类型 $lambda$-演算的一个性质丧失了：表达式不再有唯一的类型，_即_表达式的类型不再总是由表达式本身决定。不过，可以通过在注入中使用类型标注来恢复类型的唯一性：
$ V ::= dots | sans("inj")_i V sans("as") tau $
并相应地修改类型规则和归约规则。尽管后一种变体更冗长（因此在实践中不被采用），但它更易于处理，因而通常是元理论研究所选用的变体。

#exercise[描述用 option 类型进行的扩展。]

=== 扩展的模块性

前面三个扩展非常相似。#footnote[译注　原文此处写作“前面三个扩展”，下文亦只列举单位、序对与和类型，漏算了 §3.5.2 的布尔类型。]每一个都引入了：
- 一个新的类型构造子，用于对新形状的值进行分类；
- 新的表达式，用于_构造_和_析构_新形状的值；
- 针对新形式表达式的新类型规则；
- 新的归约规则，规定新形状的值如何被析构；
- 新的求值上下文，但仅用于在新构造子之下传播归约。

于是，在每种情形中，
- 主体归约得以保持，因为新可约式的类型被新的归约规则所保持；
- 进展性得以保持，因为类型系统保证新的析构子只会作用于至少有一条新归约规则适用的值。

此外，这些扩展是相互独立的：它们可以单独添加到 $lambda$-演算中，也可以混合在一起。事实上，除了值的分类引理之外，我们从未对其他扩展（“$dots$”）做过任何假设；而分类引理非形式地要求_其他形状的值具有其他形状的类型_。在我们给出的扩展中显然如此：单位值具有单位类型，序对具有积类型，经注入构造的值具有和类型。

事实上，所有这些扩展都可以被表述为 $lambda$-演算用常量进行的一个更一般扩展的若干实例；在关于常量的类型规则与归约规则之间满足合理假设的前提下，可以统一地为这一扩展建立类型可靠性。这正是我们将在下一章（§4）中采用的方法。

=== 递归函数

简单类型 $lambda$-演算中的程序总是终止的。特别地，无类型 $lambda$-演算中的不动点组合子在这里没有类型。#footnote[译注　原文作“fix points of the $lambda$-calculus cannot be typed”，此处按其所指（第 2 章的不动点组合子 $Y$、$Z$）解释性译出。]为了恢复递归，我们可以按如下方式引入递归函数。用一个不动点构造扩展值和表达式：
$ V ::= dots | mu f : tau. lambda x. M #h(4em) M ::= dots | mu f : tau. lambda x. M $
引入一条新的归约规则来展开递归调用：
$ (mu f : tau. lambda x. M) space V --> [f |-> mu f : tau. lambda x. M][x |-> V] M $
类型_不_被扩展，因为我们已经有函数类型，_即_类型不会区分函数和递归函数。引入一条新的类型规则：
#rules(rule(name: "FixAbs", $Gamma, f : tau_1 -> tau_2 tack lambda x : tau_1. M : tau_1 -> tau_2$,
  $Gamma tack mu f : tau_1 -> tau_2. lambda x. M : tau_1 -> tau_2$))
在前提中，类型 $tau_1 -> tau_2$ 既作为假设又作为目标。这是递归定义的典型特征。

注意我们在语法上把递归定义限制为函数。我们也可以允许递归值的定义。然而，定义语法上不是值的递归表达式更为困难，因为它们的语义可能没有定义，而且高效地编译它们也成问题——目前还没有找到好的解决方案。

=== 一个导出构造：let 绑定

let 绑定构造“$sans("let") x : tau = M_1 sans("in") M_2$”可以看作 $beta$-可约式“$(lambda x : tau. M_2) space M_1$”
的语法糖。后者_只能_用如下形状的推导来定型：
#rules(rule(name: "App",
  rule(name: "Abs", $Gamma, x : tau_1 tack M_2 : tau_2$,
    $Gamma tack lambda x : tau_1. M_2 : tau_1 -> tau_2$),
  $Gamma tack M_1 : tau_1$,
  $Gamma tack (lambda x : tau_1. M_2) space M_1 : tau_2$))
这意味着下面的_导出规则_对 let 绑定是可靠且_完备的_（导出规则是对推导树某一前缀的缩写）：
#rules(rule(name: "LetMono", $Gamma tack M_1 : tau_1$, $Gamma, x : tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let") x : tau_1 = M_1 sans("in") M_2 : tau_2$))
在导出形式 $sans("let") x : tau_1 = M_1 sans("in") M_2$ 中，$M_1$ 的类型必须显式给出，尽管根据类型的唯一性，它完全由表达式 $M_1$ 决定，因而是冗余的。如果我们用原始形式 $sans("let") x = M_1 sans("in") M_2$
取代导出形式，就可以使用如下原始类型规则。
#rules(rule(name: "LetMono", $Gamma tack M_1 : tau_1$, $Gamma, x : tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let") x = M_1 sans("in") M_2 : tau_2$))

#remark[
  原始形式并不一定是更好的设计选择。导出形式更为经济，因为它们不扩展核心语言，只要可能就应当使用。在显式类型的语言中，尽量减少语言构造的数目，至少与避免额外的类型标注同样重要。此外，去除冗余的类型标注是类型重建的问题，在语言的显式类型版本中我们不必为此太费心。
]

#[*顺序组合*] 顺序组合“$M_1; M_2$”是 let 绑定的一个导出构造；它可以看作额外的语法糖，展开为
$sans("let") x : sans("unit") = M_1 sans("in") M_2$，其中 $x fresh M_2$。

#exercise[从这一语法糖中恢复顺序组合的类型规则。]

#[*一个导出构造：let rec*] 构造“$sans("let rec") (f : tau) space x = M_1 sans("in") M_2$”也可以看作“$sans("let") f = mu f : tau. lambda x. M_1 sans("in") M_2$”的语法糖。后者_只能_用如下形式的推导来定型：
#rules(rule(name: "LetMono",
  rule(name: "FixAbs", $Gamma, f : tau -> tau_1; x : tau tack M_1 : tau_1$,
    $Gamma tack mu f : tau -> tau_1. lambda x. M_1 : tau -> tau_1$),
  $Gamma, f : tau -> tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let") f = mu f : tau -> tau_1. lambda x. M_1 sans("in") M_2 : tau_2$))
（译注　推导中省略了对 $lambda x : tau. M_1$ 应用规则 #rule-name("Abs") 的一步。原文结论中的 $mu f : tau -> tau_2$ 已按前提改正。）这意味着下面的_导出规则_是可靠_且_完备的：
#rules(rule(name: "LetRecMono", $Gamma, f : tau -> tau_1; x : tau tack M_1 : tau_1$,
  $Gamma, f : tau -> tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let rec") (f : tau -> tau_1) space x = M_1 sans("in") M_2 : tau_2$))

== 异常

异常是一种改变正常求值顺序的机制（通常但不一定是在发生了某种异常情况时）。

一旦抛出异常，求值就不再照常进行：异常绕过正常的求值规则，沿着求值上下文向上传播，直到遇到某个处理器，求值在那里以收到的异常值继续进行；如果找不到处理器，异常就到达顶层，求值的结果是该异常而不是一个值。

由于异常可能打断求值流程，它们不能仅仅被描述为新的常量和原语。

=== 语义

我们为语言添加一个抛出异常的构造形式和一个捕获异常的析构形式，并相应地扩展求值上下文：
$
  M ::= dots | sans("raise") M | sans("try") M sans("with") M #h(4em)
  E ::= dots | sans("raise") [thin] | sans("try") [thin] sans("with") M
$
然而，我们并不把 $sans("raise") V$ 当作值，因为它会中止正常的求值顺序。我们转而引入三条归约规则来传播和处理异常：
#rules(
  rule(name: "Raise", $F[sans("raise") V] --> sans("raise") V$),
  rule(name: "Handle-Val", $sans("try") V sans("with") M --> V$),
  rule(name: "Handle-Raise", $sans("try") sans("raise") V sans("with") M --> M space V$),
)
规则 #rule-name("Raise") 把一个异常在求值上下文中向上传播一层，但不穿过处理器。这就是为什么该规则使用求值上下文 $F$：它代表除 $sans("try") [thin] sans("with") M$ 之外的任何求值上下文 $E$。

异常的处理则由两条专门的规则负责：规则 #rule-name("Handle-Raise") 把异常值传给它的处理器；规则
#rule-name("Handle-Val") 去掉包围一个值的处理器。

#[*例*] 设 $K$ 为 $lambda x. lambda y. y$ 且 $M --> V$。我们有如下归约：
$
  & sans("try") K space (sans("raise") M) sans("with") lambda x. x && #h(2.5em) "由" #rule-name("Context") \
  --> & sans("try") K space (sans("raise") V) sans("with") lambda x. x && #h(2.5em) "由" #rule-name("Raise") \
  --> & sans("try") sans("raise") V sans("with") lambda x. x && #h(2.5em) "由" #rule-name("Handle-Raise") \
  --> & (lambda x. x) space V && #h(2.5em) "由" beta \
  --> & V
$
特别地，我们没有下面的归约序列，因为 $sans("raise") V$ _不是_值，因此 $K space (sans("raise") V)$ 不会归约到 $lambda y. y$：
$
  sans("try") K space (sans("raise") V) sans("with") lambda x. x arrow.r.not
  sans("try") lambda y. y sans("with") lambda x. x --> lambda y. y
$

=== 类型规则

我们假定给定一个用于异常值的固定类型 $sans("exn")$。新的类型规则为：
#rules(
  rule(name: "Raise", $Gamma tack M : sans("exn")$, $Gamma tack sans("raise") M : tau$),
  rule(name: "Try", $Gamma tack M_1 : tau$, $Gamma tack M_2 : sans("exn") -> tau$,
    $Gamma tack sans("try") M_1 sans("with") M_2 : tau$),
)
这里有一些微妙之处：$sans("raise")$ 把一个类型为 $sans("exn")$ 的表达式变成一个异常。与此一致，处理器的类型为 $sans("exn") -> tau$，因为它把被抛出的 $sans("exn")$ 类型的值作为参数接收。表达式 $sans("raise") M$ 可以具有任何类型，因为当前计算被中止了。在 $sans("try") M_1 sans("with") M_2$ 中，$M_2$ 必须返回与 $M_1$ 同类型的值，因为求值将根据 $M_1$ 的求值是抛出异常还是返回值，选择是调用处理器还是直接返回该值。

#[*异常的类型*] 我们可以为 $sans("exn")$ 选择什么？其实任何类型都可以。选择 $sans("unit")$，异常就不携带任何信息。选择 $sans("int")$，异常就携带一个整数，可用于_例如_报告错误码。选择 $sans("string")$，异常就携带一个字符串，可用于报告错误信息。更好的是，异常可以是一个和类型，以便在抛出异常时选择其中任意一种。

这正是 ML 采用的方法。然而，由于异常的集合事先并不知道，ML 为异常声明了一个新类型 $sans("exn")$，并允许以后按需向这个和类型添加新的情形。这称为可扩展数据类型。（#sf[OCaml] 4.02 版以前，异常类型是唯一的可扩展数据类型。从 4.02 版起，用户也可以定义自己的可扩展数据类型。）

作为代价，由于以后还可以添加新的异常构造子，异常处理器只有带上一个捕获其余所有异常的分支，才能保证模式匹配穷尽所有情形。注意，尽管可以添加新的构造子，但异常的类型在整个程序中是固定的，即 $sans("exn")$。这对类型可靠性至关重要：由于这一类型并不随异常一起传递，异常的抛出与处理必须在全局上就异常值的类型 $sans("exn")$ 达成一致。

注意，异常构造子必须具有闭类型，因为类型 $sans("exn")$ 没有参数。

#[*类型可靠性*] 既然异常可能未被捕获，我们如何陈述类型可靠性？办法是说这是进展性唯一的“例外”：

#theorem(name: "进展性")[
  良类型的不可归约闭项要么是值，要么是未被捕获的异常。#footnote[译注　原文作“A well-typed, irreducible term”，未出现“闭”字；按前提 $emptyset tack M : tau$ 补出。]若 $emptyset tack M : tau$ 且 $M arrow.r.not$，则对某个值 $v$，$M$ 要么是 $v$，要么是 $sans("raise") v$。
]

#exercise(id: "exn-term")[
  在存在异常的情况下，所有良类型的闭程序是否仍然终止？
]

=== 变体 <gloss-latent-effect>

#[*结构化异常*] 我们假定所有异常值共享一个异常类型，这个类型本身可以是和类型。#footnote[译注　原文作“We have assumed that there is a unique exception, which could itself be a sum type”（我们假定只有唯一一个异常），此处按其所指（唯一的异常类型 $sans("exn")$）译出。]这就模拟了多个异常，其中每个异常由一个标签标识，并可携带不同类型的值。然而，把多个异常作为原语，就等于在异常机制内部重新定义和类型；这只会带来更多复杂性而没有实际收益。

#[*关于未捕获的异常*] 异常在程序中的用法可能差别很大：有些异常用于致命错误并中止程序，另一些则可能在正常计算中使用，_例如_用于从深层递归调用中快速返回。然而，未捕获的异常往往是编程错误——即使是用来中止整个程序的异常，通常也必须被捕获，以便在退出前报告错误或进行清理。未捕获的异常不被视为应由类型系统检测的静态错误，这可能令人惊讶。

遗憾的是，检测未捕获的异常需要更有表达力的类型系统，而现有的解决方案往往很复杂，收益却有限。这解释了为什么它们在实践中不常被使用。

难点在于处理函数。函数可能在调用时抛出或捕获异常，这种到调用时才发生的效应称为 _latent effect_。要精确分析异常，就必须在函数类型中记录这些效应，这具有很强的侵入性，而且会让类型变得晦涩难懂。

Java 语言会检查未捕获的异常，但这些异常必须事先声明。关于 ML 中未捕获异常的分析，参见 Leroy 和 Pessaux (2000)。

#[*一个小变体*] 异常一旦被抛出，就由规则 #rule-name("Raise") 一步一步地传播，直到到达处理器或顶层。也可以用一条规则让处理器直接捕获嵌套在项深处的异常，省去逐层传播的步骤。只需把三条归约规则替换为：
#rules(
  rule(name: "Handle-Val'", $sans("try") V sans("with") M --> V$),
  rule(name: "Handle-Raise'", $sans("try") macron(F)[sans("raise") V] sans("with") M --> M space V$),
)
其中 $macron(F)$ 是 $F$-上下文的序列，_即_一个深度任意、从洞到根的路径上没有异常处理器的求值上下文。在这种情况下，未捕获的异常具有形式 $macron(F)[sans("raise") V]$。这种语义也许更直观——但二者是等价的。

#[*带绑定的异常*] Benton 和 Kennedy (2001) 主张把 let 绑定与异常处理合并为一个统一的形式
$sans("let") x = M_1 sans("with") M_2 sans("in") M_3$。首先对表达式 $M_1$ 求值，如果它返回一个值，就把该值代换进 $M_3$ 中的 $x$，就像对 $sans("let") x = M_1 sans("in") M_3$ 求值一样；否则，_即_如果它抛出异常
$sans("raise") V$，该异常就由 $M_2$ 处理，就像对 $sans("try") M_1 sans("with") M_2$ 求值一样。

这一组合形式刻画了编程中一种没有优雅替代写法的常见模式：#footnote[译注　在本例和下文对应的 OCaml 示例中，原文的函数头末尾均写作 `->`，递归调用的函数名均写作 `read_config`。此处按函数定义的语法和所定义的函数名改正。]
```ocaml
let rec read_config_in_path filename (dir :: dirs) =
  let fd = open_in (Filename.concat dir filename)
  with Sys_error _ -> read_config_in_path filename dirs in
  read_config_from_fd fd
```
正如 Benton 和 Kennedy (2001) 所论证的，这一形式也更适合程序变换。

分开的 let 绑定和异常处理构造显然是新组合构造的特例。反过来，用 $sans("let")$ 和 $sans("try")$ 来编码新构造
$sans("let") x = M_1 sans("with") M_2 sans("in") M_3$ 却并不容易。特别地，它并不等价于：$sans("try") (sans("let") x = M_1 sans("in") M_3) sans("with") M_2$！在这个表达式中，$M_3$ 可能抛出一个随后被 $M_2$ 处理的异常，而这并不是我们想要的。

有几种把组合形式编码为简单异常的方式，但没有一种可读性好，而且都会带来一定的低效。例如，可以用一个和数据类型来指示 $M_1$ 是否抛出了异常：
$
  sans("case") (sans("try") sans("Val") space M_1 sans("with") lambda y. sans("Exc") space y)
  sans("of") (sans("Val"): lambda x. M_3 diamond.small sans("Exc"): M_2)
$
或者，也可以在处理异常时冻结后续计算 $M_3$：
$ (sans("try") sans("let") x = M_1 sans("in") lambda(). M_3 sans("with") lambda y. lambda(). M_2 space y) space () $
这两种编码分别要为和类型的值、为封装后续计算的闭包额外分配内存。把组合形式作为基本构造就能省去这些分配。

#exercise(id: "letwith")[
  形式地描述构造 $sans("let") x = M_1 sans("with") M_2 sans("in") M_3$ 的动态语义。
]

#sf[OCaml] 4.02 版中加入了一个类似的构造，允许把异常与模式匹配结合起来。前面的例子现在可以写成：
```ocaml
let rec read_config_in_path filename (dir :: dirs) =
  match open_in (Filename.concat dir filename) with
  | fd -> read_config_from_fd fd
  | exception Sys_error _ -> read_config_in_path filename dirs
```

#exercise(id: "finalize", name: "try finalize")[
  终结器是无论正常求值还是异常求值都应执行的代码。写一个函数 _finalize_，它接受四个参数 $f$、$x$、$g$ 和
  $y$，计算应用 $f space x$，并以 $g space y$ 作为终结代码：_即_无论 $f$ 对 $x$ 的应用是正常结束还是抛出异常，都要在返回其结果之前调用 $g space y$。（可以先不用与异常结合的绑定构造来写，再改用这一构造。）#footnote[译注　原文此句末尾多出残缺的“this construct.)”，此处略去。]
]

== 引用

在 ML 的术语中，_引用单元_（也称_引用_）是一块动态分配的内存，它保存一个值，其内容可以随时间改变。可以分配并初始化引用（$sans("ref")$），也可以写入（$:=$）和读取（$!$）其中的值。表达式和求值上下文扩展如下：
$
  M ::= dots | sans("ref") M | M := M | ! M #h(3em)
  E ::= dots | sans("ref") [thin] | [thin] := M | V := [thin] | ! [thin]
$
_引用分配表达式不是值。_否则，通过 $beta$-归约，程序：
$ (lambda x : tau. (x := 1; ! x)) space (sans("ref") 3) $
直观上应当得到 1，却会归约为：
$ (sans("ref") 3) := 1; ! (sans("ref") 3) $
而这直观上得到 3。如何解决这个问题？表达式 $(sans("ref") 3)$ 应当先归约为一个值：一个新单元的_地址_。也就是说，重要的不只是单元的_内容_，还有它的地址，因为通过地址的一个副本进行的写入，应当影响之后通过另一个副本进行的读取。#footnote[译注　原文误作“should not affect”（不应当影响）。结合上文 $(lambda x : tau. (x := 1; ! x)) space (sans("ref") 3)$ 应得 1 的例子，通过同一地址的一个副本进行的写入应当影响之后通过另一个副本进行的读取，此处改正。]

=== 语言定义

形式上，我们为简单类型 $lambda$-演算扩展_内存位置_：
$ M ::= dots | ell #h(4em) V ::= dots | ell $
（译注　原文值的文法误作 $V ::= f dots | ell$，多出一个 $f$。）内存位置只是一个原子（也就是一个名字）。位置 $ell$ 上的值通过_内存_（或_存储_）间接获得。内存 $mu$ 是从位置到闭值的有限映射。_格局_是一对 $M slash mu$，由一个项和一个存储组成。操作语义（下面给出）对格局而不是表达式进行归约。

语义维持一个_无悬空指针_不变式：出现在 $M$ 中或 $mu$ 的像中的位置都属于 $mu$ 的定义域。初始时存储为空，而且按照约定，内存位置不能出现在源程序中，因此项中不含位置。所以不变式成立。

如果我们希望从非空存储开始归约，就必须检查初始格局满足_无悬空指针_不变式。由于语义现在对格局进行归约，所有现有的归约规则都要附加一个存储，它们并不改动该存储：
$
  (lambda x : tau. M) space V slash mu & --> [x |-> V] M slash mu \
  E[M] slash mu & --> E[M'] slash mu' quad "若" M slash mu --> M' slash mu'
$
新增三条归约规则：
$
  sans("ref") V slash mu & --> ell slash mu[ell |-> V] quad "若" ell in.not dom(mu) \
  ell := V slash mu & --> () slash mu[ell |-> V] \
  ! ell slash mu & --> mu(ell) slash mu
$
在后两条规则中，无悬空指针不变式保证了 $ell in dom(mu)$。

类型系统修改如下。扩展类型：
$ tau ::= dots | sans("ref") tau $
引入三条新的类型规则：
#rules(
  rule(name: "Ref", $Gamma tack M : tau$, $Gamma tack sans("ref") M : sans("ref") tau$),
  rule(name: "Set", $Gamma tack M_1 : sans("ref") tau$, $Gamma tack M_2 : tau$,
    $Gamma tack M_1 := M_2 : sans("unit")$),
  rule(name: "Get", $Gamma tack M : sans("ref") tau$, $Gamma tack ! M : tau$),
)
这就是我们需要的全部吗？上面的设置足以对_源项_进行类型检查，但不足以陈述或证明类型可靠性。事实上，我们还没有回答这些问题：内存位置 $ell$ 的类型是什么？格局 $M slash mu$ 何时是良类型的？当位置 $ell$ _指向某个类型为 $tau$ 的值时_，它具有类型 $sans("ref") tau$。

直观上，这可以用如下形式的类型规则来形式化：
#rules(rule($mu, emptyset tack mu(ell) : tau$, $mu, Gamma tack ell : sans("ref") tau$))
这样类型判断就具有形式 $mu, Gamma tack M : tau$。类型判断将不再是_归纳_定义的（否则每个循环结构都将是类型错误的），而需要_余归纳_。此外，如果值 $mu(ell)$ 碰巧具有两个不同的类型#footnote[例如在存在和类型的情况下（见 §3.5.4），当表达式不再有唯一类型时，就可能出现这种情况。] $tau_1$ 和 $tau_2$，那么 $ell$ 就同时具有类型 $sans("ref") tau_1$ 和 $sans("ref") tau_2$。于是可以按类型 $tau_1$ 写入，再按类型 $tau_2$ 读取：这条规则是_不可靠的！_

一种更简单且可靠的做法是，在内存位置首次被分配时就固定它的类型。为此我们使用_存储类型_ $Sigma$，它是从位置到类型的有限映射。于是，当 $Sigma(ell) = tau$ 时，位置 $ell$ 就具有类型 $sans("ref") tau$。#footnote[译注　原文作“a location $ell$ has type $sans("ref") tau$ ‘when the store typing $Sigma$ says so.’””（“当存储类型 $Sigma$ 这样规定时”），此处按下面的规则 #rule-name("Loc") 具体写出。]
#rules(rule(name: "Loc", $Sigma, Gamma tack ell : sans("ref") Sigma(ell)$))
类型判断现在具有形式 $Sigma, Gamma tack M : tau$。下面的规则保证，存储类型为每个已分配的位置指定的类型与其中的值相符。这里要求 $dom(Sigma) = dom(mu)$。#footnote[译注　原文的 #rule-name("Store") 规则未写出两个定义域必须相等的条件。若 $Sigma$ 可以为未分配的位置指定类型，新分配一个位置时便无法保证下文要求的 $Sigma subset.eq Sigma'$。]
#rules(
  rule(name: "Store", $forall ell in dom(mu), quad Sigma, emptyset tack mu(ell) : Sigma(ell)$,
    $tack mu : Sigma$),
  rule(name: "Config", $Sigma, emptyset tack M : tau$, $tack mu : Sigma$,
    $tack M slash mu : tau$),
)

说明：
- 这是一个_归纳_定义。存储类型 $Sigma$ 既作为假设（Loc）又作为目标（Store）。循环的存储不成问题。
- 存储类型只在“良类型格局”的定义以及位置的类型检查中使用。因此，对源程序进行类型检查并不需要它，因为此时存储为空，而空存储在空存储类型下总是良类型的。#footnote[译注　原文作“the empty-store configuration is always well-typed”（空存储的格局总是良类型的）。此处译文改为说空存储本身在空存储类型下良类型：对源程序而言，格局 $M slash emptyset$ 良类型当且仅当 $emptyset, emptyset tack M : tau$。]

=== 类型可靠性

在存在存储的情况下，类型可靠性的陈述略有修改，因为我们现在对格局进行归约：

#theorem(name: "主体归约")[
  归约保持类型：若 $M slash mu --> M' slash mu'$ 且 $tack M slash mu : tau$，则 $tack M' slash mu' : tau$。
]

#theorem(name: "进展性")[
  若 $M slash mu$ 是一个良类型的不可归约格局，则 $M$ 是一个值。
]

把 #rule-name("Config") 内联后，主体归约也可以重新陈述为：

#theorem(name: "主体归约，展开形式")[
  若 $M slash mu --> M' slash mu'$ 且 $Sigma, emptyset tack M : tau$ 且 $tack mu : Sigma$，则存在 $Sigma'$
  使得 $Sigma', emptyset tack M' : tau$ 且 $tack mu' : Sigma'$。
]

这一陈述是正确的，但_太弱了_——用归纳法证明它时，有一种情形会失败。我们来看上下文下的归约这一情形。假设为：
$
  M slash mu --> M' slash mu' quad "且" quad Sigma, emptyset tack E[M] : tau quad "且" quad
  tack mu : Sigma
$
假定组合性成立，存在 $tau'$ 使得：
$
  Sigma, emptyset tack M : tau' quad "且" quad forall M', quad
  (Sigma, emptyset tack M' : tau') => (Sigma, emptyset tack E[M'] : tau)
$
（译注　原文此处漏掉了量词，作“and $M'$,”。）然后，由归纳假设，存在 $Sigma'$ 使得：
$ Sigma', emptyset tack M' : tau' quad "且" quad tack mu' : Sigma' $
到这里_我们卡住了_。上下文 $E$ 在 $Sigma$ 下良类型，而项 $M'$ 在 $Sigma'$ 下良类型，因此无法把二者组合起来。我们缺少一个关键性质：_存储类型随时间增长_。也就是说，尽管可以分配新的内存位置，_已有位置的类型不会改变_。这通过加强主体归约的陈述来形式化：

#theorem(name: "主体归约，加强形式")[
  若 $M slash mu --> M' slash mu'$ 且 $Sigma, emptyset tack M : tau$ 且 $tack mu : Sigma$，则存在 $Sigma'$
  使得 $Sigma', emptyset tack M' : tau$ 且 $tack mu' : Sigma'$ _且_
  $Sigma subset.eq Sigma'$。
]

在每一步归约中，新的存储类型 $Sigma'$ 扩展了先前的存储类型 $Sigma$。扩大存储类型不会破坏良类型性（这是弱化引理的推广）：

#lemma(name: "内存分配下的稳定性")[
  若 $Sigma subset.eq Sigma'$ 且 $Sigma, Gamma tack M : tau$，则 $Sigma', Gamma tack M : tau$。
]

这使得可以建立组合性的一个加强版本：

#lemma(name: "组合性")[
  设 $Sigma, emptyset tack E[M] : tau$。则存在 $tau'$ 使得：
  - $Sigma, emptyset tack M : tau'$，
  - 对任意 $Sigma'$ 和 $M'$，若 $Sigma subset.eq Sigma'$ 且 $Sigma', emptyset tack M' : tau'$，则
    $Sigma', emptyset tack E[M'] : tau$。
]

现在我们再来看上下文下的归约这一情形。假设为：
$
  Sigma, emptyset tack E[M] : tau quad "且" quad tack mu : Sigma quad "且" quad
  M slash mu --> M' slash mu'
$
由组合性，存在 $tau'$ 使得：
$
  & Sigma, emptyset tack M : tau' \
  & forall Sigma', forall M', quad (Sigma subset.eq Sigma') => (Sigma', emptyset tack M' : tau')
    => (Sigma', emptyset tack E[M'] : tau)
$
（译注　原文最后的结论误作 $tau'$，按组合性引理应为 $tau$。）由归纳假设，存在 $Sigma'$ 使得：
$
  Sigma', emptyset tack M' : tau' quad "且" quad tack mu' : Sigma' quad "且" quad
  Sigma subset.eq Sigma'
$
目标立即可得。

#exercise[
  对配备了单位类型、序对、和类型、递归函数、异常和引用的简单类型 $lambda$-演算，证明主体归约和进展性。
]

=== 用单子追踪效应

#sf[Haskell] 走了另一条路，在类型中区分有效应的计算（Peyton Jones and Wadler, 1993; Peyton Jones, 2009）。
$
  "return" : & alpha -> sans("IO") alpha \
  "bind" : & sans("IO") alpha -> (alpha -> sans("IO") beta) -> sans("IO") beta \
  \
  "main" : & sans("IO") () \
  \
  "newIORef" : & alpha -> sans("IO") (sans("IORef") alpha) \
  "readIORef" : & sans("IORef") alpha -> sans("IO") alpha \
  "writeIORef" : & sans("IORef") alpha -> alpha -> sans("IO") ()
$
除 IO 之外，#sf[Haskell] 还提供了许多其他单子。特别地，ST 单子提供了生命期受静态控制的引用。

=== 内存释放

在 ML 中，内存释放是隐式的。它必须由运行时系统完成，可能还需要编译器的配合。最常见的技术是_垃圾回收_。一种更具雄心的技术是 ML Kit 中实现的编译期_区域分析_（Tofte et al., 2004）。

由于语义具有_无悬空指针_性质，ML 中的引用很容易进行类型检查。把内存释放变成显式操作同时保持类型可靠性，是可能的，但很困难。这需要对_别名_和_所有权_进行推理。相关文献参见 Charguéraud 和 Pottier (2008)。关于专为显式控制资源而设计的语言 Mezzo，参见
Pottier 和 Protzenko (2013)。这类语言的元理论可能变得相当复杂
（Pottier, 2013）。

#heading(level: 2, numbering: none, outlined: false)[延伸阅读]

关于 $lambda$-演算和简单类型的教科书式介绍，参见 Pierce (2002)。关于语法类型可靠性证明的更多细节，参见
Wright 和 Felleisen (1994)。

#pagebreak(weak: true)
== 省略的证明与习题解答

#solution(id: "iota")[
  见 §4.4.5 中关于 System #sf[F] 的双模拟，特别是引理 21（正向模拟）和引理 22（逆向模拟）。#footnote[译注　原文作“lemmas 21 and ??”，第二个引用残缺，且未注明两个引理的名称；此处据 §4.4.5 补全。]
]

#solution(id: "weak-app")[
  _情形 $M$ 为 $M_1 space M_2$_：由判断 $Gamma tack M : tau$ 的反演，对某个 $tau_2$ 必有
  $Gamma tack M_1 : tau_2 -> tau$ 且 $Gamma tack M_2 : tau_2$。由归纳假设，分别有
  $Gamma, y : tau' tack M_1 : tau_2 -> tau$ 和 $Gamma, y : tau' tack M_2 : tau_2$。应用规则
  #rule-name("App") 得出结论。
]

#solution(id: "weak-unstrengthened")[
  提示：问题出在抽象的情形。
]

#solution(id: "typings")[
  $ M subset.eq.sq M' <==> forall Gamma, forall tau, (Gamma tack M : tau ==> Gamma tack M' : tau) $
  于是主体归约可以陈述为 $(-->) subset.eq (subset.eq.sq)$。#footnote[译注　原文此处的关系误作 $(subset.sq)$，与上文定义的 $subset.eq.sq$ 不一致，此处改正。]证明如下：
  #proof[
    由于 $(-->)$ 是满足规则 #rule-name("Beta") 和 #rule-name("Context") 的最小关系，只需证明
    $subset.eq.sq$ 也满足规则 #rule-name("Beta") 和 #rule-name("Context")。

    _情形 #rule-name("Beta")_：设 $Gamma tack (lambda x : tau_0. M) space V : tau$。则由代换引理得
    $Gamma tack [x |-> V] M : tau$。

    _情形 #rule-name("Context")_：设 $M subset.eq.sq M'$。我们证明 $E[M] subset.eq.sq E[M']$。设
    $Gamma tack E[M] : tau$。则由组合性得 $Gamma tack E[M'] : tau$。
  ]
]

#solution(id: "unit")[
  形式上，我们必须重新检查所有证明。置换和弱化等辅助引理照样成立：在结构归纳证明中，单位表达式有一个新情形，它由应用同一条规则 #rule-name("Unit") 来证明，只是上下文 $Gamma$ 可能不同。

  在主体归约的证明中，无需改动任何内容。

  在进展性的证明中，闭表达式有一个新情形，_即_ $()$，它恰好是一个值，因此平凡地满足目标。注意，尽管对于新的 $()$ 表达式情形我们不需要调用值的分类引理，但仍需重新检查分类引理，因为在应用的情形中会用到它。分类引理的证明通过补充一个新情形来完成：类型为 $sans("unit")$ 的值必定是 $()$，从而分类仍然可以求逆。
]

#solution(id: "bool-classif")[
  值的分类引理的新情形是：类型为 $sans("bool")$ 的值必定是一个布尔值，_即_ $sans("true")$ 或
  $sans("false")$ 之一 *(5)*。

  对于进展性的证明，我们假设 $emptyset tack M : tau$ *(6)*，并通过对 $M$ 的结构归纳证明 $M$ 要么是值，要么可归约。#footnote[译注　原文此处还有一个残缺的编号“(4??)”，此处略去。]我们有两个新情形：

  _情形 $M$ 为 $sans("true")$ 或 $sans("false")$_：两种情况下 $M$ 都是值。

  _情形 $M$ 为 $sans("if") M_0 sans("then") M_1 sans("else") M_2$_：对 (6) 应用类型规则的反演，有
  $emptyset tack M_0 : sans("bool")$、$emptyset tack M_1 : tau$ 和 $emptyset tack M_2 : tau$。如果 $M_0$
  是值，那么由于它的类型是 $sans("bool")$，由 (5) 它必定是 $sans("true")$ 或 $sans("false")$，两种情况下
  $M$ 都可由两条新规则之一归约。否则，由归纳假设，$M_0$ 必定可归约，又因为
  $sans("if") [thin] sans("then") M_1 sans("else") M_2$ 是一个求值上下文，由规则 #rule-name("Context")，$M$ 也可归约。证明完毕。
]

#solution(id: "arith")[
  和布尔类型的情形类似，这里引入整数类型 $sans("int")$ 和可数的整数常量族 $(macron(n))_(n in ZZ)$。#footnote[译注　原文的常量下标取自然数。此处按题意取全体整数，并统一整数常量及乘号的记法。]
  $ V ::= dots | macron(n) #h(4em) M ::= dots | macron(n) | M + M | M times M $
  新增的求值上下文为
  $ E ::= dots | [thin] + M | V + [thin] | [thin] times M | V times [thin] $
  两条归约规则为：
  $
    macron(n) + macron(m) --> overline(n + m) #h(4em) macron(n) times macron(m) --> overline(n times m)
  $
  以及如下类型规则：
  #rules(
    rule(name: "Int", $Gamma tack macron(n) : sans("int")$),
    rule(name: "Plus", $Gamma tack M_1 : sans("int")$, $Gamma tack M_2 : sans("int")$,
      $Gamma tack M_1 + M_2 : sans("int")$),
    rule(name: "Times", $Gamma tack M_1 : sans("int")$, $Gamma tack M_2 : sans("int")$,
      $Gamma tack M_1 times M_2 : sans("int")$),
  )
]

#solution(id: "pairs-sr")[
  主体归约的证明是对归约规则进行情形分析。两个投影各有一条新的归约规则，可以统一写为：
  $ sans("proj")_i (V_1, V_2) --> V_i $
  设 $Gamma tack sans("proj")_i (V_1, V_2) : tau$ *(2)*。由类型判断的反演可知，(2) 的推导必以如下形式结束：
  #rules(rule(name: "Proj",
    rule(name: "Pair", $Gamma tack V_1 : tau_1 #h(0.2em) bold((1))$,
      $Gamma tack V_2 : tau_2 #h(0.2em) bold((3))$, $Gamma tack (V_1, V_2) : tau_1 times tau_2$),
    $(2)$))
  其中 $tau$ 即为 $tau_i$。我们必须证明 $Gamma tack V_i : tau_i$，而这正是假设 (1) 或 (3)
  之一。（译注　原文此处的归约规则缺少右侧的 $V_i$，并误写作“$tau$ 具有形式 $tau_1 -> tau_2$”和“$Gamma tack V :_i tau_i$”，假设编号 (2) 误作“(2??)”，此处均已改正。）
]

#solution(id: "pairs-rl")[
  只需把构造序对时的两个求值上下文改为 $(M, [thin])$ 和 $([thin], V)$。#footnote[译注　原文只说“在求值上下文的定义中交换 $M$ 和 $V$”，此处具体写出。]这当然不会破坏可靠性，语义也仍然是传值调用。
]

#solution(id: "exn-term")[
  不会。异常可以隐藏它们所传递的值的类型，因此可以在类型中看不出来的情况下制造出递归。

  例如，取类型 $sans("exn")$ 等于 $tau -> tau$，其中 $tau$ 为 $sans("unit") -> sans("unit")$。于是可以定义从 $tau -> tau$ 到 $tau$ 的强制转换及其左逆：
  $
    sans("fold") & = lambda f : tau -> tau. lambda x : sans("unit"). sans("let") z = sans("raise") f sans("in") () \
    sans("unfold") & = lambda f : tau. sans("try") sans("let") z = f space () sans("in") lambda x : tau. x sans("with") lambda y : tau -> tau. y
  $
  对函数值 $f$，$sans("unfold") space (sans("fold") space f)$ 归约到 $f$。#footnote[译注　原文称这两个转换互逆，且未写出本句；此处只需所述的左逆性质，故改译并补出本句说明。]因此，我们可以把项 $omega$ 定义为 $lambda x. (sans("unfold") space x) space x$，而项
  $omega space (sans("fold") space omega)$ 的归约不会终止。
]

#solution(id: "letwith")[
  我们需要一个新的求值上下文：
  $ E ::= dots | sans("let") x = [thin] sans("with") M_2 sans("in") M_3 $
  新增的这个上下文本身能处理异常，所以不属于传播规则中的 $F$。#footnote[译注　这句说明为译者所加，原文没有。另外，原文把新上下文的空穴写作 $E$。这里沿用前文的单层求值上下文记法。]归约规则如下：
  #rules(
    rule(name: "Raise", $F[sans("raise") V] --> sans("raise") V$),
    rule(name: "Handle-Val", $sans("let") x = V sans("with") M_2 sans("in") M_3 --> [x |-> V] M_3$),
  )
  #rules(rule(name: "Handle-Raise",
    $sans("let") x = sans("raise") V sans("with") M_2 sans("in") M_3 --> M_2 space V$))
]

#solution(id: "finalize")[
  ```ocaml
  let finalize f x g y =
    let result = try f x with exn -> g y; raise exn in
    g y; result
  ```
  这也可以更简洁地写成：
  ```ocaml
  let finalize f x g y =
    match f x with
    | result -> g y; result
    | exception exn -> g y; raise exn
  ```
  另一种不复制终结代码、并且可以被内联的写法是：
  ```ocaml
  type 'a result = Val of 'a | Exc of exn
  let finalize f x g y =
    let result = try Val (f x) with exn -> Exc exn in
    g y;
    match result with Val x -> x | Exc exn -> raise exn
  ```
  作为代价，这会分配一个中间结果。
]

// ---------------------------------------------------------------------------
= 多态与 System #sf[F]

== 多态 <gloss-inhabitant>

_多态_是一个项_同时_具有多个不同类型的能力。多态是_不可或缺的_（Reynolds, 1974）：如果一个列表排序函数与元素的类型无关，那么它应当可以直接应用于整数列表、布尔列表等。简言之，它应当具有多态类型：
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
把 $alpha$ 分别取为整数、布尔等类型，就得到相应的单态_实例_：
$
  (sans("int") -> sans("int") -> sans("bool")) -> sans("list") space sans("int") -> sans("list") space sans("int") #h(2em)
  (sans("bool") -> sans("bool") -> sans("bool")) -> sans("list") space sans("bool") -> sans("list") space sans("bool") #h(2em) dots
$
要在没有多态的情况下达到这一效果，只有两条路：针对每种类型手工复制列表排序函数（_万万不可！_），或使用子类型，宣称该函数可以对元素具有_任意_类型的列表排序：
$ (top -> top -> sans("bool")) -> sans("list") space top -> sans("list") space top $
（类型 $top$ 是所有值的类型，也是所有类型的超类型。）这会导致_信息丢失_，进而需要引入一个不安全的_向下转型_
操作。这正是 Java 在 1.5 版引入泛型之前所采用的方法。

此外，多态看起来几乎是免费的，因为它在简单类型 $lambda$-演算中已经隐式存在。事实上，复合函数的所有类型都具有如下形式：
$ (tau_1 -> tau_2) -> (tau_0 -> tau_1) -> tau_0 -> tau_2 $
其中包括
$ (alpha_1 -> alpha_2) -> (alpha_0 -> alpha_1) -> alpha_0 -> alpha_2 $
后者是主类型，因为实例化其中的变量就能得到其余所有类型。把下面的多态类型赋给该项，
$ forall alpha_0 alpha_1 alpha_2. (alpha_1 -> alpha_2) -> (alpha_0 -> alpha_1) -> alpha_0 -> alpha_2 $
就把多态纳入了类型系统_内部_#footnote[译注　原文漏写了量词绑定的 $alpha_0$。]。

多态是通往_类型抽象_道路上的一步。直观上，如果一个对列表排序的函数具有多态类型
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
那么它对 $alpha$ _一无所知_——它对 $alpha$ 是_参数化的_——因此它必须_抽象地_操作列表元素：它可以随意复制它们，可以把它们作为参数传给比较函数，但不能直接检查它们的结构。简言之，在列表排序函数的代码中，变量 $alpha$
是一个_抽象类型_。

#[*参数性*] 在有多态且无效应的语言中，仅凭类型就能推知具有该类型的项（inhabitants）的许多性质。例如，多态类型
$forall alpha. alpha -> alpha$ 只有一个 inhabitant，即恒等函数。类似地，列表排序函数的类型
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
给出了一个描述其行为的 _free theorem_！大体上，只要 $f$ 保序，排序就与 $(italic("map") space f)$ 可交换。注意，这个类型有许多 inhabitants（例如按逆序排序的函数，或去除重复项的函数），但它们都满足这个 free theorem。这一现象已由 Reynolds (1983)
和 Wadler (1989; 2007) 等人研究过；Pitts (2000) 给出了基于操作语义的阐述。

#[*_特设_多态与_参数_多态*] 我们先简短地离题一下。“多态”一词可追溯到 Strachey 1967 年的一篇论文（Strachey, 2000），其中区分了_特设多态_和_参数多态_。界定这一区别有两种不同（有时互不相容）的方式：

- 在参数多态中，一个项可以具有多个类型，这些类型都是同一个多态类型的_实例_。例如，$sans("int") -> sans("int")$、$sans("bool") -> sans("bool")$ 等都是 $forall alpha. alpha -> alpha$ 的实例。

  在特设多态中，一个项可以具有一组_互不相关_的类型：$sans("int") -> sans("int") -> sans("int")$、$sans("float") -> sans("float") -> sans("float")$、$dots$，但_不具有_ $forall alpha. alpha -> alpha -> alpha$。

- 在参数多态中，_无类型程序具有良定义的语义。_（想想恒等函数。）类型只被用来排除不安全的程序。

  在特设多态中，无类型程序没有语义：_项的含义可能依赖于它的类型_（例如 $2 + 2$），甚至更糟，_依赖于它的类型推导_（例如 $lambda x. italic("show") space (italic("read") space x)$）。

按照第一种定义，Haskell 的_类型类_（Hudak et al., 2007）是一种（有界的）参数多态：项具有_主（限定）类型模式_，例如
$ forall alpha. sans("Num") space alpha => alpha -> alpha -> alpha $
然而按照第二种定义，类型类是一种特设多态：无类型程序没有语义。题外话到此结束。

== 多态 $lambda$-演算

System #sf[F]（也称多态 $lambda$-演算、二阶 $lambda$-演算、$F_2$）由 Girard (1972) 和 Reynolds (1974)
各自独立定义。

=== 类型与类型规则

我们在简单类型 $lambda$-演算的类型文法中加入多态类型#footnote[译注　原文此式将函数类型的箭头 $->$ 印作 $=>$。]：
$ tau ::= #old($alpha | tau -> tau$) | forall alpha. tau $
项的语法和语义如何扩展？有几种变体，取决于对项采用_隐式类型_还是_显式类型_的表述，以及采用_类型传递_
还是_类型擦除_的语义。

在显式类型的变体中（Reynolds, 1974），有用于引入和消去全称量词的项级构造（我们用灰色重述简单类型
$lambda$-演算原有的规则）：
$ M ::= #old($x | lambda x : tau. M | M space M$) | Lambda alpha. M | M space tau $
我们用 #sf[F] 表示显式类型项的集合。

类型变量被显式绑定，并出现在类型环境中：
$ Gamma ::= #old($emptyset | Gamma, x : tau$) | Gamma, alpha $

#fig(caption: [System #sf[F] 的类型规则])[
  #set text(fill: luma(120))
  #rules(
    rule(name: "Var", $Gamma tack x : Gamma(x)$),
    rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
    rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$, $Gamma tack M_1 space M_2 : tau_2$),
  )
  #set text(fill: black)
  #rules(
    rule(name: "Tabs", $Gamma, alpha tack M : tau$, $Gamma tack Lambda alpha. M : forall alpha. tau$),
    rule(name: "Tapp", $Gamma tack M : forall alpha. tau$, $Gamma tack M space tau' : [alpha |-> tau'] tau$),
  )
] <fig-sysf>

我们扩展先前关于环境构成的约定：$Gamma, alpha$ 用一个新变量 $alpha$ 扩展 $Gamma$，前提是 $alpha fresh Gamma$，_即_ $alpha$ 既不属于 $Gamma$ 的定义域，也不在其中任何绑定的类型中自由出现#footnote[译注　原文作“既不在 $Gamma$ 的定义域中，也不在其像（image）中”，此处按其含义译出。]。我们还要求环境关于类型变量是封闭的。也就是说，构成
$Gamma, x : tau$ 时要求 $ftv(tau) subset.eq dom(Gamma)$#footnote[译注　原文此式写作 $ftv(T)$，$T$ 即这里的 $tau$。]。这一额外要求只是为了方便：它排除了带有开上下文的判断，从而减少了需要考虑的判断。然而，开上下文总可以通过添加一个由其自由类型变量序列构成的前缀而变成闭的。因此，也可以使用一个较宽松的上下文定义（没有这一要求），差别无关紧要。

环境和类型的良构性可以（递归地）由推理规则定义（规则 #rule-name("WfEnvVar") 依赖于类型的良构性，而规则
#rule-name("WfTypeVar") 依赖于环境的良构性）：
#rules(
  rule(name: "WfEnvEmpty", $tack emptyset$),
  rule(name: "WfEnvTvar", $tack Gamma$, $alpha in.not dom(Gamma)$, $tack Gamma, alpha$),
  rule(name: "WfEnvVar", $Gamma tack tau$, $x in.not dom(Gamma)$, $tack Gamma, x : tau$),
)
#rules(
  rule(name: "WfTypeVar", $tack Gamma$, $alpha in Gamma$, $Gamma tack alpha$),
  rule(name: "WfTypeArrow", $Gamma tack tau_1$, $Gamma tack tau_2$, $Gamma tack tau_1 -> tau_2$),
  rule(name: "WfTypeForall", $Gamma, alpha tack tau$, $Gamma tack forall alpha. tau$),
)
注意规则 #rule-name("WfEnvVar") 中没有前提 $tack Gamma$，因为 $Gamma$ 的良构性已由 $tau$ 在 $Gamma$ 中的良构性递归地蕴涵。类似地，规则 #rule-name("WfTypeVar") 要求 $Gamma$ 的良构性，而规则 #rule-name("WfTypeArrow") 和
#rule-name("WfTypeForall") 则不要求。

在类型规则中，环境的良构性是显式给出还是隐式保留，可以有所选择。

显式良构性是指：凡是结论中的环境或某个类型没有在任何前提中出现的规则，都要加上相应的良构性前提，即：
#rules(
  rule(name: "Var", $x : tau in Gamma$, text(fill: blue, $tack Gamma$), $Gamma tack x : tau$),
  rule(name: "Tapp", $Gamma tack M : forall alpha. tau$, text(fill: blue, $Gamma tack tau'$),
    $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
显式良构性更精确，更适合机械化证明。对于（更）复杂的类型系统也推荐使用它。然而，对 System #sf[F] 来说它有些冗长，容易分散注意力。两种风格实际上是等价的。形式上，我们选择保持良构性隐式。不过，为了说明的目的，我们会在类型规则的定义中标出良构性前提。

=== 语义

我们需要如下关于类型抽象的归约：
#tagged($(iota)$, $(Lambda alpha. M) space tau --> [alpha |-> tau] M$)
接下来需要选择：类型抽象是应当阻断求值，还是允许在其下继续归约。

#[*类型传递语义*] 在 System #sf[F] 的大多数表述中，类型抽象会阻断求值，定义如下：
$
  E ::= #old($[thin] space M | V space [thin]$) | [thin] space tau #h(4em)
  V ::= #old($lambda x : tau. M$) | Lambda alpha. M
$
这是一种_类型传递_语义。事实上，$Lambda alpha. ((lambda y : alpha. y) space V)$ 是一个值，而它的类型擦除
$(lambda y. y) space ceil(V)$ 却不是——还可以进一步归约。

在传值调用的语言中，类型传递语义也许更自然，因为类型抽象恰如值抽象那样阻断求值。

然而，它不符合我们的观点：_无类型语义应当先于类型存在_，类型系统只是一个从行为良好的项中选出子集的谓词；而在类型传递语义中，类型抽象改变了语义。

特别地，它在单态类型与多态类型之间引入了不连续性。例如，设 $L space tau$ 表示列表类型 $sans("list") space tau$，用 $L^2 space tau$、$L^3 space tau$ 分别表示两重、三重列表。设 $f$ 是类型为 $forall alpha. L^2 space alpha -> L space alpha$ 的列表展平原语，$compose$ 是复合函数
$ Lambda alpha_1. Lambda alpha_0. Lambda alpha_2. lambda f : alpha_0 -> alpha_2. lambda g : alpha_1 -> alpha_0. lambda x : alpha_1. f space (g space x) $
那么，由两个展平函数复合而成的单态函数
$ (compose) space (L^3 space sans("int")) space (L^2 space sans("int")) space (L space sans("int")) space (f space sans("int")) space (f space (L space sans("int"))) $
归约为 $lambda x : L^3 space sans("int"). f space sans("int") space (f space (L space sans("int")) space x)$，而它更一般的多态版本#footnote[译注　原文第 55 页的复合函数体及示例的类型实参有误。这里按 $f$ 的类型写出完整的前缀应用，两次展平将三重列表变为一重列表。]
$ Lambda alpha. (compose) space (L^3 space alpha) space (L^2 space alpha) space (L space alpha) space (f space alpha) space (f space (L space alpha)) $
却是不可归约的。这种不连续性令人不安，尤其是在 #sf[ML] 这样的隐式类型语言中：类型推断推出的是最一般的版本，而它的运行效率反而低于适用范围较窄的单态版本。

此外，由于类型传递语义要求值和类型在运行时都存在，它可能导致_机制的重复_。比较类型传递风格（Minamide et al.,
1996）和类型擦除风格（Morrisett et al., 1999）下的保类型闭包转换即可看出。

#[*类型擦除语义*] 为了恢复类型擦除语义（也称_无类型语义_），我们需要允许在类型抽象之下求值：
$
  E ::= #old($[thin] space M | V space [thin]$) | [thin] space tau | Lambda alpha. [thin] #h(4em)
  V ::= #old($lambda x : tau. M$) | Lambda alpha. V
$
相应地，我们只需要一个较弱版本的 $iota$-归约：
#tagged($(iota_v)$, $(Lambda alpha. V) space tau --> [alpha |-> tau] V$)
现在我们有：
$ Lambda alpha. (lambda y : alpha. y) space V --> Lambda alpha. V $
我们将在下面证明，这确实定义了一个类型擦除的语义。

一个表面上的缺点是，类型擦除语义不支持 _typecase_；不过，可以把运行时的_类型描述_视为_值_来模拟 typecase
（Crary et al., 2002）。

相反，_类型擦除_语义有若干优点：它不改变无类型项的语义；它与 #sf[ML] 的语义一致——更一般地，与大多数程序设计语言的语义一致。加入副作用时，它会把困难暴露出来，而类型传递语义则会把这些困难掩盖起来。

出于所有这些原因，我们偏爱类型擦除语义，并在本课程余下部分采用它。注意，我们允许在类型抽象之下求值，是选择类型擦除语义的结果——而不是反过来。

把类型抽象的主体限制为值形式（包括值和变量），就可以调和这两种观点。只有当 $M$ 本身是值形式时，才允许构造 $Lambda alpha. M$。在这一限制下，类型传递语义与类型擦除语义一致。事实上，此时闭的类型抽象总是对值的类型抽象，在类型抽象之下的求值即使被允许也永远用不到。在为语言添加副作用时，我们将采用这一限制来保持类型可靠性。

#[*隐式类型变体与显式类型变体*] 我们给出的是 System #sf[F] 的_显式类型_变体。它更便于元理论研究，而隐式类型版本，特别是其中有趣的 #sf[ML] 子集，在实践中可能更方便使用。幸运的是，显式类型版本的大多数元理论性质都可以转移到隐式类型版本——因此在把理论付诸实践时，不必在另一个设定中重做证明！

=== 带数据类型的扩展 System #sf[F]

System #sf[F] 相当有表达力：它允许对数据结构进行编码。例如，无类型 $lambda$-演算中序对的 Church 编码在
System #sf[F] 中实际上是良类型的：
$
  italic("Pair") & eq.delta Lambda alpha_1. Lambda alpha_2. lambda x_1 : alpha_1. lambda x_2 : alpha_2. Lambda beta. lambda y : alpha_1 -> alpha_2 -> beta. y space x_1 space x_2 \
  italic("proj")_i & eq.delta Lambda alpha_1. Lambda alpha_2. lambda y : forall beta. (alpha_1 -> alpha_2 -> beta) -> beta. y space alpha_i space (lambda x_1 : alpha_1. lambda x_2 : alpha_2. x_i) \
  ceil(italic("Pair")) & eq.delta lambda x_1. lambda x_2. lambda y. y space x_1 space x_2 \
  ceil(italic("proj")_i) & eq.delta lambda y. y space (lambda x_1. lambda x_2. x_i)
$
注意 $italic("proj")_i$ 的定义中使用了一等多态。这在数据类型的编码中是普遍的。

自然数、列表等也都可以编码。

单位类型、序对、和类型_等等_也可以作为原语添加到 System #sf[F] 中。之后我们可以像对简单类型 $lambda$-演算那样处理。然而，我们也可以利用 System #sf[F] 富有表达力的类型系统，以更优雅的方式处理这类扩展：借助多态，我们不必为每个扩展添加新的类型规则。我们可以改为添加一条关于常量的类型规则，并以常量的初始类型环境 $Delta$ 为定义的参数。这样，各种扩展就可以共用同一套元理论证明。

#[*添加原始序对*] 我们先用一个例子来说明数据类型：向 System #sf[F] 添加原始序对。然后我们再推广这一表述，按上面所提示的方式对扩展进行参数化。

我们引入一个元数为 2 的新类型构造子 $(dot times dot)$ 来表示序对的类型：
$ tau ::= #old($alpha | tau -> tau | forall alpha. tau$) | tau times tau $
我们在表达式中加入一个构造子 $(dot, dot)$ 和两个析构子 $sans("proj")_1$ 与 $sans("proj")_2$，各自的签名为：
$
  italic("Pair") : & quad forall alpha_1. forall alpha_2. alpha_1 -> alpha_2 -> alpha_1 times alpha_2 \
  italic("proj")_i : & quad forall alpha_1. forall alpha_2. alpha_1 times alpha_2 -> alpha_i
$
它们构成初始类型环境 $Delta$。我们不需要添加任何新的类型规则，而是在初始环境 $Delta$ 中对程序定型。

这允许形成构造子和析构子的部分应用。因此，值扩展如下：
$
  V ::= dots & | italic("Pair") | italic("Pair") space tau | italic("Pair") space tau space tau | italic("Pair") space tau space tau space V | italic("Pair") space tau space tau space V space V \
  & | italic("proj")_i | italic("proj")_i space tau | italic("proj")_i space tau space tau
$
我们添加如下归约规则（$i$ 取 1 或 2，实为两条）：
#tagged($(delta_(italic("pair")))$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) --> V_i$)
注意，对于良类型的程序，$tau_i$ 与 $tau'_i$ 总是相等的，但归约不会在运行时检查这一点。如果要强制检查，可以把 $delta_(italic("pair"))$
替换为如下规则：
#tagged($(delta'_(italic("pair")))$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau_1 space tau_2 space V_1 space V_2) --> V_i$)
两种语义在良类型项上一致，但在类型错误的项上不同：规则 $delta_(italic("pair"))$ 会无视类型错误继续归约，而 $delta'_(italic("pair"))$ 在同样的地方可能卡住。有趣的是，使用 $delta'_(italic("pair"))$ 简化了主体归约中的证明义务，却给进展性引入了更强的证明义务。

注意，由于序对是通过把序对构造子应用于两个参数来定义的，程序员必须先指明分量的类型，尽管它们可以由参数唯一确定。这比严格必要的写法要冗长一些，但在显式类型的表述中不算问题，因为去除冗余的类型标注是类型重建的任务。

#[*一般方法*] 添加其他数据类型，如布尔、整数、字符串、列表、树_等等_以及它们上面的操作，都可以类似地完成。然而，所有这些扩展都相当相似。因此，我们提出一种向 System #sf[F] 添加常量的一般方法，它可以分别——或同时——实例化为前面的每一种情形：只要常量的动态语义与其静态语义相符（实例化一般方法时必须满足某些要求），扩展的可靠性就会自动随之得出。

设有一组常量，用 $c$ 表示其中任一常量。每个常量都有固定的元数，记为 $sans("arity") (c)$。常量实际上必须划分为构造子（记为 $C$）和析构子（记为 $d$）；此外，我们不允许零元析构子#footnote[零元多态析构子会为保持语义的类型擦除性引入病态情形——却几乎没有回报。]。

在表达式的文法中加入常量 $c$。
$ M ::= #old($x | lambda x : tau. M | M space M | Lambda alpha. M | M space tau$) | c $
构造子与析构子的区别在于：构造子的完全应用是值，而析构子的完全应用不是值——它们必须被归约。常量的部分应用总是值。因此，值的定义如下：
$
  V ::= #old($lambda x : tau. M | Lambda alpha. V$) | C space tau_1 dots tau_i space V_1 dots V_n | d space tau_1 dots tau_j space V_1 dots V_k
$
其中 $n$ 小于或等于 $C$ 的元数，$k$ 严格小于 $d$ 的元数。常量的语义这样给出：为每个析构子 $d$ 指定一个关系 $delta_d$，它由如下形式的
$delta$-规则集合定义#footnote[译注　原文下面规则的左边写作 $V_1 dots V_k$；但上文约定 $k$ 严格小于 $d$ 的元数，而 $delta$-规则针对的是完全应用，故译文改为 $V_1 dots V_n$，其中 $n = sans("arity") (d)$。]：
#tagged($(delta_d)$, $d space tau_1 dots tau_j space V_1 dots V_n --> M$)

设有一组类型构造子，每个构造子都有确定的元数。以 #sf[G] 表示其中任一类型构造子，其元数记为 $sans("arity") (sans(G))$。类型扩展如下。
$ tau ::= dots | sans(G) space tau_1 dots tau_n $
我们假定类型遵守类型构造子的元数，_即_在表达式 $sans(G) space tau_1 dots tau_n$ 中 $n$ 等于
$sans("arity") (sans(G))$。

常量的定型由初始类型环境 $Delta$ 给出，它把每个元数为 $n$ 的常量 $c$ 绑定到形如
$forall alpha_1. dots forall alpha_j. tau_1 -> dots -> tau_n -> tau$ 的类型#footnote[译注　原文此式写作 $forall alpha_1. dots forall alpha_j. tau_1 -> dots tau_n -> tau$，漏了 $dots$ 后的箭头；下文 $forall alpha_1 dots alpha_p. tau'_1 -> dots -> tau'_q -> tau$ 处同此。]。当 $c$ 是构造子 $C$ 时，我们要求
$tau$ 最顶层的类型构造子不是箭头，而是某个类型构造子 #sf[G]。此时我们称 $C$ 是一个 #sf[G]-构造子。我们要求
$Delta$ 是良构的（在空环境中，因此是封闭的）。常量像变量一样被定型，只是它们的类型在 $Delta$ 中查找：
#rules(rule(name: "Cst", $c : tau in Delta$, text(fill: blue, $tack Gamma$), $Gamma tack c : tau$))
考虑到类型约束，我们可以更精确地刻画良类型的值：在上面的表述中，$i$ 至多是构造子类型模式中量化变量的数目，而且只要 $n$ 非零，$i$ 就等于这个数目。析构子也类似。例如，设构造子 $C$ 和析构子 $d$ 的元数均为 $q$，类型均形如
$forall alpha_1 dots alpha_p. tau'_1 -> dots -> tau'_q -> tau$。对 $C$ 而言，以下各项都是值：
$
  C | C space tau_1 | dots | C space tau_1 dots tau_p | C space tau_1 dots tau_p space V_1 | dots | C space tau_1 dots tau_p space V_1 dots V_q
$
对 $d$ 而言，值最多只能取到第 $q - 1$ 个值实参#footnote[译注　原文此行将析构子 $d$ 写作 $c$。]：
$
  d | d space tau_1 | dots | d space tau_1 dots tau_p | d space tau_1 dots tau_p space V_1 | dots | d space tau_1 dots tau_p space V_1 dots V_(q-1)
$
当然，我们需要一些假设把常量的定型与归约联系起来。

#definition[
  _若 $delta$-归约保持定型并保证原语的进展性，则称它是可靠的。即_
  - _若 $arrow(alpha) tack M_1 : tau$ 且 $M_1 -->_delta M_2$，则 $arrow(alpha) tack M_2 : tau$。_
  - _若 $arrow(alpha) tack M_1 : tau$ 且 $M_1$ 具有形式
    $d space tau_1 dots tau_k space V_1 dots V_n$，其中 $n = upright(sans("arity")) (d)$，则存在 $M_2$ 使得 $M_1 -->_delta M_2$。_
]

直观上，常量的进展性是说：析构子的定义域至少要像 $Delta$ 中它们的类型所规定的那样大。

我们将在下面证明，$delta$-规则的可靠性足以保证扩展的可靠性。

例如，要添加单位常量，我们只需引入一个类型常量 $sans("unit")$ 和一个元数为 0、类型为 $sans("unit")$ 的构造子
$()$。由于没有添加需要归约的原语，$delta$-归约显然是可靠的。因此，System #sf[F] 用单位类型进行的扩展是可靠的。

#exercise(id: "pairs-cst", name: "作为常量的序对")[
  用常量重新表述 System #sf[F] 的序对扩展。检查 $delta$-规则的可靠性。
]

#exercise(id: "cond-cst", name: "条件式")[
  用常量表示布尔值和条件式。这是可靠的吗？是不是有什么地方不对？你知道如何修正吗？
]

#exercise(id: "list-cst", name: "列表")[
  1) 用常量表述 System #sf[F] 的列表扩展。2) 验证这一扩展的可靠性。
]

#[*用不动点扩展 System #sf[F]*] 传值调用的不动点组合子 $Z$（见 §2）在 System #sf[F] 中不可定型。否则就能构造出不终止的良类型程序，而 System #sf[F] 中所有良类型程序都会终止。

不过，我们可以把不动点作为一个二元原语引入，其类型假设为：
#tagged($in Delta$, $sans("fix") : forall alpha. forall beta. ((alpha -> beta) -> alpha -> beta) -> alpha -> beta$)
归约规则为：
#tagged($(delta_sans("fix"))$, $sans("fix") space tau_1 space tau_2 space V_1 space V_2 --> V_1 space (sans("fix") space tau_1 space tau_2 space V_1) space V_2$)
检查这一扩展的可靠性很直接：进展性由构造即可保证，因为 fix 并不析构值。至于主体归约，设
$Gamma tack sans("fix") space tau_1 space tau_2 space V_1 space V_2 : tau$。由类型规则的反演，$tau$ 必定等于
$tau_2$，$V_1$ 和 $V_2$ 在类型上下文 $Gamma$ 中的类型必定分别为 $(tau_1 -> tau_2) -> tau_1 -> tau_2$ 和
$tau_1$。于是我们可以很容易地构造判断
$Gamma tack V_1 space (sans("fix") space tau_1 space tau_2 space V_1) space V_2 : tau$ 的推导。

#exercise(id: "any", name: "借助数据类型的递归")[
  在 #sf[ML] 中，单构造子数据类型可用于模拟递归类型，即一个类型 $sans("any")$，使得类型为
  $sans("any") -> sans("any")$ 的值可以转换为类型为 $sans("any")$ 的值，反之亦然。给出它在 #sf[ML] 中的定义。把这一扩展描述为添加新的常量。验证 $delta$-规则的可靠性。

  用这一扩展在 #sf[ML] 中定义一个传值调用的不动点算子，其类型为
  $
    ((sans("any") -> sans("any")) -> sans("any") -> sans("any")) -> sans("any") -> sans("any")
  $
  不使用 `let rec` 或隐式递归类型（`-rectypes` 选项）。（关于不动点在 $lambda$-演算中或在带递归类型的
  #sf[ML] 中的定义，参见习题 7。）
]

== 类型可靠性

我们在假定 $delta$-归约可靠的前提下，证明带常量的 System #sf[F] 的类型可靠性。

证明的结构与简单类型 $lambda$-演算的情形相似，由主体归约和进展性得出。主体归约用到以下辅助引理：类型规则的反演（引理 13）、置换（引理 14）、弱化（引理 15）、表达式代换（引理 16）、类型代换（引理 17）以及定型的组合性（引理 18）。

#lemma(name: "类型规则的反演")[
  设 $Gamma tack M : tau$。
  #text(fill: luma(130))[
  - 若 $M$ 是变量 $x$，则 $x in dom(Gamma)$ 且 $Gamma(x) = tau$。
  - 若 $M$ 是 $lambda x : tau_0. M_1$，则 $tau$ 具有形式 $tau_0 -> tau_1$，且
    $Gamma, x : tau_0 tack M_1 : tau_1$。
  - 若 $M$ 是 $M_1 space M_2$，则对某个类型 $tau_2$ 有 $Gamma tack M_1 : tau_2 -> tau$ 且
    $Gamma tack M_2 : tau_2$。
  ]
  - 若 $M$ 是常量 $c$，则 $c in dom(Delta)$ 且 $Delta(c) = tau$#footnote[译注　原文误作 $Delta(x)$。]。
  - 若 $M$ 是 $M_1 space tau_2$，则 $tau$ 具有形式 $[alpha |-> tau_2] tau_1$，且
    $Gamma tack M_1 : forall alpha. tau_1$。
  - 若 $M$ 是 $Lambda alpha. M_1$，则 $tau$ 具有形式 $forall alpha. tau_1$，且 $Gamma, alpha tack M_1 : tau_1$。
]

#lemma(name: "置换")[
  若 $Gamma$ 和 $Gamma'$ 是良构的环境，且一个是另一个的置换，则 $Gamma tack M : tau$ 当且仅当 $Gamma' tack M : tau$#footnote[译注　原文“当且仅当”两侧都写作 $Gamma$。]。
]

#proof[
  形式上，证明是对 $M$ 进行归纳。关键在于观察到：当 $Gamma$ 和 $Gamma'$ 都良构且互为置换时，它们作为部分函数是等价的，_即_它们给出相同的绑定，并且可以以相同的方式扩展。
]

#lemma(name: "弱化")[
  若 $Gamma tack M : tau$ 且 $tack Gamma, Gamma'$，则 $Gamma, Gamma' tack M : tau$。
]

#proof[
  只需在 $Gamma'$ 为 $x : tau'$ 或 $alpha$ 时证明该引理，一般情形由对 $Gamma'$ 长度的归纳得出。对 $M$ 归纳即可同时证明这两种情形。证明与简单类型 $lambda$-演算的情形相似——只是情形更多。值抽象和类型抽象的情形要用到置换引理。更确切地说#footnote[译注　原文本证明中变量名多处混用（$x$/$y$、$M_1$/$M_2$、$alpha$/$beta$，常量情形中把 $c : tau$ 写作 $y : tau$，值抽象情形中把 $Gamma, y : tau_1$ 写作 $Gamma, y : tau$），译文已按上下文统一。]：

  _情形 $M$ 为 $y$_：由定型的反演，判断必定由规则 #rule-name("Var") 推出，因此 $y : tau$ 在 $Gamma$ 中，从而
  $y : tau$ 也在 $Gamma, Gamma'$ 中。于是可由规则 #rule-name("Var") 得出结论。

  _情形 $M$ 为 $c$_：由定型的反演，判断必定由规则 #rule-name("Cst") 推出，因此 $c : tau$ 在 $Delta$ 中，可由规则 #rule-name("Cst") 得出结论。

  _情形 $M$ 为 $lambda y : tau_1. M_1$_：_不失一般性_，我们可以选择与 $Gamma$ 和 $Gamma'$ 不相交的 $y$（*1*）。由定型的反演，判断必定由规则 #rule-name("Abs") 推出，因此 $Gamma, y : tau_1 tack M_1 : tau_2$，其中 $tau$ 为
  $tau_1 -> tau_2$。由于 $Gamma, y : tau_1$ 是良构的，由 (1)，$Gamma, y : tau_1, Gamma'$ 和
  $Gamma, Gamma', y : tau_1$ 都是良构的（*2*）。由归纳假设，有 $Gamma, y : tau_1, Gamma' tack M_1 : tau_2$。利用置换引理和 (2)，有 $Gamma, Gamma', y : tau_1 tack M_1 : tau_2$。由规则 #rule-name("Abs") 得出结论。

  _情形 $M$ 为 $Lambda beta. M_1$_：_不失一般性_，我们可以选择与 $Gamma$ 和 $Gamma'$ 不相交的 $beta$（*3*）。由定型的反演，判断必定由规则 #rule-name("Tabs") 推出，因此 $Gamma, beta tack M_1 : tau_1$，其中
  $forall beta. tau_1$ 等于 $tau$。由于 $Gamma, beta$ 是良构的，由 (3)，$Gamma, beta, Gamma'$ 和
  $Gamma, Gamma', beta$ 都是良构的（*4*）。由归纳假设，有 $Gamma, beta, Gamma' tack M_1 : tau_1$。我们用置换引理得到 $Gamma, Gamma', beta tack M_1 : tau_1$，再由规则 #rule-name("Tabs") 得出结论。

  _情形 $M$ 为 $M_1 space M_2$ 或 $M_1 space tau_1$_：由定型的反演，对前提应用归纳假设，再用
  #rule-name("App") 或 #rule-name("Tapp") 得出结论。
]

#lemma(name: "表达式代换，加强形式")[\
  若 $Gamma, x : tau_0, Gamma' tack M : tau$ 且 $Gamma tack M_0 : tau_0$，则
  $Gamma, Gamma' tack [x |-> M_0] M : tau$。
]

与简单类型 $lambda$-演算一样，我们用任意上下文 $Gamma'$ 加强了该引理。我们还把左侧推广为任意上下文 $Gamma$，并允许用任意表达式 $M_0$ 代入 $x$#footnote[译注　原文写作“任意表达式 $M$”。]，因为这并不会使证明复杂化（而且之后会用到更强的结果）。证明与简单类型 $lambda$-演算的证明相似，只是多了几种情形。#details("proof-expr-subst")

#exercise[写出证明的细节。]

#lemma(name: "类型代换，加强形式")[\
  若 $Gamma, alpha, Gamma' tack M : tau$ 且 $Gamma tack tau_0$，则 $Gamma, theta Gamma' tack theta M : theta tau$，其中 $theta$ 为 $[alpha |-> tau_0]$。
]

与表达式代换一样，我们加强了该引理，并把空环境推广为任意环境，因为这不会使证明复杂化，却能得到更强的结果。这个引理与表达式代换的引理相似。然而，代换还必须作用于环境 $Gamma'$ 和结果类型 $tau$，因为 $alpha$ 可能在其中自由出现。

证明是对 $M$ 进行归纳。有意思的情形是类型抽象和值抽象，这两种情形需要引理的加强形式，即右侧允许有任意类型上下文 $Gamma'$。之后证明就很直接了。#details("proof-type-subst")

#exercise[写出证明的细节。]

#lemma(name: "组合性")[
  若 $Gamma tack E[M] : tau$，则存在一个类型变量序列 $arrow(alpha)$ 和一个类型 $tau'$，使得
  $Gamma, arrow(alpha) tack M : tau'$，并且所有满足 $Gamma, arrow(alpha) tack M' : tau'$ 的 $M'$ 也满足
  $Gamma tack E[M'] : tau$。
]

#proof[
  证明是对 $E$ 进行情形分析。每种情形都很容易。与简单类型 $lambda$-演算的主要区别在于，类型抽象
  $Lambda alpha. E_0$ 的情形需要用类型变量扩展环境。
]

注意 $M'$ 是在用 $arrow(alpha)$ 扩展的上下文 $Gamma$ 中进行类型检查的，因为上下文 $E$ 中的洞可能位于类型抽象之下。我们用记号 $arrow(alpha)$ 表示（可能为空的）类型变量序列。

#theorem(name: "主体归约")[
  归约保持定型。\
  若 $Gamma tack M : tau$ 且 $M --> M'$，则 $Gamma tack M' : tau$。
]

证明是对 $M --> M'$ 的推导进行归纳。利用前面的引理以及 $delta$-归约的主体归约假设，证明是直接的。

#proof[
  对 $M --> M'$ 的推导进行归纳，再对 $Gamma tack M : tau$（*1*）的类型推导进行反演。

  _情形 $(lambda x : tau'. M_1) space V --> [x |-> V] M_1$_：由反演，(1) 的类型推导具有如下形式#footnote[译注　原文此情形标题中写作 $lambda x : tau_1. M_1$，而推导树中写作 $tau'$，译文统一为 $tau'$；下文原文称“值代换引理”（value-substitution Lemma），译文按实际所用的引理 16 译为“表达式代换引理”。]：
  #rules(rule(name: "App",
    rule(name: "Abs", $Gamma, x : tau' tack M_1 : tau #h(0.2em) bold((2))$,
      $Gamma tack (lambda x : tau'. M_1) : tau' -> tau$),
    $Gamma tack V : tau' #h(0.2em) bold((3))$,
    $Gamma tack (lambda x : tau'. M_1) space V : tau #h(0.2em) (1)$))
  把表达式代换引理（引理 16）应用于 (2) 和 (3) 即得到所需结果。

  _情形 $(Lambda alpha. V) space tau_0 --> [alpha |-> tau_0] V$_：由 (1) 的反演，有
  $Gamma, alpha tack V : tau_1$（*4*），其中 $tau$ 为 $[alpha |-> tau_0] tau_1$。把类型代换引理应用于 (4)，即得到所需结果 $Gamma tack [alpha |-> tau_0] V : tau$。

  _情形 $E[M_0] --> E[M'_0]$_：假设是 $M_0 --> M'_0$。设 $Gamma tack E[M_0] : tau$。由组合性，存在某个类型
  $tau_0$ 和类型变量序列 $arrow(alpha)$，使得 $Gamma, arrow(alpha) tack M_0 : tau_0$（*5*），并且对所有满足
  $Gamma, arrow(alpha) tack M'_0 : tau_0$ 的 $M'_0$，有 $Gamma tack E[M'_0] : tau$。因此只需证明
  $Gamma, arrow(alpha) tack M'_0 : tau_0$，而这由对 (5) 应用归纳假设得出。
]

值的分类引理是进展性的关键，需要稍作修改以处理多态类型和构造类型。由于允许在类型抽象之下求值，我们必须在任意类型变量集合 $arrow(alpha)$ 下、而不是在空上下文中陈述该引理。

#lemma(name: "分类")[
  设 $arrow(alpha) tack V : tau$。
  - 若 $tau$ 是箭头类型，则 $V$ 要么是函数，_要么是常量对值的部分应用。_
  - 若 $tau$ 是多态类型，则 $V$ 要么是对值的类型抽象，_要么是常量对类型的部分应用。_
  - 若 $tau$ 是构造类型，则 $V$ 是由构造子构造的值。

  把各个构造子按其关联的类型构造子分组，可以细化最后一种情形：若 $tau$ 最顶层的类型构造子是 #sf[G]，则 $V$ 是用某个
  #sf[G]-构造子构造的值。
]

证明与简单类型 $lambda$-演算的证明相似。

进展性重新陈述如下：

#theorem(name: "进展性，加强形式")[
  良类型、不可归约且没有自由项变量的项是值：若 $arrow(alpha) tack M : tau$ 且 $M arrow.r.not$，则 $M$ 是某个值 $V$。
]

该定理作了加强：类型上下文是类型变量序列 $arrow(alpha)$，而不是空环境。这样就可以通过对 $M$ 进行归纳和情形分析来证明它，主要依靠值的分类引理和 $delta$-归约的进展性假设。

#proof[
  对 $M$ 的类型推导进行归纳。设 $arrow(alpha) tack M : tau$ 且 $M$ 不可归约。

  _情形 $M$ 为 $x$_：这是不可能的，因为 $x$ 在 $arrow(alpha)$ 中不是良类型的。

  _情形 $M$ 为 $c$_：常量本身是值。若它是构造子，部分应用和完全应用都是值。若它是析构子，其元数大于零，故尚未完全应用。#footnote[译注　原文此情形仅作“此时 $M$ 是值（完全应用的构造子或部分应用的析构子），符合预期”；译文将括号中的说明展开为按构造子/析构子分别讨论，并补上了构造子的部分应用。]

  _情形 $M$ 为 $lambda x : tau. M_1$_：此时 $M$ 是一个值，符合预期。

  _情形 $M$ 为 $M_1 space M_2$_：此时 $arrow(alpha) tack M_1 : tau_2 -> tau$#footnote[译注　原文作 $arrow(alpha) tack M_1 : tau_2 -> tau_1$；按应用规则，结果类型应为 $tau$，故译文改正。]且 $arrow(alpha) tack M_2 : tau_2$。由于 $[thin] space M_2$ 是求值上下文，$M_1$ 不可归约。因此由归纳假设，$M_1$ 是一个值。由于 $M_1 space [thin]$ 此时也是求值上下文，$M_2$ 不可归约。因此由归纳假设，$M_2$ 也是一个值。由于应用 $M_1 space M_2$ 本身不能归约，$M_1$ 不是函数。由于它具有箭头类型，由分类引理，它是常量对值的部分应用。因此 $M$ 本身是常量对值的应用。由于它不能归约，由
  $delta$-规则的进展性假设，它不是析构子的完全应用。因此，它要么是构造子的完全应用，要么是常量对值的部分应用。两种情况下 $M$ 都是值。

  _情形 $M$ 为 $Lambda beta. M_1$_：此时 $arrow(alpha), beta tack M_1 : tau_1$。由于类型抽象是求值上下文，$M_1$ 不可归约。因此由归纳假设，$M_1$ 是一个值，$M$ 也是。

  _情形 $M$ 为 $M_1 space tau_1$_：此时 $arrow(alpha) tack M_1 : forall alpha. tau_2$，且 $tau$ 等于
  $[alpha |-> tau_1] tau_2$。由于类型应用是求值上下文，$M_1$ 不可归约。因此由归纳假设，$M_1$ 是一个值。由于 $M$
  不可归约，$M_1$ 不是类型抽象。由于 $M_1$ 具有多态类型，由分类引理，$M_1$ 是常量 $c$ 对类型的部分应用（因为它不是类型抽象），从而 $M$ 本身也是常量 $c$ 对类型的应用。若 $c$ 是构造子，$M$ 是值；若 $c$ 是析构子，由 $delta$-规则的进展性，它的完全应用可以归约，所以 $M$ 只能是部分应用，同样是值#footnote[译注　原文此处将“构造子”写成了“析构子”。]。
]

#theorem(name: "规范化")[在纯 System #sf[F] 中，归约总会终止。]

这对任意归约都成立，而不仅仅对传值调用归约成立。这是一个困难的证明，它推广了简单类型 $lambda$-演算的证明方法。它源自 Girard (1972)（另见 Girard et al. (1990)）。

== 类型擦除语义

前面给出的是 System #sf[F] 的显式类型变体。本节验证其语义允许擦除类型。因此，System #sf[F] 有一个隐式类型的表述。

=== 隐式类型 System #sf[F]

System #sf[F] 的隐式类型版本可以如下定义。项的语法和动态语义沿用带常量的无类型 $lambda$-演算。我们只接受其中能由 #sf[F] 中的良类型项经类型擦除得到的项。

我们用 $ceil(sans(F))$ 表示隐式类型项的集合，用 #sf[F] 表示显式类型项的集合。我们用字母 $a$、$v$ 和 $e$ 表示隐式类型的项、值和求值上下文，沿用无类型 $lambda$-演算的记号。

#fig(caption: [隐式类型 System #sf[F] 的类型规则。#footnote[译注　原文图题误作“explicitly-typed”（显式类型）；图中规则作用于无标注项，应为隐式类型。]])[
  #rules(
    rule(name: "iF-Var", $Gamma tack x : Gamma(x)$),
    rule(name: "iF-Cst", $Gamma tack c : Delta(c)$),
    rule(name: "iF-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "iF-App", $Gamma tack a_1 : tau_2 -> tau_1$, $Gamma tack a_2 : tau_2$,
      $Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "iF-Tabs", $Gamma, alpha tack a : tau$, $Gamma tack a : forall alpha. tau$),
    rule(name: "iF-Tapp", $Gamma tack a : forall alpha. tau$, $Gamma tack a : [alpha |-> tau_0] tau$),
  )
] <fig-if>

项的集合也可以用直接作用于无标注项的类型规则来刻画。它们是把 #sf[F] 的类型规则中项里的类型信息全部去掉而得到的，列于#ref(<fig-if>)。我们用前缀 #rule-name("iF-") 把它们与显式 System #sf[F] 的类型规则区分开来。

不出所料，由于擦除了项中的类型信息，引入和消去全称量词的规则不再是语法制导的。

#remark[
  注意，在规则 #rule-name("iF-Tabs") 的前提中显式引入变量 $alpha$，由于关于类型环境构成的假设，隐含了一个附加条件
  $alpha fresh Gamma$。#footnote[译注　本注记中原文两处称规则 Tabs，下文又称 Tabs-Bis；所指实为#ref(<fig-if>)中的隐式类型规则，译文统一写作 #rule-name("iF-Tabs") 与 #rule-name("iF-Tabs-Bis")。]

  在隐式类型 System #sf[F] 中，就像在 #sf[ML] 中一样，在类型上下文中引入类型变量这一步常常是隐式的。（在
  System #sf[F] 的某些扩展中，类型变量可能带有 kind 或界，必须显式引入。）如果省略类型变量的显式声明，就需要在规则
  #rule-name("iF-Tabs") 上加一个显式的附加条件，如下所示：
  #rules(rule(name: "iF-Tabs-Bis", $Gamma tack a : tau$, text(fill: blue, $alpha fresh Gamma$),
    $Gamma tack a : forall alpha. tau$))
  省略这一附加条件会导致_不可靠_。下面第一棵推导树为任意类型间的强制转换（#sf[OCaml] 中的 `Obj.magic`）定型。第二棵树在显式类型系统中给出了相应的推导，错误出在使用了非良构的上下文。记 $Gamma_0 = alpha_1, alpha_2$，$N = (Lambda alpha_1. x) space alpha_2$。#footnote[译注　原文第二棵树省略了项中的类型抽象和类型应用，且颠倒了结论中 $x$ 和 $alpha_1$ 的位置。这里补全了显式项和外层类型变量的上下文（引入 $Gamma_0$ 与 $N$），并把两棵树根部的规则名（原文分别为 iF-Tabs-Bis 与 Tabs）加上上标 2，表示连用两次。原文此句作“下面左侧是一个类型强制转换（#sf[OCaml] 中的 _Obj.magic_）的类型推导，它等价于使用非良构的上下文（右侧）”，译文按两棵树的内容改写。]
  #rules(
    rule(name: [iF-Tabs-Bis#super[2]],
      rule(name: "iF-Abs",
        rule(name: "iF-Tapp",
          rule(name: "Broken iF-Tabs",
            rule(name: "iF-Var", [], $x : alpha_1 tack x : alpha_1$),
            $x : alpha_1 tack x : forall alpha_1. alpha_1$),
          $x : alpha_1 tack x : alpha_2$),
        $emptyset tack lambda x. x : alpha_1 -> alpha_2$),
      $emptyset tack lambda x. x : forall alpha_1. forall alpha_2. alpha_1 -> alpha_2$),
    rule(name: [Tabs#super[2]],
      rule(name: "Abs",
        rule(name: "Tapp",
          rule(name: "Broken Tabs",
            rule(name: "Broken Var", [], $Gamma_0, x : alpha_1, alpha_1 tack x : alpha_1$),
            $Gamma_0, x : alpha_1 tack Lambda alpha_1. x : forall alpha_1. alpha_1$),
          $Gamma_0, x : alpha_1 tack N : alpha_2$),
        $Gamma_0 tack lambda x : alpha_1. N : alpha_1 -> alpha_2$),
      $emptyset tack Lambda alpha_1. Lambda alpha_2. lambda x : alpha_1. N : forall alpha_1. forall alpha_2. alpha_1 -> alpha_2$),
  )
  一个有用的直觉是：判断 $Gamma tack a : tau$ 对应于逻辑断言 $forall macron(alpha). (Gamma => (a : tau))$，其中
  $macron(alpha)$ 是该判断的自由类型变量，以任意顺序排列。按这种观点，#rule-name("iF-Tabs-Bis") 对应于公理：
  #tagged([若 $alpha fresh P$], $forall alpha. (P => Q) quad equiv quad P => (forall alpha. Q)$)
  没有附加条件时，这一等价显然不成立。
]

下面的引理说明 $ceil(sans(F))$ 的两种定义——或者等价地，隐式类型 System #sf[F] 与显式类型 System #sf[F] 的两个类型系统——是一致的。证明是直接的。

#lemma[
  在隐式类型 System #sf[F] 中 $Gamma tack a : tau$，当且仅当存在一个擦除为 $a$ 的显式类型表达式 $M$ 使得
  $Gamma tack M : tau$。
]

例如，令 $a_0 = lambda f x y. (f space x, f space y)$，这是 $ceil(sans(F))$ 中的一个项。一个带有显式类型抽象和标注的版本是：
$
  #text(fill: blue, $Lambda alpha_1. Lambda alpha_2.$) lambda f : #text(fill: blue, $alpha_1 -> alpha_2$). lambda x : #text(fill: blue, $alpha_1$). lambda y : #text(fill: blue, $alpha_1$). (f space x, f space y)
$
不出所料，这个项具有多态类型：
$
  tau_1 eq.delta #text(fill: blue, $forall alpha_1. forall alpha_2.$) (alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2
$
也许更令人惊讶的是，这个无类型项还可以用另一种方式加上标注：
$
  #text(fill: blue, $Lambda alpha_1. Lambda alpha_2.$) lambda f : #text(fill: blue, $forall alpha. alpha -> alpha$). lambda x : #text(fill: blue, $alpha_1$). lambda y : #text(fill: blue, $alpha_2$). (f space #text(fill: blue, $alpha_1$) space x, f space #text(fill: blue, $alpha_2$) space y)
$
这个项具有多态类型：
$
  tau_2 eq.delta forall alpha_1. forall alpha_2. (#text(fill: blue, $forall alpha. alpha -> alpha$)) -> alpha_1 -> alpha_2 -> alpha_1 times alpha_2
$
这就引出一个问题：两个类型 $tau_1$ 和 $tau_2$ 哪一个更一般？类型 $tau_1$ 要求第二和第三个参数具有共同的类型，而类型 $tau_2$ 要求第一个参数是多态的。

#exercise(id: "distrib", name: "序对映射的两个不可比类型")[
  找出两个项 $a_1$ 和 $a_2$，使得 $a_1$ 具有类型 $tau_1$ 但不具有类型 $tau_2$，而 $a_2$ 则相反。（只需给出项
  $a_1$ 和 $a_2$，不必证明它们各自具有或不具有相应的类型。）
]

这表明两个类型不可比较，即_任何一个都不能是另一个的实例_#footnote[译注　习题 30 的原标题为“Distrib pair, disjoint types”（序对分配，不相交的类型），但项 $a_0$ 同时具有这两个类型，二者并非不相交，故译文改题为“序对映射的两个不可比类型”；习题 31 的原标题“Distrib pair in $F^omega$”相应译为“$sans(F)^omega$ 中的序对映射”。]。

直观上，可以在语义上把一个闭类型看作（_即_解释为）该类型的项的集合，把实例关系看作类型之间的包含关系。按照这一观点，$tau_1$ 和 $tau_2$ 确实是不可比较的。这并不意味着 $a_0$ 没有主类型：可能存在一个类型 $tau_0$，它包含 $a_0$，并且包含于 $tau_1$ 和 $tau_2$（的解释）的交集之中。事实上，在 System $sans(F)^omega$ 这样更丰富的系统中就可以做到这一点。

#exercise(id: "distrib-fw", name: [$sans(F)^omega$ 中的序对映射])[
  仅当你了解 System $sans(F)^omega$ 时：在 System $sans(F)^omega$ 中为 $a_0$ 找一个比 $tau_1$ 和 $tau_2$ 都更一般的类型 $tau_0$，_即_由它可以通过规则 #rule-name("Inst-Gen") 得到 $tau_1$ 和 $tau_2$。
]

=== 类型实例 <gloss-retyping-context>

为了进行形式推理，我们必须首先定义 $tau_2$ 是 $tau_1$ 的一个_实例_——或者等价地，$tau_1$ _比 $tau_2$ 更一般_——是什么意思。可以有多种定义。在 System #sf[F] 中，_是一个实例_通常由如下规则定义：
#rules(rule(name: "Inst-Gen", $arrow(beta) fresh forall arrow(alpha). tau$,
  $forall arrow(alpha). tau <= forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$))
注意 $arrow(alpha)$ 和 $arrow(beta)$ 代表（可能为空的）类型变量序列。可以证明，若 $tau_1 <= tau_2$，则任何具有类型 $tau_1$ 的项也具有类型 $tau_2$；也就是说，在隐式类型版本中如下规则是_可容许的_#footnote[如果添加一条规则不改变判断的有效性，则称该规则是_可容许的_。也就是说，它可能只是为已经有效的判断提供更多推导。]：
#rules(rule(name: "Sub", $Gamma tack a : tau_1$, $tau_1 <= tau_2$, $Gamma tack a : tau_2$))
也许令人惊讶，在我们对 System #sf[F] 的表述中，该规则并不是_可推导的_#footnote[如果一条规则可以被具有相同前提和结论的一棵子推导树所替代，则称该规则是_可推导的_。]。尽管我们有如下推导，
#rules(rule(name: [Gen#super[$*$]],
  rule(name: [Inst#super[$*$]], $Gamma, arrow(beta) tack a : forall arrow(alpha). tau$,
    $Gamma, arrow(beta) tack a : [arrow(alpha) |-> arrow(tau)] tau$),
  $Gamma tack a : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$))
但前提 $Gamma, arrow(beta) tack a : forall arrow(alpha). tau$ 只能通过应用弱化，由假设 $Gamma tack a : forall arrow(alpha). tau$ 得到（可以先重命名约束变量，使 $arrow(beta)$ 对 $Gamma$ 也新鲜，从而保证扩展后的环境良构）。否则，若不先弱化而仅在 $Gamma$ 中实例化，所用类型 $arrow(tau)$ 未必像规则 #rule-name("Inst") 所要求的那样良构，因为它们可能含有 $arrow(beta)$ 中的变量。#footnote[译注　原文把环境的良构性归于规则 #rule-name("Gen")（实为 #rule-name("Inst-Gen")）的附加条件 $arrow(beta) fresh forall arrow(alpha). tau$，此处补上对 $Gamma$ 取新鲜变量的要求，正如下文的条件 (6) 所示；后句要求 $arrow(tau)$ 良构的规则原文亦误作 #rule-name("Gen")，实为实例化规则 #rule-name("Inst")，译文已改正。]

然而，在一个不在 $Gamma$ 中显式引入类型变量的 System #sf[F] 版本中，_类型_变量的弱化会是内建的、隐式的，规则
#rule-name("Sub") 就会变成可推导的。（这表明可推导性的概念有些脆弱，因为它依赖于规则的表述方式。）

我们也可能想知道实例关系在显式类型 System #sf[F] 中的对应物是什么。设 $Gamma tack M : tau_1$ 且
$tau_1 <= tau_2$。我们如何把 $M$ 看作具有类型 $tau_2$？由于显式类型的项具有唯一类型，类型为 $tau_1$ 的项 $M$
本身不能同时具有类型 $tau_2$。然而，我们可以用一个 _retyping context_ 包裹 $M$，把类型为 $tau_1$ 的项变换为类型为
$tau_2$ 的项。由于 $tau_1 <= tau_2$，类型 $tau_1$ 和 $tau_2$ 必定分别具有形式 $forall arrow(alpha). tau$ 和
$forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$，其中 $arrow(beta) fresh forall arrow(alpha). tau$。_不失一般性_，我们可以假定 $arrow(beta) fresh Gamma$ (6)，因为通过对约束变量 $arrow(beta)$ 重命名总能满足这一点。于是我们有左侧的伪推导（其中弱化引理被用作伪类型规则 #rule-name("Weakening")），它可以缩写为右侧给出的可容许类型规则 #rule-name("Sub")。
#align(center, grid(columns: 3, column-gutter: 1.5em, align: horizon,
  rule(name: [Tabs#super[$*$]],
    rule(name: [Tapp#super[$*$]],
      rule(name: "Weakening", $Gamma tack M : forall arrow(alpha). tau$,
        rule(name: $(6)$, $arrow(beta) fresh forall arrow(alpha). tau$, $arrow(beta) fresh Gamma$),
        $Gamma, arrow(beta) tack M : forall arrow(alpha). tau$),
      $Gamma, arrow(beta) tack M space arrow(tau) : [arrow(alpha) |-> arrow(tau)] tau$),
    $Gamma tack Lambda arrow(beta). M space arrow(tau) : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$),
  $lr(#box(height: 2.6cm) \})$,
  [可容许规则：
    #v(0.5em)
    #rule(name: "Sub", $Gamma tack M : forall arrow(alpha). tau$,
      text(fill: blue, $arrow(beta) fresh forall arrow(alpha). tau$),
      $Gamma tack Lambda arrow(beta). M space arrow(tau) : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$)],
))
在 #sf[F] 中，我们更愿意把子类型写成判断 $Gamma tack tau_1 <= tau_2$ 而不是二元关系 $tau_1 <= tau_2$，同时表示
$Gamma tack tau_1$ 和 $Gamma tack tau_2$，从而同时跟踪类型的良构性。

在前面的例子中，子类型判断 $Gamma tack tau_1 <= tau_2$ 由包裹上下文 $Lambda arrow(beta). [thin] space arrow(tau)$
见证。由于这个上下文只由类型抽象和类型应用组成，它只改变放入洞中的项的类型而不改变其行为，因此称为 _retyping context_。更一般地，我们可以允许在表达式外面任意包裹类型抽象和类型应用。与例子中一样，它们永远不改变类型擦除。因此 retyping context 由如下文法定义：
$ cal(R) ::= [thin] | Lambda alpha. cal(R) | cal(R) space tau $
（注意这里的 retyping context 可以任意深，这与前面定义的单结点求值上下文 $E$ 不同。）

我们也可以为 retyping context 定义类型判断 $Gamma tack cal(R)[tau_1] : tau_2$：当 $x$ 对 $Gamma$ 和 $cal(R)$ 都新鲜#footnote[译注　原文仅要求“$x$ 不出现在 $cal(R)$ 中”；译文补上了对 $Gamma$ 新鲜的条件，以保证 $Gamma, x : tau_1$ 良构。]时，令此判断等价于 $Gamma, x : tau_1 tack cal(R)[x] : tau_2$。也可以用原始类型规则直接定义这个判断。由定型的组合性可得_若 $Gamma tack M : tau_1$ 且 $Gamma tack cal(R)[tau_1] : tau_2$，则 $Gamma tack cal(R)[M] : tau_2$。_

现在我们可以基于 retyping context 给出子类型的另一个等价定义：$Gamma tack tau_1 <= tau_2$ _当且仅当存在一个 retyping context
$cal(R)$ 使得 $Gamma tack cal(R)[tau_1] : tau_2$。_

注意 retyping context（_例如_类型实例）只能改变最外层的多态。特别地，它们不能削弱函数的结果类型，也不能加强其参数的类型。

=== System $sans(F)_eta$ 中的 type containment <gloss-type-containment>

Type containment 是 Mitchell (1988) 引入的另一种更有表达力的语法实例概念，它还能变换类型的内部结构。它可以用如下规则在语法上定义：
#rules(
  rule(name: "Inst-Gen", $arrow(beta) fresh forall arrow(alpha). tau$,
    $forall arrow(alpha). tau <= forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$),
  rule(name: "Distributivity",
    $forall alpha. (tau_1 -> tau_2) <= (forall alpha. tau_1) -> (forall alpha. tau_2)$),
  rule(name: "Congruence-→", $tau_2 <= tau_1$, $tau'_1 <= tau'_2$,
    $tau_1 -> tau'_1 <= tau_2 -> tau'_2$),
)
#rules(
  rule(name: "Congruence-∀", $tau_1 <= tau_2$, $forall alpha. tau_1 <= forall alpha. tau_2$),
  rule(name: "Transitivity", $tau_1 <= tau_2$, $tau_2 <= tau_3$, $tau_1 <= tau_3$),
)
有了这个更大的实例关系，规则 #rule-name("Sub") 就不再是可容许的——因为它允许对更多的项定型。不过，它仍然是可靠的。也就是说，把规则 #rule-name("Sub") 作为原始类型规则加入并不破坏类型可靠性。得到的类型系统称为 System $sans(F)_eta$，因为它也是
System #sf[F] 在 $eta$-展开下的闭包；也就是说，一个项属于 System $sans(F)_eta$ 当且仅当它是 System #sf[F] 中某个项的 $eta$-变换。

#exercise(id: "containment")[
  1) 证明当 $alpha in.not ftv(tau)$ 时 $forall alpha. tau equiv tau$。2) 证明规则 #rule-name("Distributivity")
  可以替换为较弱的规则：
  #rules(rule(name: "Distrib-Right", $alpha in.not ftv(tau_1)$,
    $forall alpha. (tau_1 -> tau_2) <= tau_1 -> (forall alpha. tau_2)$))
]

人们可能会问，System $sans(F)_eta$ 给 System #sf[F] 带来了什么新东西。考虑 $ceil(sans(F))$ 中的恒等函数
_id_；它具有类型 $tau_(italic("id")) eq.delta forall alpha. alpha -> alpha$#footnote[译注　原文未定义记号 $tau_(italic("id"))$，只在下面的式子中直接使用；译文在此处补出其定义。]，但也具有许多其他不可比较的类型。例如，它具有类型
$(forall alpha. alpha) -> forall alpha. alpha -> alpha$——尽管这一类型的函数永远无法被应用，因为不存在类型为
$forall alpha. alpha$ 的值可以作为参数传入；它还具有更有意思的类型
$forall alpha. (forall alpha. alpha -> alpha) -> (alpha -> alpha)$。这些类型在 $ceil(sans(F))$ 中不可比较，但在
System $sans(F)_eta$ 中变得可比较。例如，在 System $sans(F)_eta$ 中，我们有：
$
  tau_(italic("id")) <= mat(delim: "(",
    (forall alpha. alpha) -> (forall alpha. alpha), <=, (forall alpha. alpha) -> tau_(italic("id"));
    forall beta. (beta -> beta) -> (beta -> beta), <=, forall beta. tau_(italic("id")) -> (beta -> beta))
  <= forall beta. (forall alpha. alpha) -> (beta -> beta)
$
类型 $forall alpha. alpha -> alpha$ 实际上是 _id_ 在 System $sans(F)_eta$ 中的主类型。类似地，下面定义的函数 _ch_
在 System $sans(F)_eta$ 中有主类型：
$
  italic("ch") quad eq.delta quad lambda x. lambda y. sans("if") space M space sans("then") space x space sans("else") space y
  quad : quad forall beta. beta -> beta -> beta
$
然而，许多表达式在 System $sans(F)_eta$ 中仍没有最一般的类型。为了看清困难所在，考虑 _ch_ 对 _id_ 的应用 _chid_。它如何被定型？如果我们保持 _id_ 为多态，那么 _chid_ 的类型为
$(forall alpha. alpha -> alpha) -> (forall alpha. alpha -> alpha)$，记为 $tau_1$；反之，如果我们实例化 _id_，那么
_chid_ 的类型为 $forall alpha. (alpha -> alpha) -> (alpha -> alpha)$，记为 $tau_2$——就像在 #sf[ML] 中类型模式在使用时自动被实例化那样。这两个类型在 System #sf[F] 中不可比较。尽管在 System $sans(F)_eta$ 中有 $tau_2 <= tau_1$#footnote[译注　原文误作 $tau_1 <= tau_2$。由 #rule-name("Distributivity") 可得 $tau_2 <= tau_1$，下面的强制转换上下文也正是由类型 $tau_2$ 构造出类型 $tau_1$；反方向因参数位置的逆变而不成立。]
（由强制转换上下文
$lambda x : forall alpha. alpha -> alpha. Lambda alpha. ([tau_2] space alpha) space (x space alpha)$ 见证），因而可以赋予 _chid_ 类型 $tau_2$ 并仍以类型 $tau_1$ 使用它，但这只是碰巧如此，并非一般规律：如果把 _ch_ 换成在三个参数间选择的 $italic("ch")_3$，那么 $italic("ch")_3 space italic("id")$ 在 System $sans(F)_eta$ 中就没有主类型。

System $sans(F)_eta$ 通过丰富 System #sf[F] 的类型实例关系来增强其表达力——而不修改类型语言（以及除
#rule-name("Sub") 之外的其他类型规则）。

为了得到更多的主类型，Le Botlan 和 Rémy (2009) 建议用一种新的量化形式 $forall alpha >= tau_1. tau_2$ 来丰富类型语言，直观上表示当 $tau$ 取遍 $tau_1$ 的实例时，类型 $[alpha |-> tau] tau_2$ 组成的集合。这把实例关系内化到了类型语言之中。这使得可以赋予 _chid_ 类型 $forall (beta >= forall alpha. alpha -> alpha). beta -> beta$，并通过为
$beta$ 选取 $forall alpha. alpha -> alpha$ 的特定实例，恢复出
$(forall alpha. alpha -> alpha) -> (forall alpha. alpha -> alpha)$ 和
$forall alpha. (alpha -> alpha) -> (alpha -> alpha)$。与 System $sans(F)_eta$ 不同，这一方法对更一般的
$italic("ch")_3 space italic("id")$ 例子也同样适用。

语言 #sf[MLF] 是为部分类型重建而设计的，其中程序带有部分标注。用户只需提供被多态地使用的函数参数的类型。类型系统的设计原则是：隐式地利用已有的多态，但从不猜测多态。可用的多态要么来自 #sf[ML] 中那样的类型泛化，要么来自用户提供的类型标注。每个表达式都有一个主类型——这是相对于给定的类型标注而言的。详见 Le Botlan and Rémy (2009) 与 Rémy and Yakobowski (2008)。

=== Principal typing 的定义 <gloss-principal-typing>

这里，表达式 $M$ 的一个 typing 是使 $Gamma tack M : tau$ 成立的一对 $(Gamma, tau)$。理想情况下，一个类型系统应当满足 _principal typings property_（Wells, 2002）：
#block(inset: (left: 2em, right: 2em))[
  _每个良类型的项 $M$ 都有一个 principal typing，其实例恰好是 $M$ 的所有 typings。_
]
这一性质是否成立取决于_实例_的定义。实例关系越宽松，就越有希望拥有 principal typing。

我们之前考虑的实例关系都是在语法上定义的。如果在某个语法实例定义下不存在 principal typing，可能只是因为实例关系选得不好。为了避免任意性，Wells (2002) 从_语义_角度给出了实例的定义。他指出，一旦类型系统固定下来，就可以事后定义一个最宽松的实例概念：
#block(inset: (left: 2em, right: 2em))[
  _一个 typing $theta_1$ 比另一个 typing $theta_2$ 更一般，当且仅当每个具有 $theta_1$ 的项也具有 $theta_2$。_
]
这是范围最广的合理定义。按此定义，$<=$ 是使子类型规则可容许的最大关系。

这一定义可以用来证明一个系统在_任何_合理的“实例”定义下都_没有_ principal typing。那么，哪些系统有 principal typing 呢？在基于代换的实例概念下，_简单类型
$lambda$-演算具有 principal typing_（见类型推断一讲）。Wells (2002) 证明了 _System #sf[F] 和
System $sans(F)_eta$ 都没有 principal typing_。更早时已经证明了 _System $sans(F)_eta$ 的实例关系是不可判定的_（Wells, 1995;
Tiuryn and Urzyczyn, 2002），以及 _System #sf[F] 和 System $sans(F)_eta$ 的类型推断都是不可判定的_（Wells, 1999）。

不过也有一些正面的结果。某些_交类型_系统具有 principal typing（Wells, 2002）——但它们非常复杂，尚未在实践中得到应用。

一个较弱的性质是具有_主类型_：给定环境 $Gamma$ 和表达式 $M$，是否存在 $M$ 在 $Gamma$ 中的一个类型 $tau$，使得
$M$ 在 $Gamma$ 中的所有其他类型都是 $tau$ 的实例？Damas 和 Milner 的类型系统（接下来介绍）没有 _principal typing_，但它有
_主类型_和_可判定的类型推断_。

=== 隐式类型 System #sf[F] 的类型可靠性 <gloss-retyping-fn>

主体归约和进展性蕴涵 System #sf[F] _显式_类型版本的可靠性。那_隐式_类型版本呢？我们能否复用显式类型版本的可靠性证明？我们能否把主体归约和进展性从 #sf[F] 拉回到 $ceil(sans(F))$？

对于进展性，给定 $ceil(sans(F))$ 中一个良类型且不含自由项变量#footnote[译注　“且不含自由项变量”为译者所加，原文仅作“良类型的项 $a$”。]的项 $a$，我们能否在 #sf[F] 中找到一个擦除为 $a$ 的项 $M$，使得 $M$
是值或可以归约，从而断定 $a$ 是值或可以归约？对于主体归约，给定 $ceil(sans(F))$ 中一个类型为 $tau$ 且归约到 $a_2$
的项 $a_1$，我们能否在 #sf[F] 中找到一个擦除为 $a_1$ 的项 $M_1$，并证明 $M_1$ 归约到一个擦除为 $a_2$ 的项 $M_2$，从而断定 $a_2$ 也具有类型 $tau$？这两种推理都需要_类型擦除_的语义。我们曾声称显式类型
System #sf[F] 具有擦除语义，现在就来验证这一点。

与简单类型 $lambda$-演算不同的是：显式类型项上的类型应用归约在类型擦除后消失了，因此两种归约不可能_完全_一致。形式化这一点的方法是把归约步骤分为两类：对应于 $beta$ 或 $delta$ 规则、必须被类型擦除保持的 $beta delta$-步骤；以及对应于类型应用归约、在类型擦除中消失的 $iota$-步骤。这可以总结为下图：
#align(center, diagram(13.5, 2.6,
  dnode(0.3, 0.6, $M_0$), dnode(1.6, 0.6, $M'_0$), dnode(2.9, 0.6, $M_1$),
  darrow(0.65, 0.6, 1.25, 0.6, paint: blue, dash: "dashed", label: text(fill: blue, $*$)),
  dnode(0.95, 0.95, text(fill: blue, $iota$)),
  darrow(1.95, 0.6, 2.6, 0.6, paint: red, label: none), dnode(2.3, 0.95, $beta delta$),
  dnode(0.8, 2.0, $a_0$), dnode(3.6, 2.0, $a_1$),
  darrow(0.45, 0.85, 0.75, 1.75, paint: red, dash: "dotted"),
  darrow(1.75, 0.85, 0.95, 1.75, paint: red, dash: "dotted"),
  darrow(3.05, 0.85, 3.5, 1.75, paint: red, dash: "dotted"),
  darrow(1.1, 2.0, 3.3, 2.0, paint: red), dnode(2.2, 2.35, $beta delta$),
  dnode(3.75, 1.5, $dots$),
  dnode(4.3, 0.6, $M_j$), dnode(5.6, 0.6, $M'_j$), dnode(6.9, 0.6, $M_(j+1)$),
  darrow(4.65, 0.6, 5.25, 0.6, paint: blue, dash: "dashed", label: text(fill: blue, $*$)),
  dnode(4.95, 0.95, text(fill: blue, $iota$)),
  darrow(5.95, 0.6, 6.5, 0.6, paint: red), dnode(6.25, 0.95, $beta delta$),
  dnode(4.6, 2.0, $a_j$), dnode(7.8, 2.0, $a_(j+1)$),
  darrow(4.4, 0.85, 4.55, 1.75, paint: red, dash: "dotted"),
  darrow(5.7, 0.85, 4.8, 1.75, paint: red, dash: "dotted"),
  darrow(7.0, 0.85, 7.6, 1.75, paint: red, dash: "dotted"),
  darrow(4.9, 2.0, 7.4, 2.0, paint: red), dnode(6.2, 2.35, $beta delta$),
  dnode(8.2, 1.5, $dots$),
  dnode(9.0, 0.6, $M_n$), dnode(10.5, 0.6, $V$),
  darrow(9.35, 0.6, 10.25, 0.6, paint: blue, dash: "dashed", label: text(fill: blue, $*$)),
  dnode(9.8, 0.95, text(fill: blue, $iota$)),
  darrow(10.8, 0.6, 11.8, 0.6, paint: red), dnode(11.3, 0.6, $slash$),
  dnode(9.6, 2.0, $a_n = v$),
  darrow(9.1, 0.85, 9.4, 1.75, paint: red, dash: "dotted"),
  darrow(10.4, 0.85, 9.9, 1.75, paint: red, dash: "dotted"),
  darrow(10.3, 2.0, 11.8, 2.0, paint: red), dnode(11.1, 2.0, $slash$),
))

我们称这两种归约_在忽略 $iota$-步骤时构成双模拟_。双模拟可以分解为正向模拟和逆向模拟。

#lemma(name: "正向模拟")[
  忽略 $iota$-步骤时，$ceil(sans(F))$ 中的归约可以模拟 #sf[F] 中的归约。设 $Gamma tack M : tau$。则：\
  1) 若 $M -->_iota M'$，则 $ceil(M) = ceil(M')$\
  2) 若 $M -->_(beta delta) M'$，则 $ceil(M) -->_(beta delta) ceil(M')$
]

逆方向更难陈述，因为类型擦除不是双射：通常有许多 #sf[F] 中的表达式，其类型擦除是 $ceil(sans(F))$ 中同一个给定表达式。

#lemma(name: "逆向模拟")[
  设 $Gamma tack M : tau$ 且 $ceil(M) --> a$。则存在项 $M'$ 使得 $M -->_iota^* -->_(beta delta) M'$ 且
  $ceil(M') = a$。
]

当然，只有当 $delta$-规则本身不依赖于类型信息时，语义才可能是类型擦除的。首先，我们需要 $delta$-归约在类型擦除上有定义。我们可以针对 $delta$-归约的一些具体例子直接证明该定理。

然而，为了避免多次重复同样的推理，最好保持 $delta$-归约的抽象性。于是我们必须假定：对单独的 $delta$-归约而言，类型擦除建立了一个双模拟。

#[*关于 $delta$ 的假设。*] 我们假定，对任何形如 $d space tau_1 dots space tau_j space V_1 dots space V_k$ 且使
$Gamma tack M : tau$ 成立的显式类型项 $M$，下面两条性质都成立：

#block(inset: (left: 1.5em))[
  _（双模拟的正向条件）_若 $M -->_delta M'$，则 $ceil(M) -->_delta ceil(M')$。

  _（双模拟的逆向条件）_若 $ceil(M) -->_delta a$，则存在 $M'$ 使得 $M -->_delta M'$ 且 $a$ 是 $M'$ 的类型擦除。
]

在大多数情况下，关于 $delta$-归约的假设很容易检查。不过要注意，一般而言，无类型项上的 $delta$-归约比有类型项上
$delta$-归约的投影更大，因为它按值的形状进行模式匹配而忽略类型。然而，如果我们把 $delta$-归约限制在隐式类型的项上，它通常就与显式类型项归约的投影一致。

#exercise(id: "pairs-bisim")[
  考虑习题 24（第 #pref("ex-pairs-cst") 页）中带序对的显式类型 System #sf[F]。在无类型 $lambda$-演算中添加序对。证明无类型
  $lambda$-演算中的 $delta$-归约关系严格包含#footnote[译注　原文作“更大”（larger）。]显式类型演算中 $delta$-归约在类型擦除下的像。验证类型擦除对 $delta$-归约是一个双模拟。
]

正向模拟（引理 21）的建立是直接的。#details("proof-direct-sim")

逆向模拟要微妙一些，因为一个给定的类型擦除可能有许多原像。我们借助几个简单的辅助引理使证明更清晰。

#lemma[\
  (1) 擦除为 $macron(e)[a]$ 的项具有形式 $macron(E)[M]$，其中 $ceil(macron(E))$ 是 $macron(e)$，$ceil(M)$ 是
  $a$；此外，我们可以假定 $M$ 不以类型抽象或类型应用开头。

  (2) 若 $macron(E)$ 擦除为空上下文，则 $macron(E)$ 是一个 retyping context $cal(R)$。

  (3) 若 $cal(R)[M]$ 处于 $iota$-范式，则 $cal(R)$ 具有形式 $Lambda arrow(alpha). [thin] space arrow(tau)$。
]

主要的辅助引理是：

#lemma(name: "类型擦除的反演")[
  设 $ceil(M) = a$
  - 若 $a$ 是 $x$，则 $M$ 具有形式 $cal(R)[x]$
  - 若 $a$ 是 $c$，则 $M$ 具有形式 $cal(R)[c]$
  - 若 $a$ 是 $lambda x. a_1$，则 $M$ 具有形式 $cal(R)[lambda x : tau. M_1]$，且 $ceil(M_1) = a_1$
  - 若 $a$ 是 $a_1 space a_2$，则 $M$ 具有形式 $cal(R)[M_1 space M_2]$，且 $ceil(M_i) = a_i$
]

证明是对 $M$ 进行归纳。

#lemma(name: "良类型值的类型擦除反演")[
  设 $Gamma tack M : tau$ 且 $M$ 是 $iota$-范式。若 $ceil(M)$ 是一个值 $v$，则 $M$ 是一个值 $V$。此外，
  - 若 $v$ 是 $lambda x. a_1$，则 $V$ 是 $Lambda arrow(alpha). lambda x : tau_0. M_1$，其中 $tau_0$ 是参数的类型，且 $ceil(M_1) = a_1$。#footnote[译注　原文作 $Lambda arrow(alpha). lambda x : tau. M_1$；为避免与引理假设中的 $tau$ 混淆，译文改记为 $tau_0$，并补充了“其中 $tau_0$ 是参数的类型”一句。]
  - 若 $v$ 是部分应用 $c space v_1 dots space v_n$，则 $V$ 是
    $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。
]

证明是对 $M$ 进行归纳。它先使用类型擦除的反演，再分析类型推导来限定 retyping context 的形式。
#details("proof-inv-erasure-val")

#corollary[
  设 $M$ 是一个处于 $iota$-范式、擦除为 $a$ 的良类型项
  - 若 $a$ 是 $(lambda x. a_1) space v$，则 $M$ 具有形式 $cal(R)[(lambda x : tau. M_1) space V]$，其中
    $ceil(M_1)$ 等于 $a_1$，$ceil(V)$ 等于 $v$。
  - 若 $a$ 是完全应用 $c space v_1 dots space v_n$，则 $M$ 具有形式
    $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。
  #h(1fr) #text(size: 0.8em, style: "normal")[（证明见第 #pref("proof-cor-erasure") 页）]
]

现在我们可以证明逆向模拟。只需在 $M$ 为 $iota$-范式时证明它即可。一般情形随之得出：可以先把 $M$ 经
$iota$-归约到范式 $M_0$，由主体归约，定型得以保持，且类型擦除不变；然后对 $M_0$ 而非 $M$ 应用该引理。注意这一推理依赖于
$iota$-归约的终止性。事实上，如果 $iota$-归约可能发散，语义就不太可能是类型擦除的。

$iota$-归约的终止性间接地由 System #sf[F] 中归约的终止性得出。它的直接证明也很简单，因为 $iota$-归约严格减少类型抽象的数目。

#proof(name: "逆向模拟")[
  证明是对 $ceil(M)$ 的归约进行归纳。我们假定 $M$ 处于 $iota$-范式。

  _情形 $ceil(M)$ 为 $(lambda x. a_1) space v$_：由推论 26，$M$ 具有形式 $cal(R)[(lambda x : tau_1. M_1) space V]$。由于 $cal(R)$ 是求值上下文，$M$ 归约为 $cal(R)[[x |-> V] M_1]$，其擦除为 $[x |-> v] a_1$，_即_ $a$。

  _情形 $ceil(M)$ 为 $e[a_1]$ 且 $a_1 --> a_2$_：由引理 23，$M$ 具有形式 $macron(E)[M_1]$，其中
  $ceil(macron(E))$ 是 $e$，$ceil(M_1)$ 是 $a_1$。由组合性（引理 18），$M_1$ 是良类型的。由于 $M$ 是
  $iota$-范式且 $macron(E)$ 是求值上下文，$M_1$ 也是 $iota$-范式。由归纳假设，$M_1$ 经一步 $beta delta$ 归约到一个擦除为 $a_2$ 的项 $M_2$。因此，由 #rule-name("Context")，$M$ 经一步 $beta delta$ 归约到项 $macron(E)[M_2]$，其擦除为 $e[a_2]$，_即_ $a$。

  _情形 $ceil(M)$ 为完全应用 $(d space v_1 dots space v_n)$ 并归约到 $a$_：由推论 26，$M$ 具有形式
  $cal(R)[M_0]$，其中 $M_0$ 是 $d space arrow(tau) space V_1 dots V_n$，$ceil(V_i)$ 是 $v_i$。由于
  $ceil(M_0) --> a$，由 $delta$-规则的逆向假设，存在 $M'_0$ 使得 $M_0 -->_delta M'_0$ 且 $ceil(M'_0)$ 是 $a$。令 $M'$ 为 $cal(R)[M'_0]$。由于 $cal(R)$ 是求值上下文，有 $M -->_delta M'$ 且 $ceil(M')$ 是 $a$。
]

现在我们可以很容易地把主体归约和进展性从显式类型版本转移到 System #sf[F] 的隐式类型版本#footnote[译注　原文误作“从隐式类型版本转移到隐式类型版本”。]。

#theorem(name: [隐式类型 System #sf[F] 的类型可靠性])[\
  进展性和主体归约在隐式类型 System #sf[F] 中成立。
]

#proof[
  设 $Gamma tack a_1 : tau$。由引理 20，存在项 $M_1$ 使得 $Gamma tack M_1 : tau$ 且 $ceil(M_1)$ 是 $a_1$。

  _进展性_：在进展性的假设下，$Gamma$ 只含类型变量。令 $M_2$ 为 $M_1$ 的 $iota$-范式。由正向模拟，$ceil(M_2) = a_1$。#footnote[译注　“在进展性的假设下，$Gamma$ 只含类型变量”一句为译者所加。原文此段写作“$ceil(M_2)$ is $a$”及“so does $a$”，此处 $a$ 应为 $a_1$，译文已改正。]由主体归约，有
  $Gamma tack M_2 : tau$。由 #sf[F] 中的进展性，要么 $M_2$ 可以 $beta delta$-归约，从而由正向模拟（引理 21）$a_1$ 也可以归约；要么 $M_2$ 是一个值，其擦除 $a_1$ 也是值（由观察可知）。

  _主体归约_：设 $a_1 --> a_2$。由逆向模拟（引理 22），存在项 $M_2$ 使得 $M_1 -->_iota^* -->_(beta delta) M_2$
  且 $ceil(M_2)$ 是 $a_2$。由 #sf[F] 中的主体归约，有 $Gamma tack M_2 : tau$。由引理 20，有
  $Gamma tack a_2 : tau$，符合预期。
]

#[*说明*] 程序设计语言高级类型系统的设计通常是在显式类型版本中进行的，并以类型擦除语义为目标，但这一点并不总是被详细检查（有时甚至没有说得很清楚）。正向模拟通常是直接的，而逆向模拟往往更难。随着类型系统变得更复杂，类型层面的归约也变得更复杂。类型层面的归约必须终止，_并且_要足够丰富，以保证擦除后的项能执行的每一步归约，在显式类型项中都有对应步骤；这一点很重要，但并不总是显然的。

例如，Crétin 和 Rémy (2012) 为 System $sans(F)_eta$ 加入了对 retyping function 的抽象，同时约束类型系统以保持类型擦除语义。

对于以小步风格给出的语义，双模拟是证明编译保持语义的标准技术。例如，#link("http://compcert.inria.fr/")[CompCert] 项目（Leroy, 2006）就_大量_使用它，借助 Coq
证明助手证明从 C 到汇编代码的编译器的正确性。从 C 到汇编代码的编译被分解为一系列变换，依次经过十几个中间语言；然后用双模拟技术证明每个变换都是保持语义的。

== 多态与引用

在本章中，我们刚刚展示了如何用多态扩展简单类型 $lambda$-演算。在上一章中，我们展示了如何用引用扩展简单类型
$lambda$-演算。这两个扩展能结合在一起吗？

在添加引用时，我们注意到类型可靠性依赖于这样一个事实：_每个引用单元（或内存位置）都具有固定的类型。_否则，如果一个位置具有两个类型 $sans("ref") tau_1$ 和 $sans("ref") tau_2$，就可以存入一个类型为 $tau_1$ 的值，再读回一个类型为
$tau_2$ 的值。同理，如果一个位置可以具有类型 $forall alpha. sans("ref") tau$（其中 $alpha$ 出现在 $tau$ 中），那也是不可靠的，因为它随后可以被特化为两个类型 $sans("ref") [alpha |-> tau_1] tau$ 和
$sans("ref") [alpha |-> tau_2] tau$。相反，位置 $ell$ 可以具有类型 $sans("ref") (forall alpha. tau)$：这表示 $ell$
存储的是类型为 $forall alpha. tau$ 的多态值，而 $ell$ 作为一个值，被看作具有单态类型 $sans("ref") (forall alpha. tau)$。

=== 一个反例

然而，如果天真地为 System #sf[F] 加入引用，就能构造出多态引用，从而破坏主体归约：
#align(center, grid(columns: 2, column-gutter: 1.5em, row-gutter: 0.5em, align: left,
  $sans("let") y : forall alpha. sans("ref") (alpha -> alpha) =$,
  [(2) 抽象 $alpha$，并把 $ell$ 绑定到类型为 $forall alpha. sans("ref") (alpha -> alpha)$ 的 $y$],
  $quad Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$,
  [(1) 创建并返回一个类型为 $sans("ref") (alpha -> alpha)$ 的位置 $ell$，\
    #h(1.2em) 它绑定到类型为 $alpha -> alpha$ 的恒等函数 $lambda z : alpha. z$],
  $sans("in")$, [],
  $(y space sans("bool")) := (sans("bool") -> sans("bool")) space italic("not");$,
  [(3) 以类型 $sans("bool") -> sans("bool")$ 写入该位置],
  $!(sans("int") -> sans("int")) space (y space (sans("int"))) space 1 quad slash quad emptyset$,
  [(4) 以类型 $sans("int") -> sans("int")$ 读回它],
  $limits(-->)^* quad italic("not") space 1 quad slash quad ell |-> italic("not")$, [],
))
这个程序是良类型的，却归约到卡住的表达式“_not_ 1”。那么哪里出了问题？如右侧所述，错误在于该位置以类型
$sans("bool") -> sans("bool")$ 被写入，又以类型 $sans("int") -> sans("int")$ 被读回。之所以允许这样做，是因为系统给该位置赋予了多态类型
$forall alpha. sans("ref") (alpha -> alpha)$。#footnote[译注　原文此处写作“以类型 $sans("bool")$ 写入、以类型 $sans("int")$ 读回”，多态类型写作 $forall alpha. sans("ref") alpha -> alpha$；译文按上图补全为 $sans("bool") -> sans("bool")$、$sans("int") -> sans("int")$ 和 $forall alpha. sans("ref") (alpha -> alpha)$。]这种定型破坏了可靠性。事实上，第一步归约使用了如下规则（其中 $V$ 为
$lambda x : alpha. x$，$tau$ 为 $alpha -> alpha$）。
#rules(rule(name: "Context",
  $sans("ref") tau space V slash emptyset --> ell slash ell |-> V$,
  $Lambda alpha. sans("ref") tau space V slash emptyset --> Lambda alpha. ell slash ell |-> V$))
在含有 $alpha$ 的上下文中，归约前后的格局都能定型：
$
  alpha tack sans("ref") tau space V slash emptyset : sans("ref") tau #h(4em) "以及" #h(4em)
  alpha tack ell slash ell |-> V : sans("ref") tau
$
但在空上下文中，只有归约前的格局能定型：
$
  tack Lambda alpha. sans("ref") tau space V slash emptyset : forall alpha. sans("ref") tau #h(3em)
  "但没有" #h(3em) tack Lambda alpha. ell slash ell |-> V : forall alpha. sans("ref") tau
$
因此，主体归约的上下文情形失效了。

$Lambda alpha. ell$ 的类型推导需要一个形如 $ell : tau$ 的存储类型 $Sigma$，以及如下形式的推导（按下文第 4.5.2 节给出的规则 #rule-name("Loc")）：
#rules(rule(name: "Tabs", $Sigma, alpha tack ell : sans("ref") tau$,
  $Sigma tack Lambda alpha. ell : forall alpha. sans("ref") tau$))
然而，类型上下文 $Sigma, alpha$ 是非良构的，因为 $alpha$ 在 $Sigma$ 中自由出现。良构的前提应当更早地绑定 $alpha$，如 $alpha, Sigma tack ell : sans("ref") tau$，但那样就无法应用规则 #rule-name("Tabs")。

表达式 $sans("ref") tau space V$ 本身不含内存位置，因此可以在空的 $Sigma$ 中定型。#footnote[译注　原文称该表达式为 pure。这里用到的是它在求值前不含位置，求值本身会分配新的引用单元。]
#rules(rule(name: "Tabs", $alpha tack sans("ref") tau space V : sans("ref") tau$,
  $emptyset tack Lambda alpha. sans("ref") tau space V : forall alpha. sans("ref") tau$))
表达式 $Lambda alpha. ell$ 被正确地拒绝为类型错误，所以 $Lambda alpha. sans("ref") tau space V$ 也应当被拒绝。对这个错误的修正可以概括为下面这句颇为玄妙的口号：
#block(inset: (left: 2em, right: 2em, y: 0.5em))[
  _如果一个类型变量可能在项求值后出现在存储类型中，就不能对它进行抽象。_
]
我们的例子中发生的正是这种情况：出现在 $V$ 的类型中的类型变量 $alpha$，在 $sans("ref") tau space V$ 的外面被抽象了。当 $sans("ref") tau space V$ 归约时，$alpha -> alpha$ 成为新位置 $ell$ 的类型，出现在新的存储类型中。道理是清楚了，但_如何_落实这一口号呢？

在 ML 的背景下，历史上曾采用过许多相当复杂的方法：参见 Leroy (1992) 的综述。后来 Wright (1995) 提出了一个出奇简单的解决方案，称为_值限制_：只有_值形式_才可作为类型抽象的体。
#rules(
  rule(name: "TAbs", $Gamma, alpha tack U : tau$, $Gamma tack Lambda alpha. U : forall alpha. tau$),
  rule(name: "值形式：", $U ::= x | V | Lambda alpha. U | U space tau$),
)
有问题的证明情形_消失了_：现在类型抽象之下永远不会发生 $beta delta$-归约，只可能发生 $iota$-归约。主体归约再次成立。我们来证明它。

=== 格局的内化 <gloss-non-expansive-term>

格局 $M slash mu$ 是内存 $mu$ 中的表达式 $M$。直观上，内存可以看作一个递归的、可扩展的可变记录。格局 $M slash mu$
可以看作（值的）递归定义 $sans("let rec") space m : Sigma = mu sans("in") [overline(ell) |-> m. overline(ell)] M$，其中 $Sigma$
是 $mu$ 的存储类型。存储的类型规则与这一观点是一致的。例如，引用的分配是如下形式的归约#footnote[译注　原文下式中新存储写作 $mu, ell |-> v$（小写 $v$），译文改为 $V$；前文代换原文写作 $[overline(ell |-> m. ell)]$，译文记为 $[overline(ell) |-> m. overline(ell)]$。]：
$
  & sans("let rec") space m : Sigma && space = mu && quad sans("in") E[sans("ref") tau space V] \
  --> quad & sans("let rec") space m : Sigma, ell : tau && space = mu, ell |-> V && quad sans("in") E[m. ell]
$
要使这一变换保持良类型性，显然求值上下文 $E$ 不能绑定任何出现在 $tau$ 中的类型变量；否则就违反了作用域规则。

格局的类型规则如下。与第 3.7.1 节一样，存储及其类型须满足 $dom(mu) = dom(Sigma)$。#footnote[译注　原文此处仅作“我们来明确格局的类型规则”，关于 $dom(mu) = dom(Sigma)$ 的一句为译者所加；此外，原书下列 #rule-name("Config") 规则的第一个前提漏写了 $Sigma$，项中的位置须在与存储相同的 $Sigma$ 中定型，此处已补出。]
#rules(
  rule(name: "Config", $#text(fill: blue, $arrow(alpha)$), Sigma, emptyset tack M : tau$,
    $#text(fill: blue, $arrow(alpha)$) tack mu : Sigma$,
    $#text(fill: blue, $arrow(alpha)$) tack M slash mu : tau$),
  rule(name: "Store", $forall ell in dom(mu), quad arrow(alpha), Sigma, emptyset tack mu(ell) : Sigma(ell)$,
    $arrow(alpha) tack mu : Sigma$),
)
这里的闭格局不含自由项变量，因此其类型环境只含类型变量。归约过程中从不引入新的类型变量。这些类型变量可能在归约过程中进入存储类型，因此它们被放在存储类型前面，不能被泛化。

判断现在具有形式 $arrow(alpha), Sigma, Gamma tack M : tau$，尽管我们可以把 $arrow(alpha), Sigma, Gamma$ 整体看作一个类型上下文 $Gamma'$。对于位置，我们需要一条新的上下文构成规则：
#rules(rule(name: "WfEnvLoc", $tack Gamma$, $Gamma tack tau$, $ell in.not dom(Gamma)$,
  $tack Gamma, ell : tau$))
这允许位置出现在任何地方。不过，在闭项的推导中，类型上下文总是具有形式 $arrow(alpha), Sigma, Gamma$，其中 $Sigma$
只绑定位置（到任意类型），而 $Gamma$ 不绑定位置。

内存位置的类型规则（其中 $Gamma$ 具有形式 $arrow(alpha), Sigma, Gamma'$）为：
#rules(rule(name: "Loc", $Gamma tack ell : sans("ref") Gamma(ell)$))
在 System #sf[F] 中，引用的类型规则不必是原始的。我们可以改为把它们当作具有如下类型的常量：
$
  sans("ref"): forall alpha. alpha -> sans("ref") alpha #h(3em)
  (!) : forall alpha. sans("ref") alpha -> alpha #h(3em)
  (:=) : forall alpha. sans("ref") alpha -> alpha -> sans("unit")
$
它们都是析构子（即使是 $sans("ref")$），元数显而易见。

$delta$-规则改为携带显式的类型参数：
$
  sans("ref") tau space V slash mu --> ell slash mu[ell |-> V] quad "若" ell in.not dom(mu) \
  ell := (tau) space V slash mu --> () slash mu[ell |-> V] #h(4em) ! tau space ell slash mu --> mu(ell) slash mu
$
现在类型可靠性可以陈述为

#lemma[$delta$-规则保持闭格局的良类型性。]

#theorem(name: "主体归约")[
  闭格局的归约保持良类型性。
]

#lemma[
  一个良类型的闭格局 $M slash mu$，若 $M$ 是 #text(style: "normal")[$sans("ref")$]、$(!)$、$(:=)$ 三个常量之一对类型和值的完全应用，则该格局总是可以归约。
]

#theorem(name: "进展性")[若闭格局 $M slash mu$ 良类型且不可归约，则 $M$ 是一个值。]

作为检验，那个有问题的程序现在在语法上就是非良构的：
$
  & sans("let") y : forall alpha. sans("ref") (alpha -> alpha) = #text(fill: blue, $Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$) sans("in") \
  & quad (y space sans("bool")) := (sans("bool") -> sans("bool")) space italic("not"); \
  & quad !(sans("int") -> sans("int")) space (y space (sans("int"))) space 1
$
事实上，$sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$ 不是一个值，而是一元析构子对一个值的应用，所以表达式
#text(fill: blue, $Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$) 是不允许的。

#[*后果*] 有了值限制，一些纯程序会变成类型错误的，尽管在没有引用时它们是良类型的。这种在 System #sf[F]（或 ML）中引入引用的方式_不是保守扩展_。

假设函数 _map_ 和 _id_ 的类型分别为 $forall alpha. (alpha -> alpha) -> sans("list") alpha -> sans("list") alpha$ 和
$forall alpha. alpha -> alpha$#footnote[译注　原书给出的 _map_ 类型漏写了函数参数 $alpha -> alpha$。]，那么表达式 $Lambda alpha. italic("map") space alpha space (italic("id") space alpha)$
现在是类型错误的。一种常见的变通办法是手工进行 $eta$-展开
$Lambda alpha. lambda y : sans("list") alpha. italic("map") space alpha space (italic("id") space alpha) space y$。然而，在存在副作用的情况下，$eta$-展开_并不_保持语义，所以不能盲目地这样做。

在实践中，可以把值形式扩大到所谓的 _non-expansive terms_，从而稍稍放宽值限制。这类项在求值时一定不会分配新的引用单元，构成值形式的一个严格超集。Garrigue (2004) 以一种更精巧的方式放宽了值限制，其合理性由一个子类型论证给出。例如，下面的表达式可以是良类型的：
- $Lambda alpha. ((lambda x : tau. U) space U)$，因为内部表达式是 non-expansive term；
- $Lambda alpha. (sans("let") x : tau = U sans("in") U)$，它是前者的语法糖；
- $sans("let") x : forall alpha. sans("list") alpha = Lambda alpha. (M_1 space M_2) sans("in") M$，因为 $alpha$ 只正向地出现在 $M_1 space M_2$ 的类型中#footnote[译注　原文此处为排版残留“eapp$M_1 M_2$”。]。

#sf[OCaml] 实现了这两种改进。

事实上，只有当 $alpha$ 负向地出现在某个 exposed expansive term 的类型中时，才需要禁止 $Lambda alpha. M$。这里，exposed 表示该子项不在任何 $lambda$-抽象之下。例如，表达式
$
  sans("let") x : forall alpha. sans("ref") sans("int") times (sans("list") alpha) times (alpha -> alpha) = \
  quad Lambda alpha. (sans("ref") sans("int") space (1 + 2), space (lambda x : sans("list") alpha. x) space (italic("Nil") space alpha), space lambda x : alpha. x) sans("in") M
$
可以是良类型的，#footnote[译注　按三个分量的预期类型改正了原书的例子。分配所得位置的类型是 $sans("ref") sans("int")$，第二个分量则是列表上的恒等函数应用于空列表。]因为 $alpha$ 只出现在 non-expansive exposed expression $lambda x : alpha. x$ 的类型中，以及正向地出现在 expansive expression $(lambda x : sans("list") alpha. x) space (italic("Nil") space alpha)$ 的结果类型 $sans("list") alpha$ 中。

（不过 #sf[OCaml] 没有实现这一改进。）

#[*说明*] 经验表明，_值限制是可以容忍的。_尽管它不是保守的，人们已基本不再寻找更好的方案。

在类型与效应系统（Lucassen and Gifford, 1988; Talpin and Jouvelot, 1994）或 type-and-capability system（Charguéraud and Pottier,
2008）中，类型系统会指明哪些表达式可能分配新的引用，以及以什么类型分配。在这些系统中，值限制不再必要——但它们很笨重。然而，如果用一种_隐藏_状态的机制（即使在这些系统中它也仍然有用）来扩展 type-and-capability system，对值限制的需求就会再次出现。

Pottier 和 Protzenko (2012) 正在设计一种语言 Mezzo，其中可变状态通过权限、所有权和线性类型被相当精确地追踪，甚至允许一个引用随时间改变其值的类型，这称为_强更新_。

== Damas 与 Milner 的类型系统

Damas 和 Milner 的类型系统（Milner, 1978）提供了一种受限形式的多态，同时避免了与 System #sf[F] 中类型推断相关的困难。这一类型系统是 #sf[Standard ML]、#sf[OCaml] 和 #sf[Haskell] 的核心。

ML 定义背后的思想，是对简单类型 $lambda$-演算作一个小的扩展，使得可以把形如 $[x |-> a_1] a_2$ 的项中同一子表达式
$a_1$ 的多次出现提取出来，写成 let 绑定形式 $sans("let") x = a_1 sans("in") a_2$，从而避免代码重复。

简单类型 $lambda$-演算的表达式用一个原始的 let 绑定加以扩展，这也可以看作是对源程序中某些可约式
$(lambda x. a_2) space a_1$ 加以标注的一种方式。这实际上为 Damas 和 Milner 的类型系统提供了一个简单的直观：_一个闭项具有类型 $tau$，当且仅当它的_ #text(style: "normal")[let-范式]#emph[在简单类型 $lambda$-演算中具有类型 $tau$。]一个项的 let-范式是通过在任意上下文中反复应用如下重写规则得到的：
$ sans("let") x = a_1 sans("in") a_2 quad --> quad a_1; [x |-> a_1] a_2 $
注意我们使用以 $a_1$ 开头的顺序组合，而不只是 $[x |-> a_1] a_2$。这是为了在 $x$ 不在 $a_2$ 中自由出现的病态情形下也要求 $a_1$ 良类型。如果我们排除这种病态情形（_例如_良构性可以要求 $x$ 总在 $a_2$ 中出现），那么就可以使用更直观的重写规则：
$ sans("let") x = a_1 sans("in") a_2 quad --> quad [x |-> a_1] a_2 $
这一直观提示了类型检查和类型推断算法。然而，这些算法_不实用_，因为它们具有_内在的_指数复杂度；而且分离编译也使归约到 let-范式无法进行。

下面，我们研究 Damas 和 Milner 类型系统的一个直接表述，它不涉及 let-范式。它是_实用的_：它能导出一个高效的类型推断算法（见第 9 章）；并且它支持分离编译。

=== 定义

语言 ML 通常以其隐式类型版本给出，其中_项_为：
$ a ::= #old($x | c | lambda x. a | a space a$) | #text(fill: blue, $sans("let") x = a sans("in") a$) | dots $
_let_ 构造不再是 $beta$-可约式的语法糖，而是一个将被专门定型的原始形式。

类型语言介于简单类型 $lambda$-演算与 System #sf[F] 之间；它分层为_类型_和_类型模式_。_类型_的语法就是简单类型
$lambda$-演算的语法，但引入了一个单独的_类型模式_类别：
$ tau ::= alpha | tau -> tau | dots #h(5em) sigma ::= tau | forall alpha. sigma $
所有量词都必须出现在_前束位置_，因此类型模式的表达力不如 System-#sf[F] 的类型。我们常用
$forall arrow(alpha). tau$ 简写 $forall alpha_1. dots forall alpha_n. tau$。把 ML 看作 System #sf[F] 的子集时，应当把_类型模式_视为基本的类型概念，而_类型_只是其子集。

ML 的类型上下文 $Gamma$ 把程序变量绑定到_类型模式_。在隐式类型的表述中，类型变量通常是隐式引入的，不属于 $Gamma$。不过，我们下面保留一个等价的表述，其中类型变量在 $Gamma$ 中声明。判断现在具有形式 $Gamma tack a : sigma$。类型构成类型模式的一个子集，因此类型环境和判断中也可以包含类型。

#sf[ML] 的标准的、非语法制导的表述见#ref(<fig-ml>)。规则 #rule-name("Let") 把一个类型模式移入环境，#rule-name("Var") 可以利用它。规则 #rule-name("Abs") 和 #rule-name("App") 不变。_$lambda$-约束变量获得单态类型。_规则 #rule-name("Gen")
和 #rule-name("Inst") 与隐式类型 System #sf[F] 中一样，只是_类型变量用单态类型实例化。_

#fig(caption: [#sf[ML] 的类型规则])[
  #rules(
    rule(name: "iML-Var", $Gamma tack x : Gamma(x)$),
    rule(name: "iML-Cst", $Gamma tack c : Delta(c)$),
    rule(name: "iML-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "iML-App", $Gamma tack a_1 : tau_2 -> tau_1$, $Gamma tack a_2 : tau_2$,
      $Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "iML-Let", $Gamma tack a_1 : sigma_1$, $Gamma, x : sigma_1 tack a_2 : sigma_2$,
      $Gamma tack sans("let") x = a_1 sans("in") a_2 : sigma_2$),
    rule(name: "iML-Gen", $Gamma, alpha tack a : sigma$, $Gamma tack a : forall alpha. sigma$),
    rule(name: "iML-Inst", $Gamma tack a : forall alpha. sigma$, $Gamma tack a : [alpha |-> tau] sigma$),
  )
] <fig-ml>

下面的推导展示了一个隐式类型项如何使用多态。这里 $Gamma$ 表示 $f : forall alpha. alpha -> alpha$。推导省略了规则名的前缀 #rule-name("iML-")。#footnote[译注　推导中也省略了两个 #rule-name("App") 节点中给实参 $0$ 和 $sans("true")$ 定型的前提。]
#{
  set text(size: 0.88em)
  rules(rule(name: "Let",
    rule(name: "Gen",
      rule(name: "Abs", rule(name: "Var", [], $alpha, z : alpha tack z : alpha$),
        $alpha tack lambda z. z : alpha -> alpha$),
      $emptyset tack lambda z. z : forall alpha. alpha -> alpha$),
    rule(name: "Pair",
      rule(name: "App",
        rule(name: "Inst", rule(name: "Var", [], $Gamma tack f : forall alpha. alpha -> alpha$),
          $Gamma tack f : sans("int") -> sans("int")$),
        $Gamma tack f space 0 : sans("int")$),
      rule(name: "App",
        rule(name: "Inst", rule(name: "Var", [], $Gamma tack f : forall alpha. alpha -> alpha$),
          $Gamma tack f : sans("bool") -> sans("bool")$),
        $Gamma tack f space sans("true") : sans("bool")$),
      $Gamma tack (f space 0, space f space sans("true")) : sans("int") times sans("bool")$),
    $emptyset tack sans("let") f = lambda z. z sans("in") (f space 0, space f space sans("true")) : sans("int") times sans("bool")$))
}
注意规则 #rule-name("Gen") 紧接在 #rule-name("Let") 之上（左侧），而 #rule-name("Inst") 紧接在 #rule-name("Var") 之下。我们将在下面看到，每个类型推导都可以变换为这种形式。

作为反例，项 $lambda f. (f space 0, space f space sans("true"))$ 是_类型错误的_。事实上，由于它不含“let”构造，它的类型检查与简单类型 $lambda$-演算中完全相同，而在那里它是类型错误的：$f$ 必须被赋予一个类型 $tau$，它必须同时具有形式 $sans("int") -> tau_1$ 和 $sans("bool") -> tau_2$，而这样的类型并不存在。回想一下，这个项在隐式类型 System
#sf[F] 中是良类型的，因为可以为 $f$ 赋予例如多态类型 $forall alpha. alpha -> alpha$。

虽然在程序中我们更愿意使用隐式类型的项，但在证明中我们通常更愿意使用 #sf[ML] 的显式类型表述。因此，我们划出
System #sf[F] 项的一个子集，其类型擦除与 #sf[ML] 的项一致。这个项的子集由如下语法定义：
$
  M in italic(e) sans("ML") ::= x | c | lambda x : #text(fill: blue, $tau$). M | M space M | #text(fill: blue, $Lambda alpha.$) M | M space #text(fill: blue, $tau$) | sans("let") x : #text(fill: blue, $sigma$) = M sans("in") M dots
$
其中 $tau$ 和 $sigma$ 是 #sf[ML] 的类型和类型模式，而不是任意的 System-#sf[F] 类型。显式类型项的类型规则见#ref(<fig-eml>)。

它们是 System-#sf[F] 的类型规则在 #sf[ML] 的项和类型上的限制。因此，若 $Gamma tack_(italic(e) sans("ML")) M : sigma$，则 $Gamma tack_sans(F) M : sigma$。特别地，#sf[ML] 的显式类型项具有唯一的类型推导——实际上具有唯一的类型——就像在
System-#sf[F] 中一样。

遗憾的是，反过来并不成立——即使假定 $M$ 在语法上属于 #sf[ML]、并且 $Gamma$ 和 $sigma$ 在 $italic(e) sans("ML")$
中良构，也是如此。因此，关系 $tack_(italic(e) sans("ML"))$ 不能定义为 $tack_sans(F)$ 在 #sf[ML] 环境、项和类型模式上的限制。

#exercise(id: "eml")[
  找一个在语法上属于 $italic(e) sans("ML")$ 的项 $M$ 和一个类型模式 $sigma$，使得 $Gamma tack_sans(F) M : sigma$ 成立但 $Gamma tack_(italic(e) sans("ML")) M : sigma$ 不成立。
]

#fig(caption: [$italic(e) sans("ML")$（显式类型 #sf[ML]）的类型规则#footnote[译注　原文规则 eML-Let 结论中的标注写作 $sigma$，应为 $sigma_1$。]])[
  #rules(
    rule(name: "eML-Var", $Gamma tack x : Gamma(x)$),
    rule(name: "eML-Cst", $Gamma tack c : Delta(c)$),
    rule(name: "eML-Abs", $Gamma, x : tau_0 tack M : tau$, $Gamma tack lambda x : tau_0. M : tau_0 -> tau$),
    rule(name: "eML-App", $Gamma tack M_1 : tau_2 -> tau_1$, $Gamma tack M_2 : tau_2$,
      $Gamma tack M_1 space M_2 : tau_1$),
  )
  #rules(
    rule(name: "eML-Let", $Gamma tack M_1 : sigma_1$, $Gamma, x : sigma_1 tack M_2 : sigma_2$,
      $Gamma tack sans("let") x : sigma_1 = M_1 sans("in") M_2 : sigma_2$),
    rule(name: "eML-Tabs", $Gamma, alpha tack M : sigma$, $Gamma tack Lambda alpha. M : forall alpha. sigma$),
    rule(name: "eML-Tapp", $Gamma tack M : forall alpha. sigma$, $Gamma tack M space tau : [alpha |-> tau] sigma$),
  )
] <fig-eml>

#fig(caption: [$italic(x) sans("ML")$ 的类型规则])[
  #rules(
    rule(name: "xML-Tabs", $Gamma, arrow(alpha) tack Q : tau$, $Gamma tack Lambda arrow(alpha). Q : forall arrow(alpha). tau$),
    rule(name: "xML-Abs", $Gamma, x : tau_0 tack Q : tau$, $Gamma tack lambda x : tau_0. Q : tau_0 -> tau$),
    rule(name: "xML-App", $Gamma tack Q_1 : tau_2 -> tau_1$, $Gamma tack Q_2 : tau_2$,
      $Gamma tack Q_1 space Q_2 : tau_1$),
  )
  #rules(
    rule(name: "xML-LetGen", $Gamma, arrow(alpha) tack Q_1 : tau_1$,
      $Gamma, x : forall arrow(alpha). tau_1 tack Q_2 : tau_2$,
      $Gamma tack sans("let") x : forall arrow(alpha). tau_1 = Lambda arrow(alpha). Q_1 sans("in") Q_2 : tau_2$),
    rule(name: "xML-VarInst", $forall arrow(alpha). tau = Gamma(x)$,
      $Gamma tack x space arrow(tau) : [arrow(alpha) |-> arrow(tau)] tau$),
    rule(name: "xML-CstInst", $forall arrow(alpha). tau = Delta(c)$,
      $Gamma tack c space arrow(tau) : [arrow(alpha) |-> arrow(tau)] tau$),
  )
] <fig-xml>

=== 语法制导的表述

#sf[ML] 的显式类型项具有唯一的类型推导——实际上具有唯一的类型——就像在 System-#sf[F] 中一样。与显式类型的项不同，隐式类型的项具有多个类型，因为函数的参数没有标注；还具有多个类型推导，因为类型抽象和类型应用的位置也没有指定，这与 System #sf[F] 中的情形非常相似。

有趣的是，隐式类型的 #sf[ML] 项有一个语法制导的表述，其中类型推导的形状完全由项决定，因而是唯一的。从显式类型的角度看，这相当于限制源项，使类型抽象和类型应用的放置位置没有选择余地。

令 $italic(x) sans("ML")$ 为由如下文法定义的显式类型 #sf[ML] 的子集
$
  N in italic(x) sans("ML") & ::= Lambda arrow(alpha). Q \
  Q & ::= x space arrow(tau) | c space arrow(tau) | Q space Q | lambda x : tau. Q | sans("let") x : sigma = N sans("in") Q
$
其中 $tau$ 取遍简单类型，变量或常量出现时都必须完全实例化。#footnote[译注　原书文法漏列了常量 $c$ 的分支，见#ref(<fig-xml>) 的 #rule-name("xML-CstInst") 规则。原文此句作“所有类型变量都被完全实例化”，按下文所指应为（项）变量的出现，译文按此译出。]也就是说，我们要求 $x space arrow(tau)$ 中
$arrow(tau)$ 的元数等于赋给变量 $x$ 的类型模式 $forall arrow(alpha). tau$ 中 $arrow(alpha)$ 的元数。特别地，所有
$Q$-项都用简单类型定型。

把 $italic(e) sans("ML")$ 的类型规则（#ref(<fig-eml>)）特化到 $italic(x) sans("ML")$ 的语法上，就得到#ref(<fig-xml>) 中
$italic(x) sans("ML")$ 的类型规则。按构造，$italic(x) sans("ML")$ 的项是 $italic(e) sans("ML")$ 项的一个语法子集。按构造，我们还有：若 $Gamma tack_(italic(x) sans("ML")) M : sigma$，则 $Gamma tack_(italic(e) sans("ML")) M : sigma$。

#fig(caption: [ML 推导的规范化])[
  #rules(
    rule(name: "norm-Var", $forall arrow(alpha). tau = Gamma(x)$,
      $Gamma tack x : forall arrow(alpha). tau => Lambda arrow(alpha). x space arrow(alpha)$),
    rule(name: "norm-Tabs", $Gamma, alpha tack M : #text(fill: blue, $sigma$) => N$,
      $Gamma tack Lambda alpha. M : forall alpha. #text(fill: blue, $sigma$) => Lambda alpha. N$),
    rule(name: "norm-Tapp", $Gamma tack M : forall alpha. #text(fill: blue, $sigma$) => Lambda alpha. N$,
      $Gamma tack M space tau : [alpha |-> tau] #text(fill: blue, $sigma$) => [alpha |-> tau] N$),
  )
  #rules(rule(name: "norm-Cst", $forall arrow(alpha). tau = Delta(c)$,
    $Gamma tack c : forall arrow(alpha). tau => Lambda arrow(alpha). c space arrow(alpha)$))
  #rules(rule(name: "norm-Let", $Gamma tack M_1 : #text(fill: blue, $sigma_1$) => N_1$,
    $Gamma, x : #text(fill: blue, $sigma_1$) tack M_2 : forall arrow(alpha). tau => Lambda arrow(alpha). Q$,
    $arrow(alpha) fresh N_1, #text(fill: blue, $sigma_1$)$,
    $Gamma tack sans("let") x : #text(fill: blue, $sigma_1$) = M_1 sans("in") M_2 : forall arrow(alpha). tau => Lambda arrow(alpha). sans("let") x : #text(fill: blue, $sigma_1$) = N_1 sans("in") Q$))
  #rules(
    rule(name: "norm-App", $Gamma tack M_1 : tau_2 -> tau_1 => Q_1$, $Gamma tack M_2 : tau_2 => Q_2$,
      $Gamma tack M_1 space M_2 : tau_1 => Q_1 space Q_2$),
    rule(name: "norm-Abs", $Gamma, x : tau_0 tack M : tau => Q$,
      $Gamma tack lambda x : tau_0. M : tau_0 -> tau => lambda x : tau_0. Q$),
  )
] <fig-norm>

反过来，我们希望证明：$italic(e) sans("ML")$ 中任何可定型的项 $M$ 都可以映射到 $italic(x) sans("ML")$ 中一个具有相同类型擦除的可定型项 $N$。为此，我们在#ref(<fig-norm>) 中用推理规则定义一个规范化判断 $Gamma tack M : sigma => N$，它也可以读作一个执行如下操作的算法：
- 按照变量的类型模式所量化的变量数，对每次变量出现进行类型 $eta$-展开（规则 #rule-name("norm-Var")）。这样，每次项变量出现都被完全实例化，得到单态类型。#footnote[译注　原文此处的规则名写作 #rule-name("Var")（下一条写作 #rule-name("Tapp")），指#ref(<fig-norm>) 中的 #rule-name("norm-Var") 与 #rule-name("norm-Tapp")；原文又说“每次类型变量出现”（every occurrence of a type variable）都被完全特化，按上下文应为项变量，译文已改正。]
- 强 $iota$-归约，_即_类型 $beta$-归约（规则 #rule-name("norm-Tapp")）：这消去类型抽象的类型应用。结果是，elaboration 得到的项不含任何 $iota$-可约式。

这一翻译沿 $italic(e) sans("ML")$ 中的类型推导进行，因此对每个可定型的 $italic(e) sans("ML")$ 项都有定义。形式上，若
$Gamma tack_(italic(e) sans("ML")) M : sigma$ 成立，则存在 $N$ 使 $Gamma tack M : sigma => N$ 成立。证明是对 $M$ 进行归纳，所有情形都是显然的。

此外，若 $Gamma tack M : sigma => N$ 成立，则 $Gamma tack_(italic(x) sans("ML")) N : sigma$，并且 $M$ 和 $N$ 具有相同的擦除。#footnote[译注　原文在这一前提中省略了规范化结果 $N$。]证明同样是对 $M$ 进行归纳。擦除的保持是直接的。$N$ 的良类型性中仅有的非显然情形是
#rule-name("norm-Tapp")（它执行强 $iota$-归约并使用类型代换（引理 17））和 #rule-name("norm-Let")（它把类型抽象外提）。

另一种看待项的规范化的方式，是把它看作对类型推导的重写：使所有 #rule-name("Inst") 的应用紧跟在 #rule-name("Var")
之后，所有 #rule-name("Gen") 的应用紧接在规则 #rule-name("Let") 之上或位于推导的底部——这正是 $italic(x) sans("ML")$
项的文法所要求的，其中 $Q$-项只能具有单态类型。

#fig(caption: [ML 的语法制导规则])[
  #rules(
    rule(name: "ml-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "ml-App", $Gamma tack a_2 : tau_2$, $Gamma tack a_1 : tau_2 -> tau_1$,
      $Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "ml-LetGen", $Gamma tack a_1 : tau_1$, text(fill: blue, $arrow(alpha) fresh Gamma$),
      $Gamma, x : forall arrow(alpha). tau_1 tack a_2 : tau_2$,
      $Gamma tack sans("let") x = a_1 sans("in") a_2 : tau_2$),
    rule(name: "ml-VarInst", $forall arrow(alpha). tau = Gamma(x)$,
      $Gamma tack x : [arrow(alpha) |-> arrow(tau)] tau$),
    rule(name: "ml-VarCst", $forall arrow(alpha). tau = Delta(c)$,
      $Gamma tack c : [arrow(alpha) |-> arrow(tau)] tau$),
  )
] <fig-sdml>

总之，$italic(e) sans("ML")$ 中的每个良类型项都可以规范化为一个具有相同类型擦除的 $italic(x) sans("ML")$ 项。通过丢弃
$italic(x) sans("ML")$ 项中的类型信息，我们就得到了隐式类型 #sf[ML] 的一个语法制导表述，称为 $italic(s) sans("ML")$：#footnote[译注　原文此处重复了带显式类型抽象的 #rule-name("xML-Tabs")。取类型擦除后得到下列泛化规则：在推导根部，如果目标类型模式带有前缀量词，就用这条规则引入这些量词。]
#rules(
  rule(name: "sml-Gen", $Gamma, arrow(alpha) tack a : tau$, $Gamma tack a : forall arrow(alpha). tau$),
  rule(name: "sml-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
  rule(name: "sml-App", $Gamma tack a_2 : tau_2$, $Gamma tack a_1 : tau_2 -> tau_1$,
    $Gamma tack a_1 space a_2 : tau_1$),
)
#rules(
  rule(name: "sml-LetGen", $Gamma, arrow(alpha) tack a_1 : tau_1$,
    $Gamma, x : forall arrow(alpha). tau_1 tack a_2 : tau_2$,
    $Gamma tack sans("let") x = a_1 sans("in") a_2 : tau_2$),
  rule(name: "sml-VarInst", $forall arrow(alpha). tau = Gamma(x)$,
    $Gamma tack x : [arrow(alpha) |-> arrow(tau)] tau$),
  rule(name: "sml-CstInst", $forall arrow(alpha). tau = Delta(c)$,
    $Gamma tack c : [arrow(alpha) |-> arrow(tau)] tau$),
)
于是，判断 $Gamma tack_sans("ML") a : tau$ 与 $Gamma tack_(italic(s) sans("ML")) a : tau$ 是等价的。

然而，对于类型推断，我们更愿意使用#ref(<fig-sdml>) 中的等价表述，称为 $italic(i) sans("ML")$（或推断类型系统），其中类型变量不在类型上下文中显式声明——因此规则 #rule-name("ml-LetGen") 上有一个关于泛化的附加条件#footnote[译注　原文作“规则 #rule-name("Let")”，指#ref(<fig-sdml>) 中的 #rule-name("ml-LetGen")。]。

在这个最终系统中，我们将用于类型推断的类型代换（引理 17）可以重新陈述如下：

#lemma(name: "类型代换")[
  定型在代换下是稳定的。\
  若 $Gamma tack a : tau$，则对任何代换 $phi$，$phi Gamma tack a : phi tau$。
]

=== ML 的类型可靠性

由于 ML 是 $ceil(sans(F))$ 的一个子集，而后者已被证明是可靠的，我们知道 ML 是可靠的，_即_ ML 程序不会出错。这也意味着进展性在 ML 中成立。然而，我们并不知道主体归约是否对 ML 成立。此时仍需排除这样一种可能：ML 表达式归约为不属于 ML 子集的 System
#sf[F] 表达式。大多数隐式类型 ML 的主体归约证明都直接处理隐式类型的项。参见例如（Wright and Felleisen, 1994;
Pottier and Rémy, 2005）。

#[*$italic(e) sans("ML")$ 中的主体归约*] 主体归约的证明遵循与 System #sf[F]（定理 9）相同的模式。证明的主体部分几乎不变。然而，它用到的辅助引理（反演、置换、弱化、类型代换、项代换、组合性）都需要重新检查，因为这些引理的结论是 #sf[F]
中的类型判断，而它们在 $italic(e) sans("ML")$ 中未必成立。不出所料，所有证明都很容易调整。

#[*一个复用 System #sf[F] 中主体归约的间接证明*] 我们还给出一个间接证明，它复用 System #sf[F] 中的主体归约和进展性以及 ML 的语法制导表述。

为了在 #sf[ML] 中建立主体归约，设 $a_1$ 是一个隐式类型的 #sf[ML] 项，使得 $arrow(alpha) tack_sans("ML") a_1 : sigma$
和 $a_1 --> a_2$ 都成立。存在一个显式类型的项 $M_1$ 使得 $arrow(alpha) tack_(italic(e) sans("ML")) M_1 : sigma$ 且
$ceil(M_1) = a_1$。通过规范化，我们可以把 $M_1$ elaborate 为 $italic(x) sans("ML")$ 中的一个项 $N_1$，使得
$arrow(alpha) tack_(italic(x) sans("ML")) N_1 : sigma$ 且 $ceil(N_1) = ceil(M_1)$。此外，$N_1$ 按构造是
$iota$-范式。由于 $italic(x) sans("ML")$ 是 System #sf[F] 的子集，有 $arrow(alpha) tack_sans(F) N_1 : sigma$。由
System #sf[F] 中的逆向模拟（引理 22），存在 #sf[F] 中一个类型擦除为 $a_2$ 的 $N_2$，使得 $N_1 -->_beta N_2$（因为
$N_1$ 是 $iota$-范式）。我们在下面证明，对 $N_2$ 施行零步或多步强 $iota$-归约，可以得到 $italic(x) sans("ML")$ 中的一个项 $M_2$，使得
$arrow(alpha) tack_(italic(x) sans("ML")) M_2 : sigma$#footnote[译注　原文此处及下一段中该判断的主体均误作 $N_2$，应为 $M_2$。]。因此有 $arrow(alpha) tack_(italic(e) sans("ML")) M_2 : sigma$，又因为 $M_2$ 的类型擦除就是 $N_2$ 的，_即_ $a_2$，所以有 $arrow(alpha) tack_sans("ML") a_2 : sigma$，符合预期。

剩下要检查的是：给定一个使 $Gamma tack_(italic(x) sans("ML")) N_1 : sigma$ 且 $N_1 -->_beta N_2$ 的项 $N_1$，存在
$italic(x) sans("ML")$ 中的一个项 $M_2$，它可由 $N_2$ 经零步或多步强 $iota$-归约得到，并且 $Gamma tack_(italic(x) sans("ML")) M_2 : sigma$。这可以分解为 $M_2$ 的存在性以及强 $iota$-归约下的类型保持。

$beta$-归约步骤可以发生在任何求值上下文中，并且是两种形式之一。如果它是普通的 $beta$-归约：
$ (lambda x : tau. Q) space V --> [x |-> V] Q $
归约后的项仍属于 $italic(x) sans("ML")$，因为 $x$ 绑定的是一个单态类型，在 $Q$ 中的每次出现都不带类型实参。#footnote[译注　原书此处写作 $italic(e) sans("ML")$，但要证的是规范形子集 $italic(x) sans("ML")$ 在这一步下保持封闭。原文还说 $x$ 在 $M$ 中的出现，按上式应为 $Q$。]然而，如果它是一个 let-归约
$ sans("let") x : forall arrow(alpha). tau = V sans("in") Q --> [x |-> V] Q $
那么 $Q$ 中 $x$ 的出现（形如 $x space arrow(tau)$）就变成 $V space arrow(tau)$，并可能含有 $iota$-可约式——而这在
$italic(x) sans("ML")$ 中是不允许的。幸运的是，$V$ 必定具有形式 $Lambda arrow(alpha). V'$，其中 $arrow(alpha)$ 的元数等于 $arrow(tau)$ 的元数。因此，我们可以立即执行一系列 $iota$-归约，把项带回 $italic(x) sans("ML")$ 中并处于
$iota$-范式。然而要注意，这个 $iota$-可约式一般不在传值调用的求值上下文中。事实上，$x$ 可能出现在 $Q$ 中的某个抽象之下#footnote[译注　原文作“$M$ 中的某个抽象之下”；上式中并无 $M$，应为 $Q$。]。因此，这是一个强归约步骤。

要完成类型保持部分的证明，还需验证强 $iota$-归约保持类型。这是一个容易的辅助证明——但它不是主体归约的推论，因为我们只对传值调用求值上下文中的归约证明了主体归约。

#pagebreak(weak: true)
== 省略的证明与习题解答

#solution(id: "pairs-cst")[
  与序对作为原语的情形一样，我们引入一个元数为 2 的构造子 $italic("Pair")$（记作 $(dot, dot)$）和两个元数为 1 的析构子 $sans("proj")_1$ 和
  $sans("proj")_2$，它们在 $Delta$ 中的类型如下：
  $
    italic("Pair") : & quad forall alpha_1. forall alpha_2. alpha_1 -> alpha_2 -> alpha_1 times alpha_2 \
    italic("proj")_i : & quad forall alpha_1. forall alpha_2. alpha_1 times alpha_2 -> alpha_i
  $
  以及两条归约规则：
  #tagged($(delta_i)$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) --> V_i$)
  接下来只需验证 $delta_i$ 保持类型并保证进展性。

  _类型保持情形_：设
  $Gamma tack italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) : tau$。由反演，必有 $tau$ 等于 $tau_i$ 且 $Gamma tack V_i : tau_i$ 成立，这保证了我们的目标 $Gamma tack V_i : tau$。

  _进展性情形_：设 $Gamma tack M : tau$ 且 $M$ 具有形式 $italic("proj")_i space tau_1 space tau_2 space V$。由反演引理，$V$ 的类型必定是积类型 $tau_1 times tau_2$，_即_ $Gamma tack V : tau_1 times tau_2$#footnote[译注　原文作“$tau$ 必定是积类型 $tau_1 times tau_2$”，实际上 $tau$ 是 $tau_i$。]。由分类引理，$V$ 必定是一个序对，_即_具有形式 $italic("Pair") space tau_1 space tau_2 space V_1 space V_2$。因此，$M$ 由 $delta_i$ 归约到 $V_i$。
]

#solution(id: "cond-cst")[
  我们引入一个新的类型构造子 $sans("bool")$、两个类型为 $sans("bool")$ 的零元构造子 $sans("true")$ 和 $sans("false")$，以及一个类型为 $forall alpha. sans("bool") -> alpha -> alpha -> alpha$ 的三元析构子 $sans("ifcase")$，并附两条归约规则：
  $
    sans("ifcase") tau sans("true") V_1 space V_2 --> V_1 #h(4em)
    sans("ifcase") tau sans("false") V_1 space V_2 --> V_2
  $
  这一扩展是可靠的。

  然而，它为条件式定义了严格的语义，而我们期望的是惰性语义：事实上，由于析构子是三元的，$sans("ifcase") tau space V_0 space [thin] space M$ 和 $sans("ifcase") tau space V_0 space V_1 space [thin]$ 都是求值上下文，这使得两个分支在选出正确的分支之前就会被归约。

  一个简单的修正是引入 $sans("iflazy") tau space M_0 space M_1 space M_2$ 作为
  $
    (sans("ifcase") space (sans("unit") -> tau) space M_0 space (lambda () : sans("unit"). M_1) space (lambda () : sans("unit"). M_2)) space ()
  $
  的语法糖，并将其提供给用户，同时隐藏原语 $sans("ifcase")$。#footnote[译注　原文将 $sans("ifcase")$ 实例化为 $tau$。这里两个分支都被包装成了类型为 $sans("unit") -> tau$ 的函数，应当使用该函数类型。]
]

#solution(id: "list-cst")[
  1) 我们引入一个新的一元类型构造子 $sans("list")$，以及两个构造子 $sans("Nil")$ 和 $sans("Cons")$，它们的类型分别为
  $forall alpha. sans("list") alpha$ 和 $forall alpha. alpha -> sans("list") alpha -> sans("list") alpha$。析构子 $sans("matchlist")$ 的类型为
  $
    forall alpha beta. sans("list") alpha -> beta -> (alpha -> sans("list") alpha -> beta) -> beta
  $
  它有两条归约规则。#footnote[译注　原书的归约规则漏写了 $sans("matchlist")$ 的第二个类型实参，即匹配结果的类型。]
  $
    sans("matchlist") tau space sigma space (sans("Nil") tau') space V_n space V_c & --> V_n \
    sans("matchlist") tau space sigma space (sans("Cons") tau' space V_h space V_t) space V_n space V_c & --> V_c space V_h space V_t
  $
  2) 略。
]

#solution(id: "any")[
  在 ML 中，我们可以定义数据类型：
  ```ocaml
  type any = Fold of (any -> any)
  ```
  这可以通过添加一个新类型 _any_、一个构造子 _Fold_ 和一个析构子 _unfold_ 来模拟#footnote[译注　原文此处称之为 _Any_ 和 _unany_，与下文的规则和代码不一致。]，它们的类型分别为
  $(sans("any") -> sans("any")) -> sans("any")$ 和 $sans("any") -> (sans("any") -> sans("any"))$，并附如下归约规则：
  #tagged($delta_(italic("any"))$, $sans("unfold") space (sans("Fold") V) --> V$)
  我们来检查这一扩展的可靠性：

  _类型保持情形_：设 $Gamma tack sans("unfold") space (sans("Fold") V) : tau$。由反演，我们知道 $tau$ 是
  $sans("any") -> sans("any")$，并且 $Gamma tack V : sans("any") -> sans("any")$，这就证明了我们的目标
  $Gamma tack V : tau$。

  _进展性情形_：设 $Gamma tack sans("unfold") V : tau$。由反演，$tau$ 必定是 $sans("any") -> sans("any")$，并且
  $Gamma tack V : sans("any")$ 成立。由分类，$V$ 必定是 $sans("Fold") V_0$。因此，$sans("unfold") V$ 可以归约。

  不动点可以在 $lambda$-演算中（或在带递归类型的 #sf[ML] 中）定义为：
  ```ocaml
  let zfix g = (fun x -> x x) (fun z -> g (fun v -> z z v))
  ```
  借助 #sf[ML] 的数据类型，即使不允许隐式的递归类型等式，也可以实现 $sans("zfix")$：
  ```ocaml
  type any = Fold of (any -> any);;
  let unfold (Fold x) = x;;
  let zfix g =
    (fun x -> unfold (x (Fold x)))
      (fun z -> Fold (g (fun v -> unfold ((unfold z) z) v)));;
  ```
]

#proofsec("proof-expr-subst")[引理 16 的证明]

设 $Gamma, x : tau_0, Gamma' tack M : tau$（*1*）且 $Gamma tack M_0 : tau_0$（*2*）。我们通过对 $M$ 进行归纳和情形分析，并对 (1) 应用反演引理，来证明 $Gamma, Gamma' tack [x |-> M_0] M : tau$（*3*）#footnote[译注　原文本证明中有若干记号笔误（抽象情形中标注类型 $tau_1$/$tau_2$ 混用且结论类型漏写参数类型；类型抽象情形中 $x : tau$ 应为 $x : tau_0$，结论环境漏写 $Gamma'$；变量情形中的绑定应属于环境本身，常量情形应使用规则 Cst），译文已按上下文改正。]。

_情形 $M$ 为 $x$_：由 (1)，必有 $tau$ 等于 $tau_0$。因此，目标 (3) 是 $Gamma, Gamma' tack M_0 : tau_0$，它由假设
(2) 经弱化得出。

_情形 $M$ 为 $y$ 且 $y != x$_：由 (1)，$y : tau$ 在上下文 $Gamma, x : tau_0, Gamma'$ 中。由于 $y != x$，去掉 $x$ 的绑定后，$y : tau$ 仍在 $Gamma, Gamma'$ 中。因此目标 (3) 由规则 #rule-name("Var") 得出。

_情形 $M$ 为 $c$_：由 (1)，$c : tau$ 在 $Delta$ 中。因此目标 (3) 由规则 #rule-name("Cst") 得出。

_情形 $M$ 为 $lambda y : tau_2. M_1$_：由 (1)，$tau$ 具有形式 $tau_2 -> tau_1$，且
$Gamma, x : tau_0, Gamma', y : tau_2 tack M_1 : tau_1$ 成立。由归纳假设，有
$Gamma, Gamma', y : tau_2 tack [x |-> M_0] M_1 : tau_1$。由规则 #rule-name("Abs")，有
$Gamma, Gamma' tack lambda y : tau_2. [x |-> M_0] M_1 : tau_2 -> tau_1$，这就是目标 (3)。

_情形 $M$ 为 $Lambda alpha. M_1$_：由 (1)，有 $Gamma, x : tau_0, Gamma', alpha tack M_1 : tau_1$，且 $tau$ 等于
$forall alpha. tau_1$。由归纳假设，有 $Gamma, Gamma', alpha tack [x |-> M_0] M_1 : tau_1$。由规则 #rule-name("Tabs")，有 $Gamma, Gamma' tack Lambda alpha. [x |-> M_0] M_1 : forall alpha. tau_1$，这就是目标 (3)。

_情形 $M$ 为 $M_1 space M_2$ 或 $M$ 为 $M_1 space tau_1$_：直接。

#proofsec("proof-type-subst")[引理 17 的证明]

证明是对 $M$ 进行归纳，并对 $Gamma, alpha, Gamma' tack M : tau$（*1*）的类型推导使用反演。我们把 $[alpha |-> tau_0]$
写作 $theta$#footnote[译注　原文写作 $[alpha |-> tau]$，与被定型的类型 $tau$ 重名；按引理 17 应为 $tau_0$。抽象情形中归纳假设的结论漏写了 $theta$，类型抽象情形的结论 $theta tau$ 应为 $theta tau_1$，均已改正。]。我们必须证明 $Gamma, theta Gamma' tack theta M : theta tau$（*2*）。

_情形 $M$ 为 $x$_：由 (1)，$x : tau$ 必定在 $Gamma, alpha, Gamma'$ 中。若 $x : tau$ 在 $Gamma$ 中，那么由类型的良构性，$alpha$ 不在 $tau$ 中自由出现。因此 $theta tau$ 是 $tau$，且 $x : theta tau$ 在 $Gamma$ 中。否则，$x : tau$ 在 $Gamma'$
中，且 $x : theta tau$ 在 $theta Gamma'$ 中。两种情况下，$x : theta tau$ 都在 $Gamma, theta Gamma'$ 中。因此，结论由规则 #rule-name("Var") 得出。

_情形 $M$ 为 $c$_：由 (1)，$c : tau$ 在 $Delta$ 中且 $tau$ 是闭的。因此 $theta tau$ 等于 $tau$，且 $c : theta tau$ 仍在 $Delta$ 中。于是结论 (2) 由规则 #rule-name("Cst") 得出。

_情形 $M$ 为 $lambda x : tau_2. M_1$_：由 (1) 和反演，有 $Gamma, alpha, Gamma', x : tau_2 tack M_1 : tau_1$，其中 $tau$
为 $tau_2 -> tau_1$。由归纳假设，$Gamma, theta(Gamma', x : tau_2) tack theta M_1 : theta tau_1$，_即_
$Gamma, theta Gamma', x : theta tau_2 tack theta M_1 : theta tau_1$。由规则 #rule-name("Abs")，有
$Gamma, theta Gamma' tack lambda x : theta tau_2. theta M_1 : theta tau_2 -> theta tau_1$，_即_ (2)。

_情形 $M$ 为 $Lambda beta. M_1$_：由 (1) 和反演，有 $Gamma, alpha, Gamma', beta tack M_1 : tau_1$，其中 $tau$ 为
$forall beta. tau_1$。由归纳假设，有 $Gamma, theta(Gamma', beta) tack theta M_1 : theta tau_1$，它等于
$Gamma, theta Gamma', beta tack theta M_1 : theta tau_1$。由规则 #rule-name("Tabs")，有
$Gamma, theta Gamma' tack Lambda beta. theta M_1 : forall beta. theta tau_1$，_即_ (2)。

_情形 $M$ 为 $M_1 space M_2$ 或 $M$ 为 $M_1 space tau_1$_：直接。

#solution(id: "distrib")[
  例如，取 $lambda f. lambda x. lambda y. (f space y, space f space x)$ 作为 $a_1$（注意序对的两个分量交换了次序），取
  $lambda f. lambda x. lambda y. (f space (f space x), space f space (f space y))$ 作为 $a_2$。
]

#solution(id: "distrib-fw")[
  例如，选择
  $
    forall alpha_1. forall alpha_2. forall phi_1. forall phi_2. (forall alpha. phi_1 (alpha) -> phi_2 (alpha)) -> phi_1 (alpha_1) -> phi_1 (alpha_2) -> phi_2 (alpha_1) times phi_2 (alpha_2)
  $
  作为 $tau_0$，其中 $phi_1$ 和 $phi_2$ 都是一元类型函数。#footnote[译注　原文将开头的全称量词写成 $Lambda$，最后一个因子误作 $phi_2 (alpha_1)$。]为 $phi_i$ 选择常函数 $lambda alpha. alpha_i$，所得类型与 $tau_1$ 只差一个空量词，第一个参数的类型是 $forall alpha. alpha_1 -> alpha_2$。#footnote[译注　原文说这一步直接恢复 $tau_1$。还需使用习题 32 中的空量词等价及箭头的相容性，单用顶层的 #rule-name("Inst-Gen") 无法消去这个量词。]为 $phi_1$ 和 $phi_2$ 都选择恒等函数 $lambda alpha. alpha$ 即可恢复 $tau_2$。
]

#solution(id: "containment")[
  1) 两个方向都由规则 #rule-name("Inst-Gen") 得出：正向蕴涵只需应用代换 $alpha |-> alpha$，反向只需对 $alpha$ 进行泛化。

  2) 规则 #rule-name("Distrib-Right") 确实是 #rule-name("Distributivity") 的特例。假定 $alpha in.not ftv(tau_1)$，并使用前面的等价（*1*），我们有
  #rules(rule(name: "Trans",
    rule(name: "Distributivity",
      $forall alpha. (tau_1 -> tau_2) <= (forall alpha. tau_1) -> (forall alpha. tau_2)$),
    rule(name: "Congruence-→", $tau_1 <= forall alpha. tau_1 space (1)$,
      $(forall alpha. tau_1) -> (forall alpha. tau_2) <= tau_1 -> (forall alpha. tau_2)$),
    $forall alpha. (tau_1 -> tau_2) <= tau_1 -> (forall alpha. tau_2)$))
  反过来，先由箭头和全称量词的相容性得到#footnote[译注　原文的反方向写成一棵以 #rule-name("Distrib-Right") 为根、以下面这棵推导为前提的推导树，隐含地使用了传递性；译文将其拆为两步，并显式使用传递性。]
  #rules(rule(name: "Congruence-∀",
    rule(name: "Congruence-→", rule(name: "Inst-Gen", $forall alpha. tau_1 <= tau_1$),
      $tau_1 -> tau_2 <= (forall alpha. tau_1) -> tau_2$),
    $forall alpha. (tau_1 -> tau_2) <= forall alpha. ((forall alpha. tau_1) -> tau_2)$))
  由于 $alpha in.not ftv(forall alpha. tau_1)$，对右端应用 #rule-name("Distrib-Right") 有
  $ forall alpha. ((forall alpha. tau_1) -> tau_2) <= (forall alpha. tau_1) -> (forall alpha. tau_2) $
  两式由传递性相接，即得 #rule-name("Distributivity")。
]

#solution(id: "pairs-bisim")[
  我们为 $lambda$-演算扩展一个二元构造子 $italic("Pair")$ 和两个一元析构子 $italic("proj")_i$（$i in {1, 2}$），并附 $delta$-规则：
  $ italic("proj")_i space (italic("Pair") space v_1 space v_2) -->_delta v_i $
  归约
  $italic("proj")_1 space (italic("Pair") space v space (lambda x. (italic("Pair") space x space x) space x)) -->_delta v$
  成立，尽管右分量把序对当作函数，无法定型。#footnote[译注　原书用 $lambda x. italic("Pair") space italic("Pair")$ 作右分量。但构造子可部分应用，这个项可以定型。]因此，无类型项上的 $delta$-归约严格包含显式良类型项上 $delta$-归约的擦除像。不过，前者确实包含后者（正向模拟）；而限制于良类型表达式时，它并不多包含任何归约（逆向模拟）。两种情形都很容易证明：
  #proof[
    设 $M$ 具有形式 $italic("proj")_i space tau_1 space tau_2 space V_0$，使得 $Gamma tack M : tau$。由类型规则的反演，$Gamma tack V_0 : tau_1 times tau_2$。由分类引理，$V_0$ 具有形式
    $italic("Pair") space tau_1 space tau_2 space V_1 space V_2$。注意 $M$ 归约到 $V_i$（*1*）；而 $ceil(M)$ 是
    $italic("proj")_i space (italic("Pair") space ceil(V_1) space ceil(V_2))$，它归约到 $ceil(V_i)$（*2*）。

    _正向情形_：设 $M -->_delta M'$。则 $M'$ 是 $V_i$，并由 (2)，$ceil(M) -->_delta ceil(V_i)$。

    _逆向情形_：设 $ceil(M) -->_delta a$。由于无类型演算中的归约是确定性的，$a$ 必定是 $ceil(V_i)$。因此，可以取
    $V_i$ 作为 $M'$。
  ]
]

#proofsec("proof-direct-sim")[引理 21 的证明]

设 $Gamma tack M : tau$ 且 $M --> M'$。我们对归约的推导进行归纳。

_情形 $(Lambda alpha. V) space tau -->_iota [alpha |-> tau] V$_：$M$ 和 $M'$ 都擦除为 $ceil(V)$。#footnote[译注　原文此情形写作 $(Lambda(alpha) space M_0) space tau -->_iota M_0[tau slash alpha]$，擦除为 $ceil(M_0)$；译文按 $iota_v$ 规则及本书的代换记号改写。]

_情形 $(lambda x : tau_0. M_1) space V_2 -->_beta [x |-> V_2] M_1$_：此时 $M$ 擦除为 $(lambda x. ceil(M_1)) space ceil(V_2)$，它归约到 $[x |-> ceil(V_2)] ceil(M_1)$，这正是 $M'$ 的擦除。#footnote[译注　这里按第 4.2.2 节的传值调用规则书写。原文还将擦除后的实参误作 $ceil(M_1)$。]

_情形 $sans("proj")_i space tau_1 space tau_2 space (V_1, V_2) -->_delta V_i$_：结论由关于 $delta$-规则的假设得出。

_情形 $M$ 为 $E[N]$、$M'$ 为 $E[N']$ 且 $N -->_z N'$_：由归纳假设，我们知道 $ceil(N)$ 与 $ceil(N')$ 之间存在某个关系（当 $z$ 为 $iota$ 时是相等，否则是 $-->_z$）。当 $z$ 为 $iota$ 时利用等式的同余性，其余情形使用规则 #rule-name("Context")。这样，$ceil(E)[ceil(N)]$ 与 $ceil(E)[ceil(N')]$ 之间——_即_ $ceil(M)$ 与 $ceil(M')$ 之间——有相同的关系#footnote[译注　原文本段把相关的项写作 $ceil(M)$、$ceil(N)$、$ceil(E[M])$，按论证应为 $ceil(N)$ 与 $ceil(N')$、$ceil(M)$ 与 $ceil(M')$。]。

#proofsec("proof-inv-erasure-val")[引理 25 的证明]

_情形 $v$ 为 $lambda x. a_1$_：由类型擦除的反演，$M$ 具有形式 $cal(R)[lambda x : tau_0. M_1]$，其中 $ceil(M_1)$ 是
$a_1$。由于 $cal(R)$ 是 $iota$-范式，它具有形式 $Lambda overline(alpha). [thin] space overline(tau)$。由于
$lambda x : tau_0. M_1$ 具有箭头类型#footnote[译注　原文作“is an arrow type”（是箭头类型）。原文本情形中的标注类型写作 $tau$，译文改记为 $tau_0$，与引理 25 的陈述一致，并避免与 $overline(tau)$ 混淆。]，$overline(tau)$ 必定为空。

_情形 $v$ 为部分应用 $c space v_1 dots space v_n$_：#footnote[译注　原文此情形“对 $n$ 归纳”；但需要对 $M_1$、$M_2$ 应用归纳假设，故译文改为沿用对 $M$ 的结构归纳。原文的后续论证为：$cal(R)_1$ 处于求值上下文中故为 $iota$-范式；由 $c$ 的元数，$M_1$ 的类型是箭头类型，故 $macron(tau)_1$ 为空；由于它被应用于 $M_2$，也不能是类型抽象，故 $cal(R)_1$ 为空；由归纳假设 $M_2$ 是值 $V_n$。其中“由元数得 $macron(tau)_1$ 为空”在尚未传入项实参时不成立，译文改为分两种情况讨论（必要时把 $macron(tau)_1$ 并入 $c$ 的类型实参），并补充了 $M_1$、$M_2$ 为 $iota$-范式的理由。]我们沿用对 $M$ 的结构归纳，证明此时 $V$ 是
$cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。若 $n$ 为零，由类型擦除的反演，$M$ 具有形式 $cal(R)[c]$，符合预期。否则，由类型擦除的反演，$M$ 是一个应用 $cal(R)_n [M_1 space M_2]$，其中 $ceil(M_1)$ 是部分应用 $c space v_1 dots space v_(n-1)$，$ceil(M_2)$ 是 $v_n$。由于 $M$ 是 $iota$-范式，函数位置上的 $M_1$ 也是 $iota$-范式。由归纳假设，$M_1$ 是一个值，具有形式
$cal(R)_1 [c space arrow(tau) space V_1 dots space V_(n-1)]$，且 $ceil(V_i) = v_i$。$cal(R)_1$ 也处于 $iota$-范式，形如 $Lambda macron(alpha)_1. [thin] space macron(tau)_1$。$M_1$ 应用于 $M_2$，必须具有箭头类型，故 $macron(alpha)_1$ 为空。若已经传入项实参，由 $c$ 的元数可知，该部分应用具有箭头类型，不能再接类型实参。若尚未传入项实参，则可将 $macron(tau)_1$ 并入 $c$ 的类型实参序列。因此可取 $cal(R)_1$ 为空。此时 $M_1$ 已是值，故实参 $M_2$ 也处于 $iota$-范式。再对 $M_2$ 应用归纳假设，得到它是一个值 $V_n$。从而 $M$ 具有所需的形式
$cal(R)_n [c space arrow(tau) space V_1 dots space V_(n-1) space V_n]$。

#proofsec("proof-cor-erasure")[推论 26 的证明]

由引理 24，$M$ 具有形式 $cal(R)[M_0 space M_2]$#footnote[译注　原文此句把 $ceil(M_0)$ 和 $ceil(M_2)$ 都称为值 $v$，译文按两者在应用中的位置分别说明。]，其中 $ceil(M_0)$ 是函数位置上的值——要么是 $lambda x. a_1$，要么是部分应用 $c space v_1 dots space v_(n-1)$——而 $ceil(M_2)$ 是实参位置上的值（第一种情形中的 $v$ 或第二种情形中的 $v_n$）。由于 $cal(R)$ 是求值上下文，$M_0 space M_2$ 处于
$iota$-范式。由于 $[thin] space M_2$ 是求值上下文，$M_0$ 处于 $iota$-范式。由引理 25，$M_0$ 是一个值 $V_0$。由于
$V_0 space [thin]$ 是求值上下文，$M_2$ 处于 $iota$-范式。由引理 25，它必定是一个值 $V$#footnote[译注　原文误作 $V_0$，与函数部分的值重名。]。

此外，由引理 25，$V_0$ 要么是
- $Lambda overline(alpha). lambda x : tau. M_1$。由于 $V_0$ 处于应用位置，$overline(alpha)$ 实际上必定为空。于是 $M$
  具有形式 $cal(R)[(lambda x : tau. M_1) space V]$，符合预期。
- $cal(R)_0 [c space arrow(tau) space V_1 dots space V_(n-1)]$。由于 $V_0$ 处于求值上下文中，$cal(R)_0$ 是
  $iota$-范式，因此具有形式 $Lambda arrow(alpha). [thin] space macron(tau)_0$。由于 $V_0$ 处于应用位置，$arrow(alpha)$ 必定为空。同引理 25 的证明，若 $c$ 已有项实参，则该部分应用具有箭头类型，不能再接类型实参。若尚无项实参，则可将 $macron(tau)_0$ 并入 $arrow(tau)$。因此可取 $macron(tau)_0$ 为空。#footnote[译注　原文此处仅作“由 $d$ 的元数，该应用是部分应用且具有箭头类型，因此 $macron(tau)_0$ 必为空”，其中 $d$ 应为 $c$；且尚无项实参时该论证不成立，译文按引理 25 证明的处理方式改写。]于是，取 $V$
  作为 $V_n$，项 $M$ 具有形式 $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，符合预期。

#solution(id: "eml")[
  取 $(lambda x : tau_0. Lambda alpha. lambda y : alpha. y) space M_0$ 作为 $M$#footnote[译注　原文误作 $lambda alpha : y. y$。]，其中 $Gamma tack M_0 : tau_0$。我们有
  $Gamma tack_sans(F) M : forall alpha. alpha -> alpha$，其中 $M$ 在语法上属于 #sf[ML]，但不能在 #sf[ML] 中定型，因为函数体不能具有多态类型。
]

// ---------------------------------------------------------------------------
= 存在类型 <gloss-cps>

如果每一种中间语言都采用_显式类型_，且每个编译阶段都将有类型的程序转换为下一种中间语言中的有类型程序，就称这样的编译为_保类型编译_。

保类型编译有多种用途。它有助于调试编译器，类型可以指导优化，也可以用于生成_携带证明的代码_。证明编译保持类型，还可以作为证明编译保持_语义_的第一步 (Chlipala, 2007)。

此外，保类型编译颇具挑战性，因为它揭示出：在目标语言中编码源语言的构造，通常需要更丰富的类型系统。有时，一种编码后来会成为源语言中直接使用的编程惯用法。这样的例子有好几个：闭包转换需要用存在类型扩展语言，而存在类型本身恰好非常有用。闭包本身就是一种简单形式的对象。去函数化可以在某些特定程序上手工完成，_例如_在 Web 应用中用于监控计算。

Morrisett _et al._ (1999) 的一篇经典论文展示了如何从 System #sf[F] 一路编译到“有类型汇编语言”，并沿途保持类型。其主要阶段有：
+ _CPS 转换_确定求值顺序，为中间计算命名，并使所有函数调用成为尾调用。
+ _闭包转换_使环境和闭包显式化，得到的程序中每个函数都是闭的。
+ 显式表示元组的分配和初始化。
+ 显式表示调用约定，并用机器寄存器替换变量（寄存器的数目没有上限）。

一般而言，一个保类型的编译阶段不仅涉及_项_的翻译（把 $M$ 映射为 $sem(M)$），还涉及_类型_的翻译（把 $tau$ 映射为
$sem(tau)$），并具有如下性质：
$ Gamma tack M : tau quad "蕴涵" quad sem(Gamma) tack sem(M) : sem(tau) $
类型翻译蕴含了丰富的信息，仅凭它通常就能推知项的翻译形式。

== 走向有类型的闭包转换 <gloss-closure-passing>

一等函数可以出现在其他函数的体中，因此它们自己的体可能包含自由变量；求值时，这些变量在执行环境里绑定到值。由于一等函数可以作为值返回，从而在定义它的环境之外被使用，函数值中必须保存其执行环境。_闭包_就是把一等函数的代码与其运行时环境打包在一起，使所得的函数值成为闭项，_即_独立于运行时环境，从而可以传给另一个函数，在不同的运行时环境中调用。闭包也可以用来表示递归函数，以及 object-as-record-of-methods 范式中的对象。

下面，_源_演算具有_一元_ $lambda$-抽象，它们可以有自由变量；而_目标_演算具有_二元_ $lambda$-抽象，它们必须是
_闭的_。在目标语言中，我们还使用元组上的模式匹配。这一翻译是朴素的，因为它不对多参数函数作特殊处理。有人会说这是特性而非局限，而且（如果需要）“反柯里化”无论如何都应作为单独的保类型阶段来做。不过，闭包转换也很容易扩展到
$n$ 元函数。

闭包转换至少有两种变体：在 _closure-passing_ 变体中，闭包和环境是同一个内存块；在 _environment-passing_ 变体中，环境是一个单独的块，闭包指向它。这一选择对项的翻译影响很小。closure-passing 能更好地支持简单的递归函数，但对相互递归的函数就不那么显然了。closure-passing 优化了闭函数的情形：不必创建闭包——可以直接传递代码指针 (Steckler and Wand, 1997)。然而，这一选择对类型翻译的影响更大：closure-passing 变体需要更多的类型论机制（_递归类型_和_行_）。

closure-passing 变体如下：
#let bl(x) = text(fill: blue, x)
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(#bl($italic("clo")$), x). sans("let") (\_, x_1, dots, x_n) = #bl($italic("clo")$) sans("in") sem(a) sans("in") \
  & quad #bl($(italic("code"), x_1, dots, x_n)$) \
  \
  sem(a_1 space a_2) & = sans("let") #bl($italic("clo")$) = sem(a_1) sans("in") \
  & quad sans("let") italic("code") = sans("proj")_0 #bl($italic("clo")$) sans("in") \
  & quad italic("code") space (#bl($italic("clo")$), sem(a_2))
$
其中 ${x_1, dots, x_n}$ 是 $fv(lambda x. a)$（_code_ 和 _clo_ 须选用新鲜变量，以免发生捕获）。注意，环境的布局只需要在闭包分配处知道，而不需要在调用处知道。特别地，$sans("proj")_0 italic("clo")$ 不需要知道 _clo_ 的大小。

environment-passing 变体如下：
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(#bl($italic("env")$), x). sans("let") (x_1, dots, x_n) = #bl($italic("env")$) sans("in") sem(a) sans("in") \
  & quad (italic("code"), #bl($(x_1, dots, x_n)$)) \
  \
  sem(a_1 space a_2) & = sans("let") (italic("code"), #bl($italic("env")$)) = sem(a_1) sans("in") \
  & quad italic("code") space (#bl($italic("env")$), sem(a_2))
$
其中 ${x_1, dots, x_n} = fv(lambda x. a)$。

为了理解保类型的闭包转换，我们先关注 environment-passing 变体。如何使闭包转换_保类型_？关键问题是为类型翻译找到一个合理的定义。特别地，函数类型的翻译 $sem(tau_1 -> tau_2)$ 是什么？我们再来考察闭包分配代码。设
$Gamma tack lambda x. a : tau_1 -> tau_2$。不失一般性地（见注记 5）假设 $dom(Gamma)$ 恰好是 $fv(lambda x. a)$，_即_
${x_1, dots, x_n}$。若 $Gamma$ 是 $x_1 : tau'_1; dots; x_n : tau'_n$，我们把
$x_1 : sem(tau'_1); dots; x_n : sem(tau'_n)$ 写作 $sem(Gamma)$。滥用记号，我们也在类型位置上用 $sem(Gamma)$ 表示元组类型 $sem(tau'_1) times dots times sem(tau'_n)$。

由假设，我们有 $sem(Gamma), x : sem(tau_1) tack sem(a) : sem(tau_2)$，所以 _env_ 的类型为 $sem(Gamma)$，_code_ 的类型为 $(sem(Gamma) times sem(tau_1)) -> sem(tau_2)$，整个闭包的类型为
$((sem(Gamma) times sem(tau_1)) -> sem(tau_2)) times sem(Gamma)$。那么，我们能否采用
$((sem(Gamma) times sem(tau_1)) -> sem(tau_2)) times sem(Gamma)$ 作为 $sem(tau_1 -> tau_2)$ 的定义？

当然不能。$Gamma$ 不能凭空出现在右端，否则类型翻译就没有良好定义。函数类型的翻译 $sem(tau_1 -> tau_2)$ 不能依赖于 $a$ 的自由变量的类型。事实上，_我们需要统一的类型翻译_，不只是因为这样更好，而是因为它描述了一种_统一的调用约定_。如果具有不同环境大小或布局的闭包得到不同的类型，那么我们将无法翻译良类型的代码：$sans("if") dots sans("then") lambda x. x + y sans("else") lambda x. x$。此外，我们希望函数调用被统一地翻译，而不需要知道闭包环境的大小和布局。

唯一合理的解决方案是：$exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$。对环境类型的_存在量化_
抽象掉了大小和布局上的差异。保留下来的信息恰好足以保证把代码应用于环境是合法的：这通过让变量 $alpha$ 在右侧出现两次来表达。

存在量化还提供了一种_安全性_。调用者除了把环境作为参数传给代码之外，不能对它做任何事。特别地，它不能检查或修改环境。例如，在源语言中，下面的编码风格保证了无论 $f$ 被如何使用，引用 $x$ 中存放的整数始终为偶数：
$ sans("let") f = sans("let") x = sans("ref") 0 sans("in") lambda(). x := (! x + 2); ! x $
闭包转换之后，引用 $x$ 可以通过 $f$ 的闭包访问到。一个恶意的、无类型的客户端可以向 $x$ 写入一个奇数值。然而，一个
_良类型的_客户端却无法做到。这一编码不仅是保类型的，而且是_完全抽象的_：它保持（一个有类型版本的）观察等价（Ahmed and Blume, 2008）。

#remark[
  为了在每个 $lambda$-抽象处支持假设 $dom(Gamma) = fv(lambda x. a)$，可以引入一条（可容许的）_弱化_规则：
  #rules(rule(name: "Weakening", $Gamma_1; Gamma_2 tack a : tau$, $x fresh a$,
    $Gamma_1; x : tau'; Gamma_2 tack a : tau$))
  从结论向上构造推导时，在每个 $lambda$-抽象处优先用弱化规则去掉未使用的绑定，即可满足这一假设，使闭包具有_最小环境_。（有时也可能有意不使用最小环境，_例如_为了让多个闭包共享环境。）
]

== 存在类型

除了全称类型之外，还可以用_存在类型_扩展 System #sf[F]：
$ tau ::= dots | exists alpha. tau $
与全称类型的情形一样，项和类型规则有_类型传递_和_类型擦除_两种解释，而在后一种解释中又有_显式_和_隐式_两种版本。我们先来看类型擦除的解释，并用显式记号引入和消去存在类型。

=== Church 风格（显式类型）的存在类型

存在量词的引入和消去如下：
#rules(
  rule(name: "Pack", $Gamma tack M : [alpha |-> tau'] tau$,
    $Gamma tack sans("pack") tau', M sans("as") exists alpha. tau : exists alpha. tau$),
  rule(name: "Unpack", $Gamma tack M_1 : exists alpha. tau_1$, $Gamma, alpha, x : tau_1 tack M_2 : tau_2$,
    text(fill: blue, $alpha fresh tau_2$),
    $Gamma tack sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2 : tau_2$),
)
附加条件 #text(fill: blue, $alpha fresh tau_2$) 在这里是_必需的_，用以保证结论的良构性。若在判断中显式写出良构性条件，就可以用 $Gamma tack tau_2$ 代替这个附加条件。第二个前提要求 $alpha fresh Gamma$，而在 $Gamma$ 中良构的 $tau_2$ 自然不能含有自由的 $alpha$。

注意存在类型与全称类型之间_并不完美_的对偶性，回顾如下：
#rules(
  rule(name: "TAbs", $Gamma, alpha tack M : tau$, $Gamma tack Lambda alpha. M : forall alpha. tau$),
  rule(name: "TApp", $Gamma tack M : forall alpha. tau$, $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
这提示了一种更简单的消去形式，大概像这样：
#tagged(text(fill: blue, style: "italic")[错误！],
  rule($Gamma tack M : exists alpha. tau$, $Gamma, alpha tack sans("unpack") M : tau$))
非形式地，这可以表示：如果 $M$ 对某个_未知的_ $alpha$ 具有类型 $tau$，那么它就具有类型 $tau$，其中 $alpha$ 是“新鲜的”。遗憾的是，这是一条错误的规则，因为我们可以立即对 $alpha$ 进行_全称_量化，得出 $Gamma tack Lambda alpha. sans("unpack") M : forall alpha. tau$。这是荒谬的！这就把包中某个未知的见证类型当成了任意类型。#footnote[译注　原文此判断写作 $Gamma tack M : forall alpha. tau$，把整个项简写为 $M$，此处改为 $Gamma tack Lambda alpha. sans("unpack") M : forall alpha. tau$。“这就把……当成了任意类型”一句为译者所加。下句所讨论的前提 $Gamma, alpha tack M : exists alpha. tau$ 与上面规则所列的前提也有出入，此处照原文译出。]把前提 $Gamma, alpha tack M : exists alpha. tau$ 替换为 $Gamma tack M : exists alpha. tau$ 与
$alpha in dom(Gamma)$ 的合取，只会使规则更加宽松，所以无济于事。

正确的消去规则必须迫使存在包的_使用_方式不依赖于 $alpha$ 的具体取值。因此，消去规则必须控制包的_使用者_或_续延_（后续计算）——也就是项 $M_2$。限制 $alpha fresh tau_2$ 阻止了写出“$sans("let") alpha, x = sans("unpack") M_1 sans("in") x$”，它等价于上面讨论的不可靠的“$sans("unpack") M$”。$alpha$ 在 $M_2$ 内被绑定，这就迫使 $M_2$ 抽象地对待它。事实上，$M_2$
必须对 $alpha$ 是_多态的_。规则可以写成：
#rules(rule($Gamma tack M_1 : exists alpha. tau_1$,
  $Gamma tack Lambda alpha. lambda x. M_2 : forall alpha. tau_1 -> tau_2$, $alpha fresh tau_2$,
  $Gamma tack sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2 : tau_2$))
或者，更经济地：
#rules(rule($Gamma tack M_1 : exists alpha. tau_1$, $Gamma tack M_0 : forall alpha. tau_1 -> tau_2$,
  $alpha fresh tau_2$, $Gamma tack sans("unpack") M_1 space M_0 : tau_2$))
其中 $M_0$ 会求值为形如 $Lambda alpha. lambda x. M_2$ 的值。

甚至可以把“$sans("unpack")$”看作一个_常量_，它具有所有类型
$(exists alpha. tau_1) -> (forall alpha. (tau_1 -> tau_2)) -> tau_2$，也可以用 $beta$ 代表任意结果类型 $tau_2$，写成
$forall beta. (exists alpha. tau) -> (forall alpha. (tau -> beta)) -> beta$，还可进一步写成
$(exists alpha. tau) -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$，因为 $beta$ 不应在 $tau$ 中自由出现。于是我们引入一个常量_族_“$sans("unpack")_(exists alpha. tau)$”，其类型为
$(exists alpha. tau) -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$。#footnote[译注　原文此处及上一处均写作 $exists alpha. tau -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$，此处为 $exists alpha. tau$ 加上括号以明确其辖域。]注意代表 $tau_2$ 的变量 $beta$ 在 $alpha$
之前被绑定，所以它自然不能被实例化为一个提及 $alpha$ 的类型。这反映了附加条件 $alpha fresh tau_2$。如果需要，“$sans("pack")_(exists alpha. tau)$”也可以看作一个类型为 $forall alpha. (tau -> exists alpha. tau)$ 的常量。类似地，我们可以引入一个具有所有类型 $[alpha |-> tau'] tau -> exists alpha. tau$ 的常量 $sans("pack")$，这些类型可以合并为类型 $forall alpha. (tau -> exists alpha. tau)$。

总之，带存在类型的 System #sf[F] 也可以用以下两个常量族来表述。#footnote[译注　原文作“two families of constants of constants”，“of constants”重复。下面 $sans("unpack")_(exists alpha. tau)$ 的类型原文写作 $exists alpha. tau -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$，此处为 $exists alpha. tau$ 加上括号。]
#tagged($(Delta_exists)$, $
  sans("pack")_(exists alpha. tau) & : forall alpha. (tau -> exists alpha. tau) \
  sans("unpack")_(exists alpha. tau) & : (exists alpha. tau) -> forall beta. ((forall alpha. (tau -> beta)) -> beta)
$)
它们可以这样读：对_任意_ $alpha$，如果你有一个 $tau$，那么对_某个_ $alpha$，你就有一个 $tau$；反过来，如果对_某个_
$alpha$，你有一个 $tau$，那么（对任意 $beta$）如果你想从 $exists alpha. tau$ 得到一个 $beta$，你必须提供一个函数，它对
_任意_ $alpha$ 都能从一个 $tau$ 得到一个 $beta$。这有点让人想起普通一阶逻辑中的事实：$exists x. F$ 等价于（并且可以定义为）$not (forall x. not F)$。

还可以更进一步，把存在类型完全编码为全称类型。这一编码实际上是保类型翻译的一个小例子！类型翻译就是_双重否定_：
#tagged([若 $beta fresh tau$], $sem(exists alpha. tau) = forall beta. ((forall alpha. (sem(tau) -> beta)) -> beta)$)
如果翻译要保类型，那么项的翻译实际上几乎没有选择余地：
$
  sem(sans("pack")_(exists alpha. tau)) & : forall alpha. (sem(tau) -> sem(exists alpha. tau)) \
  & = #bl($Lambda alpha. lambda x : sem(tau). Lambda beta. lambda k : forall alpha. (sem(tau) -> beta). k space alpha space x$) \
  sem(sans("unpack")_(exists alpha. tau)) & : sem(exists alpha. tau) -> forall beta. ((forall alpha. (sem(tau) -> beta)) -> beta) \
  & = #bl($lambda x : sem(exists alpha. tau). x$)
$
这一编码是一种_续延传递变换_。它源自 Reynolds (1983)，不过在逻辑中还有更古老的渊源。

当存在类型被表述为常量时，其语义是把 $sans("pack")_(exists alpha. tau)$ 看作一元构造子、把
$sans("unpack")_(exists alpha. tau)$ 看作一元析构子来定义的，归约规则如下：
#tagged($(delta_exists)$, $
  sans("unpack")_(exists alpha. tau_0) (sans("pack")_(exists alpha. tau) space tau' space V) quad --> quad
  Lambda beta. lambda y : forall alpha. tau -> beta. y space tau' space V
$)

#exercise(id: "exists-delta")[
  证明这条 $delta$-规则对于类型属于 $Delta_exists$ 的常量满足进展性和主体归约的假设。（你可以假定标准引理仍然成立。）
]

#exercise(id: "exists-delta-strict")[
  存在类型的 $delta_exists$ 归约是宽松的，它允许归约类型错误的项。给出该规则的一个更严格的版本。关于 $delta$-规则的主体归约和进展性的证明（习题 35）需要做哪些修改？
]

注意，我们的 $delta_exists$-归约把“对 pack 的结果执行 unpack”归约为一个多态函数，它把自己的参数应用于被打包的值。这仍然是一种续延传递风格的编码。似乎更自然的做法是把 $sans("unpack")_(exists alpha. tau)$ 当作二元析构子，从而避免这一中间步骤，得到更直观的归约规则：
#tagged($(delta_exists)$, $
  sans("unpack")_(exists alpha. tau_0) (sans("pack")_(exists alpha. tau) space tau' space V) space tau_1 space (Lambda alpha. lambda x : tau. M)
  quad --> quad [x |-> V][alpha |-> tau'] M
$)
然而，这不符合我们的框架及其常量元数的概念：在那里，所有类型参数都必须先于值参数传入，二者不能交错。我们的框架可以扩展以容纳上述 $delta$-规则，但表述会变得繁琐。

或者，如果存在类型是原始的，其语义通过如下扩展值和求值上下文来定义：
$
  V ::= dots | sans("pack") tau', V sans("as") tau #h(3em)
  E ::= dots | sans("pack") tau', [thin] sans("as") tau | sans("let") alpha, x = sans("unpack") [thin] sans("in") M
$
并添加如下归约规则：
$
  sans("let") alpha, x = sans("unpack") (sans("pack") tau', V sans("as") tau) sans("in") M --> [alpha |-> tau'][x |-> V] M
$

#exercise[
  检查 System #sf[F] 的主体归约和进展性证明可以扩展到存在类型。（只需检查新情形，假定标准引理仍然成立。）
]

存在类型的归约规则会析构它的参数。因此，只有当 $M_1$ 本身是一个打包表达式时——$M_1$ 是值（或处于头范式）时正是如此——
$sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 才能被归约。这与 $sans("let") x : tau = M_1 sans("in") M_2$ 形成对比，在后者中 $M_1$ 不必被求值，可以是一个应用（_例如_在传名调用或强归约中）。

#exercise(id: "unpack-nonvalue")[
  当 $M_1$ 不是值时，$sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 的归约可能有问题。用一个例子说明这一点。（提示可倒过来读：式达表件条用使。）
]

人们可能会问，pack 构造是否过于冗长：规则 #rule-name("Pack") 中的类型见证标注 $tau'$ 难道不是多余的吗？$M$ 的类型
$tau_0$ 完全由 $M$ 以及被打包的值的给定类型 $exists alpha. tau$ 决定。#footnote[译注　原文此处如此表述；严格说，$M$ 的类型 $tau_0$ 仅由 $M$（在当前上下文中）决定，而见证类型 $tau'$ 则由 $tau_0$ 与给定的 $exists alpha. tau$ 通过匹配确定。]检查 $tau_0$ 是否具有形式 $[alpha |-> tau'] tau$
是一个二阶类型匹配问题，并不难。然而，归约规则需要见证类型 $tau'$。如果它不可用，就必须在归约过程中计算它。那样归约规则就不再是纯粹的重写。为了简单，显式类型的语言保留见证类型；而在表层语言中可以省略它，并通过二阶匹配重建。

=== 隐式类型的存在类型

直观上，pack 和 unpack 只是可以被类型擦除丢弃的类型信息。更确切地说，$sans("pack") tau', M sans("as") exists alpha. tau$ 的擦除是 $ceil(M)$（译注　原文此处 $exists alpha. tau$ 重复了一次），而
$sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 的擦除是 let 绑定 $sans("let") x = ceil(M_1) sans("in") ceil(M_2)$。#footnote[译注　原文此处的擦除结果写作 $M$ 和 $sans("let") x = M_1 sans("in") M_2$，未加擦除记号；此处写作 $ceil(M)$、$ceil(M_1)$、$ceil(M_2)$ 以明确是子项的擦除。]类型擦除之后，隐式类型 System #sf[F] 中存在类型的类型规则如下：
#rules(
  rule(name: "iF-Unpack", $Gamma tack a_1 : exists alpha. tau_1$,
    $Gamma, alpha, x : tau_1 tack a_2 : tau_2$, $alpha fresh tau_2$,
    $Gamma tack sans("let") x = a_1 sans("in") a_2 : tau_2$),
  rule(name: "iF-Pack", $Gamma tack a : [alpha |-> tau'] tau$, $Gamma tack a : exists alpha. tau$),
)
注意，这里的 let 绑定并不是当作立即应用的语法糖来类型检查的。它的语义保持不变：
$
  E ::= dots | sans("let") x = [thin] sans("in") M #h(4em)
  sans("let") x = V sans("in") M --> [x |-> V] M
$
（译注　原文求值上下文文法中漏写了“$|$”。）语义仍然是类型擦除的吗？是的，但有一个微妙之处！这只在传值调用中成立。在传名调用语义中，let 绑定的表达式在参数代换之前不会被归约，也就是说，规则会是：
$ sans("let") x = a_1 sans("in") a_2 --> [x |-> a_1] a_2 $
在有存在类型的情况下，这会破坏主体归约！这最早是由 Sørensen 和 Urzyczyn (2006) 注意到的。另见 Fujita and Schubert (2009, §9)。

为了看清这一点，令 $tau_0$ 为 $exists alpha. (alpha -> alpha) -> (alpha -> alpha)$，令 $v_0$ 为类型 $sans("bool")$ 的一个值。然后，令 $v_1$ 和 $v_2$ 为类型 $tau_0$ 的两个值，具有不相容的见证类型，例如取
$lambda f. lambda x. 1 + (f space (1 + x))$ 和
$lambda f. lambda x. italic("not") space (f space (italic("not") space x))$。令 $v$ 为类型 $sans("bool") -> tau_0$ 的函数 $lambda b. sans("if") b sans("then") v_1 sans("else") v_2$，它根据参数 $b$ 返回 $v_1$ 或 $v_2$ 之一（译注　原文此处大写为 $V_1$、$V_2$，与前文的 $v_1$、$v_2$ 不一致）。于是我们有归约
$
  a_1 quad = quad sans("let") x = v space v_0 sans("in") x space (x space (lambda y. y)) quad --> quad
  v space v_0 space (v space v_0 space (lambda y. y)) quad = quad a_2
$
类型判断 $emptyset tack a_1 : exists alpha. alpha -> alpha$ 成立，而对任何 $tau$，$emptyset tack a_2 : tau$ 都不成立。事实上，项 $a_1$ 是良类型的，因为 $v space v_0$ 具有类型 $tau_0$，因此可以假定 $x$ 对某个未知类型 $beta$ 具有类型
$(beta -> beta) -> (beta -> beta)$，而 $lambda y. y$ 具有类型 $beta -> beta$。然而，没有外层的存在类型时，$v space v_0$ 只能被定型为 $(forall alpha. alpha -> alpha) -> exists alpha. (alpha -> alpha)$，因为函数返回的值需要
$alpha$ 的不同见证。这对其参数要求过高：外层应用要求实参具有全称类型，但内层应用得到的只是存在类型，因此外层应用不是良类型的。

是否可以允许_隐式解包_呢？例如，可以规定：如果某个表达式是一个良类型 let 绑定的展开，那么它也是良类型的：
#rules(rule($Gamma tack a_1 : exists alpha. tau_1$, $Gamma, alpha, x : tau_1 tack a_2 : tau_2$,
  $alpha fresh tau_2$, $Gamma tack [x |-> a_1] a_2 : tau_2$))
然而，这条规则不太令人满意，因为它不具有逻辑规则的特点。此外，它修补了前面的例子，但对一般情形无济于事：选取一个在一步归约之后仍不是值的 $a_1$。然后，在 let 展开之后，归约 $a_1$ 的两次出现之一。结果就不再具有形式 $[x |-> a_1] a_2$。

总之，存在类型颇为棘手：如果在被解包的表达式尚未归约到头范式时就展开 let 绑定，主体归约性质便会失效。#footnote[译注　原文作“The subject reduction property breaks if reduction is not restricted to expressions in head-normal forms”（若归约不限于头范式的表达式，主体归约性质便会失效），此处按上文讨论的情形意译。]不过不受限制的归约仍然是安全的，因为良类型性最终可以通过进一步的归约得到恢复——因此进展性永远不会失效。

有趣的是，存在类型的 CPS 编码 (1) 要求先将包求值 (2)，然后才能解包 (3) 并进行代换 (4)。
$
  sem(sans("unpack") a_1 space (lambda x. a_2)) & = sem(a_1) space (lambda x. sem(a_2)) && #h(6em) bold((1)) \
  & --> (lambda k. k space sem(a)) space (lambda x. sem(a_2)) && #h(6em) bold((2)) \
  & --> (lambda x. sem(a_2)) space sem(a) && #h(6em) bold((3)) \
  & --> [x |-> sem(a)] sem(a_2) && #h(6em) bold((4))
$
在传值调用设定中，$lambda k. k space sem(a)$ 会来自 $sem(sans("pack") a)$ 的归约，_即_来自
$(lambda x. lambda k. k space x) space sem(a)$ 的归约，所以此时 $a$ 已经是值 $v$。在其他求值策略下，$a$ 本身可以不是值，只须先把 $a_1$ 归约到形如 $lambda k. k space sem(a)$ 的头范式。#footnote[译注　原文在此将续延 $k$ 与它的参数写反，打包函数的两个形参也相应颠倒。这里依第 5.2.1 节的编码和第 (3) 步订正。]

=== #sf[ML] 中的存在类型 <gloss-iso-existential-type>

#let cg(x) = $lr(⟪ #x ⟫)$
如果想用存在类型扩展 #sf[ML] 会怎样？存在类型的完全类型推断是不可判定的，就像全称类型的类型推断一样。然而，如果借助用户提供的_标注_来指明在何处打包和解包，在 #sf[ML] 中引入存在类型就很容易。

这种 _iso-existential_ 方法是由 Läufer 和 Odersky (1994) 提出的。iso-existential types 被显式_声明_，很像数据类型：
$
  D space macron(alpha) approx exists macron(beta). tau #h(3em)
  "若" ftv(tau) subset.eq macron(alpha) union macron(beta) quad "且" quad macron(alpha) fresh macron(beta)
$
这引入了两个常量，具有如下类型模式：
$
  sans("pack")_D : forall macron(alpha) macron(beta). tau -> D space macron(alpha) #h(4em)
  sans("unpack")_D : forall macron(alpha) gamma. D space macron(alpha) -> (forall macron(beta). (tau -> gamma)) -> gamma
$
（与基本的同构递归类型比较，在那里 $macron(beta) = emptyset$。）

遗憾的是，$sans("unpack")_D$ 的“类型模式”_不是_ #sf[ML] 的类型模式。一个解决办法是使 $sans("unpack")_D$ 成为一个二元原始构造，而不是常量，并附带一条_特设的_类型规则：
#rules(
  rule(name: [Unpack#sub[$D$]], $Gamma tack M_1 : D space macron(tau)$,
    $Gamma tack M_2 : forall macron(beta). ([macron(alpha) |-> macron(tau)] tau -> tau_2)$,
    $macron(beta) fresh macron(tau), tau_2$, $Gamma tack sans("unpack")_D M_1 space M_2 : tau_2$),
  [其中 $D space macron(alpha) approx exists macron(beta). tau$],
)
我们之前在 System #sf[F] 中见过这条规则的一个版本；这是一个 #sf[ML] 版本。项 $M_2$ 必须是多态的，这可以由 #rule-name("Gen") 来保证。

iso-existential types 与 #sf[ML] 的类型推断完全相容。常量 $sans("pack")_D$ 具有一个 #sf[ML] 类型模式，因此可以按通常的方法处理。构造
$sans("unpack")_D$ 导出如下约束生成规则（参见 §9）：
$
  cg(sans("unpack")_D M_1 space M_2 : tau_2) quad = quad
  exists macron(alpha). (cg(M_1 : D space macron(alpha)) and forall macron(beta). cg(M_2 : tau -> tau_2))
$
其中 $D space macron(alpha) approx exists macron(beta). tau$，并且_不失一般性_地
$macron(alpha) macron(beta) fresh M_1, M_2, tau_2$。注意，在_需要_多态的地方出现了一个全称量化的约束。

在实践中，Läufer 和 Odersky 建议把 iso-existential types 与代数数据类型融合起来。Haskell 中相应的语法有些古怪：
$ sans("data") D space macron(alpha) = sans("forall") macron(beta). ell space tau $
其中 $ell$ 是一个数据构造子。对消去构造 $sans("case") M_1 sans("of") ell space x -> M_2$，可按下式生成类型约束：
$
  cg(sans("case") M_1 sans("of") ell space x -> M_2 : tau_2) quad = quad
  exists macron(alpha). (cg(M_1 : D space macron(alpha)) and forall macron(beta). sans("def") x : tau sans("in") cg(M_2 : tau_2))
$
其中不失一般性地 $macron(alpha) macron(beta) fresh M_1, M_2, tau_2$。

#[*例*] 定义 $sans("Any") approx exists beta. beta$。下面这段试图提取包中原始内容的代码会失败：
$
  cg(sans("unpack")_sans("Any") M_1 space (lambda x. x) : tau_2) quad = quad
  cg(M_1 : sans("Any")) and forall beta. cg(lambda x. x : beta -> tau_2) quad forces quad
  forall beta. beta = tau_2 quad equiv quad sans("false")
$
现在，定义 $D space alpha approx exists beta. (beta -> alpha) times beta$。把 $beta$ 当作抽象类型的客户端可以通过类型检查：
$
  & cg(sans("unpack")_D M_1 space (lambda(f, y). f space y) : tau) \
  = & exists alpha. (cg(M_1 : D space alpha) and forall beta. cg(lambda(f, y). f space y : ((beta -> alpha) times beta) -> tau)) \
  equiv & exists alpha. (cg(M_1 : D space alpha) and forall beta. sans("def") f : beta -> alpha; y : beta sans("in") cg(f space y : tau)) \
  equiv & exists alpha. (cg(M_1 : D space alpha) and forall beta. tau = alpha) \
  equiv & exists alpha. (cg(M_1 : D space alpha) and tau = alpha) \
  equiv & cg(M_1 : D space tau)
$

#remark[
  我们复用上面定义的冻结计算的类型 $D space alpha approx exists beta. (beta -> alpha) times beta$。设给定一个元素类型为
  $D space tau_1$ 的列表 $l$。设给定一个类型为 $tau_1 -> tau_2$ 的函数 $g$。我们可以把这个列表变换为一个由类型为
  $D space tau_2$ 的冻结计算组成的新列表 $l'$（并不实际运行任何计算）。
  ```ocaml
  List.map (fun (D (f, y)) -> D ((fun z -> g (f z)), y)) l
  ```
  我们可以把这段代码推广为一个高阶函数，以 $g$ 和 $l$ 为参数，返回 $l'$。原文称下面的代码无法通过类型检查。#footnote[译注　两处代码都按上文补入了列表实参 $l$，并用 OCaml 语法表示。采用下一节的 GADT 声明时，OCaml 能推断出 `lift : ('a -> 'b) -> 'a d list -> 'b d list`。见证类型在构造新的 `D` 时再次被隐藏，因而这个例子本身不会发生类型逃逸。]
  ```ocaml
  let lift g l = List.map (fun (D (f, y)) -> D ((fun z -> g (f z)), y)) l
  ```
  原文给出的理由是，在表达式 $sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 中，$x$ 的出现只能传给多态函数，以使
  $x$ 的类型 $alpha$ 不会逃逸出其作用域。也就是说，一等存在类型也要求一等全称类型！
]

Mitchell 和 Plotkin (1988) 指出，存在类型为解释_抽象类型_提供了一种手段。例如，以下类型
$
  exists sans("stack"). {italic("empty") : sans("stack"); space italic("push") : sans("int") times sans("stack") -> sans("stack"); space italic("pop") : sans("stack") -> sans("option") (sans("int") times sans("stack"))}
$
规定了整数栈的一种抽象实现。

遗憾的是，人们很快注意到消去规则太笨拙，单靠存在类型无法设计_模块系统_ (Harper and Pierce, 2005)。Montagu 和 Rémy
(2009) 在若干重要方面使存在类型_更加灵活_，并论证它们最终也许能够解释模块。

=== #sf[OCaml] 中的存在类型

有趣的是，OCaml 最早是通过抽象类型和一等模块提供存在类型的。现在，存在类型也可以作为广义代数数据类型（GADT）的一个退化情形来使用，这与上面描述的方法一致。

例如，可以定义前面冻结计算的数据类型：
```ocaml
type 'a d = D : ('b -> 'a) * 'b -> 'a d
let freeze f x = D (f, x)
let run (D (f, x)) = f x
```
下面是用模块写的等价但更冗长的代码：
```ocaml
module type D = sig type b type a val f : b -> a val x : b end
let freeze (type u) (type v) f x =
  (module struct type b = u type a = v let f = f let x = x end :
    D with type a = v);;
let run (type u) (module M : D with type a = u) = M.f M.x
```

== 有类型的闭包转换

有了存在类型，我们现在可以重新审视有类型的闭包转换。

=== 采用 environment-passing 的闭包转换 <gloss-fix-pack>

回想一下，我们得出的结论是箭头类型的翻译 $sem(tau_1 -> tau_2)$ 必须是
$exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$。我们来证明可以翻译表达式以保持良类型性，_即_
使 $Gamma tack M : tau$ 蕴涵 $sem(Gamma) tack sem(M) : sem(tau)$。设 $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$ 且
$dom(Gamma) = {x_1, dots, x_n} = fv(lambda x : tau_1. M)$。现在我们可以用一个存在类型隐藏对 $Gamma$ 的依赖：#footnote[译注　原文假设写作 $Gamma tack lambda x. M : tau_1 -> tau_2$ 和 $dom(Gamma) = {x_1, dots x_n}$，此处补上类型标注 $tau_1$ 与逗号，与下文 $sem(lambda x : tau_1. M)$ 一致。下面代码中，原文写作 $sans("let") (x_1, dots x_n : sem(Gamma)) = italic("env")$ 和 $sans("as") exists alpha ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$，此处改为 $sans("let") (x_1, dots, x_n) : sem(Gamma) = italic("env")$，并在 $exists alpha$ 后补上点号。]
#let bl(x) = text(fill: blue, x)
$
  sem(lambda x : tau_1. M) & = sans("let") italic("code") : #bl($(sem(Gamma) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad lambda(italic("env") : #bl($sem(Gamma)$), x : #bl($sem(tau_1)$)). sans("let") (x_1, dots, x_n) : #bl($sem(Gamma)$) = italic("env") sans("in") sem(M) sans("in") \
  & quad #bl($sans("pack") sem(Gamma),$) (italic("code"), (x_1, dots, x_n)) #bl($sans("as") exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$) \
  & : exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha quad = quad sem(tau_1 -> tau_2)
$
在应用的情形中，设 $Gamma tack M : tau_1 -> tau_2$ 且 $Gamma tack M_1 : tau_1$，取：#footnote[译注　原文此处的代码类型漏写了 $tau_2$ 的翻译括号。]
$
  sem(M space M_1) & = sans("let") #bl($alpha$), (italic("code") : #bl($(alpha times sem(tau_1)) -> sem(tau_2)$), italic("env") : #bl($alpha$)) = #bl($sans("unpack")$) sem(M) sans("in") italic("code") space (italic("env"), sem(M_1)) \
  & : sem(tau_2)
$
对于_递归函数_，我们可以使用“fix-code”变体（Morrisett and Harper, 1998）：
$
  sem(mu f. lambda x. a) & = sans("let rec") italic("code") space (italic("env"), x) = \
  & quad quad sans("let") f = sans("pack") (italic("code"), italic("env")) sans("in") sans("let") (x_1, dots, x_n) = italic("env") sans("in") sem(a) sans("in") \
  & quad sans("pack") (italic("code"), (x_1, dots, x_n))
$
其中 ${x_1, dots, x_n} = fv(mu f. lambda x. a)$。应用的翻译不变，因为递归函数和非递归函数具有相同的调用约定。这一翻译构造的是递归的代码而非递归的闭包，因此很容易定型。遗憾的是，代价是每次调用都要分配一个新闭包，这是这一变体的弱点。

与之不同，“fix-pack”变体（Morrisett and Harper, 1998）在环境中使用一个额外的字段来存放指回闭包的指针：
$
  sem(mu f. lambda x. a) & = sans("let") italic("code") = lambda(italic("env"), x). sans("let") (#bl($f$), x_1, dots, x_n) = italic("env") sans("in") sem(a) sans("in") \
  & quad sans("let rec") #bl($italic("clo")$) = (italic("code"), (#bl($italic("clo")$), x_1, dots, x_n)) sans("in") italic("clo")
$
其中 ${x_1, dots, x_n} = fv(mu f. lambda x. a)$。因此，通过创建一个递归闭包，我们避免了在每次调用时重建闭包。然而，这一般需要递归定义的_值_，闭包现在是_循环的_数据结构。

下面是“fix-pack”变体的类型检查方式。设 $Gamma tack mu f : tau_1 -> tau_2. lambda x. M : tau_1 -> tau_2$ 且
$dom(Gamma) = {x_1, dots, x_n} = fv(mu f. lambda x. M)$。#footnote[译注　原文下面代码倒数第二行写作 $sans("as") exists alpha ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha)$，此处在 $exists alpha$ 后补上点号，并删去末尾多余的右括号。]
$
  & sem(mu f : #bl($tau_1 -> tau_2$). lambda x. M) = \
  & quad sans("let") italic("code") : #bl($(sem(f : tau_1 -> tau_2\; Gamma) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad lambda(italic("env") : #bl($sem(f : tau_1 -> tau_2, Gamma)$), x : #bl($sem(tau_1)$)). sans("let") (f, x_1, dots, x_n) : #bl($sem(f : tau_1 -> tau_2, Gamma)$) = italic("env") sans("in") sem(M) sans("in") \
  & quad sans("let rec") italic("clo") : #bl($sem(tau_1 -> tau_2)$) = \
  & quad quad #bl($sans("pack") sem(f : tau_1 -> tau_2, Gamma),$) (italic("code"), (italic("clo"), x_1, dots, x_n)) #bl($sans("as") exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$) \
  & quad sans("in") italic("clo")
$
这实现了单态递归，就像 #sf[ML] 中的默认情况。要让这个递归函数可用于多个类型，可以在递归定义之外对编码结果作泛化：
$
  sem(Lambda macron(beta). mu f : tau_1 -> tau_2. lambda x. M) = Lambda macron(beta). sem(mu f : tau_1 -> tau_2. lambda x. M)
$
前提是右侧良定义。这样就能_间接地_编译多态的递归函数，前提是函数体内的递归调用都使用同一个类型。

只需稍加修改，这一编码也能处理函数体内以不同类型调用自身的情形，将多态递归函数_直接_编译为多态闭包。#footnote[译注　原文作“Fortunately, the encoding can be straightforwardly adapted to _directly_ compile polymorphically recursive functions into polymorphic closure.”，此处略作意译。下面代码倒数第二行原文写作 $sans("as") exists alpha ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha)$，此处同样补上点号并删去多余的右括号。]
$
  & sem(mu f : #bl($forall macron(beta). tau_1 -> tau_2$). lambda x. M) = \
  & quad sans("let") italic("code") : #bl($forall macron(beta). (sem(f : forall macron(beta). tau_1 -> tau_2\; Gamma) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad #bl($Lambda macron(beta).$) lambda(italic("env") : #bl($sem(f : forall macron(beta). tau_1 -> tau_2, Gamma)$), x : #bl($sem(tau_1)$)). \
  & quad quad quad sans("let") (f, x_1, dots, x_n) : #bl($sem(f : forall macron(beta). tau_1 -> tau_2, Gamma)$) = italic("env") sans("in") sem(M) sans("in") \
  & quad sans("let rec") italic("clo") : #bl($sem(forall macron(beta). tau_1 -> tau_2)$) = #bl($Lambda macron(beta).$) \
  & quad quad #bl($sans("pack") sem(f : forall macron(beta). tau_1 -> tau_2, Gamma),$) (italic("code") space #bl($macron(beta)$), (italic("clo"), x_1, dots, x_n)) #bl($sans("as") exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$) \
  & quad sans("in") italic("clo")
$

总之，采用 environment-passing 的闭包转换很简单，但它需要引入递归的非函数值 $sans("let rec") x = V sans("in") M$。尽管这是一个有用的构造，它确实改变了操作语义，类型可靠性证明也需要相应更新（因为到目前为止还不允许递归的非函数值）。

=== 采用 closure-passing 的闭包转换

#let bl(x) = text(fill: blue, x)
#let Clo = math.sans("Clo")
#let UClo = math.sans("UClo")
回顾 _closure-passing_ 变体：
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(italic("clo"), x). sans("let") (\_, x_1, dots, x_n) = italic("clo") sans("in") sem(a) sans("in") \
  & quad (italic("code"), x_1, dots, x_n) \
  \
  sem(a_1 space a_2) & = sans("let") italic("clo") = sem(a_1) sans("in") sans("let") italic("code") = sans("proj")_0 italic("clo") sans("in") italic("code") space (italic("clo"), sem(a_2))
$
其中 ${x_1, dots, x_n} = fv(lambda x. a)$。

对它进行类型检查有两个困难：第一，闭包是一个元组，它的_第一个_字段（代码指针）应当_暴露_出来，而其余字段（环境）的数目和类型应当保持抽象；第二，闭包的第一个字段包含一个函数，该函数期望_闭包本身_作为它的第一个参数。

为了描述这一点，我们使用两种类型论机制：首先是对元组_尾部_（也称_行_）的存在量化，使环境保持抽象；其次是_递归类型_，使闭包能够指向自身。

#[*元组、行、行变量*] 我们先引入可扩展元组。到目前为止使用的标准元组类型是：
$
  tau & ::= dots | Pi space R & quad & "– 类型" \
  R & ::= epsilon | (tau; R) & quad & "– 行"
$
记号 $(tau_1 times dots times tau_n)$ 是 $Pi space (tau_1; dots; tau_n; epsilon)$ 的语法糖。我们引入_行变量_并允许对它们进行_量化_：
$
  tau & ::= dots | Pi space R | #bl($forall rho. tau$) | #bl($exists rho. tau$) & quad & "– 类型" \
  R & ::= #bl($rho$) | epsilon | (tau; R) & quad & "– 行"
$
这使得可以对长度未知的元组的前几个字段进行推理。元组构造与析构的类型规则为：
#rules(
  rule(name: "Tuple", $forall i in [1, n], quad Gamma tack M_i : tau_i$,
    $Gamma tack (M_1, dots, M_n) : Pi space (tau_1; dots; tau_n; epsilon)$),
  rule(name: "Proj", $Gamma tack M : Pi space (tau_1; dots; tau_i; #bl($R$))$,
    $Gamma tack sans("proj")_i M : tau_i$),
)
这些规则无论有无行变量都适用。投影只需知道前 $i$ 个字段的类型。#footnote[译注　原文规则 Tuple 的前提写作“$forall i. in [1, n]$”，此处去掉多余的点。这组规则从 1 开始给字段编号，闭包转换公式则沿用原文的 $sans("proj")_0$ 表示取首字段。]借助行变量，这可以用_参数多态_来表达：$sans("proj")_i : forall alpha_1 dots alpha_i rho. Pi space (alpha_1; dots; alpha_i; rho) -> alpha_i$。

#remark[
  行由 Wand (1988) 发明，并由 Rémy (1994b) 改进，用于为_记录_上的操作赋予精确的类型。这里给出的元组情形更简单。行在
  #sf[OCaml] 中用于描述_对象_（Rémy and Vouillon, 1998）。Pottier 和 Rémy (2005) 对行有深入的解释。
]

#[*回到采用 closure-passing 的闭包转换*] 行和递归类型使得可以定义 closure-passing 变体中类型的翻译：
$
  sem(tau_1 -> tau_2) quad = quad exists rho. mu alpha. Pi space (((alpha times sem(tau_1)) -> sem(tau_2)) space ; rho)
$
$rho$ 描述环境，环境表示为一行字段，且是抽象的；$alpha$ 是闭包的具体类型，用于递归引用；$Pi space (((alpha times sem(tau_1)) -> sem(tau_2)) space ; rho)$ 是一个元组，它以类型为
$(alpha times sem(tau_1)) -> sem(tau_2)$ 的代码指针开头，接着是环境 $rho$。参见 Morrisett 和 Harper (1998) 提出的“fix-type”编码。

注意类型是 $exists rho. mu alpha. tau$ 而不是 $mu alpha. exists rho. tau$：环境的类型一次性固定，不会在每次递归调用时改变。$rho$ 只出现一次，这也许令人惊讶。通常，一个存在类型变量既在正位置又在负位置出现。这里，变量 $alpha$ 只出现在一个负位置上，但这个位置处于类型中可以展开的递归部分里。

为了帮助检查编码的良类型性，以 $Clo(R)$ 表示环境行是 $R$ 的闭包的具体类型，以 $UClo(R)$ 表示该类型展开一次的结果：
$
  Clo(R) & eq.delta mu alpha. Pi space ((alpha times sem(tau_1)) -> sem(tau_2); R) \
  UClo(R) & eq.delta Pi space ((Clo(R) times sem(tau_1)) -> sem(tau_2); R)
$
箭头类型的编码 $sem(tau_1 -> tau_2)$ 是 $exists rho. Clo(rho)$。抽象和应用的编码为：
$
  sem(lambda x : #bl($tau_1$). M) & = sans("let") italic("code") : #bl($(Clo(sem(Gamma)) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad lambda(italic("clo") : #bl($Clo(sem(Gamma))$), x : #bl($sem(tau_1)$)). \
  & quad quad quad sans("let") (\_, x_1, dots, x_n) : #bl($UClo(sem(Gamma))$) = #bl($sans("unfold")$) italic("clo") sans("in") sem(M) sans("in") \
  & quad #bl($sans("pack") sem(Gamma),$) (#bl($sans("fold")$) (italic("code"), x_1, dots, x_n)) #bl($sans("as") exists rho. Clo(rho)$) \
  \
  sem(M_1 space M_2) & = sans("let") #bl($rho$), italic("clo") = #bl($sans("unpack")$) sem(M_1) sans("in") \
  & quad sans("let") italic("code") : #bl($(Clo(rho) times sem(tau_1)) -> sem(tau_2)$) = sans("proj")_0 (#bl($sans("unfold")$) italic("clo")) sans("in") \
  & quad italic("code") space (italic("clo"), sem(M_2))
$
其中 ${x_1, dots, x_n} = fv(lambda x : tau_1. M)$。

在 closure-passing 变体中，递归函数可以翻译如下：
$
  sem(mu f. lambda x. a) & = sans("let") italic("code") = lambda(italic("clo"), x). \
  & quad quad sans("let") f = italic("clo") sans("in") sans("let") (\_, x_1, dots, x_n) = italic("clo") sans("in") sem(a) sans("in") \
  & quad (italic("code"), x_1, dots, x_n)
$
其中 ${x_1, dots, x_n} = fv(mu f. lambda x. a)$。无须额外的字段或额外的工作来存储或构造自由变量 $f$ 的表示：闭包本身就扮演了这一角色。然而，只有当递归是单态的时候，这段无类型代码才能通过类型检查。

#exercise[
  仔细检查上述翻译在单态递归下的良类型性。
]

这一编码难以适用于多态递归，问题在于：$f$ 的递归出现是从当前这次闭包调用中重建的，因而具有相同的类型——闭包是在类型特化之后才被调用的。

相比之下，在 environment-passing 编码中，环境包含一个用于递归调用的多态绑定，它在闭包被调用之前就已填入该闭包，_即_具有多态类型。

我们只需稍改编码，像 environment-passing 的“fix-pack”变体那样使用递归闭包，就能在 System #sf[F] 中进行类型检查。#footnote[译注　原文此处写作 type-passing version。]

#remark[
  人们可能会想到改变闭包类型的编码 $sem(tau_1 -> tau_2)$ 来使编码奏效。然而，尽管在某些更有表达力的类型系统中这应当可行，但似乎没有简单的办法，在 System #sf[F] 中肯定做不到。
]

令 $tau = forall macron(beta). tau_1 -> tau_2$，令 $Gamma_f = f : tau, Gamma$，并取 $macron(beta) fresh Gamma$。#footnote[译注　原文在 $tau$ 中误用 $macron(alpha)$。以下按 $italic("clo")$ 的类型订正了另两处标注：展开闭包所得的元组已经按 $macron(beta)$ 实例化，而打包的环境行包含 $f$。]
$
  sem(mu f : tau. lambda x. M) & = sans("let") italic("code") = \
  & quad quad Lambda macron(beta). lambda(italic("clo") : Clo(sem(Gamma_f)), x : sem(tau_1)). \
  & quad quad quad sans("let") (\_italic("code"), f, x_1, dots, x_n) : UClo(sem(Gamma_f)) = #bl($sans("unfold")$) italic("clo") sans("in") sem(M) sans("in") \
  & quad sans("let rec") italic("clo") : #bl($forall macron(beta). exists rho. Clo(rho)$) = \
  & quad quad Lambda macron(beta). #bl($sans("pack") sem(Gamma_f),$) (#bl($sans("fold")$) (italic("code") space macron(beta), italic("clo"), x_1, dots, x_n)) #bl($sans("as") exists rho. Clo(rho)$) \
  & quad sans("in") italic("clo")
$
回想 $Clo(R)$ 是 $mu alpha. Pi space ((alpha times sem(tau_1)) -> sem(tau_2); R)$ 的简写。因此，$macron(beta)$ 是
$Clo(R)$ 的自由变量。这里，多态递归函数被_直接_编译为多态递归闭包。注意闭包的类型不变，因此应用的编码也不变。

#[*优化表示*] closure-passing 和 environment-passing 这两种闭包转换不能混用，因为调用约定（_即_应用的编码）必须是统一的。不过，闭包的表示有一定的灵活性。例如，下面的改动是完全局部的：
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(#bl($italic("clo")$), x). sans("let") (\_, #bl($(x_1, dots, x_n)$)) = #bl($italic("clo")$) sans("in") sem(a) sans("in") \
  & quad (italic("code"), #bl($(x_1, dots, x_n)$))
$
这样，若多个函数定义捕获同一组变量，即使代码指针不同，它们也可以共用同一个环境元组。#footnote[译注　原文此句不完整且语法有误：“This allows for sharing the closure (or part of it) may be shared when many definitions share the same closure,”，此处按其大意译出。]

=== 相互递归函数 <gloss-object-encoding>

我们能否编译相互递归函数 $mu(f_1, f_2). (lambda x. a_1, lambda x. a_2)$（记为 $a$）？#footnote[译注　这里把两个局部形参都改名为 $x$（原文为 $x_1$、$x_2$），以便用 $x_1, dots, x_n$ 表示要捕获的自由变量。]

environment-passing 编码如下：
$
  sem(a) & = sans("let") italic("code")_i = lambda(italic("env"), x). sans("let") (#bl($f_1, f_2$), x_1, dots, x_n) = italic("env") sans("in") sem(a_i) sans("in") \
  & quad sans("let rec") italic("env") = (#bl($italic("clo")_1, italic("clo")_2$), x_1, dots, x_n) \
  & quad quad sans("and") italic("clo")_1 = (italic("code")_1, #bl($italic("env")$)) \
  & quad quad sans("and") italic("clo")_2 = (italic("code")_2, #bl($italic("env")$)) sans("in") \
  & quad italic("clo")_1, italic("clo")_2
$
注意我们可以在两个闭包之间共享环境。closure-passing 编码为：
$
  sem(a) & = sans("let") italic("code")_i = lambda(italic("clo"), x). sans("let") (\_, f_1, f_2, x_1, dots, x_n) = italic("clo") sans("in") sem(a_i) sans("in") \
  & quad sans("let rec") italic("clo")_1 = (italic("code")_1, italic("clo")_1, italic("clo")_2, x_1, dots, x_n) \
  & quad quad sans("and") italic("clo")_2 = (italic("code")_2, italic("clo")_1, italic("clo")_2, x_1, dots, x_n) \
  & quad sans("in") italic("clo")_1, italic("clo")_2
$
_问题：_当 $n$ 很大时，能否让闭包 $italic("clo")_1$ 和 $italic("clo")_2$ 共享存储空间？#footnote[译注　原文写作闭包 $c_1$ 和 $c_2$，此处按上面代码中的名称改为 $italic("clo")_1$、$italic("clo")_2$。]

这里环境无法在两个闭包之间共享，因为它们属于大小不同的元组；除非运行时系统（特别是垃圾回收器）支持返回元组尾部而无须分配新元组这样的操作。那样的话，我们可以写：
$
  sem(a) & = sans("let") italic("code")_1 = lambda(italic("clo"), x). sans("let") (\_, \_, f_1, f_2, x_1, dots, x_n) = italic("clo") sans("in") sem(a_1) sans("in") \
  & quad sans("let") italic("code")_2 = lambda(italic("clo"), x). sans("let") (\_, f_1, f_2, x_1, dots, x_n) = italic("clo") sans("in") sem(a_2) sans("in") \
  & quad sans("let rec") italic("clo")_1 = (italic("code")_1, italic("code")_2, italic("clo")_1, italic("clo")_2, x_1, dots, x_n) \
  & quad quad sans("and") italic("clo")_2 = #bl($italic("clo")_1. italic("tail")$) \
  & quad sans("in") italic("clo")_1, italic("clo")_2
$
这里 #bl($italic("clo")_1. italic("tail")$) 直接返回指向 $italic("clo")_1$ 的尾部
$(italic("code")_2, italic("clo")_1, italic("clo")_2, x_1, dots, x_n)$ 的指针，无须分配新元组。

#[*对象的编码*] 相互递归函数的 closure-passing 表示与 object-as-record-of-functions 范式中的对象表示类似：

类定义是一个对象生成器：
$
  sans("class") c space (x_1, dots, x_q) space {sans("meth") space m_1 = a_1; dots; sans("meth") space m_p = a_p}
$
给定参数 $x_1, dots, x_q$ 的实参，它就构建出递归方法 $m_1, dots, m_p$。一个类可以编译为一个对象闭包：
$
  & sans("let") m = \
  & quad { quad m_1 = lambda(m, x_1, dots, x_q). sem(a_1); \
  & quad quad quad dots.v \
  & quad quad m_p = lambda(m, x_1, dots, x_q). sem(a_p) quad } sans("in") \
  & lambda x_1, dots, x_q. (m, x_1, dots, x_q)
$
每个 $m_i$ 绑定到对应方法的代码。所有代码组合成一个代码记录。于是，调用对象 $p$ 的方法 $m_i$ 写作
$(sans("proj")_0 p). m_i space p$。

我们来写出这一编码的有类型版本。令 $tau_i$ 为方法体 $M_i$ 的类型，行 $R$ 描述 $(x_1, dots, x_q)$ 各字段的类型。令
$Clo(R) = mu alpha. Pi space ({(m_i : alpha -> tau_i)^(i in 1..p)}; R)$，$UClo(R)$ 为其展开。

对象类型 $M = exists rho. Clo(rho)$ 隐藏了环境行 $R$。#footnote[译注　原文混用了方法和参数的下标，写对象类型时又漏掉了存在量词。这里统一用 $p$ 表示方法数、$q$ 表示参数数，并按调用处的类型显式展开方法接收的闭包。]
$
  & sans("let") m = \
  & quad { quad m_1 = lambda z : #bl($Clo(R)$). sans("let") (m, x_1, dots, x_q) = #bl($sans("unfold")$) z sans("in") sem(M_1); \
  & quad quad quad dots.v \
  & quad quad m_p = lambda z : #bl($Clo(R)$). sans("let") (m, x_1, dots, x_q) = #bl($sans("unfold")$) z sans("in") sem(M_p) quad } sans("in") \
  & lambda x_1. dots lambda x_q. #bl($sans("pack") R,$) #bl($sans("fold")$) (m, x_1, dots, x_q) #bl($sans("as") M$)
$
调用类型为 $M$ 的对象 $p$ 的方法是
$
  p \# m_i quad eq.delta quad sans("let") #bl($rho$), z = #bl($sans("unpack")$) p sans("in") (sans("proj")_0 (#bl($sans("unfold")$) z)). m_i space z
$
对象具有递归类型，但它_不是_递归值。

早在 20 世纪 90 年代，人们就开始研究对象的有类型编码，目的是理解对象在有类型语言中究竟是什么。这些编码实际上是（原始）对象的保类型编译。这些编码有若干变体。各变体的比较见 Bruce et al. (1999)。关于在 #sf[ML]（的一个小扩展）中用 iso-existential types 和全称类型编码对象，参见
Rémy (1994a)。关于原始对象的更多细节，参见 Abadi 和 Cardelli (1996, 1995)。

#heading(level: 2, numbering: none, outlined: false)[小结]

保类型编译相当_有趣_。（是的，真的！）它迫使编译器编写者用类型论的术语把被编译程序的结构_完全显式化_。在实践中，构造显式的类型推导，并保证推导规模较小、能高效地进行类型检查，可能需要大量工作。

由于我们关注的是类型保持，我们只研究了朴素的闭包转换算法。更复杂的闭包转换算法需要程序分析，例如可参见 Steckler 和
Wand (1997)。这些算法也_可以_做到保类型。

去函数化是闭包转换的一种替代方案，它带来一个有意思的挑战，而这个挑战有一个简单的解决方案，例如可参见 Pottier 和 Gauthier
(2006)。为_面向对象语言_设计一个高效的保类型编译器相当具有挑战性，例如可参见 Chen 和 Tarditi (2005)。

人们也许会认为，System #sf[F] 中的引用可以通过把存储显式化而被翻译掉。这确实可以做到，但不是在 System #sf[F] 中，甚至也不是在 System $sans(F)^omega$ 中：这一翻译相当棘手，为了使翻译是良类型的，类型系统必须丰富到能够在存储本身是递归定义的上下文中表达存储的单调性。详见 Pottier (2011)。

#exercise(id: "cps", name: "CPS 转换")[
  下面是传值调用 CPS 转换的一个无类型版本：
  #let ban(x) = $lr(⦇ #x ⦈)$
  #grid(columns: (1fr, 1fr), align: horizon,
    $
      sem(V) & = lambda k. k space ban(V) \
      sem(M_1 space M_2) & = lambda k. sem(M_1) space (lambda x_1. sem(M_2) space (lambda x_2. x_1 space x_2 space k))
    $,
    $
      ban(x) & = x \
      ban(()) & = () \
      ban((V_1, V_2)) & = (ban(V_1), ban(V_2)) \
      ban(lambda x. M) & = lambda x. sem(M)
    $)
  这是一个保类型的变换吗？
]

// ---------------------------------------------------------------------------
= 广义代数数据类型

本章只是对广义代数数据类型（也称 GADT）的简要介绍。

== 通过例子认识 GADT

=== 典型的类型相等 GADT

普通代数数据类型（ADT）的构造子在结果类型上是满射的。也就是说，无论类型参数如何实例化，得到的类型都可以是该构造子的结果类型。#footnote[译注　原文此处文字残缺：“Algebraic data types (ADTs) are surjective: all types are inhabited. can potentially be reached”，此处按构造子在结果类型上是满射的意思译出。]以列表为例：
```ocaml
type 'a list =
  | Nil : 'a list
  | Const : 'a * 'a list -> 'a list
```
GADT 则不再如此。下面是一个例子：
```ocaml
type ('a, 'b) eq =
  | Eq : ('a, 'a) eq

  | Any : ('a, 'b) eq
```
构造子 `Eq` 只能构造类型形如 `('a, 'a) eq` 的值。例如，它不能构造类型为 `(int, string) eq` 的值。

是否为 GADT 要_逐个构造子_来判断。即使加入了 `Any` 这样的普通构造子，`eq` 仍然是 GADT。

=== 去函数化

#grid(columns: (1fr, 1fr), column-gutter: 1em,
```ocaml
let add (x, y) = x + y in
let not x = if x then false else true in
let body b =
  let step x =
    add (x, if not b then 1 else 2)
  in step (step 0)
in body true
```,
[为每个函数引入一个构造子#footnote[译注　左侧代码倒数第二行原文作 `in step (step 0))`，多一个右括号，此处删去。]
```ocaml
type (_, _) apply =
  | Fadd  : (int * int, int) apply
  | Fnot  : (bool, bool) apply
  | Fbody : (bool, int) apply
  | Fstep : bool -> (int, int) apply
```])

*定义一个单一的 `apply` 函数*，由它分派所有函数调用。
```ocaml
let rec apply : type a b. (a, b) apply -> a -> b = fun f arg ->
  match f with
  | Fadd   -> let x, y = arg in x + y
  | Fnot   -> let x = arg in if x then false else true
  | Fstep b -> let x = arg in
                 apply Fadd (x, if apply Fnot b then 1 else 2)
  | Fbody  -> let b = arg in
                 apply (Fstep b) (apply (Fstep b) 0)
in apply Fbody true
```

=== 有类型的求值器

下面用 GADT 定义有类型的抽象语法树，并构造一个示例表达式。
```ocaml
type _ expr =
  | Int   : int -> int expr
  | Zerop : int expr -> bool expr
  | If    : (bool expr * 'a expr * 'a expr) -> 'a expr

let e0 : int expr = (If (Zerop (Int 0), Int 1, Int 2))
```
`e0` 的类型是什么？下面的求值器对 `'a expr` 类型的语法树求值，返回 `'a` 类型的值，求值不会失败。
```ocaml
let rec eval : type a . a expr -> a = fun x -> match x with
  | Int x            -> x                (* a = int *)
  | Zerop x          -> eval x > 0       (* a = bool *)
  | If (b, e1, e2)   -> if eval b then eval e1 else eval e2

let b0 = eval e0
```
如果没有 GADT，该怎么做？为简单类型 $lambda$-演算定义一个有类型的抽象语法树和一个_有类型的_求值器。

=== 幻影类型 #h(1fr) _模拟多态记录_

幻影类型是 ADT 的一种特殊情形，其中某个类型参数不出现在数据的值表示中。

幻影类型也能在静态检查时保证不变式。例如，类型为 `(pre, 'a) field` 的字段一定有值。#footnote[译注　下面右侧代码中，原文写作 `let get : (pre, 'a) field) -> 'a = function`，多一个右括号，此处删去；原文 `end` 紧跟在 `| None -> assert false` 之后，此处移到单独一行。]
#grid(columns: (1fr, 1fr), column-gutter: 1em,
```ocaml
module type Field = sig
  type pre
  type abs
  type ('u, 'a) field
  val abs : (abs, 'a) field
  val pre : 'a -> ('u, 'a) field
  val get : (pre, 'a) field -> 'a
end
```,
```ocaml
module F : Field = struct
  type pre = Pre
  type abs = Abs
  type ('u, 'a) field = 'a option
  let abs : (abs, 'a) field = None
  let pre x : ('u, 'a) field = Some x
  let get : (pre, 'a) field -> 'a = function
    | Some x -> x
    | None -> assert false
end
```)
幻影类型保证 `get` 永远不会失败，因此运行时可以去掉 `option` 包装。

然而，字段是否存在的信息一旦丢失，就无法通过这个接口在运行时恢复。例如，一个有值的字段可以被当作缺失的字段使用，以后就无法再检查它是否有值。#footnote[译注　原文此句语法残缺：“_e.g._ one cannot check is a field present field can be treated as absent”，此处按其大意译出。]

借助这个接口可以模拟多态记录。#footnote[译注　下面代码开头的 `open F` 为译者所加，原文没有。]
```ocaml
open F
type ('a, 'b) rcd = {a : 'a; b : 'b}
let empty = { a = abs; b = abs}
let add_a x r = { r with a = pre x}     let rem_a r = {r with a = abs}
let add_b x r = { r with b = pre x}     let rem_b r = {r with b = abs}
let get_a r = get r.a                   let get_b r = get r.b

let a = add_a 1 @@ empty
let b = add_b false @@ empty
let ab = add_a 1 @@ add_b true @@ empty

let r = get_a ab + get_a a;;
let r = if true then a else ab;;
```

#let slide-hdr(body) = block(width: 100%, above: 1.1em, below: 0.5em, sticky: true, { set par(first-line-indent: 0pt); body })
#slide-hdr[*例* #h(1fr) *泛型编程*]

打印的例子
```ocaml
type _ ty =
  | Tint : int ty
  | Tbool : bool ty
  | Tlist : 'a ty -> ('a list) ty
  | Tpair : 'a ty * 'b ty -> ('a * 'b) ty

let rec to_string : type a. a ty -> a -> string = fun t x -> match t with
  | Tint -> string_of_int x
  | Tbool -> if x then "true" else "false"
  | Tlist t -> "[" ^ String.concat "; " (List.map (to_string t) x) ^ "]"
  | Tpair (a, b) ->
      let u, v = x in "(" ^ to_string a u ^ ", " ^ to_string b v ^ ")"

let s = to_string (Tpair (Tlist Tint, Tbool)) ([1; 2; 3], true)
```

#slide-hdr[*例* #h(1fr) *编码和类型*]
```ocaml
type ('a, 'b) sum = Left of 'a | Right of 'b
```
可以编码为一个积：
```ocaml
type (_, _, _) tag = Ltag : ('a, 'a, 'b) tag | Rtag : ('b, 'a, 'b) tag
type ('a, 'b) prod = Prod : ('c, 'a, 'b) tag * 'c -> ('a, 'b) prod

let sum_of_prod (type a b) (p : (a, b) prod) : (a, b) sum =
  let Prod (t, v) = p in match t with Ltag -> Left v | Rtag -> Right v
```
`Prod` 是唯一的构造子，因而是多余的：无须为它分配存储空间。

两种情形共有的字段可以不检查标签直接访问！
```ocaml
type ('a, 'b) prod = Prod : ('c, 'a, 'b) tag * 'c * bool -> ('a, 'b) prod
let get (type a b) (p : (a, b) prod) : bool =
  let Prod (t, v, s) = p in s
```

#exercise(id: "sumlist", name: "编码和类型")[
  将上面对和类型的编码特化到列表类型 `'a list`。
]

=== GADT 的其他用途

- 可以编码数据结构的不变式，例如自动机的状态。Pottier 和 Régis-Gianas 在对 LR 语法分析器做类型检查时就用了这种方法。
- 可以用类似泛型打印器的方法实现一种动态类型。
- 可以优化数据表示，上面的和类型编码就是一个例子。
- GADT 可以用来编码类型类，所用技术类似于去函数化（Pottier and Gauthier, 2006）。

== 把 GADT 归约为类型相等 GADT <gloss-coercion>

只需一个表示类型相等的 GADT，再加上存在类型，就能编码所有 GADT。
```ocaml
type ('a, 'b) eq = Eq : ('a, 'a) eq
```
例如，可以用这种方式改写前面的泛型打印例子。
```ocaml
type 'a ty =
  | Tint  : ('a, int) eq -> 'a ty                 (* int ty *)
  | Tlist : ('a, 'b list) eq * 'b ty -> 'a ty     (* 'a ty -> 'a list ty *)
  | Tpair : ('a, ('b * 'c)) eq * 'b ty * 'c ty -> 'a ty
```
这里各个构造子的结果都形如 `'a ty`，因此这个声明不是 GADT，只是一个存在类型！#footnote[译注　“这里各个构造子的结果都形如 `'a ty`，因此”为译者所加，原文只作“This declaration is not a GADT, just an existential type!”。]
```ocaml
let rec to_string : type a. a ty -> a -> string = fun t x -> match t with
  | Tint Eq       -> string_of_int x
  | Tlist (Eq, l) -> "[" ^ String.concat "; " (List.map (to_string l) x) ^ "]"
  | Tpair (Eq,a,b) ->
      let u, v = x in "(" ^ to_string a u ^ ", " ^ to_string b v ^ ")"

let s = to_string (Tpair (Eq, Tlist (Eq, Tint Eq), Tint Eq)) ([1; 2; 3], 0)
```

- 每个构造子的结果都可以取任意类型参数。#footnote[译注　这两条在原文 PDF 中被右页边距截断，视觉上截于“We enlarge the domain of e”和“But require a proof evidence / holds to restrict the possibl”（PDF 文本层中分别为 `eac` 和 `possible`），原意即“扩大每个构造子的定义域（结果范围）”“但要求提供（相等）成立的证明，以限制可能的值”。此处按上下文意译。]
- 构造子要求额外传入一个类型相等的证明，从而_限制实际可构造的值_。

#slide-hdr[*把 GADT 归约为类型相等（以及存在类型）*]

所有 GADT 都可以借助这一个表示类型相等的 GADT 来编码。
```ocaml
type ('a, 'b) eq = Eq : ('a, 'a) eq
```
例如，泛型编程可以重新定义如下：
```ocaml
type 'a ty =
  | Tint  : ('a, int) eq -> 'a ty
  | Tlist : ('a, 'b list) eq * 'b ty -> 'a ty
  | Tpair : ('a, ('b * 'c)) eq * 'b ty * 'c ty -> 'a ty
```
这个声明不是 GADT，只是一个存在类型！其中 `Tint Eq` 分支也可以分两步写成 `Tint p` 分支。
```ocaml
let rec to_string : type a. a ty -> a -> string = fun t x -> match t with
  | Tint Eq -> string_of_int x
  | Tint p -> let Eq = p in string_of_int x
  | Tlist (Eq, l) -> ...
  | Tpair (Eq, a, b) -> ...
```
- 模式 `Tint Eq` 相当于先匹配 `Tint p`（普通的 ADT 匹配），再对 `p` 进行一次 GADT 匹配。
- `let Eq = p in ..` 在当前分支中引入类型等式 $a = italic("int")$。

#slide-hdr[*GADT 的形式化*]

我们可以用类型相等扩展 System #sf[F] 来编码 GADT。

类型相等在 System #sf[F] 中_无法_编码（但在 $sans(F)^omega$ 中可以）：它们带来了额外的东西，即类型上下文中的_局部等式_。

我们把 $(tau_1, tau_2) space italic("eq")$ 写作 $tau_1 tilde tau_2$。

考虑以下两个表达式的类型检查。
$
  E[sans("let") x : tau_1 tilde tau_2 = M_3 sans("in") M] #h(4em) E[lambda x : tau_1 tilde tau_2. M]
$
- 检查 $M$ 时可以假设 $tau_1 tilde tau_2$，即类型 $tau_1$ 和 $tau_2$ 等价，因此可以在 $M$ 内部进行类型转换。
- 检查 $E$ 和 $M_3$ 时没有这一假设。#footnote[译注　原文此处作 $M_0$，上式中作 $M_3$。]
- 从等式得到的信息仅在其静态作用域内有效，不能用于外围上下文或程序后续的执行过程。

#slide-hdr[*Fc（简化版）* #h(1fr) *_为 System #sf[F] 添加 equality coercions_*]

#grid(columns: (1fr, 1.2fr), column-gutter: 1em,
[
  类型
  $ tau ::= dots | tau_1 tilde tau_2 $
  表达式
  $ M ::= dots | gamma triangle.stroked.l M | gamma $
  coercion 是一等项，可以作用于其他项。
],
[
  每个 coercion 都给出两个类型等价的证据：
  #grid(columns: 3, column-gutter: 0.8em, row-gutter: 0.5em, align: (right, left, left),
    $gamma ::=$, $x$, [证据变量#footnote[译注　原文此处写作 $alpha$（“变量”）；按下文，证据由 $lambda x : tau_1 tilde tau_2. M$ 中的项变量 $x$ 绑定，故改为 $x$。]],
    $|$, $chevron.l tau chevron.r$, [自反性],
    $|$, $sans("sym") gamma$, [对称性],
    $|$, $gamma_1; gamma_2$, [传递性],
    $|$, $gamma_1 -> gamma_2$, [函数类型的 coercion],
    $|$, $sans("left") gamma$, [左投影],
    $|$, $sans("right") gamma$, [右投影],
    $|$, $forall alpha. gamma$, [类型泛化],
    $|$, $gamma @ tau$, [类型实例化])
])
类型规则：
#rules(
  rule(name: "Coerce", $Gamma tack M : tau_1$, $Gamma tack gamma : tau_1 tilde tau_2$,
    $Gamma tack gamma triangle.stroked.l M : tau_2$),
  rule(name: "Coercion", $Gamma forces gamma : tau_1 tilde tau_2$,
    $Gamma tack gamma : tau_1 tilde tau_2$),
  text(fill: luma(130), rule(name: "Coabs", $Gamma, x : tau_1 tilde tau_2 tack M : tau$,
    $Gamma tack lambda x : tau_1 tilde tau_2. M : tau_1 tilde tau_2 -> tau$)),
)

#slide-hdr[*Fc（简化版），coercion 的类型规则*]
#let hl(x) = box(fill: rgb("#c8f5c8"), inset: 3pt, x)
#rules(
  rule(name: "Eq-Hyp", $y : tau_1 tilde tau_2 in Gamma$, $Gamma forces y : tau_1 tilde tau_2$),
  rule(name: "Eq-Ref", $Gamma tack tau$, $Gamma forces chevron.l tau chevron.r : tau tilde tau$),
  rule(name: "Eq-Sym", $Gamma forces gamma : tau_1 tilde tau_2$,
    $Gamma forces sans("sym") gamma : tau_2 tilde tau_1$),
  rule(name: "Eq-Trans", $Gamma forces gamma_1 : tau_1 tilde tau$,
    $Gamma forces gamma_2 : tau tilde tau_2$, $Gamma forces gamma_1; gamma_2 : tau_1 tilde tau_2$),
)
#rules(
  rule(name: "Eq-Arrow", $Gamma forces gamma_1 : tau'_1 tilde tau_1$,
    $Gamma forces gamma_2 : tau_2 tilde tau'_2$,
    $Gamma forces gamma_1 -> gamma_2 : tau_1 -> tau_2 tilde tau'_1 -> tau'_2$),
  hl(rule(name: "Eq-Left", $Gamma forces gamma : tau_1 -> tau_2 tilde tau'_1 -> tau'_2$,
    $Gamma forces sans("left") gamma : tau'_1 tilde tau_1$)),
  hl(rule(name: "Eq-Right", $Gamma forces gamma : tau_1 -> tau_2 tilde tau'_1 -> tau'_2$,
    $Gamma forces sans("right") gamma : tau_2 tilde tau'_2$)),
)
#rules(
  rule(name: "Eq-All", $Gamma, alpha forces gamma : tau_1 tilde tau_2$,
    $Gamma forces forall alpha. gamma : forall alpha. tau_1 tilde forall alpha. tau_2$),
  rule(name: "Eq-Inst", $Gamma forces gamma : forall alpha. tau_1 tilde forall alpha. tau_2$,
    $Gamma tack tau$,
    $Gamma forces gamma @ tau : [alpha |-> tau] tau_1 tilde [alpha |-> tau] tau_2$),
)
#hl[只有当类型构造子是_单射_时，才能从它构造的两个类型相等反推出相应的参数相等。]

#slide-hdr[*语义*]
- coercion 只携带类型信息，应当在运行时擦除。
- coercion 不应妨碍可约式的归约。
- 在 Fc 中，总可以用以下归约规则把 coercion 推入项的内部。#footnote[译注　原文第三条右端作 $gamma_1; gamma_2$。按 #rule-name("Eq-Trans") 的复合次序，应先施加内层的 $gamma_2$，再施加外层的 $gamma_1$。]
  $
    (gamma triangle.stroked.l V_1) space V_2 & --> sans("right") gamma triangle.stroked.l (V_1 space (sans("left") gamma triangle.stroked.l V_2)) \
    (gamma triangle.stroked.l V) space tau & --> (gamma @ tau) triangle.stroked.l (V space tau) \
    gamma_1 triangle.stroked.l (gamma_2 triangle.stroked.l V) & --> (gamma_2; gamma_1) triangle.stroked.l V
  $
- 若在尚未获得相等证据时就进入抽象体归约，就可能试图对 $lambda x : sans("int") tilde sans("bool"). M$ 的抽象体 $M$ 求值。例如，$M = italic("not") space (x triangle.stroked.l 0)$ 用证据 $x$ 把整数零转换为布尔类型，再对它取反。这个项在上述上下文中是良类型的。#footnote[译注　原文在抽象中省略了证据变量，并在 coercion 的位置写了目标类型 $sans("bool")$。此处按前面的规则写出证据。]
- 在传值调用中，抽象 $lambda x : tau_1 tilde tau_2. M$ 会暂停 $M$ 的求值。把该抽象应用于证据 $gamma$ 后，才继续对代换后的函数体 $[x |-> gamma] M$ 求值。#footnote[译注　原文将恢复求值的应用写为 $M triangle.stroked.l gamma$。这里按 #rule-name("Coabs") 的结论改为将该抽象应用于证据 $gamma$。]
  其他求值策略也必须遵守这一限制。
- _编译时_仍可进行完全归约，遇到卡住的程序时，把相应的分支视为死分支即可。

#slide-hdr[*类型可靠性* #h(1fr) *_语法证明_*]

在带显式 coercion 的系统中，证明主体归约和进展性便可得到类型可靠性。

下面两条擦除规则体现了一个重要而不直观的区别。
$
  gamma triangle.stroked.l M & quad "擦除为" quad M \
  gamma & quad "擦除为" quad diamond
$
这就是所谓的“coercion 携带 0 比特信息”。运行时无须传递证据的内容，但 coercion 对归约时机的限制仍然有效。

表达式与类型规则。
#rules(
  text(fill: luma(130), rule(name: "Coerce", $Gamma tack M : tau_1$,
    $Gamma tack diamond : tau_1 tilde tau_2$, $Gamma tack M : tau_2$)),
  rule(name: "Coercion", $Gamma forces tau_1 tilde tau_2$,
    $Gamma tack diamond : tau_1 tilde tau_2$),
  rule(name: "Coabs", $Gamma, x : tau_1 tilde tau_2 tack M : tau$,
    $Gamma tack lambda x : tau_1 tilde tau_2. M : tau_1 tilde tau_2 -> tau$),
)

#slide-hdr[*类型可靠性* #h(1fr) *_语法证明_*]

Sulzmann et al. 提出在 System #sf[F] 中加入类型相等约束，并给出了形式化定义。

Scherer 和 Rémy 说明了即便某些假定的类型等式可能没有证据，仍可恢复强归约和合流性。

#slide-hdr[*类型可靠性* #h(1fr) *_语义证明_*]

equality coercions 构成了描述类型转换的一个小型逻辑系统。

类型转换可以用更多的操作来丰富。

Crétin 和 Rémy 引入了一种非常一般的 coercion 形式。

类型可靠性证明变得过于繁琐，难以用语法方法完成。

于是改用语义证明，把类型解释为项的集合（这一技术类似于一元逻辑关系）。

#slide-hdr[*类型检查 / 推断*]

有了显式 coercion，类型完全由表达式决定。

然而，用户更希望 #rule-name("Coerce") 的应用是隐式的。

于是类型变得有歧义：当离开一个等式的作用域时，应当使用等价形式中的哪一种？

这必须由上下文（包括返回类型）来决定，并需要额外的类型标注：
```ocaml
let rec eval : type a . a expr -> a = fun x -> match x with
  | Int x          -> x  (* x : int，但 a = int，应按 x : a 返回吗？ *)
  | Zerop x        -> eval x > 0
  | If (b, e1, e2) -> if eval b then eval e1 else eval e2
```
在 ML 中，类型标注必须指明以下两点。
- 上下文的类型。
- 哪些数据类型需要按 GADT 的规则来检查。

在 Coq 中，必须为模式匹配标注返回类型。

#slide-hdr[*类 ML 语言中带 GADT 的类型推断*]

Simonet 和 Pottier 为类 ML 语言给出了带一般类型约束的 GADT 类型推断的一种表述。

Pottier 和 Régis-Gianas 提出了一种分层方法，以便更好地把约束从 GADT 上下文的外部传播到内部。

Vytiniotis et al. 提出了 Haskell 所用的 outside-in 方法，它规定类型信息只能从外部流入 GADT 上下文。

Garrigue 和 Rémy 提出了 OCaml 所用的 ambivalent types 概念，借此缩小必须视为有歧义的类型出现位置的范围，并要求在这些位置显式标注类型。

// ---------------------------------------------------------------------------
= System $sans(F)^omega$：高阶 kind 与高阶类型

#let gn(x) = box(fill: rgb("#d9f7d9"), outset: (y: 2pt), inset: (x: 1pt), x)
#let rd(x) = box(fill: rgb("#fbdcdc"), outset: (y: 2pt), inset: (x: 1pt), x)
#let kk = $::$

== 引言

#[*从 #sf[ML] 到 System #sf[F]。*] 简单类型缺乏多态，因此许多函数不得不针对不同类型重复编写；而 #sf[ML] 风格的_前束_
（或秩 1）多态已经是一个相当大的改进，避免了大部分代码重复。

事实上，这主要归功于_顶层_多态。#sf[ML] 虽然也允许_局部_ let 绑定的多态，但它并不那么关键，因此 #sf[Haskell] 可以要求为局部多态提供显式标注。当然，核心 #sf[ML] 仍然缺乏一等多态（即高秩多态）以及原始的存在类型。存在类型的缺失在一定程度上由 #sf[ML] 模块系统弥补了，模块系统允许类型抽象——这是大规模编程的一个关键特性。如今，#sf[ML] 也具有一等模块，它使得可以编码一等存在类型。最近，随着 GADT 的加入，也可以表达一等 iso-existential types。

当然，转向 System #sf[F] 使核心语言具有原始的一等存在类型和全称类型，避免了恼人的编码或限制。它能编码数据结构和更多的编程模式，从而提高了表达力。不过，System #sf[F] 的多态仍然有限……

#[*System #sf[F] 的局限。*] 尽管 System #sf[F] 具有高秩多态，它有时仍然相当受限。

我们用函数 #sf[pair_map] 来说明这一局限。它定义为
$lambda f x y. (f space x, space f space y)$，它接收一个函数和一对参数，返回把该函数应用于每个参数所得结果组成的序对。（本可以把参数作为一个序对接收——名字 #sf[pair_map] 即由此而来——但分开接收稍微简单一些。）

这个函数在 System #sf[F] 中可以被赋予如下两个_不相容的_类型：
$
  forall alpha_1. forall alpha_2. quad & (alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2 \
  forall alpha_1. forall alpha_2. & (forall alpha. alpha -> alpha) -> alpha_1 -> alpha_2 -> alpha_1 times alpha_2
$
第一个要求 $x$ 和 $y$ 具有共同的类型，第二个要求 $f$ 是多态的。反过来说，第一个允许函数的定义域和值域任意，第二个允许参数的类型任意。

遗憾的是，在 System #sf[F] 中，无法给 #sf[pair_map] 一个涵盖上述两种情形的类型。要做到这一点，就得描述形如 $forall alpha. tau[alpha] -> sigma[alpha]$ 的函数类型。它们对 $alpha$ 多态，而定义域和值域可以分别由任意的单洞类型上下文 $tau$ 和 $sigma$ 给出。

为了解决这一问题，我们需要对 $sigma$ 和 $tau$ 进行抽象，它们在这里是单洞上下文，_即_ kind 为 $star.op -> star.op$ 的_类型函数_：
$
  forall phi. forall psi. forall alpha_1. forall alpha_2. (forall alpha. phi space alpha -> psi space alpha) -> phi space alpha_1 -> phi space alpha_2 -> psi space alpha_1 times psi space alpha_2
$
这正是 System $sans(F)^omega$ 所提供的。

== 从 System #sf[F] 到 System $sans(F)^omega$ <gloss-kind>

#[*kind。*] 为了突出 System #sf[F] 与 System $sans(F)^omega$ 之间的微小差异，我们首先引入一个带 kind 的 System #sf[F]
的替代表述。这完全不改变表达力：kind 用来对不同 kind 的类型变量进行分类，不过这里仅引入唯一的 kind，即 $*$；我们仍用元变量 $kappa$ 表示任意 kind，尽管它目前只有一个元素。

于是，类型的良构性 $Gamma tack tau$ 可以改写为一个 kinding 判断 $Gamma tack tau : *$，归纳定义如下：
#rules(
  gn(rule($#rd($tack Gamma$)$, $alpha : kappa in Gamma$, $Gamma tack alpha : kappa$)),
  gn(rule($Gamma tack tau_1 : *$, $Gamma tack tau_2 : *$, $Gamma tack tau_1 -> tau_2 : *$)),
  gn(rule($Gamma, alpha : kappa tack tau : *$, $Gamma tack forall alpha kk kappa. tau : *$)),
)
#rules(
  rd($tack emptyset$),
  rd(rule($tack Gamma$, $alpha in.not dom(Gamma)$, $tack Gamma, alpha : kappa$)),
  rd(rule($Gamma tack tau : *$, $x in.not dom(Gamma)$, $tack Gamma, x : tau$)),
)
然后在类型抽象和全称类型中为类型变量加上 kind 标注：
$
  tau ::= dots | forall alpha #gn($kk kappa$). tau #h(5em) M ::= dots | Lambda alpha #gn($kk kappa$). M
$
类型抽象和类型应用的类型规则相应地修改。
#rules(
  rule(name: "Tabs", $Gamma, alpha : kappa tack M : tau$,
    $Gamma tack Lambda alpha #gn($kk kappa$). M : forall alpha #gn($kk kappa$). tau$),
  rule(name: "Tapp", $Gamma tack M : forall alpha #gn($kk kappa$). tau$, gn($Gamma tack tau' : kappa$),
    $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
到目前为止，这仍是 System #sf[F] 的一个等价形式化。

#[*类型函数。*] 现在我们添加类型函数，从 System #sf[F] 走向 System $sans(F)^omega$。为此，我们扩展 kind 的文法，使其也能描述类型函数的 kind：
$ kappa ::= * | #gn($kappa => kappa$) $
注意这不仅引入了新 kind $* => *$，还引入了任意形状的 kind，使得类型函数也可以把其他类型函数作为参数，或把它们作为结果返回。现在我们可以在类型表达式中引入类型函数和类型应用：
$ tau ::= dots | #rd($lambda alpha kk kappa. tau$) | #rd($tau space tau$) $
它们附带如下 kinding 规则：
#rules(
  rule(name: "WfTypeApp", $Gamma tack tau_1 : kappa_2 => kappa_1$, $Gamma tack tau_2 : kappa_2$,
    $Gamma tack tau_1 space tau_2 : kappa_1$),
  rule(name: "WfTypeAbs", $Gamma, alpha : kappa_1 tack tau : kappa_2$,
    $Gamma tack lambda alpha kk kappa_1. tau : kappa_1 => kappa_2$),
)

#[*类型归约。*] 类型还必须配备类型层面的 $beta$-归约：#footnote[译注　原文把归约结果写作 $[alpha |-> tau] sigma$，将被代换的类型与代入的类型写反了。]
$ (lambda alpha. tau) space sigma --> [alpha |-> sigma] tau $
这个规则可以在_任何类型上下文_中应用。也就是说，若 $cal(T)$ 是任意的单洞类型上下文，则
#rules(rule($tau --> tau'$, $cal(T)[tau] --> cal(T)[tau']$))
注意类型语言变得同构于简单类型 $lambda$-演算：原来的类型对应 kind，原来的项对应类型。因此，类型归约就是简单类型 $lambda$-演算中的（完全）归约。于是，类型归约保持 kind#footnote[在前面只对传值调用证明了主体归约，同一性质对完全归约也成立。]。因此，kind 是_可擦除的_：只需在读入类型表达式时检查，之后便可忽略。与类型一样，kind 不参与归约，只是在归约过程中被携带着。

类型归约是强规范化的，它在类型上诱导出一个等价关系，记为 $scripts(equiv)_beta$：两个类型等价当且仅当它们具有相同的范式。不过，高效的实现可以按需归约。

表达式的定型是在类型等价意义下进行的：
#rules(rule(name: "TConv", $Gamma tack M : tau$, rd($tau scripts(equiv)_beta tau'$), $Gamma tack M : tau'$))
如果项满足 $Gamma tack M : tau$，那么它的类型也满足 kinding 判断 $Gamma tack tau : *$（就像在 System #sf[F] 中保证良构性一样）。注意
System $sans(F)^omega$ 中类型检查的可判定性依赖于类型等价的可判定性，而后者在这里由类型的强规范化得出。

#fig(caption: [System $sans(F)^omega$ 总览])[
  #set align(left)
  *语法*
  $
    kappa & ::= * | kappa => kappa \
    tau & ::= alpha | tau -> tau | forall alpha #gn($kk kappa$). tau | #rd($lambda alpha kk kappa. tau$) | #rd($tau space tau$) \
    M & ::= x | lambda x : tau. M | M space M | Lambda alpha #gn($kk kappa$). M | M space tau
  $
  *kinding 规则*
  #rules(
    rd($tack emptyset$),
    rd(rule($tack Gamma$, $alpha in.not dom(Gamma)$, $tack Gamma, alpha : kappa$)),
    rd(rule($Gamma tack tau : *$, $x in.not dom(Gamma)$, $tack Gamma, x : tau$)),
    rule(name: "KVar", $alpha : kappa in Gamma$, $Gamma tack alpha : kappa$),
  )
  #rules(
    rule(name: "KArrow", $Gamma tack tau_1 : *$, $Gamma tack tau_2 : *$, $Gamma tack tau_1 -> tau_2 : *$),
    rule(name: "WfTypeForall", $Gamma, alpha : kappa tack tau : *$, $Gamma tack forall alpha kk kappa. tau : *$),
    rule(name: "KAbs", $Gamma, alpha : kappa_1 tack tau : kappa_2$,
      $Gamma tack lambda alpha kk kappa_1. tau : kappa_1 => kappa_2$),
    rule(name: "KApp", $Gamma tack tau_1 : kappa_2 => kappa_1$, $Gamma tack tau_2 : kappa_2$,
      $Gamma tack tau_1 space tau_2 : kappa_1$),
  )
  *类型规则*
  #rules(
    rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
    rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
    rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$,
      $Gamma tack M_1 space M_2 : tau_2$),
  )
  #rules(
    rule(name: "Tabs", $Gamma, alpha #gn($: kappa$) tack M : tau$,
      $Gamma tack Lambda alpha #gn($kk kappa$). M : forall alpha #gn($kk kappa$). tau$),
    rule(name: "Tapp", $Gamma tack M : forall alpha #gn($kk kappa$). tau$, gn($Gamma tack tau' : kappa$),
      $Gamma tack M space tau' : [alpha |-> tau'] tau$),
    rd(rule(name: "TEquiv", $Gamma tack M : tau$, $Gamma tack tau scripts(equiv)_beta tau'$,
      $Gamma tack M : tau'$)),
  )
  *动态语义*（不变，只是项中带有 kind 标注）
  #grid(columns: (1fr, auto), align: horizon,
    $
      V & ::= lambda x : tau. M | Lambda alpha kk kappa. V \
      E & ::= [thin] space M | V space [thin] | [thin] space tau | Lambda alpha kk kappa. [thin] \
      \
      (lambda x : tau. M) space V & --> [x |-> V] M \
      (Lambda alpha kk kappa. V) space tau & --> [alpha |-> tau] V
    $,
    rule(name: "Context", $M --> M'$, $E[M] --> E[M']$))
] <fig-fw>

不过，我们不需要归约项内部的类型。类型检查中的类型转换需要类型归约，但这种归约不必在项上进行；项中绑定类型变量所带的 kind 标注保持不变。

=== 性质

主要性质仍然成立，证明与 System #sf[F] 中的证明相似。#footnote[译注　英文原文此处作 System $sans(F)^omega$。按本节上下文，所指应是扩展前的 System #sf[F]。]
- _类型可靠性。_证明通过_主体归约_和_进展性_进行。
- _归约的终止性。_在没有其他可用于引入递归的构造（如递归类型、递归定义，或引用、异常、控制等副作用）时，这一性质成立。
- _类型检查是可判定的。_这需要在类型层面进行归约以检查类型相等。可以用完全归约求出两个类型的范式并比较，也可以只归约到头范式。类型的范式是存在的，因为类型语言是一个简单类型 $lambda$-演算（其中 kind 扮演类型的角色）。

== 表达力

System $sans(F)^omega$ 提高了表达力，并解决了上面讨论的 System #sf[F] 的局限：对类型算子进行抽象可以增强多态性，使更多的项具有主类型。下文用 #sf[pair_map] 展示如何获得更一般的类型，再说明如何抽象单子之类的数据结构，以及如何编码非正则数据类型和类型相等，等等。

kind 标注常常使代码难以阅读。为方便起见，我们经常省略它们：用 $alpha$ 和 $beta$ 表示 kind 为 $*$ 的类型变量，用 $phi$
和 $psi$ 表示 kind 为 $* => *$ 的类型变量，或由上下文给出的某个任意 kind $kappa$ 的类型变量。

=== 序对上的映射 <sec-fw-pair-map>

#sf[pair_map] 在隐式类型语言中写作 $lambda f x y. (f space x, space f space y)$。现在，只要对 kind 为 $star.op -> star.op$ 的单参数_类型函数_进行抽象，就能给这个项定型。其显式类型版本为
$
  Lambda phi. Lambda psi. Lambda alpha_1. Lambda alpha_2. lambda (f : forall alpha. #text(fill: red, $phi space alpha -> psi space alpha$)). lambda x : phi space alpha_1. lambda y : phi space alpha_2. (f space alpha_1 space x, space f space alpha_2 space y)
$
其类型为：
$
  forall phi. forall psi. forall alpha_1. forall alpha_2. (forall alpha. phi space alpha -> psi space alpha) -> phi space alpha_1 -> phi space alpha_2 -> psi space alpha_1 times psi space alpha_2
$
我们可以通过实例化恢复它在 System #sf[F] 中的两个不可比较的类型：
$
  & Lambda alpha_1. Lambda alpha_2. sans("pair_map") space (lambda alpha. alpha_1) space (lambda alpha. alpha_2) space alpha_1 space alpha_2 \
  & quad : forall alpha_1. forall alpha_2. (forall alpha. alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2
$
以及
$
  & sans("pair_map") space (lambda alpha. alpha) space (lambda alpha. alpha) \
  & quad : forall alpha_1. forall alpha_2. (forall alpha. alpha -> alpha) -> alpha_1 -> alpha_2 -> alpha_1 times alpha_2
$
实际上，前者并不完全是预期的类型：预期的是 $alpha_1 -> alpha_2$ 而不是 $forall alpha. alpha_1 -> alpha_2$，即去掉无用的量词。这可以通过 $eta$-展开得到：#footnote[译注　原文在“by $eta$-expansion:”之后另起一行多出一个“instantiation:”，此处略去。]
$
  & Lambda alpha_1. Lambda alpha_2. lambda f : alpha_1 -> alpha_2. sans("pair_map") space (lambda alpha. alpha_1) space (lambda alpha. alpha_2) space alpha_1 space alpha_2 space (Lambda alpha. f) \
  & quad : forall alpha_1. forall alpha_2. (alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2
$
注意，尽管 #sf[pair_map] 在 System $sans(F)^omega$ 中的类型比这两个类型都更一般，它仍然不是主类型。例如，$phi$ 和 $psi$
可以依赖于两个变量，_即_具有 kind $* => * => *$。

=== 对类型算子的抽象

给定一个类型算子 $phi$，一个单子由下述记录中的两个函数给出。#footnote[译注　原文作“a pair of two functions”（由两个函数组成的一对），而下式实际为一个记录，此处按下式译出。]它们还须满足相应的单子定律。
$
  sans("monad") & eq.delta lambda phi. {sans("ret") : forall alpha. alpha -> phi space alpha; space sans("bind") : forall alpha. forall beta. phi space alpha -> (alpha -> phi space beta) -> phi space beta} \
  & : (* => *) => *
$
注意 #sf[monad] 具有高阶 kind——而不仅仅是 $* -> *$。

例如，以单子 $m$ 为参数，可以定义下面的泛型映射函数。#footnote[译注　原式把 $m. sans("ret")$ 实例化在 $alpha$。由于 $f space x$ 的类型为 $beta$，此处的类型实参应为 $beta$。]
$
  sans("fmap") & eq.delta Lambda phi. lambda m : sans("monad") phi. \
  & quad quad Lambda alpha. Lambda beta. lambda f : (alpha -> beta). lambda x : phi space alpha. m. sans("bind") alpha space beta space x space (lambda x : alpha. m. sans("ret") beta space (f space x)) \
  & : forall phi. sans("monad") phi -> forall alpha. forall beta. (alpha -> beta) -> phi space alpha -> phi space beta
$

#[*不带归约的类型算子抽象。*] 事实上，#sf[Haskell] 中已经有对类型算子的类型抽象，但它不处理 $beta$-归约。在这种情况下，类型应用 $phi space alpha$ 表现为一个一阶类型 $sans("App") (phi, alpha)$，其中 #sf[App] 是一个 kind 为
$(kappa_1 => kappa_2) => kappa_1 => kappa_2$ 的二元（应用）符号。也就是说，
$ phi space alpha = psi space beta <==> phi = psi and alpha = beta $
其表达力于是更接近 System #sf[F] 而不是 System $sans(F)^omega$。作为这一限制的回报，这种方法与基于一阶合一的类型推断相容。

这种对类型算子的抽象实际上可以用 #sf[OCaml] 模块编码。参见 Yallop 和 White (2014)（以及 Kiselyov）。与 #sf[Haskell] 中一样，这种编码不处理 $beta$-归约，因此与高阶 kind 上的类型推断相容。

=== 存在类型 <sec-fw-existentials>

我们见过 System #sf[F] 中存在类型的编码：
$ sem(exists alpha. tau) eq.delta forall beta. (forall alpha. tau -> beta) -> beta $
因此，存在类型可以作为一个原语族提供
$
  sem(sans("pack")_(exists alpha. tau)) eq.delta Lambda alpha. lambda x : sem(tau). Lambda beta. lambda k : forall alpha. (sem(tau) -> beta). k space alpha space x
$
（$sem(sans("unpack")_(exists alpha. tau))$ 也有类似的编码）。在 System #sf[F] 中，这需要为每个类型 $tau$ 编写不同的代码。事实上，当 $tau$ 变化时共享这段代码需要对 $tau$ 进行抽象，这在 System #sf[F] 中是不可能的——但在 System
$sans(F)^omega$ 中却很自然！

在 System $sans(F)^omega$ 中，我们允许存在类型对高阶 kind 的变量进行抽象：
$ sem(exists alpha. tau) eq.delta forall beta. (forall alpha. tau -> beta) -> beta $
事实上，我们不必为此引入一个专门的构造 $exists alpha. tau$。我们可以改为引入一个以 $kappa$ 为索引、kind 分别为 $(kappa => *) => *$
的类型常量族 $exists_kappa$#footnote[译注　原文此处误作 $kappa => *$；与下文的定义及 kind 表一致，应为 $(kappa => *) => *$。]。然后把 $exists alpha. tau$ 写成 $exists_kappa (lambda alpha. tau)$。

#let r(x) = text(fill: red, x)
重新审视这一编码，可以看出，这里所需的抽象以 kind 为 $kappa => *$ 的类型算子为参数。下式记这个算子为 $psi$，其参数 $phi$ 的 kind 为 $kappa$。#footnote[译注　原文作“we may now abstract over some type variable $phi$ of kind $kappa => *$”，但下式中 kind 为 $kappa => *$ 的是 $psi$，$phi$ 的 kind 为 $kappa$。此处按下式译出。]
$
  sem(exists (phi #r($kk kappa$)). tau) & eq.delta forall (beta #r($kk *$)). (forall (phi #r($kk kappa$)). tau -> beta) -> beta \
  exists_kappa & eq.delta lambda (psi #r($kk kappa => *$)). forall (beta #r($kk *$)). (forall (phi #r($kk kappa$)). psi space phi -> beta) -> beta \
  sans("pack")_kappa & : forall (psi #r($kk kappa => *$)). forall (phi #r($kk kappa$)). psi space phi -> exists_kappa psi \
  & eq.delta Lambda (psi #r($kk kappa => *$)). Lambda (phi #r($kk kappa$)). \
  & quad quad lambda x : psi space phi. Lambda (beta #r($kk *$)). lambda k : forall (phi #r($kk kappa$)). (psi space phi -> beta). k space phi space x \
  sans("unpack")_kappa & : forall (psi kk kappa => *). exists_kappa psi -> forall (beta kk *). (forall (phi kk kappa). (psi space phi -> beta)) -> beta \
  & eq.delta Lambda (psi #r($kk kappa => *$)). lambda x : exists_kappa psi. x
$
其好处在于，这一编码不必在元层面定义，而可以直接作为 System $sans(F)^omega$ 中的项一劳永逸地给出——只是以 kind 为索引。

#[*利用对类型算子的抽象。*] 由于可以对类型函数进行抽象，System $sans(F)^omega$ 中存在类型的编码得以简化，原始的类型构造也可以用类型常量来代替——只有箭头类型因其特殊地位仍保留为原始构造。
$ tau = alpha | lambda alpha : kappa. tau | tau space tau | tau -> tau | sans(G) $
左栏给出了类型常量族 $sans(G) in cal(G)$ 中各常量的 kind：
#grid(columns: (1fr, 1fr), align: horizon,
$
  times & kk * => * => * \
  + & kk * => * => * \
  forall_kappa & kk (kappa => *) => * \
  exists_kappa & kk (kappa => *) => *
$,
$
  (tau_1 times tau_2) & eq.delta (times) space tau_1 space tau_2 \
  (tau_1 + tau_2) & eq.delta (+) space tau_1 space tau_2 \
  forall (phi #r($kk kappa$)). tau & eq.delta forall_kappa (lambda (phi #r($kk kappa$)). tau) \
  exists (phi #r($kk kappa$)). tau & eq.delta exists_kappa (lambda (phi #r($kk kappa$)). tau)
$)
为书写方便，仍可使用右栏所列的记号。它们都是语法糖。#footnote[译注　原文将 $+$ 的结果 kind 写作 $kappa$，并在右栏积类型与和类型的等式左侧漏掉了下标。此处已与等式右侧统一。]

#[*对 kind 的抽象。*] 尽管这本身不属于 System $sans(F)^omega$，我们也可以允许对 small kind 的直谓抽象（见第 #ref(<sec-fw-kinds>, supplement: none) 节），_即_允许形如 $lambda chi. tau$、kind 为 $forall chi. kappa$ 的类型，其中 $chi$ 对 small kind 进行抽象。于是我们可以写：
#grid(columns: 3, column-gutter: 2em, align: horizon,
$
  hat(forall) & kk forall chi. (chi => *) => * \
  hat(exists) & kk forall chi. (chi => *) => *
$,
$
  forall phi : kappa. tau & eq.delta hat(forall) kappa space (lambda (phi #r($kk kappa$)). tau) \
  exists phi : kappa. tau & eq.delta hat(exists) kappa space (lambda (phi #r($kk kappa$)). tau)
$,
$
  forall phi. tau & eq.delta hat(forall) space (lambda phi. tau) \
  exists phi. tau & eq.delta hat(exists) space (lambda phi. tau)
$)
中间一栏是把类型常量 $hat(forall)$ 和 $hat(exists)$ 先应用于一个 kind、再应用于一个类型，右栏则是省略 kind 时的同样写法。

=== 非正则 ADT 的 Church 编码

_正则_ ADT 可以在 System #sf[F] 中编码。例如，列表数据类型
$
  & sans("type") space sans("List") alpha = \
  & quad | sans("Nil") : forall alpha. sans("List") alpha \
  & quad | sans("Cons") : forall alpha. alpha -> sans("List") alpha -> sans("List") alpha
$
具有如下 Church（CPS 风格）编码：
$
  sans("List") & eq.delta lambda alpha. forall beta. beta -> (alpha -> beta -> beta) -> beta \
  sans("Nil") & eq.delta Lambda alpha. Lambda beta. lambda n : beta. lambda c : (alpha -> beta -> beta). n \
  sans("Cons") & eq.delta Lambda alpha. lambda x : alpha. lambda ell : sans("List") alpha. \
  & quad quad Lambda beta. lambda n : beta. lambda c : (alpha -> beta -> beta). c space x space (ell space beta space n space c) \
  sans("fold") & eq.delta Lambda alpha. Lambda beta. lambda n : beta. lambda c : (alpha -> beta -> beta). lambda ell : sans("List") alpha. ell space beta space n space c
$
它在 System #sf[F] 中是良类型的。

人们也许会尝试推广这个签名，允许 $beta$ 依赖于 $alpha$，从而把 $beta$ 替换为 kind 为 $* => *$ 的算子 $phi$ 对 $alpha$ 的应用 $phi space alpha$：
$
  sans("List") & eq.delta lambda alpha. forall phi. phi space alpha -> (alpha -> phi space alpha -> phi space alpha) -> phi space alpha \
  sans("Nil") & eq.delta Lambda alpha. Lambda phi. lambda n : phi space alpha. lambda c : (alpha -> phi space alpha -> phi space alpha). n \
  sans("Cons") & eq.delta Lambda alpha. lambda x : alpha. lambda ell : sans("List") alpha. \
  & quad quad Lambda phi. lambda n : phi space alpha. lambda c : (alpha -> phi space alpha -> phi space alpha). c space x space (ell space phi space n space c) \
  sans("fold") & eq.delta Lambda alpha. Lambda phi. lambda n : phi space alpha. lambda c : (alpha -> phi space alpha -> phi space alpha). lambda ell : sans("List") alpha. ell space phi space n space c
$
这看起来更抽象，因为 $beta$ 现在是 $phi space alpha$，它可以依赖于 $alpha$。

其实并非如此！要当心无用的过度推广！对于正则 ADT，$phi$ 的每次使用都作用于同一个 $alpha$，因此这个接口并不比前一个更一般。（通过实例化前一个接口，很容易就能恢复这个接口。）然而，这一额外的自由度将是编码非正则 ADT 的关键。

#example[
  举一个更简单的过度推广的例子，取类型为 $forall alpha. alpha -> alpha$ 的恒等函数 _id_。把 _id_ 的类型参数实例化为 $phi space alpha$，再对 $phi$ 和 $alpha$ 抽象，就得到
  $Lambda phi. Lambda alpha. italic("id") space (phi space alpha)$。这个项的类型 $forall phi. forall alpha. phi space alpha -> phi space alpha$ 看起来更一般，却可以直接用原来的 _id_ 构造出来。#footnote[译注　原文对实例化方向的文字说明与公式相反，此处以公式为准。]
]

当然，把类型抽象提升到更高的秩有时是关键所在，#sf[pair_map] 的定型就是一例。

编码非正则 ADT 也是如此。考虑 Okasaki 在其纯函数式高效序列实现中所用的数据类型 #sf[Seq]：
$
  & sans("type") space sans("Seq") alpha = \
  & quad | sans("Nil") : forall alpha. sans("Seq") alpha \
  & quad | sans("Zero") : forall alpha. sans("Seq") (alpha times alpha) -> sans("Seq") alpha \
  & quad | sans("One") : forall alpha. alpha -> sans("Seq") (alpha times alpha) -> sans("Seq") alpha
$
它在 System $sans(F)^omega$ 中的编码如下。各构造子和 $sans("fold")$ 都先给出擦除类型后的项，再给出类型及相应的显式类型项。#footnote[译注　原文在无类型的 $sans("Zero")$ 中多写了 $alpha$，又在显式类型的 $sans("Nil")$ 和 $sans("One")$ 中分别漏掉了 $n$ 和 $s$ 的类型实参 $alpha$。下式已按各分支的类型订正。]
#let b(x) = text(fill: blue, x)
#let SeqT = $forall phi. (forall alpha. phi space alpha) -> (forall alpha. phi space (alpha times alpha) -> phi space alpha) -> (forall alpha. alpha -> phi space (alpha times alpha) -> phi space alpha) -> phi space alpha$
#let SeqArgs = $lambda n : forall alpha. phi space alpha. lambda z : forall alpha. phi space (alpha times alpha) -> phi space alpha. lambda s : forall alpha. alpha -> phi space (alpha times alpha) -> phi space alpha.$
$
  sans("Seq") & eq.delta lambda alpha. #SeqT \
  sans("Nil") & eq.delta lambda n. lambda z. lambda s. space n \
  & : #b($forall alpha. space sans("Seq") alpha$) \
  & = Lambda alpha. space Lambda phi. #SeqArgs space n space alpha \
  sans("Zero") & eq.delta lambda ell. space lambda n. lambda z. lambda s. z space (ell space n space z space s) \
  & : #b($forall alpha. space sans("Seq") (alpha times alpha) -> sans("Seq") alpha$) \
  & = Lambda alpha. lambda ell : sans("Seq") (alpha times alpha). \
  & quad quad Lambda phi. #SeqArgs \
  & quad quad quad z space alpha space (ell space phi space n space z space s) \
  sans("One") & eq.delta lambda x. lambda ell. space lambda n. lambda z. lambda s. s space x space (ell space n space z space s) \
  & : #b($forall alpha. space alpha -> sans("Seq") (alpha times alpha) -> sans("Seq") alpha$) \
  & = Lambda alpha. lambda x : alpha. lambda ell : sans("Seq") (alpha times alpha). \
  & quad quad Lambda phi. #SeqArgs \
  & quad quad quad s space alpha space x space (ell space phi space n space z space s) \
  sans("fold") & eq.delta lambda ell. lambda n. lambda z. lambda s. ell space n space z space s \
  & : #b($forall alpha. sans("Seq") alpha -> #SeqT$) \
  & = Lambda alpha. lambda ell : sans("Seq") alpha. Lambda phi. #SeqArgs \
  & quad quad ell space phi space n space z space s
$
如果没有给出有类型的 Church 编码，可以按如下步骤重建它：
- 首先，构造无类型的 Church 编码：
  - 编码的类型就是按情形析构的类型：它带有参数（对 $alpha$ 多态），并对序列的结果类型进行抽象（对 $phi$ 多态），然后接收与数据类型构造子数目相同的函数，最后返回一个类型为 $phi space alpha$ 的项，因此 $phi$ 和 $alpha$ 都由使用者选择。
  - 然后可以写出无类型的编码：每个构造子只是等待三个析构函数（对应三种构造子的三个动作），并把与自己对应的动作应用于自己的参数。
  - $sans("fold")$ 把 $sans("Seq") alpha$ 的消去形式作 $eta$-展开。它对 $alpha$ 多态，先接收一个类型为 $sans("Seq") alpha$ 的参数 $ell$，然后为每个构造子接收一个动作，把这些动作传给 $ell$。#footnote[译注　原文作“Fold is just the $eta$-expansion of the type of $sans("Seq") alpha$”（$sans("fold")$ 不过是 $sans("Seq") alpha$ 的类型的 $eta$-展开），此处按 $sans("fold")$ 的定义意译。原文又把 $ell$ 的类型展开写作 $lambda alpha. forall phi. (forall alpha. phi space alpha) -> (forall alpha. phi space (alpha times alpha) -> phi space alpha) -> (forall alpha. alpha -> phi space (alpha times alpha) -> phi space alpha) -> phi space alpha A$，有误（多了 $lambda alpha.$ 与末尾的 $A$），此处依上式写为 $sans("Seq") alpha$。]
- 其次，各构造函数的类型与相应构造子的类型完全相同。
- 第三，把无类型编码与编码的类型结合起来，就可以机械地推导出显式类型的编码。

#fig(caption: [#sf[OCaml] 中用 GADT 表示的 Leibniz 相等])[
  #set align(left)
  ```ocaml
  module Eq : EQ = struct
    type ('a, 'b) eq = Eq : ('a, 'a) eq
    let coerce (type a) (type b) (ab : (a,b) eq) (x : a) : b = let Eq = ab in x
    let refl : ('a, 'a) eq = Eq
    (* 使用 GADT 时，类型检查器会自动传播这些等式。 *)
    let symm (type a) (type b) (ab : (a,b) eq) : (b,a) eq = let Eq = ab in ab
    let trans (type a) (type b) (type c)
        (ab : (a,b) eq) (bc : (b,c) eq) : (a,c) eq = let Eq = ab in bc
    let lift (type a) (type b) (ab : (a,b) eq) : (a list, b list) eq =
      let Eq = ab in Eq
  end
  ```
] <fig-leibniz-ocaml>

注意这里高秩是必需的，因为对每个构造子，$phi$ 既要作用于 $alpha$，又要作用于 $alpha times alpha$。这就是非正则 ADT 不能在
System #sf[F] 中编码的原因。

列表数据类型的编码也可以类似地得到，事后再意识到对 $phi$ 多态并无收益，因为 $phi$ 的所有出现总是作用于同一个变量
$alpha$。正则数据类型的 Church 编码总是如此，因此一开始就没有必要这样过度推广。

=== 用显式 coercion 编码 GADT

GADT 可以用单一的相等类型、存在类型和非正则数据类型来编码。#ref(<fig-leibniz-ocaml>) 给出了 #sf[OCaml] 中用 GADT 实现的 Leibniz 相等。#footnote[译注　原文正文及图 7.2、图 7.3 的图题均拼作“Leibnitz”，此处统一作 Leibniz。]于是，一个类型为 $(tau, sigma) space sans("Eq.eq")$ 的值可以用作类型 $tau$ 与 $sigma$ 相等的证明。

Leibniz 相等也可以在 System $sans(F)^omega$ 中定义（见 #ref(<fig-leibniz-fw>)）。左栏中带底色的子项与右栏中同色的类型一一对应，便于核对类型检查。#footnote[译注　原文作“we have overlined proof terms and their types”（为证明项及其类型加了上划线），但原图实际用的是底色标记，此处按图译出。]

#let g(x) = box(fill: rgb("#c8f5c8"), outset: (y: 2pt), x)
#fig(caption: [System $sans(F)^omega$ 中的 Leibniz 相等])[
  #set align(left)
  $
    sans("Eq") & eq.delta lambda alpha. lambda beta. forall phi. phi space alpha -> phi space beta & #h(2em) & "因此，" sans("Eq") alpha space beta equiv forall phi. phi space alpha -> phi space beta \
    sans("coerce") & eq.delta lambda p. lambda x. p space x \
    & : \
    & = Lambda alpha. Lambda beta. lambda p : sans("Eq") alpha space beta. lambda x : alpha. p space (lambda gamma. gamma) space x \
    sans("refl") & eq.delta lambda x. space x \
    & quad : \
    & quad = x \
    & : forall alpha. forall phi. phi space alpha -> phi space alpha quad equiv quad forall alpha. sans("Eq") alpha space alpha \
    sans("symm") & eq.delta lambda p. #g($p$) space (sans("refl")) \
    & quad : \
    & quad = #g($p space (lambda gamma. sans("Eq") gamma space alpha)$) space (sans("refl") space alpha) \
    & : forall alpha. forall beta. sans("Eq") alpha space beta -> sans("Eq") beta space alpha & #h(2em) & #g($: sans("Eq") alpha space alpha -> sans("Eq") beta space alpha$) \
    sans("trans") & eq.delta lambda p. lambda q. #g($q$) space p \
    & quad : \
    & quad = #g($q space (sans("Eq") alpha)$) space p \
    & : forall alpha. forall beta. forall gamma. sans("Eq") alpha space beta -> sans("Eq") beta space gamma -> sans("Eq") alpha space gamma & #h(2em) & #g($: sans("Eq") alpha space beta -> sans("Eq") alpha space gamma$) \
    sans("lift") & eq.delta lambda p. #g($p$) space (sans("refl")) \
    & quad : \
    & quad = #g($p space (lambda gamma. sans("Eq") (phi space alpha) space (phi space gamma))$) space (sans("refl") space (phi space alpha)) \
    & : forall alpha. forall beta. forall phi. sans("Eq") alpha space beta -> sans("Eq") (phi space alpha) space (phi space beta) & #h(2em) & #g($: sans("Eq") (phi space alpha) space (phi space alpha) -> sans("Eq") (phi space alpha) space (phi space beta)$)
  $
] <fig-leibniz-fw>

这里只实现了 System #sf[Fc] 的部分 coercion：没有相等的分解（#sf[Lift] 的逆），因为它需要类型算子的单射性，而这不能假定。因此仍缺少一些相等证明。还要注意，在这一编码中，等价和提升必须显式写出，既繁琐又晦涩，而在 GADT 中它们是隐式的。

== 超越 $sans(F)^omega$

=== 分层

我们照常定义 kind 的秩：基本 kind $*$ 的秩为 1，$sans("rank") (kappa_1 => kappa_2)$ 递归地定义为
$max(1 + sans("rank") kappa_1, sans("rank") kappa_2)$。因此，以基本 kind 的类型为参数、kind 为 $* => *$ 或 $* => * => *$ 的类型函数具有秩 2，而以这类类型函数为参数的类型函数，_例如_ kind 为 $(* => *) => *$ 的，具有秩 3。

我们可以定义一个表达力递增的类型系统层级 $F^1 subset.eq F^2 subset.eq F^3 dots subset.eq sans(F)^omega$，其中 $F^n$ 只使用秩不超过 $n$ 的 kind，这个层级的极限是 $sans(F)^omega$。#footnote[译注　原文写作“秩为 $n$”，按上面的包含关系应为“秩不超过 $n$”。]因此，System #sf[F] 就是 $F^1$。实践中使用的大多数例子（以及我们写过的大多数例子）都位于 $F^2$，恰好在 System #sf[F] 之上。（有时秩会偏移一位，从 System #sf[F] 对应 $F^2$ 开始。）

=== kind <sec-fw-kinds>

#[*kind 抽象。*] 在第 #ref(<sec-fw-existentials>, supplement: none) 节中，我们使用了对 kind 的抽象。严格地说，这已超出 System $sans(F)^omega$。这里必须小心，因为 kind 抽象必须是直谓的：首先引入 small kind $k$，然后引入允许对 small kind 进行抽象的 large kind $forall chi. kappa$，_即_其中 $chi$ 只取遍 small kind。
$
  k & ::= chi | * | k => k \
  kappa & ::= k | forall chi. kappa | kappa => kappa \
  tau & ::= alpha | tau -> tau | forall alpha :: kappa. tau | lambda alpha :: kappa. tau | tau space tau
$
其中 $chi$ 是 small kind 变量。#footnote[译注　原文 small kind 的文法漏列了 $chi$。在 $forall chi. kappa$ 中，$chi$ 可以出现在 $kappa$ 中。]直谓的 kind 多态保持 $sans(F)^omega$ 的主要性质。然而，如果我们允许非直谓的 kind 抽象，_即_用多态 kind 实例化 kind 变量，就会陷入
Girard 悖论，类型系统将不再可靠（逻辑上不一致）。#footnote[译注　原文作“the type system would be ill-founded”，此处意译。]

Hurkens (1995) 提出了这一悖论的一个简化形式，Coquand (1996) 对其进行了重新审视。这个悖论可以在允许非直谓 kind 抽象的 $sans(F)^omega$ 扩展中实现。#footnote[参见 #link("https://pauillac.inria.fr/~remy/mpri/hurkens.fw")[`https://pauillac.inria.fr/~remy/mpri/hurkens.fw`]。译注　原文此句写作“impredicative type abstraction”（非直谓类型抽象），按本节上下文指对 kind 的抽象，故译作“非直谓 kind 抽象”。]

有了 kind 多态，第 #ref(<sec-fw-existentials>, supplement: none) 节所示的量词编码就可以用单个常量代替以 kind 为索引的常量族。它还带来了更多的主类型——例如可参见第 #ref(<sec-fw-pair-map>, supplement: none) 节关于 #sf[pair_map] 的讨论。

#[*多个基本 kind*] 我们只使用了单个基本 kind $*$。允许多个基本 kind 不会带来问题。例如，我们可以引入一个额外的 kind #sf[field]，并声明类型构造子：
$
  sans("filled") & : * => sans("field") #h(6em) & sans("box") & : sans("field") => * \
  sans("empty") & : sans("field")
$
这将阻止形成诸如 $sans("box") (alpha -> sans("filled") alpha)$ 之类的类型。这使得可以构造类型为 $sans("box") theta$ 的值
$v$，其中 $theta$ 的 kind 为 #sf[field]，它静态地说明 $v$ 是填有（#sf[filled]）一个类型为 $tau$ 的值，还是为空（#sf[empty]）。#sf[OCaml] 中也用这种 kinding 规则处理对象类型的行，只是表层语法对用户隐藏了 kind：
```ocaml
let get (x : < get : 'a; .. >) : 'a = x#get
```
这里的 `..` 代表一个变量。它属于另一个基本 kind，表示由其余方法类型组成的_行_。

=== 递归 <gloss-equirecursive-kinds>

#[*等价递归类型*] 即使在 System #sf[F] 中，检查两个等价递归类型是否相等也并不简单，因为展开时可能需要 $alpha$-变换来避免变量捕获。（另见
Gauthier 和 Pottier (2004)。）对于高阶类型，情况更加棘手，因为在函数 kind 上展开可能暴露出新的类型可约式。

此外，类型语言会变成带不动点算子的简单类型 $lambda$-演算：类型归约可能不终止。因此类型相等变得不可判定，类型检查也是如此。

一个解决办法是把递归限制在基本 kind $*$ 上。这允许定义递归类型，但不允许递归的类型函数。这样的扩展已被证明是可靠且可判定的，但仅限于等价递归类型的弱形式（有展开规则而没有唯一性规则）——参见 Cai et al. (2016)。

#[*equirecursive kinds*] 递归也可以只发生在 kind 层面，允许 kind 本身是递归的。那样，类型语言就是带递归类型的简单类型 $lambda$-演算，它等价于_无类型_ $lambda$-演算：每个项都可定型。因此，如果不加进一步的限制，类型归约可能不终止，类型相等也无法良好定义。

Pottier 提出的一个解决办法是要求递归 kind 是 productive 的。其做法是沿用 Nakano (2000, 2001) 控制项上递归的思想，但将其提升一个层次。于是类型相等是良定义的，但只是半可判定的。Pottier (2011) 利用这个扩展，给出了从带引用的 System #sf[F] 到带 guarded recursive kinds 的 System $sans(F)^omega$ 的翻译，从而消去了引用。

=== 函子的编码 <gloss-generative-functor>

早期版本的 #sf[OCaml] 采用 _generative functor_：当函子返回一个抽象类型时，把该函子两次应用于完全相同的结构，会产生两个新的、互不相容的抽象类型。相比之下，_applicative functor_ 返回的两个结构的抽象类型是相容的，因而可以互操作。

#[*generative functor*] generative functor 可以在 System #sf[F] 中用存在类型编码（只要我们忽略参数化类型——或者把它们当作原语处理）。其思想是给函子 $F$ 一个如下形式的类型
$ forall macron(alpha). tau[macron(alpha)] -> exists macron(beta). sigma[macron(alpha), macron(beta)] $
这里 $tau[macron(alpha)]$ 表示带有某些抽象类型 $macron(alpha)$ 的参数签名，而 $exists macron(beta). sigma[macron(alpha), macron(beta)]$
表示函子应用结果的签名。也就是说，出现在结果签名中的抽象类型 $macron(alpha)$ 来自参数，并与参数共享；而 $macron(beta)$
是函子应用所创建的抽象类型，具有与参数无关的全新身份。

因此，用_同一个_参数（从而是相同的 $macron(alpha)$）连续两次应用函子，再分别打开两个结果中的存在类型，就会得到两个签名，且其抽象类型 $macron(beta)_1$ 和 $macron(beta)_2$ 互不相容。

示意地说，把函子 `F` 两次应用于同一个结构参数 `X`（如左栏所示）会被定型为右栏所示的形式：
#align(center, grid(columns: 2, column-gutter: 4em, align: left,
$
  & bold("let module") sans(Z)_1 = sans("F")(sans("X")) bold("in") \
  & bold("let module") sans(Z)_2 = sans("F")(sans("X")) bold("in") dots
$,
$
  & bold("let") macron(beta)_1, sans(Z)_1 = sans("unpack") (sans("F") space macron(rho) space sans("X")) bold("in") \
  & bold("let") macron(beta)_2, sans(Z)_2 = sans("unpack") (sans("F") space macron(rho) space sans("X")) bold("in") dots
$))
因此，两个结果结构 $sans(Z)_1$ 和 $sans(Z)_2$ 具有不相容的抽象类型。（典型地，它们分别包含一个类型为 $beta_1$ 和 $beta_2$
的字段，所以比较 $sans(Z)_1.ell = sans(Z)_2.ell$ 会产生类型错误。）#footnote[译注　原文此处写作 $Z.ell = Z'.ell$，此处按上文的结构名 $sans(Z)_1$、$sans(Z)_2$ 写出。]

#[*applicative functor。*] applicative functor 也可以编码，但需要在 System $sans(F)^omega$ 中使用_高阶_存在类型。

为了使函子 `F` 的两次相同应用相容，我们给它一个如下形式的类型：
$ exists macron(phi). forall macron(alpha). tau[macron(alpha)] -> sigma[macron(alpha), macron(phi) space macron(alpha)] $
这里把存在量词移到箭头和全称量词之外。为此，需要将每个 $beta$ 斯科伦化为以 $macron(alpha)$ 为参数的类型函数 $phi$。#footnote[译注　原文将 $phi$ 的参数误写为 $macron(beta)$，此处依上式订正。]

应用函子 `F` 之前先将其解包，得到一组抽象类型函数 $macron(phi)$，以及一个类型为 $forall macron(alpha). tau[macron(alpha)] -> sigma[macron(alpha), macron(phi) space macron(alpha)]$ 的函子。#footnote[译注　原文作“becoming of type $forall macron(alpha). tau[macron(alpha)] -> sigma[macron(alpha), phi space alpha]$ for some unknown $phi$”，漏了上横线；此处与上文的类型形式统一。]与前面一样，先用结构参数的抽象类型 $macron(rho)$ 实例化该函子，再将其应用于结构 $X$，便得到类型为 $sigma[macron(rho), macron(phi) space macron(rho)]$ 的结构 $Z$。

这里 $macron(phi) space macron(rho)$ 是应用所创建的抽象类型。其中每个 $phi space macron(rho)$ 都是一个新的抽象类型。由于类型函数 $phi$ 本身是抽象的，我们不知道其结果类型的具体表示。#footnote[译注　原文作“Each $phi space rho$ is a new abstract type—one we know nothing about, as it is the application of an abstract type to $macron(rho)$”，此处补上 $rho$ 的上横线，并对后半句作了意译。]然而，只要函子只被打开一次、再用于两次应用，以_相同_参数（从而相同的
$macron(rho)$）进行的两次连续应用将创建两个_相容的_结构，其签名具有相同的_共享_抽象类型 $macron(phi) space macron(rho)$。

示意地说，原来的编码（如下方左侧所示）被替换为右侧的编码：
#align(center, grid(columns: 2, column-gutter: 4em, align: bottom + left,
$
  & bold("let") macron(beta)_1, sans(Z)_1 = sans("unpack") (sans("F")(sans("X"))) bold("in") \
  & bold("let") macron(beta)_2, sans(Z)_2 = sans("unpack") (sans("F")(sans("X"))) bold("in") dots
$,
$
  & bold("let") macron(phi), sans("F") = sans("unpack") sans("F") bold("in") \
  & bold("let") sans(Z)_1 = sans("F") space macron(rho) space sans("X") bold("in") \
  & bold("let") sans(Z)_2 = sans("F") space macron(rho) space sans("X") bold("in") dots
$))
更一般地，函子可以同时有 applicative 部分和 generative 部分，具有如下形式的类型：
$
  exists macron(phi). forall macron(alpha). tau[macron(alpha)] -> exists macron(beta). sigma[macron(alpha), macron(phi) space macron(alpha), macron(beta)]
$
其中 $macron(phi) space macron(alpha)$ 是 applicative 部分共享的抽象类型，$macron(beta)$ 是 generative 部分在每次应用时产生的抽象类型。也可以同时提供两种形式，在 generative functor 和 applicative functor 之间切换。

#slide-hdr[*说明：*]
- 我们使用了斯科伦化，因而借助类型函数把存在类型移到全称类型之外。
- 高阶 kind 的抽象类型对抽象类型的应用可以用来生成新的（部分）抽象类型！

System $sans(F)^omega$ 中 applicative functor 的编码使用这些机制来生成可以共享的抽象类型。更多细节参见 Rossberg et al. (2014) 和
Rossberg (2018)，关于 #sf[OCaml] 模块的形式化另见 Blaudeau et al. (2024, 2025)。

#fig(caption: [用 modular explicits 实现的 #sf[pair_map]])[
  #set align(left)
  ```ocaml
  module type s = sig type t end
  module type op = functor (A:s) -> s

  let dp {F:op} {G:op} {A:s} {B:s} (f:{C:s} -> F(C).t -> G(C).t)
      (x : F(A).t) (y : F(B).t) : G(A).t * G(B).t = f {A} x, f {B} y

  let dp1 (type a) (type b) (f : {C:s} -> C.t -> C.t) : a -> b -> a * b =
    let module F(C:s) = C in let module G = F in
    let module A = struct type t = a end in
    let module B = struct type t = b end in
    dp {F} {G} {A} {B} f

  let dp2 (type a) (type b) (f : a -> b) : a -> a -> b * b =
    let module A = struct type t = a end in
    let module B = struct type t = b end in
    let module F(C:s) = A in let module G(C:s) = B in
    dp {F} {G} {A} {B} (fun {C:s} -> f)
  ```
] <fig-pairmap-implicits>

=== #sf[OCaml] 中的 System $sans(F)^omega$

在 #sf[OCaml] 中，二阶多态并非原生的，但可以用多态方法编码：
```ocaml
let id = object method f : 'a. 'a -> 'a = fun x -> x end
let y (x : < f : 'a. 'a -> 'a >) = x#f x in y id
```
也可以用一等模块编码：
```ocaml
module type S = sig val f : 'a -> 'a end
let id = (module struct let f x = x end : S)
let y (x : (module S)) = let module X = (val x) in X.f x in y id
```
不过，这两种方案都相当冗长。此外，二阶类型并不是一等的。

原则上，也可以用一等模块在 #sf[OCaml] 中获得高秩类型，但由于模块语言中（不必要的）限制，目前还做不到。

modular explicits 是一个原型扩展#footnote[参见 #link("https://github.com/mrmr1993/ocaml")[`https://github.com/mrmr1993/ocaml`]。译注　原文地址写作 `https@github.com:mrmr1993/ocaml`，此处订正。]，它取消了其中一些限制，简化了对一等模块的抽象，并允许对 System $sans(F)^omega$ 进行轻量级编码——仍需一些样板粘合代码。用 modular explicits 实现的
#sf[pair_map] 编码及其两个特化实例见 #ref(<fig-pairmap-implicits>)。#footnote[译注　原文图题作 modular implicits，正文作 modular explicits。示例显式传入各个模块参数。]

System $sans(F)^omega$ 式的高阶多态现在在 #sf[Scala 3] 中也可以使用。例如，单子的例子（签名略有变化）可以定义为：
```scala
trait Monad [F[_]] {
  def pure [A] (x: A) : F[A]
  def flatMap [A, B] (fa: F[A]) (f: A => F[B]) : F[B]
}
```
参见 #link("https://www.baeldung.com/scala/dotty-scala-3")[`https://www.baeldung.com/scala/dotty-scala-3`]。#footnote[译注　原文地址写作 `https://www.baeldung.com/scala/dotty-σ2scala-σ23`，系排版错误，此处订正。]

不过，#sf[Scala 3] 中这一特性并不突出，之前版本的 Scala 也不能直接使用它。此外，Scala 的语法和其他复杂特性也有些令人费解。

#[*下一步是什么？*] 表达力的下一步是依赖类型，见 Barendregt 的 $lambda$-立方体：
#align(center, diagram(10.5, 5.2,
  dnode(3.05, 0.4, text(fill: rgb("#7f7f7f"))[System $sans(F)^omega =$]), dnode(4.6, 0.4, $lambda omega$), dnode(9.2, 0.4, $lambda Pi omega$),
  dnode(1.8, 1.8, text(fill: rgb("#7f7f7f"))[$sans(F) =$]), dnode(2.6, 1.8, $lambda 2$), dnode(7.2, 1.8, $lambda Pi 2$),
  dnode(4.6, 2.8, $lambda underline(omega)$), dnode(9.2, 2.8, $lambda Pi underline(omega)$),
  dnode(2.6, 4.2, $lambda ->$), dnode(7.2, 4.2, $lambda Pi$),
  darrow(2.6, 3.9, 2.6, 2.1, paint: green.darken(30%), label: text(fill: green.darken(30%), $(1)$), lx: -0.35, ly: 0),
  darrow(3.0, 3.92, 4.25, 3.05, paint: blue, dash: "dashed", label: text(fill: blue, $(2)$), lx: 0.25, ly: 0.15),
  darrow(3.0, 4.2, 6.8, 4.2, paint: red, label: text(fill: red, $(3)$), ly: 0.35),
  darrow(4.6, 2.55, 4.6, 0.7, dash: "dashed"), darrow(9.2, 2.55, 9.2, 0.7), darrow(7.2, 3.9, 7.2, 2.1),
  darrow(3.0, 1.52, 4.25, 0.65, paint: blue), darrow(7.6, 1.52, 8.85, 0.65), darrow(7.6, 3.92, 8.85, 3.05),
  darrow(3.0, 1.8, 6.7, 1.8), darrow(5.0, 2.8, 8.6, 2.8, dash: "dashed"), darrow(5.0, 0.4, 8.7, 0.4, paint: red),
))
#block(inset: (left: 2em))[
  #set par(first-line-indent: 0pt)
  (1) 项对类型的抽象，如 System #sf[F]；\
  (2) 类型对类型的抽象，如 System $sans(F)^omega$；\
  (3) 类型对项的抽象：依赖类型 $lambda Pi$、$lambda Pi 2$、$lambda Pi omega$。
]

#sf[Haskell] 中有某种形式的依赖类型，#sf[OCaml] 中则没有。

// ---------------------------------------------------------------------------
= 逻辑关系

#let VV(..x) = $cal(V) #sem(..x)$
#let EE(..x) = $cal(E) #sem(..x)$
#let GG(..x) = $cal(G) #sem(..x)$
#let DD(..x) = $cal(D) #sem(..x)$
#let ev = sym.arrow.b.double
#let B = math.sans("B")
#let tt = math.sans("tt")
#let ff = math.sans("ff")

== 引言

到目前为止，大多数关于项的证明都是对类型推导（或者等价地，对_项_的结构）进行归纳。

逻辑关系是良类型项之间的关系，按_类型_的结构归纳定义。借助逻辑关系，可以通过对_类型_的结构进行归纳来证明项的性质。

逻辑关系可以是 $n$ 元的。不过，我们主要使用一元和二元逻辑关系。一元逻辑关系是以类型为索引的项上的谓词，或者等价地，以类型为索引的项集合。它们通常用于把类型的语义定义为项的集合，作为特例，用来证明类型可靠性或归约的终止性。二元逻辑关系是以类型为索引的关系，或以类型为索引的项对集合。它们通常用于证明程序等价和不干扰（non-interference）性质。

逻辑关系是程序设计语言中常用的一种证明方法。

=== 参数性 <gloss-free-theorem>

参数性是多态的一个推论。对于任意类型 $alpha$，多态函数无法检查类型为 $alpha$ 的参数的内部结构，因此必须以统一的方式处理它们。这往往意味着，在 $beta eta$-转换的意义下，多态类型实际上只有相对较少的 inhabitants，即具有该类型的项。因此，从一个多态类型就能推出这些项的许多性质。

==== 寻找多态函数类型的 inhabitants

例如，类型为 $forall alpha. alpha -> sans("int")$ 的项能做什么？函数不能检查它的参数。因此，它必须总是返回同一个整数，也就是说，它必定是一个常函数。例如，它可以是 $lambda x. n$、$lambda x. (lambda y. y) space n$、$lambda x. (lambda y. n) space x$
_等等_。它们有什么共同点？它们都 $beta eta$-等价于一个形如 $lambda x. n$ 的项。

类型为 $forall alpha. alpha -> alpha$ 的项能做什么？它接收一个类型为 $alpha$ 的参数 $v$（译注　原文此处大写为 $V$，下文均作 $v$），必须返回一个类型为 $alpha$ 的值——但不能检查这个参数的内部结构。因此，它最终必须返回 $v$，_即_它的行为如同 $lambda x. x$——同样是在 $beta eta$ 等价的意义下。

类型为 $forall alpha beta. alpha -> beta -> alpha$ 的项并没有太大不同，它额外接收一个类型为 $beta$ 的值 $w$，但 $v$ 和 $w$
没有办法相互作用。所以这个函数也必须返回 $v$，_即_它的行为如同 $lambda x. lambda y. x$。

现在，类型为 $forall alpha. alpha -> alpha -> alpha$ 的项接收两个类型为 $alpha$ 的参数 $v$ 和 $w$，必须返回一个类型为
$alpha$ 的值。同样，两个参数之间无法相互作用，因为类型 $alpha$ 上没有任何可用的操作。因此它必须返回 $v$ 或 $w$。也就是说，它的行为要么如同 $lambda x. lambda y. x$，要么如同 $lambda x. lambda y. y$——在 $beta eta$ 转换的意义下。

==== Theorems for free

多态函数的类型还可能揭示一个关于其行为的 _free theorem_！

例如，从一个类型为 $forall alpha. sans("List") alpha -> sans("List") alpha$ 的函数 `whoami` 中，我们能了解到哪些性质？
- 结果的长度只依赖于参数的长度；
- 结果的所有元素都是参数的元素；
- 使结果的第 $i$ 个元素取自参数的第 $j$ 个位置的下标对 $(i, j)$ 的选择，与元素的具体取值无关；
- 对参数作保持其形状的变换时，函数的行为与之可交换：
  $ forall f, x, quad #raw("whoami") space (italic("map") space f space x) = italic("map") space f space (#raw("whoami") space x) $

对于列表排序函数，我们能了解到什么性质？它的类型为
$
  sans("sort") : quad forall alpha. (alpha -> alpha -> sans("bool")) -> sans("List") alpha -> sans("List") alpha
$
我们实际上可以推出：如果 $f$ 是保序的，那么排序与 _map_ 可交换。形式上：
$
  & (forall x, y, quad sans("cmp")_2 space (f space x) space (f space y) = sans("cmp")_1 space x space y) quad ==> \
  & #h(6em) forall ell, quad sans("sort") space sans("cmp")_2 space (sans("map") space f space ell) = sans("map") space f space (sans("sort") space sans("cmp")_1 space ell)
$
这样的性质可以用来大幅减少测试：特别地，如果 #sf[sort] 在整数列表上是正确的，那么它在任何列表上都正确。注意 #sf[sort] 的类型有许多其他 inhabitants（例如按逆序排序的函数，或删除或添加重复元素的函数），但它们都满足这个 free theorem。

==== 若干读物

Reynolds (1983) 对参数性进行了广泛研究。Wadler (1989, 2007) 在 ML 社区推广了参数性。他的论文 _Theorems for free!_ 就包含了列表排序函数的例子。

Pitts (2000) 给出了基于操作语义的阐述。

Bernardy et al. (2010) 推广了这一思想在测试上的应用：他们展示了如何把对任意多态函数的测试，归结为在某些特定类型的（可能无限多个）特定值上的测试。

== 简单类型 $lambda$-演算的规范化

一般而言，只要类型或项中没有加入任何形式的递归，类型还能保证程序终止。即使之后要显式地加入递归，“不终止只能来自递归构造，没有递归构造就不会发生”也是设计上的一个重要性质。

在更丰富的类型系统（例如 System $sans(F)^omega$）中，简单类型 $lambda$-演算还被提升到了类型层面：那里的类型语言本身就是一个简单类型
$lambda$-演算，类型相等的可判定性依赖于类型层面归约的终止性。

证明 $lambda$-演算的片段中归约的终止性通常很困难，因为归约可能产生新的可约式，或复制已有的可约式。不过，简单类型
$lambda$-演算的终止性证明足够简单，也足够有意思，值得在这里介绍。注意，我们对简单类型 $lambda$-演算的表述配备的是传值调用语义，而终止性证明通常是在强求值策略下进行的，即归约可以发生在任何上下文中。

我们沿用 Pierce (2002) 的证明框架，它是 Hindley 和 Seldin (1986) 一个较早证明在传值调用设定下的现代表述。这一证明方法如今已成为标准方法，源自 Tait (1967)。

思路是先构造类型为 $tau$ 的终止闭项的集合 $EE(tau)$，再通过对项的归纳证明任何类型为 $tau$ 的项都属于 $EE(tau)$。遗憾的是，这样陈述的假设太弱了。这类证明的难点通常在于找到足够强的归纳假设。这里的解决办法是要求 $EE(tau_1 -> tau_2)$ 中的项不仅终止，而且在应用于 $EE(tau_1)$ 中的任何项时也终止。

我们取带原始布尔值和条件式的传值调用简单类型 $lambda$-演算。用 #sf[B] 表示布尔类型，用 #sf[tt] 和 #sf[ff] 表示 #sf[true] 和
#sf[false]。

#definition[
  _对 ground type $tau$（即不含自由类型变量的类型）的结构作归纳，递归定义 $VV(tau)$ 和 $EE(tau)$。它们分别是该类型的闭值集合和闭表达式集合的子集。_
  $
    VV(B) & eq.delta {tt, ff} \
    VV(tau_1 -> tau_2) & eq.delta {lambda x : tau_1. M | forall V in VV(tau_1), space (lambda x : tau_1. M) space V in EE(tau_2)} \
    EE(tau) & eq.delta {M | exists V in VV(tau), space M ev V}
  $
]

我们把 $M -->^* N$ 简写为 $M ev N$。目标是证明任何类型为 $tau$ 的闭表达式都属于 $EE(tau)$。

#[*注记*] 尽管逻辑关系中通常要求良类型性，但_这里实际上并不需要它_，所以省略了：否则就得承担不必要的类型保持证明义务。

集合 $EE(tau)$ 可以看作一个谓词，_即_一元关系。它被称为（一元）_逻辑关系_，因为它是按类型的结构归纳定义的。

==== 直接性质

- 按定义，$VV(tau) subset.eq EE(tau)$。
- $EE(tau)$ 在逆归约下封闭——按定义，_即_若 $M ev N$ 且 $N in EE(tau)$，则 $M in EE(tau)$。
- $EE(tau)$ 在归约下封闭：由合流性（归约是确定性的），若 $M ev N$ 且 $M ev V$，则 $N ev V$。
- 按 $EE(tau)$ 的定义，$EE(tau)$ 中任何项 $M$ 的归约都终止。

#[*规范化*] 因此，只剩下证明任何类型为 $tau$ 的项都属于 $EE(tau)$：

#lemma[若 $emptyset tack M : tau$，则 $M in EE(tau)$。]

证明是对 $M$（的类型推导）进行归纳。然而，抽象的情形需要一个针对开项的类似陈述。因此需要加强引理，_即_也给开项一个语义：对其自由变量的语义进行抽象，把类型为 $tau$ 的自由项变量解释为 $VV(tau)$ 中的_闭值_。

我们为开项定义一个语义判断 $Gamma models M : tau$，使得 $Gamma tack M : tau$ 蕴涵 $Gamma models M : tau$，并且
$emptyset models M : tau$ 表示 $M in EE(tau)$。

我们把环境 $Gamma$ 解释为_闭合代换_ $gamma$，_即_从项变量到_闭值_的映射：我们用 $gamma in GG(Gamma)$ 表示
$dom(gamma) = dom(Gamma)$，并且对所有 $x : tau in Gamma$ 有 $gamma(x) in VV(tau)$。然后，我们定义
$
  Gamma models M : tau quad limits(<==>)^"def" quad forall gamma in GG(Gamma), space gamma(M) in EE(tau)
$

#theorem(name: "基本引理")[若 $Gamma tack M : tau$，则 $Gamma models M : tau$。]

#corollary(name: "良类型项的终止性")[
  若 $emptyset tack M : tau$，则 $M in EE(tau)$。\
  也就是说，类型为 $tau$ 的良类型闭项求值为同类型的值。
]

#proof[
  对类型推导进行归纳。

  *常规情形*

  _情形 $Gamma tack tt : B$ 或 $Gamma tack ff : B$_：按定义，$tt, ff in VV(B)$ 且 $VV(B) subset.eq EE(B)$。

  _情形 $Gamma tack x : tau$_：$gamma in GG(Gamma)$，因此 $gamma(x) in VV(tau) subset.eq EE(tau)$。

  _情形 $Gamma tack M_1 space M_2 : tau$_：

  由反演，$Gamma tack M_1 : tau_2 -> tau$ 且 $Gamma tack M_2 : tau_2$。

  设 $gamma in GG(Gamma)$。我们有 $gamma(M_1 space M_2) = (gamma M_1) space (gamma M_2)$。由归纳假设，有
  $Gamma models M_1 : tau_2 -> tau$ 和 $Gamma models M_2 : tau_2$。因此 $gamma M_1 in EE(tau_2 -> tau)$（*1*）且
  $gamma M_2 in EE(tau_2)$（*2*）。由 (1) 和 (2)，存在 $F in VV(tau_2 -> tau)$ 和 $V in VV(tau_2)$，使得 $gamma M_1 ev F$ 且 $gamma M_2 ev V$。传值调用先求函数、再求参数，故 $(gamma M_1) space (gamma M_2) ev F space V$。按函数类型的值关系定义，$F space V in EE(tau)$。由逆归约下的封闭性，$gamma(M_1 space M_2) in EE(tau)$。#footnote[译注　原文在函数尚未求值时先归约了参数，此处按第 2.2.2 节的求值顺序调整。]

  _情形 $Gamma tack sans("if") M sans("then") M_1 sans("else") M_2 : tau$_：对 $GG(Gamma)$ 中的 $gamma$，按 $gamma M$ 的求值进行情形分析。

  *有意思的情形*

  _情形 $Gamma tack lambda x : tau_1. M : tau_1 -> tau$_：

  设 $gamma in GG(Gamma)$。我们必须证明 $gamma(lambda x : tau_1. M) in EE(tau_1 -> tau)$（1）。也就是说，$lambda x : tau_1. gamma M in VV(tau_1 -> tau)$（_不失一般性_地可以假定 $x in.not dom(gamma)$）。设 $V in VV(tau_1)$，只需证明 $(lambda x : tau_1. gamma M) space V in EE(tau)$（2）。我们有 $(lambda x : tau_1. gamma M) space V ev (gamma M)[x |-> V] = gamma' M$，其中 $gamma'$ 是 $gamma[x |-> V] in GG(Gamma, x : tau_1)$（3）。由于 $Gamma, x : tau_1 tack M : tau$，由归纳假设有
  $Gamma, x : tau_1 models M : tau$。因此由 (3)，有 $gamma' M in EE(tau)$。由于 $EE(tau)$ 在逆归约下封闭，这证明了 (2)，从而完成了 (1) 的证明。
]

#[*变体*] 我们同时证明了_终止性_和_类型可靠性_。如果有不动点，终止性就不成立，但类型可靠性仍然成立。这时可以把证明改为采用如下定义：
$
  EE(tau) = {M : tau | forall N, M ev N ==> (N in VV(tau) or exists N', N --> N')}
$

#exercise[用这一语义证明类型可靠性。]

== 简单类型 $lambda$-演算中的观察等价

本讲余下的部分在很大程度上参考了 Harper (2012) 的讲义 _Practical foundations for programming languages_ 以及
Skorstengaard (2019) 的 _Introduction to Logical Relations_。也可以阅读更早的参考论文：
- _Types, Abstraction and Parametric Polymorphism_ Reynolds (1983)。
- _Parametric Polymorphism and Operational Equivalence_ Pitts (2000)。
- _Theorems for free!_ Wadler (1989)。

我们假定传值调用的操作语义（而不是 Harper (2012) 中的传名调用）。

#[*程序等价*] 观察等价回答的问题是：两个程序 $M$ 和 $N$ 何时是等价的？

等价至少应当包括一个程序归约到另一个程序的情形，或者更一般地，两个程序归约到同一个值的情形。但这够吗？遗憾的是不够：如果 $M$ 和 $N$ 是函数——因而本身就是值——怎么办？$lambda x. (x + x)$ 和 $lambda x. 2 * x$ 难道不也是等价的吗？是的，它们是等价的。事实上，如果两个函数应用于_等价的参数_时得到观察上_等价的结果_，它们就是观察等价的。不过，这样够一般吗？怎么才能确定？

我们只能_观察_完整_程序_的行为，_即_某个计算类型（例如布尔类型 #sf[B]，这是我们设定中唯一的计算类型）的闭项。因此我们定义：

#definition[
  _（行为等价）设闭程序 $M$ 和 $N$ 具有相同的基本类型。称它们行为等价，记作 $M tilde.eq N$，当且仅当存在值 $V$ 使得 $M ev V$ 且 $N ev V$。_
]

为了比较其他类型的程序，我们把它们放进任意的_闭合_上下文中。由于我们经常处理成对的良类型程序，我们把
$Gamma tack M : tau and Gamma tack N : tau$ 简写为 $Gamma tack M, N : tau$。

#definition[
  _（观察等价）设 $Gamma tack M, N : tau$。我们说 $M$ 和 $N$ 是观察等价的，并写作
  $Gamma tack M tilde.equiv N : tau$，当且仅当对任意结果为基本类型的闭合上下文，把它们分别放入其中所得的两个程序都行为等价。即，_
  $
    Gamma tack M tilde.equiv N : tau quad eq.delta quad
    forall cal(C) : (Gamma triangle.r tau) ~> (emptyset triangle.r B), space cal(C)[M] tilde.eq cal(C)[N]
  $
]

#definition[
  _（上下文的定型）_
  $
    cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma) quad limits(<==>)^"def" quad
    (forall M, space Gamma tack M : tau ==> Delta tack cal(C)[M] : sigma)
  $
]

还有一个由一组类型规则给出的等价定义；要通过对类型推导归纳来证明某些性质，就需要用到它。

我们把 $emptyset tack M tilde.equiv N : tau$ 简写为 $M tilde.equiv_tau N$。

#lemma[
  观察等价是最粗的一致同余，其中：
  - 若 $emptyset tack M equiv N : B$ 蕴涵 $M tilde.eq N$，则关系 $equiv$ 是一致的。
  - 若关系 $equiv$ 是等价关系且在上下文下封闭，#text(style: "normal")[即]
    $
      Gamma tack M equiv N : tau and cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma) quad ==> quad
      Delta tack cal(C)[M] equiv cal(C)[N] : sigma
    $
    则它是一个同余。
]

#proof[
  _一致性_：按定义，使用空上下文。

  _同余性_：由上下文的组合性。

  _最粗性_：设 $equiv$ 是一个一致的同余。设 $Gamma tack M equiv N : tau$ 成立（1）。要证 $Gamma tack M tilde.equiv N : tau$。\
  设 $cal(C) : (Gamma triangle.r tau) ~> (emptyset triangle.r B)$（2）。我们必须证明 $cal(C)[M] tilde.eq cal(C)[N]$。\
  由 (1)、(2) 及同余性可得 $emptyset tack cal(C)[M] equiv cal(C)[N] : B$，再由一致性即得所求。#footnote[译注　此处使用闭合上下文，故结论的环境为空。原文写作 $Gamma$。另外，原文把编号 (1) 标在待证结论 $Gamma tack M tilde.equiv N : tau$ 上，译文按下文用法将其标在假设 $Gamma tack M equiv N : tau$ 上。]
]

#[*观察等价的问题*] 观察等价太难检验：它要对所有上下文进行量化（作为测试来说太多了），而许多上下文做的是相同的实验。

解决办法是利用类型来减少实验的数目：在基本类型上定义并检验等价，再把这一定义机械地推广到其他类型。

逻辑关系提供了进行这类证明所需的工具。

#let r(x) = text(fill: red, x)
#let gr(x) = text(fill: luma(140), x)
#let Val = math.sans("Val")
#let Exp = math.sans("Exp")

== 简单类型 $lambda$-演算中的逻辑关系

=== 闭项的逻辑等价

一元逻辑关系把类型解释为该类型闭值上的谓词（_即_集合）。二元逻辑关系把类型解释为该类型闭值上的二元关系，_即_该类型中相关值序对的集合。

也就是说，$VV(tau)$ 是 $Val(tau) times Val(tau)$ 的子集，而 $VV(tau)$ 在逆归约下的闭包 $EE(tau)$ 是
$Exp(tau) times Exp(tau)$ 的子集（译注　原文误作“$italic("Expressions") tau times Exp(tau)$”）。

#definition[
  _（闭项的逻辑等价）我们递归地定义类型 $tau$ 的值之间以及类型 $tau$ 的表达式之间的两个关系 $VV(tau)$ 和 $EE(tau)$：_
  $
    #r($VV(B)$) & eq.delta {(tt, tt), (ff, ff)} \
    #r($VV(tau -> sigma)$) & eq.delta {(V_1, V_2) | #gr($V_1, V_2 : tau -> sigma and$) \
    & #h(3em) forall (W_1, W_2) in VV(tau), space (V_1 space W_1, V_2 space W_2) in #r($EE(sigma)$)} \
    #r($EE(tau)$) & eq.delta {(M_1, M_2) | #gr($M_1, M_2 : tau and$) \
    & #h(3em) exists (V_1, V_2) in #r($VV(tau)$), space M_1 ev V_1 and M_2 ev V_2}
  $
]

注意 $VV(dot)$ 与 $EE(dot)$ 之间的#r[（高亮显示的）]相互递归。下面我们省略灰色的类型约束#footnote[译注　原文在本章若干值的类型条件中把冒号写作 $tack$，译文统一采用 $V : tau$。]，_即_把它们当作集合
$VV(dot)$ 和 $EE(dot)$ 的全局条件。我们还把 $(M_1, M_2) in EE(tau)$ 写作 $M_1 tilde_tau M_2$，把 $(V_1, V_2) in VV(tau)$
写作 $V_1 approx_tau V_2$。

#[*不终止*] 在可能不终止的语言中，我们把 $EE(tau)$ 的定义改为
$
  #r($EE(tau)$) eq.delta {(M_1, M_2) mid(|) & #gr($M_1, M_2 : tau and$) \
  & (forall V_1, space M_1 ev V_1 ==> exists V_2, space M_2 ev V_2 and (V_1, V_2) in VV(tau)) \
  and & (forall V_2, space M_2 ev V_2 ==> exists V_1, space M_1 ev V_1 and (V_1, V_2) in VV(tau))}
$

#[*注记*] 在 $VV(tau -> sigma)$ 中，所有值都是函数（译注　原文误作 $VV(sigma -> sigma)$）。因此，我们本可以_等价地_定义：
$
  #r($VV(tau -> sigma)$) eq.delta \{((lambda x : tau. M_1), (lambda x : tau. M_2)) mid(|) & #gr($(lambda x : tau. M_1), (lambda x : tau. M_2) : tau -> sigma and$) \
  & forall (W_1, W_2) in VV(tau), \
  & quad ((lambda x : tau. M_1) space W_1, (lambda x : tau. M_2) space W_2) in EE(sigma)\}
$
这一表述更显式，但不够简洁。

==== 闭项逻辑等价的性质

#[*归约下的封闭性*] 由定义以及归约的确定性可得：设 $M_1 ev N_1$ 且 $M_2 ev N_2$，并且 $(M_1, M_2) in EE(tau)$，_即_存在
$(V_1, V_2) in VV(tau)$（*1*）使得 $M_i ev V_i$。由于归约是确定性的，必有 $M_i ev N_i ev V_i$。这与 (1) 一起蕴涵
$(N_1, N_2) in EE(tau)$（译注　原文误作 $(N_1, M_2)$）。

#[*逆归约下的封闭性*] 由 $EE(tau)$ 的构造直接可得。

#[*推论*]
- 若 $(M_1, M_2) in EE(tau -> sigma)$ 且 $(N_1, N_2) in EE(tau)$，则 $(M_1 space N_1, M_2 space N_2) in EE(sigma)$。
- 要证明 $(M_1, M_2) in EE(tau -> sigma)$，只需对所有 $(V_1, V_2) in VV(tau)$ 证明
  $(M_1 space V_1, M_2 space V_2) in EE(sigma)$。

#[*一致性*] $(tilde_B) subset.eq (tilde.eq)$。\
由 $EE(B)$ 的定义和 $VV(B) subset.eq (tilde.eq)$ 直接可得。

#lemma(name: "对称性与传递性")[
  逻辑等价是对称的和传递的（在任何给定类型上）。
]

注意_自反性远非显然_！它正是逻辑关系的基本引理。

#proof[
  我们对类型的结构作归纳，同时证明 $tilde_tau$ 和 $approx_tau$ 的对称性与传递性。对于 $tilde_tau$，由 $approx_tau$ 的传递性和对称性，证明是直接的。对于 $approx_tau$，证明如下：

  _情形 $tau$ 为 $B$_：结果由行为等价的对称性和传递性直接可得。

  _函数类型 $tau -> sigma$ 的情形_：

  由归纳假设，对称性和传递性在类型 $tau$ 和 $sigma$ 上成立。

  对于对称性，设 $V_1 approx_(tau -> sigma) V_2$（*1*），我们必须证明 $V_2 approx_(tau -> sigma) V_1$。设
  $W_1 approx_tau W_2$。我们必须证明 $V_2 space W_1 tilde_sigma V_1 space W_2$（*2*）。由类型 $tau$ 上的对称性，有
  $W_2 approx_tau W_1$。由 (1)，有 $V_1 space W_2 tilde_sigma V_2 space W_1$，而 (2) 由类型 $sigma$ 上 $tilde$ 的对称性得出。

  对于传递性，设 $V_1 approx_(tau -> sigma) V_2$（*3*）且 $V_2 approx_(tau -> sigma) V_3$（*4*）。为证明
  $V_1 approx_(tau -> sigma) V_3$，我们设 $W_1 approx_tau W_3$，并证明 $V_1 space W_1 tilde_sigma V_3 space W_3$（*5*）。由 (3)，有 $V_1 space W_1 tilde_sigma V_2 space W_3$（*6*）。由 $approx_tau$ 的对称性和传递性，得到 $W_3 approx_tau W_3$（*7*）。由 (4)，有 $V_2 space W_3 tilde_sigma V_3 space W_3$（*8*）。于是 (5) 由对 (6) 和 (8) 应用 $tilde_sigma$ 的传递性得出。

  _注意：(7) 并没有使用尚未证明的自反性：它来自 $W_3$ 已知与 $W_1$ 相关这一事实。_

  （译注　原文本证明中有若干笔误——$V_2 space M_1$ 应为 $V_2 space W_1$，由 (1) 所得应为 $V_1 space W_2 tilde_sigma V_2 space W_1$，假设 $W_1 tilde_tau W_3$ 应为 $W_1 approx_tau W_3$，$tilde_(tau_2)$ 应为 $tilde_sigma$，最后的“(2)”应为“(5)”——译文已改正。）
]

=== 开项的逻辑等价 <gloss-bisubstitution>

当 $Gamma tack M_1, M_2 : tau$ 时，我们希望定义一个判断 $Gamma tack M_1 tilde M_2 : tau$，表示开项 $M_1$ 和 $M_2$ 在类型
$tau$ 上等价。

解决办法是用相关值的序对来解释 $dom(Gamma)$ 中的程序变量，并把类型上下文 $Gamma$ 解释为一组 bisubstitutions。每个 $gamma$ 把类型指派 $x : tau$ 中的变量映射为类型 $tau$ 上的一对相关值：
$
  #r($GG(emptyset)$) & eq.delta {emptyset} \
  #r($GG(Gamma, x : tau)$) & eq.delta {gamma, x |-> (V_1, V_2) | gamma in GG(Gamma) and (V_1, V_2) in VV(tau)}
$
给定一个 bisubstitution $gamma$，我们用 $gamma_i$ 表示这样的代换：每当 $gamma$ 把 $x$ 映射到 $(V_1, V_2)$ 时，它把 $x$ 映射到 $V_i$。

#definition[
  _（开项的逻辑等价）_
  $
    Gamma tack M_1 tilde M_2 : tau quad limits(<==>)^"def" quad cases(
      Gamma tack M_1\, M_2 : tau,
      forall gamma in GG(Gamma)\, space (gamma_1 M_1, gamma_2 M_2) in EE(tau))
  $
  _我们也把 $emptyset tack M_1 tilde M_2 : tau$ 写作 $tack M_1 tilde M_2 : tau$ 或 $M_1 tilde_tau M_2$。_
]

#lemma[开项逻辑等价是对称的和传递的。]

#proof[
  由定义以及闭项逻辑等价的对称性和传递性，证明是直接的。
]

#theorem(name: "自反性")[若 $Gamma tack M : tau$，则 $Gamma tack M tilde M : tau$。]

这也称为逻辑关系的基本引理。证明是对类型推导进行归纳，并用到相容性引理。

==== 相容性引理

#rules(
  rule(name: "C-True", $Gamma tack tt tilde tt : sans("bool")$),
  rule(name: "C-False", $Gamma tack ff tilde ff : sans("bool")$),
  rule(name: "C-If", $Gamma tack M_1 tilde M_2 : B$, $Gamma tack N_1 tilde N_2 : tau$,
    $Gamma tack N'_1 tilde N'_2 : tau$,
    $Gamma tack sans("if") M_1 sans("then") N_1 sans("else") N'_1 tilde sans("if") M_2 sans("then") N_2 sans("else") N'_2 : tau$),
)
#rules(
  rule(name: "C-Var", $x : tau in Gamma$, $Gamma tack x tilde x : tau$),
  rule(name: "C-Abs", $Gamma, x : tau tack M_1 tilde M_2 : sigma$,
    $Gamma tack lambda x : tau. M_1 tilde lambda x : tau. M_2 : tau -> sigma$),
  rule(name: "C-App", $Gamma tack M_1 tilde M_2 : tau -> sigma$, $Gamma tack N_1 tilde N_2 : tau$,
    $Gamma tack M_1 space N_1 tilde M_2 space N_2 : sigma$),
)

#proof[
  每条规则都可以分别证明。

  _规则 #rule-name("C-Abs")_：设 $Gamma, x : tau tack M_1 tilde M_2 : sigma$（*1*）。我们证明
  $Gamma tack lambda x : tau. M_1 tilde lambda x : tau. M_2 : tau -> sigma$。设 $gamma$ 属于 $GG(Gamma)$。我们证明
  $(gamma_1 (lambda x : tau. M_1), gamma_2 (lambda x : tau. M_2)) in VV(tau -> sigma)$。设 $(V_1, V_2)$ 属于 $VV(tau)$。只需证明
  $(gamma_1 (lambda x : tau. M_1) space V_1, gamma_2 (lambda x : tau. M_2) space V_2) in EE(sigma)$（*2*）。

  令 $gamma'$ 为 $gamma, x |-> (V_1, V_2)$。我们有 $gamma'$ 属于 $GG(Gamma, x : tau)$。因此，由 (1)，有
  $(gamma'_1 M_1, gamma'_2 M_2)$ 属于 $EE(sigma)$，这证明了 (2)，因为 $EE(sigma)$ 在逆归约下封闭，而且
  $gamma_i (lambda x : tau. M_i) space V_i = (lambda x : tau. gamma_i (M_i)) space V_i ev (gamma_i M_i)[x |-> V_i] = gamma'_i M_i$。#footnote[译注　原文作 $gamma_i (lambda x : tau. M_i) space V_i = lambda x : tau. gamma_i (M_i) space V_i ev gamma_i M_i [x |-> V_i] = gamma'_i M_i$，未加括号；译文补上括号，以标明应用与代换的作用范围。]

  _规则 #rule-name("C-App")_：由前提、闭项逻辑等价关于应用的推论以及代换对应用可分配这一事实。#footnote[译注　原文此处标题误作“规则 #rule-name("C-App") 和 #rule-name("C-If")”（#rule-name("C-If") 在下一段单独证明），并将前提误称为“归纳假设”。]

  我们必须证明 $Gamma tack M_1 space N_1 tilde M_2 space N_2 : sigma$（*3*）（译注　原文误作 $M_2 space M_2$）。设 $gamma$ 属于 $GG(Gamma)$。由前提
  $Gamma tack M_1 tilde M_2 : tau -> sigma$ 和 $Gamma tack N_1 tilde N_2 : tau$，有 $(gamma_1 M_1, gamma_2 M_2)$ 属于
  $EE(tau -> sigma)$，$(gamma_1 N_1, gamma_2 N_2)$ 属于 $EE(tau)$。因此
  $(gamma_1 M_1 space gamma_1 N_1, gamma_2 M_2 space gamma_2 N_2)$，_即_
  $(gamma_1 (M_1 space N_1), gamma_2 (M_2 space N_2))$ 属于 $EE(sigma)$，这证明了 (3)。

  _规则 #rule-name("C-If")_：与应用的情形相似。\
  我们证明
  $Gamma tack sans("if") M_1 sans("then") N_1 sans("else") N'_1 tilde sans("if") M_2 sans("then") N_2 sans("else") N'_2 : tau$。设 $gamma$ 属于 $GG(Gamma)$（译注　原文误作 $GG(gamma)$）。我们证明
  $(gamma_1 (sans("if") M_1 sans("then") N_1 sans("else") N'_1), gamma_2 (sans("if") M_2 sans("then") N_2 sans("else") N'_2))$
  属于 $EE(tau)$（*1*）。

  由前提 $Gamma tack M_1 tilde M_2 : B$，有 $(gamma_1 M_1, gamma_2 M_2) in EE(B)$。因此 $gamma_1 M_1 ev V$ 且 $gamma_2 M_2 ev V$，其中 $V$ 是 $tt$ 或 $ff$。#footnote[译注　原文漏写闭合代换 $gamma_1$ 与 $gamma_2$。]

  _情形 $V$ 为 $tt$_：此时
  $(sans("if") gamma_i M_i sans("then") gamma_i N_i sans("else") gamma_i N'_i) ev gamma_i N_i$，_即_
  $gamma_i (sans("if") M_i sans("then") N_i sans("else") N'_i) ev gamma_i N_i$。由前提 $Gamma tack N_1 tilde N_2 : tau$，有
  $(gamma_1 N_1, gamma_2 N_2)$ 属于 $EE(tau)$，而 (1) 由逆归约下的封闭性得出。

  _情形 $V$ 为 $ff$_：类似。

  _规则 #rule-name("C-True")、#rule-name("C-False") 和 #rule-name("C-Var")_：是直接的。
]

#proof(name: "自反性")[
  对 $Gamma tack M : tau$ 的证明进行归纳。所有情形都很容易。我们必须证明 $Gamma tack M tilde M : tau$：

  _情形 $M$ 为 $tt$ 或 $ff$_：由规则 #rule-name("C-True") 或规则 #rule-name("C-False") 直接可得。

  _情形 $M$ 为 $x$_：由规则 #rule-name("C-Var") 直接可得。

  _情形 $M$ 为条件式_：对条件和两个分支使用归纳假设，再应用规则 #rule-name("C-If")。#footnote[译注　原文未列出此情形。]

  _情形 $M$ 为 $M' space N$_：由类型规则 #rule-name("App") 的反演、归纳假设以及规则 #rule-name("C-App")。

  _情形 $M$ 为 $lambda x : tau. N$_：由类型规则 #rule-name("Abs") 的反演、归纳假设以及规则 #rule-name("C-Abs")。
]

==== 逻辑关系的性质

#corollary[_（等价性）_开项逻辑关系是一个等价关系。]

#lemma[
  逻辑等价是一个同余。\
  若 $Gamma tack M tilde M' : tau$ 且 $cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma)$，则
  $Delta tack cal(C)[M] tilde cal(C)[M'] : sigma$。
]

#proof[
  对 $cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma)$ 的证明进行归纳。

  证明与自反性的证明相似——但需要上下文类型推导的语法定义（这里从略），才能对上下文的类型推导进行归纳。
]

#theorem(name: "逻辑等价的可靠性")[
  逻辑等价蕴涵观察等价。若 $Gamma tack M tilde M' : tau$，则 $Gamma tack M tilde.equiv M' : tau$。
]

#proof[
  逻辑等价是一致的同余，因此包含于观察等价——最粗的一致同余——之中。
]

#theorem(name: "逻辑等价的完备性")[
  闭项的观察等价蕴涵逻辑等价。即 $(tilde.equiv_tau) subset.eq (tilde_tau)$。
]

#proof[
  对 $tau$ 进行归纳证明。

  _情形 #sf[B]_：在空上下文中，由一致性，$tilde.equiv_B$ 是行为等价 $tilde.eq$ 的子关系，而布尔闭项的行为等价与 $tilde_B$ 一致。

  _情形 $tau -> sigma$_：由观察等价的同余性。

  由假设，有 $M_1 tilde.equiv_(tau -> sigma) M_2$（*1*）。为证明 $M_1 tilde_(tau -> sigma) M_2$，我们设
  $V_1 approx_tau V_2$（*2*），然后只需证明 $M_1 space V_1 tilde_sigma M_2 space V_2$（*3*）。

  对 (2) 应用可靠性，得到 $V_1 tilde.equiv_tau V_2$（*4*）。结合 (1) 与 (4)，由同余性可得
  $M_1 space V_1 tilde.equiv_sigma M_2 space V_2$，由类型 $sigma$ 上的归纳假设，这蕴涵 (3)。
]

#exercise[
  （应用）令 $italic("not")$ 为 $lambda x : B. sans("if") x sans("then") ff sans("else") tt$，令 $M$ 和 $M'$ 为表达式
  $lambda x : B. lambda y : tau. lambda z : tau. sans("if") italic("not") x sans("then") y sans("else") z$
  和 $lambda x : B. lambda y : tau. lambda z : tau. sans("if") x sans("then") z sans("else") y$。证明
  $M tilde.equiv_(B -> tau -> tau -> tau) M'$。
]

#[
  #set text(style: "italic")
  #underline[解答]：只需证明当 $V_0 approx_B V'_0$（*1*）、$V_1 approx_tau V'_1$（*2*）且 $V_2 approx_tau V'_2$（*3*）时，$M space V_0 space V_1 space V_2 tilde_tau M' space V'_0 space V'_1 space V'_2$。由逆归约，只需证明：$sans("if") italic("not") V_0 sans("then") V_1 sans("else") V_2 tilde_tau sans("if") V'_0 sans("then") V'_2 sans("else") V'_1$（*4*）。由 (1)，只有两种情形：

  情形 $V_0 = V'_0 = tt$：此时 $italic("not") V_0 ev ff$，因此 (4) 的左式归约到 $V_2$，右式归约到 $V'_2$。于是 (4) 由 (3) 和逆归约下的封闭性得出。#footnote[译注　原文将两个条件式写作函数 $M$、$M'$，并漏写右侧结果的撇号。]

  情形 $V_0 = V'_0 = ff$：对称。
]

== System #sf[F] 中的逻辑关系

现在我们把观察等价和逻辑等价扩展到 System #sf[F]。
$ tau ::= dots | alpha | forall alpha. tau #h(5em) M ::= dots | Lambda alpha. M | M space tau $
我们把类型上下文写成 $Delta; Gamma$，其中 $Delta$ 绑定类型变量，$Gamma$ 绑定程序变量。上下文的定型变为
$cal(C) : (Delta; Gamma triangle.r tau) ~> (Delta'; Gamma' triangle.r tau')$。

#definition[
  _（观察等价）我们把 $Delta; Gamma tack M tilde.equiv N : tau$ 定义为_
  $
    forall cal(C) : (Delta; Gamma triangle.r tau) ~> (emptyset; emptyset triangle.r B), space cal(C)[M] tilde.eq cal(C)[N]
  $
  _我们把 $emptyset; emptyset tack M tilde.equiv N : tau$ 写作 $M tilde.equiv_tau N$（特别是当 $tau$、$M$ 和 $N$ 都是闭的时候）。_
]

=== 闭项的逻辑等价 <gloss-identity-extension>

对于闭项（没有自由程序变量），我们现在需要给出多态类型 $forall alpha. tau$ 的语义。遗憾的是，它不能用实例
$tau[alpha |-> sigma]$ 的语义来定义，因为语义是按类型归纳定义的。

变通的办法是在适当的环境中定义带开类型的项的语义，该环境把类型变量解释为闭类型上的关系（相关值序对的集合）。

这个关系也用来给出类型变量的语义。关键在于用异质关系解释类型变量，即关系两侧的值可以具有不同的类型。

我们用 $rho$ 表示闭类型。令 $cal(R)(rho_1, rho_2)$ 为闭类型 $rho_1$ 和 $rho_2$ 的值上的关系的集合，即
$cal(P)(Val(rho_1) times Val(rho_2))$。也可以进一步要求这些关系都是_可容许的_。可容许关系组成的子集记为
$cal(R)^♯ (rho_1, rho_2)$。在我们的设定中，可容许意味着在观察等价下封闭，即
$
  R in cal(R)^♯ (rho_1, rho_2) quad limits(<==>)^"def" quad
  forall (V_1, V_2) in R, space forall #r($W_1, W_2$), space #r($W_1$) tilde.equiv_(rho_1) V_1 and #r($W_2$) tilde.equiv_(rho_2) V_2 ==> #r($(W_1, W_2)$) in R
$
逻辑关系相对于观察等价的完备性需要可容许性，而逻辑关系的可靠性则不需要。如果只需要可靠性，有时选择不可容许的关系更方便。

#example[
  _$R_1 eq.delta {(tt, 0), (ff, 1)}$ 和 $R_2 eq.delta {(tt, 0)} union {(ff, n) | n in ZZ^*}$ 都是
  $cal(R)(B, sans("int"))$ 中的可容许关系。相比之下，$R_3 eq.delta {(tt, lambda x : tau. 0), (ff, lambda x : tau. 1)}$ 属于
  $cal(R)(B, tau -> sans("int"))$，但它不是可容许的。事实上，取 $M_0 eq.delta lambda x : tau. (lambda z : sans("int"). z) space 0$，我们有 $M_0 tilde.equiv_(tau -> sans("int")) lambda x : tau. 0$，但 $(tt, M_0)$ 不属于 $R_3$。_
]

#[*类型环境的解释*] 我们用形如 $(rho_1, rho_2, R)$ 的三元组来解释类型变量 $alpha$，其中 $R in cal(R)(rho_1, rho_2)$。我们用
$eta$ 表示从类型变量到这类三元组的映射。给定一个类型变量列表 $Delta$，我们把 $Delta$ 的解释的集合 $DD(Delta)$ 定义为：
$
  #r($DD(emptyset)$) & eq.delta {emptyset} \
  #r($DD(Delta, alpha)$) & eq.delta {eta, alpha |-> (rho_1, rho_2, R) | eta in DD(Delta) and R in cal(R)(rho_1, rho_2)}
$

#let nat = math.sans("nat")
#definition(name: "闭项的逻辑等价")[
  $
    #r($VV(alpha)_eta$) & eq.delta eta_R (alpha) \
    #r($VV(forall alpha. tau)_eta$) & eq.delta {(V_1, V_2) | #gr($V_1 : eta_1 (forall alpha. tau) and V_2 : eta_2 (forall alpha. tau) and$) \
    & #h(3em) forall rho_1, rho_2, R in cal(R)(rho_1, rho_2), (V_1 space rho_1, V_2 space rho_2) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))} \
    #r($VV(B)_eta$) & eq.delta {(tt, tt), (ff, ff)} \
    #r($VV(tau -> sigma)_eta$) & eq.delta {(V_1, V_2) | #gr($V_1 : eta_1 (tau -> sigma) and V_2 : eta_2 (tau -> sigma) and$) \
    & #h(3em) forall (W_1, W_2) in VV(tau)_eta, space (V_1 space W_1, V_2 space W_2) in EE(sigma)_eta} \
    \
    #r($EE(tau)_eta$) & eq.delta {(M_1, M_2) | #gr($M_1 : eta_1 tau and M_2 : eta_2 tau and$) \
    & #h(3em) exists (V_1, V_2) in VV(tau)_eta, M_1 ev V_1 and M_2 ev V_2} \
    \
    #r($GG(emptyset)_eta$) & eq.delta {emptyset} \
    #r($GG(Gamma, x : tau)_eta$) & eq.delta {gamma, x |-> (V_1, V_2) | gamma in GG(Gamma)_eta and (V_1, V_2) in VV(tau)_eta}
  $
]

注意实际上只有两个新情形 $VV(alpha)_eta$ 和 $VV(forall alpha. tau)_eta$；其他情形只是在前面的定义中加上环境 $eta$（这里用高亮排版来强调这一细微差别）。

再次注意，解释 $forall alpha. tau$ 时，所选的两个类型 $rho_1$ 和 $rho_2$ 可以不同。解释 $alpha$ 的是 $cal(R)(rho_1, rho_2)$ 中的关系，它的元素是这两个类型的值所组成的序对。

#definition[
  _（开项的逻辑等价）我们说 $Delta; Gamma tack M tilde M' : tau$，当且仅当_#footnote[译注　原文第二个条件中的项写作 $M_1$、$M_2$，与判断中的 $M$、$M'$ 不一致，此处已统一。]
  $
    and cases(
      Delta\; Gamma tack M\, M' : tau,
      forall eta in DD(Delta)\, space forall gamma in GG(Gamma)_eta\, space (eta_1 (gamma_1 M), eta_2 (gamma_2 M')) in EE(tau)_eta)
  $
]

我们也把 $tack M_1 tilde M_2 : tau$（_即_ $emptyset; emptyset tack M_1 tilde M_2 : tau$）写作 $M_1 tilde_tau M_2$。此时 $tau$
是一个闭类型，$M_1$ 和 $M_2$ 是类型为 $tau$ 的闭项；因此，这与前面的定义一致，即 $(M_1, M_2)$ 属于 $EE(tau)_emptyset$，后者仍可简写为 $EE(tau)$。

#lemma(name: "组合性")[\
  设 $Delta tack sigma$、$Delta, alpha tack tau$ 且 $eta in DD(Delta)$。则
  $VV(tau[alpha |-> sigma])_eta = VV(tau)_(eta, alpha |-> (eta_1 sigma, eta_2 sigma, VV(sigma)_eta))$。
]

#proof[
  记 $theta = [alpha |-> sigma]$、$R = VV(sigma)_eta$、$eta^alpha = eta, alpha |-> (eta_1 sigma, eta_2 sigma, R)$。我们通过对 $tau$
  归纳证明 $VV(tau theta)_eta = VV(tau)_(eta^alpha)$。

  _情形 $tau$ 为 $alpha$_：右侧 $VV(alpha)_(eta^alpha)$ 按定义是 $eta_R^alpha (alpha) = R = VV(sigma)_eta$，正好等于左侧。若 $tau$ 是其他类型变量，则代换与环境扩展均不改变其解释。#footnote[译注　“若 $tau$ 是其他类型变量……”一句为译者补充，原文只讨论了 $tau$ 为 $alpha$ 的情形。]

  _情形 $tau$ 为 $tau_1 -> tau_2$_：由于 $(tau_1 -> tau_2) theta$ 是 $tau_1 theta -> tau_2 theta$，左侧是
  $VV(tau_1 theta -> tau_2 theta)_eta$，_即_按定义：
  $ {(V_1, V_2) | forall (W_1, W_2) in VV(tau_1 theta)_eta, (V_1 space W_1, V_2 space W_2) in EE(tau_2 theta)_eta} $
  由归纳假设，我们可以把 $VV(tau_1 theta)_eta$ 替换为 $VV(tau_1)_(eta^alpha)$，把 $EE(tau_2 theta)_eta$ 替换为
  $EE(tau_2)_(eta^alpha)$，这恰好给出右侧 $VV(tau_1 -> tau_2)_(eta^alpha)$ 的定义。

  _情形 $tau$ 为 $B$_：两边都等于 $VV(B)$。

  _情形 $tau$ 为 $forall beta. tau_0$_：经约束变量换名，可设 $beta != alpha$ 且 $beta$ 不在 $sigma$ 中自由出现。#footnote[译注　原文只写“Assume $alpha != beta$”；“经约束变量换名”和“$beta$ 不在 $sigma$ 中自由出现”为译者补充，以保证代换不捕获变量。]由于 $theta(forall beta. tau_0)$ 此时是
  $forall beta. theta tau_0$，左侧是 $VV(forall beta. tau_0 theta)_eta$，按定义它是：
  $
    {(V_1, V_2) | forall rho_1, rho_2, forall S in cal(R)(rho_1, rho_2), (V_1 space rho_1, V_2 space rho_2) in EE(tau_0 theta)_(eta, beta |-> (rho_1, rho_2, S))}
  $
  由于 $R$ 和 $S$ 是闭类型之间的关系，扩展 $alpha |-> (eta_1 sigma, eta_2 sigma, R)$ 与 $beta |-> (rho_1, rho_2, S)$ 可交换。因此，由归纳假设，我们可以把 $EE(tau_0 theta)_(eta, beta |-> (rho_1, rho_2, S))$ 替换为 $EE(tau_0)_(eta^alpha, beta |-> (rho_1, rho_2, S))$，这就给出了右侧的定义。

  （译注　原文本情形中多处把 $beta$ 写作 $alpha$，并把扩展写作 $alpha |-> (tau_1, tau_2, R)$、$EE(sigma theta, beta)_eta$；此外，原文还把 $R$ 写作 $R(alpha)$。译文已按引理统一这些记号，并为函数类型和全称类型的组成部分另取了变量名。）
]

#theorem(name: "自反性，也称基本引理")[\
  若 $Delta; Gamma tack M : tau$，则 $Delta; Gamma tack M tilde M : tau$。
]

基本引理不需要可容许性。

#proof[
  对 $Delta; Gamma tack M : tau$ 的类型推导进行归纳，使用相容性引理。
]

#lemma(name: "相容性引理")[
  先将前面的相容性引理推广到带类型变量的上下文 $Delta; Gamma$。#footnote[译注　原文作“We redefined previous the lemmas to work in a typing context of the form $Delta, Gamma$”，语句不通且分隔符与本章记号不一致，此处按 $Delta; Gamma$ 意译。]此外，我们有：
  #rules(
    rule(name: "C-Tabs", $Delta, alpha; Gamma tack M_1 tilde M_2 : tau$,
      $Delta; Gamma tack Lambda alpha. M_1 tilde Lambda alpha. M_2 : forall alpha. tau$),
    rule(name: "C-Tapp", $Delta; Gamma tack M_1 tilde M_2 : forall alpha. tau$, $Delta tack sigma$,
      $Delta; Gamma tack M_1 space sigma tilde M_2 space sigma : tau[alpha |-> sigma]$),
  )
]

#proof[
  我们分别证明每条规则。在每种情形中，类型条件都可以照搬相应的类型规则直接得出。

  _规则 #rule-name("C-Tabs")_：设 $Delta, alpha; Gamma tack M_1 tilde M_2 : tau$（*1*）。我们证明
  $Delta; Gamma tack Lambda alpha. M_1 tilde Lambda alpha. M_2 : forall alpha. tau$（译注　原文误作 $Lambda alpha. N tilde Lambda alpha. N$）。

  设 $eta in DD(Delta)$ 且 $gamma in GG(Gamma)_eta$。我们证明
  $(eta_1 (gamma_1 (Lambda alpha. M_1)), eta_2 (gamma_2 (Lambda alpha. M_2))) in EE(forall alpha. tau)_eta$，_即_对任意两个 ground types
  $rho_1$ 和 $rho_2$ 以及 $R in cal(R)(rho_1, rho_2)$，$((eta_1 (gamma_1 (Lambda alpha. M_1))) space rho_1, (eta_2 (gamma_2 (Lambda alpha. M_2))) space rho_2) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))$
  （*2*）。

  经约束类型变量换名，可设 $alpha$ 对 $eta$ 和 $Gamma$ 都是新鲜的。于是 $(eta_i (gamma_i (Lambda alpha. M_i))) space rho_i$ 等于
  $eta_i ((Lambda alpha. gamma_i M_i) space rho_i)$，它归约到 $eta_i (gamma_i (M_i [alpha |-> rho_i]))$，_即_
  $eta'_i (gamma_i (M_i))$，其中 $eta'$ 是 $eta, alpha |-> (rho_1, rho_2, R)$。

  由于 $eta' in DD(Delta, alpha)$（译注　原文此处把类型扩展写在代换 $gamma$ 上，并误作 $eta_1$、$gamma'_i in DD(Delta, alpha)$；这里扩展的是类型环境 $eta$，新鲜性也针对类型变量），对 (1) 应用归纳假设，我们有
  $(eta'_1 (gamma_1 (M_1)), eta'_2 (gamma_2 (M_2))) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))$，由此通过逆归约下的封闭性得出 (2)。

  _规则 #rule-name("C-Tapp")_：设 $Delta; Gamma tack M_1 tilde M_2 : forall alpha. tau$（*1*）且 $Delta tack sigma$。我们证明
  $Delta; Gamma tack M_1 space sigma tilde M_2 space sigma : tau[alpha |-> sigma]$。设 $eta in DD(Delta)$ 且
  $gamma in GG(Gamma)_eta$。我们只需证明 $(eta_1 gamma_1 (M_1 space sigma), eta_2 gamma_2 (M_2 space sigma))$ 属于
  $EE(tau[alpha |-> sigma])_eta$（*2*）。由 (1)，有 $(eta_1 gamma_1 M_1, eta_2 gamma_2 M_2)$ 属于 $EE(forall alpha. tau)_eta$。按定义，这蕴涵 $((eta_1 gamma_1 M_1) space (eta_1 sigma), (eta_2 gamma_2 M_2) space (eta_2 sigma))$，_即_
  $(eta_1 gamma_1 (M_1 space sigma), eta_2 gamma_2 (M_2 space sigma))$ 属于 $EE(tau)_(eta')$，其中 $eta'$ 是
  $eta, alpha |-> (eta_1 sigma, eta_2 sigma, VV(sigma)_eta)$，这_由组合性_恰好证明了 (2)。（注意，由推论 40，如果我们在可容许性假设下工作，这个关系是可容许的。）

  _其他规则_：其证明与闭类型情形中的相应规则非常相似。
]

#theorem(name: "逻辑等价的可靠性")[
  逻辑等价蕴涵观察等价。即，若 $Delta; Gamma tack M_1 tilde M_2 : tau$，则
  $Delta; Gamma tack M_1 tilde.equiv M_2 : tau$。
]

#lemma(name: "观察等价替换")[
  在可容许性条件下，若 $(M_1, M_2) in EE(tau)_eta^♯$ 且 $M_1 tilde.equiv_(eta_1 tau) N_1$ 且
  $M_2 tilde.equiv_(eta_2 tau) N_2$，则 $(N_1, N_2) in EE(tau)_eta^♯$。
]

#proof[
  由对称性，只需在 $N_2$ 就是 $M_2$ 时证明它：$N_1$ 就是 $M_1$ 的情形是对称的，而一般情形可以通过两次应用该引理归结为这两种情形。

  我们设 $(M_1, M_2) in EE(tau)_eta^♯$（*1*）且 $M_1 tilde.equiv_(eta_1 tau) N_1$（*2*）。我们通过对 $tau$ 归纳证明
  $(N_1, M_2) in EE(tau)_eta^♯$（*3*）。

  _情形 $tau$ 为 $forall alpha. sigma$_：设 $R in cal(R)^♯ (rho_1, rho_2)$。令 $eta^alpha$ 为 $eta, alpha |-> (rho_1, rho_2, R)$。只需证明 $(N_1 space rho_1, M_2 space rho_2)$ 属于 $EE(sigma)_(eta^alpha)^♯$（*4*）。由 (1)，有 $(M_1 space rho_1, M_2 space rho_2)$
  属于 $EE(sigma)_(eta^alpha)^♯$。对 (2) 应用同余性，有 $N_1 space rho_1 tilde.equiv_(eta_1^alpha sigma) M_1 space rho_1$。于是 (4) 由类型 $sigma$ 上的归纳假设得出。

  _情形 $tau$ 为 $alpha$_：我们知道 $(M_1, M_2)$ 归约到 $VV(alpha)_eta^♯$ 中的一对 $(V_1, V_2)$，_即_ $eta_R (alpha)$，按假设它是可容许的，_即_在（值之间的）观察等价下封闭。因此，我们只需证明 $V tilde.equiv_(eta_1 alpha) V_1$，其中 $V$ 满足 $N_1 ev V$。这由
  $N_1 tilde.equiv_(eta_1 alpha) M_1$ 得出，因为闭项的观察等价在归约下封闭。

  _情形 $tau$ 为 $B$_：按定义，$EE(B)_eta^♯$ 不依赖于 $eta$，等于 $tilde.eq_B$，它包含于 $tilde.equiv_B$，并且具有传递性。

  _情形 $tau$ 为 $sigma' -> sigma$_：设 $(V_1, V_2)$ 属于 $VV(sigma')_eta^♯$（*5*）。只需证明 $(N_1 space V_1, M_2 space V_2)$
  属于 $EE(sigma)_eta^♯$（*6*）。由 (1)，有 $(M_1 space V_1, M_2 space V_2)$ 属于 $EE(sigma)_eta^♯$。对 (2) 应用同余性，有
  $N_1 space V_1 tilde.equiv_(eta_1 (sigma)) M_1 space V_1$。于是 (6) 由归纳假设得出，因为在 $EE(sigma)_eta^♯$ 中可以作观察等价替换。

  （译注　原文本证明的全称情形要证的 (4) 误写为 $(M_1 space rho_1, M_2 space rho_2)$、并混用 $eta_alpha$ 与 $eta^alpha$；箭头情形把 $(V_1, V_2)$ 的所属误作 $EE(sigma')$、把 (1) 的结论误作 $EE(sigma')$。译文已改正。）
]

#corollary[
  在可容许性条件下，关系 $VV(tau)_eta^♯$ 是 $cal(R)(eta_1 tau, eta_2 tau)$ 中的一个可容许关系。
]

需要可容许性时，这有助于构造可容许关系。

#lemma(name: "观察等价下的封闭性")[
  在可容许性条件下，若 $Delta; Gamma tack M_1 tilde^♯ M_2 : tau$ 且 $Delta; Gamma tack M_1 tilde.equiv N_1 : tau$ 且
  $Delta; Gamma tack M_2 tilde.equiv N_2 : tau$，则 $Delta; Gamma tack N_1 tilde^♯ N_2 : tau$。
]

下面将用这个引理证明逻辑等价的完备性。#footnote[译注　原文作“This lemma is use in the proof of correctness of logical equivalence”（正确性）；该引理实际用于下面完备性定理的证明，故译作“完备性”。]

#proof[
  由对称性，只需在 $N_2$ 就是 $M_2$ 时证明它：$N_1$ 就是 $M_1$ 的情形是对称的，而一般情形可以通过两次应用该引理归结为这两种情形。

  证明是对 $tau$ 进行归纳。

  设 $Delta; Gamma tack M_1 tilde^♯ M_2 : tau$（*1*）且 $Delta; Gamma tack N_1 tilde.equiv M_1 : tau$（*2*）。设 $eta$ 属于
  $DD(Delta)$，$gamma$ 属于 $GG(Gamma)_eta^♯$。我们要证明 $(eta_1 gamma_1 N_1, eta_2 gamma_2 M_2)$ 属于 $EE(tau)_eta^♯$（*3*）。

  令 $cal(C)$ 为上下文 $(Lambda Delta. lambda Gamma. [thin]) space eta_1 (Delta) space gamma_1 (Gamma)$，其中 $eta_1 Delta$ 和
  $gamma_1 Gamma$ 是按适当的（_即_逆序）顺序排列的 ground type 序列和相应类型的闭值序列。我们有
  $cal(C) : (Delta; Gamma triangle.r tau) ~> (emptyset; emptyset triangle.r eta_1 tau)$。于是由 (2) 得
  $cal(C)[N_1] tilde.equiv_(eta_1 tau) cal(C)[M_1]$，这蕴涵 $eta_1 gamma_1 N_1 tilde.equiv_(eta_1 tau) eta_1 gamma_1 M_1$，因为闭项的观察等价在归约下封闭。由 (1)，有 $(eta_1 gamma_1 M_1, eta_2 gamma_2 M_2)$ 属于 $EE(tau)_eta^♯$。对这两对闭项应用观察等价替换引理，即得 (3)。#footnote[译注　(2) 是开项在 $tau$ 上的观察等价，闭合上下文将其变为 $eta_1 tau$ 上的观察等价，原文混用了这两处的类型。]
]

#theorem(name: "逻辑等价的完备性")[
  在可容许性条件下，观察等价蕴涵逻辑等价。\
  若 $Delta; Gamma tack M_1 tilde.equiv M_2 : tau$，则 $Delta; Gamma tack M_1 tilde^♯ M_2 : tau$。
]

特别地，对闭类型 $tau$ 有 $(tilde.equiv_tau) subset.eq (tilde_tau^♯)$。

#proof[
  设 $Delta; Gamma tack M_1 tilde.equiv M_2 : tau$。由基本引理，有 $Delta; Gamma tack M_1 tilde^♯ M_1 : tau$。再由观察等价替换把右侧的 $M_1$ 换成 $M_2$，即得 $Delta; Gamma tack M_1 tilde^♯ M_2 : tau$。#footnote[译注　原文本证明写作 $Delta, Gamma tack M_1 tilde M_2 : tau$ 和 $Delta, Gamma tack M_1 tilde M_1 : tau$（逗号代替分号，且未标 $♯$），句子也只是把结论、基本引理和“respect for observation equivalence”并列；译文统一了记号并按推理顺序重述。]
]

#[*注记*] 完备性需要可容许性，而可靠性不需要。（$tilde^♯$ 表示要求可容许性——对所有关系——时的 $tilde$。）

作为特例，对于闭项，我们有 $M_1 tilde_tau^♯ M_2$ 当且仅当 $M_1 tilde.equiv_tau M_2$。

#lemma(name: "外延性")[
  - $M_1 tilde.equiv_(tau -> sigma) M_2 <==> forall V in Val(tau), space M_1 space V tilde.equiv_sigma M_2 space V <==> forall N in Exp(tau), space M_1 space N tilde.equiv_sigma M_2 space N$
  - $M_1 tilde.equiv_(forall alpha. tau) M_2 <==> forall rho, space M_1 space rho tilde.equiv_(tau[alpha |-> rho]) M_2 space rho$。
]

外延性的陈述不需要可容许性——它不涉及逻辑等价——但证明需要可容许性，因为证明依赖于_观察等价替换引理_。

#proof[
  我们在可容许性下进行推理（记号中保持隐式）。值抽象情形中最右边的等价来自 $EE(tau)$ 在归约和逆归约下的封闭性。

  两种情形的正方向都由 $tilde.equiv$ 的同余性得出。反方向如下：

  _值抽象_：只需证明 $M_1 tilde_(tau -> sigma) M_2$。也就是说，设 $V_1 approx_tau V_2$（*1*），我们证明
  $M_1 space V_1 tilde_sigma M_2 space V_2$（*2*）。由假设，有 $M_1 space V_1 tilde.equiv_sigma M_2 space V_1$（*3*）。由_基本引理_，有 $M_2 tilde_(tau -> sigma) M_2$。因此，由 (1)（把它读作逻辑等价），我们推出 $M_2 space V_1 tilde_sigma M_2 space V_2$。我们由_观察等价替换引理_结合 (3) 得出 (2)。

  _类型抽象_：只需证明 $M_1 tilde_(forall alpha. tau) M_2$。也就是说，给定 $R in cal(R)(rho_1, rho_2)$，我们证明
  $(M_1 space rho_1, M_2 space rho_2) in EE(tau)_(alpha |-> (rho_1, rho_2, R))$（*4*）。由假设，有
  $M_1 space rho_1 tilde.equiv_(tau[alpha |-> rho_1]) M_2 space rho_1$（*5*）。由_基本引理_，有
  $M_2 tilde_(forall alpha. tau) M_2$。因此，有 $(M_2 space rho_1, M_2 space rho_2) in EE(tau)_(alpha |-> (rho_1, rho_2, R))$。我们由
  _观察等价替换引理_结合 (5) 得出 (4)。
]

#[*Identity extension*] 设代换 $theta$ 把每个类型变量映为一个 ground type。对每个 $alpha$，令 $R_alpha$ 为 $tilde.equiv_(alpha theta)$ 在
$Val(alpha theta) times Val(alpha theta)$ 上的限制，令 $eta(alpha) = (alpha theta, alpha theta, R_alpha)$。#footnote[译注　原文只写了单个关系 $R$ 与 $eta : alpha |-> (alpha theta, alpha theta, R)$；当 $tau$ 含多个自由类型变量时，应对每个变量分别取关系。]则 $EE(tau)_eta$ 等于
$tilde.equiv_(tau theta)$——假定可容许性。

证明使用观察等价替换引理。

== 应用

#exercise(name: [$forall alpha. alpha -> alpha$ 的 inhabitants])[
  若 $M : forall alpha. alpha -> alpha$，则 $M tilde.equiv_(forall alpha. alpha -> alpha) italic("id")$，其中
  $italic("id") eq.delta Lambda alpha. lambda x : alpha. x$。
]
#[
  #set par(first-line-indent: 0pt)
  #underline[解答]：由_外延性_，只需证明对任意 $rho$ 和 $V : rho$，有 $M space rho space V tilde.equiv_rho italic("id") space rho space V$。事实上，由逆归约下的封闭性，只需证明 $M space rho space V tilde.equiv_rho V$（*1*）。

  由_参数性_，有 $M tilde_(forall alpha. alpha -> alpha) M$（*2*）。考虑 $cal(R)(rho, rho)$ 中等于 ${(V, V)}$ 的 $R$，令 $eta$ 为
  $[alpha |-> (rho, rho, R)]$。由于 $R(V, V)$，按定义有 $(V, V) in VV(alpha)_eta$。因此，由 (2)，有
  $(M space rho space V, M space rho space V) in EE(alpha)_eta$，这意味着表达式对 $(M space rho space V, M space rho space V)$ 归约到
  $R$ 中的一对值，特别地，$M space rho space V$ 归约到 $V$，这蕴涵 (1)。
]

#exercise(name: [$forall alpha. alpha -> alpha -> alpha$ 的 inhabitants])[
  记 $sigma = forall alpha. alpha -> alpha -> alpha$。#footnote[译注　“记 $sigma = forall alpha. alpha -> alpha -> alpha$”为译者补充；原文直接在 $tilde.equiv_sigma$ 中使用 $sigma$ 而未定义。]若 $M : sigma$，则要么
  $M tilde.equiv_sigma W_1 eq.delta Lambda alpha. lambda x_1 : alpha. lambda x_2 : alpha. x_1$，要么
  $M tilde.equiv_sigma W_2 eq.delta Lambda alpha. lambda x_1 : alpha. lambda x_2 : alpha. x_2$。
]
#[
  #set par(first-line-indent: 0pt)
  #underline[解答]：由_外延性_，只需证明对 $i = 1$ 或 $i = 2$ 之一，对任意闭类型 $rho$ 以及 $V_1, V_2 : rho$，有
  $M space rho space V_1 space V_2 tilde.equiv_rho W_i space rho space V_1 space V_2$，或者由逆归约下的封闭性，只需证明
  $M space rho space V_1 space V_2 tilde.equiv_rho V_i$（*1*）（译注　原文误作 $tilde.equiv_sigma$），因为 $W_i space rho space V_1 space V_2$ 归约到 $V_i$。

  固定 $rho$ 和 $V_1, V_2 : rho$。考虑 $cal(R)(B, rho)$ 中等于 ${(tt, V_1), (ff, V_2)}$ 的 $R$，令 $eta$ 为 $alpha |-> (B, rho, R)$。由于 $R(tt, V_1)$，有 $(tt, V_1) in VV(alpha)_eta$，类似地 $(ff, V_2) in VV(alpha)_eta$。由参数性，有 $(M, M) in EE(sigma)$。因此，$(M space B space tt space ff, M space rho space V_1 space V_2) in EE(alpha)_eta$，这意味着
  $(M space B space tt space ff, M space rho space V_1 space V_2)$ 归约到 $R$ 中的一对值，_即_ $(tt, V_1)$ 或 $(ff, V_2)$ 之一，这蕴涵：
  $
    "要么" & quad M space B space tt space ff tilde.equiv_B tt and M space rho space V_1 space V_2 tilde.equiv_rho V_1 \
    "要么" & quad M space B space tt space ff tilde.equiv_B ff and M space rho space V_1 space V_2 tilde.equiv_rho V_2
  $
  总之，我们证明了
  $
    forall rho, V_1, V_2, quad or.big cases(
      M space B space tt space ff tilde.equiv_B tt and M space rho space V_1 space V_2 tilde.equiv_rho V_1,
      M space B space tt space ff tilde.equiv_B ff and M space rho space V_1 space V_2 tilde.equiv_rho V_2)
  $
  然而，$M space B space tt space ff$ 与 $rho$、$V_1$ 和 $V_2$ 无关，又因为 $tt tilde.equiv.not ff$，两个分支互斥，所以选择哪个分支实际上与 $rho$、$V_1$ 和 $V_2$ 无关。因此，我们也有：
  $
    or.big cases(
      forall rho\, V_1\, V_2\, quad M space B space tt space ff tilde.equiv_B tt and M space rho space V_1 space V_2 tilde.equiv_rho V_1,
      forall rho\, V_1\, V_2\, quad M space B space tt space ff tilde.equiv_B ff and M space rho space V_1 space V_2 tilde.equiv_rho V_2)
  $
  即 (1)。

  _*注记* 注意，证明也可以选择类型为 #text(style: "normal")[#sf[nat]] 的 $0$ 和 $1$，甚至类型为 $sigma$ 的 $W_1$ 和 $W_2$，来代替类型为 #text(style: "normal")[#sf[B]] 的 #text(style: "normal")[#sf[tt]] 和 #text(style: "normal")[#sf[ff]]。_
]

#exercise(name: [$forall alpha. (alpha -> alpha) -> alpha -> alpha$ 的 inhabitants])[
  令 #text(style: "normal")[$nat$] 为 $forall alpha. (alpha -> alpha) -> alpha -> alpha$。\
  若 $M : nat$，则对某个自然数 $n$ 有 $M tilde.equiv_nat N_n$，其中
  $N_n eq.delta Lambda alpha. lambda f : alpha -> alpha. lambda x : alpha. f^n space x$。\
  （也就是说，$nat$ 的 inhabitants 就是 Church 自然数。）
]
#[
  #set par(first-line-indent: 0pt)
  #let Z = math.sans("Z")
  #let S = math.sans("S")
  #underline[解答]：由_外延性_，只需证明存在 $n$，使得对任意闭类型 $rho$ 以及闭值 $V_1 : rho -> rho$ 和 $V_2 : rho$，有
  $M space rho space V_1 space V_2 tilde.equiv_rho N_n space rho space V_1 space V_2$，或者由逆归约下的封闭性，$M space rho space V_1 space V_2 tilde.equiv_rho V_1^n space V_2$（*1*）。

  固定 $rho$、$V_1 : rho -> rho$ 和 $V_2 : rho$。令 $Z = N_0 : nat$，并令 $S : nat -> nat$ 为 Church 后继函数 $lambda n : nat. Lambda alpha. lambda f : alpha -> alpha. lambda x : alpha. f space (n space alpha space f space x)$。#footnote[译注　原文用未定义的 $M_0 space nat$ 和 $M_2 space nat$ 指代零和后继函数。下文的关系取迭代表达式求值所得的值对。]定义 $R in cal(R)(nat, rho)$ 为
  $ R = {(U, W) | exists k in NN, space S^k space Z ev U and V_1^k space V_2 ev W} $
  并令 $eta$ 为 $alpha |-> (nat, rho, R)$。

  我们有 $(Z, V_2) in VV(alpha)_eta$（*2*）。我们还有 $(S, V_1) in VV(alpha -> alpha)_eta$（*3*）（这是证明的关键）。
  #text(fill: luma(130))[事实上，设 $(W_1, W_2)$ 属于 $VV(alpha)_eta$，即对某个 $k$ 有 $S^k space Z ev W_1$ 和 $V_1^k space V_2 ev W_2$。那么 $(S space W_1, V_1 space W_2)$ 求值得到的值对与第 $k + 1$ 次迭代所得的值对相同，属于 $R$，故这一表达式对属于 $EE(alpha)_eta$。]

  由参数性，有 $M tilde_nat M$。因此，序对 $(M space nat space S space Z, M space rho space V_1 space V_2)$ 属于 $EE(alpha)_eta$。于是它必定归约到 $VV(alpha)_eta$ 中的一对，_即_ $R$ 中的一对。因此，存在 $n$ 使得
  $M space nat space S space Z tilde.equiv_nat S^n space Z$ 且 $M space rho space V_1 space V_2 tilde.equiv_rho V_1^n space V_2$。我们证明了：
  $
    forall rho, space forall V_1 in Val(rho -> rho), space forall V_2 in Val(rho), space exists n in NN, space
    M space nat space S space Z tilde.equiv_nat S^n space Z and M space rho space V_1 space V_2 tilde.equiv_rho V_1^n space V_2
  $
  由于 $M space nat space S space Z$ 与 $rho$、$V_1$、$V_2$ 的选择无关（译注　原文误作“与 $n$ 无关”），并且所有 $S^n space Z$ 都属于不同的观察等价类（这很容易证明，_例如_把它应用于后继函数和原始整数 0），$n$ 也与 $rho$、$V_1$ 和 $V_2$ 的选择无关。因此，我们有：
  $
    exists n in NN, space forall rho, space forall V_1 in Val(rho -> rho), space forall V_2 in Val(rho), space
    M space nat space S space Z tilde.equiv_nat S^n space Z and M space rho space V_1 space V_2 tilde.equiv_rho V_1^n space V_2
  $
  这蕴涵 (1)。
]

== 扩展

=== 自然数

我们已经证明，所有类型为 $nat$ 的表达式都表现得像自然数。因此，自然数在 System #sf[F] 中是可定义的。

尽管如此，也可以提供原始的自然数类型 $nat$。这时可以如下定义类型为 $nat$ 的闭表达式之间的行为等价。#footnote[译注　判断的两端是表达式，原文误将此关系的定义域写成了值集的笛卡尔积。]
$
  M_1 tilde.eq_nat M_2 quad limits(<==>)^"def" quad exists n : nat, space M_1 ev n and M_2 ev n
$

至于逻辑等价，我们定义
$ VV(nat) = {(n, n) | n in Val(nat)} $
注意 #sf[nat] 是另一个可观察类型。所有性质都得以保持。

=== 积类型

#[*可编码*] 给定闭类型 $tau_1$ 和 $tau_2$，我们定义
$
  tau_1 times tau_2 & eq.delta forall alpha. (tau_1 -> tau_2 -> alpha) -> alpha \
  (M_1, M_2) & eq.delta Lambda alpha. lambda x : tau_1 -> tau_2 -> alpha. x space M_1 space M_2 \
  M. i & eq.delta M space tau_i space (lambda x_1 : tau_1. lambda x_2 : tau_2. x_i)
$
这里 $i in {1, 2}$。#footnote[译注　投影先将 $M$ 的全称类型实例化为 $tau_i$，原文漏写了这一类型实参。]

#lemma[\
  若 $M : tau_1 times tau_2$，则对某个 $M_1 : tau_1$ 和 $M_2 : tau_2$ 有 $M tilde.equiv_(tau_1 times tau_2) (M_1, M_2)$。\
  若 $M : tau_1 times tau_2$ 且 $M.1 tilde.equiv_(tau_1) M_1$ 且 $M.2 tilde.equiv_(tau_2) M_2$，则
  $M tilde.equiv_(tau_1 times tau_2) (M_1, M_2)$。
]

#[*原始*] 对于原始序对，我们定义：
$
  #r($VV(tau times sigma)_eta$) eq.delta {((V_1, W_1), (V_2, W_2)) | (V_1, V_2) in VV(tau)_eta and (W_1, W_2) in VV(sigma)_eta}
$

=== 和类型

$
  #r($VV(tau + sigma)_eta$) eq.delta {(sans("inj")_1 V_1, sans("inj")_1 V_2) | (V_1, V_2) in VV(tau)_eta} union.big {(sans("inj")_2 W_1, sans("inj")_2 W_2) | (W_1, W_2) in VV(sigma)_eta}
$
注意，和类型与所有数据类型一样，也可以在 System #sf[F] 中编码。

=== 列表

#let List = math.sans("List")
#let map = math.sans("map")
#let sort = math.sans("sort")
#let cmp = math.sans("cmp")
我们可以用列表扩展语言，并定义：
$
  #r($VV(List tau)_eta$) eq.delta {([V_1^1; dots V_1^n], [V_2^1; dots V_2^n]) | n in NN and forall k in [1, n], (V_1^k, V_2^k) in VV(tau)_eta}
$
设 $alpha |-> (rho_1, rho_2, R)$ 属于 $eta$，使得 $cal(R)(rho_1, rho_2)$ 中的 $R$ 表示函数 $g : rho_1 -> rho_2$ 的图 $chevron.l g chevron.r$，即
$R = {(V_1, V_2) | g space V_1 ev V_2}$。

那么 $VV(List alpha)_eta$ 等于 $chevron.l map space rho_1 space rho_2 space g chevron.r$，即由所有使
$map space rho_1 space rho_2 space g space W_1 ev W_2$ 的序对 $(W_1, W_2)$ 组成。

事实上，$VV(List alpha)_eta$ 中的一对 $(W_1, W_2)$ 对某个 $n$ 具有形式 $([V_1^1; dots V_1^n], [V_2^1; dots V_2^n])$，其中所有序对
$(V_1^k, V_2^k)$ 都属于 $VV(alpha)_eta$，即 $chevron.l g chevron.r$，因此 $g space V_1^k ev V_2^k$。所以
$[g space V_1^1; dots g space V_1^n] ev [V_2^1; dots V_2^n]$，即 $map space rho_1 space rho_2 space g space W_1 ev W_2$。（译注　原文上一段把序对写作 $(V_1, V_2)$，本段把 $VV(alpha)_eta$ 写作 $VV(tau)_eta$、把 $chevron.l g chevron.r$ 误作 $angle g$，并漏写了 $map$ 的参数 $g$ 和上标 $k$，译文已改正。）

#exercise(name: "sort")[
  设 $sort : forall alpha. (alpha -> alpha -> B) -> List alpha -> List alpha$ *(1)*。证明对于所有具有 ground type
  $rho_1 -> rho_2$ 的 $g$，以及所有类型为 $rho_1 -> rho_1 -> B$ 的（比较）函数 #text(style: "normal")[$cmp_1$] 和类型为
  $rho_2 -> rho_2 -> B$ 的 #text(style: "normal")[$cmp_2$]，若它们满足
  #tagged([*(2)*], $forall V, W in Val(rho_1), quad cmp_2 space (g space V) space (g space W) tilde.equiv cmp_1 space V space W$)
  则对所有 $Val(List rho_1)$ 中的 $U$，有
  #tagged([*(3)*], $sort space #gr($rho_2$) space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space U) tilde.equiv map space #gr($rho_1 space rho_2$) space g space (sort space #gr($rho_1$) space cmp_1 space U)$)
]
#[
  #set par(first-line-indent: 0pt)
  #underline[解答]：固定 $rho_1$、$rho_2$ 以及满足 (2) 的 $g$、$cmp_1$ 和 $cmp_2$。我们证明 (3)。对 (1) 应用基本引理，有
  $sort tilde_sigma sort$，其中 $sigma$ 是 $forall alpha. (alpha -> alpha -> B) -> List alpha -> List alpha$。因此，对所有 $rho_1$、$rho_2$ 以及 $cal(R)(rho_1, rho_2)$ 中的关系 $R$，有
  $
    & forall (cmp_1, cmp_2) in VV(alpha -> alpha -> B)_eta, && #h(4em) bold((4)) \
    & quad forall (V_1, V_2) in VV(List alpha)_eta, space (sort space rho_1 space cmp_1 space V_1, space sort space rho_2 space cmp_2 space (V_2)) in EE(List alpha)_eta && #h(4em) bold((5))
  $
  其中 $eta$ 是 $alpha |-> (rho_1, rho_2, R)$。我们可以选择 $R$ 为函数 $g$ 的图 $chevron.l g chevron.r$。

  我们来证明所给的 $(cmp_1, cmp_2)$ 满足 (4) 中的关系。设 $(V_1, V_2)$ 和 $(W_1, W_2)$ 属于 $VV(alpha)_eta$，_即_ $g space V_1 ev V_2$ 且 $g space W_1 ev W_2$。因此
  $cmp_2 space (g space V_1) space (g space W_1) ev cmp_2 space V_2 space W_2$，这蕴涵
  $cmp_2 space (g space V_1) space (g space W_1) tilde.equiv cmp_2 space V_2 space W_2$。与 (2) 结合，有
  $cmp_1 space V_1 space W_1 tilde.equiv cmp_2 space V_2 space W_2$。由于是在类型 #sf[B] 上，观察等价与逻辑等价一致，从而证明了
  $(cmp_1 space V_1 space W_1, cmp_2 space V_2 space W_2) in EE(B)_eta$，符合预期。

  因此，(5) 成立；鉴于 $VV(List alpha)_eta$（译注　原文误作 $VV(alpha)_eta$）等于 $chevron.l map space #gr($rho_1 space rho_2$) space g chevron.r$，它读作
  $
    forall V_1 : List rho_1, V_2 : List rho_2, \
    map space #gr($rho_1 space rho_2$) space g space V_1 ev V_2 ==> exists W_1, W_2,
    cases(
      map space #gr($rho_1 space rho_2$) space g space W_1 ev W_2 & #h(3em) bold((6)),
      sort space rho_1 space cmp_1 space V_1 ev W_1 & #h(3em) bold((7)),
      sort space rho_2 space cmp_2 space V_2 ev W_2 & #h(3em) bold((8)))
  $
  这蕴涵
  $
    forall V_1 : List rho_1, space exists W_1, W_2,
    cases(
      map space #gr($rho_1 space rho_2$) space g space W_1 ev W_2 & #h(3em) (6),
      sort space rho_1 space cmp_1 space V_1 ev W_1 & #h(3em) (7),
      sort space rho_2 space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space V_1) ev W_2)
  $
  进而，结合 (6) 和 (7)，我们得到
  $
    forall V_1 : List rho_1, space exists W_2,
    cases(
      map space #gr($rho_1 space rho_2$) space g space (sort space rho_1 space cmp_1 space V_1) ev W_2,
      sort space rho_2 space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space V_1) ev W_2)
  $
  这蕴涵
  $
    forall V : List rho_1, quad
    map space #gr($rho_1 space rho_2$) space g space (sort space rho_1 space cmp_1 space V) tilde.equiv sort space rho_2 space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space V)
  $
]

=== 存在类型

对 $i in {1, 2}$，记 $P_i(rho_i, V_i) = sans("pack") rho_i, V_i sans("as") eta_i (exists alpha. tau)$。两个包相关，当且仅当可以在其见证类型之间选取关系，使所含的值相关。#footnote[译注　原文将载荷 $V_i$ 的类型写成了包的类型。这里写出载荷的实例类型，并沿用第 5 章的打包参数顺序。]
$
  #r($VV(exists alpha. tau)_eta$) eq.delta {(P_1(rho_1, V_1), P_2(rho_2, V_2)) mid(|) & #gr($V_1 : eta_1 (tau[alpha |-> rho_1]) and$) \
  & #gr($V_2 : eta_2 (tau[alpha |-> rho_2]) and$) \
  & exists R in cal(R)(rho_1, rho_2), \
  & (V_1, V_2) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))}
$

#example[
  _考虑 $V_1 eq.delta (sans("not"), tt)$、$V_2 eq.delta (sans("succ"), 0)$ 以及 $sigma eq.delta (alpha -> alpha) times alpha$。令
  $cal(R)(B, nat)$ 中的 $R$ 为 ${(tt, 2 n), (ff, 2 n + 1) | n in NN}$，令 $eta$ 为 $alpha |-> (B, nat, R)$。_

  _我们有
  $(sans("pack") B, V_1 sans("as") exists alpha. sigma, space sans("pack") nat, V_2 sans("as") exists alpha. sigma) in VV(exists alpha. sigma)$。要看出这一点，只需证明 $(V_1, V_2) in VV(sigma)_eta$，即
  $((sans("not"), tt), (sans("succ"), 0)) in VV((alpha -> alpha) times alpha)_eta$。进而，只需同时证明
  $(sans("not"), sans("succ")) in VV(alpha -> alpha)_eta$ 和 $(tt, 0) in VV(alpha)_eta$。后者由构造成立，因为 $(tt, 0) in R$。为证明前者，我们设 $(W_1, W_2)$ 属于 $VV(alpha)_eta$，即属于 $R$。按 $R$ 的定义，有两种情形。_
  - _若 $(W_1, W_2) = (tt, 2 n)$，则 $(sans("not") W_1, sans("succ") W_2)$ 归约到 $(ff, 2 n + 1)$。_
  - _若 $(W_1, W_2) = (ff, 2 n + 1)$，则 $(sans("not") W_1, sans("succ") W_2)$ 归约到 $(tt, 2 n + 2)$。_

  _两种情况下，所得的值对都属于 $R = VV(alpha)_eta$，所以原表达式对 $(sans("not") W_1, sans("succ") W_2)$ 属于 $EE(alpha)_eta$。_
]

#[*表示无关性*] 对于 $exists alpha. tau$ 的两个实现 $N_1$ 和 $N_2$（见证类型分别为 $rho_1$ 和 $rho_2$），如果两者提供的操作按下述关系等价，使用该存在类型的客户端就无法区分这两个实现。#footnote[译注　条件“如果两者提供的操作按下述关系等价”为译者补充；原文只说客户端不应看出这两个实现的区别。]

设 $rho_1$ 和 $rho_2$ 是两个闭的表示类型，$R$ 属于 $cal(R)(rho_1, rho_2)$。令 $eta$ 为 $alpha |-> (rho_1, rho_2, R)$。设
$N_1 : tau[alpha |-> rho_1]$ 和 $N_2 : tau[alpha |-> rho_2]$ 是这些操作的两个等价实现，_即_ $(N_1, N_2) in EE(tau)_eta$。

客户端 $M$ 具有类型 $forall alpha. tau -> sigma$，其中 $alpha in.not fv(sigma)$；它必须以参数化的方式使用实参，因此结果与见证类型无关。事实上，客户端满足 $(M, M) in EE(forall alpha. tau -> sigma)_eta$，因此 $(M space rho_1 space N_1, M space rho_2 space N_2)$ 属于
$EE(sigma)$（因为 $alpha$ 在 $sigma$ 中不自由出现），这蕴涵 $M space rho_1 space N_1 tilde.equiv_sigma M space rho_2 space N_2$。

也就是说，使用表示类型为 $rho_1$ 的实现 $N_1$ 时的行为，与使用表示类型为 $rho_2$ 的实现 $N_2$ 时的行为无法区分。

=== Step-indexed logical relations <gloss-step-indexing>

#[*如何处理递归类型？*] 设我们允许等价递归类型。
$ tau ::= dots | mu alpha. tau $
一个朴素的定义是
$ VV(mu alpha. tau)_eta = VV([alpha |-> mu alpha. tau] tau)_eta $
但这不是良基的定义，因为 $[alpha |-> mu alpha. tau] tau$ 通常比 $tau$ 更大。

解决办法是给逻辑关系加上索引。

我们使用以自然数（“燃料”）为索引的递减关系序列，每展开一次递归类型就消耗一份燃料。

#[*Step-indexing 初步*] 我们定义一个以自然数 $k in NN$ 为索引的序列 $cal(V)_k sem(tau)_eta$，它在至多 $k$ 步归约的意义下关联类型为 $tau$ 的值（译注　原文此处的索引写作 $n$，与定义中的 $k$ 不一致）。
$
  #r($cal(V)_k sem(B)_eta$) & = {(tt, tt), (ff, ff)} \
  #r($cal(V)_k sem(tau -> sigma)_eta$) & = {(V_1, V_2) | forall j < k, forall (W_1, W_2) in cal(V)_j sem(tau)_eta, \
  & #h(5em) (V_1 space W_1, V_2 space W_2) in cal(E)_j sem(sigma)_eta} \
  #r($cal(V)_k sem(alpha)_eta$) & = (eta_R alpha). k \
  #r($cal(V)_k sem(forall alpha. tau)_eta$) & = {(V_1, V_2) | forall rho_1, rho_2, R in cal(R)^k (rho_1, rho_2), forall j < k, \
  & #h(5em) (V_1 space rho_1, V_2 space rho_2) in cal(E)_j sem(tau)_(eta, alpha |-> (rho_1, rho_2, R))} \
  #r($cal(V)_k sem(mu alpha. tau)_eta$) & = cal(V)_(k - 1) sem([alpha |-> mu alpha. tau] tau)_eta \
  #r($cal(E)_k sem(tau)_eta$) & = {(M_1, M_2) | forall j < k, M_1 ev_j V_1 \
  & #h(5em) ==> exists V_2, M_2 ev V_2 and (V_1, V_2) in cal(V)_(k - j) sem(tau)_eta}
$
$ev_j$ 表示_恰经 $j$ 步归约_。#footnote[译注　全称类型子句中的类型应用是表达式，原文的 $cal(V)_j$ 应为 $cal(E)_j$，译文已改正。此外，原文未说明 $k = 0$ 的情形；以下为译者补充：递归类型的展开式用于 $k > 0$，在第 0 层取所有相应类型的闭值对。]$cal(R)^j (rho_1, rho_2)$ 是闭类型 $rho_1$ 和 $rho_2$ 的闭值之间、长度（至少）为 $j$ 的递减关系序列的集合。

注意这个关系是非对称的。

我们定义
$
  Delta; Gamma tack M_1 prec.tilde M_2 : tau quad limits(<==>)^"def" quad
  cases(
    Delta\; Gamma tack M_1\, M_2 : tau,
    forall k in NN\, space forall delta_1\, delta_2\, space forall eta in cal(R)_Delta^k (delta_1, delta_2)\,,
    #h(2em) forall (gamma_1, gamma_2) in cal(G)_k sem(Gamma)_eta\,,
    #h(3em) (gamma_1 (delta_1 (M_1)), gamma_2 (delta_2 (M_2))) in cal(E)_k sem(tau)_eta)
$
以及
$
  Delta; Gamma tack M_1 tilde M_2 : tau quad eq.delta quad
  and.big cases(Delta\; Gamma tack M_1 prec.tilde M_2 : tau, Delta\; Gamma tack M_2 prec.tilde M_1 : tau)
$
这里 $delta_1$ 和 $delta_2$ 是闭合 $Delta$ 的两个类型代换，$eta$ 为每对相应的类型选取关系。#footnote[译注　原文条件作 $forall eta in cal(R)_Delta^k (delta_1, delta_2), forall (gamma_1, gamma_2) in cal(G)_k sem(Gamma)$，略去了 $k$ 和闭合类型代换 $delta_1, delta_2$ 的全称量化，也未给 $cal(G)_k sem(Gamma)$ 标出环境 $eta$，现已补明。“这里 $delta_1$ 和 $delta_2$ 是……”一句为译者补充的说明，原文无此句。]记号和证明都会变得有些复杂。

#pagebreak(weak: true)
== 证明与习题解答

#solution(id: "exists-delta")[
  我们首先需要证明 $delta_exists$ 保持定型。设
  $ Gamma tack sans("unpack")_(exists alpha. tau_1) space (sans("pack")_(exists alpha. tau) space tau' space V) : tau_0 $
  由定型的反演，$tau_1$ 和 $tau_0$ 必定分别等于 $tau$ 和 $forall beta. (forall alpha. tau -> beta) -> beta$，并且判断
  $Gamma tack V : [alpha |-> tau'] tau$ 必定成立。令 $Gamma'$ 为 $Gamma, beta, y : forall alpha. tau -> beta$。由弱化，有
  $Gamma' tack V : [alpha |-> tau'] tau$。于是有 $Gamma' tack y space tau' space V : beta$，最终有
  $ Gamma tack Lambda beta. lambda y : forall alpha. tau -> beta. y space tau' space V : tau_0 $
  符合预期。

  然后我们需要证明 $delta_exists$ 满足进展性，_即_ $sans("unpack")_(exists alpha. tau)$ 的良类型完全应用总是可以归约。设
  $Gamma tack sans("unpack")_(exists alpha. tau) V : tau_0$。由定型的反演，必有 $Gamma tack V : exists alpha. tau$。由分类引理（需要扩展并重新检查），$V$ 必定是一个存在值，_即_具有形式 $sans("pack")_(exists alpha. tau_1) space tau' space V_0$（译注　原文将见证类型也写作 $tau_0$，与前面的结果类型重名）。因此，$sans("unpack")_(exists alpha. tau) V$ 由 $delta_exists$ 归约。
]

#solution(id: "exists-delta-strict")[
  我们只需强制 $tau_1$ 与 $tau$ 一致：
  #tagged($(delta_exists)$, $sans("unpack")_(exists alpha. tau) space (sans("pack")_(exists alpha. tau) space tau' space V) quad --> quad Lambda beta. lambda y : forall alpha. tau -> beta. y space tau' space V$)
  这样，在主体归约的证明中，$tau_1$ 就是 $tau$ 这一点由构造直接可知，不必通过定型的反演得出。相反，在进展性的证明中，就必须通过反演证明 $tau_1$ 与 $tau$ 相等，才能应用 $delta_exists$。#footnote[译注　由构造相等的是包与解包标注中的类型体 $tau_1$ 和 $tau$。原文写作 $tau_0$，但在上一题的证明中 $tau_0$ 是结果类型。]
]

#solution(id: "unpack-nonvalue")[
  令 $M_1$ 为 $sans("if") M sans("then") V_1 sans("else") V_2$，其中 $V_i$ 具有形式 $sans("pack") tau_i, W_i sans("as") exists alpha. tau$，且两个见证 $tau_1$ 和 $tau_2$ 不同。#footnote[译注　原文作 $sans("pack") tau_i, V_i sans("as") exists alpha tau$，载荷与整个包同名为 $V_i$；译文将载荷改记为 $W_i$，并补上量词后的点。]对两个可能结果 $V_1$ 和 $V_2$ 的解包不存在共同的类型。必须在解包之前先对 $M_1$ 求值，在这两个可能结果之间作出选择。
]

#solution(id: "cps")[见#link("http://gallium.inria.fr/~fpottier/mpri/corrige-2008.pdf")[2007–2008 年考试的参考答案]。]

#solution(id: "sumlist")[
  将标签类型和列表类型声明为相互递归的类型。#footnote[译注　原书将 `TCons` 的载荷写成 `'a * 'a`，递归调用要求尾部为 `'a plist`。这里将载荷改为 `'a * 'a plist`，并把两个类型声明为相互递归。]

  ```ocaml
  type ('c, 'a) tlist =
    | TNil : (unit, 'a) tlist
    | TCons : ('a * 'a plist, 'a) tlist

  and 'a plist =
    | Plist : ('c, 'a) tlist * 'c -> 'a plist

  let rec of_plist : type a. a plist -> a list = fun p ->
    let Plist (t, arg) = p in
    match t with
      TNil -> []
    | TCons -> let h, r = arg in h :: (of_plist (r : a plist))
  ```
]

// ---------------------------------------------------------------------------
= 类型重建

#let cg(..x) = {
  let p = x.pos()
  let body = if p.any(a => type(a) == array) {
    p.map(a => if type(a) == array { a.join($, $) } else { a }).join($; $)
  } else { p.join($, $) }
  $lr(⟪ #body ⟫)$
}
#let hl(x) = box(fill: rgb("#d4f7d4"), inset: 3pt, x)
#let tru = text(style: "normal", math.sans("true"))
#let fls = text(style: "normal", math.sans("false"))
#let gt = math.bold("t")

== 引言

我们把类型系统看作关于类型环境、项和类型的三元_谓词_。到目前为止，我们关心的是类型系统的_逻辑_性质，即主体归约和进展性。然而，还应当研究它的_算法_性质：给定一个项，能否判定它是否良类型？

我们已经看到了三个表达力递增的类型系统：简单类型 $lambda$-演算、ML 和 System #sf[F]。在每种情况下，我们都给出了语言的显式类型版本和隐式类型版本，并借助类型擦除语义展示了两种观点之间的密切对应。

我们论证过，显式类型版本对于研究语言的元理论性质往往更方便。那么检查良类型性时应当使用哪一个？也就是说，应当用哪种语言来编写程序？

类型判断是_归纳定义的_，因此，为了证明某个特定实例成立，需要给出一个_类型推导_。类型推导本质上是程序的一个版本，其中_每个_结点都标注了类型。_检查_一个类型推导是否正确通常很容易：它基本上相当于检查类型之间的等式。然而，类型推导过于冗长，人难以驾驭！要求每个结点都有类型标注是不切实际的。

一种更实用、更常见的做法是只要求足以_自底向上_重建类型的标注。换句话说，人们寻求类型规则的一种_算法解读_：在判断 $Gamma tack M : tau$ 中，参数 $Gamma$ 和 $M$ 是_输入_，而参数 $tau$ 是_输出_。此外，类型规则应当满足：结论中作为输出出现的类型，要么在某个前提中作为输出出现，要么在结论中作为输入出现；而前提中的输入应当来自结论的输入或其他前提的输出。

这样就永远不需要猜测类型，只需在类型上下文中查找、实例化或检查相等。类型规则的显式类型表述正是如此。这也是 Pascal、C、C++、Java _等_语言的传统做法：过程的形式参数和局部变量都显式给出类型，表达式的类型则自底向上合成。

然而，这带来大量冗余：_所有_函数的参数都需要标注，即使它们的类型从上下文看显而易见。原语 let 绑定、递归定义以及和类型的注入也都需要标注。随着语言的增长，越来越多的构造需要类型标注，_例如_类型应用和类型抽象。类型标注很快就会使代码变得晦涩，大型的显式类型项也冗长得让人难以驾驭！因此，用隐式类型版本编程更有吸引力。

对于简单类型 $lambda$-演算和 ML，事实证明这是可能的：_即使不提供任何类型标注，一个项是否良类型也是可判定的_！我们首先介绍简单类型 $lambda$-演算的类型推断，借助其简单性引入类型约束——它是连接类型规则与类型推断算法的一个有用的中间层。然后扩展类型约束，用于 #sf[ML] 的类型推断。

对于 System #sf[F]，类型推断是不可判定的。由于用显式类型 System #sf[F] 编程在实践中不可行，仍然必须进行一定程度的类型重建。通常这种算法是不完备的，_即_它会拒绝某些可能良类型的项，但用户总可以补充更多标注——至少完全标注的版本只要良类型就一定会被接受。我们将非常简要地介绍 System #sf[F] 中类型重建的几种技术。

== 简单类型 $lambda$-演算的类型推断

简单类型 $lambda$-演算的类型推断算法源自 Hindley。算法背后的思想很简单。由于简单类型 $lambda$-演算是_语法制导的_类型系统，一个未标注的项决定了一个与之同构的_候选类型推导_，其中所有类型都是未知的：它们是互不相同的_类型变量_。要使候选类型推导成为一个实际有效的类型推导，每个类型变量都必须被实例化为一个类型，并满足类型上的某些_相等约束_。例如，在应用结点处，实参的类型必须与函数的定义域类型相匹配。#footnote[译注　原文作“the type of the operator must match the domain type of the operator”（算子的类型必须与算子的定义域类型相匹配），显系笔误，此处按文意译出。]

因此，简单类型 $lambda$-演算的类型推断分解为_约束生成_和随后的_约束求解_。简单类型是_一阶项_。因此，求解一组简单类型之间的等式就是_一阶合一_。一阶合一可以在拟线性时间内增量地完成，并具有特别简单的 #emph[solved form]。

=== 约束 <gloss-ground-type>

约束生成阶段与约束求解阶段之间的接口是_约束语言_。它是一种_逻辑_：一套_语法_，加上在某个模型中的_解释_。

有两个语法类别：_类型_和_约束_。
$
  tau & ::= alpha | F space g \
  C & ::= tru | fls | tau = tau | C and C | exists alpha. C
$
类型要么是_类型变量_ $alpha$，要么是_类型构造子_ $F$ 的应用，其中 $g$ 是长度等于 $F$ 的元数的类型序列。类型构造子有 #sf[unit]、$times$、$+$、$->$ 等。原子约束是真、假，或类型之间的_等式_。复合约束通过_合取_和对类型变量的_存在量化_在原子约束之上构造。

#fig(caption: [简单类型 $lambda$-演算的约束生成])[
  $
    cg(Gamma tack x : tau) & = quad Gamma(x) = tau \
    cg(Gamma tack lambda x. a : tau) & = quad exists alpha_1 alpha_2. (cg(Gamma, x : alpha_1 tack a : alpha_2) and tau = alpha_1 -> alpha_2) && quad "若" alpha_1, alpha_2 fresh Gamma, tau \
    cg(Gamma tack a_1 space a_2 : tau) & = quad exists alpha. (cg(Gamma tack a_1 : alpha -> tau) and cg(Gamma tack a_2 : alpha)) && quad "若" alpha fresh Gamma, tau
  $
] <fig-cg-stlc>

约束在 Herbrand 全域中解释，也就是在所有 #emph[ground types] 构成的集合中解释：
$ gt ::= F space arrow(gt) $
ground type 不含变量。这一定义中的基础情形是 $F$ 的元数为零时。我们假定至少有一个元数为零的构造子，从而模型非空。#emph[ground assignment] $phi$ 是从类型变量到 ground type 的全映射。ground assignment 可以同态地扩展为从类型到 ground type 的全映射。

约束的解释采取判断的形式 $phi tack C$，读作：_$phi$ 满足 $C$_，或 _$phi$ 是 $C$ 的一个解_。这一判断归纳定义如下：
#rules(
  rule($phi tack tru$),
  rule($phi tau_1 = phi tau_2$, $phi tack tau_1 = tau_2$),
  rule($phi tack C_1$, $phi tack C_2$, $phi tack C_1 and C_2$),
  rule($phi[alpha |-> gt] tack C$, $phi tack exists alpha. C$),
)
约束 $C$ 是_可满足的_，当且仅当存在一个满足 $C$ 的 ground assignment $phi$。当 $C_1$ 和 $C_2$ 具有相同的解时，我们写 $C_1 equiv C_2$。问题_“给定约束 $C$，$C$ 可满足吗？”_就是_一阶合一_。

通过定义一个从_候选判断_到约束的映射 $cg(Gamma tack a : tau)$（如#ref(<fig-cg-stlc>) 所示），类型推断被归约为约束求解。由于使用了存在量化，$cg(Gamma tack a : tau)$ 中自由出现的名字都在 $Gamma$ 或 $tau$ 中自由出现。这使新鲜性附加条件保持_局部_——不必非形式地要求类型变量“全局新鲜”。

=== 一个详细的例子 <gloss-ground-typing>

我们来对闭项 $lambda f x y. (f space x, space f space y)$ 进行类型推断。问题是_构造_并_求解_约束
$cg(emptyset tack lambda f x y. (f space x, space f space y) : alpha_0)$，记为 $C$。可以把这两项任务交织进行（人这样做更容易）。然而，机器可以分成先后两个阶段来生成和求解。这样做有几个好处：代码更简单、更易于维护，因为源语言的复杂性由约束生成处理，求解可以不必理会；此外，向语言添加新的构造（一般而言）不需要新的约束形式，因而可以不加改变地复用求解算法。

求解约束意味着找出满足约束的 $alpha_0$ 的所有可能 ground assignment。通常的做法是把约束依次变换为一系列等价约束，直到得到一个显然可满足、并能直接读出解的约束。

对三个 $lambda$-抽象进行约束生成，我们得到：
$
  C quad = quad exists alpha_1 alpha_2. lr(( mat(delim: #none, align: #left,
    exists alpha_3 alpha_4. lr(( mat(delim: #none, align: #left,
      exists alpha_5 alpha_6. lr(( mat(delim: #none, align: #left,
        cg(f : alpha_1; x : alpha_3; y : alpha_5 tack (f space x, space f space y) : alpha_6);
        alpha_4 = alpha_5 -> alpha_6) ));
      alpha_2 = alpha_3 -> alpha_4) ));
    alpha_0 = alpha_1 -> alpha_2) ))
$
下面，令 $Gamma$ 代表 $(f : alpha_1; x : alpha_3; y : alpha_5)$。我们可以用如下规则把存在量词向上提：
#tagged([若 $alpha fresh C_2$], hl($(exists alpha. C_1) and C_2 quad equiv quad exists alpha. (C_1 and C_2)$))
因此，提升 $alpha_3$ 和 $alpha_4$，再两次提升 $alpha_5$ 和 $alpha_6$，我们得到：
$
  C equiv exists alpha_1 alpha_2 alpha_3 alpha_4 alpha_5 alpha_6. lr(( mat(delim: #none, align: #left,
    cg(Gamma tack (f space x, space f space y) : alpha_6);
    alpha_4 = alpha_5 -> alpha_6 quad and quad alpha_2 = alpha_3 -> alpha_4 quad and quad alpha_0 = alpha_1 -> alpha_2) ))
$
对于有定义等式的类型变量，我们可以用如下规则消去它：
#tagged([若 $alpha fresh tau$], hl($exists alpha. (C and alpha = tau) quad equiv quad [alpha |-> tau] C$))
依次消去 $alpha_4$ 和 $alpha_2$，我们得到：
$
  C equiv exists alpha_1 alpha_3 alpha_5 alpha_6. lr(( mat(delim: #none, align: #left,
    cg(Gamma tack (f space x, space f space y) : alpha_6);
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_6) ))
$
现在我们对序对进行约束生成，提升得到的存在量词，并消去一个类型变量（$alpha_6$）。
$
  C equiv exists lr({ mat(delim: #none, alpha_1 alpha_3 alpha_5; alpha_6 alpha_7 alpha_8) }). lr(( mat(delim: #none, align: #left,
    cg(Gamma tack f space x : alpha_7);
    cg(Gamma tack f space y : alpha_8);
    alpha_7 times alpha_8 = #text(fill: red, $alpha_6$) ;
    alpha_1 -> alpha_3 -> alpha_5 -> #text(fill: red, $alpha_6$) = alpha_0) ))
  equiv exists lr({ mat(delim: #none, alpha_1 alpha_3 alpha_5; alpha_7 alpha_8) }). lr(( mat(delim: #none, align: #left,
    cg(Gamma tack f space x : alpha_7);
    cg(Gamma tack f space y : alpha_8);
    alpha_1 -> alpha_3 -> alpha_5;
    quad -> alpha_7 times alpha_8 = alpha_0) ))
$
我们来关注第一个应用，对变量 $f$ 和 $x$ 进行约束生成（回想 $Gamma$ 代表 $(f : alpha_1; x : alpha_3; y : alpha_5)$），并消去一个类型变量（$alpha_9$）：
$
  C_1 = cg(Gamma tack f space x : alpha_7) = exists alpha_9. lr(( mat(delim: #none, align: #left,
    cg(Gamma tack f : alpha_9 -> alpha_7); cg(Gamma tack x : alpha_9)) ))
  = exists alpha_9. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_9 -> alpha_7; alpha_3 = alpha_9) ))
  equiv alpha_1 = alpha_3 -> alpha_7 = C_2
$
用如下规则在上下文之下应用这一化简：
#align(center, hl($C_1 equiv C_2 quad => quad cal(R)[C_1] equiv cal(R)[C_2]$))
我们得到：
$
  C equiv exists alpha_1 alpha_3 alpha_5 alpha_7 alpha_8. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_3 -> alpha_7;
    cg(Gamma tack f space y : alpha_8);
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_7 times alpha_8) ))
$
我们可以类似地化简右边的应用。
$
  C equiv exists alpha_1 alpha_3 alpha_5 alpha_7 alpha_8. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_3 -> alpha_7 quad and quad alpha_1 = alpha_5 -> alpha_8;
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_7 times alpha_8) ))
$
我们可以在 $alpha_1$ 处应用传递性和结构分解，并消去三个类型变量（$alpha_1$、$alpha_5$、$alpha_8$）：
$
  C & equiv exists alpha_1 alpha_3 alpha_5 alpha_7 alpha_8. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_3 -> alpha_7 quad and quad alpha_3 = alpha_5 quad and quad alpha_7 = alpha_8;
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_7 times alpha_8) )) \
  & equiv exists alpha_3 alpha_7. (alpha_0 = (alpha_3 -> alpha_7) -> alpha_3 -> alpha_3 -> alpha_7 times alpha_7)
$
（译注　原文此式末尾有一个多余的字符“$z$”，已删去。）现在我们得到了一个 #emph[solved form]。总结一下，我们检查了如下等价成立：
$
  cg(emptyset tack lambda f x y. (f space x, space f space y) : alpha_0) equiv exists alpha_3 alpha_7. ((alpha_3 -> alpha_7) -> alpha_3 -> alpha_3 -> alpha_7 times alpha_7 = alpha_0)
$
因此，$lambda f x y. (f space x, space f space y)$ 的 ground type 恰好具有如下形式：
$ (gt_3 -> gt_7) -> gt_3 -> gt_3 -> gt_7 times gt_7 $
换句话说，$(alpha_3 -> alpha_7) -> alpha_3 -> alpha_3 -> alpha_7 times alpha_7$ 是
$lambda f x y. (f space x, space f space y)$ 的一个_主类型_。

语言 #sf[OCaml] 实现了这一类型推断算法的一种形式：
```ocaml
# fun f x y -> (f x, f y);;
- : ('a -> 'b) -> 'a -> 'a -> 'b * 'b = <fun>
```
#sf[Standard ML] 和 #sf[Haskell] 也使用这一技术。

在简单类型 $lambda$-演算中，类型推断对_开_项同样有效。例如，项 $lambda x y. (f space x, space f space y)$ 有一个自由变量，即
$f$。类型推断问题是_构造_并_求解_约束 $cg(f : alpha_1 tack lambda x y. (f space x, space f space y) : alpha_2)$。这其实已经做过了……只有一点细微差别：$alpha_1$ 和 $alpha_2$ 现在是自由的，所以不能消去。

可以检验如下等价：
$
  cg(f : alpha_1 tack lambda x y. (f space x, space f space y) : alpha_2) equiv exists alpha_3 alpha_7. (alpha_1 = alpha_3 -> alpha_7 quad and quad alpha_2 = alpha_3 -> alpha_3 -> alpha_7 times alpha_7)
$
换句话说，$lambda x y. (f space x, space f space y)$ 的 ground typing 恰好具有如下形式：
$ ((f : gt_3 -> gt_7), space gt_3 -> gt_3 -> gt_7 times gt_7) $
回想一下，一个 typing 是由一个环境和一个类型组成的对。

=== 类型推断的可靠性与完备性

#definition(name: "Typing")[
  _一对 $(Gamma, tau)$ 是 $a$ 的一个 typing，当且仅当 $dom(Gamma) = fv(a)$ 且判断 $Gamma tack a : tau$ 有效。_
]

类型推断问题是判断一个项 $a$ 是否有 typing，并在有解时描述所有这样的 typings。

只要适当变换全域，问题就归结为寻找一个项的 #emph[ground typing]。（对每个类型变量引入一个零元类型构造子。于是扩展全域中的 ground typing 与原全域中的 typing 一一对应。）

#theorem(name: "可靠性与完备性")[
  $phi tack cg(Gamma tack a : tau)$ 当且仅当 $phi Gamma tack a : phi tau$。
]

换句话说，假定 $dom(Gamma) = fv(a)$，$phi$ 满足约束 $cg(Gamma tack a : tau)$ 当且仅当 $(phi Gamma, phi tau)$ 是 $a$ 的一个 ground typing。正向蕴涵是可靠性；逆向蕴涵是完备性。证明是对 $a$ 进行结构归纳。#h(1fr) #text(size: 0.8em)[（证明见第 #pref("proof-cg-sound") 页）]

#exercise(name: "推荐")[写出证明的细节。]

#corollary[
  令 $fv(a) = {x_1, dots, x_n}$，其中 $n >= 0$。令 $alpha_0, dots, alpha_n$ 为两两不同的类型变量。则 $a$ 的 ground typing 由
  $((x_i : phi alpha_i)_(i in 1..n), phi alpha_0)$ 描述，其中 $phi$ 取遍 $cg((x_i : alpha_i)_(i in 1..n) tack a : alpha_0)$ 的所有解。
]

#corollary[
  令 $fv(a) = emptyset$。则 $a$ 是良类型的，当且仅当 $exists alpha. cg(emptyset tack a : alpha) equiv tru$。
]

#fig(caption: [求解合一约束])[
  #let g(x) = text(fill: luma(140), x)
  $
    (exists macron(alpha). U_1) and U_2 & --> exists macron(alpha). (U_1 and U_2) && #h(4em) "（extrusion）" \
    & quad "若" macron(alpha) fresh U_2 \
    alpha = epsilon and alpha = epsilon' & --> alpha = epsilon = epsilon' && #h(4em) "（fusion）" \
    F space arrow(alpha) = F space g = epsilon & --> arrow(alpha) = g and F space arrow(alpha) = epsilon && #h(4em) "（decomposition）" \
    F space tau_1 space dots space tau_i space dots space tau_n = epsilon & --> exists alpha. (alpha = tau_i and F space tau_1 space dots space alpha space dots space tau_n = epsilon) && #h(4em) "（naming）" \
    & quad "若" tau_i "不是变量" and alpha fresh tau_1, dots, tau_n, epsilon \
    F space g = F' space g' = epsilon & --> fls && #h(4em) "（clash）" \
    & quad "若" F != F' \
    U & --> fls && #h(4em) "（occurs check）" \
    & quad "若" U "是循环的" \
    cal(U)[fls] & --> fls && #h(4em) "（error propag.）" \
    #g($alpha = alpha = epsilon$) & #g($--> alpha = epsilon$) && #h(4em) #g("（elim dupl.）") \
    #g($F space g$) & #g($--> tru$) && #h(4em) #g("（elim triv.）") \
    #g($U and tru$) & #g($--> U$) && #h(4em) #g("（elim true）")
  $
] <fig-unif>

=== 约束求解 <gloss-solved-form>

约束求解算法通常表述为一个（非确定性的）_约束重写规则_系统，它必须满足：归约保持意义，_即_ $C_1 --> C_2$ 蕴涵 $C_1 equiv C_2$；归约终止；并且每个范式要么是（字面上的）“#sf[false]”，要么是可满足的。范式称为 #emph[solved form]。

我们的约束是一阶项上的等式。它们可以用一阶合一求解。合一算法本身也可以描述为约束求解。不过，为了描述高效的算法，我们先扩展约束的语法，按照 Pottier 和 Rémy (2005, §10.6) 的做法，用 _multi-equation_ 取代普通的二元等式：
$ U ::= tru | fls | epsilon | U and U | exists macron(alpha). U $
multi-equation $epsilon$ 是类型的多重集。其解释由下式给出
#rules(rule($forall tau in epsilon, quad phi tau = gt$, $phi tack epsilon$))
也就是说，$phi$ 满足 $epsilon$ 当且仅当 $phi$ 把 $epsilon$ 的所有成员映射到同一个 ground type。

化简规则见#ref(<fig-unif>)。（详细表述参见 Pottier 和 Rémy (2005, §10.6)。）最后三条灰色规则是 administrative rules，用来消去重复项和平凡约束。

occurs check 定义如下：我们说 $alpha$（相对于 $U$）_支配_ $beta$，如果 $U$ 包含一个形如 $F space tau_1 dots beta dots tau_n = alpha = dots$
的 multi-equation。约束 $U$ 是_循环的_，当且仅当它的支配关系是循环的。循环约束是不可满足的：事实上，如果 $phi$ 满足 $U$ 且 $alpha$ 是一个循环的成员，那么 ground type $phi alpha$ 必定是它自身的真子项，矛盾。因此，occurs check 重写规则是保持意义的。

#emph[solved form] 要么是 #sf[false]，要么是 $exists macron(alpha). U$，其中 $U$ 是 multi-equation 的合取，每个 multi-equation 至多包含一个非变量项，没有两个 multi-equation 共享变量，并且支配关系是无环的。每个不是 #sf[false] 的 solved form 都是可满足的。事实上，通过对支配关系进行良基递归，很容易构造出一个解。

#[*说明*] 把合一算法看作重写规则系统，便于解释和推理。

在实践中，按照 Huet (1976) 的做法，一阶合一是在高效的_并查集_数据结构（Tarjan, 1975）之上实现的。其时间复杂度是拟线性的（_即_
额外因子按 Ackermann 函数的反函数增长）。

一阶项上的合一也可以在线性时间内完成，但算法更复杂、常数更大，实际表现反而不如拟线性时间算法。此外，拟线性时间算法在类型是正则树时同样适用——只需去掉 occurs check——而线性时间算法只适用于有限树，因此不能用于有等价递归类型时的类型推断。

#[*结束语*] 借助类型推断，_简洁_与_静态安全_可以兼得。此外，推断出的类型有时比程序员心中所想的_更一般_：类型推断有助于揭示意料之外的一般性。

== ML 的类型推断

#let sch(x) = $lr(⦇ #x ⦈)$
#let wo = sym.without
#let bin = $binom(phi, psi)$
#let kd = math.sans("def")
#let kl = math.sans("let")
#let ki = math.sans("in")
#let fresh-kw = math.sans("fresh")
#let List = math.sans("List")
Damas 和 Milner 类型系统的类型推断有两种可能的表述：一种是 Milner 的经典算法 $cal(W)$ 或 $cal(J)$（Milner, 1978），细节参见 Pottier 的旧讲义（Pottier, 2002, §3.3）；另一种是基于约束的表述（Pottier and Rémy, 2005）。我们偏爱后者，但先简要回顾前者。

=== Milner 的算法 $cal(J)$ <gloss-most-general-unifier>

Milner 的算法 $cal(J)$ 接受一对 $Gamma tack a$，产生一个类型 $tau$，并使用两个全局变量 $cal(V)$ 和 $theta$。变量 $cal(V)$ 保存着无限多个可供取用的_新鲜类型变量_；$theta$ 是一个（以类型代换类型变量的）_幂等代换_，初始为恒等代换。原语 #sf[fresh] 定义为：
$
  fresh-kw quad = quad sans("do") alpha in cal(V); quad sans("do") cal(V) <- cal(V) wo {alpha}; quad sans("return") alpha
$
算法 $cal(J)$ 以单子风格在#ref(<fig-algoj>) 中给出。该算法把等式的_生成_与_求解_混在一起。缺乏模块化带来若干弱点：证明更困难；正确性与效率的考虑没有清楚地分开（如果照字面实现，该算法在实践中是指数级的）；每添加一个语言构造都要重复处理等式求解；推广（例如引入子类型）也不容易。此外，算法 $cal(J)$ 使用的是_代换_，而不是_约束_。代换只是合一约束的 solved form 的一种近似表示。使用代换意味着使用 #emph[most general unifier]（MGU）、_复合_和
_限制_。使用约束意味着使用_等式_、_合取_和_存在量化_。

#fig(caption: [#sf[ML] 的类型推断算法])[
  #set align(left)
  $
    cal(J)(Gamma tack x) & = kl forall alpha_1 dots alpha_n. tau = Gamma(x) \
    & quad sans("do") alpha'_1, dots, alpha'_n = fresh-kw, dots, fresh-kw \
    & quad sans("return") [alpha_i |-> alpha'_i]_(i=1)^n (tau) quad #emph[– 取一个新鲜实例] \
    cal(J)(Gamma tack lambda x. a_1) & = sans("do") alpha = fresh-kw \
    & quad sans("do") tau_1 = cal(J)(Gamma; x : alpha tack a_1) \
    & quad sans("return") alpha -> tau_1 quad #emph[– 构成箭头类型] \
    cal(J)(Gamma tack a_1 space a_2) & = sans("do") tau_1 = cal(J)(Gamma tack a_1) \
    & quad sans("do") tau_2 = cal(J)(Gamma tack a_2) \
    & quad sans("do") alpha = fresh-kw \
    & quad sans("do") theta <- sans("mgu")(theta(tau_1) = theta(tau_2 -> alpha)) compose theta \
    & quad sans("return") alpha quad #emph[– 求解] tau_1 = tau_2 -> alpha \
    cal(J)(Gamma tack kl x = a_1 ki a_2) & = sans("do") tau_1 = cal(J)(Gamma tack a_1) \
    & quad kl sigma = forall wo ftv(theta(Gamma)). theta(tau_1) quad #emph[– 泛化] \
    & quad sans("return") cal(J)(Gamma; x : sigma tack a_2)
  $
  （$forall wo macron(alpha). tau$ 对_除_ $macron(alpha)$ _之外_的所有类型变量进行量化。）
] <fig-algoj>

=== 基于约束的 ML 类型推断 <gloss-ground-instance>

Damas 和 Milner 类型系统的类型推断比一阶合一稍多一些：还涉及类型模式的_泛化_和_实例化_。因此必须丰富约束语言。我们分两步进行：先在简单类型 $lambda$-演算之内给出约束语言的一个变体，再在这一变体的基础上引入多态。

如果让约束求解器而不是约束生成器来处理_环境的访问_和_构造_，会怎样？也就是说，约束的语法如下：
$ C ::= dots | x = tau | kd x : tau ki C $
其思想是这样解释约束，使如下等价律成立：
$ kd x : tau ki C quad equiv quad [x |-> tau] C $
#sf[def] 形式是一种_显式代换_形式。更确切地说，下面是约束的新解释。与之前一样，赋值 $phi$ 把类型变量 $alpha$ 映射到 ground type。此外，赋值 $psi$ 把项变量 $x$ 映射到 ground type。满足判断现在具有形式 $phi, psi tack C$。我们关心的新规则是：
#rules(
  rule($psi x = phi tau$, $phi, psi tack x = tau$),
  rule($phi, psi[x |-> phi tau] tack C$, $phi, psi tack kd x : tau ki C$),
)
（其余规则只需在前提和结论中传递同一个 $psi$。）约束生成变为从表达式 $a$ 和类型 $tau$ 到约束 $cg(a : tau)$ 的映射。不再需要参数 $Gamma$。约束生成定义在#ref(<fig-cg-def>) 中。

#theorem(name: "可靠性与完备性")[
  设 $fv(a) = dom(Gamma)$。则 $phi, phi Gamma tack cg(a : tau)$ 当且仅当 $phi Gamma tack a : phi tau$。
]

#fig(caption: [带程序变量的约束])[
  $
    cg(x : tau) & = x = tau \
    cg(lambda x. a : tau) & = exists alpha_1 alpha_2. (kd x : alpha_1 ki cg(a : alpha_2) and alpha_1 -> alpha_2 = tau) \
    & quad "若" alpha_1, alpha_2 fresh a, tau \
    cg(a_1 space a_2 : tau) & = exists alpha. (cg(a_1 : alpha -> tau) and cg(a_2 : alpha)) \
    & quad "若" alpha fresh a_1, a_2, tau
  $
] <fig-cg-def>

#corollary[
  设 $fv(a) = emptyset$。则 $a$ 是良类型的，当且仅当 $exists alpha. cg(a : alpha) equiv tru$。
]

这一变体表明，约束语言的设计有一定_自由度_：改变设计，可以把工作从约束生成器_转移_到约束求解器，或者反过来。

#[*丰富约束*] 为了允许多态，我们必须扩展约束的语法，使变量 $x$ 表示的不只是一个 ground type，而是#emph[一组 ground types]。

然而，不能把这些集合表示为类型模式 $forall macron(alpha). tau$，因为构造这种化简形式需要约束求解。为了避免把约束生成与约束求解混在一起，我们使用包含约束的类型模式，称为_约束类型模式_。_约束_和_约束类型模式_的语法为：
$
  C & ::= #text(fill: luma(140), $tau = tau | C and C | exists alpha. C$) | x prec.eq tau | sigma prec.eq tau | kd x : sigma ki C \
  sigma & ::= forall macron(alpha)[C]. tau
$
$x prec.eq tau$ 和 $sigma prec.eq tau$ 都是_实例化约束_。引入后一种形式是为了使语法在用约束类型模式代换变量时保持稳定。与之前一样，$kd x : sigma ki C$ 是一种_显式代换_形式。

其思想是这样解释约束，使如下等价律成立：
$
  kd x : sigma ki C equiv [x |-> sigma] C #h(4em)
  (forall macron(alpha)[C]. tau) prec.eq tau' equiv exists macron(alpha). (C and tau = tau') quad "若" macron(alpha) fresh tau'
$
利用这些定律，一个闭约束可以重写为一个合一约束（大小可能指数增长）。新的构造并没有增加多少表达力，它们增加的东西恰好足以让约束生成独立地表述。

约束的解释必须重新定义，因为环境 $psi$ 现在把程序变量映射到 ground type 的集合。环境 $phi$ 仍把类型变量映射到 ground type。因此，类型变量 $alpha$
仍表示一个 ground type。变量 $x$ 现在表示由 ground types 构成的一个_集合_。实例化约束被解释为_集合成员关系_。新形式约束的规则为：
#rules(
  rule($phi tau in psi x$, $phi, psi tack x prec.eq tau$),
  rule($phi tau in bin sigma$, $phi, psi tack sigma prec.eq tau$),
  rule($phi, psi[x |-> bin sigma] tack C$, $phi, psi tack kd x : sigma ki C$),
)
$forall macron(alpha)[C]. tau$ 在 $phi$ 和 $psi$ 下的解释，记作 $bin (forall macron(alpha)[C]. tau)$，是所有 $phi' tau$ 组成的集合，其中 $phi$ 和 $phi'$ 在 $macron(alpha)$ 之外一致，并且 $phi'$ 和 $psi$ 满足 $C$：
$
  bin (forall macron(alpha)[C]. tau) eq.delta {phi' tau | (phi' wo macron(alpha) = phi wo macron(alpha)) and (phi', psi tack C)}
$
若 $C$ 为空，则 $bin (forall macron(alpha)[C]. tau)$ 是 ${(phi[macron(alpha) |-> overline(gt)]) tau}$（其中 $overline(gt)$ 取遍与 $macron(alpha)$ 等长的 ground type 序列）。若 $macron(alpha)$ 和 $C$ 都为空，则 $bin tau$ 是 $phi tau$。#footnote[译注　严格说来应为单元素集 ${phi tau}$，原文在这个特例中把单元素集简记为它的元素。]

例如，$forall alpha[exists beta. alpha = beta -> gamma]. alpha -> alpha$ 在 $phi$ 和 $psi$ 下的解释，是所有形如
$(t -> phi gamma) -> (t -> phi gamma)$ 的 ground type 的集合，其中 $t$ 取遍 ground type。这也是一个无约束类型模式
$forall beta. (beta -> gamma) -> (beta -> gamma)$ 的解释。事实上，这是一种普遍的情形：

#lemma[每个约束类型模式都等价于一个标准类型模式。#footnote[译注　这里须排除无解的情形。例如 $forall alpha[fls]. alpha$ 表示空集，而普通 ML 类型模式至少有一个 ground instance。]]

这一结果成立，是因为约束可以归约为合一约束，而合一约束要么无解，要么有主解。这是一个重要的性质，因为它意味着类型推断问题有主解，可定型的程序有主类型。对于更一般的约束（例如子类型约束），这一性质不成立。然而，这时可以把类型模式推广为约束类型模式，借此把若干可能的类型归并在一起，从而恢复类型推断的 principality：类型推断可以得到主_约束类型模式_。

注意，如果 $x$ 不在 $C$ 中自由出现，$kd x : sigma ki C$ 就等价于 $C$——无论 $sigma$ 中出现的约束是否可解。为了强制 $sigma$ 中的约束可解，我们使用 #sf[def] 构造的一个变体：
$ kl x : sigma ki C quad eq.delta quad kd x : sigma ki ((exists alpha. x prec.eq alpha) and C) $
展开形如 $forall macron(alpha)[C]. tau$ 的约束类型模式 $sigma$ 并化简，一个等价的定义是：
$
  kl x : forall macron(alpha)[C]. tau ki C' quad eq.delta quad exists macron(alpha). C and kd x : forall macron(alpha)[C]. tau ki C'
$
这等价于为 let 绑定直接提供如下解释：
#rules(rule($bin sigma != emptyset$, $phi, psi[x |-> bin sigma] tack C$,
  $phi, psi tack kl x : sigma ki C$))
#sf[ML] 的约束生成定义在#ref(<fig-cg-ml>) 中。缩写 $sch(a)$ 是 $a$ 的一个_主约束类型模式_：它的预期解释是 $a$ 所容许的所有 ground type 的集合。

#fig(caption: [ML 的约束生成])[
  #let g(x) = text(fill: luma(140), x)
  $
    cg(x : tau) & = x prec.eq tau \
    #g($cg(lambda x. a : tau)$) & #g($= exists alpha_1 alpha_2. (kd x : alpha_1 ki cg(a : alpha_2) and alpha_1 -> alpha_2 = tau)$) \
    & quad #g($"若" alpha_1, alpha_2 fresh a, tau$) \
    #g($cg(a_1 space a_2 : tau)$) & #g($= exists alpha. (cg(a_1 : alpha -> tau) and cg(a_2 : alpha))$) \
    & quad #g($"若" alpha fresh a_1, a_2, tau$) \
    cg(kl x = a_1 ki a_2 : tau) & = kl x : sch(a_1) ki cg(a_2 : tau) \
    sch(a) & = forall alpha[cg(a : alpha)]. alpha
  $
] <fig-cg-ml>

#lemma(name: "约束等价")[
  如下等价成立：
  #grid(columns: (auto, 1fr, auto, 1fr, auto), column-gutter: 1em, row-gutter: 0.6em,
    [(1)], align(right, $exists alpha. (cg(a : alpha) and alpha = tau)$), $equiv$, $cg(a : tau)$, [若 $alpha fresh tau$],
    [(2)], align(right, $sch(a) prec.eq tau$), $equiv$, $cg(a : tau)$, [],
    [(3)], align(right, $[x |-> sch(a_1)] cg(a_2 : tau)$), $equiv$, $cg([x |-> a_1] a_2 : tau)$, [])
]

#proof[
  (1) 通过对 $cg(a : tau)$ 的定义进行归纳；(2) 由 $sch(a)$ 的定义、实例化约束的展开和 (1)；(3) 通过对 $cg(a_2 : tau)$#footnote[译注　原文误作 $cg(a : tau)$。]进行归纳并使用 (2)。
]

另一个关键性质是，与 let 构造相关联的约束_等价于_与其 let-范式相关联的约束。

#lemma(name: "let 展开")[
  $cg(kl x = a_1 ki a_2 : tau) quad equiv quad cg(a_1; [x |-> a_1] a_2 : tau)$。
]

let 绑定的展开会终止，因为它可以看作在归约一族被标记为 let 绑定的可约式。得到的表达式没有 let 绑定，其约束也没有 def 约束。#footnote[译注　严格说来，按#ref(<fig-cg-def>)，$lambda$ 抽象仍会产生单态的 def 约束，展开消去的是多态的 let 约束。]因此，它的解释与简单类型 $lambda$-演算的约束相同。这给出了 #sf[ML] 的另一种规范：_一个闭程序在 #sf[ML] 中是良类型的，当且仅当它的
let 展开可以用简单类型定型。_

#sf[ML] 的约束生成仍然可以在线性时间和空间内完成。

#lemma[$cg(a : tau)$ 的大小关于 $a$ 和 $tau$ 的大小之和是线性的。]

可靠性与完备性的陈述形式不变，只是 $Gamma$ 现在包含 Damas-Milner 类型模式。由于 $Gamma$ 把变量绑定到类型模式，我们把 $phi(Gamma)$
定义为把 $binom(phi, emptyset)$ 逐点作用于 $Gamma$。

#theorem(name: "可靠性与完备性")[
  设 $fv(a) = dom(Gamma)$。则 $phi, phi Gamma tack cg(a : tau)$ 当且仅当 $phi Gamma tack a : phi tau$。
]

#[*要点*] 注意约束生成具有_线性复杂度_；约束生成与约束求解是_分离的_。因此约束适合于高效且模块化的实现。特别地，随着程序设计语言不断扩充，约束语言仍能保持_小巧_。

=== 约束求解示例

#let assoc = math.italic("assoc")
#let assocx = math.italic("assocx")
#let bl(x) = text(fill: blue, x)
作为贯穿本节的例子，设_初始环境_ $Gamma_0$ 代表 $assoc : forall alpha beta. alpha -> List (alpha times beta) -> beta$。也就是说，下面考虑的约束都隐式地包裹在上下文 $kd Gamma_0 ki [thin]$ 之中。令 $a$ 代表项：
$
  lambda x. lambda l_1. lambda l_2. kl assocx = assoc space x ki (assocx space l_1, assocx space l_2)
$
可以预料 _assocx_ 会得到一个多态类型模式，并在不同类型上被实例化两次。令 $Gamma$ 代表 $x : alpha_0; l_1 : alpha_1; l_2 : alpha_2$。那么约束 $cg(a : alpha)$ 在若干次小的化简之后为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall gamma_1 lr([ exists gamma_2. lr(( mat(delim: #none, align: #left, assoc prec.eq gamma_2 -> gamma_1; x prec.eq gamma_2) )) ]). gamma_1 ki;
    quad exists beta_1 beta_2. lr(( mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2)) ))) ))
$
约束求解可以看作利用_等价律_的_重写过程_。由于等价按构造是_同余_，可以在任意上下文中进行重写。例如，环境访问依据的是如下定律
$ kl x : sigma ki cal(R)[x prec.eq tau] quad equiv quad kl x : sigma ki cal(R)[sigma prec.eq tau] $
其中 $cal(R)$ 是一个不绑定 $x$ 的上下文。因此，在上下文 $kd Gamma_0; Gamma ki [thin]$ 之中，我们有如下等价：
$
  assoc prec.eq gamma_2 -> gamma_1 and x prec.eq gamma_2 quad equiv quad
  exists alpha beta. (alpha -> List (alpha times beta) -> beta = gamma_2 -> gamma_1) and alpha_0 = gamma_2
$
通过一阶合一，我们有如下化简序列：
$
  & exists gamma_2. (exists alpha beta. quad (alpha #bl($->$) List (alpha times beta) -> beta = gamma_2 #bl($->$) gamma_1) and alpha_0 = gamma_2) \
  equiv & exists gamma_2. (exists alpha beta. (#bl($alpha = gamma_2$) and List (alpha times beta) -> beta = gamma_1) and alpha_0 = gamma_2) \
  equiv & exists gamma_2. (exists beta. (List (gamma_2 times beta) -> beta = gamma_1) and #bl($alpha_0 = gamma_2$)) \
  equiv & exists beta. (List (alpha_0 times beta) -> beta = gamma_1)
$
因此，
$
  forall gamma_1 [exists gamma_2. (assoc prec.eq gamma_2 -> gamma_1 and x prec.eq gamma_2)]. gamma_1 & equiv forall gamma_1 [#bl($exists beta.$) (List (alpha_0 times beta) -> beta = gamma_1)]. gamma_1 \
  & equiv forall gamma_1 #bl($beta$) [List (alpha_0 times beta) -> beta = gamma_1]. gamma_1 \
  & equiv forall beta. List (alpha_0 times beta) -> beta
$
我们使用了规则：
#tagged([若 $beta fresh tau$], $forall alpha [exists beta. C]. tau equiv forall alpha beta [C]. tau$)
初始约束现在已化简为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall beta. List (alpha_0 times beta) -> beta ki;
    quad exists beta_1 beta_2. lr(( mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad #bl($exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2)$)) ))) ))
$
在 _assocx_ 的类型模式上花费的化简工作是值得的，因为接下来要_复制_化简后的类型模式。

子约束 $exists gamma_2. (#bl($assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2$))$（其中 $i in {1, 2}$）被重写为：
$
  & exists gamma_2. (exists beta. #bl($(List (alpha_0 times beta) -> beta = gamma_2 -> beta_i) and alpha_i = gamma_2$)) \
  equiv & exists beta. (#bl($List (alpha_0 times beta) -> beta = alpha_i -> beta_i$)) \
  equiv & exists beta. (List (alpha_0 times beta) = alpha_i and #bl($beta = beta_i$)) \
  equiv & List (alpha_0 times beta_i) = alpha_i
$

初始约束现在已化简为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki kl assocx : forall beta. List (alpha_0 times beta) -> beta ki exists beta_1 beta_2. lr(( mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, List (alpha_0 times beta_i) = alpha_i) ))) ))
$
现在可以去掉上下文 $kd Gamma ki kl assocx : dots ki [thin]$，因为它所作用的约束中已不含 $x$、$l_1$、$l_2$ 或 _assocx_ 的出现。约束变为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    exists #bl($beta_1 beta_2$). lr(( mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad List (alpha_0 times beta_i) = alpha_i) ))) ))
$
应用 extrusion 规则，将量词外提：
$
  exists alpha_0 alpha_1 alpha_2 beta #bl($beta_1 beta_2$). lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    beta = beta_1 times beta_2;
    forall i in {1, 2}\, quad List (alpha_0 times beta_i) = alpha_i) ))
$
最后，消去几个辅助变量：
$
  exists alpha_0 beta_1 beta_2. (alpha = alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2)
$
我们证明了约束之间的如下等价：
$
  kd Gamma_0 ki cg(a : alpha) quad equiv quad
  exists alpha_0 beta_1 beta_2. (alpha = alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2)
$
也就是说，$a$ 相对于 $Gamma_0$ 的_主类型模式_是
$
  sch(a) quad = quad forall alpha [cg(a : alpha)]. alpha quad equiv quad
  forall alpha_0 beta_1 beta_2. quad alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2
$
同样，约束求解可以用_小步重写系统_来解释；同样需要检查每一步都保持意义、系统是规范化的，并且每个范式要么是字面上的“#sf[false]”，要么是可满足的。

#[*重写策略*] 不同的约束求解_策略_在复杂度、错误解释等方面表现各异。约束求解的细节参见 Pottier 和 Rémy (2005)。在
#sf[Haskell] 的背景下，类型推断的另一种表述参见 Jones (1999b)。

所有合理的策略都会在展开 let 形式_之前_先化简 let 约束的左侧。这对应于算法 $cal(J)$ 中先计算主类型模式、再考察 let 构造的右侧。

#[*复杂度*] #sf[ML] 的类型推断是 DEXPTIME-完全的（Kfoury et al., 1990; Mairson, 1990），因此任何约束求解器都具有指数复杂度。这里假定类型以树的形式输出；如果允许以有向无环图（dag）而非树的形式返回类型，复杂度就是 EXPTIME-完全的。

当然，这是最坏情况复杂度，与“#sf[ML] 类型推断_在实践中表现良好_”这一观察并不矛盾。

事实上，这种良好表现可以用 McAllester (2003) 的结果来解释：在_类型大小有界_、let 形式的左嵌套深度有界的假设下，约束可以在线性时间内求解，如果允许递归类型，则在拟线性时间内求解。

#fig(caption: [用主约束类型模式进行约束生成])[
  $
    sch(x) & = forall alpha[x prec.eq alpha]. alpha \
    sch(lambda x. a) & = forall alpha_1 alpha_2 [kd x : alpha_2 ki sch(a) prec.eq alpha_1]. alpha_2 -> alpha_1 \
    & quad "若" alpha_1, alpha_2 fresh a \
    sch(a_1 space a_2) & = forall alpha_1 alpha_2 [sch(a_1) prec.eq alpha_2 -> alpha_1 and sch(a_2) prec.eq alpha_2]. alpha_1 \
    & quad "若" alpha_1, alpha_2 fresh a_1, a_2 \
    sch(kl x = a_1 ki a_2) & = forall alpha[kl x : sch(a_1) ki sch(a_2) prec.eq alpha]. alpha
  $
] <fig-cg-sch>

当类型的大小无界时，即使 let 绑定只向右嵌套，也可能达到最坏情况复杂度，Mairson 的原始例子便是如此：
```ocaml
let mairson =
  let f = fun x -> (x, x) in
  (* ... n times ... *)
  let f = fun x -> f (f x) in
  f (fun z -> z)
```
可以把这个项放进上下文 `let x = ... in ()` 的空位，以排除输出结果类型所花的时间。

然而，如果类型保持有界，这种 let 绑定的右嵌套就不成问题，因为每个 let 绑定的表达式在被复制之前都可以化简为一个有界大小的类型。

相反，在 let 绑定的左嵌套中，局部变量可能必须从内层绑定逐层外提到外围绑定，有时一直到根；当嵌套深度与程序大小成正比时，这会导致平方复杂度。

#[*主约束类型模式*] 在约束生成中，我们引入了主约束类型模式 $sch(a)$ 作为 $forall alpha[cg(a : alpha)]. alpha$ 的缩写。然而，利用
$cg(a : tau)$ 与 $sch(a) prec.eq tau$ 之间的等价，反过来也可以用主约束类型模式代替程序约束。这导出了#ref(<fig-cg-sch>) 所描述的约束生成的另一种表述。（与#ref(<fig-cg-ml>) 中的前一个定义比较。）

=== 类型重建 <gloss-principal>

类型推断不应只返回表达式的主类型；它还应进行类型重建，_即_把隐式类型的输入项 elaborate 为显式类型的项。

elaboration 得到的项不是唯一的，因为总可以加入冗余的类型抽象和类型应用。此外，局部的 let 绑定也可能使用非主的类型模式——即使最终类型是主类型。

例如，隐式类型的项 $kl x = lambda y. y ki x space 1$ 可以被显式定型为以下两者之一
$
  kl x : sans("int") -> sans("int") = lambda y : sans("int"). y ki x space 1 #h(3em)
  kl x : forall alpha. alpha -> alpha = Lambda alpha. lambda y : alpha. y ki x space sans("int") space 1
$
（译注　原文右式写作 $Lambda x. lambda x : sans("int"). x$，此处按文意改正。）哪一个更好？单态的项可以编译得更高效，因此去掉无用的多态可能有好处。

不过，通常推断的是更一般的显式类型项。给定具有相同类型擦除的显式类型项 $M$ 和 $M'$，如果 $M$ 中所有 let 绑定都被赋予了比 $M'$ 中更一般的类型模式，我们就说 $M$ 比 $M'$ _更一般_，_即_：
#block(inset: (left: 2em, right: 2em))[
  对于 $M$ 的任一分解 $C[kl x : sigma = M_1 ki M_2]$，$M'$ 都有相应的分解 $C'[kl x : sigma' = M'_1 ki M'_2]$，其中上下文 $C$ 与 $C'$ 的擦除相同，且 $sigma$ 比 $sigma'$ 更一般。
]
如果一个_类型重建_比同一项的任何其他类型重建都更一般，就称该重建为 #emph[principal]。_核心 ML_ 具有主类型重建。主类型推导可以在 §4.6.2 定义的规范形式中寻找。

给定各个被绑定的程序变量的类型模式及其实例化方式，规范形式的项就唯一确定了（允许调整类型抽象和类型应用的次序）。求解时，可以用原始约束跟踪这些信息。绑定约束 $kd x : sigma ki C$ 及其导出形式 $kl x : sigma ki C$#footnote[译注　原文误作 $kd x : C ki C$ 与 $kl x : C ki C$。]，连同实例化约束 $x prec.eq tau$，在求解后也予以保留。我们称之为 #emph[persistent constraint]，并相应地限制约束的等价：不允许去掉 persistent constraint，也不允许把它们外提。

用于约束求解的重写规则可以很容易地修改为保留 persistent constraint——从而保持受限的等价概念。于是，约束的绑定结构在化简过程中保持不变，并与它所来自的表达式的绑定结构同构。（这类结点实际上可以用原始表达式中的相应结点来标注。）

在实践中，如果某个 persistent constraint 的结点在正常求解中本可以去掉，就把它标记为 #emph[resolved]——这样求解时就不必再考虑它。例如，我们使用规则
$
  kd x : sigma ki cal(R)[x prec.eq tau] quad equiv quad kd x : sigma ki cal(R)[#bl($x prec.eq tau$) and sigma prec.eq tau]
$
来进行环境访问，其中原始约束 #bl($x prec.eq tau$) 被保留并标记为 resolved，而不是去掉。类似地，只要 $x$ 只在 $C$ 中可去除的约束里自由出现，约束 $kd x : sigma ki C$ 可以被标记为 resolved，我们写作 #bl($kd x : sigma ki$) $C$。约束的 resolved form 是一个等价的 persistent constraint，使得去掉所有 persistent 结点后得到一个处于 solved form 的等价约束。

例如，沿用上一节的例子和记号，我们来找一个项 $M$，其擦除 $a$ 定义为：
$
  lambda x. lambda l_1. lambda l_2. kl assocx = assoc space x ki (assocx space l_1, assocx space l_2)
$
主类型模式 $sch(a)$ 按定义为：
$
  forall alpha lr([ exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall gamma_1 lr([ exists gamma_2. lr(( mat(delim: #none, align: #left, assoc prec.eq gamma_2 -> gamma_1; x prec.eq gamma_2) )) ]). gamma_1 ki;
    quad exists beta_1 beta_2. lr(( mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2)) ))) )) ]). alpha
$
由于 $x : alpha_0$ 在 $Gamma$ 中（译注　原文误作 $alpha_9$），内层约束可以如下求解：
$
  & exists gamma_2. (assoc prec.eq gamma_2 -> gamma_1 and x prec.eq gamma_2) \
  equiv & exists gamma_2. (assoc prec.eq gamma_2 -> gamma_1 and #bl($x prec.eq gamma_2$) and alpha_0 prec.eq gamma_2) quad equiv quad assoc prec.eq alpha_0 -> gamma_1 and #bl($x prec.eq alpha_0$)
$
另一个实例化可以类似地求解，得到等价的约束：
$
  & #bl($assoc prec.eq alpha_0 -> gamma_1$) and forall alpha beta. alpha -> List (alpha times beta) -> beta prec.eq alpha_0 -> gamma_1 and #bl($x prec.eq alpha_0$) \
  equiv & #bl($assoc prec.eq alpha_0 -> gamma_1$) and exists alpha beta. (alpha = alpha_0 and List (alpha times beta) -> beta = gamma_1) and #bl($x prec.eq alpha_0$) \
  equiv & exists beta. (#bl($assoc prec.eq alpha_0 -> List (alpha_0 times beta) -> beta$) and List (alpha_0 times beta) -> beta = gamma_1 and #bl($x prec.eq alpha_0$))
$
因此，_assocx_ 的类型模式等价于
$
  forall beta [#bl($assoc prec.eq alpha_0 -> List (alpha_0 times beta) -> beta$) and #bl($x prec.eq alpha_0$)]. List (alpha_0 times beta) -> beta
$
而 $sch(a)$ 等价于：
$
  forall alpha lr([ exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall beta lr([ #bl($assoc prec.eq alpha_0 -> List (alpha_0 times beta) -> beta$) and #bl($x prec.eq alpha_0$) ]).;
    quad quad quad List (alpha_0 times beta) -> beta ki;
    quad exists beta_1 beta_2. lr(( mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2)) ))) )) ]). alpha
$
以类似的方式化简其余的实例化约束，我们最终得到 $sch(a)$ 的如下类型模式，它已是 resolved form：
$
  forall alpha_0 beta_1 beta_2 lr([ mat(delim: #none, align: #left,
    #bl($kd Gamma ki$) ;
    quad #bl($kl assocx :$) forall gamma lr([ mat(delim: #none, align: #left, #bl($assoc prec.eq alpha_0 -> List (alpha_0 times gamma) -> gamma$) ; #bl($x prec.eq alpha_0$)) ]). List (alpha_0 times gamma) -> gamma #bl($ki$) ;
    quad forall i in {1, 2}\, quad #bl($assocx prec.eq List (alpha_0 times beta_i) -> beta_i$) and #bl($l_i prec.eq List (alpha_0 times beta_i)$)) ]). \
  alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2
$
这是一个 resolved form，由此可以构造 $a$ 的 elaboration：
$
  & #bl($Lambda alpha_0 beta_1 beta_2.$) lambda x : #bl($alpha_0$). lambda l_1 : #bl($List (alpha_0 times beta_1)$). lambda l_2 : #bl($List (alpha_0 times beta_2)$). \
  & quad kl assocx = #bl($Lambda gamma.$) assoc space #bl($alpha_0 space gamma$) space x ki (assocx space #bl($beta_1$) space l_1, assocx space #bl($beta_2$) space l_2)
$
处于 resolved form 的约束中的相应类型模式决定了类型抽象所绑定的变量。例如，let 绑定变量 _assocx_ 对应的类型抽象绑定 $gamma$，顶层的类型抽象绑定 $alpha_0$、$beta_1$ 和 $beta_2$。抽象上的类型标注由 $Gamma$ 决定，这里它包含
$x : alpha_0; l_1 : List (alpha_0 times beta_1); l_2 : List (alpha_0 times beta_2)$。#footnote[译注　原文在这段推导中有几处混写了 _assoc_ 与 _assocx_、$a$ 与 $a_1$，以及 $alpha_i$ 与 $beta_i$（例如顶层类型抽象写作 $alpha_0 alpha_1 beta_2$，$Gamma$ 中写作 $l_1 : List (alpha_0 times alpha_1); l_2 : List (alpha_0 times alpha_2)$）。这里按起始项和最终类型统一记号，统一为 $alpha_0 beta_1 beta_2$。]类型应用通过查看处于 resolved form 的约束中相应的类型实例化在局部推断。例如，我们从约束中读出 _assocx_ 是以类型模式 $forall gamma. List (alpha_0 times gamma) -> gamma$ let 绑定的（我们去掉了已求解、等价于 #sf[true] 的约束），并且它的第 $i$ 次出现以类型 $List (alpha_0 times beta_i) -> beta_i$ 使用。把前者与后者匹配，得到代换 $gamma |-> beta_i$。因此，_assocx_ 的第 $i$ 次出现以 $beta_i$ 为类型实参。

#[*模块化的类型重建*] 这种方法的一个缺点是，类型重建机制还依赖于记录_程序定型_过程的约束，单靠_类型_约束不够，因此关注点没有清晰地分离。要实现模块化，可以逐个处理语言构造，分别规定如何生成约束，以及在约束求解后如何构造它的 elaboration。详见 Pottier (2014)。

#[*主类型重建*] 注意，尽管约束框架保证推断出主类型（因为它把原始约束变换为_等价约束_），却不保证重建结果也是 principal。事实上，在约束
$exists alpha. C$ 中，由存在量词绑定的类型变量 $alpha$ 可以被实例化为满足约束 $C$ 的_任何_类型，而不一定是最一般的那个。

然而有趣的是，约束求解的默认_策略_总是_返回主类型重建_：尽管规范允许，变量却从不被任意实例化。

#exercise(id: "minimal-deriv", name: "极小推导")[
  反过来，人们也许会寻找不那么一般的类型推导，让每个 let 绑定都尽可能特化。这样的推导存在吗？其实不一定：有的例子有两个极小且不可比较的类型重建，还有的例子有越来越小的类型重建却没有最小的。找出这两类例子。
]

#exercise(id: "closed-types", name: "闭类型")[
  解释为什么 ML 模块与值限制结合会破坏主类型性质：即，存在可定型但没有主类型的程序。提示：ML 模块的 ML 签名必须是闭的。
]

== 类型标注

Damas 和 Milner 的类型系统具有_主类型_：至少在核心语言中，不需要任何类型信息。这非常轻便，但有点极端：有时写下类型、把它们当作
_由机器检查的文档_是有用的。因此，我们允许程序员用类型_标注_项：
$ a ::= dots | (a : tau) $
定型和约束生成是显然的：
#rules(
  rule(name: "Annot", $Gamma tack a : tau$, $Gamma tack (a : tau) : tau$),
  $cg((a : tau) : tau') = cg(a : tau) and tau = tau'$,
)
类型标注在运行之前被_擦除_，因此操作语义不受影响。特别地，它仍然是类型擦除的。

注意这里的标注并不能让更多的项通过类型检查，因为擦除类型标注保持良类型性：事实上，约束 $cg((a : tau) : tau')$ _蕴涵_约束 $cg(a : tau')$。也就是说，就类型推断而言，_类型标注只起限制作用_：它们可能导致较不一般的主类型，甚至导致类型错误。例如，$lambda x. x$ 具有主类型模式 $forall alpha. alpha -> alpha$，而 $(lambda x. x : sans("int") -> sans("int"))$ 具有主类型模式 $sans("int") -> sans("int")$，$(lambda x. x : sans("int") -> sans("bool"))$ 则是类型错误的。

=== 类型变量的显式绑定

对于类型标注中的类型变量，我们必须小心，例如：
$
  (lambda x. x : alpha -> alpha) #h(3em) (lambda x. x + 1 : alpha -> alpha) #h(3em)
  kl f = (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true"))
$
这有意义吗？如果有，是什么意思？简短的回答是_它没有任何意义，因为 $alpha$ 是未绑定的。_“不存在所谓的自由变量”（Alan Perlis）。要回答得更完整，就必须指明变量以_何种方式_、在_何处_被绑定。

$alpha$ _如何_被绑定？如果 $alpha$ 是_存在_绑定的，或称_灵活的_，那么 $(lambda x. x : alpha -> alpha)$ 和
$(lambda x. x + 1 : alpha -> alpha)$ 都应当是良类型的。如果它是_全称_绑定的，或称_刚性的_，那么只有前者应当是良类型的。

$alpha$ 在_哪里_被绑定？如果 $alpha$ 在这个 let 绑定的_定义表达式内部_被绑定，那么
$kl f = (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true"))$ 应当是良类型的。另一方面，如果 $alpha$ 在整个 let 表达式_之外_被绑定，那么这段代码应当是类型错误的，因为找不到一个 ground type 赋给 $alpha$，使 $f$ 的两次调用都能通过类型检查。#footnote[译注　原文仅作“since no single ground value of $alpha$ is suitable”（因为 $alpha$ 没有哪一个取值能同时满足两次调用的要求），此处稍作展开译出。]

程序员应当_显式绑定_类型变量。我们把表达式的语法扩展如下：
$ a ::= dots | exists macron(alpha). a | forall macron(alpha). a $
现在，类型标注 $(a : tau)$ 包含自由类型变量就有意义了——只要这些类型变量已在某个外围项中引入。

由于项现在可以包含自由类型变量，某些附加条件必须更新（例如 #rule-name("Gen") 中的 $macron(alpha) fresh Gamma, a$）。新的（以及更新后的）类型规则如下：
#rules(
  rule(name: "Exists", $Gamma tack [arrow(alpha) |-> g] a : tau$, $Gamma tack exists macron(alpha). a : tau$),
  rule(name: "Forall", $Gamma tack a : tau$, $macron(alpha) fresh Gamma$,
    $Gamma tack forall macron(alpha). a : forall macron(alpha). tau$),
  $lr(( #rule(name: "Gen", $Gamma tack a : tau$, $macron(alpha) fresh Gamma, a$, $Gamma tack a : forall macron(alpha). tau$) ))$,
)
与类型标注一样，类型变量的引入在运行之前被擦除。

#exercise[
  定义隐式类型项的擦除，并证明良类型项的擦除是良类型的。据此证明，在 #sf[ML] 中加入允许显式引入类型变量的类型标注后，类型系统仍然可靠。
]

存在形式的约束生成是直接的：
#tagged([若 $macron(alpha) fresh tau$], $cg((exists macron(alpha). a) : tau) = exists macron(alpha). cg(a : tau)$)
$a$ 内部的类型标注包含 $macron(alpha)$ 的自由出现。因此，约束 $cg(a : tau)$ 也包含这些出现，它们被存在量词所绑定。

例如，表达式 $lambda x_1. lambda x_2. exists alpha. ((x_1 : alpha), (x_2 : alpha))$ 具有主类型模式
$forall alpha. alpha -> alpha -> alpha times alpha$。事实上，生成的约束具有形式
$exists alpha. (cg(x_1 : alpha) and cg(x_2 : alpha) and dots)$，它要求 $x_1$ 和 $x_2$ 具有_同一个_尚未指定的类型。

也许令人意外，全称情形的约束生成更难。一个项 $a$ 具有类型模式，比如 $forall alpha. alpha -> alpha$，当且仅当 $a$ _对 $alpha$ 的每个实例_都具有类型 $alpha -> alpha$，或者等价地，对一个抽象的 $alpha$ 具有该类型。为了用约束表达这一点，我们在约束语言中引入_全称量化_：
$ C ::= dots | forall alpha. C $
其解释符合预期：
#rules(rule($forall gt, quad phi[alpha |-> gt], psi tack C$, $phi, psi tack forall alpha. C$))
（为了求解这些约束，我们将使用合一算法的一个扩展，称为混合前缀下的合一——见 §9.4.3。）

当多态由程序员_要求_、而不是由系统_推断_时，就需要约束中的全称量化。全称形式的约束生成有些微妙，朴素的定义_行不通_：
#tagged(text(fill: blue, style: "italic")[错误！],
  $cg(forall macron(alpha). a : tau) = forall macron(alpha). cg(a : tau) #h(3em) "若" macron(alpha) fresh tau$)
这要求 $tau$ 同时等于 $macron(alpha)$ 变化时 $a$ 所取的_所有_类型。例如，用这个错误的定义，会有：
$
  & cg(forall alpha. (lambda x. x : alpha -> alpha) : sans("int") -> sans("int")) \
  = & forall alpha. cg((lambda x. x : alpha -> alpha) : sans("int") -> sans("int")) \
  equiv & forall alpha. (cg(lambda x. x : alpha -> alpha) and alpha = sans("int")) quad equiv quad forall alpha. (tru and alpha = sans("int")) quad equiv quad fls
$
一个正确的定义是：#footnote[译注　原文此式写作 $cg(forall macron(alpha). a : tau) = forall macron(alpha). exists gamma. cg(a : gamma) and exists macron(alpha). cg(a : tau)$，未加括号；此处补出括号以标明量词的辖域。]
$ cg(forall macron(alpha). a : tau) = (forall macron(alpha). exists gamma. cg(a : gamma)) and (exists macron(alpha). cg(a : tau)) $
这要求 $a$ 对 $macron(alpha)$ 的_所有_实例都是良类型的，并要求 $tau$ 在 $macron(alpha)$ 的_某个_实例下是 $a$ 的一个有效类型。

然而，这一定义复制了项 $a$，可能导致指数复杂度。幸运的是，只需对约束语言稍作扩展就能避免这一点（Pottier and Rémy,
2003, p. 112）。扩展后的约束生成规则如下：
$ cg(forall macron(alpha). a : tau) = kl x : forall arrow(alpha), beta [#bl($cg(a : beta)$)]. beta ki x prec.eq tau $
其中新的约束形式满足如下等价：
$
  kl x : forall arrow(alpha), arrow(beta) [#bl($C_1$)]. tau ki C_2 equiv forall arrow(alpha). exists arrow(beta). #bl($C_1$) and kd x : forall arrow(alpha), arrow(beta) [#bl($C_1$)]. tau ki C_2
$
用_类型模式_（而不只是类型）来标注项，现在只是语法糖：
#tagged([若 $macron(alpha) fresh a$], $(a : forall macron(alpha). tau) quad eq.delta quad forall macron(alpha). (a : tau)$)
在这种特殊情况下，约束生成实际上更简单：#footnote[译注　原文此式写作 $cg((a : forall macron(alpha). tau) : tau') equiv forall macron(alpha). cg(a : tau) and (forall macron(alpha). tau) prec.eq tau'$，未加括号；此处补出括号以标明量词的辖域。]
$
  cg((a : forall macron(alpha). tau) : tau') quad equiv quad (forall macron(alpha). cg(a : tau)) and (forall macron(alpha). tau) prec.eq tau'
$

#exercise[检验这一等价。]

#[*例*] 考虑如下两个例子：
#grid(columns: (1fr, 1fr), column-gutter: 1em,
$
  & cg((exists alpha. (lambda x. x + 1 : alpha -> alpha)) : sans("int") -> sans("int")) \
  equiv & exists alpha. cg((lambda x. x + 1 : alpha -> alpha) : sans("int") -> sans("int")) \
  equiv & exists alpha. (alpha = sans("int")) \
  equiv & tru
$,
$
  & cg((forall alpha. (lambda x. x + 1 : alpha -> alpha)) : sans("int") -> sans("int")) \
  forces & forall alpha. exists gamma. cg((lambda x. x + 1 : alpha -> alpha) : gamma) \
  equiv & forall alpha. exists gamma. (alpha = sans("int") and alpha -> alpha = gamma) \
  equiv & forall alpha. alpha = sans("int") \
  equiv & fls
$)
左边的例子是良类型的：系统_推断出_ $alpha$ 必须是 #sf[int]。由于 $alpha$ 是局部类型变量，它不出现在最终约束中。右边的例子是类型错误的：系统_检查_ $alpha$ 是否被抽象地使用，而这里并非如此，因为代码隐含地假定 $alpha$ 是 #sf[int]。相比之下，下面的例子是良类型的：
$
  & cg((forall alpha. (lambda x. x : alpha -> alpha)) : sans("int") -> sans("int")) \
  = & forall alpha. exists gamma. cg((lambda x. x : alpha -> alpha) : gamma) and exists alpha. cg((lambda x. x : alpha -> alpha) : sans("int") -> sans("int")) \
  equiv & forall alpha. exists gamma. alpha -> alpha = gamma and exists alpha. alpha = sans("int") \
  equiv & tru
$
系统_检查_ $alpha$ 是否被抽象地使用，这里确实如此。它还检查：$alpha$ 适当实例化后，代码具有预期的类型
$sans("int") -> sans("int")$。

接下来的两个例子很相似，说明了存在变量的作用域的重要性。在第一个例子中，变量 $alpha$ 在 let 构造_之外_绑定：
$
  & cg(exists alpha. (kl f = (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true"))) : gamma) \
  equiv & exists alpha. (kl f : alpha -> alpha ki exists gamma_1 gamma_2. (f prec.eq sans("int") -> gamma_1 and f prec.eq sans("bool") -> gamma_2 and gamma_1 times gamma_2 = gamma)) \
  equiv & exists alpha gamma_1 gamma_2. (alpha -> alpha = sans("int") -> gamma_1 and alpha -> alpha = sans("bool") -> gamma_2 and gamma_1 times gamma_2 = gamma) \
  forces & exists alpha. (alpha = sans("int") and alpha = sans("bool")) \
  equiv & fls
$
此时 $f$ 获得单态类型 $alpha -> alpha$，例子是类型错误的。在另一个例子中，$alpha$ 在 let 构造_之内_被绑定：
$
  & cg(kl f = exists alpha. (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true")) : gamma) \
  equiv & kl f : forall beta [exists alpha. (alpha -> alpha = beta)]. beta ki exists gamma_1 gamma_2. (f prec.eq sans("int") -> gamma_1 and f prec.eq sans("bool") -> gamma_2 and gamma_1 times gamma_2 = gamma) \
  equiv & kl f : forall alpha. alpha -> alpha ki exists gamma_1 gamma_2. (dots) \
  equiv & exists gamma_1 gamma_2. (sans("int") = gamma_1 and sans("bool") = gamma_2 and gamma_1 times gamma_2 = gamma) \
  equiv & sans("int") times sans("bool") = gamma
$
这里，项 $exists alpha. (lambda x. x : alpha -> alpha)$ 与 $lambda x. x$ 具有相同的主类型模式，即 $forall alpha. alpha -> alpha$，这正是
$f$ 所获得的类型模式。

#[*现实世界中的类型标注*] 由于历史原因，#sf[OCaml] 中的类型变量不是显式绑定的。（事后看来，这是_糟糕的_设计！）它们隐式地在最近的外围顶层 let 构造处被_存在_绑定。在 Standard ML 中，类型变量隐式地在最近的外围顶层 let 构造处被_全称_绑定。在 Glasgow #sf[Haskell] 中，类型变量隐式地在模式内部被存在绑定：_“模式类型签名会把签名中出现的、尚未在作用域中的任何自由类型变量引入作用域”_ (Peyton Jones and Shields, 2004)。借助约束，可以统一地理解这些不同的设计选择。

=== 多态递归 <gloss-semi-unification>

回顾下面的递归函数类型规则 #rule-name("FixAbs")，它导出递归定义的类型规则 #rule-name("LetRec")：
#rules(
  rule(name: "FixAbs", $Gamma, f : tau tack lambda x. a : tau$, $Gamma tack mu f. lambda x. a : tau$),
  rule(name: "LetRec", $Gamma, f : #bl($tau_1$) tack lambda x. a_1 : tau_1$,
    $macron(alpha) fresh Gamma, a_1$, $Gamma, f : #bl($forall macron(alpha). tau_1$) tack a_2 : tau_2$,
    $Gamma tack kl sans("rec") f space x = a_1 ki a_2 : tau_2$),
)
这些规则要求 $f$ 在递归定义内部（即在 $lambda x. a_1$ 内部）的出现具有_单态类型_。这在类型推断上也是可见的，因为如下两个约束是等价的：
$
  cg(kl sans("rec") f space x = a_1 ki a_2 : tau) quad equiv quad
  kl f : forall alpha beta [#bl($kl f : alpha -> beta; x : alpha ki cg(a_1 : beta)$)]. alpha -> beta ki cg(a_2 : tau)
$
在右侧，$a_1$ 内 $f$ 的所有出现都具有相同的类型 $alpha -> beta$。这在某些情况下会出问题，尤其是定义_嵌套代数数据类型_上的函数时（Bird and Meertens, 1998; Okasaki, 1999）。

解决办法是引入_多态递归_，即允许由 $mu$ 绑定的变量获得多态类型模式，类型规则如下：
#rules(
  rule(name: "FixAbsPoly", $Gamma, f : #bl($sigma$) tack lambda x. a : #bl($sigma$)$,
    $Gamma tack mu f. lambda x. a : #bl($sigma$)$),
  rule(name: "LetRecPoly", $Gamma, f : #bl($sigma$) tack lambda x. a_1 : #bl($sigma$)$,
    $Gamma, f : #bl($sigma$) tack a_2 : tau$, $Gamma tack kl sans("rec") f space x = a_1 ki a_2 : tau$),
)
#sf[ML] 的这一扩展源自 Mycroft (1984)。

在 System #sf[F] 中，这一问题根本不存在，无须扩展。多态递归在一定程度上改变了 Damas 和 Milner 的类型系统。现在，由 _let 绑定_的变量和由 _$mu$ 绑定_的变量都可以获得多态类型模式。把程序归约为 let-范式后，其可定型性与简单类型 $lambda$-演算中的可定型性已不再等价。这有两个显著的后果：某些
#sf[ML] 编译器 (Tolmach and Oliva, 1998; Cejtin et al., 2007) 所采用的_单态化_技术不再可行；此外，_类型推断_变得有问题！

带多态递归的 #sf[ML] 的类型推断是不可判定的 (Henglein, 1993)，它等价于不可判定的 #emph[semi-unification] 问题。然而，只要要求_强制性的类型标注_，存在多态递归时的类型推断就会变得简单。递归定义的语法和类型规则变为：
#rules(
  rule(name: "FixAbsPoly", $Gamma, f : sigma tack lambda x. a : sigma$,
    $Gamma tack mu(#bl($f : sigma$)). lambda x. a : sigma$),
  rule(name: "LetRecPoly", $Gamma, f : sigma tack lambda x. a_1 : sigma$, $Gamma, f : sigma tack a_2 : tau$,
    $Gamma tack kl sans("rec") #bl($(f : sigma)$) = lambda x. a_1 ki a_2 : tau$),
)
类型模式 $sigma$ 不再需要猜测。有了这一特性，与前面（§9.4 开头）所说的相反，#footnote[译注　原文作“contrary to what was said earlier (p. 177)”，此处把页码改为相应的章节位置。]_类型标注不只起限制作用_：有时它们是类型推断成功所必需的。约束生成规则变为：
$
  cg(kl sans("rec") (f : sigma) = lambda x. a_1 ki a_2 : tau) quad = quad
  kl f : sigma ki (cg(lambda x. a_1 : sigma) and cg(a_2 : tau))
$
显然 $f$ 在递归定义的_内部和外部_都获得类型模式 $sigma$。

=== 混合前缀下的合一

_混合前缀下的合一_是指同时有存在量词和全称量词时的合一。我们扩展基本的合一算法以支持全称量化。solved form 保持不变：全称量词总会被_消去_。

简言之，为了把 $forall macron(alpha). C$（其中 $C$ 本身是一个 solved form）归约为 solved form——细节见（Pottier and Rémy, 2003, p. 109）：
- 如果一个刚性变量被等同于一个构造类型，失败。\
  例如，$forall alpha. exists beta gamma. (alpha = beta -> gamma)$ 为假。
- 如果两个不同的刚性变量被等同，失败。#footnote[译注　原文作“If two rigid variables are equated”，未说“不同”；此处按文意补出（同一个刚性变量与自身相等显然不应失败）。]\
  例如，$forall alpha beta. (alpha = beta)$ 为假。
- 如果一个自由变量支配一个刚性变量，失败。\
  例如，$forall alpha. exists beta. (gamma = alpha -> beta)$ 为假。
- 否则，可以把 $C$ 分解为 $exists macron(beta). (C_1 and C_2)$，其中 $macron(alpha) macron(beta) fresh C_1$ 且
  $exists macron(beta). C_2 equiv tru$；在这种情况下，$forall macron(alpha). C$ 归约为 $C_1$。

  例如，$forall alpha. exists beta gamma_1 gamma_2. (beta = alpha -> gamma and gamma = gamma_1 -> gamma_2)$ 归约为 $exists gamma_1 gamma_2. (gamma = gamma_1 -> gamma_2)$。约束 $forall alpha. exists beta. (beta = alpha -> gamma)$ 等价于 $tru$。

#sf[OCaml] 实现了一种形式的混合前缀下的合一。如下 #sf[OCaml] 交互会话说明了这一点：
```ocaml
let module M : sig val id : 'a -> 'a end = struct let id x = x + 1 end in M.id
```
#text(fill: red, style: "italic")[Values do not match: val id : int → int\
is not included in val id : α → α]

这产生一个形如 $forall alpha. alpha = sans("int")$ 的约束，而下面的例子产生一个形如 $exists beta. forall alpha. alpha = beta$ 的约束：
```ocaml
let r = ref (fun x -> x) in
let module M : sig val id : 'a -> 'a end = struct let id = !r end in M.id;;
```
#text(fill: red, style: "italic")[Values do not match: val id : '\_a → '\_a\
is not included in val id : α → α]

== 等价递归类型与同构递归类型

#let unit = math.sans("unit")
单靠积类型和和类型无法描述_无界大小_的_数据结构_，例如列表和树。事实上，如果类型文法是 $tau ::= unit | tau times tau | tau + tau$，那么显然每个类型都只描述_有限_个值。对每个 $k$，长度至多为 $k$ 的列表的类型都可以用这个文法表达，但长度无界的列表的类型却不能：“一个列表要么为空，要么是一个元素与一个列表组成的对。”我们需要类似这样的东西：
$ List alpha quad #text(fill: blue, $diamond.small$) quad unit + alpha times List alpha $
但 #text(fill: blue, $diamond.small$) 代表什么？是_相等_，还是某种_同构_？

递归类型有两种标准方法，称为_等价递归_方法和_同构递归_方法。在等价递归方法中，递归类型_等于_其展开。在同构递归方法中，递归类型与其展开之间通过显式的_强制转换_相互转换。

=== 等价递归类型 <gloss-partial-occurs-check>

在等价递归方法中，通常的类型语法：
$ tau ::= alpha | F space g $
不再作归纳的解释，而是把类型解释为由这些类型构造子生成的_正则树_。如果需要，可以为递归类型使用_有限语法_：
$ tau ::= alpha | mu alpha. (F space g) $
我们不允许看似更一般的 $mu alpha. tau$，因为 $mu alpha. alpha$ 没有意义，而 $mu alpha. beta$ 或 $mu alpha. mu beta. tau$ 是无用的。如果我们写 $mu alpha. tau$，应当理解为 $tau$ 满足 #emph[contractive] 条件，即 $tau$ 的最外层是类型构造子应用。例如，元素类型为 $alpha$ 的列表的类型是：
$ mu beta. (unit + alpha times beta) $
这一语法中的每个类型都表示一个唯一的正则树，有时称为其_无限展开_。反过来，每个正则树都可以用这一记号表达（可能不止一种方式）。

如果在这一有限语法之上构建类型检查器，就必须能够_判定_两个类型是否_相等_，即是否具有相同的无限展开。

这可以高效地完成：既可以用判定两个确定有限自动机（DFA）是否等价的算法，也可以用合一。（后一种方法更简单、更快，并能扩展到类型推断问题。）

还可以证明 (Brandt and Henglein, 1998)，相等是由如下两条规则生成的最小同余：
#rules(
  rule(name: "Fold/Unfold", $mu alpha. tau = [alpha |-> mu alpha. tau] tau$),
  rule(name: "Uniqueness", $tau_1 = [alpha |-> tau_1] tau$, $tau_2 = [alpha |-> tau_2] tau$,
    $tau_1 = tau_2$),
)
在两条规则中，$tau$ 都必须满足 contractive 条件。不过，这一公理化并不直接导出判定相等的高效算法。存在等价递归类型时，不能再对类型进行结构归纳——不过_我们从未用过它_。$F space g_1 = F space g_2$ 蕴涵 $g_1 = g_2$ 仍然成立——这在我们的主体归约证明中用到了。$F_1 space g_1 = F_2 space g_2$
蕴涵 $F_1 = F_2$ 仍然成立——这在我们的进展性证明中用到了。因此，导出_类型可靠性_的推理不受影响。

#exercise[
  在 Coq 中证明简单类型 $lambda$-演算的类型可靠性。再把类型的语法从 `Inductive` 改为 `CoInductive`。
]

类型推断如何适应等价递归类型？约束的_语法_不变：它们仍是有限一阶类型之间的等式组，不含 $mu$。改变的是它们的_解释_：现在在正则树的全域中解释它们。因此，约束生成_不变_；约束求解只需 #emph[去掉 occurs check]。

#exercise[
  描述 solved form，并证明每个 solved form 要么是 #text(style: "normal")[#sf[false]]，要么是可满足的。
]

下面是一个计算列表长度的函数：
$
  mu(italic("length")). lambda x. sans("case") x sans("of") lambda(). 0 diamond.small lambda(y, z). 1 + italic("length") space z
$
类型推断产生_循环等式_ $beta = unit + alpha times beta$，其中 _length_ 的类型为 $beta -> sans("int")$。也就是说，_length_ 具有_主类型模式_：$forall alpha. (mu beta. unit + alpha times beta) -> sans("int")$，或者等价地，主约束类型模式：$forall alpha beta [beta = unit + alpha times beta]. beta -> sans("int")$。#footnote[译注　原式漏量化 $beta$。这里的模式同时量化元素类型 $alpha$ 和满足递归方程的列表类型 $beta$。下面的 OCaml 原例在 `length` 后多写了一个形参 `x`，这里也已删去。]刻画列表的循环等式并非由程序员给出，而是推断出来的。

#sf[OCaml] 在显式要求时支持等价递归类型。可以用 `ocaml -rectypes` 启动交互会话：
```ocaml
type ('a, 'b) sum = Left of 'a | Right of 'b
(* type ('a, 'b) sum = Left of 'a | Right of 'b *)
let rec length = function Left () -> 0 | Right (y, z) -> 1 + length z
(* val length : ((unit, 'b * 'a) sum as 'a) -> int = <fun> *)
```
注意 `-rectypes` 只是一个默认不开启的选项。等价递归类型简单而强大，但在实践中也许_表达力过强_。继续使用 `-rectypes` 选项：
```ocaml
let rec map f = function [] -> [] | y :: z -> map f y :: map f z
(* val map : 'a -> ('b list as 'b) -> ('c list as 'c) = <fun> *)
map (fun x -> x + 1) [ 1; 2 ]
(* This expression has type int but is used with type 'a list as 'a *)
map () [[]; [[]]]
(* - : 'a list as 'a = [[]; [[]]] *)
```
等价递归类型使这个荒谬版本的 map 也被接受，从而推迟了对程序员错误的发现。因此，#sf[OCaml] 类型检查器默认拒绝不经过对象类型或变体类型的类型循环。不过，在普通的 #sf[OCaml] 会话中（不使用 `-rectypes`），下面的代码仍被接受：
```ocaml
let f x = x#hello x;;
(* val f : (< hello : 'a -> 'b; .. > as 'a) -> 'b = <fun> *)
```
#sf[OCaml] 实现了一种在对象类型和变体类型处停止的 partial occurs check：只要每条无限路径都穿过一个对象类型或变体类型，就允许等价递归类型。

=== 同构递归类型

在同构递归方法中，允许用户通过（可能相互递归的）_声明_引入新的_类型构造子_ $D$：
$ D space arrow(alpha) approx tau #h(3em) ("其中" ftv(tau) subset.eq macron(alpha)) $
每个这样的声明都添加一个一元构造子 $sans("fold") D$ 和一个一元析构子 #bl($sans("unfold") D$)，具有如下类型和新的归约规则：
$
  sans("fold") D : forall macron(alpha). tau -> D space arrow(alpha) #h(3em)
  #bl($sans("unfold") D$) : forall macron(alpha). D space arrow(alpha) -> tau #h(3em)
  #bl($sans("unfold") D$) space (sans("fold") D space v) --> v
$
理想情况下，同构递归类型不应带来任何运行时开销。一种解决方案是把构造子和析构子编译掉，变成使用等价递归类型的目标语言。另一种解决方案是把同构递归类型看作等价递归类型的一种限制：源语言中没有等价递归类型，而是有两个语义均为恒等函数的一元析构子 $sans("fold") D$ 和
#bl($sans("unfold") D$)。主体归约在源语言中不成立，只在允许等价递归类型的完整语言中成立。#footnote[译注　原文此处写作 iso-recursive。把折叠或展开擦除为恒等函数，需要在目标语言中将递归类型与其展开视为相等。]析构子的应用也可以在编译期归约掉。

注意同构递归类型的表达力不如等价递归类型，因为没有与类型规则 #rule-name("Uniqueness") 相对应的机制。

例如，同构递归列表可以定义如下。一个参数化的同构递归列表类型是：$List alpha approx unit + alpha times List alpha$。空列表是：
#bl($sans("foldlist")$) $(sans("inj")_1 ()) : forall alpha. List alpha$。计算列表长度的函数是：
$
  mu(italic("length")). lambda italic("xs"). sans("case") (#bl($sans("unfold list")$) italic("xs")) sans("of") lambda(). 0 diamond.small lambda(x, italic("xs")). 1 + italic("length") space italic("xs") quad : quad forall alpha. List alpha -> sans("int")
$
_构造时折叠_，_析构时展开_。

在同构递归方法中，_类型保持有限。_类型 $List alpha$ 只是一个类型构造子对一个类型变量的应用。因此，_类型推断不受影响。_ occurs check 仍然保留。

=== 代数数据类型

_代数数据类型_把同构递归类型与带标签的结构化积类型、和类型结合起来。这消除了显式折叠和展开的_冗长_，以及数字下标的_脆弱性_和不便——取而代之的是使用具名的_记录字段_和_数据构造子_。例如，
$
  sans("foldlist") (sans("inj")_1 ()) quad "被替换为" quad italic("Nil") ()
$
代数数据类型构造子 $D$ 通过_记录类型_或_变体类型_定义引入：
$
  D space arrow(alpha) approx product_(ell in L) ell : tau_ell #h(5em) "或" #h(5em)
  D space arrow(alpha) approx sum_(ell in L) ell : tau_ell
$
集合 $L$ 是一个有限的记录标签或数据构造子集合 ${ell_1 dots ell_n}$，对给定的定义它是固定的。代数数据类型定义可以是相互递归的。

记录类型定义 $D space arrow(alpha) approx product_(ell in L) ell : tau_ell$ 引入一个 $n$ 元记录_构造子_和 $n$ 个一元记录_析构子_，具有如下类型：
$
  C & ::= dots | {ell_1 = dot, dots ell_n = dot} & #h(4em) d & ::= dots | (dot. ell_1) | dots | (dot. ell_n) \
  {ell_1 = dot, dots ell_n = dot} & : forall arrow(alpha). tau_(ell_1) -> dots tau_(ell_n) -> D space arrow(alpha) & dot. ell & : forall arrow(alpha). D space arrow(alpha) -> tau_ell
$
变体类型定义 $D space arrow(alpha) approx sum_(ell in L) ell : tau_ell$ 引入一元变体构造子和元数为 $n + 1$ 的变体析构子，具有如下类型：
$
  C ::= dots | (ell dot) #h(3em) d ::= dots | sans("case") dot sans("of") [ell_1 : dot diamond.small dots ell_n : dot] #h(3em) ell : forall arrow(alpha). tau_ell -> D space arrow(alpha) \
  sans("case") dot sans("of") [ell_1 : dot diamond.small dots ell_n : dot] : forall arrow(alpha) beta. D space arrow(alpha) -> (tau_(ell_1) -> beta) -> dots (tau_(ell_n) -> beta) -> beta
$
例如，列表的代数数据类型 $List alpha approx italic("Nil") : unit + italic("Cons") : alpha times List alpha$ 产生#footnote[译注　原文此处的列表析构子误留有一般形式中的省略号 $dots$，已删去。]：
$
  sans("case") dot sans("of") [italic("Nil") : dot diamond.small italic("Cons") : dot] & : quad forall alpha beta. List alpha -> (unit -> beta) -> ((alpha times List alpha) -> beta) -> beta \
  italic("Nil") & : quad forall alpha. unit -> List alpha \
  italic("Cons") & : quad forall alpha. (alpha times List alpha) -> List alpha
$
计算列表长度的函数是：
$
  mu(italic("length")). lambda x. sans("case") x sans("of") italic("Nil") : lambda(). 0 diamond.small italic("Cons") : lambda(y, z). 1 + italic("length") space z quad : quad forall alpha. List alpha -> sans("int")
$

#[*可变记录字段*] 在 #sf[OCaml] 中，记录字段可以声明为_可变的_。这为写入该字段引入一个额外的二元析构子：类型为
$forall arrow(alpha). D space arrow(alpha) -> tau_ell -> unit$ 的 $(dot. ell <- dot)$。#footnote[译注　原文这里把 $D$ 的参数写作 $g$，此处按记录类型定义改为 $arrow(alpha)$。]然而，这也使记录构造变成析构子，因为它完全应用时
_不是值_，而是分配一块存储并返回其位置。因此，根据值限制，这类表达式的类型不能泛化。

== #sf[HM(X)]

如果像 Odersky et al. (1999) 引入的语言 #sf[HM(X)] 那样，采用_基于约束的_类型系统规范，类型推断的可靠性与完备性其实更容易证明。

在 #sf[HM(X)] 中，判断具有形式 $C, Gamma tack a : tau$，称为带约束的类型判断。读作_在假设 $C$ 和类型环境 $Gamma$ 之下，程序 $a$ 具有类型 $tau$。_这里 $C$ 约束判断的自由类型变量，而 $Gamma$ 提供 $a$ 的自由程序变量的类型。约束 $C$ 取遍一阶类型约束——只是要求类型约束不含自由程序变量。#footnote[译注　原文此后还有半句“In a constrained typing judgment $C, Gamma tack a : tau$,”，句子不完整（原文到此中断），此处略去。]

#fig(caption: [HM(X) 的类型规则])[
  #rules(
    rule(name: "hm-Var", $sigma = Gamma(x)$, $C forces exists sigma$, $C, Gamma tack x : sigma$),
    rule(name: "hm-Abs", $C, (Gamma, x : tau_0) tack a : tau$, $C, Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "hm-App", $C, Gamma tack a_1 : tau_2 -> tau_1$, $C, Gamma tack a_2 : tau_2$,
      $C, Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "hm-Let", $C, Gamma tack a_1 : sigma$, $C, (Gamma, x : sigma) tack a_2 : tau$,
      $C, Gamma tack kl x = a_1 ki a_2 : tau$),
    rule(name: "hm-Gen", $C and C_0, Gamma tack a : tau$, $arrow(alpha) fresh C, Gamma$,
      $C and exists arrow(alpha). C_0, Gamma tack a : forall macron(alpha)[C_0]. tau$),
  )
  #rules(
    rule(name: "hm-Inst", $C, Gamma tack a : forall arrow(alpha)[C_0]. tau$, $C and C_0, Gamma tack a : tau$),
    rule(name: "hm-Sub", $C, Gamma tack a : tau_1$, $C forces tau_1 <= tau_2$, $C, Gamma tack a : tau_2$),
    rule(name: "hm-Exists", $C, Gamma tack a : tau$, $arrow(alpha) fresh Gamma, tau$,
      $exists arrow(alpha). C, Gamma tack a : tau$),
  )
] <fig-hmx>

#sf[HM(X)] 中的参数 #sf[X] 代表约束语言的逻辑。到目前为止，我们只考虑了带相等谓词的约束。不过，也可以把相等换成非对称的子类型谓词 $<=$，使约束语言更加丰富。

类型规则还用到约束之间的蕴涵谓词 $C forces C'$，它比约束等价更一般。蕴涵的定义符合预期：$C forces C'$ 当且仅当每个满足 $C$ 的 ground assignment 也满足 $C'$。

#sf[HM(X)] 的类型规则见#ref(<fig-hmx>)。此外，判断是在约束等价的意义下理解的。规则 #rule-name("hm-Var") 前提中的约束 $exists sigma$ 是
$exists macron(alpha). C_0$ 的缩写，其中 $sigma$ 是 $forall macron(alpha)[C_0]. tau$。有效判断是用这些类型规则可以推导的判断。在有效判断中，$C$ 可以是不可满足的。一个程序在环境 $Gamma$ 中是良类型的，如果它对某个 $tau$ 和某个_可满足的_约束 $C$ 有一个有效判断
$C, Gamma tack a : tau$。

当只考虑相等约束时，#sf[HM(=)] 实际上等价于 #sf[ML]：如果 $Gamma$ 和 $tau$ 只包含 Damas-Milner 类型模式，那么 $Gamma tack a : tau$ 在 #sf[ML] 中成立当且仅当 $tru, Gamma tack a : tau$ 在 #sf[HM(X)] 中成立。此外，如果 $C, Gamma tack a : tau$ 在 #sf[HM(X)] 中成立，且 $theta$ 是 $C$ 的一个幂等解，那么在 #sf[HM(X)] 中有 $tru, Gamma_theta tack a : tau_theta$，其中 $(dot)_theta$ 在把 #sf[HM(X)] 的类型模式翻译为 #sf[ML] 类型模式的同时施加代换 $theta$。#footnote[译注　本段中后几处原文写作 #sf[HM(X)]，在只考虑相等约束的上下文中即指 #sf[HM(=)]。]

与 #sf[ML] 一样，这些类型规则有等价的语法制导表述。不过，还可以利用约束中的程序变量更进一步，把约束 $C$（不含自由程序变量）和类型环境 $Gamma$ 合并为一个可能含有自由程序变量的单一约束 $C$。判断具有形式 $C tack a : tau$，其中 $C$ 约束类型变量，并为程序变量指派约束类型模式。这个类型系统称为 #sf[PCB(X)]，见#ref(<fig-pcbx>)#footnote[译注　原图 #rule-name("pcb-Abs") 的结论漏写了 $lambda x.$，这里依上面的恒等函数推导补出。]。它等价于 #sf[HM(X)]——精确的比较参见（Pottier and Rémy, 2005）。

作为 #sf[PCB(X)] 中推导的一个例子，令 $a$ 为 $kl y = lambda x. x ki y space y$：
#{
  set text(size: 0.88em)
  rules(rule(name: "Exists",
    rule(name: "Let",
      rule(name: "Fun", rule(name: "Var", $x prec.eq alpha tack x : alpha$),
        $kl x : alpha_0 ki x prec.eq alpha tack lambda x. x : alpha_0 -> alpha$),
      rule(name: "App",
        rule(name: "Var", $y prec.eq beta_2 -> beta_1 tack y : beta_2 -> beta_1$),
        rule(name: "Var", $y prec.eq beta_2 tack y : beta_2$),
        $y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 tack y space y : beta_1$),
      $C tack a : beta_1$),
    $exists beta_2. C tack a : beta_1$))
}
其中 $C$ 为
$ kl y : forall alpha alpha_0 [kl x : alpha_0 ki x prec.eq alpha]. alpha_0 -> alpha ki y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 $

#fig(caption: [PCB(X) 的类型规则])[
  #rules(
    rule(name: "pcb-Var", $C forces x prec.eq tau$, $C tack x : tau$),
    rule(name: "pcb-Abs", $C tack a : tau$, $kl x : tau_0 ki C tack lambda x. a : tau_0 -> tau$),
    rule(name: "pcb-App", $C_1 tack a_1 : tau_2 -> tau_1$, $C_2 tack a_2 : tau_2$,
      $C_1 and C_2 tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "pcb-Let", $C_1 tack a_1 : tau_1$, $C_2 tack a_2 : tau_2$,
      $kl x : forall cal(V)[C_1]. tau_1 ki C_2 tack kl x = a_1 ki a_2 : tau_2$),
    rule(name: "pcb-Sub", $C tack a : tau_1$, $C and tau_1 <= tau_2 tack a : tau_2$),
    rule(name: "pcb-Exists", $C tack a : tau$, $alpha fresh tau$, $exists alpha. C tack a : tau$),
  )
] <fig-pcbx>

约束 $exists beta_2. C$ 可以化简如下：
$
  exists beta_2. C & = exists beta_2. kl y : forall alpha alpha_0 [alpha_0 = alpha]. alpha_0 -> alpha ki y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 \
  & equiv exists beta_2. kl y : forall alpha. alpha -> alpha ki y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 \
  & equiv exists beta_2 alpha_1 alpha_2. quad alpha_1 -> alpha_1 = beta_2 -> beta_1 quad and quad alpha_2 -> alpha_2 = beta_2 \
  & equiv exists alpha. space beta_1 = alpha -> alpha
$
因此，我们也有 $exists alpha. space beta_1 = alpha -> alpha tack a : beta_1$。这是一个有效的判断。它的约束可满足，但并非对每个 $beta_1$ 都成立。#footnote[译注　原文称该判断“not a satisfiable one”，混淆了约束可满足（对某个赋值成立）与恒成立（等价于 $tru$）。令 $beta_1$ 取任一形如 $gt -> gt$ 的 ground type，该约束即有解。]然而，由规则 #rule-name("pcb-Sub") 和 #rule-name("pcb-Exists")，我们有 $exists beta_1. ((exists alpha. space beta_1 = alpha -> alpha) and beta_1 = beta -> beta) tack a : beta -> beta$（译注　原文漏掉了“$=$”和一个括号），它等价于 $tru tack a : beta -> beta$，既有效又对所有 $beta$ 恒成立（原文作“both valid and satisfiable”）。

#sf[ML] 的类型推断算法对 #sf[PCB(X)] 是可靠且完备的：
- _可靠性：_ $cg(a : tau) tack a : tau$。推断出的约束足以导出相应的类型判断。
- _完备性：_若 $C tack a : tau$，则 $C forces cg(a : tau)$。任何足以导出该类型判断的约束都蕴涵推断出的约束。

#[*注*] 我们对 #sf[HM(X)] 的介绍并不完整。#sf[HM(X)] 的较新表述另见 Skalka 和 Pottier (2002)，#sf[HM(X)] 若干变体的详细表述见 Pottier 和 Rémy (2005)。

我们对 #sf[ML] 类型可靠性的证明只适用于 #sf[HM(=)]。对于一般的逻辑 #sf[X]，只要满足“箭头类型构造子在子类型下对参数逆变”这一公理，就可以证明 #sf[HM(X)] 的类型可靠性。参见 Pottier 和 Rémy (2005)。

== System #sf[F] 中的类型重建

显式类型 System #sf[F] 中的类型检查很容易，不过实现中应用类型代换时必须仔细处理变量绑定和重命名。然而，正如我们所见，用完全显式的类型编程是不切实际的。

System #sf[F] 中的完全类型推断长期悬而未决，直到 Wells (1999) 证明它不可判定：他证明了它等价于早先已被证明不可判定的 semi-unification 问题。（注意完全类型推断问题与二阶合一并无直接关系，而是与 semi-unification 相关。）

因此，我们必须在 System #sf[F] 中进行_部分类型推断_。要么类型推断是不完备的，要么必须提供一定数量的类型标注。实践中采用了几种方案，它们减少了对大量冗余类型标注的需求。

=== 基于二阶合一的类型推断

完全类型推断等价于 semi-unification。然而，如果类型抽象和类型应用的所有位置都是显式的，而类型本身是隐式的，类型推断就等价于二阶合一。此时项的语法为
$ M ::= x | lambda x : ?. M | M space M | Lambda ?. M | M space ? $
其中问号代表待推断的类型变量和类型。尽管二阶合一问题不可判定，但有一些半算法在常见情况下通常表现良好。这一方法由 Pfenning
(1988) 提出。

事实上，基于二阶合一的部分类型推断可以与类型检查混合使用。显式多态可以像显式类型 System #sf[F] 中那样重新引入，而在显式控制下的隐式实例化可以像上面那样通过二阶合一完成。源语言为：
$
  M ::= x | lambda x : tau. M | M space M | Lambda alpha. M | M space tau | lambda x : ?. M | M space ? | kl f = Lambda^? alpha_1. dots Lambda^? alpha_n. M ki M
$
新的 let 绑定形式用于声明将被隐式化的类型参数。这样，每次使用绑定的变量 $f$ 时，都会在相应位置自动插入类型应用空位，并用二阶合一推断其中省略的类型实参。这相当于把新的 let 绑定形式理解如下：
$
  kl f = Lambda^? alpha_1. dots Lambda^? alpha_n. M_1 ki M_2 quad eq.delta quad
  kl f = Lambda alpha_1. dots Lambda alpha_n. M_1 ki [f |-> f space ? dots ?] M_2
$
这一语言中的类型推断仍然归约为二阶合一。

=== 双向类型推断

#let up = sym.arrow.t.double
#let dn = sym.arrow.b.double
显式的简单类型 $lambda$-演算中的类型检查很容易，因为类型规则有算法解读：它们是语法制导的，而且判断可以读作函数，部分参数是输入，其余是输出。在隐式演算中，规则仍是语法制导的，但其中一些没有显而易见的算法解读。通常，在判断 $Gamma tack a : tau$ 中，$Gamma$ 和
$a$ 是输入，$tau$ 是输出，我们可以把它表示为 $Gamma^arrow.t tack a^arrow.t : tau^arrow.b$。然而，在抽象的规则中：
#rules(rule(name: "Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$))
类型 $tau_0$ 既用作输入（在前提中），又用作结论中的输出。因此，对隐式简单类型 $lambda$-演算进行类型检查并不简单。在某些情况下，函数的类型是已知的，_例如_该函数作为参数传给一个类型已知的表达式时。这时只需检查给定的类型确实正确即可。

#fig(caption: [简单类型 $lambda$-演算的双向类型检查])[
  #rules(
    rule(name: "Var-I", $tau = Gamma(x)$, $Gamma tack x up tau$),
    rule(name: "Abs-C", $Gamma, x : tau_0 tack a dn tau$, $Gamma tack lambda x. a dn tau_0 -> tau$),
    rule(name: "App-I", $Gamma tack a_1 up tau_2 -> tau_1$, $Gamma tack a_2 dn tau_2$,
      $Gamma tack a_1 space a_2 up tau_1$),
    rule(name: "I-C", $Gamma tack a up tau$, $Gamma tack a dn tau$),
  )
  #rules(
    rule(name: "Annot-I", $Gamma tack a dn tau$, $Gamma tack (a : tau) up tau$),
    rule(name: "Abs-I", $Gamma, x : tau_0 tack a up tau$, $Gamma tack lambda x : tau_0. a up tau_0 -> tau$),
  )
] <fig-bidir>

#fig(caption: [双向推导的例子])[
  #rules(rule(name: "Abs-C",
    rule(name: "I-C",
      rule(name: "App-I",
        rule(name: "Var-I", $Gamma tack f up tau$),
        rule(name: "Abs-C",
          rule(name: "I-C", rule(name: "Var-I", $Gamma, x : tau_1 tack x up tau_1$),
            $Gamma, x : tau_1 tack x dn tau_1$),
          $Gamma tack lambda x. x dn tau_1 -> tau_1$),
        $Gamma tack f space (lambda x. x) up tau_2$),
      $Gamma tack f space (lambda x. x) dn tau_2$),
    $emptyset tack lambda f. f space (lambda x. x) dn tau -> tau_2$))
] <fig-bidir-ex>

形式上，需要根据返回类型已知还是未知，对类型判断作不同的算法解读。我们可以把类型判断 $Gamma tack a : tau$ 拆分为两个判断：$Gamma tack a dn tau$ 用于检查 $a$ 可以被赋予类型 $tau$，$Gamma tack a up tau$ 用于推断 $a$ 的类型 $tau$（或者带信息流地写作 $Gamma^arrow.t tack a^arrow.t dn tau^arrow.t$ 和 $Gamma^arrow.t tack a^arrow.t up tau^arrow.b$）。两个判断都由#ref(<fig-bidir>) 的规则递归定义：检查模式在需要时可以调用推断模式；反过来，标注可以把推断模式切换为检查模式。（作为特例，抽象上的类型标注可以启用推断模式。）

#ref(<fig-bidir-ex>) 给出了一个双向推导的例子。类型 $tau$ 代表 $(tau_1 -> tau_1) -> tau_2$，环境 $Gamma$ 是 $f : tau$。#footnote[译注　按#ref(<fig-bidir>)，内层从推断转为检查的规则名为 I-C，最外层的 Abs-C 检查未标注形参的抽象。原图分别写作 C-I 和 $lambda f : tau$。]

双向方法可以扩展到处理多态类型，但更复杂。这一思想源自 Cardelli (1993)，由 Pierce 和 Turner (2000) 以及 Odersky et al. (2001) 推广，Dunfield (2009) 仍在继续改进。

#[*直谓多态*] 存在直谓多态时的双向类型推断是一个有趣的子情形。直谓多态是对 System #sf[F] 中非直谓多态的一种限制：在直谓多态中，类型是分层的，多态类型只能用简单类型实例化。

有趣的是，此时部分类型推断仍可归结为混合前缀下的类型约束（Rémy, 2005; Jones et al., 2006）。遗憾的是，直谓多态对程序设计语言来说限制太强：多态值常常需要放进构造子为多态的数据结构中，而直谓多态不允许用多态类型隐式地实例化多态构造子（译注　原文此处作“impredicative”，按文意应为“predicative”）。

也可以使用类型层级：秩为 $n$ 的多态类型可以用秩严格更低的多态类型实例化。这提高了表达力，但 #sf[F] 仍比所有 $sans(F)^n$ 的并更有表达力。

基于一阶约束的类型推断不适用于更高的秩。

#[*局部类型推断*] 比_全局_双向类型推断更简单的一种方法，是 Pierce 和 Turner 提出、Odersky et al. 改进的方法：_局部地_进行双向类型推断，_即_对每个结点只考察其邻近的一小段上下文。

#[*子类型*] 有趣的是，双向类型推断很容易扩展到有子类型的情形，而基于二阶合一的方法则不然。

=== #sf[MLF] 中的部分类型推断 <gloss-mlf>

语言 #sf[MLF]（Le Botlan and Rémy, 2009; Rémy and Yakobowski, 2008）是 System #sf[F] 的一个扩展，专为部分类型推断而设计——实际上是为在 System #sf[F] 中进行 #sf[ML] 风格的类型推断。也就是说，推断算法执行一阶合一和积极的 #sf[ML] 风格 let 泛化，只不过是在有二阶类型的情况下。有趣的是，在 #sf[MLF] 中只有被多态地使用的函数参数需要标注；类型抽象和类型应用总是隐式的（译注　原文作“type abstractions and type annotation”，按文意应为类型应用）。然而，为了类型推断，#sf[MLF] 引入了更丰富的类型，用原文的话说，可以写出“more principal types”，但这些类型也更难读懂。#sf[MLF] 的类型推断方法可以看作把 #sf[ML] 基于约束的类型推断推广到多态类型。

#pagebreak(weak: true)
== 证明与习题解答

#proofsec("proof-cg-sound")[定理 22 的证明]

我们通过对 $a$ 归纳证明 $phi tack cg(Gamma tack a : tau)$ 当且仅当 $phi Gamma tack a : phi tau$。我们分别证明两个方向的蕴涵，因为直接用等价推理容易出错：两个方向的论证相似，但往往不完全相同。因此证明有些冗长，但所有情形都很容易。#footnote[译注　原文在应用与抽象两种情形中混用了若干类型和赋值记号。这里依#ref(<fig-cg-stlc>) 对 $Gamma$ 和 $tau$ 选取新鲜类型变量，保证更新赋值后两者的解释不变。]

_情形 $a$ 为 $x$_：设 $phi Gamma tack a : phi tau$。由定型的反演，这个判断必定由规则 #rule-name("Var") 推出。因此
$phi tau = phi Gamma(x)$。由满足关系的定义，这蕴涵 $phi tack tau = Gamma(x)$。由类型约束的定义，这就是 $phi tack cg(Gamma tack a : tau)$。

反过来，设 $phi tack cg(Gamma tack a : tau)$。由类型约束的定义，这就是 $phi tack tau = Gamma(x)$。由满足关系的反演，必有
$phi tau = phi Gamma(x)$。因此，由规则 #rule-name("Var")，有 $phi Gamma tack a : phi tau$。

_情形 $a$ 为 $a_1 space a_2$_：设 $phi Gamma tack a : phi tau$。由规则 #rule-name("App")，可取 ground type $tau_2$ 使得 $phi Gamma tack a_1 : tau_2 -> phi tau$ 且 $phi Gamma tack a_2 : tau_2$。选取 $beta fresh Gamma, tau$，令 $phi' = phi[beta |-> tau_2]$。我们有 $phi' Gamma tack a_1 : phi' beta -> phi' tau$ 且 $phi' Gamma tack a_2 : phi' beta$。因此，由归纳假设，$phi' tack cg(Gamma tack a_1 : beta -> tau)$ 且 $phi' tack cg(Gamma tack a_2 : beta)$。于是，$phi tack exists beta. (cg(Gamma tack a_1 : beta -> tau) and cg(Gamma tack a_2 : beta))$，_即_ $phi tack cg(Gamma tack a : tau)$。

反过来，设 $phi tack cg(Gamma tack a : tau)$。我们有 $phi tack exists beta. (cg(Gamma tack a_2 : beta) and cg(Gamma tack a_1 : beta -> tau))$。根据约束生成的条件可取 $beta fresh Gamma, tau$。按存在量化的解释，存在 ground type $tau_2$，使更新后的指派 $phi' = phi[beta |-> tau_2]$ 满足 $cg(Gamma tack a_2 : beta) and cg(Gamma tack a_1 : beta -> tau)$。由归纳假设，这蕴涵 $phi' Gamma tack a_2 : phi' beta$ 且 $phi' Gamma tack a_1 : phi' beta -> phi' tau$，_即_ $phi Gamma tack a_2 : tau_2$ 且 $phi Gamma tack a_1 : tau_2 -> phi tau$。由规则 #rule-name("App")，有 $phi Gamma tack a_1 space a_2 : phi tau$。

_情形 $a$ 为 $lambda x. a_1$_：设 $phi Gamma tack a : phi tau$。_不失一般性_地可以假定 $x fresh Gamma$。由抽象规则 #rule-name("Abs")（原文在此称作 #rule-name("Fun")），必定存在 $tau_1$ 和 $tau_2$ 使得 $phi Gamma, x : tau_2 tack a_1 : tau_1$ 且 $phi tau = tau_2 -> tau_1$。选取相异的 $beta_1, beta_2 fresh Gamma, tau$，令 $phi' = phi[beta_2 |-> tau_2, beta_1 |-> tau_1]$。则 $phi'(Gamma, x : beta_2) tack a_1 : phi' beta_1$ 和 $phi' tau = phi'(beta_2 -> beta_1)$ 都成立。前者由归纳假设给出 $phi' tack cg(Gamma, x : beta_2 tack a_1 : beta_1)$，后者给出 $phi' tack tau = beta_2 -> beta_1$。因此，$phi tack exists beta_1 beta_2. (cg(Gamma, x : beta_2 tack a_1 : beta_1) and tau = beta_2 -> beta_1)$。即 $phi tack cg(Gamma tack a : tau)$。

反过来，设 $phi tack cg(Gamma tack a : tau)$。由约束的定义，对某个不在 $Gamma$ 的定义域中的 $x$，有 $phi tack exists beta_1 beta_2. (cg(Gamma, x : beta_2 tack a_1 : beta_1) and tau = beta_2 -> beta_1)$。可以选取相异的 $beta_1, beta_2 fresh Gamma, tau$。按存在量化的解释，存在 ground type $tau_1$、$tau_2$，使更新后的指派 $phi' = phi[beta_2 |-> tau_2, beta_1 |-> tau_1]$ 同时满足 $cg(Gamma, x : beta_2 tack a_1 : beta_1)$ 和 $tau = beta_2 -> beta_1$。由归纳假设，$phi'(Gamma, x : beta_2) tack a_1 : phi' beta_1$ 且 $phi' tau = phi'(beta_2 -> beta_1)$。即 $phi Gamma, x : tau_2 tack a_1 : tau_1$ 且 $phi tau = tau_2 -> tau_1$。因此，由规则 #rule-name("Abs")，有 $phi Gamma tack a : phi tau$。

#solution(id: "minimal-deriv")[参见 Bjørner (1994)。]

#solution(id: "closed-types")[
  考虑模块 $kw("struct") f = kl f = lambda x. x ki f space f kw("end")$。在核心 ML 中，表达式具有主类型 $alpha -> alpha$——但 $alpha$ 不能被泛化。因此，$kw("sig") f : forall alpha. alpha -> alpha kw("end")$ 不是该模块的签名；$kw("sig") f : alpha -> alpha kw("end")$ 也不是，因为它不是良构的。对任意闭类型 $tau$，#footnote[译注　原文作“for any $tau$”，此处补出“闭”字：签名中的 $tau$ 须是不含类型变量的类型，签名才是良构的。]一个正确的签名是 $kw("sig") f : tau -> tau kw("end")$，但这些签名中没有最一般的。
]

// ---------------------------------------------------------------------------
= 重载

== 概览

当程序中某处用到一个标识符，而它的多个定义在该处可能同时可见时，就发生了_重载_。要解释程序的含义，就必须为这处出现选择适用的定义，运行程序更不用说。这称为重载_消解_。重载消解可以采用相当不同的策略和技术。各类标识符都可能被重载：变量、标签、构造子、类型等。

重载必须与按正常作用域规则发生的标识符遮蔽区分开来：遮蔽时，一个定义只是暂时被另一个定义挡住而无法访问，只有最后一个定义可见。

=== 为什么使用重载？ <gloss-polytypic-function>

使用重载有几个原因。

重载可能只是命名上的便利，允许相似但不同的操作复用同一个标识符。这避免了 name mangling（例如在相似的名字后加上类型信息后缀）：打印函数，如 `print_int`、`print_string` 等；数值运算符，如 `(+)`、`.+` 等；或者数值常量，如 `0`、`0.` 等。在这方面，重载可能有助于模块化。没有重载时，命名规范（包括 name mangling 约定）必须是_全局_已知的，才能避免名字冲突，这破坏了组合性。不遵循特定命名约定的孤立标识符仍可能在独立开发的程序中发生名字冲突，除非完全限定，否则无法一起使用。有了重载，这个问题并不会消失，但可以降到最低——只要重载没有歧义。因此，在某种意义上，重载让人能更抽象地思考：着眼于操作，而不是具体实现。例如，调用 `to_string` 进行转换时，系统会根据参数的类型检查是否有可用的定义。

重载的定义也可以用来提供依赖于类型的函数。也就是说，一个函数可以对所有类型 $tau[alpha]$ 定义，但其实现取决于类型参数 $alpha$ 的具体取值，方法是为不同的类型 $tau[tau_i]$ 提供多个重载定义。例如，一个类型为 $forall alpha. alpha -> sans("string")$ 的封送（marshaling）函数可以对每个基本类型 $alpha$ 执行不同的代码。

各个重载定义可以是_特设的_，_即_对不同类型彼此毫无关联——也可以只是共享同一个类型模式。例如，`0` 可以表示整数零或空列表，$times$ 可以表示整数乘法或字符串连接。

反过来，重载的定义也可以只依赖于_类型结构_（_即_参数是和、积_等等_），从而可以由基本类型上的定义机械地推导出所有类型上的定义。这样的重载函数称为 polytypic function。典型的例子是封送函数，或者像 #sf[Haskell] 的 #link("http://en.wikipedia.org/wiki/QuickCheck")[#sf[QuickCheck]] 工具那样，为任意类型生成随机值。不过，polytypic 定义常常需要在某些特定类型上特化。例如，可以用 polytypic 定义使所有类型都能打印，同时在某些特定类型上定义专门的打印版本。

=== 不同形式的重载

重载有许多变体。它们可以按重载如何被_引入_和_消解_来分类。

分类的第一个要素是对重载定义所加的限制。任意的定义都可以被重载吗？例如，数值可以被重载吗？同一个符号的所有重载定义都是一个共同类型模式的实例吗？这些类型模式是任意的吗？重载定义是原始的（预先存在的）、自动的（由其他定义机械生成的），还是用户定义的？重载定义可以重叠吗？重载定义可以有局部作用域吗？

然而，分类的主要依据仍是消解策略——它也可能间接地约束引入重载的方式。我们区分_静态_和_动态_消解策略。

静态重载消解的语义非常简单：只要为每个被重载的符号确定应使用哪个实际定义，程序的含义就静态地确定了。它把被重载符号的每次出现都替换为相应类型上的实际实现。所以静态重载本身并不增加表达力，因为用户本可以一开始就选用适当的实现。不过，静态重载可以使程序简洁许多——并如上所述增加模块化和抽象。

反过来，动态消解增加了表达力，因为实现的选择现在可以依赖于程序执行时的动态情况。然而，它也复杂得多，因为语言的语义通常需要额外的机制来支持动态消解。例如，一个多态函数的某次出现的消解可能依赖于其参数的类型，使得在不同类型上对该函数的不同调用可以做出不同的选择。消解由运行时可用的信息驱动：最坏情况下可能需要完整的类型信息。在一定限制下，部分类型信息可能就够了，有时还可以用某些与类型相关的信息代替类型本身，例如标签、字典_等等_。它们可以附着在值上（如面向对象语言中的标签），或者作为额外的参数在运行时传递（如 #sf[Haskell] 中的字典）。

=== 静态重载

语言 #sf[SML] 有一种非常有限的重载形式，其中重载定义是原始的：它们包括数值运算符的一份穷尽的重载定义列表，以及为所有记录访问器自动生成的重载定义。消解是静态的；如果到最外层 let 定义处仍无法无歧义地消解重载，就采用默认类型。例如，`fun twice x = x + x` 在 #sf[SML] 顶层被特化为 `int -> int`。#footnote[译注　原文在结果类型中多写了一个 `int ->`。`twice` 只接受一个参数。]

在 Java 语言中，重载不是原始的，而是随子类型自动产生的：子类若用另一组参数类型定义与父类同名的方法，继承的方法仍然可见，二者就构成重载。这种重载随后通过选择最具体的定义而静态消解。根据静态信息，总存在一个最佳选择。Java 中这种静态重载消解与方法调用的动态分派相互配合，这常常让程序员困惑：他们往往以为重载是动态消解的，结果误解了程序的语义。例如，实参的运行时类型可能是编译器所能确定的最精确类型的子类型，如果重载是动态消解的，也许可以使用一个更具体的定义。

静态重载消解虽然方便，但相当有限，而且与一等函数和多态配合得不好。事实上，在静态重载下，当 $+$ 被重载时 $lambda x. x + x$ 会被拒绝，因为它无法消解。函数必须在某个定义了 $+$ 的类型上手工特化。这表明需要某种形式的动态重载，把被重载符号的消解至少推迟到多态函数充分特化之后。

=== 带类型传递语义的动态消解 <gloss-typecase>

支持动态重载的最具雄心的方法是在运行时传递类型，并使用一个一般的 typecase 构造按运行时类型进行分派。

运行时类型分派是最一般的方法，因为它对引入重载定义的限制很少。具体做法是选用具有类型传递语义的显式类型演算（如 System #sf[F]），并为其增添 typecase 构造。然而，除非类型匹配模式受到显著限制，typecase 的运行时代价可能很高。此外，即使不使用重载也要付出代价，因为类型总是被四处传递——除非编译器通过激进的程序分析识别出无须类型信息的情形，并消除相应的类型计算。这时也可以用单态化来进行更多的静态消解。在这种设定下，保证类型匹配的穷尽性通常很困难。

Castagna (1997) 的 #sf[ML&] 演算提供了一种基于类型分派的一般重载机制。它是带交类型、子类型和类型匹配的 System #sf[F] 的扩展。一个富有表达力的类型系统负责跟踪穷尽性；类型匹配函数是一等的，可以扩展或覆盖。该语言允许重叠的定义，并采用最佳匹配的消解策略。

=== 带类型擦除语义的动态重载

为了避免 typecase 的高昂代价，可以限制重载定义，使重载消解不需要完整的类型信息，只需类型的某种近似（例如标签）。这是
_方法即重载函数_范式下面向对象的一种可能做法：用对象的类来动态选择适当的方法。某些 Scheme 方言也采用这种机制，称为_泛型函数_（generics）。

事实上，把标签与值分开，并把标签——或者几乎等价地，把组织在字典中的实际实现——作为额外的运行时参数传递，可以获得更多自由。这种方法的一个附带好处是，语义可以描述为一个 elaboration 过程，为被重载符号的实现引入抽象和应用，而无须改变运行时环境（_即_值的表示）。示意地说，就是把未消解的被重载符号变换为额外的抽象，并把实际实现（或实现的抽象）作为额外参数四处传递，期望被重载的符号在类型充分特化之后、实际用到之前得以消解。

例如，程序上下文 $sans("let") f = lambda x. x + x sans("in") [thin]$ 可以展开为
$sans("let") f = lambda(+). lambda x. x + x sans("in") [thin]$。如果把 $f space 1.0$ 放进这个原始程序上下文的洞中，它就可以展开为
$f space (+.) space 1.0$，再将它填入展开后的程序上下文。elaboration 可以在类型检查之后通过翻译类型推导来进行。elaboration 之后，类型不再需要，可以被擦除。单态化或其他化简可以减少由重载消解引入的抽象和应用的数目。

这一技术已在 ML 的背景下从不同侧面得到广泛研究：Wadler 和 Blott (1989) 很早就引入的类型类，至今仍是最流行、使用最广的框架。Rouaix
(1990) 和 Kaes (1992) 提出了其他同时期的解决方案。Odersky et al. (1995) 也提出了类型类的一种简化，但因限制过多而没有流行开来。关于类型类的研究仍在继续 (Morris and Jones, 2010)。

在本章余下部分，我们介绍一个名为 #sf[Mini Haskell] 的小语言，它刻画了 #sf[Haskell] 类型类的本质；最后还讨论_隐式参数_：它是在程序设计语言中引入动态重载的一种结构性较弱、但更简单的方式。

== Mini Haskell

#sf[Mini Haskell]——简称 #sf[MH]——是 #sf[Haskell] 的一个简化，它避开了类型类的大部分困难但保留了其本质：它限于单参数类型类，并且没有重叠的实例定义；它在表达力和简单性上接近 Odersky et al. 的 _A second look at overloading_，但风格上更接近 #sf[Haskell]——而且取消这些限制即可轻松推广，无须改变框架。

语言 #sf[MH] 是显式类型的。在本节中，我们首先给出 #sf[MH] 中的一些例子，然后描述该语言及其到 System #sf[F] 的 elaboration。我们在下一节介绍 #sf[MH]
的一个隐式类型版本及其 elaboration。

=== #sf[MH] 中的例子

在 #sf[Mini Haskell] 中，可以如下定义一个相等类及其若干实例：
```
class Eq (X)  { equal : X -> X -> Bool }
inst  Eq (Int)  { equal = primEqInt }
inst  Eq (Char) { equal = primEqChar }
inst  Lam(X) Eq (X) => Eq (List (X))
  { equal = lam(l_1 : List X) lam(l_2 : List X) match l_1, l_2 with
      | [],[] -> true | [], _ | _,[] -> false
      | h_1::t_1, h_2::t_2 -> equal X h_1 h_2 && equal (List X) t_1 t_2 }
```
这段代码声明了一个以 `X` 为参数的类 `Eq`。类型为 `Eq(X)` 的字典包含 $sans("equal") : X -> X -> italic("Bool")$ 的定义。代码还创建了两个类型为 `Eq(Int)` 和 `Eq(Char)` 的具体实例（字典），以及一个函数，给定 `Eq(X)` 的字典，它就能构建 `Eq(List X)` 的字典。这段代码可以通过把字典显式构建为函数记录来展开：#footnote[译注　因 `EqList` 在函数体中递归调用自身（按 §10.2.3，实例定义展开为递归绑定），此处补出 `rec`；并按源程序把原文中重复的 `[], _` 分支改为 `_, []`。]
```
type Eq (X) = { equal : X -> X -> Bool }
let equal X (EqX : Eq X) : X -> X -> Bool = EqX.equal
let EqInt : Eq Int = { equal = ( primEqInt : Int -> Int -> Bool ) }
let EqChar : Eq Char = { equal = primEqChar }
let rec EqList X (EqX : Eq X) : Eq (List X) =
  { equal = lam(l_1 : List X) lam(l_2 : List X) match l_1, l_2 with
      | [],[] -> true | [], _ | _, [] -> false
      | h_1::t_1, h_2::t_2 ->
          equal X EqX h_1 h_2 && equal (List X) (EqList X EqX) t_1 t_2 }
```
类本身可以依赖于其他类（称为超类），这实现了一种类继承。
```
class Eq (X) => Ord (X) { lt : X -> X -> Bool }
inst Ord (Int) { lt = (<) }
```
这个类定义声明了新的类 _Ord_($X$)。它的字典包含超类字典 _Eq_($X$) 和方法 $sans("lt") : X -> X -> italic("Bool")$。实例定义由现有的字典 _Eq_ _Int_ 和用作 #sf[lt] 的原语 ($<$) 构建字典 _Ord_(_Int_)。这两个声明展开为：
```
type Ord (X) = { Eq : Eq (X); lt : X -> X -> Bool }
let EqOrd X (OrdX : Ord X) : Eq X = OrdX.Eq
let lt X (OrdX : Ord X) : X -> X -> Bool = OrdX.lt
let OrdInt : Ord Int = { Eq = EqInt; lt = (<) }
```
到目前为止，我们只定义了类型类和一些实例。下面写一个使用这些重载定义的函数。当重载无法静态消解时，函数将对一个或多个额外的参数进行抽象，这些参数称为字典，携带着未消解的被重载符号的适当定义。例如，考虑 #sf[Mini Haskell] 中的如下定义：
```
let rec search : All(X) Ord X => X -> List X -> Bool =
  Lam(X) lam(x : X) lam(l : List X)
    match l with [] -> false | h::t -> equal x h || (lt h x && search X x t)
```
这段代码展开为：
```
let rec search X (OrdX : Ord X) (x : X) (l : List X) : Bool =
  match l with [] -> false
    | h::t -> equal X (EqOrd X OrdX) x h || (lt X OrdX h x && search X OrdX x t)
```
于是，使用重载函数，例如 `search Int 1 [1; 2; 3]`，会展开为代码 `search Int OrdInt 1 [1; 2; 3]`，其中适当类型的字典 #sf[OrdInt] 已被构建并作为额外参数传入。这里，目标语言是显式类型的 System #sf[F]，它具有类型擦除语义，因此类型参数 _Int_ 可以被丢弃，而字典参数
#sf[OrdInt] 被保留：实际执行的代码因此是 `search OrdInt 1 [1; 2; 3]`（其中 #sf[OrdInt] 本身的类型信息也已被剥除）。

#fig(caption: [#sf[MH] 表达式和类型的语法])[
  #let K = math.sans("K")
  #let G = math.sans("G")
  #grid(columns: 2, column-gutter: 4em,
  $
    p & ::= H_1 dots H_p space h_1 dots h_q space M \
    H & ::= sans("class") arrow(P) => K space alpha space {rho} \
    rho & ::= u_1 : tau_1, dots u_n : tau_n \
    h & ::= sans("inst") forall arrow(beta). space arrow(P) => K space (G space arrow(beta)) space {r} \
    r & ::= u_1 = M_1, dots u_n = M_n
  $,
  $
    P & ::= K space alpha \
    arrow(P) & ::= P_1, dots P_n \
    Q & ::= K space tau \
    arrow(Q) & ::= Q_1, dots Q_n \
    sigma & ::= forall arrow(alpha). arrow(Q) => T \
    T & ::= tau | Q
  $)
] <fig-mh-syntax>

=== #sf[Mini Haskell] 的定义

类声明和实例定义被限制在顶层。它们的作用域是整个程序。在实践中，程序 $p$ 是一系列以任意顺序给出、并以一个表达式结尾的类声明、实例定义和函数定义。为了简化，我们假定实例定义不依赖于函数定义，于是函数定义可以放在最后，作为表达式中递归 let 绑定的一部分。

实例定义被递归地解释，它们的定义顺序无关紧要。_不失一般性_，我们可以假定实例定义都出现在所有类声明之后。类声明的顺序是重要的，因为类声明只能引用先前已定义的类构造子。

为了简化，我们限于单参数类。#sf[MH] 程序的语法定义在#ref(<fig-mh-syntax>) 中。字母 $p$ 取遍源程序。程序 $p$ 是一个序列
$H_1 dots H_p space h_1 dots h_q space M$，由类声明 $H_1 dots H_p$、随后的实例定义序列 $h_1 dots h_q$ 以及最后的表达式 $M$ 组成。

类声明 $H$ 具有形式 $sans("class") arrow(P) => sans(K) space alpha space {rho}$。它定义一个以 $alpha$ 为参数的新类（构造子）#sf[K]。每个类（构造子）#sf[K] 必须由一个且仅一个类声明定义。所以我们可以说 $H$ 是 #sf[K] 的声明，并写作 $H_sans(K)$。

字母 $u$ 取遍_被重载的符号_，也称_方法_。形如 $u_1 : tau_1, dots u_n : tau_n$ 的行 $rho$ 声明了类 #sf[K] 的被重载符号 $u_i$。一个被重载的符号不能在一个程序中声明两次；它不能在同一个类中重复两次（因此映射 $i |-> u_i$ 是单射的），也不能在两个不同的类中声明。行 $rho$（以及它的每个字段类型
$tau_i$）不能包含 $alpha$ 以外的任何其他自由变量。

#let K = math.sans("K")
#let G = math.sans("G")
#let leads = sym.arrow.squiggly
#let kl = math.sans("let")
#let ki = math.sans("in")
类声明列出的超类约束组成序列 $arrow(P)$，形如 $K_1 space alpha, dots K_n space alpha$，称为_类型上下文_。#footnote[译注　原文作“The class depends on a sequence of subclasses $arrow(P)$”，即称 $arrow(P)$ 为“子类”序列；但下文说 $K_i$ 是 #sf[K] 的超类，此处按超类译出。]每个子句 $K_i space alpha$ 可以读作一个假设_“给定类 $K_i$ 在类型 $alpha$ 上的一个实例”_，$arrow(P)$ 则是这些假设的合取。我们说类 $K_i$ 是 #sf[K] 的超类，写作 $K_i prec K$。它们必须已在前面定义，这保证了关系 $prec$ 无环。我们要求各个 $K_i$ 彼此独立，_即_不存在 $i$ 和 $j$ 使得 $K_j prec K_i$。

实例定义 $h$ 具有形式 $sans("inst") forall arrow(beta). space arrow(P) => K space (G space arrow(beta)) space {r}$。它定义了类 #sf[K] 在类型
$G space arrow(beta)$ 上的一个实例，其中 #sf[G] 是一个数据类型构造子，_即_不是类构造子。类构造子 #sf[K] 可以出现在 $T$ 中但不能出现在
$tau$ 中。实例定义在所要求的类型上_定义_类的方法：$r$ 是一个方法记录 $u_1 = M_1, dots u_n = M_n$。

实例定义也以一个形如 $K_1 space alpha_1, dots K_k space alpha_k$ 的类型上下文 $arrow(P)$ 为参数，其中变量 $alpha_i$ 包含于 $arrow(beta)$
中。这个类型上下文与相应类声明 $H_K$ 的类型上下文无关，而取决于方法的实现所依赖的类。

#[*限制*] 把类型上下文和类声明中的类型限于形如 $K' space alpha'$，把实例中的类型限于形如 $K' space (G' space arrow(alpha'))$，都是为了简单。这些限制可以放宽，稍后讨论（§10.4）。

=== #sf[Mini Haskell] 的语义

#sf[Mini Haskell] 的语义通过把源程序展开为扩展了记录类型和递归定义的 System #sf[F] 来给出。记录类型作为数据类型提供。它们用于表示字典。记录标签用于编码被重载的标识符 $u$。我们也可以把被重载的符号当作变量使用：这相当于保留一个以被重载符号为索引的变量子集 $x_u$，并把 $u$
写作 $x_u$ 的简写。我们用字母 $N$ 而不是 $M$ 表示展开后的项，以区别于源项。为方便起见，在 System #sf[F] 中我们把 $=>$ 写作 $->$ 的别名，在参数是表示字典的记录时使用它。目标语言中的类型模式具有#ref(<fig-mh-syntax>) 中描述的形式 $sigma$。注意类型 $T$ 是分层的：它们要么是字典类型
$K space tau$，要么是不含字典类型的普通类型 $tau$。

#[*类声明*] 形如 $sans("class") K_1 space alpha, dots K_n space alpha => K space alpha space {rho}$ 的类声明 $H_K$ 的 elaboration 由几个部分组成。首先声明一个用作字典的记录类型，它同时携带方法和_直接_超类的字典。类不需要递归地包含所有子字典：如果 $K_j prec K_i$，那么 $K_i$ 的字典已经包含 $K_j$ 的子字典，#sf[K] 可以通过 $K_i$ 访问它，自己无须再存一份。类定义的行 $rho$ 只列出类的方法。因此，我们用子字典的字段扩展它，并定义记录类型：
$
  K space alpha approx {rho^K} #h(4em) "其中" rho^K "是" u_(K_1)^K : K_1 space alpha, dots u_(K_n)^K : K_n space alpha, rho.
$
这些记录类型声明被收集起来，放在程序开头的声明区。

然后，对 $rho^K$ 中的每个 $u : T_u$，我们定义程序上下文：
$
  cal(R)_u eq.delta kl u : sigma_u = N_u ki [thin] #h(4em)
  "其中" sigma_u eq.delta forall alpha. K space alpha => T_u "且" N_u eq.delta Lambda alpha. lambda z : K space alpha. (z. u)
$
令两个上下文的复合 $cal(R)_1 compose cal(R)_2$ 为把 $cal(R)_2$ 放进 $cal(R)_1$ 的洞中得到的上下文 $cal(R)_1 [cal(R)_2]$。单个类声明 $H_K$
的 elaboration $sem(H_K)$ 是复合：
$
  sem(H_K) eq.delta cal(R)_(u_1) compose dots cal(R)_(u_n) #h(4em) "其中" K space alpha approx {u_1 : T_1, dots u_n : T_n}
$
它为类字典的每个字段定义访问函数。我们还把类型环境 $Gamma_(H_K)$ 定义为 $u_1 : sigma_(u_1), dots u_n : sigma_(u_n)$ 的缩写。

所有类定义的 elaboration $sem(H_1 dots H_p)$ 是各自 elaboration 的复合 $sem(H_1) compose dots sem(H_p)$。我们还把 $Gamma_(H_1 dots H_n)$ 定义为各个类型环境的连接 $Gamma_(H_1), dots Gamma_(H_n)$。

#[*实例定义*] 在形如 $sans("inst") forall arrow(beta). space arrow(P) => K space (G space arrow(beta)) space {r}$ 的实例声明 $h$ 中，类型上下文 $arrow(P)$ 描述了这样一些字典：构造字典 $K space (G space arrow(beta))$ 时，它们必须在类型参数 $arrow(beta)$ 上可用，但因为依赖于
$arrow(beta)$ 中某个未知类型 $beta$ 而尚不能构建。

如上所述，$arrow(P)$ 与类声明 $H_K$ 的类型上下文无关。要看清这一点，设类 $K'$ 是 #sf[K] 的直接超类，使得创建字典 $K space alpha$ 需要存在字典 $K' space alpha$；那么，实例声明 $K space G$（其中 #sf[G] 是零元的）不需要以类型为 $K' space G$ 的字典为参数：要么这样的字典已经可以构建，实例定义无须把它作为参数；要么它永远无法构建——由于实例定义是递归定义的，所有实例都已可见——此时程序必须被拒绝。

我们把类型上下文 $K_1 space alpha_1, dots K_k space alpha_k$ 限制为_规范的_#anchor("mh-canonical-context")，定义为满足以下两个条件：(1) $alpha_i$ 是 $arrow(beta)$ 中的某个
$beta_j$；(2) 若两个不同位置 $i$ 和 $j$ 上的 $K_i$ 和 $K_j$ 相关，_即_ $K_i prec K_j$ 或 $K_j prec K_i$ 或 $K_i = K_j$，则 $alpha_i$ 和 $alpha_j$ 不同。后一个条件避免了例如在 $K_i prec K_j$ 时同时有两个字典 $K_i space beta$ 和 $K_j space beta$ 的情况，因为前者已包含在后者之中。

实例声明 $h$ 的 elaboration 结果是一个三元组 $(z_h, N^h, sigma_h)$，其中 $z_h$ 是一个标识符，用于引用展开后的体 $N^h$，其类型为
$
  sigma_h eq.delta forall beta_1 dots beta_p. K_1 space alpha_1 => dots K_k space alpha_k => K space (G space arrow(beta))
$
（变量 $alpha_1, dots alpha_k$ 取自 $beta_1, dots beta_p$，并且可能有重复，如上所述。）表达式 $N^h$ 在给定 $k$ 个（$k$ 可以为_零_）类型分别为 $K_1 space alpha_1, dots K_k space alpha_k$ 的字典时#footnote[译注　原文此处的字典类型作 $K_1 space beta_1, dots K_k space beta_k$，与上面的 $sigma_h$ 和下面 $N^h$ 中的字典参数类型 $K_i space alpha_i$ 不一致，此处按后者译出。]，构建一个类型为 $K space (G space arrow(beta))$ 的字典，定义为：
$
  N^h eq.delta & Lambda beta_1. dots Lambda beta_p. lambda(z_1 : K_1 space alpha_1). dots lambda(z_k : K_k space alpha_k). \
  & {u_(K'_1)^K = q_1, dots u_(K'_n)^K = q_n, space u_1 = N_1^h, dots u_m = N_m^h}
$
字段的类型按类定义 #sf[K] 的规定，但在类型 $G space arrow(beta)$ 上特化。也就是说，$q_i$ 是一个类型为 $K'_i space (G space arrow(beta))$ 的字典表达式，其确切定义推迟到 §10.2.6 中的字典 elaboration。项 $N_i^h$ 是 $M_i$ 的 elaboration，其中 $u_1 = M_1, dots u_m = M_m$ 是 $r$；它在下一节（§10.2.4）中描述。为清楚起见，变量绑定的是字典或构建字典的函数时，我们写 $z$ 而不是 $x$。注意表达式 $q_i$ 和 $N_i^h$ 可以看到类型变量
$beta_1, dots beta_p$ 以及字典参数 $z_1 : K_1 space alpha_1, dots z_k : K_k space alpha_k$。

所有实例定义的 elaboration 是程序上下文：
$ sem(arrow(h)) eq.delta kl sans("rec") (arrow(z)_h : arrow(sigma)_h) = arrow(N)^h ki [thin] $
其递归绑定使所有实例在彼此的定义和洞中都可见。

#[*程序*] 最后，完整程序 $arrow(H) space arrow(h) space M$ 的 elaboration 是
$
  sem(arrow(H) space arrow(h) space M) eq.delta (sem(arrow(H)) compose sem(arrow(h)))[N] quad = quad
  kl arrow(u) : arrow(sigma)_u = arrow(N)_u ki kl sans("rec") (arrow(z)_h : arrow(sigma)_h) = arrow(N)^h ki N
$
这里 $N$ 是 $M$ 的 elaboration。#footnote[译注　原式在上下文的洞中填入了源项 $M$，应当填入右端的目标项 $N$。] $N$ 和所有实例体 $N^h$ 都在拼接而成的环境 $Gamma_(arrow(H) arrow(h)) = Gamma_(arrow(H)), Gamma_(arrow(h))$ 中进行类型检查和 elaboration。环境 $Gamma_(arrow(H))$ 声明访问字典组成部分（包括子字典和被重载符号的定义）的函数，而环境 $Gamma_(arrow(h))$ 声明构建字典的函数。

#fig(caption: [表达式的 elaboration])[
  #rules(
    rule(name: "Var", $x : sigma in Gamma$, $Gamma tack x leads x : sigma$),
    rule(name: "Inst", $Gamma tack M leads N : forall alpha. sigma$,
      $Gamma tack M space tau leads N space tau : [alpha |-> tau] sigma$),
    rule(name: "Gen", $Gamma, alpha tack M leads N : sigma$,
      $Gamma tack Lambda alpha. M leads Lambda alpha. N : forall alpha. sigma$),
  )
  #rules(
    rule(name: "Let", $Gamma tack M_1 leads N_1 : sigma$, $Gamma, x : sigma tack M_2 leads N_2 : tau$,
      $Gamma tack kl x : sigma = M_1 ki M_2 leads kl x : sigma = N_1 ki N_2 : tau$),
    rule(name: "Abs", $Gamma, x : tau' tack M leads N : tau$,
      $Gamma tack lambda x : tau'. M leads lambda x : tau'. N : tau' -> tau$),
  )
  #rules(
    rule(name: "App", $Gamma tack M_1 leads N_1 : tau_2 -> tau_1$, $Gamma tack M_2 leads N_2 : tau_2$,
      $Gamma tack M_1 space M_2 leads N_1 space N_2 : tau_1$),
    rule(name: "OAbs", $Gamma, x : Q tack M leads N : sigma$, $x fresh M$,
      $Gamma tack M leads lambda x : Q. N : Q => sigma$),
  )
  #rules(rule(name: "OApp", $Gamma tack M leads N : Q => sigma$, $Gamma tack q : Q$,
    $Gamma tack M leads N space q : sigma$))
] <fig-mh-elab>

=== 表达式的 elaboration <gloss-elaboration>

表达式的 elaboration 由判断 $Gamma tack M leads N : sigma$ 定义，其中 $Gamma$ 是一个 System #sf[F] 类型上下文，$M$ 是源表达式，$N$ 是展开后的表达式，$sigma$ 是它在 $Gamma$ 中的类型。特别地，$Gamma tack M leads N : sigma$ 蕴涵 System #sf[F] 中的 $Gamma tack N : sigma$。

我们用 $q$ 表示字典项，它们是 System-#sf[F] 项的如下子集：
$ q ::= u | z | q space tau | q space q $
变量 $u$ 和 $z$ 只是变量 $x$ 的特例。变量 $u$ 用于方法（以及访问子字典），而变量 $z$ 用于字典参数和类实例，_即_字典或构建字典的函数。

表达式的 elaboration 规则见#ref(<fig-mh-elab>)。其中大多数规则只是把子表达式的 elaboration 包装起来。在规则 #rule-name("Let") 中，我们要求 $sigma$ 是规范的，_即_具有形式
$forall arrow(alpha). arrow(P) => T$，其中 $arrow(P)$ 为空或满足第 #pref("mh-canonical-context") 页的规范性条件。规则 #rule-name("App") 和 #rule-name("Abs") 不适用于类型为 $sigma$ 的被重载表达式，而只适用于类型为 $tau$ 的简单表达式。

值得关注的规则是重载表达式的 elaboration 规则，特别是补出源程序中省略的字典抽象（规则 #rule-name("OAbs")）和字典应用（规则 #rule-name("OApp")）的规则。规则
#rule-name("OAbs") 按期望类型的要求，把字典抽象压入上下文 $Gamma$。相反，规则 #rule-name("OApp") 寻找一个合适的构建字典的函数，并把它应用于所需的子字典。

规则 #rule-name("OApp") 的前提 $Gamma tack q : Q$ 也触发字典的 elaboration。这个判断就是 System #sf[F] 中的可定型性——但限于字典表达式。也就是说，它寻找一个良类型的字典表达式。限于字典表达式，就保证了在合理条件下这一搜索是可判定的——而且是相干的。字典的 elaboration 把限于字典的 System #sf[F] 类型规则读作一个算法，其中 $Gamma$ 和 $Q$ 给定，$q$ 被推断。这在 §10.2.6 中详细描述。

按构造，elaboration 产生良类型的表达式：也就是说，$Gamma_(arrow(H) arrow(h)) tack M leads N : tau$ 蕴涵 $Gamma_(arrow(H) arrow(h)) tack N : tau$。

=== elaboration 小结

考虑如下形式的实例声明 $h$。
$
  sans("inst") forall arrow(beta). K_1 space alpha_1, dots K_k space alpha_k => K space (G space arrow(beta)) space {u_1 = M_1, dots u_m = M_m}
$
它展开为以下字典构造函数。#footnote[译注　按 §10.2.3 补全类型参数抽象。原式记录中多出的字符和最后一个字典参数的下标也已订正；原式中的 $K space g$ 按 §10.2.3 写作 $K space (G space arrow(beta))$，超类字段的类型记作 $Q_i$。]
$
  Lambda beta_1. dots Lambda beta_p. lambda(z_1 : K_1 space alpha_1). dots lambda(z_k : K_k space alpha_k). \
  {u_(K'_1)^K = q_1, dots u_(K'_n)^K = q_n, space u_1 = N_1, dots u_m = N_m}
$
其中 $u_(K'_i)^K$ 是超类字段。局部环境为 $Gamma^h = arrow(beta), z_1 : K_1 space alpha_1, dots z_k : K_k space alpha_k$。若超类字段和方法字段在该实例中的类型分别为 $Q_i$ 和 $tau_j$，则 $Gamma_(arrow(H) arrow(h)), Gamma^h tack q_i : Q_i$，且 $Gamma_(arrow(H) arrow(h)), Gamma^h tack M_j leads N_j : tau_j$。最后，给定程序 $p = arrow(H) space arrow(h) space M$，我们把 $M$ 展开为 $N$，使得 $Gamma_(arrow(H) arrow(h)) tack M leads N : forall macron(alpha). tau$。

注意 $forall macron(alpha). tau$ 是无约束的类型模式。否则，$N$ 可能展开为对字典的抽象，把一个计算变成一个不会被归约的函数，从而不能保持预期的语义。

更一般地，我们必须小心保持源程序的_预期_语义。因此，在传值调用设定中，不能把应用展开为抽象，因为这可能推迟甚至重复求值。我们采用最直接的解决方案，即限制规则 #rule-name("Let")，使得要么 $sigma$ 具有形式 $forall macron(alpha). tau$，要么 $M_1$ 是一个值或变量。

在具有传名调用语义的语言中，应用在需要之前不会被求值，因此在应用前面加一个抽象不应改变 $M_1 space M_2$ 的求值顺序。实际上需要比较：
$
  kl x_1 = lambda y. kl x_2 = V_1 space V_2 ki M_2 ki [x_1 |-> x_1 space q] M_1 && #h(4em) bold((1)) \
  kl x_1 = kl x_2 = lambda y. V_1 space V_2 ki [x_2 |-> x_2 space q] M_2 ki M_1 && #h(4em) bold((2))
$
$V_1 space V_2$ 的求值顺序得以保持。然而，#sf[Haskell] 语言是按需调用而不是传名调用！因此，应用像传名调用那样被推迟，但会被共享，只归约一次。应用 $V_1 space V_2$ 在 (1) 中只归约一次，而在 (2) 中，$M_2$ 里 $x_2$ 出现多少次，它就要归约多少次。

如果语言没有副作用，两种情况下的最终结果仍然相同，但在复杂度方面，预期的语义可能已被改变。

#[*相干性*] elaboration 可能因若干原因失败：输入表达式可能不满足我们要求的某个限制；对表达式做 elaboration 时可能出现类型错误；或者某个字典无法构建。如果 elaboration 失败，程序 $p$ 当然会被拒绝。

当 $p$ 的 elaboration 成功时，它应当返回一个在 #sf[F] 中良类型、并定义了 $p$ 的语义的项 $sem(p)$。然而，尽管项是显式类型的，elaboration 结果却可能不唯一！正如下面（§10.2.6）将看到的，给定类型的字典可能有多种构建方式。

可以区分两种情况：最坏的情况是，一个源程序可能展开为几个毫不相干的程序；较好的情况是，elaboration 所能产生的程序都_等价_：这时称 elaboration 是_相干的_，程序具有由其任一 elaboration 给出的确定语义。

插几句题外话：程序等价是什么意思？程序等价有几种概念：
- 如果程序有指称语义，程序的等价应当是它们指称的相等。
- 作为一个子情形，有共同归约结果的两个程序肯定应当等价。然而，这一般是不完备的：值可能包含不同的函数，而这些函数应用于等价的参数时也许会归约到相同的值。
- 这导致_观察等价_的概念。如果两个表达式放进任意一个结果为可观察类型（例如整数）的（良类型）上下文时都无法区分，它们就是观察等价的。

插话结束。

例如，两种 elaboration 算法如果只是一致地改变了字典的表示（_例如_把记录字段倒序排列），而字典的表示又无法观察，它们就可能是等价的。

回到相干性问题，#sf[Mini Haskell] 中唯一的非确定性来源是字典的 elaboration。因此，为了保证相干性，只需保证同一类型的两个字典_值_总是相等的。这并不是说构建字典只有一种方式，而是说所有方式都等价，因为它们最终都返回同一个字典。

=== 字典的 elaboration

字典的 elaboration 基于 System #sf[F] 的类型规则——但限于语言的一个子集。相关的类型规则见#ref(<fig-dict>)。然而，elaboration 与类型推断有显著不同，因为判断
$Gamma tack q : Q$ 的输入是类型 $Q$，要推断的是字典表达式 $q$。这个判断可以读作：在类型环境 $Gamma$ 中，类型为 $Q$ 的字典可以由字典表达式 $q$ 构造。与类型推断一样，找到类型规则的一个合适的语法制导表述可以简化字典的 elaboration——只不过这里由期望字典的类型结构而不是表达式来制导。

#fig(caption: [字典的类型规则])[
  #rules(
    rule(name: "D-OVar", $x : sigma in Gamma$, $Gamma tack x : sigma$),
    rule(name: "D-Inst", $Gamma tack q : forall alpha. sigma$, $Gamma tack q space tau : [alpha |-> tau] sigma$),
    rule(name: "D-App", $Gamma tack q_1 : Q_1 => Q_2$, $Gamma tack q_2 : Q_1$, $Gamma tack q_1 space q_2 : Q_2$),
  )
] <fig-dict>

#fig(caption: [字典的算法类型规则])[
  #rules(rule(name: "D-OVar-Inst",
    $z : forall arrow(beta). P_1 => dots P_n => K space (G space arrow(beta)) in Gamma$,
    $forall i in 1..n, space Gamma tack q_i : [arrow(beta) |-> g] P_i$,
    $Gamma tack z space g space arrow(q) : K space (G space g)$))
  #rules(
    rule(name: "D-Proj", $u : forall alpha. K' space alpha => K space alpha in Gamma$, $Gamma tack q : K' space tau$,
      $Gamma tack u space tau space q : K space tau$),
    rule(name: "D-Var", $z : K space alpha in Gamma$, $Gamma tack z : K space alpha$),
  )
] <fig-dict-algo>

elaboration 也受类型环境中可用绑定的驱动。这些绑定可以是：由实例定义给出的字典构造函数 $z^h$；由类声明给出的字典访问函数 $u^K$；由局部类型上下文给出的字典参数 $z$。这提示了#ref(<fig-dict-algo>) 中类型规则的表述。#footnote[译注　图中 $g$ 表示一列类型实参，$[arrow(beta) |-> g]$ 同时用它们替换相应的类型变量。]

#[*字典值*] 我们首先考虑字典_值_的 elaboration。它们在不含自由_类型_变量的环境 $Gamma_(arrow(H) arrow(h))$ 中定型。因此，规则 #rule-name("D-Var")
不适用。此外，存储在其他字典中的字典必须先被构建出来，因此永远不需要规则 #rule-name("D-Proj")。也就是说，字典值可以只用如下形式的
#rule-name("D-OVar-Inst") 实例来构建：
#rules(rule(name: "D-OVar-Inst",
  $z : forall arrow(beta). P_1 => dots P_n => K space (G space arrow(beta)) in Gamma_(arrow(h))$,
  $Gamma_(arrow(h)) tack q_i : [arrow(beta) |-> g] P_i$,
  $Gamma_(arrow(h)) tack z space g space arrow(q) : K space (G space g)$))
其中前提 $Gamma tack q_i : [arrow(beta) |-> g] P_i$ 本身也以同样的方式递归地构建。这条规则可以读作一个递归定义，其中 $Gamma$ 是常量，$Q$ 是待构造的字典类型，$q$ 则是输出的字典表达式。如果在 $Gamma$ 中查找 $z : forall arrow(beta). P_1 => dots P_n => K space (G space arrow(beta))$ 时没有选择余地，这一读法就是确定的。绑定 $z$ 只能是在类型 $G space arrow(beta)$ 上作为某个类实例 $h$ 的 elaboration 而引入的绑定 $z^h$。#footnote[译注　原文作“at type $Gamma arrow(beta)$”，应为 $G space arrow(beta)$。]因此，只要_实例定义从不重叠_，$z^h$ 就是唯一确定的；如果递归地每个 $q_i$ 都是唯一的，那么 $z space g space arrow(q)$ 也是唯一的。在这一假设下，elaboration 总是唯一的，因此是相干的。

#definition(name: "重叠的实例")[
  _类 #text(style: "normal")[#sf[K]] 的两个实例_
  $sans("inst") forall arrow(beta)_1. space arrow(P)_1 => K space (G_1 space arrow(beta)_1) space {r_1}$
  _与_ $sans("inst") forall arrow(beta)_2. space arrow(P)_2 => K space (G_2 space arrow(beta)_2) space {r_2}$
  _重叠，如果类型模式 $forall arrow(beta)_1. K space (G_1 space arrow(beta)_1)$ 和 $forall arrow(beta)_2. K space (G_2 space arrow(beta)_2)$ 有共同的实例，_
  #text(style: "normal")[即] _在当前设定中，如果 $G_1$ 和 $G_2$ 相等。_#footnote[译注　原文中两个实例的类型上下文都写作 $arrow(P)$，类型模式写作 $forall arrow(beta)_1. K space (G_1 space g_1)$ 和 $forall arrow(beta)_2. K space (G_2 space g_2)$。此处把类型上下文分别记作 $arrow(P)_1$、$arrow(P)_2$，并把 $g_1$、$g_2$ 写作相应实例的类型参数 $arrow(beta)_1$、$arrow(beta)_2$。]
]

重叠的实例本身就是不相干的一个来源，因为这意味着对于某个类型 $Q$（属于共同实例），类型为 $Q$ 的字典可能有两种不同的实现。

#[*字典表达式*] 字典表达式可以对字典进行计算：它们可以提取子字典，或者从作为参数接收的其他字典构建新字典。事实上，在重载的代码中，编译时并不完全知道确切的类型，因此字典必须作为参数传递，超类字典可以从中提取（实际上必须从中提取，因为我们禁止同时传递一个类及其某个超类的字典）。

字典通常在类型环境 $Gamma_(arrow(H) arrow(h)), Gamma^h$ 中定型，其中 $Gamma^h$ 绑定局部类型上下文，_即_关于作为参数接收的字典的假设
$z : K' space beta$。因此，规则 #rule-name("D-Proj") 和 #rule-name("D-Var") 现在可能适用，_即_字典的 elaboration 会用到#ref(<fig-dict-algo>) 的全部三条规则。#footnote[译注　原文作“the elaboration of expressions uses the three rules of 10.4”，但这里的三条算法类型规则处理的是字典，故将 expressions 订正为 dictionaries。]这仍可以读作一个带回溯的证明搜索算法。证明搜索总会终止，因为按“先比较 $tau$ 的高度、再按类继承的逆序比较”的字典序，前提中的 $Q$ 总是严格小于结论中的：当没有规则适用时，搜索失败；当规则 #rule-name("D-Var") 适用时，搜索以一个成功的推导结束；当规则 #rule-name("D-Proj") 适用时，从目标 $K space tau$ 回溯到前提 $K' space tau$，类型的高度不变。由于 #sf[K] 是 $K'$ 的超类，$K prec K'$，按继承关系的逆序，问题变小了。当 #rule-name("D-OVar-Inst") 适用时，前提要构造类型为 $K_i space tau_j$ 的字典，其中 $tau_j$ 是 $G space g$ 的一个类型实参，高度严格更小。#footnote[译注　原文作“$K' space g$ with $K' prec K$”。按本节对超类关系的定义，$K' prec K$ 方向相反；这里按规则 #rule-name("D-Proj") 写作从 $K space tau$ 到 $K' space tau$，并说明 $K prec K'$。原文末句还说 $tau_j$ “is subtype of $g$”，此处译作“$G space g$ 的一个类型实参”。]

#let gr(x) = text(fill: rgb("#1a9a1a"), x)
#let bl(x) = text(fill: blue, x)
#[*非确定性*] 然而，仅仅要求类实例不重叠，已不足以防止非确定性。例如，§10.2.1 的引言例子定义了两个实例 #gr[EqInt] 和 #gr[OrdInt]，其中后者包含前者的一个实例。因此，类型为 `Eq Int` 的字典既可以直接取 #gr[EqInt]，也可以从 #gr[OrdInt] 中投影出其 `Eq` 子字典，即 `EqOrd Int OrdInt`。#footnote[译注　原文作“a dictionary of type #gr[EqInt] may be obtained … indirectly as #bl[_Eq_] #gr[OrdInt]”，此处把字典类型写作 `Eq Int`，把投影写成 §10.2.1 展开后的代码中的访问函数形式 `EqOrd Int OrdInt`。]事实上，后一种选择可以在编译时归约，与第一种等价。

固定 elaboration 策略可以减少非确定性：把规则 #rule-name("D-Proj") 的使用限制在 $Q$ 形如 $P$ 的情形——即 #rule-name("D-OVar-Inst") 不适用时。不过，既然两条 elaboration 路径等价，额外的灵活性并无害处，对编译器来说也许还是有用的自由。

#[*elaboration 的例子*] 在我们的引言例子中，类型环境 $Gamma_(arrow(H) arrow(h))$ 包含以下绑定。每一行先给出示例中的名称，再给出对应的形式记号和类型。
$
  #bl($sans("equal")$) & eq.delta u_(e q u a l) & quad : quad & forall alpha. italic("Eq") space alpha => alpha -> alpha -> sans("bool"), \
  #gr($sans("EqInt")$) & eq.delta z_(E q)^(I n t) & : quad & italic("Eq") space sans("int") \
  #gr($sans("EqList")$) & eq.delta z_(E q)^(L i s t) & : quad & forall alpha. italic("Eq") space alpha => italic("Eq") space (sans("List") alpha) \
  \
  #gr($sans("EqOrd")$) & eq.delta u_(E q)^(O r d) & : quad & forall alpha. italic("Ord") space alpha => italic("Eq") space alpha \
  #bl($sans("lt")$) & eq.delta u_(l t) & : quad & forall alpha. italic("Ord") space alpha => alpha -> alpha -> sans("bool")
$
展开 `search` 函数体中的 `equal` 调用时，需要在局部上下文 `X, OrdX : Ord X` 中推断类型为 `Eq X` 的字典，所得表达式是 `EqOrd X OrdX`。用形式记号，令 $Gamma = Gamma_(arrow(H) arrow(h)), alpha, z : italic("Ord") space alpha$。#footnote[译注　原文写作 $Gamma_0, alpha, z : italic("Ord") space alpha$，$Gamma_0$ 即上面的 $Gamma_(arrow(H) arrow(h))$。原文前一句说要“为 #gr[EqOrd] $X$ #gr[OrdX] 推断一个字典”，此处译作推断类型为 `Eq X` 的字典、所得表达式为 `EqOrd X OrdX`。]#gr[EqOrd] 对应 $u_(E q)^(O r d)$，推导如下。#footnote[译注　原文把投影规则的第一个前提误排成含两个类型标记的判断 $Gamma tack z : u_(E q)^(O r d) : italic("Ord") space alpha -> italic("Eq") space alpha$，并标为 #rule-name("D-OVar-Inst")。这里按#ref(<fig-dict-algo>) 写成访问函数在环境中的绑定。]
#rules(rule(name: "D-Proj",
  $u_(E q)^(O r d) : forall beta. italic("Ord") space beta => italic("Eq") space beta in Gamma$,
  rule(name: "D-Var", $Gamma tack z : italic("Ord") space alpha$),
  $Gamma tack u_(E q)^(O r d) space alpha space z : italic("Eq") space alpha$))

== Mini-Haskell 的类型推断

我们对 #sf[Mini Haskell] 的表述是显式类型的。由于仍处在类型模式不是一等公民的类 #sf[ML] 类型系统之内，可以省略一部分类型信息。但能省略多少？类声明既定义了字典的结构——一个记录类型定义及其访问函数——又定义了被重载符号的类型模式。由于类 ML 的类型推断无法推断这些重载符号的类型模式，类声明必须保持显式。实例定义被转换为递归的多态定义，在 #sf[ML] 中这需要类型模式标注。所以实例定义也需要显式标注。幸运的是，其余核心语言表达式（实例定义体和程序最后的表达式）都可以省略类型标注。

例如，引言中的示例程序可以更简洁地重写。
```
class Eq (X)  { equal : X -> X -> Bool }
inst Eq (Int)  { equal = primEqInt }
inst Eq (Char) { equal = primEqChar }
inst Lam(X) Eq (X) => Eq (List (X))
  { equal = lam(l_1) lam(l_2) match l_1, l_2 with
      | [],[] -> true | [], _ | _, [] -> false
      | h_1::t_1, h_2::t_2 -> equal h_1 h_2 && equal t_1 t_2 }
class Eq (X) => Ord (X) { lt : X -> X -> Bool }
inst Ord (Int) { lt = (<) }
let rec search x l = match l with [] -> false | h::t -> equal x h || (lt h x && search x t)
let b = search 1 [1; 2; 3];;
```
缺失的类型信息可以通过类型推断重建。#footnote[译注　此处按 §10.2.1 的源程序订正列表相等的方法名、模式分支和有序搜索的递归条件，并省去 `search` 的显式类型实参。]

#[*类型推断*] 在 #sf[Mini Haskell] 中进行类型推断的思路是：字典类型 $K space tau$ 只能出现在类型模式中、不能出现在类型中，可以把它看作一个类型约束，表示_“存在一个类型为 $K space tau$ 的字典”_（译注　原文此处写作 $K space alpha$，与所讨论的 $K space tau$ 不一致）。也就是说，我们可以把类型模式 $forall arrow(alpha). arrow(P) => tau$ 读作约束类型模式
$forall arrow(alpha)[arrow(P)]. tau$，其中 $arrow(P)$ 被看作一个类型谓词，不妨称为字典谓词。因此，我们用字典谓词扩展约束：
$ C ::= dots | K space tau $
对于 ground type $gt$，约束 $K space gt$ 成立，当且仅当能在包含所有类声明和实例声明的初始环境 $Gamma_(arrow(H) arrow(h))$ 中构造一个类型为 $K space gt$ 的字典。形式上，这要求存在字典表达式 $q$，使得 $Gamma_(arrow(H) arrow(h)) tack q : K space gt$。于是类成员约束的可满足性为（右侧是其展开版本；译注　原文右侧前提中的字典误作 $rho$，应为 $q$）：
#rules(
  rule(name: "Instance", $K space phi tau$, $phi tack K space tau$),
  rule(name: "Instance", $Gamma_(arrow(H) arrow(h)) tack q : K space phi tau$, $phi tack K space tau$),
)
我们用蕴涵来推理类成员约束。对每个类声明 $sans("class") K_1 space alpha, dots K_n space alpha => K space alpha space {rho}$，我们有：
#tagged([*(K1)*], $K space alpha forces K_1 space alpha and dots K_n space alpha$)
借助这条规则，可以把任意简单约束集化为规范的约束集。

#proof[
  设 $phi tack K space alpha$，_即_由规则 #rule-name("Instance")，对某个字典 $q$ 有 $Gamma_(arrow(H) arrow(h)) tack q : K space (phi alpha)$。由 $Gamma_(arrow(H) arrow(h))$ 中的类声明，我们知道 $K space alpha$ 是一个记录类型定义，包含类型为 $K_i space alpha$ 的字段 $u_(K_i)^K$。因此，字典值 $q$ 包含类型为 $K_i space (phi alpha)$ 的字段值。所以，对所有 $1..n$ 中的 $i$ 有 $phi tack K_i space alpha$，这蕴涵
  $phi tack K_1 space alpha and dots K_n space alpha$。
]

对每个实例定义 $sans("inst") forall arrow(beta). K_1 space beta_1, dots K_p space beta_p => K space (G space arrow(beta)) space {r}$，我们有
#tagged([*(K2)*], $K space (G space arrow(beta)) equiv K_1 space beta_1 and dots K_p space beta_p$)
借助这条规则，可以把任何类约束分解为简单约束（_即_形如 $K space alpha$ 的约束）的合取。

#proof[
  令 $h$ 为上述实例定义。我们分别证明两个方向。#footnote[译注　原文混用了 $z_h$ 和 $x_h$。下文统一用 $z_h$ 表示实例的字典构造函数，按判断的结果类型在 $phi arrow(beta)$ 处实例化。]

  _情形 $⫣$_：设对 ${1, dots p}$ 中的 $i$ 有 $phi tack K_i space beta_i$。由规则 #rule-name("Instance")，对每个 $i$，存在字典 $q_i$ 使得 $Gamma_(arrow(H) arrow(h)) tack q_i : K_i space (phi beta_i)$。因此，$Gamma_(arrow(H) arrow(h)) tack z_h space (phi arrow(beta)) space q_1 dots q_p : K space (G space (phi arrow(beta)))$，_即_由规则 #rule-name("Instance") 得 $phi tack K space (G space arrow(beta))$。

  _情形 $forces$_：设 $phi tack K space (G space arrow(beta))$，_即_存在字典 $q$ 使得 $Gamma_(arrow(H) arrow(h)) tack q : K space (G space (phi arrow(beta)))$。由类型反演（以及实例声明互不重叠），构建这样的字典的唯一方式是应用 $z_h$。因此，$q$ 必定具有形式 $z_h space (phi arrow(beta)) space q_1 dots q_p$，其中 $Gamma_(arrow(H) arrow(h)) tack q_i : K_i space (phi beta_i)$。由规则 #rule-name("Instance")，这意味着对每个 $i$ 有 $phi tack K_i space beta_i$，这蕴涵 $phi tack K_1 space beta_1 and dots K_p space beta_p$。
]

注意，等价 (K2) 在开放世界假设下（以后可能添加新的实例子句）仍然成立，因为将来的另一个实例定义不能与已有的实例定义重叠。

如果类实例可以重叠，$forces$ 方向就不再成立；此时重写规则
$ K space (G space arrow(beta)) --> K_1 space beta_1 and dots K_p space beta_p $
仍然可靠（逆向蕴涵成立，因此推断出的 typing 仍可靠），但不完备（类型推断可能漏掉一些 typing）。

我们还使用如下等价：对每个类 #sf[K] 和不存在 #sf[K] 的实例的类型构造子 #sf[G]：
#tagged([*(K3)*], $K space (G space arrow(beta)) equiv fls$)
借助这条规则，一旦出现形如 $K space (G space g)$ 的约束、而 #sf[G] 上没有 #sf[K] 的实例，就可以立即报告失败。

#proof[
  $⫣$ 方向是重言式，因此只需证明 $forces$ 方向。用反证法。设 $phi tack K space (G space arrow(beta))$。这蕴涵存在一个字典 $q$ 使得 $Gamma_(arrow(H) arrow(h)) tack q : K space (G space (phi arrow(beta)))$。于是，$Gamma$ 中必定有某个 $z_h$，其类型模式具有形式 $forall arrow(beta). arrow(P) => K space (G space arrow(beta))$，_即_必定存在类 #sf[K] 在 #sf[G] 上的一个实例。
]

注意，在开放世界假设下这一等价只是一个逆向蕴涵：当类型 #sf[G] 上没有 #sf[K] 的实例时，重写规则 $K space (G space arrow(beta)) --> fls$ 仍是可靠的，但它是不完备的。

现在，类型推断所需的一切都已齐备。约束生成不变：见#ref(<fig-cg-sch>)。一个约束类型模式总可以写成 $forall macron(alpha)[P_1 and P_2]. tau$，其中 $ftv(P_1) subset.eq macron(alpha)$ 且 $ftv(P_2) fresh macron(alpha)$（译注　原文前者写作 $in$）。约束 $P_2$ 于是可以被外提到外围上下文（如果有的话），这样我们只剩下
$P_1$，从而得到一个带类型上下文 $arrow(P)$ 的良构类型模式 $forall arrow(alpha). arrow(P) => tau$。

要检查程序 $arrow(H) space arrow(h) space a$ 的良类型性，我们必须检查：每个表达式 $a^h$ 以及表达式 $a$ 在对它们做 elaboration 的环境中都是良类型的。这相当于检查：
- $Gamma_(arrow(H) arrow(h)), Gamma^h tack a^h : tau^h$，其中 $tau^h$ 是给定的。即
  $sans("def") Gamma_(arrow(H) arrow(h)), Gamma^h sans("in") sch(a^h) prec.eq tau^h equiv tru$ 成立；
- 对某个 $tau$ 有 $Gamma_(arrow(H) arrow(h)) tack a : tau$。即
  $sans("def") Gamma_(arrow(H) arrow(h)) sans("in") exists alpha. sch(a) prec.eq alpha equiv tru$ 成立。

然而，仅做类型检查是不够的：类型重建还应当返回显式类型项 $M$，满足 $Gamma tack a leads M : tau$。再对 $M$ 做 elaboration，就得到 System #sf[F] 项 $N$。

#[*类型重建*] 与 §9.3.4 一样，类型重建可以在求解过程中保留 persistent constraints。与 #sf[ML] 中一样，程序可能有多种重建方式，可以要求显式类型的项是规范的、主的，以此解决。

#[*相干性*] 当源语言采用隐式类型时，从源语言到 System #sf[F] 代码的 elaboration 是类型重建与显式类型项的 elaboration 的复合。

因此，即使显式类型项的 elaboration 是相干的，隐式类型项的 elaboration 也未必如此。潜在的问题有两个：
- 语言具有主约束类型模式，但 elaboration 要求无约束的类型模式。
- 歧义可能被非主的类型重建隐藏（并被遗漏）。

#[*顶层未消解的约束*] 我们对类声明和实例定义施加的限制，保证了类型系统具有主约束类型模式（以及主类型重建）。

然而，这并不意味着存在主的_无约束_类型模式。例如，设主约束类型模式是 $forall alpha[K space alpha]. alpha -> alpha$，而类型环境包含类 #sf[K]
的两个实例 $K space G_1$ 和 $K space G_2$。这个类型模式的无约束实例是 $G_1 -> G_1$ 和 $G_2 -> G_2$，但 $forall alpha. alpha -> alpha$ 肯定不是。两个选择都不是主的；更糟的是，它们会展开为语义不同（且不等价）的表达式。这种情况下 elaboration 应当失败。

这个问题可能在 $Gamma_(arrow(H) arrow(h))$ 中对最终表达式 $a$ 进行类型检查时出现，此时要求一个无约束的类型模式 $forall alpha. tau$。它也可能在对实例定义 $h$ 的体进行类型检查时出现，此时要求在 $Gamma_(arrow(H) arrow(h))$ 中有一个显式类型模式 $forall arrow(beta)[arrow(Q)]. tau$，或者等价地，在 $Gamma_(arrow(H) arrow(h)), arrow(beta), arrow(Q)$ 中有一个类型 $tau$。例如，考虑：
```
class Num (X) { 0 : X, (+) : X -> X -> X }
inst Num Int { 0 = Int.(0), (+) = Int.(+) }
inst Num Float { 0 = Float.(0), (+) = Float.(+) }
let zero = 0 + 0;
```
_zero_ 或 _zero_ + _zero_ 的类型是 $forall alpha[italic("Num") space alpha]. alpha$，而 _Num_ $X$ 有若干可能的类实例。因此程序的语义是不确定的。另一个例子是：
```
class Readable (X) { read : descr -> X }
inst Readable (Int) { read = read_int }
inst Readable (Char) { read = read_char }
let v = read (open_in())
```
$v$ 的约束类型模式是 $forall alpha[italic("Readable") space alpha]. alpha$，而类 `Readable` 有多个可选实例。#footnote[译注　原文类型中多写了一层 `unit ->`。这里 `open_in()` 已经被调用并将结果交给 `read`，因此 $v$ 不是函数；带这一层箭头的类型对应 `fun () -> read (open_in())`。]这个程序也被拒绝。

#[*不可访问的约束变量*] 在前面的例子中，不相干源于必须推断无约束的顶层类型模式。类型模式中的_孤立_约束也会带来类似的问题。例如，设
$sans("let") x = a_1 sans("in") a_2$ 展开为
$sans("let") x : forall alpha[K space alpha]. sans("int") -> sans("int") = N_1 sans("in") N_2$。$N_2$ 中 $x$ 的所有应用都会对某个新鲜的 $alpha$
导致一个未消解的约束 $K space alpha$，因为该应用的参数和上下文都不能确定类型参数 $alpha$ 的值。然而，在 $N_1$ 能被执行之前，必须给出一个类型为
$K space tau$ 的字典。

尽管 $N_2$ 中可能根本没有用到 $x$（此时表达式的所有 elaboration 可能是相干的），我们仍可以报错，因为一个无法使用的局部定义肯定没有用处，很可能是程序员的错误。错误可以直接在定义处报告，而不必在 $x$ 的每次使用处报告。

#[*开放世界的观点*] 如果未消解或孤立约束 $K space alpha$ 中的类 #sf[K] 只有唯一的实例 $K space G$，问题在形式上就消失了，因为所有可能的类型重建都是相干的。

然而，出于模块化的考虑，我们可能仍不接受这种情况，因为再加入一个不重叠的、_正确的_实例声明，就会使程序变得有歧义。

形式上，这相当于要求：程序不仅在当前形式下必须是相干的，在加入良类型类定义后的所有可能扩展中也必须是相干的。这就是_开放世界_的观点。

#[*主类型重建的重要性*] 不相干的一个来源是某些类约束仍未确定。某个（通常是任意的）较不一般的 elaboration 可能掩盖这个问题——但源程序仍是不相干的。因此，要检测出语义有歧义的程序，类型重建必须是主的。程序仍然可以特化，但只能在证明其相干之后。这种自由实际上对优化可能非常有用。例如考虑程序
```
let twice = lam(x) x + x in twice (twice 1)
```
其主类型重建是：
```
let twice : All(X) [ Num X ] X -> X = Lam(X) [Num X] lam(x) x + x in
  twice Int (twice Int 1)
```
这个程序是相干的。#footnote[译注　原文把上一行的右括号排在了 `1` 之前，按源项的嵌套调用订正。]它自然地展开为
```
let twice X NumX = lam(x : X) x (plus NumX) x in
  twice Int NumInt (twice Int NumInt 1)
```
然而，它也可以展开为
```
let twice = lam(x : Int) x (plus NumInt) x in twice (twice 1)
```
从而避免了 twice 的泛化；此外，被重载的应用 _plus_ #gr[NumInt] 现在可以静态归约，得到：
```
let twice = lam(x : Int) x Int.(+) x in twice (twice 1)
```

#[*按返回类型重载*] 前面所有有歧义的例子都是按返回类型重载的：例如在 $0 : X$ 中，值 0 的重载类型不受任何参数约束；在
#bl[read] : _descr_ $-> X$ 中，返回类型与参数的类型无关，因而未被确定。

为了避免这种情况，Odersky et al. 建议禁止按返回类型重载：要求类 $K space alpha$ 的被重载符号具有形如 $alpha -> tau$ 的类型。这样，上面的例子都会被这一定义拒绝。

事实上，禁止按返回类型重载——再加上我们前面的限制——就足以保证所有良类型程序都是相干的。此外，这时还可以直接为无类型程序给出语义（当然与通过 elaboration 得到的语义一致）。许多有趣的重载例子实际上都属于这个受限子集。然而，按返回类型重载在一些场合也被认为有用；#sf[Haskell] 允许它，并用默认规则来消解歧义。这在 #sf[Haskell] 社区中仍是一个有争议的设计选择。

== Mini-Haskell 的变体 <gloss-concretization>

#[*改变字典的表示*] 对类 #sf[K] 的被重载方法 $u$ 的调用，展开为 $u$ 对一个类 #sf[K] 的字典表达式 $q$ 的应用 $u space q$。函数 $u$ 和字典的表示都在类
#sf[K] 的 elaboration 中定义，在调用处不需要知道。这为字典的表示留下了一定的灵活性。例如，我们用记录来表示字典，但元组也足够了。

更进一步，字典不必包含方法本身，只需包含足以恢复方法的信息。例如，可以用一棵证明字典存在的推导树代替字典。这棵推导树可以简洁地表示，代替字典本身四处传递，在调用处再被解释，以分派到方法的适当实现。Furuse (2003b) 采用了这样的方法。

这种表示的改变也可以优雅地解释为字典的一种保类型编译，称为 concretization，见 Pottier 和 Gauthier (2006) 的描述。它在某种程度上类似于去函数化，也要求目标语言配备 GADT（原文此处称 _guarded abstract data types_）。

#[*多参数类型类*] 为了允许多参数类型类，我们可以把类定义的语法扩展如下：
$ sans("class") arrow(P) => K space arrow(alpha) space {rho} $
其中 $arrow(P)$ 的自由变量必须在 $arrow(alpha)$ 中被绑定。当前框架很容易扩展到多参数类型类。例如，元素类型为 $E$ 的容器（Collection）可以用类型 $C$
表示，定义如下：
```
class Collection C E { find : C -> E -> Option(E), add : C -> E -> C }
inst Collection (List X) X { find = List.find, add = lam(c)lam(e) e::c }
inst Collection (Set X) X { ... }
```
然而，类 _Collection_ 尚未表达一个预期条件，即每个容器中的元素都属于同一类型。事实上，我们可以定义：
```
let add2 c x y = add (add c x) y
add2 : All(C, E, E') Collection C E, Collection C E' => C -> E -> E' -> C
```
这个定义允许同一个容器接受两种类型的元素。虽然我们一般不这样使用容器，但上述类声明并未排除这种可能。#footnote[译注　原文此处作“This is accepted assuming that collections are heterogeneous. Although, this is unlikely the case, no contradiction can be assumed.”，表述不甚通顺，此处按大意译出。]如果只会提供同质容器的实例，这个类型就过于一般。使用容器时常常会留下未消解的类型参数，而只要告诉系统每个容器的元素类型是唯一的，这些参数就能确定下来。

解决办法是添加一个_函数依赖_，声明容器类型 `C` 决定其元素类型 `E`。
```
class Collection C E | C -> E { ... }
```
于是，由于 $C$ 决定 $E$，同一个 $C$ 的两个元素类型 $E$ 和 $E'$ 必须相等。函数依赖还减少了实例声明之间的重叠，#footnote[译注　原文作“overlapping between class declarations”（类声明之间的重叠）。重叠是就实例而言的，此处译作“实例声明之间的重叠”。]因为一个类有意义的实例变少了。因此，一些在无法表达函数依赖时必须拒绝的例子，现在也可以接受了。

#[*关联类型*] 关联类型是函数依赖的一种替代。它们允许一个类声明自己的_类型_函数。相应地，实例定义除了为被重载符号提供值，还必须为所有关联类型提供定义。

例如，_Collection_ 类变成一个带关联类型定义的单参数类：
```
class Collection C {
  type E : *
  find : C -> E -> Option E
  add : C -> E -> C
}
inst Eq X => Collection (List X) {type E = X, ... }
inst Eq X => Collection (Set X)  {type E = X, ... }
```
关联类型提高了类型类的表达力。#footnote[译注　按上一例的函数依赖 `C -> E`，应以容器 `C` 为类参数，用关联类型给出 `E`。原文颠倒了这两者，列出的两个实例也因而有相同的头部。]

#[*重叠的实例*] 在实践中，人们可能希望有重叠的实例！这似乎与“重叠实例会导致不相干”相矛盾。例如，可以在元素上有序关系的前提下提供集合的泛型实现，同时为位集提供一个更高效的版本。允许重叠实例时，需要进一步的规则来消除重载消解的歧义并保持相干性，例如优先级规则。一种有趣的消解策略是让最具体的匹配优先。

然而，语义因此依赖于特定的消解策略，变得更加脆弱。讨论参见 Jones et al. (1997)。较新的一个提议另见 Morris 和 Jones (2010)。例如，定义：
```
inst Eq(X) { equal = (=) }
inst Eq(Int) { equal = primEqInt }
```
展开后可以同时创建一个泛型字典和一个特化字典。
```
let Eq X : Eq X = { equal = (=) }
let EqInt : Eq Int = { equal = primEqInt }
```
这样，#gr[EqInt] 和 #bl[_Eq_] _Int_ 的类型都是 #bl[_Eq_] _Int_，但两个字典的实现不同。

#[*较难取消的限制*] 我们对类型类的定义作了若干限制。其中一些只需付出可接受的复杂性代价即可取消；另一些即使放宽在理论上有意义，在实践中也会带来严重困难。

例如，若允许类型模式包含形如 $K space tau$ 的约束，放宽原有的 $K space alpha$ 限制，会影响语言的许多方面，保证约束求解和字典的 elaboration 都能终止也会变得困难得多。

允许形如 $sans("inst") forall arrow(beta). space arrow(P) => K space tau space {r}$#footnote[译注　原文误将方法记录写作行类型 ${rho}$。]的类实例，其中 $tau$ 是 $G space g$ 而不仅仅是 $G space arrow(beta)$，将使检查类实例的不重叠变得困难。

== modular implicits：类型类的一种替代 <gloss-modular-implicits>

本节我们介绍 #sf[OCaml] 中类型类的一种替代，称为 modular implicits。

==== modular implicits 的由来

由于类型类实例展开为由值组成的字典，Dreyer et al. (2007) 注意到可以用 #sf[ML] 的模块和函子表示和构建类型类的实例，从而模拟 #sf[Haskell] 的类型类——只是所有信息都是显式的，_即_直接在 #sf[ML] 中写出展开后的代码。#footnote[译注　原文作“the #sf[ML] modules and functions”，此处按 #sf[ML] 模块系统的术语译作“模块和函子”（functors）。]

术语_隐式值_指一种由类型构建值的机制。这要求先有办法填充一个定义环境，之后再用它由类型构建隐式值。也就是说，程序可以为应根据其类型补全的值引入隐式或显式的占位符。

隐式值最早在 #sf[Scala] 语言中用于隐式转换。然后 Oliveira et al. (2010) 意识到它们实际上可以模拟 #sf[Haskell] 风格的类型类。这一思想后来脱离 #sf[Scala] 得到进一步发展 (Oliveira et al., 2012)，最近又在隐式演算 COCHIS 中得到形式化 (Schrijvers et al., 2017)。

White et al. (2014) 指出，在 #sf[OCaml] 中，把类型类编码为隐式模块而不是隐式值其实更为恰当。他们探索了这样一种机制，并在 #sf[OCaml]
的一个原型扩展中实现了它，称为 modular implicits。这个原型虽然很有前景，却一直被搁置，直到最近 modular implicits 才重新受到关注。

==== modular implicits 的分解

#sf[OCaml] 中的 modular implicits 使用的是隐式的_模块_值，而不是_表达式_值。按这种观点，源程序中的隐式模块应当展开为显式模块。不过，对 modular implicits 做 elaboration 时使用的目标语言是 #sf[OCaml] 的一个扩展，称为 modular explicits；之后程序可以作为普通的 #sf[OCaml] 代码编译。

更确切地说，modular implicits 的设计可以分解为三步：
- _modular explicits_：模块系统的一个扩展，加入了依赖模块的函数，使核心语言与模块子语言之间的交互更方便。
- _隐式模块_（implicit modules）：能够利用预先声明的隐式模块数据库和模块应用，根据签名推断出模块。
- _modular implicits_：能够推断出传给核心语言一等函数的模块参数。难点在于隐式模块的 elaboration 与核心语言类型推断之间的交互。

modular implicits 的 elaboration 当然应当是可靠的，_即_展开后的模块在其上下文中应当是良类型的。elaboration 还应当是相干的，_即_只有当所有可能的 elaboration 都观察等价时才成功，从而保证语义良定义。

#[*相干性*] 相干性当然是不可判定的，但可以近似。一个简单的近似是：要求每个隐式模块只有唯一的模块表达式。由于推断出的模块表达式只由已声明可用作隐式的模块的应用组成，这一限制并不算过分。

不过，为了支持 applicative functor，模块系统已经在跟踪模块身份的一种近似。可以复用它来接受更多相干的情形：如果两个模块表达式不同，但类型检查能证明它们是同一个模块的别名，那么它们是等价的，不会引起相干性问题。

#[*类型推断与模块 elaboration 之间的交互*] 由于模块可以通过局部模块绑定或依赖模块的函数出现在核心层表达式中，它们的签名可能依赖于表达式的类型；反过来，表达式的类型显然依赖于模块的签名。因此，elaboration 与核心语言的类型推断相互依赖。

为了协调这些依赖，可以强制类型推断按某种顺序进行，_例如_使用双向定型，或者像 #sf[OCaml] 中处理多态方法和多态函数参数那样使用
let-directional typing，由 let 绑定决定推断方向。

不过，O’Brien et al. (2025) 提出的 omnidirectional type inference 或许是最好的办法。

==== 原型

支持 modular explicits 的 #sf[OCaml] 实验版本可以如下安装：
```sh
opam repo add modular-variants git+https://github.com/samsa1/modular-compiler-variants.git
opam switch create modular-implicits \
  --repos modular-variants,default 5.5.0+dev+modular-implicits
```
它完整地实现了 modular explicits。然而，modular implicits 的实现仍在进行中，尚不完整：elaboration 目前限于带非参数化抽象类型的模块；目前用语法相等而不是模块身份来检查相干性；终止性检查器的能力仍然有限；与核心语言的交互还没有很好地协调，在很大程度上依赖于类型推断的进行顺序。

下面的例子都是在这个原型中运行的。

=== 依赖模块的函数

#sf[OCaml] 已经支持一等模块，_即_把模块打包成一等值，从而可以作为参数传给核心语言的函数。相关构造为
- (*module* P : S)，其中 $P$ 是一个模块路径，$S$ 是其签名，它把模块 $P$ 打包为类型为 (*module* S) 的核心层值。
- *let module* X = (*val* v : S) *in* $e$ 将类型为 (*module* S) 的一等模块值 $v$ 解包，并在 $e$ 中把所得模块绑定到签名为 $S$ 的 $X$。
- *fun* (*module* X : S) $-> e$ 是 *fun* x $->$ *let module* X = (*val* x : S) *in* $e$ 的简写。
- 当签名 $S$ 可由上下文得知时可以省略。

一等模块类型 (*module* S) 的签名 $S$ 实际上必须解析为一个名字路径。它要么是一个路径 $P$，要么是一个带 *with* 约束的路径，形如
P *with type* $(t_i = tau_i)^(i in I)$。这样就可以方便地把 (*module* S) 当作核心类型来操作。

一个接受一等模块作为参数的函数 *fun* (*module* X : S) $-> e$ 具有形如 (*module* S) $-> tau$ 的类型。因此 $tau$ 不能引用 $X$ 中定义的类型 $t$，例如 $X.t$。modular explicits 为 #sf[OCaml] 加入了依赖模块的函数，允许这种依赖。于是 *fun* (*module* X : S) $-> e$ 的类型将是一个依赖模块的箭头 (*module* X : S) $-> tau$，其中 $X$ 现在可以出现在 $tau$ 中。#footnote[译注　本小节按 #sf[OCaml] 的实际语法及下文简短记号的说明订正了几处构造。原文分别写作：*let module* X = (*val* v : *module* S) *in* $e$；*fun* (X : *module* S) $-> e$，并说它是 *fun* x $->$ *let* X = (*val* x : S) *in* $e$ 的简写；接受一等模块的函数及依赖模块的函数也写作 *fun* (X : *module* S) $-> e$；依赖模块的箭头写作 (X : *module* S) $-> tau$。]

另一种更简短的语法是：
- *fun* {X : S} $-> e$ 表示依赖模块的函数 *fun* (*module* X : S) $-> e$，
- {X : S} $-> tau$ 表示依赖模块的箭头 (*module* X : S) $-> tau$，
- $e$ {P} 表示依赖模块的应用 $e$ (*module* P)。

不过要注意记号必须一致：用简短记号声明的依赖模块的函数，也应当用简短记号来应用。

=== modular implicits 的应用示例

下面的例子用 modular implicits 模拟了类型类所支持的特设而有结构的重载。

==== 模拟 stringable 类型类 #h(1fr) #text(weight: "regular")[（源代码 #link("https://pauillac.inria.fr/~remy/mpri/stringable.ml")[`stringable.ml`]）]

类型类最简单的例子之一是可转为字符串的值。借这个例子可以介绍用 modular implicits 编码类型类的模式。

stringable 模块是这样的模块：它定义了一个类型 $t$，以及一个把类型 $t$ 的值转换为字符串的函数 `to_string`。我们首先定义 stringable 模块的类型：
```ocaml
module type Stringable = sig type t val to_string : t -> string end
```
标准库的模块 `Int` 和 `Bool` 已经满足这个接口。我们声明它们可以被隐式地使用：
```ocaml
module implicit Int = Int
module implicit Bool = Bool
```
字符串模块没有这样的函数，我们来加一个：
```ocaml
module implicit String = struct include String let to_string s = s end
```
一个_重载的_函数#footnote[按照约定，我们用字符 `_` 结尾来命名重载函数标识符，以提醒它们期望一个隐式模块作为参数。（这也可以避免遮蔽不带下划线的同名标识符。）] `to_string_` 只是一个依赖模块的函数，它期望一个签名为 `Stringable` 的_隐式_模块参数，并返回其 `to_string` 实现：
```ocaml
let to_string_ ?{X : Stringable} x = X.to_string x
```
我们写 `?{X : Stringable}` 而不是 `{X : Stringable}`，表示模块参数是隐式的。现在，同一个函数可以分别应用于整数、字符串和布尔值。#footnote[译注　原文作“apply it both to integers and booleans”，此处按下例补上字符串。]
```ocaml
let hellows = [ to_string_ 1; to_string_ "hellow"; to_string_ true; ]
```
展开后的代码将是#footnote[译注　原代码中第三个元素写作 `to_string ?{Bool} true`，漏了下划线，此处按前两个元素订正为 `to_string_`。]
```ocaml
let hellows = [ to_string_ ?{Int} 1; to_string_ ?{String} "hellow"; to_string_ ?{Bool} true; ]
```
这里参数外面的花括号表示隐式参数被显式地传递。有了 `to_string_`，很容易定义一个重载函数 `show_`，把参数的字符串表示打印到 stdout：
```ocaml
let show_ ?{X : Stringable} (x : X.t) = print_endline (to_string_ x)
```
可以定义一个函子，把 stringable 能力提升到 stringable 类型的序对上：给定两个 stringable 模块 `X` 和 `Y`，它返回类型 `X.t * Y.t` 的一个
stringable 模块。#footnote[译注　本节按作者配套的 `stringable.ml` 订正以下两个函子：原代码中 `Stringable_Pair` 和 `Stringable_List` 的参数写作隐式参数 `?{X : Stringable}`、`?{Y : Stringable}`，此处改为 `{X : Stringable}`、`{Y : Stringable}`，并在结构体中加入 `module implicit X = X`（和 `module implicit Y = Y`），将参数显式纳入隐式模块的搜索范围；原代码中的 `(string_ y)` 订正为 `(to_string_ y)`；`String.concat "; " List.map (…) l` 补上了 `List.map (…) l` 外的括号。]
```ocaml
module implicit Stringable_Pair {X : Stringable} {Y : Stringable}
  : Stringable with type t = X.t * Y.t = struct
  module implicit X = X
  module implicit Y = Y
  type t = X.t * Y.t
  let to_string ((x, y) : t) = Printf.sprintf "(%s, %s)" (to_string_ x) (to_string_ y)
end
```
类似地，我们把 stringable 能力扩展到列表：
```ocaml
module implicit Stringable_List {X : Stringable}
  : Stringable with type t = X.t list = struct
  module implicit X = X
  type t = X.t list
  let to_string l =
    Printf.sprintf "[ %s ]" (String.concat "; " (List.map (fun (x : X.t) -> to_string_ x) l))
end
```
我们来试一试：
```ocaml
let () = show_ [ ("Really cool", [0, true; 1, false; 2, true]) ]
```

#exercise(id: "stringable")[预测输出结果，并写出展开后的代码。]

#[*局部实例*] 可以局部地重新定义一个实例，事后改变行为。例如，如果想给字符串加上引号再打印，可以这样做：#footnote[译注　原代码写作 `struct type t let to_string x = "\"" ^ x "\"" end`，此处按 `stringable.ml` 订正为 `include String`，并补上第二个 `^`。]
```ocaml
let () =
  let module implicit String = struct include String let to_string x = "\"" ^ x ^ "\"" end in
  show_ [ ("Really cool", [0, true; 1, false; 2, true]) ]
```

==== 模拟 Eq 和 Ord 类 #h(1fr) #text(weight: "regular")[（源代码 #link("https://pauillac.inria.fr/~remy/mpri/eq_ord.ml")[`eq_ord.ml`]）]

我们用 Eq 和 Ord 类型类的引言例子来说明如何用 modular implicits 模拟继承。我们首先为带相等的类型定义签名 _Eq_，并引入重载函数 `equal_`：
```ocaml
module type Eq = sig type t val equal : t -> t -> bool end
let equal_ ?{X : Eq} x = X.equal x
```
恰好模块 `Int` 和 `Char` 已经带有函数 `equal`。我们用这两个模块为整数和字符提供相等比较：
```ocaml
module implicit Eq_Int  : Eq with type t = int  = Int
module implicit Eq_Char : Eq with type t = char = Char
```
现在把相等提升到列表，递归地定义列表上的相等：
```ocaml
module Eq_list {X : Eq} : Eq with type t = X.t list = struct
  type t = X.t list
  let rec equal x y =
    match x, y with
    | [], [] -> true
    | (hx : X.t) :: tx, hy :: ty -> equal_ hx hy && equal tx ty
    | _ -> false
end
```
事实上，也可以在模块层面使用递归。原则上，我们应当能够写成如下形式：
```ocaml
module rec implicit Eq_List' {X : Eq} : Eq with type t = X.t list = struct
  type t = X.t list
  let equal (x : t) y =
    match x, y with
    | [], [] -> true
    | hx :: tx, hy :: ty -> equal_ hx hy && equal_ tx ty
    | _ -> false
end
```
然而，目前不能定义隐式的递归模块，只好写成：
```ocaml
module Eq_List' {X : Eq} : Eq with type t = X.t list = struct
  module rec FX : Eq with type t = X.t list = struct
    type t = X.t list
    module implicit FX = FX (* this should be automated *)
    let equal (x : t) y =
      match x, y with
      | [], [] -> true
      | hx :: tx, hy :: ty -> equal_ hx hy && equal_ tx ty
      | _ -> false
  end
  include FX
end
```
还可以在支持相等比较的类型上定义一个重载的搜索函数。#footnote[译注　原文作“on values equipped with an ordering”（在带序的值上），但下面的 `search_` 只要求 `Eq`，此处据代码译出。]
```ocaml
let search_ ?{X : Eq} (x : X.t) =
  let rec search_list l =
    match l with
    | [] -> None
    | h::t -> if equal_ x h then Some t else search_list t
  in search_list
```
并测试它：
```ocaml
let _ = search_ 2 [1; 2; 3; 4], search_ 'x' ['y'; 'e'; 's']
```

#[*继承*] 现在为序提供一个继承相等的模块签名，做法是在其中包含一个实现相等的子模块。
```ocaml
module type Ord = sig
  type t
  module Eq : Eq with type t = t
  val lt : t -> t -> bool
end
```
我们照常定义一个重载的比较函数。
```ocaml
let lt_ ?{X : Ord} x y = X.lt x y
```
我们还引入一个隐式模块，它可以自动从带序的模块中取出相等子模块：
```ocaml
module implicit EqOrd (X:Ord) = X.Eq
```
现在我们为整数、字符和列表实现序：
```ocaml
module implicit Ord_Int =
  struct module Eq = Eq_Int type t = Eq.t let lt = (<) end
module implicit Ord_Char =
  struct module Eq = Eq_Char type t = Eq.t let lt = (<) end

module implicit Ord_List {X : Ord} : Ord with type t = X.t list = struct
  type t = X.t list
  module Eq = Eq_list(X.Eq)
  let rec lt x y =
    match x, y with
    | [], [] -> false
    | (hx : X.t)::tx, hy::ty -> lt_ hx hy || (equal_ hx hy && lt tx ty)
    | _ -> false
end
```
还可以用严格小于和相等定义非严格序（小于等于）。#footnote[译注　原文作“We may defined the non-strict equality on modules with an ordering”，误作“非严格的相等”，此处按代码译为非严格序。上例中的 `lt` 在两个列表中恰有一个为空时总是返回 `false`，因而没有给出列表上的全序。]
```ocaml
let leq_ ?{X : Ord} (x : X.t) y = lt_ x y || equal_ x y
```
作为最后一个例子，我们定义一个单子接口#footnote[译注　原文代码块漏排了首行 `module type Monad = sig`，此处补出。]：
```ocaml
module type Monad = sig
  type 'a t
  val bind : 'a t -> ('a -> 'b t) -> 'b t
  val return : 'a -> 'a t
end
```
例如，我们可以定义异常单子：
```ocaml
module implicit Mexn = struct
  type 'a t = Val of 'a | Exn
  let bind c f = match c with Val x -> f x | Exn -> Exn
  let return v = Val v
end
```
还可以定义一个适用于任意单子的列表折叠函数。
```ocaml
let fold_ ?{M : Monad} f v =
  let ( let* ) = M.bind in
  let rec fold acc = function
    | [] -> M.return acc
    | x::xs ->
        let* acc = f acc x in fold acc xs in
  fold v
```
原则上，应当自动推断出该用哪个单子结构：
```ocaml
let s = fold_ (fun x y -> if y > 0 then Val (x / y) else Exn) 126 [2;3]
```
遗憾的是，原型尚未实现带参数化类型的 elaboration，所以目前必须显式地传递它：
```ocaml
let s = fold_ ?{Mexn} (fun x y -> if y > 0 then Val (x / y) else Exn) 126 [2;3]
```

=== 相干性 <gloss-applicative-module>

语义的相干性要求程序的各种 elaboration 结果都具有相同的含义。最简单的做法是保证每个隐式参数只有唯一的 elaboration。

然而，这还不够。事实上，按照上面的构造，我们在扩展一个结构时包含了其父结构，同时又提供了对这个子结构的隐式访问。

例如，`Ord_Int` 模块包含其父模块 `Eq_Int`，我们可以用 `EqOrd` 函子隐式地取出它。因此，为 `Eq with type t = int` 补全一个模块有两个解：`Eq_Int` 和 `EqOrd(Ord_Int)`。#footnote[译注　原文本段和下一段把这两个解写作 `Eq_int` 和 `EqInt(Ord_int)`，此处按上文的模块名和下面的错误信息订正为 `Eq_Int` 和 `EqOrd(Ord_Int)`。]这本来不成问题，因为两者返回的是同一个模块，即 `Eq_Int`。

幸运的是，transparent ascription——对 applicative module 的别名机制的一种扩展 (Blaudeau et al., 2024)——能更精确地跟踪模块身份，从而静态地推断出
`Eq_Int` 和 `EqOrd(Ord_Int)` 实际上具有相同的身份。

原型中尚未实现这一点，因此下面的表达式会失败：
```ocaml
let b = equal_ 1 2
```
并报告歧义，错误信息很冗长：
```
91 | let b = equal_ 1 2
             ^^^^^^
Error: Inference of signature sig type t = int val equal : t -> t -> bool end
         failed because inference could not make any more progress.
         Final state was : ?1.
         ?1 awaited an argument of signature:
              sig type t = int val equal : t -> t -> bool end
         It can be filled by either  Eq_Int  or  EqOrd(Ord_Int).
```

#heading(level: 2, numbering: none, outlined: false)[结论] <gloss-ch10-conclusion>

#[*方法即重载函数*] 面向对象的一种做法是把方法看作重载函数：对象携带类标签，运行时可以用它找到最佳匹配的定义。Millstein 和 Chambers (1999)
详细研究了这一方法。另见 Bonniot (2002, 2005)。

#[*小结*] 对多态语言来说，静态重载虽然仍有用处，却不是令人完全满意的方案。把重载消解推迟到运行时的动态重载更有吸引力。

类型类在 #sf[Haskell] 语言中的实现已被证明相当成功：它是一种实用、通用而强大的动态重载方案，而且与类 ML 的类型推断结合得较好。此后它还被若干其他语言采用。

然而，除了人人认同的最简单的重载情形，一些有用的扩展往往带来严重的缺点，最佳的设计折中尚无定论。#sf[Haskell] 的设计决策常常偏向表达力，随之失去了最初极简设计的一些性质和规范性。

动态重载是 elaboration 的一个典型而优雅的应用。原则上，程序员可以手工写出展开后的程序，显式地构建并四处传递字典，但这既繁琐又棘手，容易出错，还会使代码变得晦涩。elaboration 机制则自动完成这一切：（在极简设计中）不做任意的选择，只进行保持源程序结构的局部变换。

隐式值提供了一种更一般的重载形式，可以模拟类型类，但本身的结构性较弱，需要用户自行遵循相应的编程模式。

把隐式值限制为模块表达式，可以借助模块结构中的类型定义重新获得一定的控制。在这方面，modular implicits 更接近 Coq 中的 canonical structures
和 Scala 中的 implicits，尽管它们的消解策略各不相同。

#[*延伸阅读*] 关于 #sf[Haskell] 风格重载的完整解释，参见 Odersky et al. 的 _The essence of Haskell_。另见 Jones 的专著 _Qualified types: theory
and practice_。关于重载的演算，参见 Castagna (1997) 提出的 #sf[ML&] 演算。

Coq 最近也加入了类型类 (Sozeau and Oury, 2008)。有趣的是，证明项的 elaboration 不必是相干的，因此这是重载的一种更简单的情形。

#pagebreak(weak: true)
== 省略的证明与习题解答

#solution(id: "stringable")[
  结果是在 stdout 上打印如下一行：
  ```
  [ (Really cool, [ (0, true); (1, false); (2, true) ]) ]
  ```
  展开后的代码是：
  ```ocaml
  let () =
    show_ ?{Stringable_List
             (Stringable_Pair (String)
                (Stringable_List (Stringable_Pair (Int) (Bool))))}
      [ ("Really cool", [0, true; 1, false; 2, true]) ]
  ```
]

// ---------------------------------------------------------------------------
#heading(numbering: none)[附录　正文保留的英文术语]

本表按主题列出讲义中保留英文的术语。释义取正文中的用法，节号链接到相关讨论。

#{
  set par(first-line-indent: 0pt, justify: false)
  set text(size: 9.5pt)
  let terms(..cells) = table(
    columns: (1.1fr, 2fr, auto),
    align: (left, left, right),
    stroke: none, inset: (x: 3pt, y: 4pt),
    table.header([*英文术语*], [*本文中的含义*], [*正文节号*], table.hline(stroke: 0.5pt)),
    ..cells.pos(),
  )

  heading(level: 2, numbering: none)[类型、多态与求值]
  terms(
    [HOAS（higher-order abstract syntax）], [用宿主语言的绑定来表示对象语言的绑定。例如用 OCaml 函数的形参表示一个 $lambda$-项所绑定的变量。], [#ref(<gloss-hoas>, supplement: none)],
    [call/cc], [call-with-current-continuation 的简写。它把当前续延作为值传给函数，调用该续延就能回到捕获时的控制上下文。], [#ref(<gloss-typing>, supplement: none)],
    [typing], [使 $Gamma tack M : tau$ 成立的一对 $(Gamma, tau)$，同时记录项的类型和它所依赖的环境。], [#ref(<gloss-typing>, supplement: none)],
    [principal typing；principal typings property], [若一个项的某个 typing 的所有实例恰好就是该项的全部 typing，则前者是它的 principal typing。若每个良类型项都有这样的 typing，系统就具有这一性质。], [#ref(<gloss-principal-typing>, supplement: none)],
    [latent effect], [求值函数本身时尚未发生、调用它时才可能发生的效应，例如抛出异常。], [#ref(<gloss-latent-effect>, supplement: none)],
    [inhabitant], [具有给定类型的项。例如恒等函数具有类型 $forall alpha. alpha -> alpha$。], [#ref(<gloss-inhabitant>, supplement: none)],
    [free theorem], [仅由多态类型及其参数性就能推出的行为性质，无须检查函数实现。正文也用 Theorems for free 作标题。], [#ref(<gloss-inhabitant>, supplement: none)、#ref(<gloss-free-theorem>, supplement: none)],
    [retyping context；retyping function], [前者包住一个项，改变其类型并保持类型擦除结果。后者用函数表达这种变换。], [#ref(<gloss-retyping-context>, supplement: none)、#ref(<gloss-retyping-fn>, supplement: none)],
    [type containment], [Mitchell 定义的类型间关系，允许在类型内部变换量词等结构，以获得更一般的实例关系。], [#ref(<gloss-type-containment>, supplement: none)],
    [non-expansive term；expansive expression], [前者属于语法上可保证求值时不分配新引用单元的一类项。超出这一类的表达式在值限制中按 expansive expression 处理。], [#ref(<gloss-non-expansive-term>, supplement: none)],
    [exposed], [在这里指不位于任何 $lambda$-抽象之下的子项。放宽值限制时要检查这类子项中类型变量的出现位置。], [#ref(<gloss-non-expansive-term>, supplement: none)],
    [type-and-capability system], [在类型之外追踪程序持有哪些操作权限，以判断哪些表达式可能分配或修改状态。], [#ref(<gloss-non-expansive-term>, supplement: none)],
  )

  heading(level: 2, numbering: none)[闭包转换、GADT 与高阶类型]
  terms(
    [CPS（continuation-passing style）], [把“取得结果之后还要做什么”写成显式的续延参数。函数把结果传给续延，函数调用都处在尾位置。], [#link(<gloss-cps>)[#text(fill: black)[5（引言）]]],
    [closure-passing；environment-passing], [两种闭包布局。前者把代码指针和环境放在同一块内存中，后者让闭包指向单独存放的环境。], [#ref(<gloss-closure-passing>, supplement: none)],
    [fix-pack], [递归闭包的一种编码，在环境中预留指回闭包本身的字段，供递归调用使用。], [#ref(<gloss-fix-pack>, supplement: none)],
    [object-as-record-of-methods；object-as-record-of-functions], [把对象表示为一组可调用成员组成的记录。讲义用这两种说法联系方法调用、闭包和相互递归函数的表示。], [#ref(<gloss-closure-passing>, supplement: none)、#ref(<gloss-object-encoding>, supplement: none)],
    [iso-existential type], [通过声明引入的存在类型。打包和解包操作显式地联系抽象类型与其表示。], [#ref(<gloss-iso-existential-type>, supplement: none)],
    [coercion；equality coercion], [在 System Fc 中，两个类型相等的证据可以显式地作用于项，使它按另一侧的类型使用。], [#ref(<gloss-coercion>, supplement: none)],
    [outside-in], [GADT 类型推断中的策略，让类型信息从外部流入引入局部相等假设的上下文。], [#ref(<gloss-coercion>, supplement: none)],
    [ambivalent types], [处理 GADT 所引入的局部类型相等时，用来刻画哪些类型出现位置可能有歧义、需要标注的机制。], [#ref(<gloss-coercion>, supplement: none)],
    [kind；kinding], [kind 对类型表达式分类。例如，接收普通类型并返回普通类型的构造子具有箭头形的 kind。kinding 判断给出类型表达式所属的 kind。], [#ref(<gloss-kind>, supplement: none)],
    [small kind；large kind], [直谓 kind 多态中的两个层次。small kind 可以作为量化变量的取值，允许对这些变量作全称量化的是 large kind。], [#ref(<sec-fw-kinds>, supplement: none)],
    [equirecursive kinds], [把递归 kind 与其展开视为相等，因而 kind 本身也能满足递归方程。], [#ref(<gloss-equirecursive-kinds>, supplement: none)],
    [productive；guarded recursive kinds], [前者要求递归 kind 的展开是受控的（有产出的），使类型相等仍有良好定义；后者指采用守卫条件的递归 kind。], [#ref(<gloss-equirecursive-kinds>, supplement: none)],
    [generative functor；applicative functor], [在 ML 模块系统中，前者每次应用都能产生新的抽象类型。后者应用于同一模块参数时，结果中的对应抽象类型相容。], [#ref(<gloss-generative-functor>, supplement: none)],
  )

  heading(level: 2, numbering: none)[逻辑关系]
  terms(
    [bisubstitution], [把每个程序变量映到一对相关值。取各对的左、右分量便得到两个代换，分别用于待比较的两个项。], [#ref(<gloss-bisubstitution>, supplement: none)],
    [Identity extension], [若用观察等价解释每个类型变量，则整个类型的关系解释也给出代换后类型上的观察等价。], [#ref(<gloss-identity-extension>, supplement: none)],
    [step-indexing；step-indexed logical relations], [用自然数标记关系可观察多少步。处理递归类型时，展开一次就消耗一步，从而可以按索引递归定义关系。], [#ref(<gloss-step-indexing>, supplement: none)],
  )

  heading(level: 2, numbering: none)[约束求解与类型重建]
  terms(
    [ground type；ground assignment], [在第 9 章的一阶约束中，ground type 是不含变量的类型。ground assignment 为每个类型变量指定这样的类型。], [#ref(<gloss-ground-type>, supplement: none)],
    [ground typing], [环境中的各个类型以及项的结果类型都是 ground type 的 typing。], [#ref(<gloss-ground-typing>, supplement: none)],
    [ground instance], [类型模式实例化后得到的不含变量的类型。], [#ref(<gloss-ground-instance>, supplement: none)],
    [solved form], [约束重写达到的范式。在讲义的求解系统中，它要么是 false，要么可满足。], [#ref(<gloss-solved-form>, supplement: none)],
    [multi-equation], [类型的多重集，要求其中所有类型相等。合一算法用它取代普通的二元等式。], [#ref(<gloss-solved-form>, supplement: none)],
    [extrusion；fusion], [前者在满足变量新鲜条件时扩大存在量词的作用域。后者合并含有同一变量的 multi-equation。], [#ref(<gloss-solved-form>, supplement: none)],
    [decomposition；naming], [前者把同一构造子的两个应用分解为对应参数间的等式。后者给非变量类型参数引入新变量及相应等式。], [#ref(<gloss-solved-form>, supplement: none)],
    [clash；occurs check], [前者检测不同构造子被迫相等的冲突。后者检测迫使类型包含自身的循环，在有限类型模型中这种约束无解。], [#ref(<gloss-solved-form>, supplement: none)],
    [partial occurs check], [只在部分类型结构内追踪循环。讲义的 OCaml 例子在遇到对象或变体类型时停止检查。], [#ref(<gloss-partial-occurs-check>, supplement: none)],
    [error propag.；administrative rules], [error propag. 将失败传播到整个约束。三条整理规则 elim dupl.、elim triv.、elim true 分别消去重复项、平凡约束和合取中的 true。], [#ref(<gloss-solved-form>, supplement: none)],
    [most general unifier（MGU）], [使等式成立的最一般代换。其他任何合一子都可由它再复合一个代换得到。], [#ref(<gloss-most-general-unifier>, supplement: none)],
    [principal；principality], [在这里，若其他每个类型重建都是某个重建的特例，就称该重建是 principal。principality 指存在这种最一般结果的性质。], [#ref(<gloss-ground-instance>, supplement: none)、#ref(<gloss-principal>, supplement: none)],
    [persistent constraint], [求解时保留的约束结点，用来记录源程序的绑定或实例化位置，供之后重建显式类型项。], [#ref(<gloss-principal>, supplement: none)],
    [resolved；resolved form], [resolved 标记已经处理、为类型重建而保留的结点。从 resolved form 去掉这类结点，就得到等价的 solved form。], [#ref(<gloss-principal>, supplement: none)],
    [semi-unification], [求一个共同代换，使每个指定的类型实例关系都成立。讲义用它说明带多态递归的类型推断为何不可判定。], [#ref(<gloss-semi-unification>, supplement: none)],
    [MLF], [为部分类型推断设计的 System F 扩展。程序员只需标注被多态使用的函数参数，系统推断其余类型信息。], [#ref(<gloss-mlf>, supplement: none)],
    [contractive], [这里对递归类型体的限制要求其最外层是类型构造子应用，例如展开一步就能看到和类型。], [#ref(<gloss-partial-occurs-check>, supplement: none)],
  )

  heading(level: 2, numbering: none)[重载、字典与模块]
  terms(
    [typecase], [按运行时类型选择执行分支。例如，重载运算可以根据传入的类型选择实现。], [#ref(<gloss-typecase>, supplement: none)],
    [elaboration], [依据类型信息把源表达式变成内部语言中的显式表达式。例如，将重载方法调用展开为带字典参数的函数应用。], [#ref(<gloss-elaboration>, supplement: none)],
    [name mangling], [将类型等信息编码进标识符或符号名（如 print_int、print_string 或编译器生成的链接名），以区分不同类型上的同名操作。], [#ref(<gloss-polytypic-function>, supplement: none)],
    [polytypic function], [按类型结构定义的函数。由基本类型以及和、积等构造上的规则，就能得到它在复合类型上的行为。], [#ref(<gloss-polytypic-function>, supplement: none)],
    [concretization], [改变类型类字典表示的一种保类型编译。例如传递构造字典的推导树，再解释它以选择方法实现。], [#ref(<gloss-concretization>, supplement: none)],
    [guarded abstract data types], [讲义在讨论 concretization 时对 GADT 所用的原文名称，指可用守卫条件约束构造子结果类型的广义代数数据类型（原文将 algebraic 写作 abstract）。], [#ref(<gloss-concretization>, supplement: none)],
    [modular implicits；modular explicits], [前者根据所需签名推断隐式模块参数；后者提供可显式传递模块参数的依赖函数，作为展开后的目标语言构造。], [#ref(<gloss-modular-implicits>, supplement: none)],
    [let-directional typing；omnidirectional type inference], [前者以 let 绑定确定类型信息传播的方向。后者允许多个方向的信息共同参与推断，用于协调核心语言与模块之间的依赖。], [#ref(<gloss-modular-implicits>, supplement: none)],
    [applicative module；transparent ascription], [在 applicative 模块语义中能追踪由同一模块路径决定的类型身份。transparent ascription 使签名约束后仍可追踪模块身份，有助于辨认别名。], [#ref(<gloss-applicative-module>, supplement: none)],
    [canonical structures；implicits], [Coq 的 canonical structures 利用已登记的结构求解推断中的未知量；Scala 的 implicits 则按所需类型查找可用的隐式值。], [#link(<gloss-ch10-conclusion>)[#text(fill: black)[10（结论）]]],
  )
}

#heading(numbering: none)[参考文献]

#[
  #set par(first-line-indent: 0pt, hanging-indent: 1.5em, justify: false)
  #set text(size: 0.9em, lang: "en")

  #link("http://research.microsoft.com/Users/luca/Papers/PrimObj1stOrder.pdf")[▷] Martín Abadi and Luca Cardelli. A theory of primitive objects: Untyped and first-order systems. _Information and Computation_, 125(2):78–102, March 1996.

  #link("http://research.microsoft.com/Users/luca/Papers/PrimObj2ndOrder.pdf")[▷] Martín Abadi and Luca Cardelli. A theory of primitive objects: Second-order systems. _Science of Computer Programming_, 25(2–3):81–116, December 1995.

  #link("http://ttic.uchicago.edu/~amal/papers/tccpoe.pdf")[▷] Amal Ahmed and Matthias Blume. Typed closure conversion preserves observational equivalence. In _ACM International Conference on Functional Programming (ICFP)_, pages 157–168, September 2008.

  #link("http://doi.acm.org/10.1145/165180.165191")[▷] Lennart Augustsson. Implementing Haskell overloading. In _FPCA ’93: Proceedings of the conference on Functional programming languages and computer architecture_, pages 65–73, New York, NY, USA, 1993. ACM. ISBN 0-89791-595-X.

  #link("http://research.microsoft.com/en-us/um/people/akenn/sml/exceptionalsyntax.pdf")[▷] Nick Benton and Andrew Kennedy. Exceptional syntax. _J. Funct. Program._, 11(4):395–410, 2001.

  #link("https://doi.org/10.1007/978-3-642-11957-6_8")[▷] Jean-Philippe Bernardy, Patrik Jansson, and Koen Claessen. _Testing Polymorphic Properties_, pages 125–144. Springer Berlin Heidelberg, Berlin, Heidelberg, 2010. ISBN 978-3-642-11957-6. doi: 10.1007/978-3-642-11957-6\_8.

  #link("ftp://ftp.kestrel.edu/pub/papers/meertens/nest5.ps")[▷] Richard Bird and Lambert Meertens. Nested datatypes. In _International Conference on Mathematics of Program Construction (MPC)_, volume 1422 of _Lecture Notes in Computer Science_, pages 52–67. Springer, 1998.

  Nikolaj Skallerud Bjørner. Minimal typing derivations. In _ACM SIGPLAN Workshop on ML and its Applications_, pages 120–126, 1994.

  #link("https://cambium.inria.fr/~remy/ocamod/")[▷] Clément Blaudeau, Didier Rémy, and Gabriel Radanne. Fulfilling OCaml modules with Transparency. _Proc. ACM Program. Lang._, 8(OOPSLA1):194–222, 2024. doi: 10.1145/3649818.

  #link("https://cambium.inria.fr/~remy/ocamod/")[▷] Clément Blaudeau, Didier Rémy, and Gabriel Radanne. Avoiding signature avoidance in ML modules with zippers. _Proc. ACM Program. Lang._, 9(POPL), January 2025. doi: 10.1145/3704902.

  Daniel Bonniot. _Typage modulaire des multi-méthodes_. PhD thesis, École des Mines de Paris, November 2005.

  #link("http://cristal.inria.fr/~bonniot/bonniot02.ps")[▷] Daniel Bonniot. Type-checking multi-methods in ML (a modular approach). In _Workshop on Foundations of Object-Oriented Languages (FOOL)_, January 2002.

  #link("ftp://ftp.diku.dk/diku/semantics/papers/D-353.ps.gz")[▷] Michael Brandt and Fritz Henglein. Coinductive axiomatization of recursive type equality and subtyping. _Fundamenta Informaticæ_, 33:309–338, 1998.

  #link("http://www.cis.upenn.edu/~bcpierce/papers/compobj.ps")[▷] Kim B. Bruce, Luca Cardelli, and Benjamin C. Pierce. Comparing object encodings. _Information and Computation_, 155(1/2):108–133, November 1999.

  #link("http://ps.informatik.uni-tuebingen.de/research/functors/equirecursion-fomega-popl16.pdf")[▷] Yufei Cai, Paolo G. Giarrusso, and Klaus Ostermann. System F-omega with equirecursive types for datatype-generic programming. In Rastislav Bodík and Rupak Majumdar, editors, _Proceedings of the 43rd Annual ACM SIGPLAN-SIGACT Symposium on Principles of Programming Languages, POPL 2016, St. Petersburg, FL, USA, January 20 - 22, 2016_, pages 30–43. ACM, 2016. doi: 10.1145/2837614.2837660.

  Luca Cardelli. An implementation of F<:. Technical report, DEC Systems Research Center, 1993.

  Giuseppe Castagna. _Object-Oriented Programming: A Unified Foundation_. Progress in Theoretical Computer Science Series. Birkhäuser, Boston, 1997.

  #link("http://mlton.org/")[▷] Henry Cejtin, Matthew Fluet, Suresh Jagannathan, and Stephen Weeks. The MLton compiler, 2007.

  #link("http://cristal.inria.fr/~fpottier/publis/chargueraud-pottier-capabilities.pdf")[▷] Arthur Charguéraud and François Pottier. Functional translation of a calculus of capabilities. In _ACM International Conference on Functional Programming (ICFP)_, pages 213–224, September 2008.

  #link("http://research.microsoft.com/pubs/59934/lilc_popl05.pdf")[▷] Juan Chen and David Tarditi. A simple typed intermediate language for object-oriented languages. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 38–49, January 2005.

  #link("http://www.cs.berkeley.edu/~adamc/papers/CtpcPLDI07/CtpcPLDI07.pdf")[▷] Adam Chlipala. A certified type-preserving compiler from lambda calculus to assembly language. In _ACM Conference on Programming Language Design and Implementation (PLDI)_, pages 54–65, June 2007.

  #link("https://arxiv.org/abs/2308.16726")[▷] Thierry Coquand. A variation of Reynolds–Hurkens paradox, 1996.

  #link("http://www-2.cs.cmu.edu/~crary/papers/2002/typepass/typepass.ps")[▷] Karl Crary, Stephanie Weirich, and Greg Morrisett. Intensional polymorphism in type erasure semantics. _Journal of Functional Programming_, 12(6):567–600, November 2002.

  Julien Crétin and Didier Rémy. System F with Coercion Constraints. In _Logic in Computer Science (LICS)_. ACM, July 2014.

  Julien Crétin and Didier Rémy. Extending System F with Abstraction over Erasable Coercions. In _Proceedings of the 39th ACM Conference on Principles of Programming Languages_, January 2012.

  #link("http://doi.acm.org/10.1145/1190216.1190229")[▷] Derek Dreyer, Robert Harper, Manuel M. T. Chakravarty, and Gabriele Keller. Modular type classes. In _POPL ’07: Proceedings of the 34th annual ACM SIGPLAN-SIGACT symposium on Principles of programming languages_, pages 63–70, New York, NY, USA, 2007. ACM. ISBN 1-59593-575-4.

  Joshua Dunfield. Greedy bidirectional polymorphism. In _ML ’09: Proceedings of the 2009 ACM SIGPLAN workshop on ML_, pages 15–26, New York, NY, USA, 2009. ACM. ISBN 978-1-60558-509-3. doi: http://doi.acm.org/10.1145/1596627.1596631.

  #link("http://dx.doi.org/10.1007/978-3-642-02273-9_10")[▷] Ken-etsu Fujita and Aleksy Schubert. Existential type systems with no types in terms. In _Typed Lambda Calculi and Applications, 9th International Conference, TLCA 2009, Brasilia, Brazil, July 1-3, 2009. Proceedings_, pages 112–126, 2009. doi: 10.1007/978-3-642-02273-9\_10.

  Jun Furuse. Extensional polymorphism by flow graph dispatching. In Ohori (2003), pages 376–393. ISBN 3-540-20536-5.

  #link("http://cristal.inria.fr/~furuse/publications/flowgraph.ps.gz")[▷] Jun Furuse. Extensional polymorphism by flow graph dispatching. In _Asian Symposium on Programming Languages and Systems (APLAS)_, volume 2895 of _Lecture Notes in Computer Science_. Springer, November 2003b.

  #link("http://www.math.nagoya-u.ac.jp/~garrigue/papers/morepoly-long.pdf")[▷] Jacques Garrigue. Relaxing the value restriction. In _Functional and Logic Programming_, volume 2998 of _Lecture Notes in Computer Science_, pages 196–213. Springer, April 2004.

  Jacques Garrigue and Didier Rémy. Ambivalent Types for Principal Type Inference with GADTs. In _11th Asian Symposium on Programming Languages and Systems_, Melbourne, Australia, December 2013.

  #link("http://gallium.inria.fr/~fpottier/publis/gauthier-fpottier-icfp04.ps.gz")[▷] Nadji Gauthier and François Pottier. Numbering matters: First-order canonical forms for second-order recursive types. In _Proceedings of the 2004 ACM SIGPLAN International Conference on Functional Programming (ICFP’04)_, pages 150–161, September 2004. doi: http://doi.acm.org/10.1145/1016850.1016872.

  Jean-Yves Girard. _Interprétation fonctionnelle et élimination des coupures de l’arithmétique d’ordre supérieur_. Thèse d’état, Université Paris 7, June 1972.

  #link("http://www.paultaylor.eu/stable/prot.pdf")[▷] Jean-Yves Girard, Yves Lafont, and Paul Taylor. _Proofs and Types_. Cambridge University Press, 1990.

  #link("http://www.cs.washington.edu/homes/djg/papers/qtil.pdf")[▷] Dan Grossman. Quantified types in an imperative language. _ACM Transactions on Programming Languages and Systems_, 28(3):429–475, May 2006.

  #link("http://www.cis.upenn.edu/~bcpierce/types/archives/1991/msg00034.html")[▷] Bob Harper and Mark Lillibridge. ML with callcc is unsound. Message to the TYPES mailing list, July 1991.

  Robert Harper. _Practical Foundations for Programming Languages_. Cambridge University Press, 2012.

  Robert Harper and Benjamin C. Pierce. Design considerations for ML-style module systems. In Benjamin C. Pierce, editor, _Advanced Topics in Types and Programming Languages_, chapter 8, pages 293–345. MIT Press, 2005.

  #link("http://doi.acm.org/10.1145/169701.169692")[▷] Fritz Henglein. Type inference with polymorphic recursion. _ACM Transactions on Programming Languages and Systems_, 15(2):253–289, April 1993.

  #link("http://dx.doi.org/10.2307/1995158")[▷] J. Roger Hindley. The principal type-scheme of an object in combinatory logic. _Transactions of the American Mathematical Society_, 146:29–60, 1969.

  J. Roger Hindley and Jonathan P. Seldin. _Introduction to Combinators and Lambda-Calculus_. Cambridge University Press, 1986.

  #link("http://research.microsoft.com/~simonpj/papers/history-of-haskell/history.pdf")[▷] Paul Hudak, John Hughes, Simon Peyton Jones, and Philip Wadler. A history of Haskell: being lazy with class. In _ACM SIGPLAN Conference on History of Programming Languages_, June 2007.

  Gérard Huet. _Résolution d’équations dans des langages d’ordre 1, 2, ..., $omega$_. PhD thesis, Université Paris 7, September 1976.

  #link("http://www.math.chalmers.se/~rjmh/Papers/whyfp.pdf")[▷] John Hughes. Why functional programming matters. _Computer Journal_, 32(2):98–107, 1989.

  A. J. C. Hurkens. A simplification of Girard’s paradox. In Mariangiola Dezani-Ciancaglini and Gordon Plotkin, editors, _Typed Lambda Calculi and Applications_, pages 266–278. Springer Berlin Heidelberg, 1995.

  #link("http://doi.acm.org/10.1145/224164.224198")[▷] Mark P. Jones. Simplifying and improving qualified types. In _FPCA ’95: Proceedings of the seventh international conference on Functional programming languages and computer architecture_, pages 160–169, New York, NY, USA, 1995a. ACM. ISBN 0-89791-719-7.

  Mark P. Jones. Typing Haskell in Haskell. In _Haskell Workshop_, 1999a.

  Mark P. Jones. _Qualified types: theory and practice_. Cambridge University Press, New York, NY, USA, 1995b. ISBN 0-521-47253-9.

  #link("http://web.cecs.pdx.edu/~mpj/thih/")[▷] Mark P. Jones. Typing Haskell in Haskell. In _Haskell workshop_, October 1999b.

  #link("http://research.microsoft.com/en-us/um/people/simonpj/papers/type-class-design-space/multi.ps.gz")[▷] Simon Peyton Jones, Mark Jones, and Erik Meijer. Type classes: an exploration of the design space. In _Haskell workshop_, 1997.

  #link("http://www.journals.cambridge.org/abstract_S0956796806006034")[▷] Simon Peyton Jones, Dimitrios Vytiniotis, Stephanie Weirich, and Mark Shields. Practical type inference for arbitrary-rank types. _Journal of Functional Programming_, 17(01):1, 2006.

  Stefan Kaes. Type inference in the presence of overloading, subtyping and recursive types. In _LFP ’92: Proceedings of the 1992 ACM conference on LISP and functional programming_, pages 193–204, New York, NY, USA, 1992. ACM. ISBN 0-89791-481-3. doi: http://doi.acm.org/10.1145/141471.141540.

  #link("http://dx.doi.org/10.1007/3-540-52590-4_50")[▷] Assaf J. Kfoury, Jerzy Tiuryn, and Pawel Urzyczyn. ML typability is DEXPTIME-complete. In _Colloquium on Trees in Algebra and Programming_, volume 431 of _Lecture Notes in Computer Science_, pages 206–220. Springer, May 1990.

  #link("http://okmij.org/ftp/ML/higher-kind-poly.html")[▷] Oleg Kiselyov. Higher-kinded bounded polymorphism. web page.

  #link("http://doi.acm.org/10.1145/363744.363749")[▷] Peter J. Landin. Correspondence between ALGOL 60 and Church’s lambda-notation: part I. _Communications of the ACM_, 8(2):89–101, 1965.

  #link("http://www.cs.luc.edu/laufer/papers/toplas94.pdf")[▷] Konstantin Läufer and Martin Odersky. Polymorphic type inference and abstract data types. _ACM Transactions on Programming Languages and Systems_, 16(5):1411–1430, September 1994.

  #link("http://dx.doi.org/10.1016/j.ic.2008.12.006")[▷] Didier Le Botlan and Didier Rémy. Recasting MLF. _Information and Computation_, 207(6):726–785, 2009. ISSN 0890-5401. doi: 10.1016/j.ic.2008.12.006.

  #link("http://cristal.inria.fr/~xleroy/publi/these-doctorat.ps.gz")[▷] Xavier Leroy. _Typage polymorphe d’un langage algorithmique_. PhD thesis, Université Paris 7, June 1992.

  #link("http://gallium.inria.fr/~xleroy/publi/compiler-certif.pdf")[▷] Xavier Leroy. Formal certification of a compiler back-end or: programming a compiler with a proof assistant. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 42–54, January 2006.

  #link("http://gallium.inria.fr/~xleroy/publi/exceptions-toplas.ps.gz")[▷] Xavier Leroy and François Pessaux. Type-based analysis of uncaught exceptions. _ACM Trans. Program. Lang. Syst._, 22(2):340–377, 2000. ISSN 0164-0925. doi: http://doi.acm.org/10.1145/349214.349230.

  #link("http://pag.lcs.mit.edu/reading-group/lucassen88effects.pdf")[▷] John M. Lucassen and David K. Gifford. Polymorphic effect systems. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 47–57, January 1988.

  #link("http://doi.acm.org/10.1145/96709.96748")[▷] Harry G. Mairson. Deciding ML typability is complete for deterministic exponential time. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 382–401, 1990.

  #link("https://doi.org/10.1007/3-540-63172-0_46")[▷] Sophie Malecki. Proofs in system $sans(F)^omega$ can be done in system $sans(F)_1^omega$. In Dirk van Dalen and Marc Bezem, editors, _Computer Science Logic, 10th International Workshop, CSL ’96, Annual Conference of the EACSL, Utrecht, The Netherlands, September 21-27, 1996, Selected Papers_, volume 1258 of _Lecture Notes in Computer Science_, pages 297–315. Springer, 1996. doi: 10.1007/3-540-63172-0\_46.

  #link("http://www.autoreason.com/rta03.ps")[▷] David McAllester. A logical algorithm for ML type inference. In _Rewriting Techniques and Applications (RTA)_, volume 2706 of _Lecture Notes in Computer Science_, pages 436–451. Springer, June 2003.

  Todd D. Millstein and Craig Chambers. Modular statically typed multimethods. In _ECOOP ’99: Proceedings of the 13th European Conference on Object-Oriented Programming_, pages 279–303, London, UK, 1999. Springer-Verlag. ISBN 3-540-66156-5.

  #link("http://www.diku.dk/undervisning/2006-2007/2006-2007_b2_246/milner78theory.pdf")[▷] Robin Milner. A theory of type polymorphism in programming. _Journal of Computer and System Sciences_, 17(3):348–375, December 1978.

  #link("http://www.cs.cornell.edu/Info/People/jgm/papers/closure-summary.ps")[▷] Yasuhiko Minamide, Greg Morrisett, and Robert Harper. Typed closure conversion. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 271–283, January 1996.

  #link("http://dx.doi.org/10.1016/0890-5401(88)90009-0")[▷] John C. Mitchell. Polymorphic type inference and containment. _Information and Computation_, 76(2–3):211–249, 1988.

  #link("http://theory.stanford.edu/people/jcm/papers/mitch-plotkin-88.pdf")[▷] John C. Mitchell and Gordon D. Plotkin. Abstract types have existential type. _ACM Transactions on Programming Languages and Systems_, 10(3):470–502, 1988.

  #link("http://gallium.inria.fr/~remy/modules/Montagu-Remy@popl09:fzip.pdf")[▷] Benoît Montagu and Didier Rémy. Modeling abstract types in modules with open existential types. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 63–74, January 2009.

  J. Garrett Morris and Mark P. Jones. Instance chains: type class programming without overlapping instances. In _ICFP ’10: Proceedings of the 15th ACM SIGPLAN international conference on Functional programming_, pages 375–386, New York, NY, USA, 2010. ACM. ISBN 978-1-60558-794-3. doi: http://doi.acm.org/10.1145/1863543.1863596.

  #link("http://www.cs.cornell.edu/home/jgm/papers/hootsclosure.ps")[▷] Greg Morrisett and Robert Harper. Typed closure conversion for recursively-defined functions (extended abstract). In _International Workshop on Higher Order Operational Techniques in Semantics (HOOTS)_, volume 10 of _Electronic Notes in Theoretical Computer Science_. Elsevier Science, 1998.

  #link("http://www.cs.cornell.edu/talc/papers/tal-toplas.pdf")[▷] Greg Morrisett, David Walker, Karl Crary, and Neal Glew. From System F to typed assembly language. _ACM Transactions on Programming Languages and Systems_, 21(3):528–569, May 1999.

  #link("http://dx.doi.org/10.1007/3-540-12925-1_41")[▷] Alan Mycroft. Polymorphic type schemes and recursive definitions. In _International Symposium on Programming_, volume 167 of _Lecture Notes in Computer Science_, pages 217–228. Springer, April 1984.

  #link("http://www602.math.ryukoku.ac.jp/~nakano/papers/modality-lics00.ps.gz")[▷] Hiroshi Nakano. A modality for recursion. In _IEEE Symposium on Logic in Computer Science (LICS)_, pages 255–266, June 2000.

  #link("http://www602.math.ryukoku.ac.jp/~nakano/papers/modality-tacs01.pdf")[▷] Hiroshi Nakano. Fixed-point logic with the approximation modality and its Kripke completeness. In _International Symposium on Theoretical Aspects of Computer Software (TACS)_, volume 2215 of _Lecture Notes in Computer Science_, pages 165–182. Springer, October 2001.

  #link("http://www.informatik.uni-freiburg.de/~neubauer/papers/popl02.ps.gz")[▷] Matthias Neubauer, Peter Thiemann, Martin Gasbichler, and Michael Sperber. Functional logic overloading. pages 233–244, 2002. doi: http://doi.acm.org/10.1145/565816.503294.

  #link("https://arxiv.org/abs/2511.10343")[▷] Alistair O’Brien, Didier Rémy, and Gabriel Scherer. Omnidirectional type inference for ML: principality any way, 2025.

  #link("http://doi.acm.org/10.1145/224164.224195")[▷] Martin Odersky, Philip Wadler, and Martin Wehr. A second look at overloading. In _FPCA ’95: Proceedings of the seventh international conference on Functional programming languages and computer architecture_, pages 135–146, New York, NY, USA, 1995. ACM. ISBN 0-89791-719-7.

  #link("http://eprints.kfupm.edu.sa/73647/1/73647.pdf")[▷] Martin Odersky, Martin Sulzmann, and Martin Wehr. Type inference with constrained types. _Theory and Practice of Object Systems_, 5(1):35–55, 1999.

  #link("http://lampwww.epfl.ch/papers/clti-colored.ps.gz")[▷] Martin Odersky, Matthias Zenger, and Christoph Zenger. Colored local type inference. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 41–53, 2001.

  Atsushi Ohori, editor. _Programming Languages and Systems, First Asian Symposium, APLAS 2003, Beijing, China, November 27-29, 2003, Proceedings_, volume 2895 of _Lecture Notes in Computer Science_, 2003. Springer. ISBN 3-540-20536-5.

  #link("http://www.cambridge.org/us/catalogue/catalogue.asp?isbn=0521663504")[▷] Chris Okasaki. _Purely Functional Data Structures_. Cambridge University Press, 1999.

  #link("https://doi.org/10.1145/1932682.1869489")[▷] Bruno C.d.S. Oliveira, Adriaan Moors, and Martin Odersky. Type classes as objects and implicits. _SIGPLAN Not._, 45(10):341–360, October 2010. ISSN 0362-1340. doi: 10.1145/1932682.1869489.

  #link("http://doi.acm.org/10.1145/2254064.2254070")[▷] Bruno C.d.S. Oliveira, Tom Schrijvers, Wontae Choi, Wonchan Lee, and Kwangkeun Yi. The implicit calculus: a new foundation for generic programming. In _Proceedings of the 33rd ACM SIGPLAN conference on Programming Language Design and Implementation_, PLDI ’12, pages 35–44, New York, NY, USA, 2012. ACM. ISBN 978-1-4503-1205-9. doi: 10.1145/2254064.2254070.

  #link("http://research.microsoft.com/en-us/um/people/simonpj/papers/marktoberdorf/mark.pdf")[▷] Simon Peyton Jones. Tackling the awkward squad: monadic input/output, concurrency, exceptions, and foreign-language calls in Haskell. Online lecture notes, January 2009.

  #link("http://www.cse.ogi.edu/~mbs/pub/scoped/")[▷] Simon Peyton Jones and Mark Shields. Lexically-scoped type variables. Manuscript, April 2004.

  #link("http://homepages.inf.ed.ac.uk/wadler/papers/imperative/imperative.ps.gz")[▷] Simon Peyton Jones and Philip Wadler. Imperative functional programming. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 71–84, January 1993.

  Frank Pfenning. Partial polymorphic type inference and higher-order unification. In _LFP ’88: Proceedings of the 1988 ACM conference on LISP and functional programming_, pages 153–163, New York, NY, USA, 1988. ACM. ISBN 0-89791-273-X. doi: http://doi.acm.org/10.1145/62678.62697.

  #link("http://www.cis.upenn.edu/~bcpierce/tapl/")[▷] Benjamin C. Pierce. _Types and Programming Languages_. MIT Press, 2002.

  #link("http://doi.acm.org/10.1145/345099.345100")[▷] Benjamin C. Pierce and David N. Turner. Local type inference. _ACM Transactions on Programming Languages and Systems_, 22(1):1–44, January 2000.

  #link("http://www.cl.cam.ac.uk/~amp12/papers/parpoe/parpoe.pdf")[▷] Andrew M. Pitts. Parametric polymorphism and operational equivalence. _Mathematical Structures in Computer Science_, 10:321–359, 2000.

  #link("http://cristal.inria.fr/~fpottier/mpri/dea-typage.ps.gz")[▷] François Pottier. Notes du cours de DEA “Typage et Programmation”, December 2002.

  François Pottier. A typed store-passing translation for general references. In _Proceedings of the 38th ACM Symposium on Principles of Programming Languages (POPL’11)_, Austin, Texas, January 2011. Supplementary material.

  François Pottier. Syntactic soundness proof of a type-and-capability system with hidden state. _Journal of Functional Programming_, 23(1):38–144, January 2013.

  François Pottier. Hindley-Milner elaboration in applicative style. In _Proceedings of the 2014 ACM SIGPLAN International Conference on Functional Programming (ICFP’14)_, September 2014.

  #link("http://cristal.inria.fr/~fpottier/publis/fpottier-gauthier-hosc.ps.gz")[▷] François Pottier and Nadji Gauthier. Polymorphic typed defunctionalization and concretization. _Higher-Order and Symbolic Computation_, 19:125–162, March 2006.

  François Pottier and Jonathan Protzenko. Programming with permissions in Mezzo. Submitted for publication, October 2012.

  François Pottier and Jonathan Protzenko. Programming with permissions in Mezzo. In _Proceedings of the 2013 ACM SIGPLAN International Conference on Functional Programming (ICFP’13)_, pages 173–184, September 2013.

  #link("http://cristal.inria.fr/~fpottier/publis/pottier-regis-gianas-popl06.pdf")[▷] François Pottier and Yann Régis-Gianas. Stratified type inference for generalized algebraic data types. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 232–244, January 2006.

  #link("http://cristal.inria.fr/~fpottier/publis/fpottier-regis-gianas-typed-lr.pdf")[▷] François Pottier and Yann Régis-Gianas. Towards efficient, typed LR parsers. In _ACM Workshop on ML_, volume 148 of _Electronic Notes in Theoretical Computer Science_, pages 155–180, March 2006.

  #link("http://cristal.inria.fr/~fpottier/publis/emlti-final.pdf")[▷] François Pottier and Didier Rémy. The essence of ML type inference. In Benjamin C. Pierce, editor, _Advanced Topics in Types and Programming Languages_, chapter 10, pages 389–489. MIT Press, 2005.

  #link("http://cristal.inria.fr/attapl/preversion.ps.gz")[▷] François Pottier and Didier Rémy. The essence of ML type inference. Draft of an extended version. Unpublished, September 2003.

  #link("http://gallium.inria.fr/~remy/work/fml/fml-icfp.pdf")[▷] Didier Rémy. Simple, partial type-inference for System F based on type-containment. In _Proceedings of the tenth International Conference on Functional Programming_, September 2005.

  #link("ftp://ftp.inria.fr/INRIA/Projects/cristal/Didier.Remy/tacs94.ps.gz")[▷] Didier Rémy. Programming objects with ML-ART: An extension to ML with abstract and record types. In _International Symposium on Theoretical Aspects of Computer Software (TACS)_, pages 321–346. Springer, April 1994a.

  #link("ftp://ftp.inria.fr/INRIA/Projects/cristal/Didier.Remy/taoop1.ps.gz")[▷] Didier Rémy. Type inference for records in a natural extension of ML. In Carl A. Gunter and John C. Mitchell, editors, _Theoretical Aspects Of Object-Oriented Programming: Types, Semantics and Language Design_. MIT Press, 1994b.

  #link("ftp://ftp.inria.fr/INRIA/Projects/cristal/Didier.Remy/objective-ml!tapos98.ps.gz")[▷] Didier Rémy and Jérôme Vouillon. Objective ML: An effective object-oriented extension to ML. _Theory and Practice of Object Systems_, 4(1):27–50, 1998.

  Didier Rémy and Boris Yakobowski. Efficient Type Inference for the MLF language: a graphical and constraints-based approach. In _The 13th ACM SIGPLAN International Conference on Functional Programming (ICFP’08)_, pages 63–74, Victoria, BC, Canada, September 2008. doi: http://doi.acm.org/10.1145/1411203.1411216.

  #link("http://www.springerlink.com/content/p5801737k78207p7/")[▷] John C. Reynolds. Towards a theory of type structure. In _Colloque sur la Programmation_, volume 19 of _Lecture Notes in Computer Science_, pages 408–425. Springer, April 1974.

  #link("ftp://ftp.cs.cmu.edu/user/jcr/typesabpara.pdf")[▷] John C. Reynolds. Types, abstraction and parametric polymorphism. In _Information Processing 83_, pages 513–523. Elsevier Science, 1983.

  #link("http://dx.doi.org/10.1007/3-540-15198-2_7")[▷] John C. Reynolds. Three approaches to type structure. In _International Joint Conference on Theory and Practice of Software Development (TAPSOFT)_, volume 185 of _Lecture Notes in Computer Science_, pages 97–138. Springer, March 1985.

  #link("https://doi.org/10.1017/S0956796818000205")[▷] Andreas Rossberg. 1ML – Core and modules united. _Journal of Functional Programming_, 28:22, 2018. doi: 10.1017/S0956796818000205.

  Andreas Rossberg, Claudio Russo, and Derek Dreyer. F-ing modules. _Journal of Functional Programming_, 24(5):529–607, 2014. doi: 10.1017/S0956796814000264.

  François Rouaix. Safe run-time overloading. In _Proceedings of the 17th ACM Conference on Principles of Programming Languages_, pages 355–366, 1990. doi: http://doi.acm.org/10.1145/96709.96746.

  #link("http://gallium.inria.fr/~remy/coercions/")[▷] Gabriel Scherer and Didier Rémy. Full reduction in the face of absurdity. In _Programming Languages and Systems - 24th European Symposium on Programming, ESOP 2015, Held as Part of the European Joint Conferences on Theory and Practice of Software, ETAPS 2015, London, UK, April 11-18, 2015. Proceedings_, pages 685–709, 2015. doi: 10.1007/978-3-662-46669-8\_28.

  #link("http://www.cs.kuleuven.ac.be/publicaties/rapporten/cw/CW705.pdf")[▷] Tom Schrijvers, Bruno C. d. S. Oliveira, and Philip Wadler. Cochis: Deterministic and coherent implicits. Technical report, KU Leuven, May 2017.

  #link("http://doi.acm.org/10.1145/1180475.1180476")[▷] Vincent Simonet and François Pottier. A constraint-based approach to guarded algebraic data types. _ACM Trans. Program. Lang. Syst._, 29(1), January 2007. ISSN 0164-0925. doi: 10.1145/1180475.1180476.

  #link("http://cristal.inria.fr/~fpottier/publis/skalka-fpottier-tip-02.ps.gz")[▷] Christian Skalka and François Pottier. Syntactic type soundness for HM(X). In _Workshop on Types in Programming (TIP)_, volume 75 of _Electronic Notes in Theoretical Computer Science_, July 2002.

  Lau Skorstengaard. An Introduction to Logical Relations. _arXiv e-prints_, art. arXiv:1907.11133, July 2019.

  Geoffrey S. Smith. Principal type schemes for functional programs with overloading and subtyping. In _Science of Computer Programming_, 1994.

  Morten Heine Sørensen and Pawel Urzyczyn. _Studies in Logic and the Foundations of Mathematics_, chapter Lectures on the Curry-Howard Isomorphism. Elsevier Science Inc, 2006.

  #link("http://www.lri.fr/~sozeau/research/publications/First-Class_Type_Classes.pdf")[▷] Matthieu Sozeau and Nicolas Oury. First-Class Type Classes. In Otmane Ait Mohamed, César Muñoz, and Sofiène Tahar, editors, _TPHOLs 2008: Theorem Proving in Higher Order Logics, 21st International Conference_, Lecture Notes in Computer Science. Springer, August 2008.

  #link("ftp://ftp.ccs.neu.edu/pub/people/wand/papers/steckler-wand-97.ps")[▷] Paul A. Steckler and Mitchell Wand. Lightweight closure conversion. _ACM Transactions on Programming Languages and Systems_, 19(1):48–86, 1997.

  #link("http://dx.doi.org/10.1023/A:1010000313106")[▷] Christopher Strachey. Fundamental concepts in programming languages. _Higher-Order and Symbolic Computation_, 13(1–2):11–49, April 2000.

  #link("http://doi.acm.org/10.1145/581478.581495")[▷] Peter J. Stuckey and Martin Sulzmann. A theory of overloading. In _ICFP ’02: Proceedings of the seventh ACM SIGPLAN international conference on Functional programming_, pages 167–178, New York, NY, USA, 2002. ACM. ISBN 1-58113-487-8.

  #link("http://doi.acm.org/10.1145/1190315.1190324")[▷] Martin Sulzmann, Manuel M. T. Chakravarty, Simon Peyton Jones, and Kevin Donnelly. System F with type equality coercions. In _Proceedings of the 2007 ACM SIGPLAN International Workshop on Types in Languages Design and Implementation_, TLDI ’07, pages 53–66, New York, NY, USA, 2007. ACM. ISBN 1-59593-393-X. doi: 10.1145/1190315.1190324.

  #link("http://www.jstor.org/stable/2271658")[▷] W. W. Tait. Intensional interpretations of functionals of finite type I. _The Journal of Symbolic Logic_, 32(2):198–212, 1967. ISSN 00224812.

  #link("http://www.irisa.fr/prive/talpin/papers/ic94.pdf")[▷] Jean-Pierre Talpin and Pierre Jouvelot. The type and effect discipline. _Information and Computation_, 111(2):245–296, 1994.

  Robert Endre Tarjan. Efficiency of a good but not linear set union algorithm. _Journal of the ACM_, 22(2):215–225, April 1975.

  #link("http://dx.doi.org/10.1006/inco.2001.2950")[▷] Jerzy Tiuryn and Pawel Urzyczyn. The subtyping problem for second-order types is undecidable. _Information and Computation_, 179(1):1–18, 2002.

  #link("http://www.itu.dk/people/birkedal/papers/regmmp.ps.gz")[▷] Mads Tofte, Lars Birkedal, Martin Elsman, and Niels Hallenberg. A retrospective on region-based memory management. _Higher-Order and Symbolic Computation_, 17(3):245–265, September 2004.

  #link("http://dx.doi.org/10.1017/S0956796898003086")[▷] Andrew Tolmach and Dino P. Oliva. From ML to Ada: Strongly-typed language interoperability via source translation. _Journal of Functional Programming_, 8(4):367–412, July 1998.

  #link("http://dx.doi.org/10.1017/S0956796811000098")[▷] Dimitrios Vytiniotis, Simon Peyton Jones, Tom Schrijvers, and Martin Sulzmann. OutsideIn(X): Modular type inference with local assumptions. _J. Funct. Program._, 21(4-5):333–412, September 2011. ISSN 0956-7968. doi: 10.1017/S0956796811000098.

  #link("http://homepages.inf.ed.ac.uk/wadler/papers/free/free.ps.gz")[▷] Philip Wadler. Theorems for free! In _Conference on Functional Programming Languages and Computer Architecture (FPCA)_, pages 347–359, September 1989.

  #link("http://homepages.inf.ed.ac.uk/wadler/papers/gr2/gr2.pdf")[▷] Philip Wadler. The Girard-Reynolds isomorphism (second edition). _Theoretical Computer Science_, 375(1–3):201–226, May 2007.

  #link("http://homepages.inf.ed.ac.uk/wadler/papers/class/class.ps.gz")[▷] Philip Wadler and Stephen Blott. How to make ad-hoc polymorphism less ad-hoc. In _ACM Symposium on Principles of Programming Languages (POPL)_, pages 60–76, January 1989.

  Mitchell Wand. Corrigendum: Complete type inference for simple objects. In _Proceedings of the IEEE Symposium on Logic in Computer Science_, 1988.

  #link("http://www.macs.hw.ac.uk/~jbw/papers/Wells:The-Essence-of-Principal-Typings:ICALP-2002.pdf")[▷] J. B. Wells. The essence of principal typings. In _International Colloquium on Automata, Languages and Programming_, volume 2380 of _Lecture Notes in Computer Science_, pages 913–925. Springer, 2002.

  #link("http://www.cs.bu.edu/ftp/pub/jbw/types/subtyping-undecidable.ps.gz")[▷] J. B. Wells. The undecidability of Mitchell’s subtyping relation. Technical Report 95-019, Computer Science Department, Boston University, December 1995.

  #link("http://www.macs.hw.ac.uk/~jbw/papers/f-undecidable-APAL.ps.gz")[▷] J. B. Wells. Typability and type checking in system F are equivalent and undecidable. _Annals of Pure and Applied Logic_, 98(1–3):111–156, 1999.

  #link("https://doi.org/10.4204/EPTCS.198.2")[▷] Leo White, Frédéric Bour, and Jeremy Yallop. Modular implicits. In _Proceedings ML Family/OCaml Users and Developers workshops, ML/OCaml 2014, Gothenburg, Sweden, September 4-5, 2014._, pages 22–63, 2014. doi: 10.4204/EPTCS.198.2.

  #link("http://www.cs.rice.edu/CS/PLT/Publications/Scheme/lasc95-w.ps.gz")[▷] Andrew K. Wright. Simple imperative polymorphism. _Lisp and Symbolic Computation_, 8(4):343–356, December 1995.

  #link("http://www.cs.rice.edu/CS/PLT/Publications/Scheme/ic94-wf.ps.gz")[▷] Andrew K. Wright and Matthias Felleisen. A syntactic approach to type soundness. _Information and Computation_, 115(1):38–94, November 1994.

  #link("https://www.cl.cam.ac.uk/~jdy22/papers/lightweight-higher-kinded-polymorphism.pdf")[▷] Jeremy Yallop and Leo White. Lightweight higher-kinded polymorphism. In Michael Codish and Eijiro Sumii, editors, _Functional and Logic Programming_, pages 119–135, Cham, 2014. Springer International Publishing. ISBN 978-3-319-07151-0.

]
