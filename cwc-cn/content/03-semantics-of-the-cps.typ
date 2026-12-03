#import "../common.typ": *

= 第 3 章 CPS 的语义

CPS 表达式的含义可以通过一个简单的指称语义给出。完整的语义见附录 B；这里我们按照语义定义的结构进行较为非正式的讨论。不习惯指称语义的读者最好阅读本章的正文，而#tt("跳过以这种字体书写的");“#tt("语义");”。CPS 的所有变体——无论应用了作用域规则、自由变量规则和语言相关规则中的哪个子集——都遵循这一语义。

下面是一个用 Standard ML 编写的直接的 continuation 语义。如果读者熟悉 continuation 语义（参见例如 Stoy \[84\]、Gordon \[43\] 或 Schmidt \[77\]）以及 ML（参见例如 Milner \[65\]、Reade \[68\] 或 Paulson \[67\]），会有所帮助。

通过为我们的 CPS 表示给出形式语义，我们希望读者能够独立地验证后续章节中给出的变换，尽管我们很少给出形式证明。

```sml
functor CPSsemantics(
           structure CPS: CPS
```

该语义写成一个 Standard ML 函子。#footnote[不熟悉 ML 模块系统（结构和函子）的读者可以直接忽略语义的这一行；或者参阅 4.8 节，那里给出了 ML 模块的概要。]; 它（形式上）接收一个 CPS 结构（见图 2.1）作为参数，以及：

```sml
val minint: int    val maxint: int
val minreal: real  val maxreal: real
```

我们并不期望底层机器体系结构——CPS 是它的模型——具有无限精度的算术。必定存在某个最大和最小的可表示整数和实数。

```sml
val string2real: string -> real
```

CPS 语言把实数（浮点数）表示为字符串字面量，就像它们在源程序中可能被写出的那样（例如 “0.0”）。我们假设存在某种把它们翻译为机器表示的方法。在（编译的这一阶段）把实数表示为字符串的实际原因，是使 CPS 语言独立于任何特定的机器表示——这样精确的交叉编译要容易得多。这种表示的一个缺点是，实数值表达式的常量折叠变得非常困难。

```sml
eqtype loc
val nextloc: loc -> loc
```

与指称语义中的典型做法一样，对内存有副作用的操作用一个“存储”来表示。每个存储值都可以看作从位置（地址）到可指称值的映射。位置的类型 #it[loc]; 以及生成新位置的函数，是语义的一个参数。它必须是一个可以测试值相等性的类型（一个 #it[eqtype];）。

```sml
val arbitrarily: 'a * 'a -> 'a
```

有些事情无法由语义预测。为了对这种不可预测性建模，表达式 arbitrarily($a \, b$) 求值为 $a$ 或 $b$。它只与指针比较一起使用；参见第 3 节关于相等性测试的内容。

```sml
type answer
```

与 continuation 语义中的传统做法一样，我们有一个类型 “answer”，代表整个程序执行的结果。我们其实不需要知道这个类型结构的任何信息。

```sml
datatype dvalue = RECORD of dvalue list * int
                | INT of int
                | REAL of real
                | FUNC of dvalue list ->
                    (loc*(loc->dvalue)*(loc->int))->
                    answer
                | STRING of string
                | BYTEARRAY of loc list
                | ARRAY of loc list
                | UARRAY of loc list
```

这些是语义的可指称值。这些值可以被绑定到变量、作为参数传递，以及存入数据结构。在实现中，可指称值就是那些能放在一个机器字中的值（作为指向堆的指针或单精度整数）。

可指称值可以是一个包含可指称值列表的 #tt("RECORD");。可以指向记录的中间，而不只是开头，因此记录的可指称值还带有一个表示记录内偏移的整数。

可指称值可以是整数（#tt("INT");）或 #tt("REAL");。人们可能期望实现把整数表示为“非装箱的”（不在堆上，而是在单个机器字中代替指针）；如果指针足够大或浮点值足够小，实数可能也是如此。

