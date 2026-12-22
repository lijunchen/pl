#import "../common.typ": *

= 遍历汇集的一般方法 <oleg-enumerators-callcc>

#note[原文：#link("https://okmij.org/ftp/Scheme/enumerators-callcc.html")[General ways to traverse collections]，作者最后更新于 2011 年 5 月 4 日。]

本文分析遍历汇集的各种方法，尤其关注其中最复杂、最一般的情形：只枚举汇集的一个子集，而且所做的动作取决于先前见过的元素。我们还讨论 Icon 和 Python 中那样的生成器。文中提出了一种方便的通用 enumerator，它可以用在诸如真正函数式的数据库接口之类的地方。

本文最初写于 2000 年 4 月。此后，文中对 enumerator 的分析又得到了进一步的研究，并推广到了其他语言。网页 \[generators\] 和 \[iteratees\] 是这一话题最新的阐述。本文首次提出的那种方便而通用的 enumerator 已经在实践中得到检验：我们实现了左 fold enumerator，以函数式的方式访问（对象）关系数据库 \[database-access\]。这个接口已在生产环境中使用。基于通用左 fold 的接口是 Collection SRFI 的基础，还用在了一个 TIFF 库中 \[TIFF\]，甚至用到了别的语言里 \[nonrec-fold-stream\]。

本文还演示了 call/cc 一个不平凡的用法：把遍历“里外翻转”。在这一应用中，call/cc #emph[不能]换成简单的 throw/catch 结构。后来，这个翻转过程推广到了最一般的 enumerator \[inversion-src\]。原来只要稍加修改，在没有一等 continuation 的语言（比如 Haskell）里也能把迭代翻转过来 \[nonrec-fold-stream\]。

+ 引言
+ `for-each` enumerator 的提前终止与翻转
+ Icon、Python 和 Scheme 中的生成器
+ 游标、enumerator 与惰性表
+ 摸索最好的 enumerator
+ 终结问题：枚举之后回收资源
+ 结论
+ 参考文献

== 引言

设有一个汇集，带有 `for-each` 式的 enumerator：文件系统的目录、XML 文档、后缀树，或者执行 DBMS/ODBC 的 `SELECT` 语句所得的“动态”汇集。我们想取出汇集中满足某个条件（含有特定的关键词、读音相近等等）的前 10 个元素。

就这个例子而言，我们考虑形如 `65537x+5 mod 1997` 的数组成的汇集，选取的条件是能被 7 整除。为了让问题不那么平凡，设这个汇集用树堆（treap）\[Treap\] 表示。这个例子用不到树堆的全部本领：对我们来说要紧的是，树堆是一种高级的汇集，而且实现了 `for-each` enumerator。\[inversion-src\] 给出了一个更一般的例子。

有必要先说一说术语，因为术语相当容易混淆。我们把 `for-each` 式的过程称为 #strong[enumerator]。请注意词尾 #emph[OR] 表示主动的一方。正是这个过程接受一个汇集和一个处理器，把处理器依次应用到汇集的每个元素上。处理器本身则称为 #strong[iteratee]，因为它是#emph[被]应用的一方——由主动的实体，即 enumeratOR，来应用。按理说，enumerator 清楚汇集的内部情况：它知道怎样按某种（规定的）顺序取出元素，也知道什么时候停下。处理器不知道这些，也不应当知道。iteratee 的任务是对当前元素做点什么，至于当前元素是怎么得来的，与它无关。

== `for-each` enumerator 的提前终止与翻转

我们先考虑最直截了当的实现，把它当作基准。这个例子以及后面各例的完整代码见 \[enumerators-src\]。

```scheme
     (define (get-good-numbers-dumb treap count-max)
       (let ((count 0) (result '()))
         ((treap 'for-each-ascending)
           (lambda (key-value)
             (let ((x (car key-value)))
               (and (< count count-max) (good-value? x)
                 (begin
                   (set! count (+ 1 count))
                   (set! result (cons x result)))))))
         (reverse result)))

     (cerr (time (get-good-numbers-dumb treap pagesize)) nl)
         23 ms real time
         20 ms cpu time (20 user, 0 system)
         1 collection accounting for 0 ms cpu time (0 user, 0 system)
         171136 bytes allocated
         no minor faults
         no major faults
     (42 49 56 63 70 112 119 126 133 140)
```

