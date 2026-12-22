#import "common.typ": upright-han, heiti-font, natural-delims, okmij-links
// Oleg 文集 — Oleg Kiselyov 发表在 okmij.org 上的若干文章的简体中文译稿。

#set document(title: "Oleg 文集", author: "Oleg Kiselyov")
#set page(width: 170mm, height: 240mm, margin: (x: 19mm, y: 20mm), numbering: "1",
  // 页眉：当前章名，偶数页靠左、奇数页靠右；每章首页不排页眉。
  header: context {
    let p = here().page()
    let chapters = query(heading.where(level: 1))
    if chapters.any(h => h.location().page() == p) { return }
    let prev = chapters.filter(h => h.location().page() < p)
    if prev.len() == 0 { return }
    set text(size: 8.5pt, fill: luma(35%))
    block(width: 100%, stroke: (bottom: 0.4pt + luma(60%)), inset: (bottom: 3pt),
      align(if calc.even(p) { left } else { right }, prev.last().body))
  })
#set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), "SimSun"), size: 10.5pt, lang: "zh", region: "cn", hyphenate: false)
#set smartquote(enabled: false)
#set par(justify: true, leading: 0.8em, spacing: 1.1em)
// 公式中的汉字用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "SimSun"))
#show math.lr: natural-delims
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.88em, ligatures: false)
// 含中文注释的代码块全用 Noto Sans Mono CJK SC：它的西文字宽恰为汉字的一半，注释的结尾才能对齐。
#show raw.where(block: true): it => {
  if it.text.contains(regex("\\p{Han}")) { set text(font: "Noto Sans Mono CJK SC", cjk-latin-spacing: none); it } else { it }
}
#show raw.where(block: true): listing => block(
  width: 100%, breakable: listing.text.split("\n").len() > 18,
  inset: 0.65em, fill: luma(97%), radius: 2pt, listing,
)
// 西文里的撇号和破折号（如 Int’l、Software—Practice）仍用西文字体，不随中文标点改用全角字形。
#show regex("[A-Za-z]’|’[A-Za-z0-9]|[A-Za-z]—[A-Za-z]"): set text(font: "New Computer Modern")
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
// 指向已译文章的原文链接改指译文。
#show link: okmij-links
#show heading: set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), heiti-font))
// 每篇文章另起一页，标题放大，脚注编号按章重新计数；目录标题不另起页。
#show heading.where(level: 1, outlined: true): it => {
  pagebreak(weak: true)
  counter(footnote).update(0)
  v(1.6em)
  block(below: 1.5em, text(size: 1.6em, weight: "bold", it.body))
}
#show heading.where(level: 2): set block(above: 1.8em, below: 0.9em)
#show heading.where(level: 2): set text(size: 1.2em)
#show heading.where(level: 3): set block(above: 1.4em, below: 0.75em)
#show heading.where(level: 3): set text(size: 1.05em)
#show outline.entry.where(level: 1): it => { v(0.5em, weak: true); strong(it) }

