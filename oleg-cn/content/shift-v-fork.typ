#import "../common.typ": *

= POSIX C 与 OCaml 中的概率程序设计：shift 与 fork <oleg-shift-v-fork>

#note[原文：#link("https://okmij.org/ftp/continuations/shift-v-fork.html")[Probabilistic programming in POSIX C and OCaml: shift vs fork]，作者最后更新于 2009 年 2 月 1 日。]

我们以概率推断为例，把定界控制操作符 `shift` 与操作系统调用 `fork` 相类比。这样一来，任何 POSIX 程序设计语言都能用来做概率建模。我们特别演示了怎样用 ANSI C 写概率模型、做推断。这是与单中杰（Chung-chieh Shan）的合作成果。

- 用通用程序设计语言做概率建模
- 用 C 写的草坪模型
- OCaml 中的概率程序设计
- 把 C 当作概率程序设计语言
- 讨论

== 用通用程序设计语言做概率建模

我们的主题是为世界建立模型，用概率来刻画固有的不确定性、不完全的知识、输入数据的不准确，或是对无关紧要的细节所作的抽象。编写模型的软件有很多，有图形形式的，也有文本形式的；它们能做抽样、学习参数、推断结果的（无条件）概率分布、计算以观测为条件的结果概率。本文着重讨论的是：把模型写成通用程序设计语言（如 C、OCaml 或 Haskell）中的#emph[程序]。这样，概率推断就等同于运行程序。

经典的例子是给屋前的草坪建模：草湿了，可能是因为下过雨，也可能是因为洒水器开过。我们的知识并不完全，所以容许草有 10% 的可能因别的原因而湿。还有，雨若下得小，等我们去看时草可能已经干了；洒水器也可能没把草弄湿，比如水压低的时候。我们承认这些可能，分别给它们指定 10% 和 20% 的概率。假设我们看到草是湿的，那么下过雨的可能性有多大？

下面是写成 OCaml 程序的模型：

```ocaml
         let grass_model () =   (* unit -> bool *)
          let rain = flip 0.3 and sprinkler = flip 0.5 in
          let grass_is_wet =
            (flip 0.9 && rain) || (flip 0.8 && sprinkler) || flip 0.1 in
          if not grass_is_wet then fail ();
          rain
```

模型中，`rain` 和 `sprinkler` 是相互独立的布尔随机变量，其离散先验分布分别是 `[(0.3, true); (0.7, false)]` 和 `[(0.5, true); (0.5, false)]`。变量 `grass_is_wet` 是依赖于它们的随机变量。条件语句断言证据：模型的预测若与观测相矛盾，就用 `fail ()` 报告。在 OCaml 的表示中，`grass_model` 是一个 OCaml 函数，推断出的类型是 `unit->bool`；`rain`、`sprinkler` 和 `grass_is_wet` 都是普通的 OCaml 变量；`flip` 和 `fail` 是普通的函数，实现见后文。按如下方式运行模型，得到下雨的未归一化后验概率分布。

```ocaml
         run_model grass_model;;
         - : bool distrib = [(0.322, false); (0.2838, true)]
```

两个概率之和 0.6058 是“证据的概率”，即草是湿的概率。我们那个问题的答案，即下过雨的后验概率，约为 `7/15`。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/index.html")[HANSEI:]（已收入本文集的《用于概率程序设计的嵌入式领域专用语言》）嵌入 OCaml 的概率模型与（嵌套）推断领域专用语言

Joyce, James: Bayes' Theorem \
The Stanford Encyclopedia of Philosophy, Edward N. Zalta (ed.) \
#link("http://plato.stanford.edu/entries/bayes-theorem")[\< http://plato.stanford.edu/entries/bayes-theorem \>]

== 用 C 写的草坪模型

同一个草坪模型也可以写成 C 程序：

```c
         bool grass_model (void) {
           bool rain      = flip(0.3);
           bool sprinkler = flip(0.5);
           bool grass_is_wet =
             (flip(0.9) && rain) || (flip(0.8) && sprinkler) || flip(0.1);
           if( !grass_is_wet )
             fail();
           return rain;
         }
```

其中函数 `flip` 和 `fail` 的定义见后文。除去细小的语法差别，这段代码和 OCaml 的那段颇为相像。我们用下面这个函数运行模型：

```c
         void runit(void) {
           bool result = grass_model();
           printf("%g %c\n",MyWeight,result ? 'T' : 'F');
         }
```

程序的标准输出是一串行，每行有两个字段，以空格分隔。第一个字段是概率，第二个字段是结果，即字母 T 或 F。输出需要后处理和汇总——例如用管道送给下面的 AWK 程序。按照 UNIX 的精神，每个程序只该做一件事：要么生成结果，要么对结果作后处理。

```
         awk '{r[$2] += $1}; END {printf "T: %g; F: %g",r["T"],r["F"]}'
```

产生的输出是 `T: 0.2838; F: 0.322`。

=== 版本

