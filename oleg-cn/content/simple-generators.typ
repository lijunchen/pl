#import "../common.typ": *

= 简单生成器：惰性求值的替代方案 <oleg-simple-generators>

#note[原文：#link("https://okmij.org/ftp/continuations/PPYield/index.html")[Simple Generators: Alternative to Lazy Evaluation]，作者最后更新于 2023 年 8 月 11 日。]

#note[相关文章：本文集所收的《生成器：遍历、迭代与非确定性的 API》。]

== 引言

增量式的流处理在实践中无处不在，它是惰性求值最有力的论据。惰性求值促进模块化，让我们能把分别开发的流生产者、消费者和转换器黏合在一起。惰性列表处理已经成为 Haskell 的一项基本特性。它也暴露了惰性求值最糟糕的一面：与效应不相容，内存使用难以预测，而且常常大得出奇。Haskell 编程的经验之谈，有很大一部分就是绕开惰性求值的种种办法。

我们提出一种基于有类型的#emph[简单生成器]的增量式流处理编程风格。它像惰性求值一样，促进模块化以及生产者与消费者的解耦。然而，简单生成器把惰性求值中固有的、隐式的挂起与恢复显露出来，因而在有效应时依然稳健。简单生成器让我们能准确地推理#emph[内存消耗]和延迟。它们既可以在严格语言中实现，也可以在惰性语言中实现。简单生成器的实现异常简单而高效，这有力地促使我们去探究并推进其表达能力的极限。

为了证实我们的主张，我们给臭名昭著的美化打印问题提出了一个新的解法。与早先的解法一样，它是线性的、无回溯的，并且延迟有界。它还是模块化的，组织为一串分别开发的流转换器，因而更容易编写和测试，也更容易精确地分析延迟、时间和空间消耗。它与包括 IO 在内的效应相容，使我们能从文件中读取源文档，边读边排版。

本文是与 Simon Peyton-Jones 和 Amr Sabry 的合作成果。

=== 版本

当前版本为 2012 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/PPYield/yield-pp.pdf")[`yield-pp.pdf`]（242K） \
Lazy v. Yield: Incremental, Linear Pretty-printing \
论文的完整版，发表于 Proceedings of the 10th Asian Symposium on Programming Languages and Systems. Kyoto, Japan, December 11-13, 2012. \
Springer's LNCS 7705, pp. 190-206

#link("https://okmij.org/ftp/continuations/PPYield/talk.pdf")[`talk.pdf`]（184K） \
2012 年 12 月 12 日在日本京都 APLAS 2012 上所作报告的带注释幻灯片。

== 惰性求值的辉煌与苦难

我们来回顾一下公认的惰性求值最大的魅力和最大的缺点。John Hughes 在他那篇著名的论文中，把惰性求值视为函数式程序设计之所以重要的主要原因之一。通过解耦数据的生产者和消费者，惰性求值使代码得以复用，并提倡以组合子拼装的方式编程。可惜，这项最大的优点与效应不相容，而我们为之付出的代价，是估计程序的空间需求、堵住内存泄漏时那种折磨人的困难。

为了说明这一点，我们采用 Lennart Augustsson 2011 年 5 月那篇引起广泛讨论的博客文章中的主要例子。这个例子是 Haskell 函数 `any`，它判断列表中是否有元素满足给定的谓词。

```haskell
        any :: (a -> Bool) -> [a] -> Bool
```

当谓词对列表的某个元素返回 `True` 时，`any` 应当返回 `True` 并停止扫描列表。这个函数可以由两个已经写好的标准 Haskell 函数 `or` 和 `map` 复合而成：

```haskell
        any f = or . map f

        or  :: [Bool] -> Bool
        map :: (a -> b) -> [a] -> [b]
```

只要列表中含有满足谓词的元素，这样定义的 `any` 确实会返回 `True`——即使列表是无穷的：

```haskell
        t1 = any (>10) [1..]
        -- True
```

在严格语言中我们得不到任何结果：参数必须在应用之前完全求值，因此 `or` 要等 `map f` 结束之后才能开始工作——而如果 `map f` 应用于一个无穷列表，它就不会结束。无穷列表并非无聊的噱头：虽然所有实际的程序都只检查无穷列表的一个有限前缀，但这个前缀有多长，往往很难事先知道。惰性求值让我们不必猜测界限、施加任意的限制。相反，惰性求值按需生成给定任务所需的那么多列表元素。

即使列表是有限的，按需求值也有帮助。在严格语言中，`map f` 必须先构建出由布尔值组成的中间列表，`or` 才能在其中搜索。在 Haskell 中，`map f` 一产生中间列表的一个新元素，`or` 就消费它。中间列表从不会被完整地构造出来。

`any` 的处理链还可以加长。例如，输入的数的列表可以是解析一列文本的结果。

```haskell
        t2 = any (>10) . map read . lines $ "2\n3\n5\n7\n11\n13\nINVALID"
        -- True
```

分行、解析、比较——全都是增量地、按需地进行的。确实，尽管 `"INVALID"` 无法解析为数，`t2` 仍返回 `True`。找到满足条件的元素之后，对整数列表就不再有需求，其余部分也就不会被构造出来。

但如果要解析和搜索的字符串需要从文件中读取呢？假定 `read_string` 是一个从文件中读取字符串的 IO 动作，我们可以把代码改写为

