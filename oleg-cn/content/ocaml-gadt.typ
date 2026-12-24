#import "../common.typ": *

= OCaml 中的 GADT <oleg-ocaml-gadt>

#note[原文：#link("https://okmij.org/ftp/ML/GADT.txt")[GADTs in OCaml]，2009 年 7 月 10 日发布在 Caml 邮件列表上（早于 OCaml 原生支持 GADT）。]

我们在 OCaml 中实现了一种 GADT，它简单、纯粹，不用魔法，足以应付 GADT 的常见应用，如嵌入不变式的数据结构、有类型的 printf/scanf、无标签的解释器。实现就是一个简单的模块，不必改动 OCaml 系统。它非常浅显，应当在任何 ML 系统上都能工作（不过，和嵌套数据类型一样，在不支持多态递归的 SML 系统上，GADT 没有多大用处）。

我们的例子包括：

- 强制实施数据结构的不变式：静态地确保在 HTML 文档的树形表示中，链接节点绝不会是另一个链接节点的祖先；
- 有类型的 printf 和 scanf，共用同一个格式描述符；它是一等的，可以逐步构造；
- 带有常量和高阶抽象语法的简单类型 lambda 演算。这实质上就是 Hongwei Xi 等人 POPL 2003 论文中的例子。

包括实现和例子的完整代码见

#link("https://okmij.org/ftp/ML/GADT.ml")

GADT 的记法其实很轻便。不过，GADT 往往是归纳的，处理它们需要多态递归，这就在记法上增加了一些（相对较小的）负担。主要的问题是，GADT 常常与存在类型一起使用，常见到 Haskell 在 GADT 声明中干脆让存在量化隐式化。可惜 OCaml 没有这种记法上的便利，存在类型（必须用双重否定来编码）就不那么好看了。智能构造子能减轻一些痛苦，而它们可以机械地造出来，或许可以借助合适的 camlp4 宏。

我们得到的启示是：常见的 GADT 在 OCaml 中此时此地就能用。那些当初催生 GADT 的已发表的例子，我们真的写得出来，对它们的记法也没有太大的歪曲。GADT 代码可以或多或少机械地从 Haskell 翻译过来，不必改动 OCaml 的类型系统或类型检查器。当然，如果能有显式的存在量化、对秩 2 类型更好的支持等等改动，我们会非常感激——但要开始使用 GADT 并乐在其中，这些改动并不是必需的。

希望本实现能让人尝到 GADT 的滋味，写出看似必须用 GADT 的代码。`GADT.ml` 末尾指出了一种更高效的实现，或许可以作为 OCaml 原生实现的基础。

正如 Patricia Johann 和 Neil Ghani 在“Foundations for Structured Programming with GADT”（POPL 2008）中所说明的，GADT 的精髓在于 EQ 这个 GADT，它实现如下接口：

```ocaml
type ('a,'b) eq
val refl : ('a,'a) eq
val apply_eq : ('a,'b) eq -> 'a -> 'b
```

类型为 `('a,'b) eq` 的值是两个类型相等的见证。函数 `apply_eq` 依靠这个见证来作类型强制转换。

确切地说，真正的 GADT 为 Leibniz 原理提供的是更一般的函数

```ocaml
val apply_eq : ('a,'b) eq -> 'a tau -> 'b tau
```

其中 `tau` 是任意类型。我们的实现只支持是函子的（即具有映射操作的）`tau`。不过，对所有常见的例子来说，这看来已经够用。

下面这个浅显的实现是真正安全的，也就是说，它哪怕在理论上也绝不会导致段错误。

```ocaml
module EQ = struct
  type ('a,'b) eq = Refl of 'a option ref * 'b option ref

  let refl () = let r = ref None in Refl (r,r)

  let symm : ('a,'b) eq -> ('b,'a) eq = function
      Refl (x,y) -> Refl (y,x)

  let apply_eq : ('a,'b) eq -> 'a -> 'b = function
      Refl (rx,ry) -> fun x ->
        rx := Some x;
        match !ry with
        | Some y -> rx := None; y
        |     _  -> failwith "Impossible"
end;;
```

