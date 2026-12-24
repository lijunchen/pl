#import "../common.typ": *

= 怎样用 syntax-rules 写出 symbol? <oleg-macro-symbol-p>

#note[原文：#link("https://okmij.org/ftp/Scheme/macro-symbol-p.txt")[How to write symbol? with syntax-rules]，2003 年 9 月 30 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#macro-symbol-p")[How to write symbol? with syntax-rules]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

本文的 `syntax-rules` 宏谓词，可以应用于#emph[任何]表达式，可靠地判定它是不是符号，而不是序对、向量、字面字符串、字面数等等。这样的谓词居然存在，本身就出人意料、有悖直觉。为完整起见，也便于参考，我们还给出两个判断标识符是否相同的宏谓词：`id-eq??` 和 `id-eqv??`。

众所周知，`syntax-rules` 的表达力有限。例如，很容易写一个低级宏，说出其参数的字面类型，即参数是符号（标识符）、字面字符串、字面字符还是字面数：

```scheme
        (define-macro (typeof x)
           (cond
             ((integer? x) "an integer")
             ((symbol? x)  "a symbol/identifier")
             ((pair? x)    "a pair")
             ((string? x)  "a string")))

(typeof "str") ==> "a string"
(typeof xxx)   ==> "a symbol/identifier"
```

用 `syntax-case` 也能写出类似的判别器。`syntax-case` 宏系统专门为此提供了“守卫”：

```scheme
        (define-syntax typeof
          (lambda (x)
           (syntax-case x ()
             ((typeof x) (integer? (syntax-object->datum #'x)) "an integer")
             ((typeof x) (identifier? #'x) "an identifier")
             ((typeof x) (pair? (syntax-object->datum #'x)) "a pair")
             ((typeof x) (string? (syntax-object->datum #'x)) "a string"))))


(typeof "str")   ==> "a string"
(typeof 1)       ==> "an integer"
(typeof typeof)  ==> "an identifier"
```

后一个例子能在 Petite Chez Scheme 上运行。

`syntax-rules` 能够判定某些参数的字面类型：序对、向量、空表、布尔值：

```scheme
(define-syntax typeof
  (syntax-rules ()
    ((typeof (x . y)) "a pair")
    ((typeof #(x ...)) "a vector")
    ((typeof #f)  "a boolean")
    ((typeof #t)  "a boolean")
    ))
```

用 `syntax-rules` 还可以测试参数是不是#emph[某个特定的]数、#emph[某个特定的]字符或#emph[某个特定的]字符串，但不能判定参数是不是#emph[一个]字符串或#emph[一个]整数。

很长时间以来，我一直以为无法用 `syntax-rules` 测试参数是不是#emph[一个]符号。具体说来，我想要库函数 `symbol?` 在宏展开时的等价物。为避免与库函数混淆，我们把这个宏叫作 `symbol??`。它应当接受三个参数：任意的语法形式，以及两个 continuation，即 `kt` 和 `kf`。当且仅当第一个参数是符号时，宏 `symbol??` 展开成 `kt`；如果参数是符号以外的#emph[任何]东西，宏就展开成 `kf`。我一直相信，用 `syntax-rules` 不可能写出这样的宏 `symbol??`，直到大约一个月前，我把它写了出来。

```scheme
(define-syntax symbol??
  (syntax-rules ()
    ((symbol?? (x . y) kt kf) kf)       ; 是序对，不是符号
    ((symbol?? #(x ...) kt kf) kf)      ; 是向量，不是符号
    ((symbol?? maybe-symbol kt kf)
      (let-syntax
        ((test
           (syntax-rules ()
             ((test maybe-symbol t f) t)
             ((test x t f) f))))
        (test abracadabra kt kf)))))
```

这个宏基于如下观察：如果形式 F 是标识符，而 `syntax-rules` 的模式 P 不是字面标识符，那么当且仅当 P 是标识符（符号）时，P 才能匹配 F。这个宏的最终形式吸收了 Al Petrofsky 的一项改进。

作为额外的收获，下面两个宏 `id-eq??` 和 `id-eqv??` 测试标识符是否等价。两个宏都接受两个标识符和两个 continuation，即 `kt` 和 `kf`。如果两个标识符等价，宏展开成 `kt`，否则展开成 `kf`。

```scheme
(define-syntax id-eq??
  (syntax-rules ()
    ((id-eq?? id b kt kf)
      (let-syntax
        ((id (syntax-rules ()
               ((id) kf)))
         (ok (syntax-rules ()
               ((ok) kt))))
        (let-syntax
          ((test (syntax-rules ()
                   ((_ b) (id)))))
          (test ok))))))

(define-syntax id-eqv??
  (syntax-rules ()
    ((id-eqv?? a b kt kf)
      (let-syntax
        ((test (syntax-rules (a)
              ((test a) kt)
              ((test x) kf))))
        (test b)))))
```

对于宏 `id-eq??`，当且仅当两个标识符颜色相同，或者换句话说，是同一个标识符的两次出现时，它们才等价。也就是说，两个标识符在宏展开时必须可以互换。这是最严格的等价概念。对于宏 `id-eqv??`，两个标识符只要指称同一个绑定（或者都未绑定而且拼写相同）就是等价的。因此，即使两个标识符颜色不同，宏 `id-eqv??` 也可能认为它们等价。最后两个测试用例显示了两者的区别。

== 附录 A：symbol?? 的测试用例

这些测试用例在 SCM、Petite Chez Scheme、Scheme48 和 Bigloo 上试过。

```scheme
(display (symbol?? a 'yes #f))
(newline)
(display (symbol?? 34 'yes #f))
(newline)
(display (symbol?? #xff 'yes #f))
(newline)
(display (symbol?? () 'yes #f))
(newline)
(display (symbol?? quote 'yes #f))
(newline)
(symbol?? display (display 'yes) (display #f))
(newline)
(symbol?? (x x x x) (display 'yes) (display #f))
(newline)
(symbol?? (() . 1) (display 'yes) (display #f))
(newline)
(symbol?? (x ... x) (display 'yes) (display #f))
(newline)
(display (symbol?? x '... #f))
(newline)
(let ((yes 'yes) (no 'no))
  (display (symbol?? yes yes no))
  (newline))
```

== 附录 B：id-eq?? 和 id-eqv?? 的测试用例

```scheme
(display "id-eq??") (newline)

(display (id-eq?? foo foo 'yes #f))
(newline)
(display (id-eq?? foo bar 'yes #f))
(newline)

(let ((foo 'yes))
  (display (id-eq?? foo foo foo #f)))
(newline)

(display "id-eqv??") (newline)
(display (id-eqv?? foo foo 'yes #f))
(newline)
(display (id-eqv?? foo bar 'yes #f))
(newline)

(let ((foo 'yes))
  (display (id-eqv?? foo foo foo #f)))
(newline)

(define-syntax mfoo
  (syntax-rules ()
    ((mfoo tester a)
      (tester foo a 'yes 'no))))

; 预期答案：(id-eq??:  no no)
(display
  (list "id-eq??: "
    (mfoo id-eq?? foo)
    (let ((foo 1)) (mfoo id-eq?? foo))))
(newline)

; 预期答案：(id-eqv??:  yes no)
(display
  (list "id-eqv??: "
    (mfoo id-eqv?? foo)
    (let ((foo 1)) (mfoo id-eqv?? foo))))
(newline)
```