#include "content/cover.typ"
#pagebreak()
#outline(title: [目录], depth: 2, indent: auto)
#include "content/preface.typ"
#include "content/generalization.typ"
#include "content/teval.typ"
#include "content/typeclass.typ"
#include "content/stretching-typeclasses.typ"
#include "content/typecast.typ"
#include "content/type-eq.typ"
#include "content/higher-kind-poly.typ"
#include "content/existentials.typ"
#include "content/canonical.typ"
#include "content/polyvariadic.typ"
#include "content/extra-polymorphism.typ"
#include "content/type-arithmetics.typ"
#include "content/number-parameterized-types.typ"
#include "content/fixed-point-combinators.typ"
#include "content/overriding-selfapplication.typ"
#include "content/quines.typ"
#include "content/impredicativity-bites.typ"
#include "content/regions.typ"
#include "content/subtyping.typ"
#include "content/lightweight-static-guarantees.typ"
#include "content/types-misc.typ"
#include "content/haskell-types.typ"
#include "content/dependent-types.typ"
#include "content/generics.typ"
#include "content/algebra.typ"
#include "content/boehm-berarducci.typ"
#include "content/simple-encodings.typ"
#include "content/nbe.typ"
#include "content/denotational.typ"
#include "content/lambda-calc.typ"
#include "content/algorithms.typ"
#include "content/decidable-halt.typ"
#include "content/uncountable-sets.typ"
#include "content/perfect-shuffle.typ"
#include "content/algorithms-h.typ"
#include "content/algorithms-h1.typ"
#include "content/map-monoid-reduce.typ"
#include "content/majority-vote.typ"
#include "content/credit-card.typ"
#include "content/secure-count.typ"
#include "content/circle-segments.typ"
#include "content/relatively-prime-prob.typ"
#include "content/limits-of-information.typ"
#include "content/serialization.typ"
#include "content/bfn.typ"
#include "content/arpl.typ"
#include "content/apples.typ"
#include "content/streams.typ"
#include "content/iteratee.typ"
#include "content/powser.typ"
#include "content/nested-aggregation.typ"
#include "content/for-loop.typ"
#include "content/io-monad-history.typ"
#include "content/monadic-shell.typ"
#include "content/haskell-misc.typ"
#include "content/having-effect.typ"
#include "content/variables-effects.typ"
#include "content/var-effect.typ"
#include "content/free-monad.typ"
#include "content/extensible-effects.typ"
#include "content/extensible-tutorial.typ"
#include "content/extensible-a-la-carte.typ"
#include "content/reflection.typ"
#include "content/logict.typ"
#include "content/set-monad.typ"
#include "content/nondet-effect.typ"
#include "content/continuations.typ"
#include "content/delimcc.typ"
#include "content/green-fork.typ"
#include "content/shift-v-fork.typ"
#include "content/against-callcc.typ"
#include "content/undelimited.typ"
#include "content/map-story.typ"
#include "content/dynamic-binding.typ"
#include "content/stack-env.typ"
#include "content/generators.typ"
#include "content/simple-generators.typ"
#include "content/parallel-loops.typ"
#include "content/differentiating-parsers.typ"
#include "content/zipper.typ"
#include "content/tagless-final.typ"
#include "content/tf-course.typ"
#include "content/tf-optimizations.typ"
#include "content/tf-course2.typ"
#include "content/tf-cookbook.typ"
#include "content/tf-datatypes.typ"
#include "content/tf-semantics.typ"
#include "content/tf-pe-db.typ"
#include "content/tf-sharing.typ"
#include "content/typed-compilation.typ"
#include "content/typed-formatting.typ"
#include "content/tf-compiler.typ"
#include "content/meta-programming.typ"
#include "content/metaocaml.typ"
#include "content/metaocaml-tutorial.typ"
#include "content/refined-classif.typ"
#include "content/staged-calculi.typ"
#include "content/genletrec.typ"
#include "content/staging-implementations.typ"
#include "content/meta-future.typ"
#include "content/generating-c.typ"
#include "content/daxpy.typ"
#include "content/mutable-var.typ"
#include "content/hpc.typ"
#include "content/formalizations.typ"
#include "content/inductive-definitions.typ"
#include "content/prolog.typ"
#include "content/lines-of-fire.typ"
#include "content/hansei.typ"
#include "content/hansei-lib.typ"
#include "content/lift-reduce.typ"
#include "content/hakaru10.typ"
#include "content/logic-programming.typ"
#include "content/computation.typ"
#include "content/ml.typ"
#include "content/first-class-modules.typ"
#include "content/module-extensibility.typ"
#include "content/myawk.typ"
#include "content/scheme.typ"
#include "content/callcc-calc.typ"
#include "content/macros.typ"
#include "content/cool-symbols.typ"
#include "content/define-struct.typ"
#include "content/postl.typ"
#include "content/xml.typ"
#include "content/sxml-spec.typ"
#include "content/sxml-short-paper.typ"
#include "content/ssax-benchmark.typ"
#include "content/request-language.typ"
#include "content/scheme-util.typ"
#include "content/enumerators-callcc.typ"
#include "content/closure-eqv.typ"
#include "content/scheme-os.typ"
#include "content/scheme-binary-io.typ"
#include "content/scheme-web.typ"
#include "content/scheme-parsing.typ"
#include "content/scheme-misc.typ"
#include "content/monad-in-scheme.typ"
#include "content/cpp-digest.typ"
#include "content/functional-cpp.typ"
#include "content/lambda-cpp.typ"
#include "content/poly-list.typ"
#include "content/cpp-gui.typ"
#include "content/perl.typ"
#include "content/os.typ"
#include "content/http-vfs.typ"
#include "content/mc-httpfs.typ"
#include "content/usenix99.typ"
#include "content/usenix99-examples.typ"
#include "content/syscall-interpose.typ"
#include "content/dreamos.typ"
#include "content/dreamos-paper.typ"
#include "content/xpram.typ"
#include "content/communications.typ"
#include "content/rem-http-sh.typ"
#include "content/metcast.typ"
#include "content/linguistics.typ"
#include "content/lg-algebra.typ"
#include "content/nasslli10.typ"
#include "content/transformational-semantics.typ"
#include "content/poly-event.typ"
#include "content/num-math.typ"
#include "content/matmul.typ"
#include "content/image-compression.typ"
#include "content/simdc95.typ"
#include "content/array-languages.typ"
#include "content/grayscale.typ"
#include "content/venus.typ"
#include "content/babel.typ"
#include "content/impressions.typ"
#include "content/principia.typ"
#include "content/clastic.typ"
#include "content/acl2.typ"
#include "content/ilc02.typ"
#include "content/terms.typ"
