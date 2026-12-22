#import "../common.typ": *

= C++ 与 Scheme 中的 lambda 抽象之比较 <oleg-lambda-cpp>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/Lambda-CPP-more.html")[Lambda abstractions in C++ vs. Scheme]，作者最后更新于 2004 年 9 月 5 日。]

本文拿 C++ 中的 lambda 抽象同传统函数式语言（如 Scheme）中的 lambda 抽象作比较。本文试图说明，C++ 中的“可应用的值”不仅看上去和函数式语言中的同类相像，#emph[意义]上也是一样的。柯里化也是如此。本文并不想证明 C++ 和 Scheme 是一回事——它们显然不是。然而两者的 lambda 表达式相似的广度和深度，简直不可思议。依我愚见，C++ 的函数式一面并不是这门语言广为宣传的特性。

本文于 1999 年 1 月 24 日（星期日）23:19:27 GMT 发表在 comp.lang.scheme、comp.lang.functional、comp.lang.lisp、comp.lang.c++.moderated 新闻组上。

- 例子
  + 简单的 lambda 表达式
  + 递归的 lambda 表达式
  + 高阶函数
  + 柯里化
  + 柯里化与折叠
- 致谢
- 文章的帖头

== 1. 简单的 lambda 表达式

在 Scheme 中：

```scheme
     (define foo (lambda (a b) (+ a b)))
```

lambda 表达式求值后，得出一个过程类型的值。`define` 形式把这个值绑定到标识符 `foo`。对表达式

```scheme
     (foo 1 2)
```

求值时，先查出绑定到这个标识符的过程值，再应用它。

在 C++ 中，完全相同的意思表达为

```cpp
     Lambda((int a, int b), int, return a+b) foo;
```

其中

```cpp
     #define Lambda(args,ret_type,body) \
     class MakeName(__Lambda___) { \
     public: ret_type operator() args { body; } }
```

Lambda 构造创建了一个过程类型（类）。实例化操作——在普通的 C 中叫作“声明”——把这个可应用的类型“绑定”到实例 `foo`。反过来说更顺耳些：`foo` 绑定到一个过程类型的值。或者说，`foo` 实例化为某个类的对象，而这个类实现了可调用的接口。

编译器处理应用

```cpp
     cout << "foo(1,2) is " << foo(1,2) << endl;
```

时，查出 `foo` 的类型，找到那个过程类，调用相应的方法。Scheme 和 C++ 这两个表达式几乎完全相似，主要的差别在于值和绑定是在编译时还是在运行时查找的。做优化的 Scheme 编译器连这个差别也模糊了。

== 2. 递归的 lambda 表达式

```scheme
     (define fact (lambda (n) (if (not (positive? n)) 1
                                  (* n (fact (- n 1))))))
```

注意，lambda 表达式本身求值（得出过程值）的时候，其中提到的标识符 `fact` 还没有绑定到任何东西。绑定要等到后来，`define` 用上得出的过程值时才发生。但这并不成问题：这时 lambda 表达式还没有被应用，只是被“编译”了。等到真正需要 `fact` 的值时，它肯定已经绑定好了。

在 C++ 中，

```cpp
    Lambda((int n),int,
           if( n <= 0 ) return 1; else return n * (*this)(n-1))
    fact;
```

上面的表达式利用了这样一个事实：在方法体内可以用 `this` 指称“当前对象”。它利用的是与上面的 Scheme 表达式同一种“查找延迟”。编译方法体的时候，还没有“当前对象”：`this` 只是#emph[潜在地绑定]着。稍后编译器看到方法的应用时，就知道这个方法应用在哪个对象上了。

== 3. 高阶函数

这个例子有意不那么像玩具——但愿也更正经些。它用一个缓存来加快第 n 个 Fibonacci 数的计算。

```scheme
     (define (print-every-other n proc) ; 一个高阶函数
        (display (proc 1))
        (do ((i 3 (+ 2 i))) ((> i n) (newline))
           (display " ") (display (proc i))))

     (print-every-other 11
        (letrec ((n 0) (fib-n 0) (n-1 0) (fib-n-1 0)
           (fib (lambda (x)
              (cond
                 ((= 1 x) 1)
                 ((= 2 x) 1)
                 ((= n x) fib-n)
                 ((= n-1 x) fib-n-1)
                 ((= (+ n 1) x) (do-cache n x fib-n (+ fib-n fib-n-1)))
                 (else
                    (let* ((x-1 (- x 1)) (v-1 (fib x-1)))
                       (do-cache x-1 x v-1 (+ v-1 (fib (- x 2)))))))))
           (do-cache
              (lambda (x-1 x v-1 v)
                 (if (> x n)
                    (begin
                       (set! n x) (set! fib-n v)
                       (set! n-1 x-1) (set! fib-n-1 v-1)))
                       v)))
           fib))
1 2 5 13 34 89
```