#tt("ARRAY"); 值用存储来表示，因此其内容在创建之后可以被修改。长度为 $n$ 的数组在语义中表示为一个任意的位置列表，尽管在实现中这些位置大概是连续的。注意，记录不保存在存储中，因此记录值是“纯的”，一旦创建就不能被修改。数组有两种：#tt("ARRAY"); 可以包含任意可指称值，而 #tt("UARRAY"); 只能包含整数。

可指称值可以是字符的 #tt("STRING"); 或 #tt("BYTEARRAY");。同样的操作适用于字符串和字节数组，只是字节数组可以被写入（修改）而字符串不能。字符串和字节数组的元素必须是小的（字节大小的）整数，这与 #tt("UARRAY"); 的元素（可以是较大的、字大小的整数）以及 #tt("ARRAY"); 的元素（可以是任何类型，包括整数）形成对比。

最后，函数值（#tt("FUNC");）接收一个实际参数列表和一个存储，并继续计算以得到一个 answer。存储（其类型为 #tt("(loc*(loc->dvalue)*(loc->int))");）有三个组成部分：下一个未使用的位置、从位置到可指称值的映射，以及从位置到整数的映射。为什么有两个映射？我们把存储分成了两部分：一部分可以保存任意值，另一部分只能保存整数。这会使分代垃圾回收器的任务容易得多，我们将在 16.3 节中解释。

```sml
val handler_ref : loc
val overflow_exn : dvalue
val div_exn : dvalue
```

存储有一个特殊位置，用于保存“当前异常处理器”。它是一个 continuation 函数，调用它就是“抛出”一个异常。此外，还有两个“特殊”异常，分别用于算术溢出和除以零。它们的特殊之处在于“机器”可以直接抛出它们：在实现中，这意味着运行时系统必须知道这些异常值在哪里，这样在溢出中断时运行时系统才能抛出该异常。

```sml
                    ) :
              sig val eval: CPS.var list * CPS.cexp ->
                            dvalue list ->
                            (loc*(loc->dvalue)*(loc->int)) ->
                            answer
              end  =
struct
```

请原谅这里的排版！右括号表示我们已经到了函子参数的末尾，#tt("sig...end"); 描述了该函子所产生的结果结构的签名（一个单一函数 #tt("eval");），而单词 #tt("struct"); 表示函子体的开始。

#tt("eval"); 函数接收一个 CPS 变量列表、一个 continuation 表达式、一个可指称值列表和一个存储。它给出在变量分别被绑定到这些值的环境中对 #it[cexp]; 求值所得到的“answer”。这允许从一个“编译单元”到另一个“编译单元”的一种“链接”形式；continuation 表达式的“外部量”由一组指定的变量及其对应的值表示。

语义的主体从这里开始：

```sml
type store = loc * (loc -> dvalue) * (loc -> int)
fun fetch ((_,f,_): store) (l: loc) = f l
fun upd ((n,f,g):store, l: loc, v: dvalue) =
                    (n, fn i => if i=l then v else f i, g)
fun fetchi ((_,_,g): store) (l: loc) = g l
fun updi ((n,f,g):store, l: loc, v: int) =
                    (n, f, fn i => if i=l then v else g i)
```

有一些对存储进行基本操纵的函数会很方便：一个用于从值存储的某个位置读取值；一个用于用新值更新某个位置（当然，这会产生一个全新的存储）；一个用于从整数存储的某个位置读取整数；还有一个用于更新整数存储。

```sml
exception Undefined
```

在 CPS 语言中，可以写出语法正确但没有意义的程序。语义不会为这样的程序给出指称。

我们也可能想把这一语义当作一个可以充当 CPS 语言解释器的 ML 程序。对于错误的程序，解释器会抛出一个 ML 异常：要么是 #tt("Undefined");（在此声明），要么是预定义异常 #tt("Bind");、#tt("Match"); 或 #tt("Nth"); 之一。这不应与 CPS 程序调用 CPS 异常处理器相混淆。