```haskell
        (any (>10) . map read . lines) `fmap` (read_string fname :: IO String)
```

可是，`read_string` 需要读取文件的多少内容呢？只要 `any` 还需要数据，就得一直读下去。然而，`any` 是一个纯函数，消费的是 `IO` 动作 `read_string` 的结果，而这个动作要完全结束之后才返回结果。动作不能在半途交出结果。因此，在 `read_string` 还在读的时候，`any` 无法给它反馈。没有反馈，`read_string` 别无选择，只能读完整个文件。我们失去了增量性和提前终止，要重新获得它们，就得彻底重写代码。

但动作是可以在半途交出结果的，只要按需挂起和恢复！这就是所谓惰性 IO：标准 Haskell 函数 `hGetContents` 安排了对文件的按需读取：

```haskell
        t2_lazy = do
          h   <- openFile test_file ReadMode
          str <- hGetContents h
          let result = any (>10) . map read . lines $ str
          return result
```

然而，惰性 IO 并不是解决办法：它本身就是问题。它的许多陷阱在别处已有详细描述（见 FLOPS 2012 的论文）。例如：上面的代码中有打开文件的动作，却没有关闭文件的动作。由于这个例子的要点是一找到满足条件的行就返回 `True`，文件一般不会被读完。因此，我们只能依靠垃圾回收器来关闭文件，等它什么时候顾得上——如果它会顾上的话。于是，惰性 IO 代码泄漏了一种稀缺资源：文件句柄。当输入来自管道或网络信道时，惰性 IO 的问题尤其严重。`hGetContents` 实际上读多少，并没有规定。它通常按整个缓冲区来读，而且可能任意地预读，对于通信信道来说，这可能（而且确实会）导致死锁。

我们用一门严格语言来重写读取—解析—检查的流水线 `t2`，这门语言通过（严格的）IO 单子嵌入在 Haskell 中。

```haskell
        t2_strict = bracket (openFile test_file ReadMode) hClose (loop (>10))
         where
          loop f h = do
            r <- liftM f $ liftM read $ hGetLine h
            if r then return True else loop f h
```

这段代码读取的文件内容，恰好够判定文件中有没有哪一行的数大于 10。我们获得了增量处理和提前终止。代码中现在有了 `hClose`：一旦结果确定，文件必定会被关闭。严格语言让我们能推理内存、文件句柄等资源，并严密地控制它们。然而，组合性丧失了。程序 `t2_strict` 不是通过组合标准的列表处理函数写成的。我们不得不显式地写出递归，并把 `or` 内联进去，从而放弃了代码复用。Lennart Augustsson 在他的博客文章中详细阐述了严格语言的这一主要缺点。

还有一种选择：通过流，即单子列表，来做增量 IO：

```haskell
        data ListV m a = Nil | Cons a (List m a)
        type List m a = m (ListV m a)
```

与惰性 IO 一样，流处理让我们能复用代码，并通过把先前写好的片段串成流水线来构建程序。也与惰性 IO 一样，流处理会泄漏文件句柄之类的资源；详见配套的代码。

总结一下：非严格求值通过解耦生产者和消费者来促进模块化和组合性。它与效应不相容，并使推理内存和其他资源变得非常困难。相比之下，严格语言有出色的资源代价模型，并且与效应相容，但它把数据的消费者和生产者耦合在一起，从而破坏模块化、妨碍复用。不过，即使在严格语言中，也有办法把生产者和消费者解开：生成器。

=== 版本

当前版本为 2012 年 12 月。

=== 参考文献

Lennart Augustsson: More points for lazy evaluation, May 2011 \
#link("http://augustss.blogspot.com/2011/05/more-points-for-lazy-evaluation-in.html")

#link("https://okmij.org/ftp/continuations/PPYield/YAny.hs")[`YAny.hs`]（9K） \
这个例子的完整代码

APLAS 的论文简要谈到了“打结”（tying the knot）——一方面它是一项迷人的应用，另一方面也让我们可能用自己的绳子把自己捆住。

#link("https://okmij.org/ftp/Haskell/index.html#memo-off")[Preventing memoization in (AI) search problems]（已收入本文集的《Haskell 程序设计杂篇》） \
在非确定性程序设计、概率程序设计以及一般的 AI 搜索问题中，记忆化恰恰是错误的取舍，惰性求值因而成了恼人的障碍。

#link("https://okmij.org/ftp/Haskell/Iteratee/describe.pdf")[`describe.pdf`]（334K） \
在 FLOPS 2012 上报告的论文的完整版。论文的前半部分描述了惰性 IO 的许多问题。

== Haskell 中的简单生成器

生成器把惰性求值的主要魅力——模块化和组合性——带到了严格的、按值调用的语言中，而且与效应相容。本文讲的是#emph[简单生成器]，其接口如下。（OCaml 中的简单生成器甚至更简单，简单到了平凡的地步，见后文“OCaml 中的简单生成器”一节。）

```haskell
        type GenT e m
        instance MonadTrans (GenT e)

        type Producer m e            = GenT e m ()
        type Consumer m e            = e -> m ()
        type Transducer m1 m2 e1 e2  = Producer m1 e1 -> Producer m2 e2


        yield   :: Monad m => e -> Producer m e
        runGenT :: Monad m => Producer m e -> Consumer m e -> m ()
        foldG   :: Monad m => (s -> e -> m s) -> s -> Producer (StateT s m) e -> m s
```

