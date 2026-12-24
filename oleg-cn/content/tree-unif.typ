#import "../common.typ": *

= 高效的（循环）项合一 <oleg-tree-unif>

#note[原文：#link("https://okmij.org/ftp/Scheme/tree-unif.txt")[\[ANN\] Efficient (cyclic) unification]，2003 年 7 月 7 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/#Unification")[Non-linear matching and efficient (cyclic) unification on ordered trees (terms)]（已收入本文集的《Scheme 杂集》）。]

现在宣布项（有序树）的循环合一与无环合一的一个高效的 Scheme 实现：

#link("https://okmij.org/ftp/Scheme/index.html#Unification")

相应的过程能判定两个项能否合一，合一子是什么，以及它是不是循环的。例如，算法可以把

- `(M _a _b)` 与 `(M _b _a)` 合一，合一子是 `_b -> _a`；
- `(_x 4 3 _w)` 与 `(3 _y _x _z)` 合一，合一子是 `((_w . _z) (_y . 4) (_x . 3))`；
- `(p (g _x) (f a))` 与 `(p _y _x)` 合一，合一子是 `((_x . (f a)) (_y . (g (f a))))`；
- `(p _x _x)` 与 `(p _y (f _y))` 合一，合一子是

```scheme
((_g1164 . (f _g1164))
 (_y . (f _g1164))
 (_x . (f _g1164)))
```

最后一个是循环合一。项变量以下划线开头；如果重新定义谓词 `pattern-var?` 和构造子 `genvar`，就能改变模式变量的写法。

许多 Prolog 系统使用不带出现检查的合一。SICStus Prolog 手册说，不带出现检查的合一对逻辑程序来说是错误的，但很实用。而我们的合一算法，循环（不带出现检查）与无环两种合一的复杂度完全相同。

教科书上的经典合一算法（Robinson, 1965），在对下面这样的病态项作合一时，时间和空间都会指数爆炸：

```scheme
(h _x1 _x2 _x3 _x4
    (f _y0 _y0) (f _y1 _y1) (f _y2 _y2) (f _y3 _y3) _y4)
```

与

```scheme
(h (f _x0 _x0)(f _x1 _x1)(f _x2 _x2)(f _x3 _x3)
    _y1 _y2 _y3 _y4 _x4)
```

本文的合一算法则#emph[不会]。

其实，增大项的大小时，空间需求只线性增长，运行时间也是如此。上例的线性时间复杂度只是碰巧。一般来说，不能指望线性时间复杂度，因为算法用关联表来存储模式变量的绑定，用 `assq` 来查找绑定。如果把绑定存放在散列表或向量中，算法的复杂度就会改善。在实践中，目前的实现看来效果不错。可以认为这个算法与 Gérard Huet 的线性合一算法有关联，不过从源代码可以看出，我们的算法背后的直观想法显然很不一样。

相应的源代码带有详尽的注释和一大套测试。它在 Gambit 和 Bigloo 上测试过，应当也能在任何其他 R5RS 系统上工作（可能需要调整 SRFI-2 和我的前置文件）。