```sml
fun eq(RECORD(a,i),RECORD(b,j)) =
               arbitrarily(i=j andalso eqlist(a,b), false)
  | eq(INT i, INT j) = i=j
  | eq(REAL a, REAL b) = arbitrarily(a=b, false)
  | eq(STRING a, STRING b) = arbitrarily(a=b, false)
  | eq(BYTEARRAY nil, BYTEARRAY nil) = true
  | eq(BYTEARRAY(a::_), BYTEARRAY(b::_)) = a=b
  | eq(ARRAY nil, ARRAY nil) = true
  | eq(ARRAY(a::_), ARRAY(b::_)) = a=b
  | eq(UARRAY nil, UARRAY nil) = true
  | eq(UARRAY(a::_), UARRAY(b::_)) = a=b
  | eq(FUNC a, FUNC b) = raise Undefined
  | eq(_,_) = false

and eqlist(a::al, b::bl) = eq(a,b) andalso eqlist(al,bl)
  | eqlist(nil, nil) = true
```

这个函数在附录 A.4 中有详细解释。

CPS 语言中的记录和字符串是“纯值”，不能可靠地用“指针相等”进行比较。例如，记录 (4,5) 应当与记录 (4,5) 不可区分，即使后者是在与前者不同的时间创建的。这意味着允许实现使用“散列构造”（hash-consing）把两个记录放在同一地址；或者反过来，垃圾回收器可能会拿一个有多个指针指向的记录，使每个指针都指向它自己的拷贝。

这里的 “eq” 测试——意在表示指针相等比较——标出了指针可能任意地相等或不相等的地方。例如，测试两个数组的相等性必须准确地确定它们是否从同一位置开始；测试两个整数的相等性也必须准确。但是，为了容纳上一段所描述的实现，测试两个记录的相等性允许是“保守的”：如果两个记录不相等，#tt("eq"); 会返回 #it[false];，但如果它们相等，#tt("eq"); 可能返回 #it[true]; 或 #it[false];。不同指针可以指向等价值的三种比较是记录、实数（可能用指向双精度值的指针表示）和字符串。

这一版本的 “eq” 测试把所有指针与所有整数区分开。因此，在实现中，指针必须具有与整数不同的位表示。为了避免这一要求，我们可能希望只规定“小”整数可以与指针区分（参见 4.1 节）。在这种情况下，我们会在 #tt("eq"); 的最后一个子句之前插入以下子句：

```sml
| eq(INT i, _) = arbitrarily(false, i<0 orelse i>255)
| eq(_, INT i) = arbitrarily(false, i<0 orelse i>255)
```

数字 255 是任意的，它表示（在实现中）我们不会把堆对象放在机器内存的前 255 个字节中。

```sml
fun do_raise exn s =
     let val FUNC f = fetch s handler_ref in f [exn] s end

fun overflow(n: unit->int, c: dvalue list -> store -> answer) =
      if (n() >= minint andalso n() <= maxint)
             handle Overflow=> false
         then c [INT(n())]
         else do_raise overflow_exn

fun overflowr(n,c) =
      if (n() >= minreal andalso n() <= maxreal)
             handle Overflow => false
         then c [REAL(n())]
         else do_raise overflow_exn
```

某些整数和浮点算术运算符可能产生“溢出”，即由于超出范围而无法表示的结果。#tt("overflow"); 函数对数 $n$ 求值，把它变成一个 #it[dvalue]; 列表，并交给它的 continuation 参数 $c$；但如果溢出，它就转而抛出一个异常。

“#tt("handle Overflow => false");” 这一行只是为了在需要时可以在具有有限精度整数的 ML 系统中执行这一语义。单词 #tt("Overflow"); 指的是#it[元语言的];溢出异常，不应与 CPS 的溢出异常 #tt("overflow_exn"); 相混淆。

为了抛出异常 $italic("exn")$，#tt("do_raise"); 先从存储中（在位置 #tt("handler_ref"); 处）取出当前异常处理器，然后把它应用于 $italic("exn")$ 和当前存储。

下面的函数 #tt("evalprim"); 对应用于参数的 #tt("PRIMOP"); 求值。该函数接收三个参数：一个原始运算符、一个 $italic("dvalue")$ 参数列表，以及一个可能 continuation 的列表。然后它产生一个结果值列表（根据运算符的不同，可能为空），并选择其中一个 continuation 应用于结果列表；这会得到一个 #tt("store->answer"); 函数。当然，continuation 列表只有在原始操作是某种“条件分支”时才会有多于一个元素。