接口很简单：一个抽象类型 `GenT e m a` 和三个函数。`GenT e` 是生成器的单子变换器，这种生成器在某个单子 `m` 中#emph[产出]（yield）类型为 `e` 的值。直观地说，产出就像跟踪，就像代码中嵌入的 `printf` 或类似的调试跟踪语句。程序运行时，会把跟踪到的中间结果发送出去，通常是发到日志文件。调试器可以截获跟踪数据来分析。

`Producer m e` 是一个只为其跟踪（即类型为 `e` 的值）而执行的计算；总的结果无关紧要。生成器接口提供了一个原语生产者 `yield`。其他的生产者通过单子组合构建：例如，一个读取文件并逐个产出其字符的生产者。

```haskell
        fileG :: (GBracket m, MonadIO m) => FilePath -> Producer m Char
        fileG fname = gbracket (liftIO $ openFile fname ReadMode) (liftIO . hClose) loop
         where
          loop h = do
           b <- liftIO $ hIsEOF h
           if b then return () else liftIO (hGetChar h) >>= yield >> loop h
```

总的结果确实无关紧要：运行 `fileG` 是为了它产出的数据。这段代码看上去像前面那个贯穿始终的例子中的严格 IO 代码 `t2_strict`。需要强调的是，一旦得到结果（或异常），文件句柄就会被关闭。与严格 IO 一样，生成器让我们能计量并严密控制资源。与 `t2_strict` 代码不同，`fileG` 不对文件数据做任何处理——它只是产出数据。函数 `fileG` 只是一个生产者。文件数据的消费被干净地分离出来了；同一个 `fileG` 生产者可以与许多消费者一起使用。

`Consumer m e` 是一个要在“截获的跟踪数据”上执行的动作。标准函数 `putChar` 就是一个简单的消费者。它的类型确实是 `Consumer IO Char`。原语 `runGenT` 把生产者和消费者连接起来，就像调试器设置在跟踪点要做的动作，然后运行程序。把 `fileG` 和 `putChar` 连起来，就得到把文件复制到标准输出的 `cat` 程序。

```haskell
        catG :: FilePath -> IO ()
        catG fname = fileG fname `runGenT` putChar
```

简单生成器的语义非常简单，体现在下面这个等式中

```haskell
        runGenT C[yield v] consumer === C[consumer v]
```

其中 `C[]` 是一个不含嵌入的 `runGenT` 的（单子）求值上下文。消费者动作#emph[就在跟踪点上]执行。在 `catG` 的情形中，读到的字符立即被写出；不构建任何中间数据结构。

一个更有趣的消费者，是列表上的函数 `or :: [Bool] -> Bool` 在生成器上的对应物。

```haskell
        orG :: Monad m => Producer (ErrT Bool m) Bool -> m Bool
        orG gen = either id (const False) `liftM` runErrT (runGenT gen orC)
         where
          orC :: MonadError Bool m => Consumer m Bool
          orC True  = throwError True
          orC False = return ()
```

Haskell 的 `or` 的语义有意未作完全规定：每当找到一个 `True` 元素，`or` 就应当停下来并返回 `True`。然而，`or` 不必立即停下。只要这种推测是有界的，它可以推测性地多检查列表中的几个元素。有了效应，我们就承受不起这种含糊：任何推测都会变得可观察。通过抛出异常，`orG` 清楚地表明，#emph[一旦]找到 `True` 元素，求值就真的停止了。

简单生成器之所以有趣，在于 `yield` 不仅是一个生产者，也是一个消费者。确实，`yield` 也具有类型 `Consumer (GenT e m) e`。换句话说，数据的消费者自己也可以使用 `yield`，来生产别的数据。由简单生成器的等式语义可以推出下面这条定律：

```haskell
        runGenT gen yield           === gen
```

其中 `gen` 是任意的生成器。因此，`yield` 是 `runGenT` 的左单位元和右单位元。

由于 `yield` 既是消费者又是生产者，我们就可以编写转换器：`Transducer m1 m2 e1 e2` 消费类型为 `e1` 的数据，产出 `e2`。如果把 `Producer m e` 看作列表 `[e]` 的带效应版本，那么 `Transducer m1 m2 e1 e2` 就是一个列表变换器。一个简单的列表变换器是 `map`。下面是它的带效应版本：

```haskell
        mapG :: Monad m => (e1 -> e2) -> Transducer (GenT e2 m) m e1 e2
        mapG f gen = runGenT gen (yield . f)
```

`gen` 一产生 `e1`，就把它传给函数 `f`，`f` 的结果立即被产出。因此，`mapG` 是步调一致地转换的。它不保存任何变换状态。如果 `f` 的运行时间有界，那么 `mapG f` 的延迟（从得到输入到产生输出的时间）也有界。函数 `foldG`——正如它的签名所暗示的，它是（左）列表折叠的对应物——让我们能编写有状态的转换器。下面的转换器 `linesG` 把 `Char` 的生产者变换为行的生产者。它使用内部状态——预读缓冲区——来积累字符，直到见到换行符，这时把积累的字符串产出。这个转换器是 `Data.List.lines` 的对应物。

