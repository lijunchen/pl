#import "../common.typ": *

= 用 syntax-rules 写成的 assert 宏 <oleg-assert-syntax-rule>

#note[原文：#link("https://okmij.org/ftp/Scheme/assert-syntax-rule.txt")[A good assert macro, now as a syntax-rule]，2003 年 10 月 14 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#macro-symbol-p")[How to write symbol? with syntax-rules]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

2001 年 9 月，本新闻组上有一篇文章介绍了一个好用的 `assert` 宏（已收入本文集的《一个好用的 assert 宏》）。它的特别之处在于报告能力：断言失败时打印的消息，除其他内容外，还会显示断言条件中出现的、令人感兴趣的变量的绑定；程序员也可以指定当时要打印的任何字符串或其他表达式。失败之后进入 REPL 或调试器，看起来也许是信息最丰富的办法，但它过于笨重，妨碍自动（回归）测试，而且依赖于平台。那篇文章中的 `assert` 宏则信息丰富、轻便，而且就低级宏所能做到的而言，也是可移植的。

#link("https://okmij.org/ftp/Scheme/util.html#assert")（已收入本文集的《Scheme 实用函数》）

本文宣布，这个好用的 `assert` 宏已经用 `syntax-rules` 实现了（以前曾断言这不可能）。这样，`assert` 宏就能在 Petite Chez Scheme、Scheme48、SCM -r5 和其他 R5RS Scheme 系统上运行。用 `syntax-rules` 实现，大大提高了这个特殊形式的可移植性。

2001 年 9 月那篇文章的大部分内容仍然适用，特别是对各种系统中断言检查的讨论，以及实现细节。`assert` 宏的功能没有改变，语法、说明和例子都与那篇文章相同。#footnote[译注　原文在这里全文重复了 2001 年那篇文章中的语法说明和例子，此处从略。]

`assert` 宏能判定 `n` 是令人感兴趣的变量，并打印它的绑定。有了这个绑定，再加上出问题的表达式的文本，失败的原因就一目了然。

`assert` 在回归测试中尤其有用。SSAX XML 解析器的代码中有大量内建的回归测试，形式都是

```scheme
(let ((expected expected-result)
      (computed (computation)))
   (assert (equal? expected computed)))
```

如果预期结果与计算结果不同，`assert` 宏会把两者都打印出来。在开发 SSAX 的过程中，这种行为大有用处。

旧文声称，`assert` 宏必须用低级（又名 Lisp 式）宏来实现：“要确定令人感兴趣的变量的集合，就需要检查形式中的一个对象是不是#emph[一个]标识符。R5RS 宏做不到这一点。”最近发现的 `syntax-rules` 宏 `symbol??`（已收入本文集的《怎样用 syntax-rules 写出 symbol?》）彻底改变了这种局面。

新的实现见附录，其中包括几个通用的 `syntax-rules` 宏的代码，如 `id-memv??`、`symbol??` 和 `k!reverse`。我们自始至终都依靠轻量级的 CPS `syntax-rules` 宏。

`syntax-rules` 版的 `assert` 是 SCM 标准前置文件的一部分，该文件现在只使用 `syntax-rules`：

#link("https://okmij.org/ftp/Scheme/lib/myenv-scm.scm")

相应的验证代码是

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")

该目录中的 Makefile 说明了怎样运行测试。所有测试（包括 SSAX 的）都通过了。SSAX 的代码中有一个宏 `run-test`，它支持用 `'"Aa"` 这种记法来表示可移植的、区分大小写的符号。这个宏现在也用 `syntax-rules` 实现了，不过那是另一篇文章的主题。

== 附录：syntax-rules 版 assert 的实现

它在 SCM 5d6、Scheme48 和 Petite Chez Scheme 上测试过。对后两个系统，可能需要调整对函数 `error` 的调用，以适应该函数在不同平台上的接口。

