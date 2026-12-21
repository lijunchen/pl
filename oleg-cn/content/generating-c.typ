#import "../common.typ": *

= 从较高级的语言生成低级代码 <oleg-generating-c>

#note[原文：#link("https://okmij.org/ftp/meta-programming/tutorial/genc.html")[Generating low-level code from a higher-level language]（页面标题 Generating C），作者最后更新于 2024 年 1 月 1 日。]

- 生成 C 代码
- 动机
- 外包
- 以 tagless-final 风格在 OCaml 中嵌入 C 的一个子集
- tagless-final 风格的可变变量
- #link("https://okmij.org/ftp/meta-programming/tutorial/daxpy.html")[带有一些正确性保证的、实际的、模块化的、可组合的代数优化：DAXPY] \
  一个进阶的例子：生成高性能的 BLAS 代码

== 生成 C 代码

异质元程序设计系统用较高级的宿主语言，生成用较低级的对象语言写的代码。它的诱人之处是，借助宿主语言的模块系统、高阶函数、数据类型、类型系统和验证工具，我们能更快地写出高性能的低级代码，还能得到一些正确性保证。

我们介绍两个异质元程序设计系统，宿主语言都是 OCaml，对象语言都是 C。第一个靠的是#emph[外包]（offshoring）：把（MetaOCaml 生成的）OCaml 的一个子集，看作 C（的一个子集）的另一套记法。第二个以 tagless-final 风格把 C 嵌入 OCaml。两个系统都已用在若干个项目中，还用来生成过 C 的超集 OpenCL 和 OpenMP 的代码。

要生成 C 代码而又有一些正确性保证，远没有看上去那么简单，到处都有陷阱：例如，局部变量只能在语句上下文中引入；可变变量不是一等的。维护自有维护的难处，例如可扩展性。我们用许多例子详述亲身遇到的陷阱，介绍为对付这些陷阱所做的设计和实现。

=== 版本

当前版本为 2023 年 8 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/generating-c.pdf")[`generating-c.pdf`]（530K） \
论文“Generating C: Heterogeneous Metaprogramming -- System Description” \
（FLOPS 2022 论文大加扩充后的期刊版）发表于 \
Science of Computer Programming, v.231, January 2024, 103015, Elsevier. #link("http://doi.org/10.1016/j.scico.2023.103015")[doi:10.1016/j.scico.2023.103015]

== 动机

#quote(block: true)[
“这让我觉得，作者似乎以为，只要优化得足够巧妙，编译器就能像变魔术一样，把糟糕的代码变成高效的优质代码。我自己是写编译器的，在我看来这纯属神话，许多学生和不做编译器开发的人都巴不得它是真的。说编译器应该力求提高输入代码的效率，这我赞成。可是，不能指望编译器认出算法来，换上渐近复杂度更好的算法，或是#emph[做别的重大代码变换，这类事本来就该由程序员来做]。〔着重号是我加的。〕”
]

Magnus Myreen。经本人同意引录。

代码生成之所以有存在的必要，就是为了帮助程序员做重大的代码变换——让他们能方便而简洁地把变换的步骤表达出来，又让他们不必操心结果到底能不能编译得过。

== 外包

外包是一种把 OCaml 的一个命令式的一阶#emph[子集]翻译成 C 或其他低级语言的设施。它的依据是这样一个观察：OCaml 的一个一阶子集，可以看作 C 的一套非标准记法。的确，请看向量相加的代码：

```ocaml
let addv = fun n vout v1 v2 ->
   for i=0 to n-1 do
       vout.(i) <- v1.(i) + v2.(i) done
```

不难想象它所对应的 C 代码。假如我们能实现这种对应关系，那么，生成 OCaml 也就等于能生成 C 了。Offshoring 正是实现这种对应关系的库。于是，

+ 如果我们能生成宿主语言的代码，而且有一些正确性保证，
+ 如果我们能把生成的宿主语言代码翻译成 C，又保留这些保证，