这个解法里赋值很显眼：要推进状态，就离不开赋值。状态必须用（相对于 iteratee 而言的）全局变量来表示，这些变量才能从 iteratee 的一次调用保留到下一次调用。

更聪明的办法是，做完了就从 enumerator 中逃逸出来：

```scheme
     (define (get-good-numbers-cc treap count-max)
       (let ((count 0) (result '()))
         (call-with-current-continuation
           (lambda (escape)
             ((treap 'for-each-ascending)
               (lambda (key-value)
                 (let ((x (car key-value)))
                   (and (good-value? x)
                     (begin
                       (set! count (+ 1 count))
                       (set! result (cons x result))
                       (if (>= count count-max)
                         (escape #f)))))))))
         (reverse result)))

     (cerr (time (get-good-numbers-cc treap pagesize)) nl)
         2 ms real time
         0 ms cpu time (0 user, 0 system)
         no collections
         15416 bytes allocated
         no minor faults
         no major faults
     (42 49 56 63 70 112 119 126 133 140)
```

我们换个思路：把汇集看成一张#emph[惰性表]。惰性表是一个 promise，强制求值后返回 `'()` 或 `(cons value lazy-list)`： \
`data LazyList a = Promise (Nil | (Cons a (LazyList a)))`

```scheme
     (define (treap->lazy-list treap)
       (delay
         (call-with-current-continuation
           (lambda (k-main)
             ((treap 'for-each-ascending)
               (lambda (key-value)
                 ; (cerr "\nIn treap->lazy-list's iteratee: " key-value "\n")
                 (call-with-current-continuation
                   (lambda (k-reenter)
                     (let ((x (car key-value)))
                       (k-main (cons x
                           (delay
                             (call-with-current-continuation
                               (lambda (k-new-main)
                                 (set! k-main k-new-main)
                                 (k-reenter #f)))))))))))
             (k-main '())))))
```

有了它，就可以这样写：

```scheme
     (define lazy-treap-list (treap->lazy-list treap))

     (define (get-good-numbers-ll lazy-treap-list count-max)
       (let loop ((count 0) (llst lazy-treap-list) (result '()))
         (cond
           ((or (>= count count-max) (fnull? llst)) (reverse result))
           ((good-value? (fcar llst))
             (loop (+ 1 count) (fcdr llst) (cons (fcar llst) result)))
           (else
             (loop count (fcdr llst) result)))))

     (cerr (time (get-good-numbers-ll lazy-treap-list pagesize)) nl)
         5 ms real time
         0 ms cpu time (0 user, 0 system)
         no collections
         47752 bytes allocated
         no minor faults
         no major faults
     (42 49 56 63 70 112 119 126 133 140)
```

请注意树堆 iteratee 开头那一行被注释掉的代码，它调用过程 `cerr`。把那一行的注释去掉，就能亲眼看到：执行 `get-good-numbers-ll` 期间，iteratee 只在绝对必要的时候才被调用。除此之外，`lazy-treap-list` 看上去就和普通的表一样。这样一来，即便是复杂的、依赖历史的遍历也很容易实现：表可以用各种各样的方式来走。`get-good-numbers-ll` 其实就是一个用纯函数式风格实现的有限状态机，只是稍加掩饰而已。

就性能而言，惰性表肯定胜过笨办法的枚举：用不着的元素，惰性表就不去取。不过惰性表还是比不上提前逃逸。

过程 `get-good-numbers-ll` 是纯函数式的：遍历的状态抽象成了一个惰性点对，这是个一等对象。要推进遍历，就得#emph[显式地]应用 `fcdr`（也就是 #emph[next]）之类的方法，还得显式地检查是否到了 EOF。在这一点上，惰性表与 STL 迭代器非常相似。相比之下，`for-each` enumerator 不给 iteratee 任何关于遍历的当前状态或历史的提示。

过程 `treap->lazy-list` 把 call/cc 的本领发挥到了极致：它不仅能逃出一个作用域，还能重新进入。`treap->lazy-list` 无法用更简单的、类似 throw 的结构来实现。在这个例子中，enumerator 与它的调用者互为#emph[协程]。要在 Scheme 中实现这样的协程，非得有 call/cc 的全部能力不可。