```haskell
        type TrState m = StateT String (GenT String m)
        linesG :: Monad m => Transducer (TrState m) m Char String
        linesG gen = foldG tr [] gen >>= at_end
         where
         tr s '\n' = yield (reverse s) >> return []
         tr s c    = return (c:s)
         at_end [] = return ()
         at_end s  = yield (reverse s)
```

现在我们可以重写前面“惰性求值的辉煌与苦难”一节中的 `any` 例子：

```haskell
        anyG f = orG . mapG f

        t2_gen :: IO Bool
        t2_gen = anyG (>10) . mapG read . linesG $ fileG test_file
```

这段代码与惰性求值的代码 `t2` 惊人地相似。复杂的生产者和消费者，是把先前写好的部件按字面意义组合起来构建的。代码复用显而易见。与惰性求值的代码 `t2` 不同，我们是从文件中读取的，而且一旦得到结果，必定会关闭文件。

我们的生成器有意做得很简单。它们是非对称的、一次性的、隐式的挂起。说它们非对称，是因为 `yield` 只把数据传入上下文，而不从上下文接受任何东西。说简单生成器是一次性的，是因为被 `yield` 挂起的计算只能恢复一次。与定界控制操作符不同，简单生成器并不把它们的上下文显式地捕获为一等对象。由于这些原因，简单生成器的表达能力有限。例如，两个简单生成器无法并肩运行；我们不能用简单生成器解决同边缘问题。但它们非常容易实现：简单生成器本质上就是可重启的异常。它们在 Haskell 中的实现是平凡的，直接由等式规约得出。

```haskell
        type GenT e m = ReaderT (e -> m ()) m

        yield :: Monad m => e -> Producer m e
        yield e = ask >>= \foreach -> lift $ foreach e

        runGenT :: Monad m => Producer m e -> Consumer m e -> m ()
        runGenT m f = runReaderT m f
```

简单生成器最早于 1975 年在程序设计语言 CLU 中引入（在那里称为迭代器）。在 CLU 中，`yield` 相当于一次普通的函数调用：“yield 实际上调用循环体，循环体结束后返回到迭代器。对迭代器施加这些限制，是为了得到高效的单栈实现，尽管要以牺牲一些表达能力为代价。”（Barbara Liskov: A History of CLU）CLU 的实现启发了我们的 Haskell 简单生成器库，它们同样是轻量的。CLU 实现的洞见在于，`yield` 把消费者当作普通函数来调用，而这个函数必定是它从环境中得到的。

我们已经展示了简单生成器如何在一门（嵌入的）严格语言中解耦数据的生产者和消费者，以及它们有多简单、多容易实现。它们是不是太简单了？出人意料的是，它们的表达能力竟足以解决臭名昭著的美化打印问题。

=== 版本

当前版本为 2012 年 12 月。

=== 参考文献

本文集所收的《生成器：遍历、迭代与非确定性的 API》 \
一般的生成器

#link("https://okmij.org/ftp/continuations/PPYield/GenT.hs")[`GenT.hs`]（4K） \
简单生成器的接口与实现

#link("https://okmij.org/ftp/continuations/PPYield/Y4.hs")[`Y4.hs`]（6K） \
APLAS 论文中贯穿始终的例子（制表符展开），以及生成器和转换器的一些简单示例

#link("https://okmij.org/ftp/continuations/PPYield/Y1.hs")[`Y1.hs`]（13K） \
更详细、更从容的简单生成器推导，以及一个用简单生成器实现的类似 repmin 的问题（树遍历）的例子

== OCaml 中的简单生成器

简单生成器的编程风格把数据的消费者和生产者拆开，促进模块化和组合性，它可以在许多语言中实现，无论是严格的还是惰性的。事实上，如前所述，简单生成器最早就是在一门严格语言 CLU 中引入的。这里我们展示 OCaml 中的实现。它简单到了平凡的地步。为了说服自己，我们详细地把它推导出来。不管多么平凡，简单生成器都足以解决棘手的线性美化打印问题。

贯穿本节的例子（与 PPYield 论文中的相同）是制表符展开：读取并打印一个文件，展开其中所有的制表符。我们#emph[不]假定文件由宽度有界的行组成。我们实现两种制表符展开算法——朴素的和更精细的——并留意能否方便地把一个换成另一个。

我们从 OCaml 中非严格（惰性）求值的类似物开始：序列，由标准库模块 `Seq` 提供。如果输入流是 `char Seq.t`，下面的函数朴素地展开其中的制表符：把每个制表符替换为 8 个空格：

```ocaml
        let rec tabX0 : char Seq.t -> char Seq.t = fun s ->
          let open Seq in
          match uncons s with
          | None -> empty
          | Some ('\t',rest) -> append (init 8 (Fun.const ' ')) (tabX0 rest)
          | Some (c,rest)    -> cons c @@ tabX0 rest
```

更精细的版本则添加空格直到下一个制表位（8 的倍数）。它需要局部状态来记录当前位置。

```ocaml
        let tabX1 : char Seq.t -> char Seq.t = fun s ->
          let open Seq in
          let rec loop pos s =
            match uncons s with
            | None -> empty
            | Some ('\t',rest) ->
                 let pos' = (pos + 8) - pos mod 8 in
                 append (init (pos' - pos) (Fun.const ' ')) (loop pos' rest)
            | Some (c,rest) -> cons c @@ loop (if c = '\n' then 0 else pos + 1) rest
          in loop 0 s
```