我们就能生成 C 代码而且有这些正确性保证了。第一个前提是同质元程序设计：这正是 MetaOCaml 所提供的设施。它确实能保证生成的 OCaml 代码是良构的、良类型的，作用域也是正确的。第二个前提是外包的事。实际上，外包把同质元程序设计变成了异质元程序设计。

外包和把 OCaml 编译成 C 的编译器大不一样。后者得应付整个 OCaml。外包只需处理 OCaml 的一个小小的命令式子集，没有闭包、高阶函数、代数数据类型等等。所以，外包实现起来、维护起来都比编译器简单得多，要保证其正确性也容易得多。虽说支持的 OCaml 子集很小，实践证明，用来做数值计算、高性能计算（包括用 OpenCL 和 OpenMP 写程序），以及嵌入式系统程序设计，已经够用了。

外包最早由 Eckhardt、Kaiabachev、Pasalic、Swadi 和 Taha 提出（New Generation Computing，2007）。到了 BER MetaOCaml 的 N107 版，外包从头想过，也从头实现了一遍。前面“生成 C 代码”一节所引的论文描述了这个系统，还谈到了旧的外包后来为什么没法用了，以及我们为使新的实现经得起时间考验所做的工作。这里详细讲解贯穿全文的外包例子，也给出更多例子的出处。

贯穿全文的例子就是前面向量相加的代码 `addv`。外包的输入是 MetaOCaml 生成的代码：所谓闭代码值。在我们的例子中，得到这种值最简单的办法是把 `addv` 的代码放在 MetaOCaml 的括号里：

```ocaml
let addv_staged =
  .<fun n vout v1 v2 ->
      for i=0 to n-1 do vout.(i) <- v1.(i) + v2.(i) done>.
```

代码值可以打印出来：

```ocaml
val addv_staged :
    (int -> int array -> int array -> int array -> unit) code =
.<
  fun n_1 vout_2 v1_3 v2_4 ->
          for i_5 = 0 to n_1 - 1 do
            Stdlib.Array.set vout_2 i_5
              ((Stdlib.Array.get v1_3 i_5)
               + (Stdlib.Array.get v2_4 i_5))
          done>.
```

我们看到了原来的 `addv`，只不过数组下标运算已经脱糖，标识符也重新取过名字，以保证名字唯一。

为了便于支持各种低级语言，外包实际上把 OCaml 的一个子集映射到一门简单的命令式“中间语言”（IR）。要看我们这个例子的 IR 代码，可以写

```ocaml
let _ = Offshoring.(offshore (module DefaultConv) addv_staged)
```

其结果是

```ocaml
- : proc_t =
([("n_1", TInt); ("vout_2", TArray1 TInt);
  ("v1_3", TArray1 TInt); ("v2_4", TArray1 TInt)],
 TUnit,
 Block (<abstr>,
  For
   {id = "i_5"; ty = TInt;
    lwb = Const (Const_int 0);
    upb = LocalVar "n_1";
    step = Const (Const_int 1);
    body = Block (<abstr>,
      Exp
       (FunCall ("array1_set",
         [LocalVar "vout_2"; LocalVar "i_5";
          FunCall ("+",
           [FunCall ("array1_get",
             [LocalVar "v1_3"; LocalVar "i_5"]);
            FunCall ("array1_get",
             [LocalVar "v2_4"; LocalVar "i_5"])])])))}))
```

然后就可以把这样的 IR 表达式“美化打印”出来，比方说，打印成 C。函数 `offshore_to_c` 把翻译到 IR 和美化打印两步合在了一起。例如，

```ocaml
let _ = Offshoring.offshore_to_c ~name:"addv" addv_staged
```

产生的结果是（打印到标准输出上，也可以用可选参数 `~out` 指定别的输出流）

```c
void addv(int n_1,int * vout_2,int * v1_3,int * v2_4){
  for (int i_5 = 0; i_5 < n_1; i_5 += 1)
    (vout_2[i_5]) = (v1_3[i_5]) + (v2_4[i_5]);
}
```

这大概就是我们原来想象的、与 OCaml 的 `addv` 对应的 C 代码。

