#import "../common.typ": *

= 自引用的值，以及严格语言与非严格语言的表达力 <oleg-functional-selfref>

#note[原文：#link("https://okmij.org/ftp/Computation/functional-selfref.txt")[Self-referential values and expressiveness of strict vs. non-strict languages]，2000 年 2 月 14 日发布在新闻组 comp.lang.scheme 和 comp.lang.functional 上，后来根据跟帖作了更新。索引页条目见 #link("https://okmij.org/ftp/Computation/#selfref-functional")[Self-referential values and back pointers in strict and lazy pure functional languages]（已收入本文集的《程序设计与计算》）。]

（提要：在纯函数式语言中，只有非严格的语言才能表达自引用的值。）

有些类型完全可以由其构造子（即生成函数）来确定。ML 或 Haskell 中只有一个数据构造子的代数类型肯定如此，许多语言中的不可变类型和 Scheme 中的某些类型也是如此。例如，把函数 `string` 应用于适当的参数，就能生成任何一个可能的字符串。

向量和表的情形要复杂一些。看下面这个值：

```scheme
(define (make-vc)
    (let ((v (vector 0 1)))
      (vector-set! v 0 v)
      v))
(define vc (make-vc))
(vector? vc) ==> #t
(vector-ref (vector-ref (vector-ref vc 0) 0) 1)  ==> 1
```

`vc` 是一个向量（最好别去打印它）。显然，无论怎样应用函数 `vector`，都产生不了 `vc`。这是因为 Scheme 是严格语言：总要先求出所有参数表达式的值，才计算函数的结果。所以，参数表达式不可能引用它所参与的那次函数调用的结果。

不过，惰性计算可以帮忙。设想有这样一个 Scheme 实现，其中需要用到值的原语会隐式地对参数做 `force`。R5RS 明确允许这种行为。于是可以写：

```scheme
(define (make-lvc)
  (vector (delay (make-lvc)) 1))
(define lvc (make-lvc))
(vector? lvc) ==> #t
(vector-ref (vector-ref (vector-ref lvc 0) 0) 1) ==> 1
```

向量 `lvc` 是真正的向量，在功能上等价于上面的 `vc`。注意，`lvc` 是向量构造子的一次应用产生的。可见，现在函数 `vector` 能够构造任何可能的向量值了，连自引用的也不例外。而 `make-lvc` 的体是纯函数式的表达式。

附言：惰性地构造自引用向量还有另一种办法。我们可以不推迟参数表达式，而是推迟构造本身。

```scheme
(define lvc1 (delay (vector lvc1 1)))
(vector-ref (vector-ref (vector-ref lvc1 0) 0) 1) ==> 1
```

等价的 Haskell 代码是：

```haskell
data SRPair a = SRpair (SRPair a) a
srl = SRpair srl 1

pfst :: SRPair a -> SRPair a
pfst (SRpair x _) = x
psnd :: SRPair a -> a
psnd (SRpair _ y) = y

psnd (pfst (pfst srl)) ==> 1
```