要把 `tabX0` 或 `tabX1` 应用于文件，我们得先把文件内容转换为序列。标准库没有提供这样的函数（我们很快就会看到，这是有充分理由的）。可以尝试这样实现它：

```ocaml
        let seq_of_file : string -> char Seq.t = fun fname ->
          let ch = open_in fname in
          Seq.unfold
              (fun ch -> Option.map (fun c -> (c,ch)) @@ In_channel.input_char ch) ch
```

然后问题就轻松解决了：

```ocaml
        let expand_file_lazy fname =
          seq_of_file fname |> tabX0 |> Seq.iter print_char
```

这个解法有很多讨人喜欢的地方：它显然是模块化的，由三个部件构成：一个#emph[只]关心数据源（文件），另一个只关心数据变换，第三个只关心消费。很容易把变换器 `tabX0` 换成 `tabX1`，或者对它进行抽象。处理是增量的：文件按需读取；读到的字符立即被变换并打印。因此，我们可以在有界的内存中处理任意大的文件（均摊为常数内存：我们仍需要创建和丢弃闭包）。

问题也有很多。函数 `seq_of_file` 打开了文件，却没有关闭它——因为它无法知道读到的字符什么时候会被处理，也无法知道我们什么时候用完了序列。因此，我们只能依靠终结机制来关闭文件，而这可能发生得很晚，从而泄漏有限的资源（文件句柄）。更严重的是错误处理：根本没有。如果发生 I/O 错误，就会抛出异常。然而，异常不是在 `seq_of_file` 中抛出的，而是在 `tabX0` 中抛出的，而 `tabX0` 并不关心、也不应当关心 I/O，因而无法处理 I/O 异常。

为了妥善地处理错误并及时关闭文件，我们必须使用“严格 IO”：

```ocaml
        let expand_file_strict fname =
          let rec loop ch =
            match In_channel.input_char ch with
            | None -> ()
            | Some '\t' -> print_string (String.make 8 ' '); loop ch
            | Some c    -> print_string (String.make 1 c); loop ch
          in
          In_channel.with_open_text fname loop
```

现在，输入文件一处理完就会被关闭，即使发生 I/O 错误也是如此。把最后一行包在 try 块中，就能方便地报告 I/O 错误。可惜，读取文件和展开制表符现在交织在一起了。我们再也不能方便地用更精细的制表符展开来扩展朴素的版本：我们得想办法初始化并传递它的状态。John Hughes 说严格求值把消费者和生产者纠缠在一起、妨碍模块化，他的意思在这里看得一清二楚。

情况也不全是坏的：我们仍然可以把对读到的字符的处理提取出来

```ocaml
        let expand_file_strict fname =
          let consume = function
            | '\t' -> print_string (String.make 8 ' ')
            | c    -> print_string (String.make 1 c)
          in
          let rec loop ch =
            match In_channel.input_char ch with
            | None -> ()
            | Some c -> consume c; loop ch
          in
          In_channel.with_open_text fname loop
```

然后把它抽象出去

```ocaml
        let expand_file_gen0 fname consume =
          let rec loop ch =
            match In_channel.input_char ch with
            | None -> ()
            | Some c -> consume c; loop ch
          in
          In_channel.with_open_text fname loop
```

得到一个类型为 `string -> (char -> unit) -> unit` 的函数。这个类型的后半部分很值得注意，让人产生许多联想。值得给它起个名字：

```ocaml
        type 'e gen = ('e -> unit) -> unit
```

这是这样一类函数的类型：它们接受 `'e` 数据的消费者，反复调用它，把数据喂给它。（看待这个类型还有别的方式。）记住这一点，我们把 `expand_file_gen0` 改写得更有启发性一些

```ocaml
        let file_gen fname : char gen = fun yield ->
          let rec loop ch =
            match In_channel.input_char ch with
            | None -> ()
            | Some c -> yield c; loop ch
          in
          In_channel.with_open_text fname loop
```

这就是我们所说的#emph[简单生成器]。与 `seq_of_file` 一样，它只关心获取数据，而把处理留给作为参数收到的消费者 `yield`。与 `seq_of_file` 不同，所有的读取都发生在 `file_gen` 的动态范围之内：也就是说，`file_gen` 知道处理何时结束；如果发生 I/O 异常，`file_gen` 有条件处理它。

抽象出去的消费者

```ocaml
        let tabY0 : char -> unit = function
          | '\t' -> print_string (String.make 8 ' ')
          | c    -> print_string (String.make 1 c)
```

就是数据要产出给的那个函数。它与 `tabX0` 颇为相像。然而，这里没有 `rest`：`tabY0` 只处理当前字符。与此相关，`tabY0` 不是递归的。

更精细的制表符展开需要局部状态：

```ocaml
        let tabY1 : char -> unit =
          let pos = ref 0 in
          function
            | '\t' -> let pos' = (!pos + 8) - !pos mod 8 in
                      print_string (String.make (pos' - !pos) ' ');
                      pos := pos'
            | c    -> print_string (String.make 1 c);
                      pos := if c = '\n' then 0 else !pos + 1
```