这段代码每隔一个打印一个 Fibonacci 数。缓存先前的结果确实能加快计算。

等价的 C++ 代码如下：

```cpp
     template<class T> struct pair { T fst, snd; };

     typedef Lambda((int x),
       struct xv: public pair<int>
            { xv(void) { fst=0; snd=0; }
              xv(const int a, const int b) { fst = a; snd = b; }};
       pair<xv> cache;
       int do_cache(const xv prev, const xv curr)
       {
         if( curr.fst > cache.snd.fst )
           { cache.fst = prev; cache.snd = curr; }
         return curr.snd;
       }
       int,
       if( x == 1 ) return 1;
       if( x == 2 ) return 1;
       if( x == cache.fst.fst ) return cache.fst.snd;
       if( x == cache.snd.fst ) return cache.snd.snd;
       if( x == (cache.snd.fst + 1) )
         return do_cache(cache.snd, xv(x,cache.fst.snd + cache.snd.snd));
       const int vp = (*this)(x-1);
       return do_cache(xv(x-1,vp), xv(x,vp+(*this)(x-2)))
     )
     fib;

     template<class T> void print_every_other(const int n)
     {
       T closure;
       cout << closure(1);
       for(register int i=3; i<=n; i+=2)
         cout << " " << closure(i);
       cout << endl;
     }

     main() {
       print_every_other<fib>(11);
     }
```

请注意 Scheme 代码和 C++ 代码在#emph[语义]上有多么接近。传给 Scheme 的 `print-every-other` 的是一个过程值，它在这个二阶函数里绑定到 `proc`。传给 C++ 的 `print_every_other` 的是一个过程类型，它在这个二阶过程里实例化，随后就可以应用。注意，`fib` 这个过程类型确实是一个闭包。

== 4. 柯里化

先看 C++ 代码：

```cpp
     static void test_currying(void)
     {
       cout << "Currying 1: " << curry_add(1) << endl;
       cout << "Currying 1+2: " << curry_add(1)(2) << endl;
       cout << "Currying 1+2+4: " << curry_add(1)(2)(4) << endl;
       cout << "Currying 1.1: " << curry_add(1.1) << endl;
       cout << "Currying 1.1+0.5: " << curry_add(1.1)(0.5) << endl;
       cout << "Currying 1.1+0.5-1.0: " << curry_add(1.1)(0.5)(-1.0) << endl;
     }
```

`curry_add` 可以一次又一次地调用下去，上面的例子应用三次就停了。

这里

```cpp
     template<class T> class Curry_add
     {
       T a;
     public:
       Curry_add(const T _a) : a(_a) {}
       Curry_add<T> operator () (const T b) const { return a + b; }
       operator T (void) const { return a; }
     };
     template<class T> Curry_add<T> curry_add(const T a) { return a; }
```

英国诺丁汉大学的 Pablo Nogueira 提出了下面这个更清楚的变体，把对构造函数 `CurryAdd<T>(x)` 的调用写得明明白白：

```cpp
     template<typename T>
     class CurryAdd {
       T a;
     public:
       CurryAdd(const T a) { this->a = a; }
       CurryAdd<T> operator() (const T b) { return CurryAdd<T>(a + b); }
       operator T(void) { return a; }
     };

     template<typename T>
     CurryAdd<T> cadd(const T a) { return CurryAdd<T>(a); }

     main() {
       cout << cadd(1)        << endl;
       cout << cadd(1)(2)     << endl;
       cout << cadd(1)(2)(3)  << endl;
       cout << cadd(3.4)(4.5) << endl;
       cout << cadd(1)(3.5)   << endl;  // 小心！
     }
```

表达式 `cout << cadd(1)(2)(3)` 应当这样理解：先调用构造函数，传给它参数 `1`，构造出一个 `CurryAdd<int>` 类的对象；再在得到的对象上调用方法 `CurryAdd<int> operator()`，传给它参数 `2`。这样得到另一个 `CurryAdd<int>` 类的对象，可以再对它应用 `operator()`，参数为 `3`。这样的应用想做多少次都行。最终结果交给操作符 `<<` 时，`<<` 会促使转换方法 `CurryAdd<int>::int(void)` 得到应用，得出要打印的整数。

