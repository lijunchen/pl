#import "../common.typ": *

= 把 shift 看作 green fork <oleg-green-fork>

#note[原文：#link("https://okmij.org/ftp/continuations/green-fork.html")[shift as a green fork (2)]，作者最后更新于 2010 年 5 月 7 日。]

我们借一个简单的非确定性程序设计的例子来说明：定界控制操作符 `shift` 类似于用户层的 `fork`。

- 谜题
- 用非确定性解谜
- 用 `fork(2)` 实现 `SimpleNonDet`
- 用 `shift` 实现 `SimpleNonDet`

#link("https://okmij.org/ftp/ML/puzzle.ml")[`puzzle.ml`]（6K） \
解这道谜题的完整 OCaml 代码，带注释，含简单非确定性库的两种实现

#link("https://okmij.org/ftp/continuations/implementations.html#delimcc-paper")[Delimited Control in OCaml, Abstractly and Concretely: System description]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》） \
在 FLOPS 2010 的报告中，这道谜题用作 delimcc 库的入门例子。

== 谜题

我们的例子是下面这道谜题，是 1998 年一位朋友发给我的。

“U2 乐队的演唱会还有 17 分钟就要开始，他们四人都得过一座桥才能赶到。四人一开始都在桥的同一边。时值夜晚，只有一支手电筒。一次最多两人过桥。过桥的人，无论一人还是两人，都必须带着手电筒。手电筒只能来回拿着走，不能扔过去，等等。乐队成员各人走得快慢不同。两人同行时，只能按慢的那个人的速度走：”

#table(columns: 2,
  [Bono], [过桥要 1 分钟],
  [Edge], [过桥要 2 分钟],
  [Adam], [过桥要 5 分钟],
  [Larry], [过桥要 10 分钟],
)

例如，假如 Adam 和 Larry 先过桥，到达对岸时已过去 10 分钟。若再由 Adam 拿手电筒回来，一共就过去了 15 分钟。剩下的 2 分钟里，Adam、Bono 和 Edge 无论如何也过不了桥。

据说这是给微软应聘者出的题，要求 5 分钟之内答出。

== 用非确定性解谜

像这样的谜题，用非确定性来解十分优雅。下面是一个解法的要点：

```ocaml
         type u2 = Bono | Edge | Adam | Larry
         type side = u2 list

         let rec loop trace forward time_left = function
           | ([], _) when forward  ->     (* 原来那一边已经没有人了 *)
               print_trace (List.rev trace)
           | (_, []) when not forward  -> (* 原来那一边已经没有人了 *)
               print_trace (List.rev trace)
           | (side_from, side_to) ->
               let party   = select_party side_from in
               let elapsed = elapsed_time party in
               let _ = if elapsed > time_left then fail () in
               let side_from' = without party side_from in
               let side_to'   = side_to @ party in
               loop ((party,forward)::trace) (not forward) (time_left - elapsed)
                 (side_to',side_from')
```

函数 `loop` 不过是把题目的陈述用形式化的方式复述了一遍。代码说的是：一拨一拨的人轮流朝两个方向过桥；代码记下用去的时间和过桥的记录，等桥的原来那一边没人了，就把记录打印出来。大多数函数都很平凡：`elapsed_time` 算出一拨人过桥所需的时间；`without` 是表的“减法”，大致是表的连接操作符 `@` 的反面。有意思的函数有两个：`select_party` 非确定地选出一人或两人过桥；`fail` 则报告我们做了事后证明不好的选择（也就是超出了时限）。

如果有一个接口如下的简单库，这两个函数就很容易实现。函数 `choose` 从给定的表中非确定地选出一个元素，函数 `run` 执行非确定性计算。我们假定计算结束时会自己打印出结果，因此它的返回类型以及 `run` 的返回类型都是 `unit`。

```ocaml
         module type SimpleNonDet = sig
             val choose : 'a list -> 'a
             val run : (unit -> unit) -> unit
         end
```

所需的非确定性函数可以这样实现：

```ocaml
         let select_party side =
           let p1 = choose side in
           let p2 = choose side in
           match compare p1 p2 with
           | 0 -> [p1]
           | n when n < 0 -> [p1;p2]
           | _ -> fail ()

         let fail () = choose []
```

按下面的方式运行这个计算，就会打印出两个解。

```ocaml
         run (fun () -> loop [] true 17 ([Bono;Edge;Adam;Larry],[]));;
```

== 用 `fork(2)` 实现 `SimpleNonDet`

我们给出 `SimpleNonDet` 接口的两种实现。第一种依靠操作系统调用 `fork`：

```ocaml
         let rec choose = function
            | []     -> exit 666
            | [x]    -> x
            | (h::t) -> let pid = fork () in
                        if pid = 0 then h else wait (); choose t

         let run m = match fork () with
            | 0 -> m (); printf "Solution found"; exit 0
            | _ -> try while true do waitpid [] 0 done
                   with ...
```

它在选择点把计算一分为二，这样就能尝试所有的选择（也许还是并行地尝试），指望其中某一个终能成功。用 top 观察执行过程，看着进程繁衍又凋零，颇有几分意思。函数 `run` 也用 `fork`，把计算分成一个干全部活儿的进程和一个监督者。监督者立即睡去，等所有干活的进程结束，好报告成功或异常。Unix 线程相当重量级，因此这个实现很慢。我们需要的是绿色（green）进程。

== 用 `shift` 实现 `SimpleNonDet`

delimcc 库为 OCaml 提供了这样的绿色进程。我们用定界控制操作符 `shift` 和 `push_prompt` 实现同一个 `SimpleNonDet` 接口。

```ocaml
         open Delimcc
         let p = new_prompt ()

         let choose xs = shift p (fun k -> List.iter k xs)

         let run m = push_prompt p m
```

函数 `shift` 就像 `fork`；不过，它不是把 `pid` 返回给父进程，而是把子进程的表示 `k` 以函数的形式返回给父进程。在上面的代码里，父进程就是 `shift` 的体，即 `List.iter k xs`。子进程，即 `shift` 出现处的代码，则挂起。父进程把 `k` 应用于某个值时，子进程就带着这个值恢复运行。函数 `push_prompt` 也把计算一分为二：一边是执行 `m` 的干活进程，一边是负责等待、处理失败、报告结果的监督者。提示符 `p` 类似于一条通信信道，子进程借它把最终结果或异常告诉监督者。