（可以用显式传递状态的风格重写它，但好处并不明显。状态是算法固有的，总得以这种或那种方式存在。在 `tabY1` 中，它被封装起来，从外部看不见。）

还可以进一步重构，把制表符展开与写出结果分开：

```ocaml
        let tabY1' : (string -> unit) -> (char -> unit) = fun yield ->
          let pos = ref 0 in
          function
            | '\t' -> let pos' = (!pos + 8) - !pos mod 8 in
                      yield (String.make (pos' - !pos) ' ');
                      pos := pos'
            | c    -> yield (String.make 1 c);
                      pos := if c = '\n' then 0 else !pos + 1
```

这样就得到一个转换器：消费者的变换器。整个制表符展开变成

```ocaml
        let expand_file_gen fname =
           file_gen fname @@ tabY1' @@ print_string
```

它与 `expand_file_lazy` 一样模块化——却有妥善的错误处理。它的效率也更高：不需要不断地创建、调用和丢弃 thunk（`Seq.t` 的“cons 单元”）。

进一步的推广可以把生成器的类型 `('e -> unit) -> unit` 扩展为 `('e -> 'w) -> 'w`，其中 `'w` 是一个幺半群。例如，`file_gen` 于是变成：

```ocaml
        type 'w monoid = {unit: 'w; app: 'w -> 'w -> 'w}

        let file_genm fname : 'w monoid -> (char->'w) -> 'w = fun m yield ->
          let rec loop ch =
            match In_channel.input_char ch with
            | None   -> m.unit
            | Some c -> m.app (yield c) (loop ch)
          in
          In_channel.with_open_text fname loop
```

这不由得让人想起幺半群推导式（monoid comprehension）。

结论：简单生成器就是这样一个函数，它接受一个消费者（通常称为 `yield`）作为参数，并反复调用它。就是这么简单。回头看，把 `yield` 作为一次普通的函数调用，正是 CLU 中实现生成器的方式。

感谢 Daniel Bünzli 有益的讨论和鼓励。

=== 版本

当前版本为 2023 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/PPYield/y1.ml")[`y1.ml`]（7K） \
简单生成器推导的完整代码，附有测试

#link("https://okmij.org/ftp/continuations/PPYield/ppyield.ml")[`ppyield.ml`]（26K） \
增量的、线性的美化打印器 \
简单生成器的一个广泛得多、也更贴近实际的应用

Leonidas Fegaras, David Maier: Towards an Effective Calculus for Object Query Languages. SIGMOD 1995. \
这篇论文引入并发展了幺半群推导式，它们理应广为人知得多。

== 增量的、线性的美化打印

简单生成器的表达能力虽然被有意限制，却足以胜任许多任务——比人们可能想到的更多。美化打印问题的一个新解法，就是简单生成器的一个不平凡的例证。这个新解法本身就是一项贡献——一项出人意料的贡献，因为人们认为简单生成器对这个任务来说太简单了。这个解法展示了我们如何能推理并准确预测程序的时间和空间性能。我们的美化打印器的 Haskell 版本展示了如何#emph[在 Haskell 中]直截了当地推理#emph[空间]。OCaml 版本甚至更简单。

美化打印问题由 Oppen 在 1980 年提出，即在固定的页面宽度之内“漂亮地”排版一个树结构的文档。Oppen 把问题抽象到了最低限度；此后关于这一课题的几乎所有其他工作都使用他的表述。在 Haskell 中，源文档由下面的数据类型表示：

```haskell
        data Doc = Text String | Line | Doc :+: Doc | Group Doc
```

源文档由文本和建议性的换行 `Line` 组成，在同一个 `Group` 之内，换行要一致地解释。一个组中的各个 `Line`（不包括嵌入的组中的）要么全部解释为空格，要么全部解释为换行。如果整个组能放进当前行的剩余部分，`Line` 就应当排版为空格。例如，样例文档

```haskell
        Group (Text "A" :+: Line :+:
                 Group (Text "B" :+: Line :+: Text "C"))
```

在页面宽度 `w` 为 5 或更大时应当排成一行，在页面宽度为 3 或 4 时排成两行，否则排成三行：

```
        A B C              A                 A
                           B C               B
                                             C
```

所期望的最优算法应当：

- 运行时间与文档大小 `n` 呈线性关系；
- 运行时间与行宽 `w` 无关；
- 延迟有界：从排版器看到一段数据（比如 `A`）的那一刻，到它被放进输出文档的那一刻，所经历的时间；延迟以页面宽度 `w` 为界。
- 当输入文档取自文件时，在常数内存中运行。

一个实际的库会提供更多的文档原语，例如设置页边距和缩进的原语——这些很容易添加。不过在这篇论文中，我们专注于问题的核心。

Oppen 用协程给出了第一个最优算法。Oppen 的工作激发了大量的尝试：有的试图以等式推理的方式#emph[推导出]最优算法（迄今未能成功），有的试图寻找更简单的算法。这个问题确实很复杂：朴素的实现运行时间是文档大小的指数级，延迟无界——回溯法也是如此。记忆化，或者预先计算所有组的宽度，可以把运行时间降到 `n` 的线性，但也需要与 `n` 呈线性的额外空间；延迟仍然无界。要满足所有的要求，事实证明很有挑战性。一个特别的挑战，是找到一种模块化的方式来加入第二项优化，即剪枝（只把组的宽度计算到 `w` 为止）。

