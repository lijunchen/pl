#import "../common.typ": *

= 自我引用的不动点：Scheme 与 MetaOCaml 中的 quine <oleg-quines>

#note[原文：#link("https://okmij.org/ftp/meta-programming/Quines.html")[Self-quoting fixpoints: Quines, in Scheme and MetaOCaml]，作者最后更新于 2020 年 12 月 5 日。]

- quine 是解释器的不动点
- Scheme 中的 quine
- MetaOCaml 中的 quine
- 最简单的 quine
- 后记

== quine 是解释器的不动点

quine 就是“自我复制的程序”，即输出自身副本的程序。

设 `IN` 是一个解释器，或者说求值器：一个函数，把项 `t` 的编码 `E[t]` 映射到 `t` 的值。那么，quine `q` 就是这样一个项，它的值就是它的编码：

```
IN E[q] = E[q]
```

由此可知，（引用起来的）quine 是解释器的一个不动点。它不是最小不动点：由于解释器是严格的，它的最小不动点是底（bottom）。下面就在 Scheme 和 MetaOCaml 中更细致地看看 quine 与不动点的联系。

== Scheme 中的 quine

多数 Scheme 系统都把解释器作为原语提供：`eval`。（在有些 Scheme 系统上，`eval` 接受两个参数：要求值的（引用起来的）表达式和环境。就我们的目的而言，第二个参数取 `r5rs-environment` 即可。）`eval` 最短的不动点是 1（数字一）。的确，`(eval 1)` 就是 `1`。别的数也一样，字符、字符串和布尔值也一样。这些叫做“自求值数据”——仔细想想，这正是“eval 的不动点”的同义词。

能不能找到一个真正“做点什么”的 eval 不动点呢？答案来自不动点组合子的核心（所谓“omega 项”）的表达式：

```scheme
((lambda (f) (f f)) (lambda (f) (f f)))
```

这个项归约一步，得到的还是同一个项。可是，quine 要的是这样一个项：它归约的结果是它自己的#emph[引用]形式（前面记作 `E[q]`）。只要把引号和准引号放在恰当的位置，这不难做到：

