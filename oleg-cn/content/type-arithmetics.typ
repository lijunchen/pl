#import "../common.typ": *

= 类型算术 <oleg-type-arithmetics>

#note[原文：#link("https://okmij.org/ftp/Computation/type-arithmetics.html")[Type Arithmetic]，作者最后更新于 2007 年 5 月 4 日。]

== 基于类型论的计算

Phil Quirk 在 2000 年 7 月 21 日发在 comp.lang.functional 上的文章“Re: What type is map map and how do I prove it?”中写道：

#quote(block: true)[或者更好的是，有没有哪种程序设计语言方面的工作，主要是对类型做代数运算的？看起来似乎可以基于类型论建立一套完整的计算理论，并由此创造一种运用这些想法的语言。我只是好奇有没有人做过这样的事。]

本页给出一个简单的类型系统，对这个问题作出肯定的回答。这个类型系统实现了 Peano 算术，并略为推广到负数。这个系统中的某些类型表示数码。对这些类型数码的算术运算——加法、减法乃至除法——表达为由编译器执行的类型归约规则。一个值得注意的特点是，除以零成了类型错误——编译器也正是把它作为类型错误报告的。

一进制类型算术的另一种实现，把加法、乘法和乘方实现为可逆的三元关系，任意两个运算数决定第三个——它甚至支持对数——见#link("https://okmij.org/ftp/Haskell/types.html#peano-arithm")[一个 Haskell 类型（类）程序]（已收入本文集的《拓展类型类》）。

相关的网页 #link("https://okmij.org/ftp/Haskell/number-parameterized-types.html")[Number-parameterized types]（已收入本文集的《以数为参数的类型》）演示了#emph[十进制]和二进制的类型算术及其应用：对数组连接作静态类型检查，保证类似设备驱动的低层代码的安全。

这篇文章最初是作为一个小小的观察，投到关于静态类型系统与动态类型系统各自优劣的永恒争论中去的。文章旨在说明终极的类型系统是什么样子，以及它如何趋同于纯粹的动态类型系统。这里讨论的类型系统确实是终极的，因为每个类型（集合）只含一个值。事实上，类型就是相应值的一进制编码。

实现这个想法需要一个强大的类型系统：任何能够表达类型上的算术的类型系统都必定是不可判定的。这通常不是语言设计者想要的。尽管如此，确实有语言具有如此强大的类型系统；其中一种相当有名：C++。操纵表示算术类型的项并进行类型推导的，是标准的 C++ 编译器本身，而不是某段自定义的 C++ 代码。C++ 编译器充当了一个项分析与重写引擎——一个以类型标识符为对象的无类型 lambda 演算解释器。因此，本文可以作为一个奇特的例子，说明 C++ 编译器能够充当项重写引擎，并支持强大的依赖类型系统。

== 实现

代码 `lambda-interp.cc`（见参考文献）实现了一个给每个数指派一个不同类型的类型系统。推理规则让编译器确定算术运算和表达式结果的类型。类型的终极特化帮助编译器捕捉到哪怕最微妙的错误。特别地，如果一个表达式的求值最终会出现除以零，它就会被标记为类型错误——这发生在构建出可执行文件之前，更不用说运行了。我们大量依赖模板的部分特化。这是 C++ 的一个标准特性，提供项分析以及多态类型的消解。本文中的代码用 egcs-2.91.66 和 g++ 2.95.2 编译器在 FreeBSD 和 Linux 上编译通过。

=== 类型加法

下面摘录的是加法的类型推理规则。它们规定为一组部分特化的模板类。这些类#emph[没有]成员——它们只表示类型项的重写规则。完整的规则集请参阅源代码。

```cpp
         class Zero { ... };
         template<class T> class Succ {...};
         template<class T> class Neg  {...};

         template<typename T1, typename T2>
         struct Add {                    // Traits 类
         };

                                    // (a+1) + (b+1) ==> a + (b + 1 + 1)
         template<typename T1, typename T2>
         struct Add<Succ<T1>, Succ<T2> > {
           typedef typename Add<T1, Succ<Succ<T2> > >::sum sum;
         };

         template<typename T>
         struct Add<Zero,T> {            // 0 + a ==> a
           typedef T sum;
         };
```

