#import "common.typ": upright-han, heiti-font, natural-delims, matklad-links, circled
// matklad 文集：Alex Kladov（matklad）的博客 matklad.github.io 的简体中文译稿。

#set document(title: "matklad 文集", author: "Alex Kladov")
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
#show link: matklad-links
// 代码中的 <1> 等标注从代码里取出，在行尾排成带圈的数字，与代码后的列表对应。
#show raw.where(block: true): it => {
  let mark = regex("<(\\d)>")
  if it.text.match(mark) == none { return it }
  let marks = it.text.split("\n").map(line => line.matches(mark).map(m => m.captures.first()))
  show raw.line: l => { l.body; marks.at(l.number - 1, default: ()).map(circled).join(h(0.3em)) }
  raw(it.text.replace(mark, ""), lang: it.at("lang", default: none), block: true)
}
#show quote.where(block: true): it => block(width: 100%, inset: (left: 1em, y: 0.2em), stroke: (left: 1.5pt + rgb("#ba3925")), {
  it.body
  if it.attribution != none { align(right, it.attribution) }
})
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
// 文章按发布次序排列，目录中按年份分组。
#show outline.entry: it => {
  let years = query(selector(<year>).before(it.element.location()))
  let titles = query(heading.where(level: 1, outlined: true).before(it.element.location(), inclusive: false))
  let start = years.len() > 0 and (titles.len() == 0 or query(selector(<year>).before(titles.last().location())).len() < years.len())
  if start { block(above: 1.4em, below: 0.8em, sticky: true, strong[#years.last().value]) }
  it
}

#include "content/cover.typ"
#pagebreak()
#outline(title: [目录], depth: 1, indent: auto)
#include "content/preface.typ"

#metadata("2017 年") <year>
#include "content/min-of-three.typ"
#include "content/min-of-three-part-2.typ"
#include "content/nixos-notes.typ"
#include "content/lldb-dynamic-type.typ"

#metadata("2018 年") <year>
#include "content/make-your-own-make.typ"
#include "content/stopping-a-rust-worker.typ"
#include "content/effective-pull-requests.typ"
#include "content/encapsulating-lifetime-of-the-field.typ"
#include "content/typed-key-pattern.typ"
#include "content/newtype-index-pattern.typ"
#include "content/modern-parser-generator.typ"
#include "content/a-trick-for-test-maintenance.typ"
#include "content/exceptions-in-structured-concurrency.typ"

#metadata("2019 年") <year>
#include "content/consider-using-asciidoctor-for-your-next-presentation.typ"
#include "content/rust-course-retrospective.typ"
#include "content/linux-desktop-tips.typ"
#include "content/perils-of-constructors.typ"
#include "content/unsafe-as-a-type-system.typ"
#include "content/join-your-threads.typ"
#include "content/rust-analyzer-blog.typ"
#include "content/a-better-shell.typ"

#metadata("2020 年") <year>
#include "content/spinlocks-considered-harmful.typ"
#include "content/mutexes-are-faster-than-spinlocks.typ"
#include "content/why-rust-is-loved.typ"
#include "content/fast-simple-rust-interner.typ"
#include "content/simple-but-powerful-pratt-parsing.typ"
#include "content/from-pratt-to-dijkstra.typ"
#include "content/two-beautiful-programs.typ"
#include "content/things-i-have-learned-about-life.typ"
#include "content/who-builds-the-builder.typ"
#include "content/concrete-abstraction.typ"
#include "content/rust-in-2021.typ"
#include "content/your-language-sucks.typ"
#include "content/why-not-rust.typ"
#include "content/fast-thread-locals-in-rust.typ"
#include "content/study-of-std-io-error.typ"
#include "content/notes-on-paxos.typ"
#include "content/yde.typ"
#include "content/notes-on-lock-poisoning.typ"
#include "content/csdi.typ"

#metadata("2021 年") <year>
#include "content/two-kinds-of-code-review.typ"
#include "content/architecture-md.typ"
#include "content/a-better-profiler.typ"
#include "content/for-the-love-of-macros.typ"
#include "content/near.typ"
#include "content/another-generic-dilemma.typ"
#include "content/delete-cargo-integration-tests.typ"
#include "content/goroutines-are-not-significantly-smaller-than-threads.typ"
#include "content/async-benchmarks-index.typ"
#include "content/concurrent-expression-problem.typ"
#include "content/design-pattern-dumping-ground.typ"
#include "content/how-to-test.typ"
#include "content/inline-in-rust.typ"
#include "content/its-not-always-icache.typ"
#include "content/shell-injection.typ"
#include "content/large-rust-workspaces.typ"
#include "content/fast-rust-builds.typ"
#include "content/rust100k.typ"
#include "content/generate-all-the-things.typ"
#include "content/notes-on-module-system.typ"

#metadata("2022 年") <year>
#include "content/rpath-or-why-lld-doesnt-work-on-nixos.typ"
#include "content/self-modifying-code.typ"
#include "content/why-lsp.typ"
#include "content/binary-privacy.typ"
#include "content/builder-lite.typ"
#include "content/caches-in-rust.typ"
#include "content/notes-on-gats.typ"
#include "content/unit-and-integration-tests.typ"
#include "content/almost-rules.typ"
#include "content/from-paxos-to-bft.typ"
#include "content/hard-mode-rust.typ"
#include "content/why-linux-troubleshooting-advice-sucks.typ"
#include "content/actions-permissions.typ"
#include "content/elements-of-a-great-markup-language.typ"
#include "content/accessibility-px-or-rem.typ"
#include "content/if-a-tree-falls-in-a-forest-does-it-overflow-the-stack.typ"
#include "content/raytracer-construction-kit.typ"

#metadata("2023 年") <year>
#include "content/on-random-numbers.typ"
#include "content/next-rust-compiler.typ"
#include "content/rusts-ugly-syntax.typ"
#include "content/how-a-zig-ide-could-work.typ"
#include "content/a-love-letter-to-deno.typ"
#include "content/three-state-stability.typ"
#include "content/why-sat-is-hard.typ"
#include "content/an-engine-for-an-editor.typ"
#include "content/zig-and-rust.typ"
#include "content/rust-is-a-scalable-language.typ"
#include "content/ub-might-be-the-wrong-term-for-newer-languages.typ"
#include "content/can-you-trust-a-compiler-to-optimize-your-code.typ"
#include "content/reasonable-bootstrap.typ"
#include "content/data-oriented-parallel-value-interner.typ"
#include "content/implicits-for-mvs.typ"
#include "content/zig-language-server-and-cancellation.typ"
#include "content/resilient-ll-parsing-tutorial.typ"
#include "content/the-worst-zig-version-manager.typ"
#include "content/github-merge-queue.typ"
#include "content/three-different-cuts.typ"
#include "content/on-modularity-of-lexical-analysis.typ"
#include "content/fantastic-learning-resources.typ"
#include "content/types-and-zig.typ"
#include "content/role-of-algorithms.typ"
#include "content/typescript-is-surprisingly-ok-for-compilers.typ"
#include "content/comparative-analysis.typ"
#include "content/what-is-an-invariant.typ"
#include "content/unix-structured-concurrency.typ"
#include "content/lsp-could-have-been-better.typ"
#include "content/obligations.typ"
#include "content/unified-vs-split-diff.typ"
#include "content/dta-oriented-blogging.typ"
#include "content/push-ifs-up-and-fors-down.typ"
#include "content/ironbeetle.typ"
#include "content/nsfw.typ"
#include "content/retry-loop.typ"
#include "content/ci-dream.typ"
#include "content/o-1-build-file.typ"
#include "content/git-things.typ"

#metadata("2024 年") <year>
#include "content/of-rats-and-ratchets.typ"
#include "content/write-less.typ"
#include "content/window-live-constant-time-grep.typ"
#include "content/kafka-vs-nabokov.typ"
#include "content/defer-patterns.typ"
#include "content/basic-things.typ"
#include "content/regular-recursive-restricted.typ"
#include "content/properly-testing-concurrent-data-structures.typ"
#include "content/git-worktrees.typ"
#include "content/primitive-recursive-functions.typ"
#include "content/std-io.typ"
#include "content/the-fundamental-law-of-dependencies.typ"
#include "content/fix-one-level-deeper.typ"
#include "content/what-is-io-uring.typ"
#include "content/watermelon-operator.typ"
#include "content/ousterhouts-dichotomy.typ"
#include "content/two-tips.typ"
#include "content/missing-ide-feature.typ"
#include "content/semver-is-not-about-you.typ"
#include "content/majjit-lsp.typ"
#include "content/minimal-version-selection-revisited.typ"
#include "content/what-is-dependency.typ"

#metadata("2025 年") <year>
#include "content/macos-for-kde-users.typ"
#include "content/comptime-zig-orm.typ"
#include "content/use-long-options-in-scripts.typ"
#include "content/debugger-is-repl-is-debugger.typ"
#include "content/deno-sssr.typ"
#include "content/tariffs.typ"
#include "content/random-numbers-included.typ"
#include "content/underusing-snapshot-testing.typ"
#include "content/things-zig-comptime-wont-do.typ"
#include "content/fun-zig-program.typ"
#include "content/horizontal-scroll.typ"
#include "content/performance-profile-visualization-challenge.typ"
#include "content/scalar-select-aniti-pattern.typ"
#include "content/profiling-challenge-results.typ"
#include "content/open-source-cant-coordinate.typ"
#include "content/rssssr.typ"
#include "content/inverse-triangle-inequality.typ"
#include "content/font-size-adjust.typ"
#include "content/partially-matching-zig-enums.typ"
#include "content/zigs-lovely-syntax.typ"
#include "content/reserve-first.typ"
#include "content/links.typ"
#include "content/retry-loop-retry.typ"
#include "content/ads-are-a-positional-good.typ"
#include "content/vibe-coding-terminal-editor.typ"
#include "content/look-for-bugs.typ"
#include "content/on-async-mutexes.typ"
#include "content/error-codes-for-control-flow.typ"
#include "content/error-abi.typ"
#include "content/readonly-characters.typ"
#include "content/tigerbeetle-blog.typ"
#include "content/size-matters.typ"
#include "content/mechanical-habits.typ"
#include "content/do-not-optimize-away.typ"
#include "content/static-allocation-compilers.typ"
#include "content/zig-newtype-index-pattern.typ"
#include "content/parsing-advances.typ"
#include "content/second-error-model-convergence.typ"
#include "content/memory-safety-is.typ"

#metadata("2026 年") <year>
#include "content/vibecoding-2.typ"
#include "content/strictly-monotonic-time.typ"
#include "content/make-ts.typ"
#include "content/ci-in-a-box.typ"
#include "content/programming-aphorisms.typ"
#include "content/justifying-text-wrap-pretty.typ"
#include "content/diagnostics-factory.typ"
#include "content/wrapping-code-comments.typ"
#include "content/against-query-based-compilers.typ"
#include "content/jj-lsp-followup.typ"
#include "content/consensus-board-game.typ"
#include "content/test-case-minimization.typ"
#include "content/zig-error-context.typ"
#include "content/steering-zig-fmt.typ"
#include "content/software-architecture.typ"
#include "content/catch-flakes-on-main.typ"
#include "content/always-be-blaming.typ"
#include "content/symlinking-nixos-dotfiles.typ"
#include "content/css-unavoidable-bad-parts.typ"
#include "content/memory-safety-hardest-problem.typ"
#include "content/neat-io-threaded.typ"
#include "content/printing-lists.typ"
#include "content/better-batteries.typ"
#include "content/rust-glancer.typ"
#include "content/cancelation-terminology.typ"
#include "content/static-allocation-constant-work.typ"
#include "content/finding-bugs.typ"
#include "content/benchmark-milliseconds.typ"
#include "content/git-ref.typ"
#include "content/pub-calls-pub.typ"

#metadata("网站页面") <year>
#include "content/about.typ"
#include "content/links-page.typ"
#include "content/style.typ"

#metadata("附录") <year>
#include "content/terms.typ"
