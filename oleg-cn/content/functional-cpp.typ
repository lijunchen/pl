#import "../common.typ": *

= C++ 中的函数式风格：闭包、晚绑定和 lambda 抽象 <oleg-functional-cpp>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/Functional-Cpp.html")[Functional Style in C++: Closures, Late Binding, and Lambda Abstractions]，作者最后更新于 1999 年 2 月 4 日。]

1998 年#link("http://www.cs.luc.edu/icfp/")[国际函数式程序设计会议]（ICFP'98）上的海报展示 \
马里兰州巴尔的摩，Mt. Washington 会议中心，1998 年 9 月 27–29 日

== 闭合一个函数对象

下面这段代码取自 LinAlg（见文末参考文献）的验证代码，演示了函数对象 `TestUnit` 的声明和应用。这个函数对象带着一个私有的词法环境——变量 `is_unit`，对象的状态就保存在里面。这个变量以只读方式导出。

```cpp
     static void test_special_creation(const int dim)
     {
       class TestUnit : public ConstElementAction
       {
         bool is_unit;
         void operation(const REAL element)
           { if( is_unit ) is_unit = i==j ? element == 1.0 : element == 0; }
         public: TestUnit(void) : is_unit(true) {}
         bool is_indeed_unit(void) const { return is_unit; }
       };

       Matrix m(dim,dim);
       {
         TestUnit test_unit;
         m.apply(test_unit);
         assert( !test_unit.is_indeed_unit() );
       }

       Matrix m2 = unit(m);
       {
         TestUnit test_unit;
         m2.apply(test_unit);
         assert( test_unit.is_indeed_unit() );
       }
     }
```

=== 再举一例

一个 HTTP 事务器：这是一个高阶函数，它的两个参数都是闭包，一个发送请求，一个消费应答。

```cpp
     bool VNodeDir::open(const int open_flags)
     {
       assert( !q_in_use() );
       HTTPTransaction http_trans(
         VFSNameParser::vfs_name_to_httpfs(get_name()));
       if( http_trans.perform_transaction(
             RequestContent_IfModif(
                RequestContent::GET,get_last_checked()),
             CacheLoad(*this))
           != HTTPTransaction::OK )
         return Logger() << "transaction failed",
                errno=EIO, invalidate(), false;
       else
         return VNode::open(open_flags);
     }
```

名字首字母大写的那些“函数”都是#emph[构造函数]。上面这段代码只有三条语句。

=== C++ 中的“闭包”

C++ 允许在另一个函数之内、在局部作用域中定义函数对象（闭包）。函数对象可以带着自己的私有环境。这个私有环境能够捕获局部环境的一部分，也就是外围函数中定义的变量；捕获的不仅可以是这些变量的值，还可以是它们的位置。另一方面，函数对象可以逐个变量地决定，把私有环境中的哪些变量开放给外界读或写。在局部作用域中声明的函数对象就相当于一个嵌套函数。局部函数对象的所有非虚方法都内联编译。

LinAlg 的验证代码里还有许多闭包的例子。

=== Iteratee

闭合的函数对象很适合充当 #emph[iteratee]，传给#emph[自然迭代器]。STL 的迭代器其实更应该叫作访问器；与之不同，自然迭代器既安全#emph[又]高效。它免去了在 iteratee 里维护状态、并确保这个状态始终有效的开销。

```cpp
     Matrix m(-1,rsize-2,2,csize+1);
     struct filler : public ElementWiseAction {
        double counter; const double incr;
        void operator () (REAL& element)
            { element = counter; counter += incr; }
        filler(const double _init_val,const double _incr) :
             counter(_init_val), incr(_incr) {}
     };
     to_every(m).apply(filler(pattern,incr));
     assert( of_every(m).max_abs() ==
             pattern + incr*(m.q_no_elems()-1) );
```

== 晚绑定

晚绑定最典型的例子是

```cpp
     Matrix haar = haar_matrix(5);
```

注意：`haar_matrix` 是个#emph[类]。`haar_matrix(5)` #emph[看上去]也许像一次普通的函数调用，得出一个矩阵；其实它既不分配矩阵，也不返回矩阵。`haar_matrix()` 做出的是一个#emph[许诺]——一个只有几个字节长的对象。一个专门的 Matrix 构造函数 `Matrix::Matrix(const LazyMatrix& recipe)` 就在需要矩阵的地方把矩阵 `haar` 造出来。