当前版本为 1.1，2009 年 1 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/grass.c")[`grass.c`]（3K） \
完整的 C 源代码

== OCaml 中的概率程序设计

要运行表示草坪模型的 OCaml 程序，我们需要实现函数 `flip`、`fail` 和 `run_model`。函数 `flip` 实现掷一枚加权的硬币。也可以把 `(flip p)` 看作一个随机的布尔值，它以概率 `p` 取值 true。最后，我们可以把程序看作表示一个分布，即可能结果的加权表。结果为 `v` 的确定性程序表示分布 `[(1.,v)]`。于是 `(flip p)` 表示分布 `[(p,true); (1-p,false)]`。函数 `fail` 也是非确定性的：它表示不可能，即分布 `[]`。函数 `run_model` 以程序为参数，把它转换（或者说具体化）为该程序所表示的概率分布。

下面是完整的代码，依靠的是 OCaml 的定界 continuation 库 delimcc。

```ocaml
         open Delimcc

         type prob = float
         type 'a distrib = (prob * 'a) list

         let scale_prob pscale : 'a distrib -> 'a distrib =
               List.map (fun (p,x) -> (p *. pscale,x))

         let collate : 'a distrib -> 'a distrib =
          let collator collated (p,v) =
               match List.partition (fun (_,v') -> v = v') collated with
               | ([],      l) -> (p,      v)::l
               | ([(p',_)],l) -> (p +. p',v)::l in
          List.fold_left collator []

         let p0 = new_prompt ()

         let flip p =  (* float -> bool *)
               shift p0 (fun k -> scale_prob p (k true) @
                                  scale_prob (1. -. p) (k false))
         let fail () = abort p0 []

         let run_model model =
               collate (push_prompt p0 (fun () -> [(1., model ())]))
```

类型标注全都可以省略，写出来是为了清楚。把上面的代码与后文的 C 实现比较一下，颇有启发：OCaml 的 `flip` 用 `shift`，C 的 `flip` 则用 `fork(2)`。两种语言中，`fail` 都只是 abort。

=== 参考文献

#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[Delimited continuations in OCaml]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）

== 把 C 当作概率程序设计语言

程序表示其可能结果的分布，这个想法也可以用 C 来实现。确定性程序的结果可以由一个进程算出。对于有几种可能结果的程序，可以用几个进程并行地算出这些结果。因此，求 `(flip p)` 的值时，应当把当前进程一分为二。每个结果的权重记在每个进程各自的全局变量 `MyWeight` 中。函数 `fail` 就是 `abort(3)` 的同义词。

```c
         static double MyWeight = 1.0;   /* 每个进程启动时改变 */

         bool flip(const double p) {
           pid_t pid = fork();
           if(pid == 0) {                /* 在子进程中，处理 False */
             MyWeight *= 1.0 - p;
             return false;
           }
           else if(pid == (pid_t)(-1)) {
             perror("fork failed");
             abort();
           } else {                      /* 在父进程中，处理 True */
             MyWeight *= p;
             return true;
           }
         }

         int main(void) {
           int status;
           runit();
           while (wait(&status) > 0)
             ;
           return 0;
         }
```

=== 版本

当前版本为 1.1，2009 年 1 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/grass.c")[`grass.c`]（3K） \
完整的 C 源代码

== 讨论

每个 Unix 程序员其实早就知道定界 continuation 是什么：它就是一个未完成的用户进程的“状态”——在中断或系统调用时被捕获，存放在进程表里，做检查点时写到磁盘上，进程迁移时经网络发送出去，abort 时被丢弃，或者由调度程序恢复执行，有时还恢复两次（处理 `fork` 的时候）。反过来，如果一种程序设计语言能捕获定界 continuation，我们就能实现自己的操作系统，带上自己的多进程。ZFS 项目做的正是这件事。

我们的 OCaml 概率程序设计库功能更丰富。它让我们可以用不同的方式对同一个模型求值：得到模型结果的精确分布、一个抽样结果，或者一串抽样结果，再由此近似出结果的分布。库的用户可以自己编写优化过的推断与抽样策略——处理现实的模型少不了这些。除了基本的 `flip` 和 `fail`，我们的库还提供第三个原语，把概率程序具体化为一棵惰性搜索树，然后就可以逐步探索这棵树。在 POSIX 系统上，这样的原语可以借助可编程的调试器或系统调用拦截器之类来实现。

=== 参考文献

#link("https://okmij.org/ftp/continuations/zipper.html#context-OS")[Delimited continuations in operating systems]（已收入本文集的《通用 zipper：遍历的上下文》）

#link("https://okmij.org/ftp/continuations/zipper.html#zipper-fs")[Zipper-based file server/OS]（已收入本文集的《通用 zipper：遍历的上下文》）

#link("https://okmij.org/ftp/kakuritu/index.html")[HANSEI:]（已收入本文集的《用于概率程序设计的嵌入式领域专用语言》）嵌入 OCaml 的概率模型与（嵌套）推断领域专用语言
