#import "../common.typ": *

= 把 Makefile 看作函数式程序 <oleg-make-functional>

#note[原文：#link("https://okmij.org/ftp/Computation/Make-functional.txt")[SSAX updates; Makefile as a functional program]，2002 年 11 月 18 日发布在 SSAX-SXML 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Computation/#Makefile-functional")[Makefile as a functional language program]（已收入本文集的《程序设计与计算》）。]

［关于 SSAX 更新的讨论从略］

活跃的更新周期开始了，我的测试框架也得随之升级。我在四个平台上运行回归测试（Gambit 解释器、Bigloo 解释器和编译器、SCM 解释器），以后还要加上 Scheme48 解释器和 Gauche 解释器。验证目标有 13 个（并非都与 SSAX/SXML 有关）。有些目标只针对特定平台，其余大多数则必须在所有受测平台上运行。每个目标都有一份“构建表”，列出构建它所需的模块或文件。构建和导入究竟是什么意思，各平台相差很大。例如，在 SCM 上要这样做：

```sh
scm -b -l  $(LIBDIR)/myenv-scm.scm -l $(LIBDIR)/inc-file1.scm ...
```

而在 Bigloo 上则是

```sh
bigloo -s -i -I $(LIBDIR) \
-eval '(module test \
   (include "myenv-bigloo.scm") (include "inc-file1.scm")...)'
```

Scheme48 和 Gauche 各自又要用完全不同的办法。此外，有些平台原生支持某些功能，相应的文件就不必“包含”进来。

照这样，测试用的 Makefile 就得为每个目标在每个平台上各写一条规则。规则多到根本没法维护。幸好 GNU make 给了我一条更好的出路。原来，GNU make 的语言是函数式的，组合子（`map` 和 `filter`）、应用和匿名抽象一应俱全。没错，GNU make 支持 lambda 抽象。我最后写成的 Makefile 见

#link("https://okmij.org/ftp/Scheme/tests/Makefile")

这个 Makefile 为每个平台写了一个“函数”，为每个验证目标写了一条规则。规则里给出构建表，与平台无关。例如，

```make
vinput-parse:
        $(call make-$(PLATFORM),\
               catch-error.scm util.scm look-for-str.scm input-parse.scm,\
               $@)
```

特定于平台的 `make-xxx` 函数则产生构建该目标的一条或几条命令。例如，

```make
make-scmi= scm -b -l $(LIBDIR)/myenv-scm.scm \
           $(foreach file,$(1),-l $(LIBDIR)/$(file)) \
           -l $(2).scm
```

请拿它和下面的代码比较：

```scheme
(define make-scmi
   (lambda (arg1 arg2)
        `(scm -b -l ,(mks LIBDIR '/ 'myenv-scm.scm)
           ,@(map (lambda (file) `(-l ,(mks LIBDIR '/ file))) ,arg1)
          -l ,(mks arg2 '.scm))))
```

两者的对应令人称奇。和 TeX 一样，lambda 抽象的参数用编号表示，也可以给它们起有意义的名字。Makefile 的 `foreach` 对应于 Scheme 的 `map`。