假设要相加的数组的大小静态已知，而且小到我们想把循环完全展开。要生成展开的代码，我们先得把 `addv` 推广一下：

```ocaml
let iota n = List.init n Fun.id

let addvg n vout v1 v2 =
  iota n |> List.iter (fun i -> vout.(i) <- v1.(i) + v2.(i))
```

再拿一些数组做试验，看看 `addvg` 的行为是否与 `addv` 一样。

不过，想当然地把 `addvg` 外包出去

```ocaml
let addvg_staged_full =
  .<fun n vout v1 v2 ->
    iota n |> List.iter (fun i -> vout.(i) <- v1.(i) + v2.(i))>.
```

就会出错：代码值（括号括起来的表达式）含有一等函数，因而落在可外包的子集之外。

如果在生成时确实知道数组的大小 `n`，就可以换一种办法来给 `addvg` 分阶段：

```ocaml
let addvg_staged n =
  .<fun vout v1 v2 ->
    .~(iota n
       |> List.map (fun i -> .<vout.(i) <- v1.(i) + v2.(i)>.)
       |> seq)>.

(* val addvg_staged :
    int -> (int array -> int array -> int array -> unit) code *)
```

其中 `seq : unit code list -> unit code` 把一列代码连成一段。正如推断出的类型所表明的，`addvg_staged` 取一个整数，产生一个接受三个数组参数的函数的代码。例如，`let addvg_staged4 = addvg_staged 4` 生成

```ocaml
val addvg_staged4 :
    (int array -> int array -> int array -> unit) code = .<
  fun vout_11 v1_12 v2_13 ->
        Stdlib.Array.set vout_11 0
          ((Stdlib.Array.get v1_12 0)
           + (Stdlib.Array.get v2_13 0));
        Stdlib.Array.set vout_11 1
          ((Stdlib.Array.get v1_12 1)
           + (Stdlib.Array.get v2_13 1));
        Stdlib.Array.set vout_11 2
          ((Stdlib.Array.get v1_12 2)
           + (Stdlib.Array.get v2_13 2));
        Stdlib.Array.set vout_11 3
          ((Stdlib.Array.get v1_12 3)
           + (Stdlib.Array.get v2_13 3))>.
```

我们又可以做试验，看看生成的代码是否具有 `addv 4` 的行为。最后，我们把它映射到 C：

```ocaml
let _ = Offshoring.offshore_to_c ~name:"addv4" addvg_staged4
```

得到

```c
void addv4(int * vout_11,int * v1_12,int * v2_13){
  (vout_11[0]) = (v1_12[0]) + (v2_13[0]);
  (vout_11[1]) = (v1_12[1]) + (v2_13[1]);
  (vout_11[2]) = (v1_12[2]) + (v2_13[2]);
  (vout_11[3]) = (v1_12[3]) + (v2_13[3]);
}
```

可见，不展开循环时，容易给 `addv` 分阶段；要完全展开时，容易给 `addvg` 分阶段。能不能把向量相加写成这样，想不展开就不展开，想完全展开、部分展开、做标量提升等等都成，不必老是重写？例子 `addv.ml` 演示如何按教科书上清清楚楚的写法把向量相加写一遍，然后模块化地施行种种优化，重用或扩展先前做过的优化。最后，经过循环分条（strip mining）和标量提升，我们得到了颇具 OpenBLAS 风貌的 C 代码：

