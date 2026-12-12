#align(center)[
  #v(1fr)
  #text(size: 2.5em, weight: "bold")[用 continuation 编译]

  #text(size: 1.3em)[Andrew W. Appel] \
  普林斯顿大学计算机科学系

  #v(1fr)
  *剑桥大学出版社* \
  剑桥　纽约　切斯特港　墨尔本　悉尼
]

#pagebreak()

#block[
  #set text(size: 0.9em)
  #set par(first-line-indent: 0pt, justify: false)

  *剑桥大学出版社* \
  剑桥、纽约、墨尔本、马德里、开普敦、新加坡、圣保罗

  剑桥大学出版社 \
  The Edinburgh Building, Cambridge CB2 2RU, UK

  美国版由剑桥大学出版社在纽约出版。 \
  #link("https://www.cambridge.org")[www.cambridge.org] \
  本书信息：#link("https://www.cambridge.org/9780521416955")[www.cambridge.org/9780521416955]

  © 剑桥大学出版社 1992

  本出版物受版权保护。除法定例外情形以及相关集体许可协议的规定外，未经剑桥大学出版社书面许可，不得复制本书的任何部分。

  1992 年首次出版。2006 年出版首个数字印刷平装版，含勘误。

  本书的目录记录可从大英图书馆获得。

  *美国国会图书馆在版编目数据* \
  Appel, Andrew W., 1960– \
  用 continuation 编译 / Andrew W. Appel. \
  p. cm. \
  含参考文献。ISBN 0-521-41695-7。 \
  1\. 编译器（计算机程序）　2\. Standard ML of New Jersey.　I. 书名。 \
  QA76.76.C65A67 1992　　005.4´53–dc20　　91-26651 CIP

  精装　ISBN-13 978-0-521-41695-5　　ISBN-10 0-521-41695-7 \
  平装　ISBN-13 978-0-521-03311-4　　ISBN-10 0-521-03311-X

  剑桥大学出版社对本出版物中提及的外部或第三方网站网址的持久性或准确性不承担责任，也不保证此类网站上的内容现在或将来准确或适当。
]

#pagebreak()
#text(size: 0.9em)[目录列出本中文版页码。原书正文中引用页码之处，本书一律改为相应的章节号；书末索引沿用英文原书的印刷页码。术语译名见附录 E“翻译术语表”，与 TAPL 和 MPRI 讲义译稿共用；continuation 等尚无通行译名的术语保留英文。]

#outline(title: [目录], depth: 3, indent: auto)

#pagebreak()
#heading(level: 1, numbering: none)[致谢]

本书所描述的编译器 *Standard ML of New Jersey* 是许多人的成果。*David B. MacQueen* 和我于 1986 年开始这项工作，原本打算花大约一年时间做一个 Standard ML 前端，作为进一步研究的工具。David 完成了类型检查器和模块系统的大部分工作。我们一起完成了语法分析器、抽象语法、静态环境机制和语义分析。我的兴趣在于动态语义、中间表示、优化、代码生成和运行时系统。

后来，项目的目标变得宏大得多：我们要为 Standard ML 构建一个完整、健壮、高效、可移植的程序设计环境，实现工作最终花了五年多。没有许多才华横溢的人的帮助，我们不可能完成这项工作。下面按姓氏的字母顺序致谢。

*Bruce F. Duba* 帮助改进了模式匹配编译器、CPS 常量折叠阶段、内联展开阶段、溢出阶段以及编译器的许多其他部分。他还参与设计了“call-with-current-continuation”机制。

*Adam T. Dingle* 实现了调试器的 Emacs 模式。

*Lal George* 让代码生成器学会了处理浮点寄存器，使浮点运算取得了不俗的性能。他还修复了我和其他人引入的几个棘手的错误。

*Trevor Jim* 参与设计了 CPS 表示，实现了模式匹配编译器、闭包转换阶段、最初的浮点函数库，并用汇编语言编写了外部原始函数的最初实现。

*James S. Mattson* 实现了用于构建编译器的第一版词法分析器生成器。

*James W. O’Toole* 实现了 NS32032 代码生成器。

*Norman Ramsey* 实现了 MIPS 代码生成器。

*John H. Reppy* 改进并重写了运行时系统的许多部分。他实现了信号处理机制，改进了“call-with-current-continuation”机制，设计了目前使用的 C 函数调用机制，实现了精巧的新垃圾回收器，全面提高了运行时系统的健壮性。他还实现了 SPARC 代码生成器。

*Nick Rothwell* 帮助实现了分离编译机制。

*Zhong Shao* 实现了公共子表达式消除，还实现了被调用者保存的调用约定，借助多寄存器 continuation 加快过程调用。

*David R. Tarditi* 改进了词法分析器生成器，实现了用于构建部分前端的语法分析器生成器。他帮助实现了调试器使用的类型重建算法，还与 *Anurag Acharya* 和 *Peter Lee* 一起实现了 ML 到 C 的翻译器。

*Mads Tofte* 帮助实现了分离编译机制。

*Andrew P. Tolmach* 实现了 SML/NJ 调试器，还用更具函数式风格的写法重新实现了静态环境（符号表）。

*Peter Weinberger* 实现了第一版复制式垃圾回收器。

最后，我要感谢为本书早期草稿提出宝贵意见的人：Ron Cytron、Mary Fernandez、Lal George、Peter Lee、Greg Morrisett、Zhong Shao、David Tarditi 和 Andrew Tolmach。