```sml
fun evalprim (CPS.+ : CPS.primop,
              [INT i, INT j]: dvalue list,
              [c]: (dvalue list -> store -> answer) list) =
                                 overflow(fn()=>i+j, c)
```

因此，要把两个整数相加，只需计算 $i$ + $j$，如果没有溢出，就把 $c$ 应用于结果。由于 #tt("evalprim"); 函数没有与把 #tt("CPS.+"); 应用于非整数值相匹配的子句，这样的应用是未定义的，会导致语义无法产生指称。

```sml
| evalprim (CPS.-,[INT i, INT j],[c]) =
                              overflow(fn()=>i-j, c)
| evalprim (CPS. *,[INT i, INT j],[c]) =
                              overflow(fn()=>i*j, c)
| evalprim (CPS.div,[INT i, INT 0],[c]) =
                              do_raise div_exn
| evalprim (CPS.div,[INT i, INT j],[c]) =
                              overflow(fn()=>i div j, c)
```

整数减法、乘法和除法与此类似；对于除以零，必须抛出除法异常。

```sml
| evalprim (CPS.~,[INT i],[c]) = overflow(fn()=>0-i, c)
```

整数取负就像从零中减去；注意只有一个 #tt("dvalue"); 参数。整数取负有可能溢出，例如在二进制补码机器上，绝对值最大的负整数比任何正整数的绝对值都大。

```sml
| evalprim (CPS.<,[INT i,INT j],[t,f]) =
                                if i<j then t[] else f[]
| evalprim (CPS.<=,[INT i,INT j],[t,f]) =
                                if j<i then f[] else t[]
| evalprim (CPS.>,[INT i,INT j],[t,f]) =
                                if j<i then t[] else f[]
| evalprim (CPS.>=,[INT i,INT j],[t,f]) =
                                if i<j then f[] else t[]
```

不等运算符 #tt("<");、#tt("<=");、#tt(">"); 和 #tt(">="); 只适用于整数。根据测试的结果，两个 continuation $t$ 或 $f$ 之一被应用于（空的）结果列表。

```sml
| evalprim (CPS.ieql,[a,b],[t,f]) =
                            if eq(a,b) then t[] else f[]
| evalprim (CPS.ineq,[a,b],[t,f]) =
                            if eq(a,b) then f[] else t[]
```

原始操作 #tt("ieql"); 代表“整数相等”，但这显然是个误称，因为 #tt("eq"); 函数测试许多类型。其意图是实现只需把两个机器字 $a$ 和 $b$ 作为整数比较是否相等；如果 $a$ 和 $b$ 是指针，这就成了指针相等。

```sml
| evalprim (CPS.rangechk, [INT i, INT j],[t,f]) =
                   if j<0
                   then if i<0
                        then if i<j then t[] else f[]
                        else t[]
                   else if i<0
                        then f[] else if i<j then t[]
                        else f[]
```

这个看起来复杂的运算符其实就是“无符号比较”。当用二进制补码表示负数且 $j$ 非负时，测试 0 $≤ i < j$ 用无符号比较运算符来完成最为高效。#tt("rangechk"); 就是“无符号小于”；这里嵌套的 #b[if]; 语句只是用有符号运算符表达无符号比较。当 $j <$ 0 时，无符号比较对任何合理的用途都没有意义，但其语义仍然可以表达。

```sml
| evalprim (CPS.boxed, [INT _],[t,f]) = f[]
| evalprim (CPS.boxed, [RECORD _],[t,f]) = t[]
| evalprim (CPS.boxed, [STRING _],[t,f]) = t[]
| evalprim (CPS.boxed, [ARRAY _],[t,f]) = t[]
| evalprim (CPS.boxed, [UARRAY _],[t,f]) = t[]
| evalprim (CPS.boxed, [BYTEARRAY _],[t,f]) =t[]
| evalprim (CPS.boxed, [FUNC _],[t,f]) = t[]
```

#tt("boxed"); 谓词在一个值是“装箱的”（表示为指针）时返回 true，非装箱时返回 false。实现可能会确保指针具有与非指针不同的位模式，这样这个运算符就是一次简单的位测试或比较。在实现 ML 时，#tt("boxed"); 主要用于确定一个值应用了哪个数据构造子；参见 4.1 节。