```c
void addv(int n_16,double * ar_17,double * ar_18,double * ar_19)
{
  const int t_21 = n_16 & -4;
  const int t_22 = (0 + 3) & -4;
  for (int i_33 = 0; i_33 < t_22; i_33 += 1)
    (ar_17[i_33]) = (ar_18[i_33]) + (ar_19[i_33]);
  for (int i_24 = t_22; i_24 < t_21; i_24 += 4){
    const double t_26 = (ar_18[i_24 + 0]) + (ar_19[i_24 + 0]);
    const double t_28 = (ar_18[i_24 + 1]) + (ar_19[i_24 + 1]);
    const double t_30 = (ar_18[i_24 + 2]) + (ar_19[i_24 + 2]);
    const double t_32 = (ar_18[i_24 + 3]) + (ar_19[i_24 + 3]);
    (ar_17[i_24 + 0]) = t_26;
    (ar_17[i_24 + 1]) = t_28;
    (ar_17[i_24 + 2]) = t_30;
    (ar_17[i_24 + 3]) = t_32;
  }
  for (int i_23 = t_21; i_23 < n_16; i_23 += 1)
    (ar_17[i_23]) = (ar_18[i_23]) + (ar_19[i_23]);
}
```

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/offshore_simple.ml")[`offshore_simple.ml`]（9K） \
贯穿全文的那个例子以及其他几个例子的代码

说明外包可扩展性的一个例子：生成的 C 代码里有对库函数（这里是 C 的文件 stdio 函数）的调用，用到了库特有的数据类型（`FILE`） \
#link("https://okmij.org/ftp/meta-programming/tutorial/offshore_ext.ml")[`offshore_ext.ml`]（3K） \
这个例子的代码 \
#link("https://okmij.org/ftp/meta-programming/tutorial/file_stub.ml")[`file_stub.ml`]（2K） \
C 的 FILE 输入输出的一个简单子集的桩代码 \
#link("https://okmij.org/ftp/meta-programming/tutorial/offshore_ext_gen.c")[`offshore_ext_gen.c`]（不到 1K） \
测试生成的 C 代码

#link("https://okmij.org/ftp/meta-programming/tutorial/addv.ml")[`addv.ml`]（15K） \
进阶例子的完整开发过程。用 make 构建时会生成 `addv_offshored.c` \
#link("https://okmij.org/ftp/meta-programming/tutorial/addv_gen.c")[`addv_gen.c`]（2K） \
测试生成的 C 代码

前面“生成 C 代码”一节 \
该文介绍了新的外包，讲了把 OCaml 的一个子集当作 C 的一套记法有什么诱人之处，又有哪些陷阱和难处。

== 以 tagless-final 风格在 OCaml 中嵌入 C 的一个子集

以 tagless-final 风格把 C 的一个子集作为 DSL 嵌入 OCaml，是另一种带有一些正确性保证的低级代码生成办法。生成的代码最起码得是良构的、良类型的，作用域也得正确——换句话说，编译起来不该有错误，也不该有（严重的）警告。外包是隐式地做异质元程序设计，而在 tagless-final 嵌入中，异质程序设计是显式的。前面“生成 C 代码”一节所引的论文有详细的介绍。这里给出贯穿全文的例子，并指出其他例子的出处。

贯穿全文的例子是向量相加，和“外包”一节用的是同一个例子。回想一下，OCaml 的写法是

```ocaml
let addv = fun n vout v1 v2 ->
   for i=0 to n-1 do
       vout.(i) <- v1.(i) + v2.(i) done
```

我们现在试着把它写成一个嵌入式 DSL 程序，具体说来，是一门以语句为中心的 DSL 的程序。许多低级语言严格区分表达式和语句。以 C 为例：`x < 10` 是表达式，`while(x < 10) {x = foo();}` 却是语句。while 循环的终止条件只许用表达式。表达式总会给出一个值，语句往往不然。不过，也有给出值的语句：`return`。

查看向量相加的代码，就知道要写它得有哪些 DSL 运算：

```ocaml
module type cde = sig
  type 'a exp                           (* 表达式的抽象类型 *)

  val int   : int -> int exp
  val ( + ) : int exp -> int exp -> int exp
  val ( - ) : int exp -> int exp -> int exp

  type 'a stm                           (* 语句 *)
  val for_ : int exp -> int exp
    -> (int exp -> unit stm) -> unit stm

  type 'a arr                           (* 数组（变量） *)
  val array_get : 'a arr -> int exp -> 'a exp
  val array_set : 'a arr -> int exp -> 'a exp -> unit stm

  type 'a proc_t                        (* 完整的函数 *)
  val mk3arr :
    (int exp -> int arr -> int arr -> int arr -> unit stm) ->
    (int -> int array -> int array -> int array -> unit) proc_t
end
```

