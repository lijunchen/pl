#import "../common.typ": *

= 单子与反射 <oleg-monadic-reflection>

#note[原文：#link("https://okmij.org/ftp/Computation/monadic-reflection.txt")[Re: monads and reflection]，2003 年 8 月 26 日发布在新闻组 comp.lang.scheme 上，后来略有编辑。索引页条目见 #link("https://okmij.org/ftp/Computation/monads.html#monadic-reflection")[Monadic reflection and reification]（已收入本文集的《Haskell 等语言中的单子》）。]

David A. Herman 写道：

#quote(block: true)[我听说过一些警告，针对的是这篇论文所用的构造，也就是单子式反射。]

单子式反射就是“运行”单子。例如，你在 Haskell 代码里看到 `runST`，看到的就是单子式反射。又如函数 `getChar`，它是把一个 I/O 动作具体化的结果：这个函数把效应表示为纯的值（`IO Char`）。函数 `unsafePerformIO` 则把这个值变成（即反射成）效应。

Filinski 用的 bind 记法略有不同：他把 `m >>= f` 写成 `f* m`（也就是交换两个操作数）。这种记法用在实际编程中也许不那么方便，却能让人看清更多东西。`*` 可以读作二元运算符：

```haskell
(*):: (a->M b) -> M a -> M b
```

也可以看作一元后缀运算符。这样，`(f*) m` 就是普通的应用，而后缀 `(*)` 的类型为

```haskell
(*):: (a->b) -> (M a -> M b)
```

这正是 `fmap`。如果有一个函数 `f::a->b`，它把 `a` 变成 `b`，并且带有效应，就可以得到单子式的（即提升后的）函数

```haskell
        f*:: M a -> M b
即      f* = \m -> reify(f (reflect m))
```

函数 `f*` 不再#emph[产生]任何效应，而仅仅#emph[指称]效应。在 Scheme 里，可以把 `delay` 看作 `reify`，把 `force` 看作 `reflect`。

#quote(block: true)[可我不确定 Scheme 与单子风格是不是合得来。在我看来，把 Haskell 的类型推断同重载的单子操作、do 记法结合起来，是一种优雅的做法。]

是的，不过 Scheme 的做法同样优雅。考虑运行下面这一串 MonadPlus 计算：

```haskell
m1 >>= f1 >>= f2 >>= f3 >>= f4
```

假设 `f1` 真的“失败”了。Haskell 还得执行余下的各个 `>>=`，才能把这个异常一路传到末尾。而在 Scheme 中，一做 `shift`，就实实在在地跳过余下的所有应用，直达（动态作用域中）最近的 `reset`。

Haskell 中的单子形成了一种独立的、类似 CPS 的子语言，bind，即 `(>>=)`，表示这种语言中的应用。这种语言的项全都是 CPS 形式的，所以即使宿主语言不严格，执行也是顺序的（Plotkin 的无关性定理）。正如 Filinski 以及他之前的 Moggi 所指出的，在带效应的严格语言里，语言本身就保证了顺序执行的纪律，用不着再借显式的单子来额外费这番周折。
