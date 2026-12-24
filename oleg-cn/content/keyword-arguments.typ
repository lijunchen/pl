#import "../common.typ": *

= 实现关键字参数和默认参数：作为环境的参数表 <oleg-keyword-arguments>

#note[原文：#link("https://okmij.org/ftp/Scheme/keyword-arguments.txt")[Implementing keyword and default arguments, function's resource database]，1998 年 10 月 27 日发布在新闻组 comp.lang.dylan、comp.lang.clos、comp.lang.scheme 和 comp.functional 上；2005 年 2 月 4 日增补了对 Scheme 和 Haskell 中关键字参数的高级实现的引用。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#keyword-args")[Keyword arguments of C++ functions]（已收入本文集的《C++ 帖子选集》）。]

用位置参数调用函数时，它的参数表就是，嗯，一个表。在 Scheme 和 Perl 中，它的确是表；考虑到 stdarg/varargs 机制，在 C/C++ 中，它在某种程度上也是表。要允许关键字参数，参数表就应当变成关联表，或者说“字典”，供人在其中查找参数。有了这样的认识，就能在任何语言中实现关键字参数和默认参数。本文考察 Scheme、C++、Perl，还有一点 Haskell。

例如在 Scheme 中：

```scheme
; 两个关键字参数：'from 和 'to
(define (subtract . L)
    (let ((from (cond
                 ((assq 'from L) => cdr)
                 (else 0) ; from 的默认值
                 ))
          (to (cond
               ((assq 'to L) => cdr)
               (else 0)  ; to 的默认值
               )))
      (- from to)))

(subtract '(from . 10) '(to . 1))  ==> 9
(subtract '(from . 10))  ==> 10
(subtract '(to . 1))  ==> -1
(subtract)  ==> 0
(let ((x 10) (y 1))
    (subtract `(to . ,y) `(from . ,x)))   ==> 9
```

我承认，这种语法很笨拙，不过上面的片段模拟了关键字参数的全部性质。这种技术很容易推广到同时处理位置参数和关键字参数。用宏（语法特殊形式）可以把这些“关键字”参数打扮得更体面。顺便说一句，Gambit-C 本身就带有关键字参数，因此可以（像在 DSSSL 中那样）写

```scheme
(define (sub #!key (from 0) (to 0)) (- from to))
(sub)   ==> 0
(sub from: 10)  ==> 10
(sub to: 1)  ==> -1
(let ((x 10) (y 1)) (sub to: y from: x))  ==> 9
```

Gambit 的文档给出了更详尽的例子。

［2005 年 2 月增补］关于用于宏（以及一阶过程）的关键字参数，有一个符合 R5RS 的可移植实现，见 #link("https://okmij.org/ftp/Scheme/macros.html#keyword-args")（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。其中关键字的解析在宏展开时完成。

在 C++ 中实现关键字参数和默认参数，有两种选择：参数“字典”可以在运行时构造和查找，也可以在编译时构造和查找。第一种做法直截了当，相当简单，就是构造由

```cpp
char * key; int type_tag;
union { int int_value; double double_val; char * string_value;} value;
```

节点组成的关联表（或散列数组），函数再在这个“字典”中查找它需要的绑定。

“参数环境”的构造和查找，也可以完全在编译时完成：

```cpp
#include <iostream.h>

template<class Args> int sub(const Args& args)
{ return args.get_from() - args.get_to(); }

class Args_Positional {
  int from; int to;
public:
  Args_Positional(const int _from, const int _to)
    : from(_from), to(_to) {}
  int get_from(void) const { return from; }
  int get_to(void) const { return to; }
};

class Args_Keyed {
  int from; int to;
public:
  Args_Keyed(void)
    : from(0), to(0) {} // 默认值
  int get_from(void) const { return from; }
  int get_to(void) const { return to; }
  Args_Keyed& set_from(const int _from) { from = _from; return *this; }
  Args_Keyed& set_to(const int _to) { to = _to; return *this; }
};

main()
{
  cout << "Positional args: " << sub(Args_Positional(10,1)) << endl;
  cout << "Keyed args: " << sub(Args_Keyed().set_from(10)) << endl;
  cout << "Keyed args: " << sub(Args_Keyed().set_to(1).set_from(10)) << endl;
}
```

代码的输出正如预期：

```
Positional args: 9
Keyed args: 10
Keyed args: 9
```

运行时开销几乎不存在，因为聪明的编译器可以内联所有的代码。所以参数的查找的确是在编译时完成的。注意，如果函数 `sub()` 收到的 `Args` 类型的参数没有方法 `get_from()` 和 `get_to()`，编译时就会得到#emph[类型]错误。

这种技术在 Haskell 中同样管用。其实，Fudgets 已经大量使用了它。请允许我引用 Magnus Carlsson 和 Thomas Hallgren 那篇了不起的博士论文：

```haskell
myFudget = displayF setFont "fixed" >+<
buttonF (setFont "fixed" . setKeyEquiv([Meta],"q")) "Quit"
```

Haskell 的类型检查器确保定制器（`setFont`、`setBGColor` 等）适用于特定的 Fudget。这个特点非常出色。

［2005 年 2 月增补］Haskell 中关键字参数的真正的、强类型的、非常像 DSSSL 的实现，见 #link("https://okmij.org/ftp/Haskell/types.html#keyword-args")。这个实现使用了类型层面的反射。

在 Perl 中，传给子例程的参数全都装在一个列表里（子例程可以用 `@_` 来访问它）。把这个列表变成关联的，即变成散列，立刻就能使用关键字参数。Perl 函数的“新式”调用就是这么回事：

```perl
~> perl -e 'sub subtr { my %a = @_; my $from = $a{from} or 0;
       my $to = $a{to} or 0; $from - $to}
       print subtr (to=> 1, from=>10)'
```

打印 9。上面的代码还可以写得更简洁（尽管更晦涩）：

```perl
 ~> perl -e 'sub subtr { my %a = @_; ($a{from} or 0) - ($a{to} or 0)}
print subtr (to=> 1)'
```

前面说过，函数收到的一组参数构成一个字典，也就是一个绑定环境。下面的等价关系清楚地说明了这一点：

```scheme
((lambda (x y) (- x y)) 10 1)  <==> (let ((x 10) (y 1)) (- x y))
```

由此想到关键字参数的又一种实现：

```scheme
(define-macro (sub2 . bindings)
    `(let ((from 0) (to 0)) ; 默认值
       (let ,bindings (- from to))))

(sub2)   ==> 0
(sub2 (from 10))  ==> 10
(let ((x 10) (y 1)) (sub2 (to y) (from x)))   ==> 9
```

这个构造也许只有一时的理论意义。不过它大概比前面的 Scheme 实现更高效。

但愿本文的例子已经说明，参数“表”看起来、用起来都确实像一个环境，函数在其中查找它需要的参数。在上面的例子中，这个环境是平坦的，但也可以让它更有结构。函数可以接受一系列“参数环境”，对应于不同“一般性”层次或不同作用域的默认值和配置。如果在一个字典中查不到某个参数，就去试“下一个”环境。这与“基于委托”的面向对象系统惊人地相似。这个话题我可以没完没了地讲下去；其实我已经在一篇“论文”里讲过了：

#link("https://okmij.org/ftp/papers/Database_as-a_language.ps.gz")

这篇“Database as a (OO) language”最后不了了之。上面提到的多级默认值和配置的系统，已经在生产环境中实际使用：

#link("https://okmij.org/ftp/Scheme/Request-Language.html")（已收入本文集的《请求气象产品的一门委托语言及其解释方案》）