=== 类型除法

下面这些类定义了除法的类型推理规则。它们对类型表达式 `Div<T1,T2>` 求值，办法是反复从被除数中减去除数，直到结果成为零或负类型为止。

```cpp
         template<typename T1, typename T2>
         struct Div {                         // Traits 类
         };

         template<typename Dividend, typename Divisor, typename Ratio>
         struct DivEval {                     // Traits 类
         };

         template<typename Divisor, typename Ratio>
         struct DivEval<Zero, Divisor, Ratio>  {
           typedef Ratio value;
         };

         template<typename T, typename Divisor, typename Ratio>
         struct DivEval<Neg<T>, Divisor, Ratio> {
           typedef typename Add<Ratio, Neg<Succ<Zero> > >::sum value;
         };

         template<typename Dividend, typename Divisor, typename Ratio>
         struct DivEval<Succ<Dividend>, Divisor, Ratio> {
           typedef typename Add< Succ<Dividend>, Neg<Divisor> >::sum
             new_dividend;
           typedef typename DivEval< new_dividend, Divisor, Succ<Ratio> >::value
             value;
         };

         template<typename T1, typename T2>
         struct Div<T1, Succ<T2> > {
           typedef typename DivEval<T1, Succ<T2>, Zero>::value ratio;
         };
```

这些 `Add<>`、`Div<>`、`DivEval<>` 模板类中没有数据成员。也没有常规的数的算术。只有项重写，它等同于类型上的算术。C++ 编译器充当项分解/组合引擎。

=== 求值的例子

下面是 main 函数

```cpp
         #define SHOWVAL(X) printf("The value of " #X " is: %d\n", X .eval())
         main()
         {
           Succ<Succ<Zero> > two;
           Succ<Zero> one;

           SHOWVAL( two );
           SHOWVAL( add(neg(one),neg(two)) );
           SHOWVAL( add(two,neg(two)) );
           SHOWVAL( div(one,two) );
           SHOWVAL( div(two,one) );
           SHOWVAL( div(add(one,add(two,two)),add(div(two,two),one)) );
         }
```

及其执行结果：

```
         The value of two is: 2
         The value of add(neg(one),neg(two)) is: -3
         The value of add(two,neg(two)) is: 0
         The value of div(one,two) is: 0
         The value of div(two,one) is: 2
         The value of div(add(one,add(two,two)),add(div(two,two),one)) is: 2
```

看一看生成的 `gas` 汇编代码是很有教益的，例如最后一个表达式的：

```
         pushl $2                ; the value to print
         pushl $.LC10            ; the format string
         call printf
```

表达式的结果——数 2——在编译时就已经确定了。可执行代码只是把这个结果打印出来。

如果往上面的 main() 函数里加上一条语句：

```cpp
         SHOWVAL( div(add(two,two),add(div(two,two),neg(one))) );
```

C++ 编译器就会说：

```
         lambda-interp.cc: In function `int main()':
         lambda-interp.cc:217: no type named `ratio' in
            `struct Div<Succ<Succ<Succ<Succ<Zero> > > >,Zero>'
```

看看运算数的类型！#emph[编译器]已经算出，某个 div() 运算中的除数具有类型 `Zero`，这使得表达式类型错误。除以零是类型错误！

== 用户定义的“函数”

用户可以随意定义自己的函数。例如，我们来计算 `(3*x+1)/(x-1)`

```cpp
        // 下面是计算 (3*x+1) 的类型构造子
        // 它模拟表达式：
        //  let y = x + x in let z = y + x in z + 1
         template<typename x> struct Foo {
           template<typename y> struct body {
             template<typename z> struct body2 {
               typedef typename Add<z,Succ<Zero> >::sum result;
             };
             typedef typename body2<typename Add<y,x>::sum>::result result;
           };
           typedef typename body<typename Add<x,x>::sum>::result result;
         };

        // 下面的类型构造子计算 Foo(x)/(x-1)
         template<typename x> struct Bar {
           typedef typename Foo<x>::result y;
           typedef typename Add<x,Neg<Succ<Zero> > >::sum d;
           typedef typename Div<y,d>::ratio result;
         };

            // 下面是一个讨编译器欢心的无意义定义。
            // 也可以说，它把一个“值”转换成相应的“类型”……
         template<typename TX>
         typename Bar<TX>::result bar(TX)
         {
           Bar<TX>::result type;
           return type;
         }
