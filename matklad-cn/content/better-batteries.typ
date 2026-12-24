#import "../common.typ": *

= 更好的电池 <matklad-better-batteries>

#note[原文：#link("https://matklad.github.io/2026/08/20/better-batteries.html")[Better Batteries]，2026 年 8 月 20 日发布。]

编程中永恒的分歧之一，是标准库应当小而精，还是包罗万象。这个问题问错了。正确的问题是：

#quote(block: true)[
怎样的社会架构能创造出高质量的标准库？
]

一说到标准库，人们总要举 Python 为例，说它自带的电池漏了液，正以慢动作爆炸，但这与#emph[大小]毫无关系。Python 标准库的问题在于，咳咳，质量参差不齐。标准库的某些模块连语言自己的命名约定都不遵守！你知道我说的是哪个 `unittest` 模块 :-)

但就连这也算不上错误，反而是 Python 核心的优势：它早早就把功能提供出来，不过多考虑未来。这样做的结果，是有了僵化的 cAPI，使得 CPython 就等于 Python 这门语言；但#emph[同样]是这样做的结果，才有了驱动数据科学革命的 Python。

Go 的标准库同样包罗万象，却备受好评。Go 团队在组织上有能力为标准库交付设计精良的 API，而且还有余力：#display[#link("https://pkg.go.dev/golang.org/x")]

Rust 是个有意思的例子。1.0 的标准库 API 非常出色，汇集和迭代器堪称艺术品。但也让人感到，虽然目前的团队有能力维持现有的 API，并填补#emph[一些]空白，执行设计决定的能力却有限。`golang.org/x` 容纳了多余的能力，`rust-lang-nursery` 则是一座墓地。也许我过分看重#link("https://matklad.github.io/2023/01/04/on-random-numbers.html#True-Randomness")[自己最爱念叨的话题]，但到了 2026 年，Rust 还没有从操作系统取得随机字节流的 API，原因似乎在于：它在技术上很容易，可一门程序设计语言是全世界范围的协调问题，风险很高，要在这样的环境中真正解决它，需要棘手的组织架构（当然包括让做事的人拿到钱）。
