#import "../common.typ": *

= 让异常处理提案 SRFI-12 复活 <oleg-srfi-12>

#note[原文：#link("https://okmij.org/ftp/Scheme/srfi-12.txt")[Resurrect exception handling SRFI (SRFI-12)]，2001 年 11 月 18 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/util.html#srfi-12")[Native implementations of the exception-handling SRFI (SRFI-12)]（已收入本文集的《Scheme 实用函数》）。]

现在宣布异常处理 SRFI（SRFI-12）在 Gambit 和 Bigloo 上的完整的原生实现。SRFI-12 虽然已正式撤回，但仍是一份深思熟虑的 SRFI。在不同的平台上支持它，可以提高我的代码的可移植性。

Bigloo 和 Gambit 的实现都支持完整的 SRFI-12，包括可继续的异常（信号）、嵌套的异常和异常条件。SRFI-12 给出的所有例子都通过了。两个实现都是“原生”的：使用 SRFI-12 的应用程序能够捕获、描述原生的运行时异常，如 `(/ 1 0)` 和 `(car '())`，并从中恢复。原生还意味着，SRFI-12 的异常处理形式可以与平台专用的异常处理形式混合搭配。下面用三个例子说明“原生”到什么程度。

下面的代码

```scheme
(handle-exceptions
 exn
 (begin
   (cerr "Went wrong: "
         ((condition-property-accessor 'exn 'message) exn) nl))
 (car '()))
```

用 Gambit 3.0 求值时，打印：

```
Went wrong: (##signal.runtime-error ((PAIR expected car (()))))
```

同样的代码由 Bigloo 2.4a 解释器求值，则显示：

```
Went wrong: (_car Type `pair' expected, `bnil' provided ())
```

错误消息看来精确而详尽。

Gambit 应用程序可以用 SRFI-12 的异常处理形式，在解释器中捕获“未绑定变量异常”。于是就能实现形式 `bound?`，用来测试给定的标识符是否对应于已绑定的变量：

```scheme
(define-macro (bound? var) `(bound-encap-var? (lambda () ,var)))
(define (bound-encap-var? thunk)
  (handle-exceptions _ #f (thunk) #t))
(assert (bound? +))           ; 标识符 + 已绑定
(let ((result (bound? xxx-+++-xxx)))  ; 而这个标识符没有绑定
  (assert (not result)))
```

SRFI-12 的 Bigloo 实现允许 SRFI-12 的异常处理形式与 Bigloo 自己的任意嵌套。验证代码中的下面这个片段就是很好的例子：

```scheme
  (let ((result
     (bind-exit (escape)
                (with-exception-handler
                 (lambda (exn)
                   (if (equal? exn 1)
                       (escape "Captured twice")
                       (abort "Failure")))
                 (lambda ()
                   (try
                    (/ 1 0)
                    (lambda (escape proc msg obj)
                      (abort 1))))))))
(assert (equal? result "Captured twice")))
```

这里的 `with-exception-handler` 和 `abort` 在 SRFI-12 中定义，读者不认识的那些形式都是 Bigloo 专用的。

SRFI-12 中异常捕获部分的实现并不容易，从用到的 Gambit 和 Bigloo 内部过程为数不少就可以看出来。我不得不把 SRFI-12 的过程 `signal` 改名为 `exc:signal`。否则，使用 SRFI-12 的 Bigloo 代码编译之后，会因总线错误而崩溃（但在此之前，程序会先占满自己的虚拟空间，把其他所有进程都换出去）。原因是 Bigloo 定义了自己的过程 `signal`，用来捕获 UNIX 信号。异常条件的实现取自 SRFI-12 的参考实现（修正了那份代码中的一个小笔误）。

SRFI-12 的 Bigloo 实现和 Gambit 实现都属于公有领域，可用于任何合适的目的。

我在一套实现两层和三层 Web 服务的代码中使用 SRFI-12，已经有几个月了。中间层用异常来通报 CGI 表单的解析错误和类型错误，以及 HTTP 事务的失败。中间层还用同一个 S 表达式生成网页和 SXML-RPC 请求。哎呀，这是另一个话题了。

== 参考资料

SRFI-12: Exception Handling. By William Clinger, R. Kent Dybvig, Matthew Flatt, and Marc Feeley \
#link("http://srfi.schemers.org/srfi-12/")

SRFI-12 的 Bigloo 实现与 Gambit 实现：

- 过程：#link("https://okmij.org/ftp/Scheme/util.html")（已收入本文集的《Scheme 实用函数》）
- Gambit 特殊形式（在下列文件的末尾）：#link("https://okmij.org/ftp/Scheme/lib/myenv.scm")
- Bigloo 特殊形式：#link("https://okmij.org/ftp/Scheme/lib/myenv-bigloo.scm")

验证代码以及用来运行它们的 Makefile：#link("https://okmij.org/ftp/Scheme/tests/")
