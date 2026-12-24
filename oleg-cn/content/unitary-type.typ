#import "../common.typ": *

= 作为自指集合的单元素类型 <oleg-unitary-type>

#note[原文：#link("https://okmij.org/ftp/Scheme/unitary-type.txt")[Unitary type as a self-referential set]，2000 年 2 月 14 日发布在新闻组 comp.lang.scheme 和 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#unitary-type")[Unitary type as a self-referential set]（已收入本文集的《Scheme 小小奇趣》）。]

有几种程序设计语言定义了一个特别的类型，其中只有一个特殊的值。例如 Haskell 的 unit 数据类型 `()`，它只有一个非底的值 `()`。请注意，同一个标识符既标记类型，又表示该类型唯一的值。

类型作为值的集合，往往可以用它的构造子，也就是“生成函数”来刻画：对这个函数作各种应用，就能得到该类型的所有可能的值。对于 ML 和 Haskell 中只有一个数据构造子的代数类型、C++ 中的一些非原语类型和 Java 中的引用类型，这一观察是显而易见的。对 Scheme 也是如此：例如，函数 `string` 能产生所有可能的字符串，包括空串。`list` 和 `vector` 也一样［其实不完全如此，见下一篇帖子］。怎样用 Scheme 表达单元素类型，它的构造子又是什么样子，这看来是个有意思的问题。

答案短得出人意料：

```scheme
(define (unit) unit)
```

更有意思的是

```scheme
(eq? (unit) unit) ==> #t
```

类型的名字与它的值的名字，毫不夸张地说，就是同一个。在 Scheme 中，数据构造子本身也是值，即过程值，因此它是某个类型的成员。碰巧，`unit` 的构造子就是它自己的类型的成员。这里有一种美妙的递归意味：一个集合，其唯一的元素就是它自己。
