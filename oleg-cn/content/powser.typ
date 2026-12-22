#import "../common.typ": *

= 严格乐器上的流之乐 <oleg-powser>

#note[原文：#link("https://okmij.org/ftp/ML/powser.html")[The Music of Streams on a strict instrument]，作者最后更新于 2020 年 2 月 11 日。]

- 动机
- 幂级数：Haskell 对 OCaml
- 无穷流的 DSL
- 结论

== 动机

#quote(block: true)[
最高明的抄谱人，是这样一种人：他抄的乐谱，演奏者奏起来最为轻松，却猜不出其中缘故。——J. J. 卢梭，《音乐辞典》
]

借音乐来说事，不只是修辞上的点缀，也不是含蓄的影射。这正是要点所在：用严格语言来演奏分析学中的经典主题——无穷幂级数——有多#emph[惬意]？

作为对付无穷结构的乐器，惰性求值——只在需要时、只在需要的范围内对表达式求值，并把结果记忆下来——有着不可否认的魅力。且看 haskell.org 上为炫耀 Haskell 而挑选的例子：

```haskell
primes = filterPrime [2..]
  where filterPrime (p:xs) = p : filterPrime [x | x <- xs, x `mod` p /= 0]
```

惰性求值并非 Haskell 的专利：几乎每种严格语言都支持它，只是不作为默认。例如，在 OCaml 中直截了当地实现 `primes`，是这样的：

```ocaml
type 'a ll = 'a lv Lazy.t and  'a lv = Cons of 'a * 'a ll | Nil

let rec filter p : 'a ll -> 'a ll = function
  | lazy Nil -> lazy Nil
  | lazy (Cons (x,t)) ->
      let t = lazy (Lazy.force @@ filter p t) in 
      if p x then lazy (Cons (x,t)) else t

let rec iota x : int ll = lazy (Cons (x,iota (x + 1)))

let primes = 
  let rec filter_prime = function
    | lazy (Cons (p,xs)) -> 
        lazy (Cons (p,filter_prime @@ filter (fun x -> x mod p <> 0) xs))
  in filter_prime @@ iota 2
```

相比之下，Haskell 看起来要吸引人得多。煞风景的不只是满眼的 `lazy` 和 `force`，更在于 `lazy (Lazy.force @@ filter p t)` 这一行。把它换成简单的 `filter p t`，也一样能通过类型检查。可是猜猜看，那样的代码会怎么运行。所以，程序员不仅得用 `lazy` 和 `force`，还得#emph[知道]该在哪里用。

人们不禁要问：正确放置 `lazy` 标注的负担，究竟是严格语言与生俱来的缺陷，还是可以做得更好？要检验这个问题，还有什么例子比惰性求值最优雅、或许也最精妙的用法——幂级数流——更合适呢？Kim-Ee Yeoh 提出的挑战正是这样：不用 thunk、不用惰性标注，写出 Doug McIlroy 那些“认真对待幂级数”（power serious）的一行程序。Doug McIlroy 的论文《The Music of Streams》正是以 J. J. 卢梭的这句话开篇的。不可思议的是，这句话说的恰恰就是我们的挑战：演奏幂级数流，却让演奏者猜不出它们是怎么实现的——甚至意识不到自己用的是严格语言还是惰性语言。

=== 参考文献

M.D. McIlroy: Power serious: power series in ten one-liners. July 2007 \
#link("http://www.cs.dartmouth.edu/~doug/powser.html")

M.D. McIlroy: The music of streams \
Information Processing Letters 77 (2001) 189-195 \
#link("http://www.cs.dartmouth.edu/~doug/music.ps.gz")

#link("https://okmij.org/ftp/ML/powser.ml")[`powser.ml`]（14K） \
本文完整的 OCaml 代码，还有更多例子和测试

Haskell-Cafe 上的讨论，2015 年 12 月 25 日及 2016 年 1 月

== 幂级数：Haskell 对 OCaml

所以，我们的题目是#emph[无穷]幂级数 `a0 + a1*x + a2*x^2 + ... + an*x^n + ...`，用 Horner 法则写就是 `a0 + x*(a1 + x*(a2 + ...))`。它表示成由系数组成的永不终止的流 `[a0, a1, ... an, ...]`。级数总是无穷的，尽管它可能有一个全为零的尾部。McIlroy 后来介绍了一种扩展，把多项式表示成有限的，这超出了本文的范围。