```scheme
(define ff ((lambda (f) `(,f ',f)) '(lambda (f) `(,f ',f))))
```

的确，

```scheme
> ff
((lambda (f) `(,f ',f)) '(lambda (f) `(,f ',f)))
> (eval ff)
((lambda (f) `(,f ',f)) '(lambda (f) `(,f ',f)))
> (equal? ff (eval ff))
#t
```

对 `ff` 反复求值，就好比单步跟踪 omega 项的求值。

`ff` 也可以只用准引用重写。这并不完全是小事一桩，因为这下得留心引用和准引用的层级了。不过，这样的表达式在其他分阶段语言中更有用：那些语言只有准引用，而且坚持反引用必须与准引用正确配对。

```scheme
(define ff1
   ((lambda (g) `(,g (,`quasiquote ,g))) 
      `(lambda (g) `(,g (,`quasiquote ,g)))))


> ff1
  ((lambda (g) `(,g (,`quasiquote ,g)))
    `(lambda (g) `(,g (,`quasiquote ,g))))
> (eval ff1)
  ((lambda (g) `(,g (,`quasiquote ,g)))
   `(lambda (g) `(,g (,`quasiquote ,g))))
> (equal? ff1 (eval ff1))
  #t
```

这些 quine，尤其是 `ff`，看起来虽然简单，准引用的幕后却大有文章。为了看清这一点，我们来看 MetaOCaml 中的 quine。

=== 版本

当前版本为 2007 年 10 月。

== MetaOCaml 中的 quine

MetaOCaml 是 OCaml 的超集，提供了代码片段（不妨说是引用起来的表达式）的类型 `'a code`，以及构造代码片段的两个原语：有类型的、卫生的准引用（写作 `.<e>.`，`e` 是某个表达式）和反引用（写作 `.~e`，`e` 必须是代码类型的表达式）。另外还有一个解释器，即函数 `Runcode.run : 'a code -> 'a`。

单看 `Runcode.run` 的类型就知道，它的不动点应该具有递归类型：

```ocaml
type rc = rc code
```

这在 OCaml 里很容易定义。于是，最简单的非平凡 quine 自然浮现在脑海里：

```ocaml
let rec q1 : rc = .<q1>.
```

可惜，这样不太行得通：这类递归绑定是不允许的（理由很充分，我们很快就会看到）。有一个变通的办法：

```ocaml
let rec q2 : unit -> rc = fun () -> .<q2 ()>.
```

试一试（MetaOCaml 顶层的回应缩进排印）：

```ocaml
let tq2 = q2 ();;
  val tq2 : rc = .<(* CSP q2 *) ()>. 
let tq2r = Runcode.run tq2;;
  val tq2r : rc = .<(* CSP q2 *) ()>. 
let tq2rr = Runcode.run tq2r;;
  val tq2rr : rc = .<(* CSP q2 *) ()>. 
```

看起来，对 `tq2` 求值确实重现了同一个项。

可是，那个 `CSP` 是什么？它是“跨阶段持久值”，又是 MetaOCaml 提供的一项设施。如果 `x` 是在引用（即括号 `.<...>.`）之外绑定的标识符，它可以原样出现在括号之内。这时，绑定给它的值就被“提升”到括号里。对于整数、浮点数、字符串等有可打印表示的值，插入括号的就是这种表示：

```ocaml
let x = "abc" in .<String.length x>.;;
  - : int code = .<Stdlib.String.length "abc">. 
```

对于其他的值——比如不能打印的函数值——插入括号的是指向该值的堆指针。打印这样的代码时，指针示意性地显示为 `(* CSP *)`。在前面的例子里，如果试着比较 `tq2r` 和 `tq2rr`：

```ocaml
tq2r = tq2rr;;
  Exception: Invalid_argument "compare: functional value".
```

就会从比较函数得到异常：函数值不能比较。`tq2r` 和 `tq2rr` 代码里的那些函数值，就是 `q2` 产生的闭包。

解释含有这种指向解释器堆的指针的代码，不成问题：解释器顺着指针取出所需的值就是了。可是，带指针 CSP 的代码本质上不是闭的：它隐含地依赖于解释器的堆。所以，这样的代码不能如实地存进文件，也不能序列化后传到另一台主机上。依赖 CSP 的 quine `tq2` 是在作弊。`q1` 要是被 OCaml 接受了，作弊得就更厉害了：它会创建出含有指向自身的指针的代码——这让人想起 Olin Shivers 推广过的一个老把戏：不用递归来写递归的代码，靠宏构造出循环的、不妨说是无穷的代码。

我们不再作弊，转向像前面的 `ff` 和 `ff1` 那样正当的 quine，在 MetaOCaml 中重写它们。首先，要给 #raw("`(,f ',f)") 这类形似自应用的项定型，需要递归类型：

```ocaml
type af = (af -> rc) code
```

于是，把 `ff` 直接转写成 MetaOCaml，就是：

```ocaml
let qf1 =
   (fun (f:af) -> .<.~f .<.~f>.>.) 
  .<fun f -> .<.~f .<.~f>.>.>.;;
  val qf1 : rc code = .<
    (fun f_1 -> .< .~f_1 .< .~f_1  >.  >.) .< .~((* CSP f *))  >.>. 
```

可我们又看到了 CSP！注意到 `.<.~f>.` 中相邻的括号和转义互相抵消，我们得到

```ocaml
let qf2 = (fun (f:af) -> .<.~f f>.) .<fun f -> .<.~f f>.>.;;
  val qf2 : rc code = .<(fun f_2 -> .< .~f_2 f_2  >.) (* CSP f *)>. 
```

在括号外绑定的标识符 `f` 原样出现在括号之内。那么，冒出 CSP 来也就不足为奇了。

quine 牵涉到提升，或者说跨阶段持久性，这一点在 Scheme 中并不明显。是 MetaOCaml 让它直截了当地摆到了我们面前。再看其他语言中的 quine，我们这才注意到，它们全都依赖于这样一种能力：把一个引用起来的值（用前面的记法是 `E[t]`）原样——连同引号之类——插入另一个引用起来的值之中。换句话说，它们全都依赖于加一层引用的能力，把 `E[t]` 提升为 `E[E[t]]`——让一个（引用起来的）值从一个阶段持续存在到下一个阶段。

不过，`qf1` 和 `qf2` 中出现的 CSP 与 `q2` 中的不同。后者是指向函数值的指针，函数值不能序列化，也不能打印。仔细看 `qf1`，其中的 CSP 是指向闭代码值 `.<fun f -> .<.~f f>.>.` 的指针，这个值是可以打印出来、从而插入括号里的。Scheme 的 quine 正是这么做的。当前版本的 MetaOCaml 不提升代码值，而是创建一个指针 CSP。不过，并没有什么规定非得用指针 CSP 不可。

为了说明指针 CSP 是可以避免的，我们手工提升代码值：把它序列化，再把得到的字符串插进去。

```ocaml
let qf3 = 
 (fun (f:af) -> .<.~f (Marshal.from_string .~(let x = Marshal.to_string f [] in .<x>.) 0)>.) 
 .<(fun f -> .<.~f (Marshal.from_string .~(let x = Marshal.to_string f [] in .<x>.) 0)>.)>.;;

  val qf3 : rc code = .<
   (fun f_3 -> .<.~f_3
         (Stdlib.Marshal.from_string
            .~(let x_4 = Stdlib.Marshal.to_string f_3 [] in .< x_4  >.) 0) 
       >.)
    (Stdlib.Marshal.from_string
       "\132\149\166\190\000...\000\200@@@"
       0)>.

let qf3r = Runcode.run qf3;;
   val qf3r : rc = .<
    (fun f_3 -> .<.~f_3
         (Stdlib.Marshal.from_string
            .~(let x_4 = Stdlib.Marshal.to_string f_3 [] in .< x_4  >.) 0) 
       >.)
    (Stdlib.Marshal.from_string
       "\132\149\166\190\000..\000\200@@@"
       0)>.

let open Format in
 let s1 = print_code str_formatter qf3; flush_str_formatter () in
 let s2 = print_code str_formatter qf3r; flush_str_formatter () in
 s1 = s2;;
    - : bool = true
```

这个 quine 含有一个相当长的二进制字符串，上面的列表里做了缩略。我们确认了 `qf3` 与 `Runcode.run qf3` 的结果打印出来完全相同。所以 `qf3` 是一个 quine。

=== 版本

当前版本为 2020 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/ML/MetaOCaml.html")[MetaOCaml -- an OCaml dialect for multi-stage programming]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）

Olin Shivers. Stylish Lisp programming techniques. Technique n: passing circular list structures to the evaluator \
#link("http://www.ccs.neu.edu/home/shivers/newstyle.html")

== 最简单的 quine

下面展示最简单的非退化 quine——与整数、字符串等可打印的自求值数据不同的最简单的 quine。

回想一下，quine 是解释器的不动点，因而由解释器决定。用什么解释器，也就是用什么语言来写 quine，由我们来选。我们把 MetaOCaml 的解释器 `Runcode.run` 推广为 `run1`：

```ocaml
type aff = (aff -> aff) code
let run1 (c:aff) = Runcode.run c c
```

这样，解释器 `run1` 期望代码是一个函数，以它自己的代码为参数（这个参数尽可以不理会）。仔细看看类型 `(af -> af) code`#footnote[译注　此处应为上面定义的 `aff`，即 `(aff -> aff) code`。]，就能猜到这样的代码大概是什么样子：

```ocaml
let qq = .<fun f -> f>.;;
   val qq : ('a -> 'a) code = .<fun f_5 -> f_5>. 
```

这确实就是恒等函数。对 `run1` 而言，它无疑也是一个 quine：

```ocaml
let qqr = run1 qq
  val qqr : aff = .<fun f_5 -> f_5>. 
let qqrr = run1 qqr;;
  val qqrr : aff = .<fun f_5 -> f_5>. 
```

== 后记

本文最初写于 2007 年 10 月。当时的 MetaOCaml 用的是环境分类器，带来了许多问题，使得无法展示完整的 MetaOCaml quine。环境分类器后来去掉了。现在重写过的 MetaOCaml 部分成功地展示了一个不含 CSP 的 quine。

细心的读者一定已经意识到，quine 是解释器的不动点并非偶然：这是因为 quine 就是 `sfix E[id]`，其中 `id` 是恒等函数，`sfix` 是分阶段的不动点组合子，源自 Kleene 第二递归定理。用 Kleene 定理的证明给出的 `sfix` 表达式把 `sfix E[id]` 展开，就得到 quine 是

```
(\f -> a f (b f)) E[\f -> a f (b f)]
```

其中 `a` 是构造应用的组合子（在 MetaOCaml 中是 `fun x y -> .<.~x .~y>.`），`b` 是提升组合子，把 `E[t]` 变成 `E[E[t]]`。本文给出的 Scheme 和 MetaOCaml 的 quine，都是这个一般的 quine 表达式的具体体现。
