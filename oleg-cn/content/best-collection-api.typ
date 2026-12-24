#import "../common.typ": *

= 走向最佳的汇集 API <oleg-best-collection-api>

#note[原文：#link("https://okmij.org/ftp/papers/LL3-collections-enumerators.txt")[Towards the best collection API]，提交给 LL3 研讨会的论文摘要。索引页条目见 #link("https://okmij.org/ftp/Haskell/Iteratee/#enumerator-stream")[Towards the best collection traversal interface]（已收入本文集的《增量的多层输入处理与汇集枚举》）。]

== 摘要

大多数程序设计语言都支持汇集，它可以表现为内存中的数据结构、文件、数据库或生成函数。要系统地访问汇集的元素，程序设计语言系统通常提供两种接口之一。一种遍历 API 基于 enumerator，例如 `for-each`、`map`、`filter` 等高阶过程，其中最一般的是 fold。第二种办法依靠流，又名游标或惰性列表。Icon、Ruby 和 Python 中的那种生成器是一种混合的办法。

本文设计了一个总体上最优的汇集遍历接口，它基于一个类似左 fold、可以提前终止的组合子。文中从实用的角度论证，这样的接口更优越：效率更高；编程更容易；资源用量更可预测，并能避免资源泄漏。

文中还演示一个过程，它能把任何汇集的#emph[任何]类似左 fold 的 enumerator，转换成相应的游标。因此，在真正需要或更想用基于流的接口时，可以从本文的接口自动地、通用地得到它。

左 fold enumerator 有两个变体，分别用于有和没有一等 continuation 的语言。本文的遍历接口，已经在一个 Scheme 数据库访问 API 中实现，用于生产环境。基于通用左 fold 的接口，是 Collections SRFI（Scheme Request for Implementation）的基础，也正在考虑用于 Haskell 的 Oracle 数据库接口。

== 引言与术语

许多程序设计语言都要访问汇集。我们所说的汇集，指的是散列表；看作行、单词或字节之汇集的文件；文件系统目录；XML 文档；后缀树；或者由数据库查询或其他任何生成函数产生的“动态”汇集。

系统地访问汇集元素，有两种基本办法。一种依靠 `map`、`for-each` 和 `filter` 之类的 enumerator。其中最一般的是 fold，用它可以在遍历过程中维护自己的状态。另一种遍历 API 基于惰性列表（又名游标或流）。

术语相当混乱，有必要先说明一下。`for-each` 那样的高阶过程，本文称为 enumerator。正是这个过程接受一个汇集和一个处理器，把处理器依次应用于汇集的每个元素。处理器本身称为 iteratee（被迭代者），因为它是被应用的一方，主动应用它的是枚举#emph[器]。enumerator 想必了解汇集的内部构造；它知道怎样以某种（规定的）次序取得元素，也知道何时停止。处理器没有这些知识，也不该有。本文始终避免使用常见的术语“迭代器”（iterator）：在 C++ 中，它指的是一种访问器，它并不对汇集作迭代，反倒是#emph[被]迭代的。另一方面，OCaml 之类的语言提供过程 `iter`，它主动遍历汇集，把用户定义的函数应用于元素。

下一节从实用的角度反对游标、赞成 enumerator：要遍历并取得汇集的所有值，应以左 fold 这样的 enumerator 为主要手段。enumerator 在以下几方面优于游标：

- 效率更高；
- 编程更容易；
- 资源用量更可预测，并能避免资源泄漏。

如果汇集背后是文件句柄、数据库连接之类的外部资源，最后一点就尤其重要。

第 3 节提出总体上最优的枚举接口，它给左 fold 加上提前终止和显式的多个状态变量。第 4 节讨论生成器。

给定一个流，总能构造出相应的 enumerator。也许不太为人所知的是，给定一个左 fold enumerator，也总能构造出相应的流：可以把 enumerator 里外翻转过来。第 5 节描述这个翻转过程，它是完全通用的，适用于任何汇集。既然 enumerator 接口能包含基于游标的接口，而且前者更高效、更不容易出错，汇集 API 就应当以 enumerator 作为主要的、原生的遍历接口。