我们的新解法的特点在于模块化，以及对延迟、时间、尤其是空间的分析既容易又精确。它不以任何形式使用惰性求值。我们通过结合两项关键优化来构建一个高效的美化打印器：(i) 通过记忆化或预先计算避免重复计算组的宽度；(ii) 剪枝，即计算组的宽度时只计算到足以判定该组能否放进当前行为止。这些优化以这种或那种形式出现在所有最优的美化打印实现中。我们的开发的特点在于系统地、模块化地、可组合地应用这些优化。我们把美化打印器构建为一串分别开发、测试和#emph[分析]的流转换器。我们强调分析的容易性及其可组合性。我们可以替换部件，例如，把遍历内存中文档的部件换成从文件中读取文档的生成器。新的结构帮助我们发现了以前的实现所忽略的边界情形。

=== 版本

当前版本为 2012 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/PPYield/talk.pdf")[`talk.pdf`]（184K） \
APLAS 2012 的报告概述了基于简单生成器的解法，并展示了基准测试结果。预测的时间和#emph[空间]复杂度与观测到的相当吻合。原来，只要 Haskell 程序是以某种特定风格（例如用生成器）写成的，准确预测其空间使用是可能的，而且很容易。

#link("https://okmij.org/ftp/continuations/PPYield/yield-pp.pdf")[`yield-pp.pdf`]（242K） \
论文的完整版（第 4、5 节和附录 A）详细解释了这个解法，演示了对时间、空间和延迟的推理。

#link("https://okmij.org/ftp/continuations/PPYield/PPYield.hs")[`PPYield.hs`]（31K） \
这个解法的完整 Haskell 代码，以及基准测试

#link("https://okmij.org/ftp/continuations/PPYield/ppyield.ml")[`ppyield.ml`]（26K） \
这个解法的完整 OCaml 代码，以及基准测试

== 随机数据流：惰性求值的一个陷阱

Haskell-Cafe 上贴出的一个真实例子，既突显了惰性求值的魅力——白白得到需求驱动的编程——也突显了最终的失望。Haskell 的惰性列表看上去是一系列数据的生产者与消费者之间的理想接口。生产者不必操心生成“适量”的数据；它们只管不停地生产，把结果放进一个“无穷”列表。消费者会取走它所需要的那么多元素，此后实际上就让生产者停了下来。由于数据是按需生产的，它们一被创建就被消费，不必缓冲。可惜，即使对程序做很小的修改，也会打乱这种同步；消费者突然要等到生产者结束——而生产者永远不会结束，它忙于生成无穷列表，最终让程序崩溃。Dale Jordan 在 Haskell-Cafe 上贴出的例子正是这样。

我们用这个例子来展示显式的流和简单生成器。它们同样把消费者和生产者分开。它们不是惰性的，因而是稳健的。与 Haskell 的惰性列表不同，它们能可靠地组合，并且在有任意效应时也能工作。编写这个例子带来了一个意外：简单生成器以另一种方式构成一个单子。

Dale Jordan 希望用 Haskell 列表作为同步机制：他的生产者反复生成（随机）数的块（有限列表），而最终的消费者取走它所需要的那么多。这个例子依靠 `State` 来保存随机数生成器的当前状态。State 单子是用纯 Haskell 实现的；从理论上说，把单子的 bind 内联之后，应当得到纯 Haskell 代码。惰性求值应当不会遇到任何障碍。然而我们看到，即使是良性的效应也会严重干扰惰性求值。

Dale Jordan 的帖子用了下面这个块生产者的样例，它生成一个长度为 `n` 的列表，其中的随机数在 `[m,m+9]` 内均匀分布：

```haskell
        type Rand r = State r

        something :: RandomGen g => Int -> Int -> Rand g [Int]
        something n m = sequence . replicate n . state $ randomR (m,m+9)
```

组合子 `iterateR` 反复运行块生产者，把这些块拼接成一个无穷列表：

```haskell
        iterateR :: RandomGen g => Rand g [Int] -> Rand g [Int]
        iterateR m = do
          chunk <- m
          (chunk ++) <$> iterateR m
```

最终的消费者会取走它所需要的那么多元素。这确实行得通：消费者驱动生产者，实际上并没有构造出无穷列表。下面的注释行给出了结果。

```haskell
        run1 = evalState (take 10 <$> (iterateR (something 2 0))) $ mkStdGen 42
        -- [1,1,7,4,6,1,8,1,8,5]
```

可惜，如果开始组合 `iterateR` 计算，就会遇到问题。下面两个表达式都不会终止。它们陷入循环，试图构建一个无穷列表，很快就让程序崩溃了。

```haskell
        run2 = evalState
                  (take 10 <$> (iterateR (something 2 0) >>
                                iterateR (something 3 10)))
                  $ mkStdGen 42

        run3 = evalState
                  (take 10 <$> (iterateR (something 2 0) >>=
                                iterateR . (something 3 . head)))
                  $ mkStdGen 42
```

Dale Jordan 的帖子题为“Why doesn't laziness save the day here?”（为什么惰性在这里救不了场？）