关于 call/cc 的命运，曾经有过一场讨论。毫无疑问，call/cc 让 Scheme 的实现者吃了不少苦头。值得吗？本文的结论喜忧参半。提前逃逸的解法用 call/cc 只是为了抛出一个不可重入的异常。即便没有 call/cc，换成它较弱的亲戚 `throw` 或 `raise`，这个解法也照样可行。只有 `treap->lazy-list` 需要完整的 call/cc。如果我们能控制 iteratee 的实现，却控制不了它的 iteratOR，要把迭代“翻转”过来，完整的 call/cc 似乎就必不可少。我们得到了灵活性，但也要准备好应付性能、终结以及资源用量过大的问题。

更一般的迭代翻转过程以及几个验证测试见 \[inversion-src\]。

== Icon、Python 和 Scheme 中的生成器

讲生成器的这一节已经扩充到定界控制、ML 和 Haskell，并移到了另一份文档：\[generators\]

== 游标、enumerator 与惰性表

遍历汇集的另一种办法是用#emph[游标]。游标常常被称作流或迭代器，容易让人混淆。游标的例子有 C++ STL 迭代器、SQL 游标、C 的流、UNIX 文件。（只读的）游标让用户读取当前值并推进游标。这两个操作常常合而为一（参见 C 的 `getc()`）。

Ben Escoto 在讨论 Scheme 中生成器的一篇很有见地的跟帖里 \[generators-disc\]，指出了游标几处令人不快的地方。

第一个问题是怎样告诉用户已经没有值可取了。汇集取尽时，游标操作通常会返回一个“带外”值，比如 EOF（参见 `getc()`），或者报错（参见 SQL 游标），或者抛出异常（Python 的 `iterator.next()`）。这几种办法似乎都不能完全令人满意。

有些汇集也许允许游标回退，有些则不允许。与网络连接相关联的游标，或者即时计算值的游标，往往不允许回退。如果不能先往前看一个以上的元素再退回来，一些重要的流处理函数就很难写了。

enumerator 与游标不同，它不必做什么特别的事来告诉 iteratee 遍历已经结束：enumerator 只要返回就行了。带外值的问题、用户忽视这类值的问题，也就都不存在了。

惰性表虽然看上去与游标颇为相似，却也没有上面这些缺点。惰性表要么是一个点对（这时它的第一个元素就是当前值），要么是空表（这时遍历已经结束）。我们要强调，惰性表中点对的 promise 可以被强制求值不止一次，之后的强制求值都相当于恒等函数。惰性点对强制求值后得到一个普通的点对，这个点对可以并入别的表。因此，惰性表#emph[总是]允许回退，而且回退多少都行，对用户来说是透明的。

惰性表唯一的不便之处（Ben Escoto 也指出了）是，`map`、`filter`、`fold` 等许多标准的表操作都得专门为惰性表重写一遍。在隐式强制求值的 Scheme 系统中，就不会出现这个问题。

== 摸索最好的 enumerator

如果能自己实现汇集，就可以构造一个允许提前退出的 enumerator。例如，这样的 enumerator 可以检查 iteratee 的返回结果：如果是 `#f`，就放弃迭代；如果是 `'()`，遍历就继续下去；其他任何值则加入一张表，这张表按顺序积累 iteratee 各次调用的有意义的结果。

最好的 enumerator 应当让 iteratee 把自己的私有状态显式地从一次调用传到下一次调用，就像 `unfold` 组合子（见 SRFI-1）把 `seed` 传来传去那样。不过应当用上某种语法，让 iteratee 更容易把状态数据打成一个“包裹”，到下一次迭代时再拆开。例如，可以设想下面这样的 enumerator：

```scheme
     (enumerate
      (lambda (curr-elem count result)
         (let ((x (car key-value)))
           (if (good-value? x)
               (let ((new-count (+ 1 count)))
                 (values (< new-count count-max)     ; 第一个值为 #f 时
                         new-count                   ; 将提前终止
                         (cons x result)))           ; 迭代
               (values #t count result)
               )))
      treap
      0              ; count 的初始值
      '()            ; result 的初始值
     )
```