我们简要展示 `GADT.ml` 中的一个例子：有类型的 printf 和 scanf，共用同一个格式描述符（它是一等的，可以逐步构造）：

```ocaml
let tp2 = sprintf (f_lit "Hello " ^^ f_lit "world" ^^ f_char) '!';;
(* val tp2 : string = "Hello world!" *)

let ts2 = sscanf tp2 (f_lit "Hello " ^^ f_lit "world" ^^ f_char) (fun x -> x);;
(* val ts2 : char * string = ('!', "") *)

(* 格式是一等的，可以逐步构造 *)
let fmt31 () = f_lit "The value of " ^^ f_char ^^ f_lit " is ";;
(* val fmt31 : unit -> ('a, char -> 'a) fmt *)

let fmt3 () = fmt31 () ^^ f_int;;
(* val fmt3 : unit -> ('a, char -> int -> 'a) fmt *)

let tp3 = sprintf (fmt3 ()) 'x' 3;;
(* val tp3 : string = "The value of x is 3" *)

(* 打印出来的东西，能够再解析回去 *)
let ts3 = sscanf tp3 (fmt3 ()) (fun x n -> (x,n));;
(* val ts3 : (char * int) * string = (('x', 3), "") *)
```

这个例子是以下 Haskell 代码的直接重新实现：

#link("https://okmij.org/ftp/typed-formatting/PrintScanI.txt")（已收入本文集的《共用同一格式说明的有类型 sprintf 与 sscanf》） \
#link("https://okmij.org/ftp/typed-formatting/PrintScan.hs")

具体说来，定义格式描述符这一领域专用语言的 GADT，在 OCaml 中写成：

```ocaml
type ('a,'b) fmt =
  | FLit of < m_flit : 'w. (('a,'b) eq -> string -> 'w) -> 'w >
  | FInt of < m_fint : 'w. ((int -> 'a,'b) eq -> 'w) -> 'w >
  | FChr of < m_fchr : 'w. ((char -> 'a,'b) eq -> 'w) -> 'w >
  | FCmp of < m_fcmp : 'w. ('a,'b,'w) fcmp_k -> 'w >
      (* 存在类型的标准编码 *)
and ('a,'c,'w) fcmp_k =
    {fcmp_k : 'b. ('b,'c) fmt * ('a,'b) fmt -> 'w}
;;
```

可以（机械地）定义智能构造子：

```ocaml
let f_lit x
    = FLit (object method m_flit : 'w. (('a,'b) eq -> string -> 'w) -> 'w
        = fun k -> k (refl ()) x end);;
(* val f_lit : string -> ('a, 'a) fmt *)

let f_int
    = FInt (object method m_fint : 'w. ((int -> 'a,'b) eq -> 'w) -> 'w
        = fun k -> k (refl ()) end);;
(* val f_int : ('a, int -> 'a) fmt *)
```

我们给出这个 DSL 的一个解释器，它把值格式化成字符串：

```ocaml
type print_sig = {pr: 'a 'b. ('a,'b) fmt -> (string -> 'a) -> 'b};;
let rec printer = {pr =
 function
   | FLit x -> fun k -> x#m_flit (fun eq x -> apply_eq eq (k x))
   | FInt x -> fun k -> x#m_fint (fun eq   -> apply_eq eq
         (fun x -> k (string_of_int x)))
   | FChr x -> fun k -> x#m_fchr (fun eq   -> apply_eq eq
         (fun x -> k (String.make 1 x)))
   | FCmp x -> fun k ->
       x#m_fcmp {fcmp_k =
          fun (a,b) -> printer.pr a (fun sa ->
                        printer.pr b (fun sb -> k (sa ^ sb)))}
};;
let sprintf fmt = printer.pr fmt (fun x -> x);;
(* val sprintf : (string, 'a) fmt -> 'a *)
```

代码相当直截了当。可以造出许多类似的解释器，例如把输出导向任何合适的数据接收端，而格式描述符和库都不必改动。