下面把 McIlroy 那些操纵幂级数流的著名的一行程序，用 Haskell 和 OCaml 两种写法对照列出。Haskell 代码原样取自 McIlroy 的网页，那里还解释了背后的数学。按照他的约定，表示级数的变量带后缀 `s`，表示尾部时带后缀 `t`。OCaml 代码用的是后面要介绍的库，库函数都用模块名 `I` 限定。推断出的签名写在注释里。比较代码时要记住，Haskell 和 OCaml 有许多方面不同，不只是求值策略。OCaml 总的说来要啰嗦一点，有些地方也不那么雅观：它的语法得与最初的（笨重的）Caml 兼容，而 Caml 的语法又是从 70 年代末的 ML 继承来的，受限于当年的语法分析技术。递归定义必须显式标明。OCaml 也没有重载：所以我们看到的不只是 `+`，还有 `+.`（浮点加法）和 `+%`（无穷级数的加法）。

*把标量强制转换为级数*

Haskell：

```haskell
series f = f : repeat 0
```

OCaml：

```ocaml
let series f = I.cons f I.repeat 0.
(* val series : float -> float I.t *)
```

*提升整数常量*

Haskell：

```haskell
fromInteger c = series(fromInteger c)
```

OCaml：

```ocaml
let int x = series @@ float_of_int x
(* val int : int -> float I.t *)
```

*取负*

Haskell：

```haskell
negate (f:ft) = -f : -ft
```

OCaml：

```ocaml
let rec negate fs = I.decon fs @@ fun f ft -> I.cons (-. f) negate ft
```

*……更快的写法*

Haskell：

```haskell
negate = map negate
```

OCaml：

```ocaml
let negate = I.map (fun x -> -. x)
```

*加法*

Haskell：

```haskell
(f:ft) + (g:gt) = f+g : ft+gt
```

OCaml：

```ocaml
let rec (+%) fs gs = I.decon2 fs gs @@ fun f ft g gt -> I.cons (f +. g) (fun (ft,gt) -> ft +% gt) (ft,gt)
```

*……更快的写法*

Haskell：

```haskell
(+) = zipWith (+)
```

OCaml：

```ocaml
let (+%) = I.zip_with (+.)
```

*乘法*

Haskell：

```haskell
(f:ft) * gs@(g:gt) = f*g : ft*gs + series(f)*gt
```

OCaml：

```ocaml
let rec ( *% ) fs gs = I.decon2 fs gs @@ fun f ft g gt -> I.cons (f *. g) (fun gt -> ft *% gs +% series f *% gt) gt
```

*除法*

Haskell：

```haskell
-- 打结技巧
(f:ft) / (g:gt) = qs where qs = f/g : series(1/g)*(ft-qs*gt)
```

OCaml：

```ocaml
let ( /% ) fs gs = I.decon2 fs gs @@ fun f ft g gt -> I.fix @@
          I.cons (f /. g) (fun qs -> series (1. /. g) *% (ft -% qs *% gt))
```

*复合*

Haskell：

```haskell
(f:ft) # gs@(0:gt) = f : gt*(ft#gs)
```

OCaml：

```ocaml
(* # 在 OCaml 中是保留字，所以用 %% *)
let rec ( %% ) fs gs = I.decon2 fs gs @@ fun f ft 0. -> I.cons f (fun gt -> gt *% (ft %% gs))
```

*反演（复合逆）*

Haskell：

```haskell
-- 打结技巧
revert (0:ft) = rs where rs = 0 : 1/(ft#rs)
```

OCaml：

```ocaml
let revert fs = I.decon fs @@ fun 0. ft -> I.fix @@ I.cons 0. @@ fun rs -> int 1 /% (ft %% rs)
(* val revert : float I.t -> float I.t *)
```

*积分*

Haskell：

```haskell
-- 从 0 到 x 的积分
int fs = 0 : zipWith (/) fs [1..]
```

OCaml：

```ocaml
let integ = I.cons 0. (fun fs -> I.zip_with (/.) fs (iota 1.))
(* val integ : float I.t -> float I.t *)
```

*微分*

Haskell：

```haskell
-- 类型 (Num a,Enum a)=>[a]->[a]
diff (_:ft) = zipWith (*) ft [1..]
```

OCaml：

```ocaml
let diff fs = I.decon fs @@ fun _ ft -> I.zip_with ( *. ) ft (iota 1.)
(* val diff : float I.t -> float I.t *)
```

*正切*

Haskell：

```haskell
tans = revert(int(1/(1:0:1)))
```

OCaml：

```ocaml
let tans = revert @@ integ (int 1 /% from_list [1.;0.;1.])
(* val tans : float I.t *)
```

*正弦与余弦*

Haskell：

```haskell
-- （隐式的）相互递归
sins = int coss
coss = 1 - int sins
```

OCaml：

```ocaml
let (sins,coss) = I.fix2 (fun (s,c) -> (integ c, int 1 -% integ s))
```

*最后的测试*

Haskell：

```haskell
test4 = tans - sins/coss
```

OCaml：

```ocaml
let test4 = tans -% sins /% coss
```