如果我们只想规定#it[小];整数可以与指针区分，我们会把 #tt("boxed"); 的第一个子句替换为：

```sml
| evalprim (CPS.boxed, [INT i],[t,f]) =
                 if i<0 orelse i>255
                       then arbitrarily(t[],f[]) else f[]
```

想要这样做的原因在 4.1 节中解释。

```sml
| evalprim (CPS.!, [a],[c]) =
                evalprim(CPS.subscript, [a, INT 0],[c])
| evalprim (CPS.subscript, [ARRAY a, INT n],[c]) =
                  (fn s => c [fetch s (nth(a,n))] s)
| evalprim (CPS.subscript, [UARRAY a, INT n],[c]) =
                  (fn s => c [INT(fetchi s (nth(a,n)))] s)
| evalprim (CPS.subscript, [RECORD(a,i), INT j],[c]) =
                          c [nth(a,i+j)]
```

下标运算符可用于读取数组或记录的元素，尽管记录字段通常用 #tt("SELECT"); 读取。事实上，对可变对象和不可变对象使用不同的索引运算符会更清晰。无论如何，数组上的下标操作选取数组的第 $n$ 个位置，然后在存储中读取该位置。结果被用作 continuation $c$ 的参数。运算符 #tt("!"); 等价于下标为 0 的下标操作。对于记录，下标操作不需要涉及存储；但它确实需要注意用偏移 $i$ 调整索引 $j$。在实现中，非零的 $i$ 只是表示记录指针指向记录的中间，因此下标操作就是一次加法后跟一次读取（在按字节寻址的机器上还需要一次左移）。

下标运算符不做边界检查；越界读取是错误的，不会产生指称。不过，可以期望（对于 ML 这样的安全语言的）编译器使用整数比较和下面描述的数组长度运算符（#tt("alength");）显式地加入边界检查。

函数 #tt("nth"); 只是返回列表的第 $n$ 个元素，从零开始计数。如果 $n <$ 0 或 $n ≥$ length($l$)，则 nth($l \, n$) 抛出 #tt("Nth"); 异常，表示一个语义上未定义的 CPS 表达式。

```sml
| evalprim (CPS.ordof, [STRING a, INT i],[c]) =
                          c [INT(String.ordof(a,i))]
| evalprim (CPS.ordof, [BYTEARRAY a, INT i],[c]) =
                    (fn s => c [INT(fetchi s(nth(a,i)))] s)
```

运算符 #tt("ordof"); 对字符串和字节数组做下标操作，正如 #tt("subscript"); 作用于数组和记录一样。实现很可能把字符串表示为连续的字符序列，而事实上字节数组也有相同的表示。不过，字符串被当作常量处理，因为（例如）它们可能是机器语言程序中的字面量。

```sml
| evalprim (CPS.:=, [a, v],[c]) =
                  evalprim(CPS.update, [a, INT 0, v], [c])
| evalprim (CPS.update, [ARRAY a, INT n, v],[c]) =
                   (fn s => c [] (upd(s,nth(a,n),v)))
| evalprim (CPS.update, [UARRAY a, INT n, INT v],[c]) =
                  (fn s => c [] (updi(s,nth(a,n),v)))
```

赋值运算符 #tt(":="); 等价于下标为零的 #tt("update");。为了执行更新，存储中数组的第 $n$ 个位置被更新，产生一个新的存储，该存储（连同一个形式上的空参数列表）被传给 continuation $c$。与 #tt("subscript"); 一样，不做边界检查。用整数值更新 #tt("UARRAY"); 与此类似；用非整数值更新 #tt("UARRAY"); 是错误的。

```sml
| evalprim (CPS.unboxedassign, [a, v], [c]) =
             evalprim(CPS.unboxedupdate, [a, INT 0, v], [c])
| evalprim (CPS.unboxedupdate,
            [ARRAY a, INT n, INT v],[c]) =
                   (fn s => c [] (upd(s,nth(a,n), INT v)))
| evalprim (CPS.unboxedupdate,
            [UARRAY a, INT n, INT v],[c]) =
                   (fn s => c [] (updi(s,nth(a,n),v)))
```