```

最后，下面的 main() 函数

```cpp
         int main (void) {
           Succ<Succ<Zero> > two;
           Succ<Zero> one;

           SHOWVAL( bar(two) );
           SHOWVAL( bar(add(two,one)) );
         }
```

打印出如下结果：

```
         The value of bar(two) is: 7
         The value of bar(add(two,one)) is: 5
```

== 输入/输出

这多少是个问题：用户输入以及与外部（即操作系统）环境的交互是个棘手的话题。许多程序设计语言的定义常常假定，所有必需的初始值在运算开始时就神奇地“出现”了。

不过，我们还是可以做点什么：

```cpp
            // 把一个自然数转换为“一进制”记法，即作用于类型构造子 Zero 的
            // 一串 Succ 类型构造子。
            // 这个函数把一个值转换成一个“类型”。
            // 在某种意义上，它相当于某些语言中
            // 的 getInt 函数……
         template<int N> struct Peanoizer {
           typedef Succ<typename Peanoizer<N-1>::result> result;
           result type;
         };
         struct Peanoizer<0> {
           typedef Zero result;
           result type;
         };

         int main(void) {
           SHOWVAL( Peanoizer<ARG1>().type );
           SHOWVAL( bar( Peanoizer<ARG1>().type ) );
         }
```

下面是编译（求值）上述代码的记录：

```
         g++ -DARG1=4 lambda-interp.cc -o lambda-interp
         ./lambda-interp
         The value of Peanoizer<ARG1>().type is: 4
         The value of bar( Peanoizer<ARG1>().type ) is: 4

         g++ -DARG1=1 lambda-interp.cc -o lambda-interp

         lambda-interp.cc: In instantiation of `Bar<Succ<Zero> >':
         lambda-interp.cc:316:   instantiated from here
         lambda-interp.cc:283: no type named `ratio' in
           `struct Div<Succ<Succ<Succ<Succ<Zero> > > >,Zero>'
         lambda-interp.cc: In function `int main()':
         lambda-interp.cc:316: no type named `result' in `struct Bar<Succ<Zero> >'
         lambda-interp.cc:355: confused by earlier errors, bailing out
```

它的意思基本上是说，4 除以 0 的结果具有未知的类型——除以零是类型错误。因此编译器拒绝编译这段代码。

在任何 lambda 演算器中，把输入项交给解释器去求值都是一个问题：必须跳出框框，引入某种操作系统接口。在我们的情形中，g++ 编译器本身就像一个 lambda 解释器：模板（即多态）类和函数扮演抽象的角色，模板实例化就是应用，类型推断等同于求值。因此，所有输入数据都必须交给编译器；编译器选项 `-D` 就是一种办法。

== 类型的算术与值的算术

前面“类型加法”一节中的 C++ 公式，#emph[看上去]与下面的 Haskell 代码相似：

```haskell
       data Integr = Zero | Succ Integr
            deriving Show
       add:: Integr -> Integr -> Integr
       add Zero y = y
       add (Succ x) y = Succ (add x y)
       add (Succ (Succ (Succ Zero))) (Succ (Succ Zero))
         ==> Succ (Succ (Succ (Succ (Succ Zero))))
