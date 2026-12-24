#import "../common.typ": *

= 测试函数和特殊形式：捕获预期的错误 <oleg-validate-errors>

#note[原文：#link("https://okmij.org/ftp/Scheme/validate-errors.txt")[Testing Scheme functions and special forms: catching expected errors]，1999 年 1 月 10 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/util.html#catch-errors")[A catcher of errors]（已收入本文集的《Scheme 实用函数》）。]

不久前，有人讨论过帮助编写测试用例的工具。给定函数、样例输入和预期的值，工具会检查函数应用的结果是否符合预期，再把情况记入测试报告。可是，这样就遗漏了无效输入的情形。许多函数都能识别无效的输入和特殊的情况，并且报告错误。这些检测错误的代码也应当测试。唉，捕获错误并从错误中恢复，在很大程度上依赖于平台。本文给出两种验证形式，用来确保求值一个表达式的确会如预期的那样以出错告终。其中一种比另一种更可移植；往往两种都需要，这取决于具体的 Scheme 系统和函数怎样报告运行时错误。验证特殊形式中的错误报告，难度还要大。本文也给出一种解法。

== 捕获运行时错误

要讨论的捕获错误的基本原语是

```scheme
(failed? . stmts)
```

它求值一个或多个表达式，返回一个布尔结果，说明 `stmts` 的求值是否出了错。显然，`failed?` 必须是特殊形式。否则，`stmts` 会在传递参数时求值：`failed?` 的代码还没有机会运行并设下适当的陷阱，预期的错误就已经产生了。

在 Scheme 中，报告错误（抛出异常）的基本机制看来有两种。大多数系统都提供一个名字类似 `error` 的函数；这个函数打印它的参数，然后做点引人注意的事。Scheme 的库，特别是 SLIB，用这个函数来报告使求值无法继续的情况。这种 `error` 很容易捕获：

```scheme
        ; 试着执行 thunk，执行成功则返回 #f
        ; 如果执行过程中发生错误，就捕获它，
        ; 过程 thunk-failed? 返回 #t
(define (thunk-failed? thunk)
  (let*
    ((orig-error error)         ; 保存原来的 error 原语
     (caught
       (call-with-current-continuation
         (lambda (cont)
           (set! error          ; 重新定义 error 原语
             (lambda (msg . args)
               (display "\ncaught error: ") (display msg)
               (for-each display args) (newline)
               (cont #t)))
           (thunk)
           #f))))
     (set! error orig-error)
   caught))

(define-macro (failed? . stmts)
  `(thunk-failed? (lambda () ,@stmts)))

(failed? (+ 1 2)) ==> #f
(failed? (+ 1 3) (error 3) (/ 3 0)) ==>
caught error: 3
#t
```

文件 `vinput-parse.scm`（以及 #link("https://okmij.org/ftp/Scheme/util.html")（已收入本文集的《Scheme 实用函数》）的其他验证代码）给出了使用 `failed?` 形式的许多例子，如：

```scheme
(assert (failed? (expect (test-assert-curr-char "bacd"
     '(#\a #\space)) #\a)))
(assert (failed? (expect-parse-result "xxxd"
      (skip-until '(#\a #\space #\c)) '(#f . #f))))
(assert (failed? (expect-parse-result "cccx"
  (next-token '(#\a #\space #\x) '(#\d)) '(#f . #f))))
```

报告运行时错误的另一种方式是抛出异常。可惜，目前这在很大程度上依赖于系统。下面是 Gambit 中捕获异常的做法：

```scheme
        ; 检查 form 是否真的失败了
        ; （理应如此）
(define-macro (must-have-failed form)
  `(assert (failed?
      (##catch-all
        (lambda (sig args) (error "catching " sig args))
        (lambda () ,form)))))
```

这段代码实质上是把异常“转发”给 `error` 函数。注意，这种机制虽是 Gambit 专用的，却有可能变得相当普遍。1998 年 Scheme 研讨会上讨论的低层异常处理提案，看来与 Gambit 的实现相当接近。Marc Feeley 也是即将出台的 Scheme 异常标准的编者之一。

形式 `must-have-failed` 可以这样使用：

```scheme
> (must-have-failed (/ 3 0))
caught error: catching ##signal.runtime-error(Division by zero / (3 0))
#t
> (must-have-failed (/ 3 1))
*** ERROR IN (stdin)@27.1 -- failed assertion (failed? (##catch-all
(lambda (sig args) (error "catching " sig args)) (lambda () (/ 3 1))))
1> ,t
```

或者用在更正经的应用中：

```scheme
; ［节选自 vreaddir.scm］

    (let
      ((non-existing-file-name (OS:tmpnam)))
      (cerr "testing taking of file status of a non-existing file "
        non-existing-file-name nl)
      (must-have-failed (OS:make-file-info non-existing-file-name)))

    (cerr "Trying to scan " file-name " which is *not* a directory")
    (must-have-failed (OS:for-each-file-in-directory file-name error))

; ［节选自 vtreap.scm］
  (treap 'clear!)
  (assert (treap 'empty?))
  (assert (zero? (treap 'size)))
  (must-have-failed (treap 'get-min))
```

== 捕获语法错误

形式 `(must-be-a-syntax-error form)` 捕获 `form` 中预期的语法错误。和前面一样，`must-be-a-syntax-error` 应当能够推迟 `form` 的求值，直到它设好陷阱。注意，把表达式包进 lambda 来推迟求值，在这里已经不管用了。既然假定 `form` 的语法有错，错误在解析或（预）编译该形式时就会产生。因此，应当把解释器扫描 `form` 的时刻推迟到运行时。话说到这里，解法就显而易见了：

```scheme
               ; 检查 form 的语法是否真的有错
(define-macro (must-be-a-syntax-error form)
  `(call-with-current-continuation
    (lambda (k)
      (##catch-signal '##signal.syntax-error
        (lambda x
          (display "catching a syntax error: ") (display x) (newline)
          (k #f))
        (lambda ()
          (eval ',form)
          (error "No syntax error detected, unexpectedly"))))))
```

这个 `must-be-a-syntax-error` 可以说是二阶的特殊形式。

现在可以测试，标准的 Scheme 形式在该报告语法错误的地方确实会报告：

```scheme
> (must-be-a-syntax-error (let 1))
catching a syntax error: (##signal.syntax-error (#(#(source2) (let 1)
#f #f) Ill-formed special form: let))
#f
> (must-be-a-syntax-error (let ((x 0) (x 1)) x))
catching a syntax error: (##signal.syntax-error (#(#(source2) x #f #f)
Duplicate variable in bindings))
#f
> (must-be-a-syntax-error (or 1 ()))
catching a syntax error: (##signal.syntax-error (#(#(source2) () #f
#f) Ill-formed expression))
#f
```

注意，系统捕获了预期的语法错误和语义错误，报告了它们，然后继续执行下一个测试用例。

特殊形式 `LAND*`（已收入本文集的《LAND\*：带局部绑定的 AND》）的验证代码（`vland.scm`）给出了更多的例子。