在某些实现中，分代垃圾回收器会想要知道所有把指针存入较老代数组的存储操作（这将在 16.3 节中充分解释）。由于这种簿记，这样的存储操作实现起来可能更昂贵。然而，在许多情况下，编译器知道被存储的值#it[不是];指针；例如，该值可能属于诸如 #tt("int"); 这样总是非装箱的类型，或者可能是某个有时非装箱类型的非装箱常量。在这种情况下，编译器可以使用更便宜的 #tt("unboxedassign"); 或 #tt("unboxedupdate"); 运算符，它们在语义上分别与 #tt(":="); 和 #tt("update"); 相同，只是它们只适用于整数值。

```sml
| evalprim (CPS.store,
            [BYTEARRAY a, INT i, INT v],[c]) =
         if v < 0 orelse v >= 256
              then raise Undefined
              else (fn s => c [] (updi(s,nth(a,i),v)))
```

#tt("store"); 运算符对于字节数组相当于 #tt("update"); 运算符对于数组。字符串不能被写入。字符串和字节数组只能保存“单字节”值（0 到 255 之间的整数）。

```sml
| evalprim (CPS.makeref, [v],[c]) = (fn (l,f,g) =>
               c [ARRAY[l]] (upd((nextloc l, f,g),l,v)))
| evalprim (CPS.makerefunboxed, [INT v],[c]) = (fn (l,f,g) =>
               c [UARRAY[l]] (updi((nextloc l, f,g),l,v)))
```

长度为一的数组（在 ML 中称为 “ref”）可以用 #tt("makeref"); 运算符分配。更大的数组不能在 CPS 语言中分配；可以期望实现会提供一个外部函数（例如作为运行时系统的一部分）来做这件事。这类函数可以通过 #tt("eval"); 函数的 #it[dvalue]; 参数提供给 CPS 程序使用。

#tt("makerefunboxed"); 运算符创建一个只包含整数值的引用；这在使用分代垃圾回收器时很有用。注意，#tt(":="); 或 #it[unboxedassign]; 都可以用于任一种引用，只要 #it[unboxedassign]; 只用于存储（可能并非总是装箱的类型的）整数值，并且“非装箱”引用只包含整数值。

```sml
| evalprim (CPS.alength, [ARRAY a], [c]) =
                           c [INT(List.length a)]
| evalprim (CPS.alength, [UARRAY a], [c]) =
                           c [INT(List.length a)]
| evalprim (CPS.slength, [BYTEARRAY a], [c]) =
                           c [INT(List.length a)]
| evalprim (CPS.slength, [STRING a], [c]) =
                           c [INT(String.size a)]
```

#tt("alength"); 函数可以取出数组的长度（元素数目）；#tt("slength"); 对字符串和字节数组做同样的事。注意，数组的长度是固定的，尽管其元素的值在存储中是可变的。

```sml
| evalprim (CPS.gethdlr, [], [c]) =
                    (fn s => c [fetch s handler_ref] s)
| evalprim (CPS.sethdlr, [h], [c]) =
                    (fn s => c [] (upd(s,handler_ref,h)))
```

运算符 #tt("gethdlr"); 返回当前异常处理器（从存储中取出），而 #tt("sethdlr"); 用一个新的异常处理器更新存储。由于在这一语义中位置 #tt("handler_ref"); 的使用方式并不十分一般，实现可以选择把异常处理器放在寄存器中而不是内存中。