```scheme
; 常用的 syntax-rules 宏

; 宏展开时的 symbol? 谓词
;       symbol?? FORM KT KF
; FORM 是任意的形式或数据
; 如果 FORM 是符号（标识符），展开成 KT，否则展开成 KF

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

; 宏展开时用于标识符的 memv 函数
;       id-memv?? FORM (ID ...) KT KF
; FORM 是任意的形式或数据，ID 是标识符。
; 如果 FORM 是标识符，并且在第二个参数给出的标识符表中
; 出现，宏就展开成 KT。表中所有标识符必须各不相同。
; 否则，id-memv?? 展开成 KF。
; 如果两个标识符指称同一个绑定出现，或者
; 都未定义而且拼写相同，它们就匹配。

; (id-memv??                    ; 旧代码
;   (syntax-rules ()
;     ((_ x () kt kf) kf)
;     ((_ x (y . rest) kt kf)
;       (let-syntax
;       ((test
;          (syntax-rules (y)
;            ((test y _x _rest _kt _kf) _kt)
;            ((test any _x _rest _kt _kf)
;              (id-memv?? _x _rest _kt _kf)))))
;       (test x x rest kt kf)))))


(define-syntax id-memv??
  (syntax-rules ()
    ((id-memv?? form (id ...) kt kf)
      (let-syntax
        ((test
           (syntax-rules (id ...)
             ((test id _kt _kf) _kt) ...
             ((test otherwise _kt _kf) _kf))))
        (test form kt kf)))))

; 测试用例
; (id-memv?? x (a b c) #t #f)
; (id-memv?? a (a b c) 'OK #f)
; (id-memv?? () (a b c) #t #f)
; (id-memv?? (x ...) (a b c) #t #f)
; (id-memv?? "abc" (a b c) #t #f)
; (id-memv?? x () #t #f)
; (let ((x 1))
;   (id-memv?? x (a b x) 'OK #f))
; (let ((x 1))
;   (id-memv?? x (a x b) 'OK #f))
; (let ((x 1))
;   (id-memv?? x (x a b) 'OK #f))

; 常用的 CPS 宏
; 下列宏遵循这样的约定：continuation 参数的形式为
; (k-head ! args ...)
; 其中 ! 是专用的符号（占位符）。
; CPS 宏调用其 continuation 时，展开成
; (k-head value args ...)
; 为了标明这种调用约定，这类宏的名字都以 k! 开头

(define-syntax k!id                     ; 就是恒等函数。在 CPS 中有用
  (syntax-rules ()
    ((k!id x) x)))

; k!reverse ACC (FORM ...) K
; 反转第二个参数，接到第一个参数前面，
; 把结果传给 K

(define-syntax k!reverse
  (syntax-rules (!)
    ((k!reverse acc () (k-head ! . k-args))
      (k-head acc . k-args))
    ((k!reverse acc (x . rest) k)
      (k!reverse (x . acc) rest k))))


; (k!reverse () (1 2 () (4 5)) '!) ;==> '((4 5) () 2 1)
; (k!reverse (x) (1 2 () (4 5)) '!) ;==> '((4 5) () 2 1 x)
; (k!reverse (x) () '!) ;==> '(x)


; 断言一个表达式（或一系列表达式）为真
;
; 语法：assert ?expr ?expr ... [report: ?r-exp ?r-exp ...]
;
; 如果 (and ?expr ?expr ...) 求值的结果不是 #f，
; 结果就是该表达式的值。
; 如果 (and ?expr ?expr ...) 求值为 #f，就报告错误。
; 错误消息会显示不成立的表达式，以及选定的变量
; （或一般的表达式）的值。
; 用户可以显式地指定断言失败时要打印哪些表达式的值，
; 即跟在标识符 report: 后面的 ?r-exp。
; 通常 ?r-exp 是变量或字符串常量。
; 如果用户没有指定 ?r-exp，断言失败时就打印
; ?expr 中引用的变量的值。


(define-syntax assert
  (syntax-rules ()
    ((assert _expr . _others)
     (letrec-syntax
       ((write-report
          (syntax-rules ()
                        ; 给定由表达式或变量组成的表，
                        ; 创建一个 cerr 形式
            ((_ exprs prologue)
              (k!reverse () (cerr . prologue)
                (write-report* ! exprs #\newline)))))
         (write-report*
           (syntax-rules ()
             ((_ rev-prologue () prefix)
               (k!reverse () (nl . rev-prologue) (k!id !)))
             ((_ rev-prologue (x . rest) prefix)
               (symbol?? x
                 (write-report* (x ": " 'x #\newline . rev-prologue)
                   rest #\newline)
                 (write-report* (x prefix . rev-prologue) rest "")))))

                        ; 返回 expr 中所有互不相同的、“令人感兴趣的”
                        ; 变量的表。肯定绑定到过程的变量
                        ; 不令人感兴趣。
         (vars-of
           (syntax-rules (!)
             ((_ vars (op . args) (k-head ! . k-args))
               (id-memv?? op
                 (quote let let* letrec let*-values lambda cond quasiquote
                   case define do assert)
                 (k-head vars . k-args) ; 不往里走
                                ; 忽略应用的头部
                 (vars-of* vars args (k-head ! . k-args))))
                  ; 不是应用，忽略
             ((_ vars non-app (k-head ! . k-args)) (k-head vars . k-args))
             ))
         (vars-of*
           (syntax-rules (!)
             ((_ vars () (k-head ! . k-args)) (k-head vars . k-args))
             ((_ vars (x . rest) k)
               (symbol?? x
                 (id-memv?? x vars
                   (vars-of* vars rest k)
                   (vars-of* (x . vars) rest k))
                 (vars-of vars x (vars-of* ! rest k))))))

         (do-assert
           (syntax-rules (report:)
             ((_ () expr)                       ; 最常见的情形
               (do-assert-c expr))
             ((_ () expr report: . others) ; 另一种常见的情形
               (do-assert-c expr others))
             ((_ () expr . others) (do-assert (expr and) . others))
             ((_ exprs)
               (k!reverse () exprs (do-assert-c !)))
             ((_ exprs report: . others)
               (k!reverse () exprs (do-assert-c ! others)))
             ((_ exprs x . others) (do-assert (x . exprs) . others))))

         (do-assert-c
           (syntax-rules ()
             ((_ exprs)
               (or exprs
                 (begin (vars-of () exprs
                          (write-report !
                            ("failed assertion: " 'exprs nl "bindings")))
                   (error "assertion failure"))))
             ((_ exprs others)
               (or exprs
                 (begin (write-report others
                          ("failed assertion: " 'exprs))
                   (error "assertion failure"))))))
         )
       (do-assert () _expr . _others)
       ))))

(define (cerr . args)
  (for-each (lambda (x)
              (if (procedure? x) (x) (display x)))
    args))

; 如果有 (current-error-port)，就取消下面的注释
;(define (cerr . args)
;  (for-each (lambda (x)
;              (if (procedure? x) (x (current-error-port))
;               (display x (current-error-port))))
;    args))

(define nl (string #\newline))
```
