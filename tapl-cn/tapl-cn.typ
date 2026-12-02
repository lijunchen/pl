#import "heiti.typ": upright-han, heiti-font
#set document(title: "类型与程序设计语言", author: "Benjamin C. Pierce")
#set text(lang: "zh", region: "CN", font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), "Noto Serif CJK SC"), size: 10.5pt)
#set page(paper: "a4", margin: (x: 26mm, y: 25mm), numbering: "1")
#set par(justify: true, leading: 0.78em)
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.86em)
#show emph: upright-han
#show strong: upright-han
#show heading: set text(font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), heiti-font))
#show heading.where(level: 1): it => { pagebreak(weak: true); it }

#align(center)[
  #v(28%)
  #text(size: 27pt, weight: "bold", font: heiti-font)[类型与程序设计语言]
  
  #text(size: 16pt)[Types and Programming Languages]

  #v(18mm)
  Benjamin C. Pierce 著 · 中文译稿

  #v(12mm)
  原书由麻省理工学院出版社出版 \
  美国马萨诸塞州剑桥 · 英国伦敦
]
#pagebreak()
© 2002 Benjamin C. Pierce

保留所有权利。未经出版社书面许可，不得以任何形式通过电子或机械手段复制本书的任何部分，包括影印、录音或信息存储与检索。

原书由作者使用 LaTeX 文档排版系统排印，字体为 Lucida Bright。原书在美国印刷并装订。

*美国国会图书馆出版物在版编目数据*

Pierce, Benjamin C. \
《类型与程序设计语言》／Benjamin C. Pierce 著。 \
页数、尺寸待定。含参考文献和索引。 \
ISBN 0-262-16209-1（精装，碱性纸） \
1. 程序设计语言（电子计算机）。I. 题名。 \
QA76.7 .P54 2002 \
005.13—dc21 \
2001044428

#pagebreak()
#outline(title: [目录], depth: 2)
#include "content/preface.typ"
#include "content/ch01.typ"
#include "content/ch02.typ"

= 第一部分　无类型系统
#include "content/ch03.typ"
#include "content/ch04.typ"
#include "content/ch05.typ"
#include "content/ch06.typ"
#include "content/ch07.typ"

= 第二部分　简单类型
#include "content/ch08.typ"
#include "content/ch09.typ"
#include "content/ch10.typ"
#include "content/ch11.typ"
#include "content/ch12.typ"
#include "content/ch13.typ"
#include "content/ch14.typ"

= 第三部分　子类型
#include "content/ch15.typ"
#include "content/ch16.typ"
#include "content/ch17.typ"
#include "content/ch18.typ"
#include "content/ch19.typ"

= 第四部分　递归类型
#include "content/ch20.typ"
#include "content/ch21.typ"

= 第五部分　多态
#include "content/ch22.typ"
#include "content/ch23.typ"
#include "content/ch24.typ"
#include "content/ch25.typ"
#include "content/ch26.typ"
#include "content/ch27.typ"
#include "content/ch28.typ"

= 第六部分　高阶系统
#include "content/ch29.typ"
#include "content/ch30.typ"
#include "content/ch31.typ"
#include "content/ch32.typ"

= 附录
#include "content/appendix-a.typ"
#include "content/appendix-b.typ"
#include "content/appendix-c.typ"
#include "content/references.typ"
#include "content/index.typ"