```sml
| evalprim (CPS.fadd, [REAL a, REAL b],[c]) =
                              overflowr(fn()=>a+b, c)
| evalprim (CPS.fsub, [REAL a, REAL b],[c]) =
                              overflowr(fn()=>a-b, c)
| evalprim (CPS.fmul, [REAL a, REAL b],[c]) =
                              overflowr(fn()=>a*b, c)

| evalprim (CPS.fdiv, [REAL a, REAL 0.0],[c]) =
                              do_raise div_exn
| evalprim (CPS.fdiv, [REAL a, REAL b],[c]) =
                              overflowr(fn()=>a/b, c)
| evalprim (CPS.feql, [REAL a, REAL b],[t,f]) =
                              if a=b then t[] else f[]
| evalprim (CPS.fneq, [REAL a, REAL b],[t,f]) =
                              if a=b then f[] else t[]
| evalprim (CPS.flt,[REAL i,REAL j],[t,f]) =
                              if i<j then t[] else f[]
| evalprim (CPS.fle,[REAL i,REAL j],[t,f]) =
                              if j<i then f[] else t[]
| evalprim (CPS.fgt,[REAL i,REAL j],[t,f]) =
                              if j<i then t[] else f[]
| evalprim (CPS.fge,[REAL i,REAL j],[t,f]) =
                              if i<j then f[] else t[]
```

浮点算术和比较运算符与整数的类似。

```sml
type env = CPS.var -> dvalue
```

语义的其余部分使用“环境”的概念：从 CPS 变量到可指称值的映射。把结果绑定到变量的 CPS 运算符通过扩充环境来做到这一点。接收变量作为参数的 CPS 运算符会从环境中取出这些变量的值。

```sml
fun V env (CPS.INT i) = INT i
  | V env (CPS.REAL r) = REAL(string2real r)
  | V env (CPS.STRING s) = STRING s
  | V env (CPS.VAR v) = env v
  | V env (CPS.LABEL v) = env v
```

函数 #tt("V"); 用于把一个 CPS 值变成一个可指称值。对于常量，这相当直接；变量（以及在这一语义中与之等价的标签）则必须在环境中查找。

```sml
fun bind(env:env, v:CPS.var, d) =
                fn w => if v=w then d else env w

fun bindn(env, v::vl, d::dl) = bindn(bind(env,v,d),vl,dl)
  | bindn(env, nil, nil) = env
```

#tt("bind"); 函数只是对环境执行一次更新，产生一个新环境。要把多个值绑定到多个变量，使用 #tt("bindn");。

```sml
fun F (x, CPS.OFFp 0) = x
  | F (RECORD(l,i), CPS.OFFp j) = RECORD(l,i+j)
  | F (RECORD(l,i), CPS.SELp(j,p)) = F(nth(l,i+j), p)
```

CPS 语言中的记录字段写作一个值和一条“访问路径”。访问路径就是以一个偏移结尾的一串选取。例如，记录字段表达式 #tt("(v,SELp(3,SELp(1, OFFp 2)))"); 表示要取出 $v$ 的第三个字段，然后取出结果的第一个字段，再把那个结果偏移两个字而不读取，#it[那个];结果才是放入新记录中的东西。这样做的必要性在第 11 章中解释。

访问路径 #tt("OFFp 0"); 对字段值没有影响；它是唯一可以应用于非记录值（如整数、实数等）的路径。

函数 #tt("E"); 用于取 CPS 表达式的指称。这样的指称具有类型 #tt("env->store->answer");，并且只有七种情形：

```sml
fun E (CPS.SELECT(i,v,w,e)) env =
                   let val RECORD(l,j) = V env v
                    in E e (bind(env,w,nth(l,i+j)))
                   end
  | E (CPS.OFFSET(i,v,w,e)) env =
                   let val RECORD(l,j) = V env v
                    in E e (bind(env,w,RECORD(l,i+j)))
                   end
```

为了对 #tt("SELECT"); 求值，先从环境中取出值 $v$；它必须是一个记录，否则表达式未定义。然后，把索引 $i$ 加到偏移 $j$ 上，并在一个新环境中把记录的相应元素绑定到变量 $w$。然后用这个新环境作为参数对子表达式 $e$ 求值。#tt("OFFSET"); 的求值与此类似，只是在索引和偏移相加之后不选取字段；而是把带有新偏移的记录绑定到 $w$。

```sml
| E (CPS.APP(f,vl)) env =
                 let val FUNC g = V env f
                  in g (map (V env) vl)
                 end
```

函数应用相当简单：变量 $f$ 必须代表某个函数 $g$。参数 $italic("vl")$ 都从环境中取出，然后把 $g$ 应用于所得的值列表。注意，没有把环境传给 $g$；这表明 CPS 语言具有词法（静态）作用域，而不是动态作用域。