这种惰性构造既安全又高效，#emph[#strong[既]不用引用计数，也不用深复制]。

注意，配方（recipe）必须捕获所需的环境。

=== 惰性的例子

```cpp
     SVD svd(A);
     Vector x = SVD_inv_mult(svd,b); // Ax=b 的解

     Matrix A = zero(B);
     Matrix C = unit(B);
     Matrix D = transposed(B);
     A = unit(B);
     D = inverse(B);

     Matrix haar = haar_matrix(5);
     Matrix unitm = unit(haar);
     Matrix haar_t = transposed(haar);
     Matrix hht = haar * haar_t;

     verify_matrix_identity(m * morig,unit(m));
```

最后一个例子里，两个参数都是许诺，在传参时兑现。

上面所有的例子里，每个操作都是#emph[就地]完成的，#emph[没有临时对象]，也#emph[没有深复制]：在哪里消费，就在哪里生产。

== #emph[Lambda] 表达式

下面这段代码不言自明：

```cpp
     main(void)
     {
       printf("\n\n\t\tTesting Brent's root finder\n\n");

       MakeTestFunction("x^3 - 2*x - 5, from the Forsythe book",
         Lambda((const double x),double,
           return (sqr(x)-2)*x - 5))().
         run(2.0,3.0,2.0945514815);

       MakeTestFunction("cos(x)-x",
         Lambda((const double x),double,
           return cos(x)-x)) fcos;
       fcos.run(2.0,3.0);

       MakeTestFunction("HUMPS function Matlab:Demos:zerodemo.m",
         Lambda((const double x),double,
           return 1/(sqr(x-0.3) + .01) + 1/(sqr(x-0.9) + .04) - 6))
       ().run(0.4,1.6,1.29954968);
     }
```

上面的 `Lambda` 看起来就像 `(lambda (x) ...)`。不仅如此，它们的行为也和#emph[真正的]抽象一样：`Lambda()` 确实创建了一个匿名函数——函数对象，随后把它传给测试驱动程序。

上面的代码完全符合 C++ 标准。用普通的、未经改装的 C++ 编译器（gcc 2.8.1 和 Visual C++ 5.0）编译，连一条警告都没有。

=== 实现

```cpp
     class ATestFunction : public UnivariateFunctor
     {
     protected:
       int counter;   // 统计函数被调用的次数

       const char * const title;
     public:
       ATestFunction(const char _title [])
        : counter(0), title(_title) {}
       double run(const double a, const double b);
       double run(const double a, const double b,
                  const double expected_root);
     };

     #define XY(X,Y) X##Y
     #define MakeNameXY(FX,LINE) XY(FX,LINE)
     #define MakeName(FX) MakeNameXY(FX,__LINE__)


     #define Lambda(args,ret_type,body) \
     class MakeName(__Lambda___) { \
       public: ret_type operator() args { body; } }


     #define MakeTestFunction(title,abstraction) \
     class MakeName(TestFunction): public ATestFunction\
     { abstraction lambda;                   \
     public: double operator() (const double x) \
           { counter++; return lambda(x); } \
       MakeName(TestFunction)(void) : ATestFunction(title) {}  \
     }; MakeName(TestFunction)

                        // 运行一项测试
     double ATestFunction::run(const double a, const double b)
     {
       counter = 0;
       const double root = zeroin(a,b,*this);
       printf("\nFor function %s,\nthe root over [%g,%g] is\t%.9e\n",
              title,a,b,root);
       printf("The function value at the root \t%.4e\n"
              "Total iterations\t\t%d\n",(*this)(root), counter);
       return root;
     }
```

== 参考文献

#link("https://okmij.org/ftp/papers/CPPLambda.ps.gz")[本次展示的一页摘要]（`.ps.gz`，6K）

#link("https://okmij.org/ftp/cpp-digest/Lambda-CPP-more.html")[Lambda abstractions in C++ vs. Scheme]（已收入本文集的《C++ 与 Scheme 中的 lambda 抽象之比较》） \
又举了四个例子，说明 C++ 中的 lambda 表达式、闭包和柯里化。

`LinAlg`：一个数值数学类库 \
#link("https://okmij.org/ftp/NumMath.html")[NumMath.html]（已收入本文集的《数值数学与科学计算》）

软件开发能不能超越#emph[微软]的风格？ \
#link("https://okmij.org/ftp/cpp-digest/MacHack96/")[MacHack96/]
