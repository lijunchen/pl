#import "../common.typ": *

= 图像处理与数组语言实验场 <oleg-array-languages>

#note[原文：#link("https://okmij.org/ftp/image/ArrayL/")[Image Processing and Array Language Playground]，作者最后更新于 2024 年 3 月 7 日。]

- 后文“站在数组语言的高处重新看等离子分形”一节
- #link("https://okmij.org/ftp/Algorithms/grasping-all-apples-at-once.html")[一把抓起“所有苹果”]：一个说明抽象要得当的例子（已收入本文集）
- #link("https://okmij.org/ftp/Computation/ARPL.html")[用词语刻画数据流的模式]（已收入本文集）

== 站在数组语言的高处重新看等离子分形

等离子分形是一种生成随机而逼真的云、纹理和地形的技术，传统上用的是递归细分。我们演示一种基于迭代扩展的新办法。它给出了一族算法，其中包括标准的正方形—菱形算法，还提供了各种有趣的办法来扩充这个算法，从而生成更好看的图片。这个办法源于我们从数组语言（我们把它实现为嵌入 OCaml 的 DSL）的角度来探究等离子分形，也就是着眼于声明整幅图像的变换，而不去摆弄一个个像素。

与 Toshihiro Nakayama 的合作成果。

=== 版本

当前版本为 2022 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/image/ArrayL/FARM.pdf")[`FARM.pdf`]（450K） \
2022 年 9 月在斯洛文尼亚卢布尔雅那举行的 ACM SIGPLAN FARM 研讨会上所作演示的扩展摘要。

#link("https://okmij.org/ftp/image/ArrayL/PPL2022.pdf")[`PPL2022.pdf`]（204K） \
PPL 2022 海报

#link("https://okmij.org/ftp/image/ArrayL/intro2023.ml")[`intro2023.ml`]（32K） \
嵌入 OCaml 的数组语言：介绍、动机、解释和提倡。逐步、详细地开发一维、二维以及对形状多态的原语。

#link("https://okmij.org/ftp/image/ArrayL/image.ml")[`image.ml`]（4K） \
读写图像

#link("https://okmij.org/ftp/image/ArrayL/cmaps.ml")[`cmaps.ml`]（17K） \
几个漂亮的颜色映射

#link("https://okmij.org/ftp/image/ArrayL/plasma2d.ml")[`plasma2d.ml`]（23K） \
生成等离子分形

生成的等离子分形的几个例子（用双三次插值重新采样） \
噪声因子 1.2：#link("https://okmij.org/ftp/image/ArrayL/c1_2.png")[`c1_2.png`]（36K） \
噪声因子 2.0，对角线种子：#link("https://okmij.org/ftp/image/ArrayL/c2_0-diag.png")[`c2_0-diag.png`]（32K） \
噪声因子 2.0：#link("https://okmij.org/ftp/image/ArrayL/c2_0.png")[`c2_0.png`]（39K） \
噪声因子 3.0：#link("https://okmij.org/ftp/image/ArrayL/c3_0.png")[`c3_0.png`]（21K）