第 5 节中自动翻转 enumerator 的过程依靠一等（定界）continuation。不过，即使在没有一等 continuation 的语言中，也能写出类似的 enumerator 翻转。第 6 节演示一个非递归的、类似左 fold 的组合子，它既可以实例化为普通的左 fold，也可以实例化为流。两种实例化过程都是通用的，不依赖于汇集的类型。

最后重申对最优汇集遍历 API 的建议，并指出该 API 已有的实现。

== 为什么 enumerator 优于游标

fold 之类的 enumerator 远远优于游标，有许多根本的理由，其中之一是便于程序分析和优化［Sheard, Bananas, Hutton］。本文不讨论这些，只谈完全实际的考虑：性能、编程的难易和资源利用。

写一个遍历（比如说）AVL 树的过程，远比写一个能记住当前位置并前进到下一位置的游标容易。如果树没有父指针（父指针浪费空间，还会造成共享和资源泄漏的问题），游标就格外难写。看一眼 C++ STL，就足以让人相信，编写迭代器可以多么痛苦。

游标的“当前元素”是一种状态，推进游标就会改变它。这种状态在所有使用游标的表达式之间引入了隐式的依赖，与全局可变变量造成的依赖类似。所以，用游标编程容易出错。相反，enumerator 不向 iteratee 暴露自己的遍历状态，也不允许 iteratee 以任何方式改变它。对遍历状态的封装，有的漏洞百出，有的完美无缺，［ULLMAN］比较基于游标的网状数据库查询语言 DBTG 和 SQL 时，把两者的差别解释得很清楚。顺便说一句，流是另一种基于游标的接口，它把当前元素暴露出来，因而消除了隐式的状态依赖。

游标的另一个问题，是怎样告诉用户没有更多的值可以访问了。汇集耗尽时，游标操作通常返回一个“带外”值，如 EOF（参见 C 的 `getc()`），或者抛出异常（参见 Python 的 `iterator.next()`）。这两种办法看来都不完全令人满意。enumerator 与游标不同，不必做什么特别的事来告诉 iteratee 遍历已经结束：enumerator 直接返回就行了。带外值的问题，以及用户忽视带外值的问题，都不复存在。

游标的效率就是低一些。游标必须维护遍历的状态，而这个状态可能是无效的。所以，对游标的每次操作都必须先验证游标处于有效状态。这些检查的开销很快就累积起来。

游标效率低，这是众所周知的。例如，移动数组中的一大段时，人们极力推荐使用“原生”操作（如 Java 的 ArrayCopy），而不是逐个元素地复制。考虑之一，就是每次访问元素都要作数组边界检查的开销。

enumerator 能做的不只是消除多余的边界检查。enumerator 如果实现为分阶段的函数（如 C++ 模板），就可以对循环作分块或展开，从而部分或完全地去掉遍历迭代的开销［Veldhuizen］。enumerator 对遍历状态的封装完美无缺，因此特别适合多阶段程序设计。

数据库给出了 enumerator 效率高的又一个例子：“几乎在所有系统中，游标的性能都糟糕透顶。我们当中有一人（Shasha）曾把一个含有嵌套游标、要跑八小时的查询，改写成不用游标的查询，结果只用了 15 秒。”［Shasha］

常听人说，要得到最佳性能，关键在于让服务器多做事。要求数据库表某一列的最大值，求值

```sql
select MAX(col) from collection
```

远比在汇集上打开游标、取回 `col` 的所有值、再从中找最大值快得多。引入存储过程语言（有些相当精巧），就是为了让服务器端的处理更容易、更强大。应当强调，

```sql
select MAX(col) from collection
```

恰好等价于

```haskell
foldl max lower_bound collection
```

遍历汇集往往需要资源，例如栈空间、数据库连接、`DIR` 句柄、XML 文档的 DOM 树等等。enumerator 负责分配这些资源。iteratee 明确地告诉 enumerator 停止时，或者汇集耗尽时，enumerator 就能有条不紊地释放资源。enumerator 可以这样写：

```scheme
(define (enum proc collection)
    (let ((database-connection #f))
     (dynamic-wind
        (lambda ()
           (set! database-connection
                 (open-connection collection)))
        (lambda () (iterate proc))
        (lambda ()
           (set! database-connection
                 (close-connection database-connection))))))
```