这是一门嵌入 OCaml 的、有类型的、一阶的、以语句为中心的 DSL。按 tagless-final 的风格，嵌入式 DSL 由一个 OCaml 签名来规约，签名为 DSL 的各个语法类别定义类型，并定义与 DSL 的各种表达式形式相对应的组合子。（用代数的话说，嵌入的语言表示为一个（多类别）代数，代数的运算就是语言的语法形式。）`'a exp` 这个类型表示类型为 `'a` 的 DSL 表达式，`'a stm` 表示语句，`'a proc_t` 表示完整的过程。表达式从整数字面量和变量（眼下就是参数）出发，用加法、减法和数组解引用运算构成。语句有 for 循环和数组元素赋值。运算 `mk3arr` 构造过程头（限于取三个数组参数的过程），并把参数交出来供函数体使用。这未免太特殊了。我们以后可以再推广。tagless-final 方法的长处就在于可扩展性：因此，我们不妨从特殊情形入手，等到有需要时再添上更一般的。

有了签名 `cde` 里的运算，果然就能表达向量相加了：

```ocaml
module ADDV(C:cde) = struct
  open C
  let addv_dsl = mk3arr @@ fun n vout v1 v2 ->
    for_ (int 0) (n - int 1) @@ fun i ->
      array_set vout i @@ array_get v1 i + array_get v2 i
end
```

它同前面 OCaml 的 `addv` 代码把数组下标运算符脱糖之后的样子很像。要是用自定义的下标运算符，可以让 `addv_dsl` 看起来更像 `addv`。

这个签名的一个显而易见的实现是元循环的：`'a exp`、`'a stm` 和 `'a proc_t` 全都是 `'a` 本身。也就是说，DSL 就是 OCaml 自己（的一个子集）。这样的实现用来测试很有用。我们把它留给读者作练习。

另一种实现用的是 MetaOCaml 的代码：

```ocaml
module MOCde : (cde with type 'a proc_t = 'a code) = struct
  type 'a exp = 'a code

  let int   = fun x -> .<x>.
  let ( + ) = fun x y -> .<.~x + .~y>.
  let ( - ) = fun x y -> .<.~x - .~y>.

  type 'a stm = 'a code
  let for_ lwb upb body =
      .<for i= .~lwb to .~upb do .~(body .<i>.) done>.

  type 'a arr = 'a array code
  let array_get a i   = .< (.~a).(.~i) >.
  let array_set a i v = .< (.~a).(.~i) <- .~v >.

  type 'a proc_t = 'a code                 (* 完整的函数 *)
  let mk3arr body =
      .<fun n vout v1 v2 ->
          .~(body .<n>. .<vout>. .<v1>. .<v2>.)>.
end
```

这实际上是一个从 DSL 到 OCaml 的编译器。例如，`let module M = ADDV(MOCde) in M.addv_dsl` 产生

```ocaml
- : (int -> int array -> int array -> int array -> unit) code =
.<
  fun n_1 vout_2 v1_3 v2_4 ->
          for i_5 = 0 to n_1 - 1 do
            Stdlib.Array.set vout_2 i_5
              ((Stdlib.Array.get v1_3 i_5)
               + (Stdlib.Array.get v2_4 i_5))
          done>.
```

与前面“外包”一节的例子中的结果 `addv_staged` #emph[一模一样]。

不过我们感兴趣的是 C。来写一个生成 C 的 `cde` 实现吧（重复的定义从略，详情见完整代码）：

```ocaml
module CCde  = struct
  type 'a exp = string

  let int = string_of_int
  let ( + ) = Printf.sprintf "(%s + %s)"

  type 'a stm = string
  let for_ lwb upb body =
    let i = gensym "i" in
    "for(int " ^ i ^ "=" ^ lwb
    ^ "; " ^ i ^ "<=" ^ upb
    ^ "; " ^ i ^ "++){\n" ^
    "  " ^ body i ^ "}"

  type 'a arr = string
  let array_get = Printf.sprintf "%s[%s]"
  ...
end
```

