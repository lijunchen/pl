#import "../common.typ": *

#align(center)[
  #v(1fr)
  #text(size: 2.4em, weight: "bold", font: heiti-font)[基于 SSA 的编译器设计]

  #text(size: 1.2em)[SSA-based Compiler Design]

  #v(0.8em)
  #text(size: 1.15em)[Fabrice Rastello 等 著]

  #v(1fr)
  原书草稿：Static Single Assignment Book，2018 年 6 月 8 日 \
  中文译稿
]

#pagebreak()

#heading(level: 1, numbering: none)[译者说明]

本书译自 Springer 出版前流传的 2018 年 6 月 8 日草稿（PDF 元数据题为 _SSA-based Compiler Design_，作者署名 Fabrice Rastello et al.）。全书分四部分共 24 章，各章由不同作者撰写，作者姓名列于章题之下。

草稿尚有若干未完成之处：序（Foreword，仅注“作者：Zadeck”）与前言（Preface，仅有待补说明）没有正文，本译稿从略；正文中的“TODO”一类写作备忘亦不译出（唯第 16.7 节全节均为此类备忘，为保留其中的文献线索照译，并加译注说明）。原书页边列出的索引词也不再重复排出，索引见书末。原书中明显的笔误（如图文不一致之处）径改并以脚注说明。

术语译名与本仓库其他译稿（《编译器设计》等）统一，见附录“翻译术语表”。引文编号如 [94] 指书末参考文献，条目保留原文。

#pagebreak()
#outline(title: [目录], depth: 2)