给 ML 新手：这里的 #tt("map"); 函数接收一个函数（在这里是 #tt("V env");）和一个列表（在这里是 #tt("vl");），返回一个新列表，其元素是把该函数应用于列表中每个元素所得的结果（在这里，就是在环境中查找 #tt("vl"); 中每个值的结果）。

```sml
| E (CPS.RECORD(vl,w,e)) env =
                 E e (bind(env,w,
                        RECORD(map (fn (x,p) =>
                                     F(V env x, p)) vl, 0)))
```

要构造一个记录，首先需要从环境中取出所有字段（#tt("V env x");）；然后，由函数 #tt("F"); 对每个字段的访问路径 $p$ 中隐含的选取和偏移（#tt("SELp"); 和 #tt("OFFp");）求值。然后，构造一个偏移为 0 的 #tt("RECORD"); 并把它绑定到 $w$。

```sml
| E (CPS.SWITCH(v,el)) env =
                 let val INT i = V env v
                  in E (nth(el,i)) env
                 end
```

switch 表达式相当简单：对 $v$ 求值得到整数 $i$，然后对第 $i$ 个 continuation 求值。应当注意，每个 continuation 表达式都恰好以对一个 continuation 的求值继续。对于 #tt("RECORD");、#tt("SELECT"); 和 #tt("OFFSET");，这在语法上是显然的；对于可能有多个语法 continuation 表达式作为参数的 #tt("SWITCH"); 或 #tt("PRIMOP");，这由语义来保证；对于 #tt("APP");，continuation 表达式可以在被应用的函数 $f$ 的函数体中“隐藏”着找到。

```sml
| E (CPS.PRIMOP(p,vl,wl,el)) env =
                evalprim(p,
                         map (V env) vl,
                         map (fn e => fn al =>
                               E e (bindn(env,wl,al)))
                             el)
```

为了对原始运算符求值，首先需要从环境中取出所有原子参数（#tt("map (V env) vl");）。然后，所有 #it[cexp]; 参数都被变换为类型为 #tt("dvalue list -> store -> answer"); 的函数。原子参数列表和 continuation 列表（连同运算符 $p$）被交给 #tt("evalprim"); 函数，后者执行相应的操作，然后选择其中一个 continuation，把结果交给它。

```sml
| E (CPS.FIX(fl,e)) env =
          let fun h r1 (f,vl,b) =
                 FUNC(fn al => E b (bindn(g r1,vl,al)))
              and g r = bindn(r, map #1 fl, map (h r) fl)
           in E e (g env)
          end
```

相互递归函数的定义有点复杂。本质上，我们只是在扩充后的环境 $g$($italic("env")$) 中对表达式 $e$ 求值。函数 $g$ 接收一个环境 $r$ 作为参数，返回把所有函数名（#tt("map #1 fl");）绑定到函数体（#tt("map (h r) fl");）之后扩充的 $r$。

函数 $h$ 定义单个函数；它接收一个环境 $r_(1)$ 和一个函数定义 #tt("(f,vl,b)");，其中 $f$ 是函数名，$italic("vl")$ 是形式参数列表，$b$ 是函数体。结果是一个函数（#tt("fn al => ...");），它接收一个实际参数列表 $italic("al")$，并以两种方式扩充 $r_(1)$：首先应用 $g$ 来重新定义 $italic("fl")$ 中的所有（相互递归的）函数，然后把实际参数绑定到形式参数。所得的环境随后用于对函数体 $b$ 求值。

函数 $g$ 和 $h$ 是相互递归的；我们在语义中使用递归来实现 CPS 函数的相互递归。

注意，实际参数的数目必须与形式参数的数目相同，否则 #tt("bindn"); 将没有定义。在我们的 CPS 中没有参数数目可变的函数。

```sml
val env0 = fn x => raise Undefined

fun eval (vl,e) dl = E e (bindn(env0,vl,dl))

end
```

最后，函数 #tt("eval"); 接收一个变量列表、一个值列表和一个 continuation 表达式；在空环境中把这些值绑定到变量上；然后返回该表达式在所得环境中的指称。
