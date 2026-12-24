#import "../common.typ": *

= 更好的电池 <matklad-better-batteries>

#note[原文：#link("https://matklad.github.io/2026/08/20/better-batteries.html")[Better Batteries]，2026 年 8 月 20 日发布。]

编程中永恒的分裂之一，在于标准库应当最小化还是包罗万象。这个问题问错了。正确的问题是：

#quote(block: true)[
怎样的社会架构能创造出高质量的标准库？
]

人们总是把 Python 当作例子，说它自带的电池漏了液，正以慢动作爆炸，但这与#emph[大小]毫无关系。Python 标准库的问题在于其，咳咳，参差不齐的质量。标准库的某些模块不遵循语言的命名约定！你知道我说的是哪个 `unittest` 模块 :-)

但连这也不是错误。这其实是 Python 核心的优势：它早早地提供功能，而不过多考虑未来。我们就是这样得到了僵化的 cAPI，它使 CPython 就等于这门语言；但我们#emph[也]是这样得到了驱动数据科学革命的 Python。

Go 的标准库同样包罗万象，但评价很高。Go 团队有组织能力来为标准库交付设计良好的 API，而且还有余力：#display[#link("https://pkg.go.dev/golang.org/x")]

Rust 是有意思的例子。1.0 的标准库 API 非常出色。汇集和迭代器是艺术品。但也感觉到，虽然目前的团队有能力保持现有的 API，并填补#emph[一些]空白，但执行设计决定的能力有限。`golang.org/x` 容纳了过剩的能力，而 `rust-lang-nursery` 则是墓地。也许我过分看重#link("https://matklad.github.io/2023/01/04/on-random-numbers.html#True-Randomness")[自己最喜爱的话题]，但 Rust 在 2026 年还没有从操作系统取得随机字节流的 API，原因似乎是，虽然它在技术上是容易的问题，但要在称为程序设计语言的、全世界范围的协调问题这种高风险环境中真正解决它，需要棘手的组织架构（当然包括把钱放进人们的口袋）。