现在，

```ocaml
let _ = let module M = ADDV(CCde) in print_endline M.addv_dsl
```

输出

```c
void addv(int n_1, int* vout_2, int* v1_3, int* v2_4){
for(int i_5=0; i_5<=(n_1 - 1); i_5++){
  vout_2[i_5]=(v1_3[i_5] + v2_4[i_5]);}
}
```

这正是前面“外包”一节所生成的 `addv` 的 C 代码。我们从同一个 DSL 表达式（`addv_dsl`）生成了 OCaml 和 C 两种代码。

`addv` 的 C 代码和 OCaml 代码看上去确实很像，外包的灵感就来自这里。它们看上去又都很像 `addv_dsl`。这些相似之处本不该令人惊讶：各种语言里的 addv 表达式，都是同一个 DSL 表达式 `addv_dsl` 的不同解释。用代数的话说，它们是同一个项的不同的同态像。签名 `cde` 还可以有许多类似的实现，我们从而可以得到 Fortran、WASM、LLVM IR 等等的代码。

还有不少地方可以改进。例如，`printf` 和字符串拼接实在碍眼。不过 DSL 的用户倒不觉得：这些全藏在抽象层后面了。最终用户用的只有签名 `cde` 里的组合子，正如 `addv_dsl` 所示。组合子是有类型的，能强制生成的代码遵守目标语言的类型纪律。例如，组合子 `for_` 的类型保证了循环的下界和上界是整数表达式，循环体是语句。元循环实现或 `MOCde` 实现的存在，表明这种定类型的办法与 OCaml 的相容，因而是可靠的。要确信生成的代码一定良构，我们只须检查实现 `CCde`（比方说，要查一查语句生成器生成的代码是不是以右花括号或分号结尾）。做过这样的检查，我们就可以断言，组合子的#emph[任何]良类型应用都会产生良构、良类型的代码——根本无须查看这些代码。（实际的实现用 C 的抽象语法树来生成 C 代码，这就保证了良构性。C 的抽象语法树倒不能保证良类型性，tagless-final 的封装却能。）最后，由于生成代码的细节全藏在 DSL 组合子里，用户写的 `addv_dsl` 一类的代码就依然清楚易读。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/tf_simple.ml")[`tf_simple.ml`]（13K） \
完整代码，对应于外包的简单例子 #link("https://okmij.org/ftp/meta-programming/tutorial/offshore_simple.ml")[`offshore_simple.ml`]（9K）

== tagless-final 风格的可变变量

来考虑对先前开发的 addv DSL 的第一次扩展：可变变量。可变变量不像看上去那么简单（这件事另有专页讨论）。罪魁祸首照例是别名。可变变量曾给外包出了一道大难题，直到不久前才解决。下面的签名吸取了其中的教训：最主要的是把可变变量单独区分出来，用专门的类型 `'a mut` 表示。从 DSL 的角度看，这是#emph[语法上]的区分：可变变量不是表达式。所以，在我们的 DSL 里（和在 C、Pascal 等语言里一样），可变变量不是一等的：既不能当作参数传进去，也不能当作结果返回来。我们只能对它解引用或给它赋值。

```ocaml
module type cdemut = sig
  include cde

  val float  : float -> float exp           (* 也以浮点数为例 *)
  val ( +. ) : float exp -> float exp -> float exp

  type 'a mut                               (* 可变变量 *)
  val (let*) : 'a exp -> ('a mut -> 'w stm) -> 'w stm
  val dref   : 'a mut -> 'a exp
  val (:=)   : 'a mut -> 'a exp -> unit stm

  val (@.)   : unit stm -> 'a stm -> 'a stm (* 顺序执行 *)

  val ret    : 'a exp -> 'a stm             (* 返回 *)

  val mk1arr :
    (int exp -> float arr -> 'a stm) ->
    (int -> float array -> 'a) proc_t
end
```

从类型上看得很清楚，可变变量只能在语句上下文中引入。别名是不可能有的：像下面这样的表达式