在 Scheme 中，

```scheme
     (define (curry-add x) (lambda p (if (null? p) x
                                         (curry-add (+ x (car p))))))
     ((curry-add 5))  ==> 5
     (((curry-add 5) 7))  ==> 12
     ((((curry-add 5) 7) -1)) ==> 11
```

这个函数的类型可以非形式地表示为

```
    type Curry_add = Curry_add -> Message_app -> (Int -> Object) \/
                         Curry_add -> Message_conv -> Int
```

其中的并 `\/` 模拟重载，由消息标签解析重载。这是一个等价递归（equi-recursive，又称“无穷”）类型，这在面向对象系统中很典型。

原来，同样的技术可以用来在 Haskell 中实现#link("https://okmij.org/ftp/Haskell/polyvariadic.html")[参数个数可变（类型各异）的函数]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）。

其实 C++ 里本来就内置了柯里化。把下面这个 C 的多参数应用

```c
     printf("%s%d%c\n","passing many arguments: ",4,'!');
```

和等价的 C++ 代码比较一下：

```cpp
     cout << "passing many arguments: " << 4 << '!' << endl;
```

只要把 `operator <<` 读作#emph[中缀的 apply] 就行了。

== 5. 柯里化与折叠

埃因霍温理工大学的 Bas van der Linden 于 2003 年 8 月 18 日热心地贡献了下面这个有意思的例子，演示更高级的柯里化和折叠。在他的例子里，逗号操作符真正起到了中缀 `apply` 的作用。

```cpp
     #include <iostream>

     #define define(name,op) \
        template<class T> class __Curry_ ## name { T a; public: \
                __Curry_ ## name( const T& a ) : a(a) {} \
                __Curry_ ## name operator,( const T& b ) { return (op); } \
                operator T() const { return a; } \
        }; \
        struct { template<class T> __Curry_ ## name <T> \
         operator,( const T& a ) { return a; } } name;

     struct {
        template<class T>
        void operator,( const T& a ) { std::cout << a << std::endl; }
     } display;

     define(max, a > b ? a : b );
     define(sum, a + b );

     int main( void ) {
        (display, ((((max , 2.0), 3.0), 4.0), 5.0) );
        (display, ((((max , 3.0 ), 6.2), -4.0), 5.2) );

        (display, ((((sum , 2.0), 3.0), 4.0), 5.0) );
        (display, ((((sum , 3.0 ), 6.2), -4.0), 5.2) );

        return 0;
     }
```

Bas van der Linden 模拟的是 `foldl1`。可与之相比的 Scheme 代码是

```scheme
     (define (foldf fn)
       (define (ffn arg1)
         (lambda opt-arg
           (if (null? opt-arg) arg1
               (ffn (fn (car opt-arg) arg1)))))
       ffn)

     (define maxf (foldf max))
     (define sumf (foldf +))

     (display (((((maxf 2) 3) 4) 5)))      (newline)
     (display (((((maxf 3) 6.2) -4) 5.2))) (newline)

     (display (((((sumf 2) 3) 4) 5)))      (newline)
     (display (((((sumf 3) 6.2) -4) 5.2))) (newline)
```

== 完整代码

#link("https://okmij.org/ftp/cpp-digest/lambda.cc")[lambda.cc] \
本文完整的 C++ 代码。用 gcc 3.2、gcc 2.95.3、gcc 2.8.1、gcc 2.7.2.1 和 Visual C++ 5.0 都能编译。

#link("https://okmij.org/ftp/cpp-digest/Functional-Cpp.html")[Functional Style in C++: Closures, Late Binding, and Lambda Abstractions]（已收入本文集的《C++ 中的函数式风格：闭包、晚绑定和 lambda 抽象》） \
1998 年国际函数式程序设计会议（ICFP'98）上的海报展示

== 致谢

Andy Gaynor 问对了问题。本文不过是作答而已。

=== 文章的帖头

```
From oleg Sun Jan 24 15:17:31 1999
Subject: Lambda abstractions in C++ vs. Scheme
Date: Sun, 24 Jan 1999 23:19:27 GMT
Keywords: currying, closure, stream, lambda abstraction, recursion, C++, Scheme
Newsgroups: comp.lang.scheme,comp.lang.functional,comp.lang.lisp,comp.lang.c++.moderated
Organization: Deja News - The Leader in Internet Discussion
Summary: C++ as a functional language
X-Article-Creation-Date: Sun Jan 24 23:19:27 1999 GMT
```