```

然而，在 Haskell 代码中，`Zero` 和 `Succ` 是#emph[数据]构造子。`add` 的参数和结果都是同一类型 `Integr`。在 C++ 代码中，`Zero` 既是类型又是数据构造子。但 `Succ` 却是一个#emph[类型]，而不是数据构造子！`Add` 是一个类型算子：它接受两个#emph[类型]，产生另一个类型。因此，C++ #emph[编译器]对类型的操作，正如上面的 Haskell #emph[代码]对值的操作。

#table(
  columns: 2,
  [*值的算术* \ Haskell 代码], [*类型的算术* \ C++ 代码],
  [`Zero` 是类型为 `Intgr` 的零元数据构造子], [`Zero` 是类型为 `Zero`、kind 为 \* 的零元数据构造子],
  [`Succ` 是类型为 `Intgr -> Intgr` 的数据构造子], [`Succ` 是 kind 为 `* -> *` 的类型构造子],
  [`add` 是类型为 `Integr -> Integr -> Integr` 的函数], [`Add` 是 kind 为 `* x * -> *` 的类型函数],
)

值得注意的是，C++ 的算术类型与 Church 数何其相似。后者把整数表示为函数的反复应用。C++ 的算术类型则把整数表示为类型构造子的反复应用。

== 终极的静态类型系统

在反复出现的关于类型的争论中，一个吊诡之处是 Robert Harper 的论点：动态类型是静态类型的一个特例。本文试图展示另一个极端——终极精确的静态类型。有趣的是，在这个极端上，静态类型与动态类型又趋同了。本文给出了一个类型系统的例子，它让编译器能检测出表达式中潜在的除以零，并将其标记为类型错误。

一端是动态类型的语言。它们的（字节码）编译器简单而快速；几乎扔给它什么垃圾，它都乐呵呵地照单全收。这些语言的运行时本质上较慢，因为每个操作都必须先对其运算数做一系列检查：引用的变量确实已定义，div 运算的运算数确实是数，而且除数不为零。如果某个代码分支在某次运行中没有被执行，那么这个分支中的错误，不论多么严重或明显，都不会被报告。

上面勾勒的终极静态类型“语言”达到了另一个极端。现在运行时快速而平凡，因为它只是打印编译器已经确定的结果。另一方面，编译变得非常复杂。例如，为了确保所有除法运算中的除数都不为零，编译器基本上必须对除数表达式求值——实际上就是在编译时计算它们。一般而言，这样的求值可能很复杂，甚至可能不终止。

因此，极端的静态类型看上去与动态类型一模一样，只是编译阶段和运行阶段颠倒了。最优的做法似乎是在编译时做一部分计算（例如确保所有引用的变量都已声明，或者任何数值运算的运算数确实是数），而把更微妙的检查和其余的计算留到运行时。正如我们所知，中间立场是最有争议的立场。

== 参考文献

#link("https://okmij.org/ftp/c++-digest/lambda-interp.cc")[`lambda-interp.cc`]（`.cc`，10K） \
自成一体的源代码，含有类型重写系统的推理规则，并演示它们如何工作。

#link("https://okmij.org/ftp/c++-digest/Functional-Cpp.html")[Functional Style in C++: Closures, Late Binding, and Lambda Abstractions]（已收入本文集的《C++ 中的函数式风格：闭包、晚绑定和 lambda 抽象》）

#link("https://okmij.org/ftp/Haskell/number-parameterized-types.html")[Number-parameterized types and decimal type arithmetics]（已收入本文集的《以数为参数的类型》）

#link("https://okmij.org/ftp/Haskell/types.html#peano-arithm")[Class-parameterized classes, and the type-level logarithm]（已收入本文集的《拓展类型类》）

#link("https://okmij.org/ftp/Haskell/types.html")[Binary type arithmetic]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）

=== 来自其他存档

comp.lang.functional 新闻组 \
文章 Type arithmetics \[was: What type is map map...\]，发表于 2000 年 7 月 21 日（星期五）23:00:25 GMT

comp.lang.c++.moderated 新闻组 \
文章 C++ compiler as a term-rewriting engine，发表于 1999 年 10 月 4 日 00:00:00 GMT

comp.lang.functional 新闻组 \
文章 x/0 as a type error \[Extremely static typing\]，发表于 1999 年 10 月 3 日（星期日）01:28:43 GMT

本页汇编了 1999 年 10 月 3 日和 2000 年 7 月 21 日发在 comp.lang.functional 和 comp.lang.c++.moderated 上的两篇文章。