上例中的 iteratee 接受三个参数。第一个是当前元素，与普通的 `for-each` 传给 iteratee 的参数相仿。另外两个参数的初始值作为 enumerator 的调用参数给出。iteratee 收到几个参数，就必须返回几个值。第一个返回值必须是 `#t` 或 `#f`：如果是 `#f`，遍历就提前终止；否则可以继续——当然，前提是还有元素可枚举。其余的返回值作为第二个及以后的参数，传给 iteratee 的下一次调用。enumerator 返回若干个值，即 iteratee 最后一次调用所得的多值去掉第一个值后剩下的部分。如果 iteratee 一次也没被调用，就返回初始值。还可以设想类似的过程 `enumerate-replace` 或 `enumerate-replace!`，它们用 iteratee 的第一个返回值来更新当前元素，前者是函数式的，后者是破坏性的。

这只是一个建议。也可以把它看作一份蓝图，用来设计一个真正有 Scheme 精神的、类似 ODBC 的接口；这时所说的汇集就是一条 SELECT 语句的结果。我很想听听，这一切是否有道理。

写下上面那句话以后，提议的 enumerator 接口确实经过了试用，结果令人满意。它最早实现在一个关系数据库访问库中 \[database-access\]。这个接口已在生产环境中使用。基于通用左 fold 的接口是 Collection SRFI 的基础，还用在了一个 TIFF 库中 \[TIFF\]，甚至用到了别的语言里 \[nonrec-fold-stream\]。LL3 上的报告 \[LL3-enumerators\] 更详细地讨论了这个接口。

== 终结问题：枚举之后回收资源

Joe Marshall 说：

#quote(block: true)[
你考虑过给 iteratee 传一个继续迭代的函数吗？那样的话，iteratee 大致是这个样子：

```scheme
     (lambda (this-element current-state continue-iteration)
       (let ((next-state (combine this-element current-state)))
         (if (done? next-state)
           next-state
           (continue-iteration next-state))))
```
]

这个解法（还有前面的惰性表解法）有一个麻烦的性质：要继续遍历，就得调用一个特殊的函数；要停止遍历，iteratee 什么特别的事都不用做，返回就行了。这与惰性表解法有点相似：在那里，元素处理器必须强制求值一个 promise，才能取到汇集的下一个元素。与之相反，在上面提议的 enumerator 中，要停止遍历，iteratee 必须向调用者返回一种特殊的值；返回其他值，迭代就默认继续下去。

遍历一个汇集可能需要资源，比如一个栈、一条数据库连接、一个 DIR 句柄、XML 文档的 DOM 树，等等。这些资源由 enumerator 负责分配。iteratee 明确告诉 enumerator 停下来，或者汇集已经取尽，enumerator 就可以有条不紊地释放这些资源。

反过来，如果只有显式调用 `continue-iteration` 函数才能推进迭代，那么什么时候释放资源就不那么一清二楚了。显然，`continue-iteration` 这个过程（闭包）被垃圾回收的时候，应当认为枚举已经终止。这要求能把#emph[终结器]与对象关联起来，而这并不是标准的功能。好在 Gambit 提供了“遗嘱”（will），而且正是用它来达到这个目的：端口被垃圾回收时释放文件句柄。可惜，垃圾回收（GC）在什么时候进行，并没有精确的规定。GC 往往只在内存吃紧时才运行。这样一来，下面的例子

```scheme
     (do ((i 0 (+ i 1))) ((>= i 1000))
       (open-input-file "/dev/null" (lambda () #f)))
```

内存还远没用完，文件句柄就先用完了。另一方面，下面的代码虽然同样无聊，却能顺利跑完：

```scheme
     (do ((i 0 (+ i 1))) ((>= i 1000))
       (with-input-from-file "/dev/null" (lambda () #f)))
```

顺便一提，这个例子是从 Python 的 FAQ 里偷来的，那一节本来是要说明，为什么 Python 的引用计数 GC 可能比 Java 的标记—清除 GC 好。

前面考虑过的惰性表解法和 STL 迭代器也有这个终结问题。因此，坚持要求 iteratee 不得从 enumerator 中逃逸，似乎确有道理。诚然，iteratee 可能会调用一个在进入 enumerator 之前捕获的 continuation。因此，enumerator 应当用 `dynamic-wind` 来察觉这种逃逸的企图：在 iteratee 逃在外面的时候，卸掉多余的资源，切换到一种“低功耗”的“休眠”模式。