如果 `proc` 不捕获自己的 continuation#footnote[作者原注　iteratee 可能调用在进入 enumerator 之前捕获的 continuation。因此，enumerator 应当用 `dynamic-wind` 来发现这种逃逸的企图，释放多余的资源，在 iteratee 出逃期间切换到“低功耗”模式。]（通常如此），数据库连接就在迭代开始时打开（从连接池取出），在迭代结束时归还连接池。如果汇集改用游标来访问，就得把变量 `database-connection` 放进游标里。只要游标还活着，就不能关闭数据库连接。可是，怎样才能知道已经没有活着的游标、可以安全地回收数据库连接了呢？要么靠程序员显式地关闭连接，要么靠终结器。与内存分配问题有关的互联网安全公告多如牛毛，这说明手工管理资源极易出错。终结器的办法也不令人满意：很少有语言支持终结器，即使支持，用它来管理宝贵的资源也不可靠。终结器何时执行难以预料，通常不受程序员控制。

== 最一般的枚举接口

本文提出如下的一般枚举接口。它基于左 fold enumerator，显式地支持多个状态变量（即种子），并支持提前终止迭代。本节用伪代码描述这个接口，它可以在 Scheme［SRFI-44］、Haskell（［Daume］，第 6 节）或其他具体语言中实例化。

枚举过程

```
coll-fold-left COLL PROC SEED SEED ... -> [SEED ... ]
```

遍历由 COLL 表示的汇集。它接受一个或多个由 SEED 表示的状态参数，返回同样多个。PROC 是 iteratee 过程：

```
PROC VAL SEED SEED ... -> [INDIC SEED SEED ...]
```

它接受 n+1 个参数，返回 n+1 个值。第一个参数是从汇集中取得的当前值，其余 n 个参数是种子。第一个返回值是布尔型的指示值，如果为假，迭代就提前终止。PROC 的其他返回值是种子的新值。过程 `coll-fold-left` 以某种次序枚举汇集，每次调用 PROC，把汇集的当前值和当前的种子传给它。第一次调用 PROC 时，传入的是 `coll-fold-left` 的参数 SEED；以后每次调用，传入的是前一次调用 PROC 产生的 SEED。汇集耗尽时，或者 PROC 返回的指示值为假时，`coll-fold-left` 就终止迭代，释放所分配的资源，返回当前的 SEED。如果汇集 COLL 是空的，`coll-fold-left` 就不调用 PROC，直接返回自己的参数 SEED。

== enumerator 与生成器

程序设计语言 Icon 使生成器流行起来，用它来遍历实在的和虚拟的汇集。Ruby 和 Python 也支持生成器。Icon 的文档把生成器定义为能够按需产生若干个值的表达式。多值表达式也可以用 `shift` 和 `reset` 来实现［SHIFT］，论文［SHIFT］给出了许多使用的例子。

生成器介于 enumerator 与游标之间。写生成器和写 enumerator 一样容易。它遍历汇集，取得当前元素，然后#emph[交出]（yield）它，即把元素传给一个专门的过程或语法形式。后者返回时，遍历继续进行。另一方面，生成器与流的关系也很简单［ENUM-CC］；这篇文章更详细地讨论了生成器与 enumerator。顺便说一句，文章还表明，Python 中基于生成器的代码几乎可以逐字翻译成 Scheme。生成器第一次提示我们：把 enumerator 与游标联系起来的，是一等 continuation。

和游标、流一样，生成器也是需求驱动的。用户必须显式地请求新值，才能推进遍历。所以，生成器也像游标那样会泄漏资源：说不清何时可以认为迭代已经终止，可以安全地释放相关的资源。

== 怎样在有一等 continuation 的语言中翻转 enumerator

有时确实需要用游标来遍历汇集。理由可能是要把数据从一个汇集搬到另一个汇集，或者要与旧代码对接。如果汇集 API 提供 enumerator，游标就是白得的：把 enumerator 传给一个通用的转换过程，它把 enumerator“里外翻转”，返回一个游标。

下面的代码用 Scheme 这门具有一等 continuation 的语言来演示这种转换。过程 `lfold->lazy-list` 是完全通用的转换过程：它接受#emph[任何]汇集的左 fold enumerator，把 enumerator 转换成流（惰性列表）。流就是游标的一种实现。

