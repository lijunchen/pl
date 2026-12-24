#import "../common.typ": *

= OCaml 的动态绑定库 <oleg-dynvar>

#note[原文：#link("https://okmij.org/ftp/ML/dynvar.txt")[ANN: Dynamic binding library]，2006 年 4 月 10 日发布在 Caml 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/ML/#dynvar")[(Delimited) Dynamically scoped variables in OCaml]（已收入本文集的《ML 程序设计》）。]

动态绑定能增强表达力。Luc Moreau 强调过，只要用得有节制，它相当有用：不改变所有调用者的接口，就能给代码深处的函数设置参数；还能传播当前工作目录、打印深度之类的环境信息。在移动代码或基于 continuation 的 Web 服务器中，动态绑定更是不可避免。某种受限形式的动态绑定，OCaml 中已经有了：异常处理器就是由 `handle` 形式#footnote[译注　OCaml 中对应的形式是 `try … with`。]动态绑定的。本文宣布一个通用动态绑定的库可以使用了。这是与单中杰和 Amr Sabry 合作的成果。

动态绑定以普通库的形式实现（依赖于先前在本列表上宣布的定界 continuation 库）。不必改动 OCaml 系统，也不必对代码作任何变换；不使用动态变量的（部分）代码没有任何额外开销，运行速度和以前一样。接口如下：

```ocaml
type 'a dynvar
val dnew : unit -> 'a dynvar

   给定一个动态变量、一个值和一个 thunk，把该值绑定到该动态变量，
   在如此扩展的动态环境中对 thunk 求值
val dlet : 'a dynvar -> 'a -> (unit -> 'w) -> 'w

   解引用：取得动态上最近的外层 dlet 给该动态变量关联的值
val dref : 'a dynvar -> 'a

   变更：取得动态变量的当前值，并把它改为给定的值。
   这种“变更”只在最近的 dlet 的动态作用域内有效
val dset : 'a dynvar -> 'a -> 'a

   给定一个动态变量和一个函数，把函数应用于该动态变量的当前值，
   返回结果。这次应用在动态上最近的外层 dlet _之外_ 的
   动态环境中求值。
val dupp : 'a dynvar -> ('a -> 'w) -> 'w
```

我们的动态变量是可变的（参见许多 Scheme 系统中的流体变量），不过变更只在它所处的那个 `dlet` 的作用域内可见。下面是一个简单的例子：

```ocaml
let test12 =
  let p = dnew () in
  dlet p 1 (fun () ->
    let v1 = dref p in
    let v2 = dlet p 2 (fun () ->
      let v3 = dset p 12 in
      let v4 = dref p in
      (v3,v4)) in
    let v5 = dref p in
    (v1,v2,v5))
```

结果是 `(1, (2, 12), 1)`。函数 `dupp` 是对传统动态绑定的扩展。有了它，不仅能取得动态变量的当前绑定，还能取得先前的任何一个绑定。一般地说，我们可以把执行栈当作列表那样，对它做 fold（请看下面测试代码中的 `nub` 例子）。

动态绑定是用定界 continuation 实现的，所以这两种功能能够和谐地相互作用。动态变量可以用在基于 `shift` 的协作式线程中。创建线程时，用户可以“指定”某些已有的动态变量归该线程私有，其余的则从父线程继承。新的动态变量和新的绑定自动归线程私有，所以上述指定用 `dlet` 就能完成。对私有动态变量的变更和重新绑定，只在相应的线程中有效；对共享变量的变更，则人人可见。同样，如果在父线程中重新设置了某个动态变量的参数，所有共享该变量的子线程都能看到。线程之间这样部分地继承动态环境，是人们常常想要的功能；幸运的是，它是我们的设计固有的，因而是“白送”的。测试代码 `vdynvar.ml` 的末尾，演示了父线程和两个协作运行的线程之间的部分继承。

实现短得出奇。具体说来，

```ocaml
let dref p      = shift p (fun f -> fun v -> f v v)
let dset p newv = shift p (fun f -> fun v -> f v newv)
let dupp p g    = shift p (fun f -> fun y -> f (g y) y)
```

`dlet` 也长不了多少。