== 结论

本文试图设想一个“完美的” enumerator、enumerator 接口，或者说一种 #emph[enumerator 模式]。如果所有的汇集都支持这个一般的接口，需要用 call/cc 去硬改它们的场合就会少得多。

其实，有时可能仍然需要翻转迭代，比如要把#emph[某些]元素从一个汇集移到另一个汇集。让同一个复制用的 iteratee 同时受两个 enumerator 的控制，看来非常困难。有没有一种通用的办法，把两个或更多的 enumerator 串接起来？我连从哪儿下手都不知道。

我们应当指出，有些问题似乎适合用事件回调的方式来解决，即“别找我们，我们会找你”的风格：由 enumerator 驱动 iteratee。另一些问题则更适合 `read-char`、`GetNextEvent` 的风格：把枚举翻转过来。

上面提议的基于左 fold、可以提前终止的 enumerator 已经实现并在实践中经过了检验，特别是在一个数据库访问库中 \[database-access\]。该文献所引的例子表明，这个接口能处理 `EXISTS` 及其他子查询、表表达式、汇集数据类型、大地测量 datablade 的数据类型和函数，以及其他种种花样。有了这个 enumerator，即便是对象关系数据库这样复杂的汇集，也确实能给出函数式的接口。

== 参考文献

\[generators\] #link("https://okmij.org/ftp/Computation/generators.html")[Generators: the API for traversal and non-determinism]（已收入本文集的《生成器：遍历、迭代与非确定性的 API》）

\[iteratees\] #link("https://okmij.org/ftp/Haskell/Iteratee/")[Iteratees:] Incremental multi-level input processing and collection enumeration（已收入本文集的《增量的多层输入处理与汇集枚举》）

\[LL3-enumerators\] #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#enumerator-stream")[Towards the best collection traversal interface]（已收入本文集的《增量的多层输入处理与汇集枚举》）

\[enumerators-src\] #link("https://okmij.org/ftp/Scheme/enumerators-callcc-code-old.scm")[enumerators-callcc-code-old.scm]（8K） \
树堆枚举诸例的完整代码。

\[inversion-src\] #link("https://okmij.org/ftp/Scheme/enumerators-callcc-code.scm")[enumerators-callcc-code.scm]（4K） \
enumerator 翻转过程的完整代码，以及几个测试。

\[generators-src\] #link("https://okmij.org/ftp/Scheme/generators.scm")[generators.scm]（6K） \
生成器诸例的完整代码。

\[nonrec-fold-stream\] #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#fold-stream")[The enumerator inversion procedure in Haskell]（已收入本文集的《增量的多层输入处理与汇集枚举》）

\[database-access\] #link("https://okmij.org/ftp/Scheme/lib/db-util1.scm")[db-util1.scm]（24K） \
Scheme 数据库访问工具 \
#link("https://okmij.org/ftp/Scheme/tests/vdbaccess.scm")[vdbaccess.scm]（5K） \
起示范作用的回归测试 \
#link("http://www.metnet.navy.mil/Metcast/Code/gief-serve.scm") \
在生产环境中使用基于左 fold 的数据库接口的一个例子。

\[TIFF\] #link("https://okmij.org/ftp/Scheme/binary-io.html#tiff")[Handling a TIFF file in Scheme]（已收入本文集的《二进制 I/O 及其应用》）

\[Treap\] #link("https://okmij.org/ftp/Scheme/index.html#treaps")[Treaps:]（已收入本文集的《Scheme 杂集》）A sorted dictionary data structure based on randomized search trees.

\[generators-disc\] Ben Escoto. Re: Generators in Python, Icon and Scheme. 2001 年 10 月 3 日 01:50:02 PST 贴在 comp.lang.scheme 上的一条消息。

本页最初汇编自 2000 年 4 月 16 日至 20 日贴在 comp.lang.scheme 新闻组上的三篇文章，题为 General ways to traverse collections, and the fate of call/cc。讲生成器的一节基于 2001 年 10 月 2 日贴在 comp.lang.scheme 上的文章 Generators in Python, Icon and Scheme。