```ocaml
let* x = 0 in let* y = x in ...
```

会得到一个指向第二个 `x` 的类型错误：

```
Error: This expression has type int mut
but an expression was expected of type 'a exp
```

我们只能写

```ocaml
let* x = 0 in let* y = dref x in ...
```

这里一看便知 `y` 不是 `x` 的别名；它是 DSL 里一个新的可变变量，初值是 `x` 当前的值。

扩充后的签名 `cdemut` 让我们能写出下一个例子：向量求和。

```ocaml
module VSUM(C:cdemut) = struct
  open C
  let vsum =
    mk1arr @@ fun n v ->
    let* sum = float 0. in
    begin for_ (int 0) (n - int 1) @@ fun i ->
      sum := dref sum +. array_get v i end
    @.
    ret (dref sum)
end
```

由于在 C 里定义新变量得写出类型，我们的编译器不得不做类型推断，这很直接。（为清楚起见，又略去了若干定义。）

```ocaml
module CMutCde : (cdemut with type 'a proc_t = string) = struct

  type 'a typ =
    | TInt   : int typ
    | TFloat : float typ
    | TUnit  : unit typ

  let string_of_typ : type a. a typ -> string = function
    | TInt   -> "int"
    | TFloat -> "double"
    | TUnit  -> "void"

  type 'a exp = 'a typ * 'a CCde.exp

  let int x   = (TInt,   string_of_int x)

  (* 定型规则 *)
  let trule2 : type a b c. a typ -> b typ -> c typ ->
    (a CCde.exp -> b CCde.exp -> c CCde.exp) ->
    (a exp -> b exp -> c exp) = fun ty1 ty2 tyr f ->
      fun (_,x) (_,y) -> (tyr, f x y)

  let ( + ) = trule2 TInt TInt TInt CCde.( + )
  let ( +.) =
    trule2 TFloat TFloat TFloat (Printf.sprintf "(%s + %s)")

  type 'a stm = 'a typ * 'a CCde.stm

  let for_ (TInt,lwb) (TInt,upb) body =
    (TUnit,
     CCde.for_ lwb upb
       (fun i -> let (TUnit,b) = body (TInt,i) in b))

  type 'a arr = 'a typ * 'a CCde.arr
  let array_get (ty, a) (TInt, i) = (ty, CCde.array_get a i)

  let ret (t,x) = (t, Printf.sprintf "return %s;" x)
  let (@.) (TUnit,s1) (t,s2) = (t,Printf.sprintf "%s\n%s" s1 s2)

  type 'a mut = 'a typ * string
  let (let*) : 'a exp -> ('a mut -> 'w stm) -> 'w stm =
   fun (t,x) body ->
    let v = gensym "x" in
    let (tb,b) = body (t,v) in
    (tb,Printf.sprintf "%s %s = %s;\n%s"
          (string_of_typ t) v x b)

  let dref (t,v) = (t,v)
  let (:=) (_,v) (_,x) = (TUnit, Printf.sprintf "%s = %s;" v x)
end
```

`CMutCde` 是个扩充了的解释器，因而也能解释 `ADDV` 一类先前的代码，给出同样的结果。对于向量求和，

```ocaml
let _ = let module M = VSUM(CMutCde) in print_endline M.vsum
```

我们得到

```c
double sumv(int n_11, double* v_12){
double x_13 = 0.;
for(int i_14=0; i_14<=(n_11 - 1); i_14++){
  x_13 = (x_13 + v_12[i_14]);}
return x_13;
}
```

还可以用 Offshoring 的 IR 来实现签名 `cdemut`（见论文），从而充分利用它的各种美化打印器，打印成 C 或别的低级语言。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/tf_simple.ml")[`tf_simple.ml`]（13K） \
完整代码，对应于外包的简单例子 #link("https://okmij.org/ftp/meta-programming/tutorial/offshore_simple.ml")[`offshore_simple.ml`]（9K）

#link("https://okmij.org/ftp/meta-programming/mutable-var.html")[Mutable Variables and Reference Types]
