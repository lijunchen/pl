#import "../common.typ": *

= 普通 OCaml 中的可恢复异常 <oleg-resumable-exceptions>

#note[原文：#link("https://okmij.org/ftp/ML/resumable.txt")[Resumable exceptions in plain OCaml]，2006 年 6 月 14 日发布在 Caml 邮件列表上，后面附有随后的讨论。索引页条目见 #link("https://okmij.org/ftp/ML/#resumable-exn")[Resumable exceptions]（已收入本文集的《ML 程序设计》）。]

可恢复异常是普通异常的严格推广：抛出异常的形式可以返回一个值，于是计算得以继续。是中止这个异常的计算，还是用某个值恢复它，由异常处理器决定。可恢复异常因 Common Lisp 而为人所知，在那里用得很广泛：#link("http://lambda-the-ultimate.org/node/1544")

我们在 OCaml 中实现了可恢复异常，方法保守而初等。它是自成一体的、百分之百纯 OCaml 的库；不改动 OCaml 系统；支持现有的定义异常的方式；与普通异常兼容；在编译成字节码或本机码的代码中都能工作；只用到 ML 最基本的机制，因而很容易翻译到 SML。

对抛出和处理可恢复异常的形式，我们没有额外的限制。和普通异常一样，可恢复异常可以封装任意类型的值；同一个异常处理器可以处理许多类型的异常，也可以用许多类型的回复来恢复。在受保护的代码中，抛出异常的形式可以出现在多处，不同的抛出形式可以用不同类型的值来恢复。此外，可恢复异常的声明方式和普通异常一样，也用关键字 `exception`。如果处理器从不恢复，可恢复异常的表现和使用感受就与普通异常完全相同。

可恢复异常的控制方面相当简单：正如 Luc Moreau（HOSC 1998）最先指出的，调用一个可恢复的表达式，差不多就是一次普通的函数调用，只不过函数（即处理器）的名字是通过动态绑定得到的。花去大部分工夫的，是可恢复异常的类型方面，因为我们不想限制异常怎样抛出、何时抛出、怎样恢复。由此得到的实现，用到了一些不大常见的调用函数和传递结果的办法。

实现和演示代码见

#link("https://okmij.org/ftp/ML/resumable.ml")

下面摘录其中演示可恢复异常的一段。和普通异常一样，可恢复异常也必须用普通的关键字 `exception` 来声明。一个可恢复异常相当于两个（或更多）普通异常：第一个用来抛出（可恢复）异常，第二个用来封装返回的结果。函数 `rhandle` 等价于 `try` 形式，它接受异常处理器和 thunk。函数 `rraise : exn -> (exn -> 'a) -> 'a` 抛出可恢复异常，它的第二个参数接受表示恢复的异常，应当把它拆开，返回恢复的结果，计算就用这个结果继续下去。

```ocaml
(* 声明第一个可恢复异常。它有两种类型的恢复结果 *)
exception Foo of int
exception Foo_r1 of bool
exception Foo_r2 of string

(* 声明第二个可恢复异常 *)
exception Bar of char
exception Bar_r of int

let handler v = try raise v with
  | Foo x -> Printf.printf "Got Foo of %d\n" x;
      if x < 100 then resume (Foo_r1 (x < 4)) else resume (Foo_r2 "xxx")
  | Bar c -> Printf.printf "Got Bar of %c\n" c;
      if c < 'E' then resume (Bar_r (int_of_char c + 1))
      else 42.0                                          (* 中止 *)

let () =
  let r = rhandle handler
   (fun () ->
     for i = 1 to 5 do
       let v = rraise (Foo i) (fun e -> try raise e with Foo_r1 x -> x) in
       let () = Printf.printf "Resumed Foo1 with %b\n" v in
       let v = rraise (Foo (100 +i)) (fun e -> try raise e with Foo_r2 x -> x)
       in Printf.printf "Resumed Foo2 with %s\n" v
     done;
     for i = 65 to 100 do
       let v = rraise (Bar (char_of_int i))
               (fun e -> try raise e with Bar_r x -> x)
       in Printf.printf "Resumed Bar with %d\n" v
     done;
     assert false
   ) in
  Printf.printf "\nFinal result %g\n" r
;;
```

== 讨论

Christophe Raffalli 指出，与所贴代码中的

```ocaml
rraise (Foo i) (fun e -> try raise e with Foo_r1 x -> ...)
```

相比，

```ocaml
rraise (Foo i) (function Foo_r1 x -> ... | e -> raise e)
```

“似乎更短，两者等价，而且后者更高效”。

我同意。其实，据我对 OCaml 解释器的了解，后者就是前者的语义；说得更准确些，前者在解释器中就归约为后者。我选择前者，一是为了不写默认子句 `| e -> raise e`，但主要是为了突出，对值作模式匹配（例如调用函数时）与在 `try` 子句中对异常作模式匹配十分相似。这种对偶性让人无法抗拒。

#quote(block: true)[其实，OCaml 的异常就是一个巨大的多态变体类型，早在引入多态变体之前就存在了 ;-)]

千真万确。写 `resumable.ml` 的动机之一，就是利用（滥用）这个事实。

Christophe Raffalli 还建议：

#quote(block: true)[

```ocaml
rraise Foo i with Foo_r1 x -> ...
```

要清楚得多，应该可以用 camlp4 来定义吧？]

我也同意。在最初的帖子里我特意避开 camlp4，就是为了把细节原原本本地露出来。定义合适的语法，再用 camlp4 实现它，本来就是下一步要做的事。

Dmitry Bely 于 2006 年 6 月 18 日写道：

#quote(block: true)[你的实现是线程安全的吗？我的印象是，好像不是。]

动态绑定与线程的相互作用是个很有意思的话题，已有几篇论文专门讨论（包括我们的一篇，刚刚被 ICFP 接受）。`resumable.ml` 中的实现采用所谓的浅绑定，这是在 Lisp 和 Scheme 系统中实现动态绑定的常用技术。可惜，它不太容易推广到多线程环境。对多线程来说，更好的办法是显式地管理处理器的栈，把它放在线程局部存储中。顺便说一句，Scheme48 就采用这种办法，它有一套相当先进的多线程系统，带有用户定义的调度器、通道和软件事务内存。

在我看来，最好的办法是把异常处理器“绑定”到栈上（因为栈是动态上下文的最佳“表示”）。要拿到 OCaml 自己的异常处理器非常简单（不过需要在可恢复异常库中加一小段 C 代码）。也可以用定界 continuation 来实现动态绑定，这同样能解决所有问题。可惜，目前定界 continuation 只能用于字节码。

无论如何，这些性能上的改进和推广，都不会改变可恢复异常已经公布的接口。
