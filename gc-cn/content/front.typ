#import "../common.typ": *

#align(center)[
  #v(1fr)
  #text(size: 2.4em, weight: "bold", font: heiti-font)[垃圾回收手册]

  #text(size: 1.4em, font: heiti-font)[自动内存管理的艺术]

  #text(size: 1.2em)[The Garbage Collection Handbook: The Art of Automatic Memory Management]

  #v(0.4em)
  第 2 版

  #v(0.8em)
  #text(size: 1.15em)[Richard Jones、Antony Hosking、Eliot Moss 著]

  #v(1fr)
  原书：CRC Press，2023 年 \
  中文译稿
]

#pagebreak()

#heading(level: 1, numbering: none)[译者说明]

本书译自 _The Garbage Collection Handbook: The Art of Automatic Memory Management_ 第 2 版（Richard Jones、Antony Hosking、Eliot Moss 著，CRC Press，2023 年）。译出的内容包括前言、致谢、作者简介、全部 21 章、术语表和索引；插图按原书矢量图重绘，图中文字一并译出；算法保留原书的伪代码，只译注释。

正文页边的灰色小字是英文原书的页码，从标出之处起为该页内容；索引和参考文献所列的也都是原书页码。书中引用某页之处改为引用相应的小节。译者认为原书有误之处，按上下文译出或改正，并加脚注说明，以“——译者注”标明。

术语译名与本仓库其他译稿（《编译器设计》《基于 SSA 的编译器设计》等）统一，见附录“翻译术语表”。算法、回收器和系统的名称一般保留英文。文献引用采用原书的“作者, 年份”形式，书末参考文献的条目保留原文。

网页版可以搜索全书；点击术语、引文以及对图、表、算法（或其中某几行）的引用，可以在原处查看释文、书目或图表，不必离开正在读的段落。

#pagebreak()
#outline(title: [目录], depth: 2)