`tan x` 的级数是借助它的反函数 `arctan x = INT dx/(1+x^2)` 的级数来表示的。最后的测试（《The Music of Streams》论文中的例 4）用到了所有的设施，要求很高。在 OCaml 的字节码解释器里，它跑得似乎比在 GHCi 里还快一点。正如所许诺的，这里没有 thunk，也没有惰性标注。

== 无穷流的 DSL

OCaml 的幂级数一行程序依赖于一个无穷流库，其接口如下：

```ocaml
module type INFSER = sig
  type 'a t
  val decon  : 'a t -> ('a -> 'a t -> 'w t) -> 'w t  (* 析构子 *)
  (* 另一个析构子，严格说来并不必要，但用着方便 *)
  val decon2 : 'a t -> 'b t -> ('a -> 'a t -> 'b -> 'b t -> 'w t) -> 'w t

  val cons   : 'a -> ('b -> 'a t) -> 'b -> 'a t      (* 构造子 *)

  val repeat   : 'a -> 'a t                          (* 元素全都相同 *)
  val map      : ('a -> 'b) -> ('a t -> 'b t)
  val zip_with : ('a -> 'b -> 'c) -> ('a t -> 'b t -> 'c t) 

  val take : int -> 'a t -> 'a list

  val fix  : ('a t -> 'a t) -> 'a t
  val fix2 : ('a t * 'b t -> 'a t * 'b t) -> 'a t * 'b t
end
```

这个接口用起来简单直接，设计起来却不简单。一个例子是 `cons`，它的类型出人意料。另一个出人意料之处是析构子 `decon`，它的结果必须是幂级数。析构并消费一个无穷级数的函数，自己也必须产生一个无穷级数。有了 INFSER，前面的 `filter` 可以重新实现为：

```ocaml
let rec filter : ('a -> bool) -> 'a I.t -> 'b I.t = fun p l ->
  I.decon l (fun x t -> 
    let t = filter p t in 
    if p x then I.cons x (fun x -> x) t else t)
```

现在，递归调用写成 `filter p t` 就行，不会有不良后果。

再说一遍，有了 INFSER，写幂级数就不必满眼都是 `lazy`、`force`、thunk 以及其他种种得由用户正确放置的挂起（suspension）。看起来程序员几乎不必知道默认的求值策略是什么。然而，递归还是泄露了严格性。递归定义固然可以像 Haskell 那样写（例如加法和乘法的代码）；用来打结的显式不动点在哪种求值策略下都可能出现（参见 Haskell 中的 `mfix`），而且鉴于打结的微妙，或许还应当提倡。可是，递归的级数定义#emph[看起来]只有在惰性语言中才可能。正如 Doug McIlroy 在讨论中指出的，指数级数在 Haskell 中可以简单地定义为

```haskell
exps = 1 + integral exps
```

OCaml 中类似的定义 `let rec exps = int 1 +% integ exps` 却不被接受：“This kind of expression is not allowed as right-hand side of let rec”。只好用显式的不动点：

```ocaml
let exps = I.fix @@ fun exps -> int 1 +% integ exps
```

人们又不禁要问：这个问题有多深？在某种假想的严格语言中——甚至在 OCaml 中——能不能有所作为？回想一下，递归定义 `let rec f = e` 可以看作 `let f = fix (fun f -> e)` 的语法糖。这样的“宏展开”在任何语言中都成立，不论是严格的还是惰性的。要是我们能偷偷塞进自己的 `fix` 就好了——根据表达式推断出的类型，或者用别的什么办法……OCaml 的属性（attribute）确实给了我们“别的办法”。借助适当的 PPX 扩展，就可以写出想要的

```ocaml
let[@stream I] rec exps = int 1 +% integ exps
```

并让它展开成前面那段 `I.fix` 代码。同样，不论求值策略如何，这样的展开都成立。所以，优雅的递归幂级数定义原则上可以用严格语言来写，甚至可以用加了一些扩展的 OCaml 来写。

说到优雅，我忍不住要引用 Doug McIlroy 网页上的一段话：

#quote(block: true)[
“加上处理多项式的扩展，就成了一个实用的程序包，大小翻了一番，不那么漂亮了，却快得多，能做 pascal 这样的绝活。要看到速度的大幅提升，试一个更大的测试，比如 take 20 tans。”
]

的确，“不那么漂亮了，却快得多”。

== 结论

归根结底，选得好的组合子远比严格求值与惰性求值的差别重要。一门语言只要表达力足以支持小语言（嵌入式 DSL），就能让我们处理无穷级数而不费多少周折，也不至于满眼杂乱。严格求值并不是障碍：只要能定义 DSL，就能让它遵循我们想要的任何求值策略。Tom Ellis 总结得好：“在严格语言中使用惰性，可以和在纯语言中使用 IO 一样优雅。”

感谢 Tom Ellis 富有成效的讨论，感谢 Kim-Ee Yeoh 提出了这样一个有趣而又明确的问题。