这个问题很容易回答。回想一下，`iterateR` 是一个 `State` 计算：它接收随机数生成器的当前状态，产生一个列表和最终状态。在表达式 `run2` 和 `run3` 中，第二个 `iterateR` 在能够运行之前，必须从第一个 `iterateR` 那里接收随机数生成器的状态。然而，`iterateR` 本来就是要永远运行下去的；它从不产生最终状态。当我们像 `iterateR ... >>= k` 这样组合 `iterateR` 计算时，应当记住 `iterateR ...` 与 `k` 之间有两个纠缠在一起的数据依赖。一个是对 `iterateR` 的列表结果的依赖，列表结果可以惰性地计算、惰性地消费。如果 `k` 也生成随机数，就有第二个依赖，即对生成器状态的依赖。`k` 中的生成器在产出任何东西之前，需要前一个生成器#emph[完全]计算出来的状态。因此，`k` 产生的数据既依赖于 `iterateR ...` 的列表，也依赖于它的状态。正是第二个依赖导致了发散，破坏了预期的惰性列表同步。第二个依赖隐藏在 `State` 单子和随机数生成器的实现之中，因而很难看出来。惰性求值的总体问题在于，驱动计算的数据依赖可能为数众多，可能隐藏在抽象层中，并且在类型中看不出来。

第一个解法是使用一个真正的流，它明确表示产生每个元素都需要一个效应。

```haskell
        data List m a = Nil | Cons a (ListM m a)
        type ListM m a = m (List m a)
```

单子流 `ListM` 不是 Haskell 列表。我们必须自己编写处理 `ListM` 的函数，比如 `headL`、`replicateL`、`appendL` 等。（Hackage 上大概有相应的包。）原例中的块生产者和 `iterateR` 组合子保持同样的形式（只是把 `replicate`、`take` 和其他列表处理函数换成了它们的流版本）：

```haskell
        somethingL :: RandomGen g => Int -> Int -> ListM (Rand g) Int
        somethingL n m = sequenceL . replicateL n . state $ randomR (m,m+9)

        iterateRL :: RandomGen g => ListM (Rand g) Int -> ListM (Rand g) Int
        iterateRL m = appendL m (iterateRL m)
```

原例中的三个 `run` 函数现在都如预期那样工作了；下面是第三个：

```haskell
        run3L = evalState
                  (takeLL 10 (iterateRL (somethingL 2 0) >>=
                              iterateRL . (somethingL 3 . headL)))
                  $ mkStdGen 42
        -- [2,8,5,7,2,9,2,9,6,6]
```

也可以使用一个更花哨的流数据类型：

```haskell
        data RList m a = RList [a]              -- 已知的有限前缀
                               [m [a]]          -- 由生产动作构成的流
```

Dale Jordan 恰如其分地把这个解法描述为“把我的 iterateR 的递归定义中隐含的 continuation 具体化为一个数据结构”。

本页其他地方描述的简单生成器提供了另一个解法。回想一下相关的定义（它们几乎就是简单生成器的全部实现）：

```haskell
        type GenT e m = ReaderT (e -> m ()) m
        type Producer m e = GenT e m ()
        type Consumer m e = e -> m ()

        yield :: Monad m => e -> Producer m e
        yield e = ask >>= \f -> lift $ f e
```

显然，`GenT e m` 是一个单子，`GenT e` 是一个单子变换器。可能令人惊讶的是，`Producer m e` 也是一个单子，它的 `return` 操作是 `yield`，它的 `(>>=)` 我们写作 `bindG`。用生成器重写 Dale Jordan 的代码，几乎不改变代码的形式；不过 `iterateR` 变得格外简单：

```haskell
        somethingG :: (RandomGen g, MonadState g m) =>
                      Int -> Int -> Producer m Int
        somethingG n m = sequence_ . replicate n .
                         (>>= yield) . lift . state $ randomR (m,m+9)

        iterateRG :: Monad m => Producer m Int -> Producer m Int
        iterateRG m = m >> iterateRG m
```

原代码中的三个 run 函数都能结束，并得到预期的结果。下面是第三个：

```haskell
        run3G = evalState
                  (takeG 10 (iterateRG (somethingG 2 0) `bindG`
                              (iterateRG . (somethingG 3))))
                  $ mkStdGen 42
        -- [2,8,5,7,2,9,2,9,6,6]
```

细心的读者可能注意到，`run3G` 中奇怪地没有 `head`（对照 `run3` 和 `run3L`）。这个谜就留给读者作为练习。

结论：惰性求值确实是由对数据的需求驱动的，这是它的长处——也是它的败笔：数据依赖可能为数众多、纠缠不清、隐藏在单子和接口之类的抽象背后，并且完全不在类型中表达出来。意外层出不穷。惰性求值一只手促进模块化，另一只手又破坏它。流和生成器把生产者和消费者分开，促进模块化。然而，有了它们，求值次序是显式的、可预测的。我们已经看到，基于流或生成器的代码可以与使用惰性列表的代码一样优雅——有时甚至更优雅。额外的好处是：它能工作。

=== 版本

当前版本为 2014 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/PPYield/Randoms.hs")[`Randoms.hs`]（8K） \
这个例子的完整代码，含基于流和基于生成器的解法

Dale Jordan: Why doesn't laziness save the day here? \
2010 年 1 月 4 日（星期一）20:31:20 EST 发布在 Haskell-Cafe 上的帖子