```scheme
(define (lfold->lazy-list lfold collection)
  (delay
    (call-with-current-continuation
      (lambda (k-main)
        (lfold collection
          (lambda (val seed)
            (values
              (call-with-current-continuation
                (lambda (k-reenter)
                  (k-main
                    (cons val
                      (delay
                        (call-with-current-continuation
                          (lambda (k-new-main)
                            (set! k-main k-new-main)
                            (k-reenter #t))))))))
              seed))
          '())                          ; 初始种子
        (k-main '())))))
```

本文只是一篇摘要，而函数式语言写成的代码就是最好的摘要。相关讨论留给报告和论文全文。文章［ENUM-CC］更详细地讨论了翻转过程，并给出完整代码和测试用例的链接。

== 怎样在没有一等 continuation 的语言中翻转 enumerator

程序设计语言没有一等 continuation，也仍然可以把 enumerator 转换成游标。不过，需要推广 enumerator 接口，把它变成非递归的。为具体起见，本节用 Haskell 来演示，它就没有一等 continuation。用于其他语言也很直接。

在 Haskell 中，一般的左 fold enumerator 具有如下接口［HINV］：

```haskell
type CFoldLeft coll val m seed = coll -> CollEnumerator val m seed
type CollEnumerator val m seed =
       Iteratee val seed
       -> seed      -- 初始种子
       -> m seed
type Iteratee val seed = seed -> val -> Either seed seed
```

其中 `coll` 是汇集的类型，汇集元素的类型为 `val`，`m` 是任意单子。类型 `seed` 是一个状态变量的类型，如果种子是元组，就是多个状态变量的类型。如果 iteratee 返回 `Right seed'`，迭代就以 `seed'` 为新种子继续下去。如果 iteratee 返回 `Left seed''`，enumerator 就立即停止迭代，释放所有资源，返回 `seed''` 作为最终结果。

顺便说一句，Hal Daume III 提到［DAUME］，这样的左 fold enumerator 在实践中确实有用。把文件看作字符、行或单词的汇集时，他最喜欢用这种办法对文件作迭代。

要把 enumerator 变成非递归的，需要再加一个参数 `self`：

```haskell
type CFoldLeft' val m seed =
       Self (Iteratee val seed) m seed
       -> CollEnumerator val m seed
type Self iter m seed = iter -> seed -> m seed
type CFoldLeft1Maker coll val m seed = coll -> m (CFoldLeft' val m seed)
```

类型为 `CFoldLeft'` 的函数也是 enumerator。不过它不靠递归来推进遍历，而是调用 `Self`。给定 `CFoldLeft1Maker`，既可以得到 `CFoldLeft` enumerator，也可以得到流。前一种转换就是取不动点：

```haskell
hfold_nonrec_to_rec:: (Monad m) =>
       coll -> (CFoldLeft1Maker coll val m seed)
            -> m (CollEnumerator val m seed)
hfold_nonrec_to_rec coll hfold1_maker = do
   hfold_left' <- hfold1_maker coll
   return $ fix hfold_left'
fix f = f g where g = f g
```

把 `CFoldLeft'` 转换成流也同样简单：

```haskell
data MyStream m a = MyNil (Maybe a) | MyCons a (m (MyStream m a))

hfold_nonrec_to_stream::
   (Monad m) => CFoldLeft' val m (MyStream m val)
                -> m (MyStream m val)
hfold_nonrec_to_stream hfold_left' = do
  let k fn (MyNil Nothing)  = return $ MyNil Nothing
      k fn (MyNil (Just c))
        = return $ MyCons c (hfold_left' k fn (MyNil Nothing))
  hfold_left' k (\_ c -> Right $ MyNil $ Just c) (MyNil Nothing)
```

两个转换过程的多态类型表明，它们是通用的，适用于任何汇集和任何遍历。

文章［HINV］用一个具体例子，即把文件看作字符的汇集，演示了 `CFoldLeft'` 的两种转换。Haskell 为这个汇集提供了游标接口 `hGetChar`。那里先实现左 fold enumerator `CFoldLeft'`，再说明怎样把它变回流，也就是怎样只用左 fold enumerator 来表达函数 `myhgetchar` 和 `myhiseof`。推导这两个函数，用不着知道 enumerator 究竟是什么样的。顺便说一句，如果把两个 enumerator 都转换成流，就可以安全地交错使用它们。

== 结论

要系统地访问汇集的值，在有一等 continuation 的语言中，`coll-fold-left` 就是总体最优的接口（第 3 节）：

```
coll-fold-left COLL PROC SEED SEED ... -> [SEED ... ]
PROC VAL SEED SEED ... -> [INDIC SEED SEED ...]
```

在没有一等 continuation 的语言中，最优的接口则是 `CFoldLeft1Maker`（第 6 节）。

基于 enumerator 的接口之所以最优，是因为 enumerator 更容易写，用起来更不容易出错，效率更高，对遍历状态的封装更好，还能避免资源泄漏。

本文给出了把 enumerator 变成游标的通用转换过程。既然有这样的过程，基于 enumerator 的接口与基于游标的接口就可以互相转换。不过前面已经论证，应当以 enumerator 接口为主，在汇集 API 中原生地提供它。对程序员来说，用 enumerator 实现游标，远比反过来更高效、更容易。

接口 `coll-fold-left` 确实已经实现，并在实践中经受了检验。我们为 Scheme 写了一个关系数据库接口［DBINTF］，一直在生产环境中使用。我们还实现了 `coll-fold-left`，用来枚举 TIFF 图像标签目录中的条目。Scheme 的 Collections SRFI［SRFI-44］选用 enumerator `coll-fold-left` 作为主要的遍历接口。Haskell 的 Oracle RDBMS 绑定也在考虑采用类似的接口。

== 参考文献

［SHIFT］Olivier Danvy and Andrzej Filinski. Abstracting Control. Proc. 1990 ACM Conf. on LISP and Functional Programming, pp. 151-160, Nice, France, June 1990.

［Daume］Hal Daume III. Re: From enumerators to cursors: turning the left fold inside out. \
2003 年 9 月 24 日发布在 Haskell 邮件列表上的消息。

［Hutton］Graham Hutton. A tutorial on the universality and expressiveness of fold. Journal of Functional Programming, 9(4):355-372, July 1999.

［ENUM-CC］Oleg Kiselyov. #link("https://okmij.org/ftp/Scheme/enumerators-callcc.html")[General ways to traverse collections]（已收入本文集的《遍历汇集的一般方法》）. January 1, 2004.

［DBINTF］Oleg Kiselyov. Scheme database access tools. May 10, 2003. \
#link("https://okmij.org/ftp/Scheme/lib/db-util1.scm") \
#link("https://okmij.org/ftp/Scheme/tests/vdbaccess.scm")

［HINV］Oleg Kiselyov. #link("https://okmij.org/ftp/Haskell/misc.html#fold-stream")[From enumerators to cursors: turning the left fold inside out]. January 1, 2004. \
初稿于 2003 年 9 月 23 日发布在 Haskell 邮件列表上。

［Bananas］Erik Meijer, Maarten M. Fokkinga, and Ross Paterson. Functional programming with bananas, lenses, envelopes, and barbed wire. In J. Hughes, editor, FPCA'91: Functional Programming Languages and Computer Architecture, volume 523 of LNCS, pp. 124-144. Springer-Verlag, 1991.

［SRFI-44］Scott G. Miller. Collections. Scheme Request for Implementation SRFI-44. October 2003. \
#link("http://srfi.schemers.org/srfi-44/srfi-44.html")

［Shasha］Dennis E. Shasha and Philippe Bonnet. Smooth Talking Your Databases. Dr.Dobbs Journal, July 2002, pp. 46-54.

［Sheard］Tim Sheard and Leonidas Fegaras. A fold for all seasons. Proc. Conf. on Functional Programming and Computer Architecture (FPCA'93), pp. 233-242, Copenhagen, Denmark, June 1993.

［ULLMAN］Jeffrey Ullman. Principles of Database Systems. Second Edition, 484 pp. Computer Science Press, 1982.

［Veldhuizen］T. Veldhuizen. #link("http://osl.iu.edu/~tveldhui/papers/Expression-Templates/exprtmpl.html")[Expression Templates]. C++ Report, Vol. 7 No. 5 June 1995, pp. 26-31.
