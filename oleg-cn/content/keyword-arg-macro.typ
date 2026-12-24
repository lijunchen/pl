#import "../common.typ": *

= 带有标签参数的宏和过程 <oleg-keyword-arg-macro>

#note[原文：#link("https://okmij.org/ftp/Scheme/keyword-arg-macro.txt")[Macros and procedures with labeled arguments]，2004 年 5 月 2 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#keyword-args")[Macros with keyword (labeled) arguments]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

过程或特殊形式如果有很多（位置）参数，调用时一一写出，很快就变得又烦琐又容易出错。有些 Scheme 系统实现了 DSSSL 扩展，可以用关键字与值配对的形式给过程传递参数。这样，函数调用就一目了然：哪个参数得到哪个值，清清楚楚。程序员不必再死记参数的确切次序；如果默认值合适，甚至可以省略一些参数。

可惜，这些扩展不适用于特殊形式。调用宏时，仍然只能使用位置参数。本文为宏和过程引入可移植的、符合 R5RS 的关键字（标签）参数。更确切地说，这是元宏：接受普通的（位置参数的）宏的名字，以及对其参数的说明，定义出接受标签参数的新宏。标签可以是#emph[任何]能用来标识的东西。最简单的情形下，标签是标识符；不过，字符串、数和 DSSSL 关键字（如果有的话）也都可以用作标签。下面会给出许多例子。如果用字符串作参数的标签，这个字符串就可以是该参数的文档，宏或过程的调用会更加清楚。本文的办法也可以用于普通过程，因此，即使在不支持 DSSSL 的系统上，（一阶）函数也能享用关键字参数，下面会看到几个例子。许多语言都有标签（又名关键字）参数，如 Tcl/Tk、OCaml、Perl，可以说这有助于提高表达力。对 Scheme 也可以这样说。

本文的所有代码都符合 R5RS，自成一体，在 Petite Chez Scheme 6.0a、scheme48 和 SCM 上测试过。

下面用许多例子来介绍标签参数。先看一个简单的。假设有一个带三个位置参数的宏：

```scheme
(define-syntax testm
  (syntax-rules ()
   ((testm a b c) (list 'a 'b 'c))))
```

要定义相应的带标签参数的宏，可以输入

```scheme
(ssax:define-labeled-arg-macro testm-named
   (testm
       ; 下面是 testm 的三个参数的描述符
     (a "default-value-for-a") ; testm 第一个参数的描述符
     (b)
     (c a-symbol-for-c)))
```

形式 `ssax:define-labeled-arg-macro`（见附录 A）把位置参数转换成标签参数。它接受要定义的标签参数宏的名字（`testm-named`）、相应的位置参数宏的名字（`testm`），以及后者的参数的描述符。描述符的个数和次序应当与 `testm` 的位置参数的个数和次序一致。参数描述符规定该参数的标签和默认值。上面的描述符 `(b)` 为 `testm` 的第二个参数引入标签 `b`，没有默认值，这意味着这个参数是必需的。

现在可以写

```scheme
(testm-named a 1 b 2 c 3)
; ==> (1 2 3)
```

标签参数的次序无关紧要，所以同样可以输入

```scheme
(testm-named c 3 a 1 b 2)
; ==> (1 2 3)
```

此外，参数 `a` 和 `c` 有默认值，所以可以省略：

```scheme
(testm-named c 3 b 2)
; ==> ("default-value-for-a" 2 3)

(testm-named b 2 a 1)
; ==> (1 2 a-symbol-for-c)

(testm-named  a 1)
Error: invalid syntax (find ((1 testm) (c a-symbol-for-c)) (b)).
```

参数 `b` 没有默认值，所以不能省略。

和 DSSSL 中一样，“如果同一个参数名在实际参数表中出现不止一次，则使用第一个值。”

```scheme
(testm-named b 2 a 1 b 3)
; ==> (1 2 a-symbol-for-c)
(testm-named b 2 a 1 b 3 a 5)
; ==> (1 2 a-symbol-for-c)
```

标签不一定要用标识符，用数也行（参见 SML 记录的数字标签）。例如，

```scheme
(gen:define-labeled-arg-macro testm-numb
   (testm
       ; 下面是 testm 的三个参数的描述符
     (1 "default-value-for-a") ; testm 第一个参数的描述符
     (2)
     (3 a-symbol-for-c)))
```

标签不是标识符时，必须使用更一般的元宏 `gen:define-labeled-arg-macro`，其定义见附录 B。

```scheme
(testm-numb 1 arg1 2 arg2 3 arg3)
; ==> (arg1 arg2 arg3)
```

当然，参数可以采用任何次序：

```scheme
(testm-numb 3 arg3 2 arg2 1 arg1)
; ==> (arg1 arg2 arg3)
```

如果用字符串作参数的标签，就等于给参数写了文档。下面既演示怎样用字符串作参数标签，也演示怎样用 `gen:define-labeled-arg-macro` 给普通（一阶）过程加上标签参数。我们来定义一个通用过程，在关联表中查找一个关联。

```scheme
(define (lookup pred key lst)
  (let loop ((lst lst))
    (cond
      ((null? lst) #f)
      ((pred key (caar lst)) (car lst))
      (else (loop (cdr lst))))))
```

这个过程依靠用户提供的键相等谓词。可以定义相应的标签参数宏，其中谓词成为可选参数，默认值为 `eq?`。

```scheme
(gen:define-labeled-arg-macro llookup
  (lookup
    ("the predicate" eq?)
    ("key")
    ("the associative list")
))


(llookup
  "the associative list" '((a 1) (b 2))
  "key" 'b)
; ==> (b 2)
```

参数变得不言自明。我们利用了 `pred` 参数的默认值。请注意，这个默认值用于过程 `lookup` 的#emph[第一个]参数。反正有了标签参数，次序就无所谓了：

```scheme
(let ((key 1) (lst '((2 4) (1 5))))
  (llookup "key" key
    "the predicate" equal?
    "the associative list" lst))
; ==> (1 5)
```

顺便说一句，用字符串作参数标签，就可以用 Unicode 以自己的母语书写标签。对于在字符串中支持 Unicode，大家的意见远比对在标识符中支持 Unicode 一致。

前面说过，参数标签可以是任何数据。例如，字符和布尔值也可以。用布尔值来标记 `if` 形式的分支，似乎特别贴切：

```scheme
(gen:define-labeled-arg-macro lif
  (if
    (#\?)     ; 字符 ? 标记测试表达式
    (#t)      ; then 分支，必需
    (#f 17)   ; 谨向 R5RS 的编者致敬
))

(let ((x 1)) (lif #\? (positive? x) #t "OK" #f (/ x 0)))
; ==> "OK"
```

能把测试表达式挪到 `if` 的最后面，从前的 Perl 程序员想必会喜欢：

```scheme
(let loop ((x 5))
  (lif #t 1
    #f (lif #f (+ (loop (- x 1)) (loop (- x 2)))
         #t 1
         #\? (= x 1))
    #\? (= x 0)))
```

== 附录 A

宏 `ssax:define-labeled-arg-macro` 本身并不那么复杂。正如前缀 `ssax:` 所示，这个宏是 SSAX/SXML 项目的一部分：

#link("http://ssax.sourceforge.net")

更具体地说，它出现在 SSAX XML 解析器的主模块 `SSAX.scm` 5.0 版中。该文件可以从项目的 CVS 仓库取得，也可以从下面的地址取得：

#link("https://okmij.org/ftp/Scheme/lib/SSAX.scm")

该文件给出了标签参数宏的一个“工业级”例子，即 `ssax:make-parser`。这个解析器符合 R5RS，能在许多 Scheme 平台上运行。感兴趣的读者可以在 `SSAX.scm` 中找到另外几个奇妙的 R5RS 宏。

```scheme
; 下面的元宏把（带位置参数的）普通宏变成带关键字
; （标签）参数的形式。后面我们用这个元宏把
; ssax:make-parser/positional-args 转换成 ssax:make-parser，
; 后者为前者提供了更美观的（带标签参数和默认值的）接口。
;
; ssax:define-labeled-arg-macro LABELED-ARG-MACRO-NAME
;               (POS-MACRO-NAME ARG-DESCRIPTOR ...)
; 展开成一个宏的定义
;       LABELED-ARG-MACRO-NAME KW-NAME KW-VALUE KW-NAME1 KW-VALUE1 ...
; 这个宏又展开成
;       POS-MACRO-NAME ARG1 ARG2 ...
; 其中每个 ARG1 等或者来自 KW-VALUE，或者来自
; ARG-DESCRIPTOR 的默认值部分。ARG1 对应于第一个
; ARG-DESCRIPTOR，ARG2 对应于第二个描述符，依此类推。
; ARG-DESCRIPTOR 描述位置参数宏的一个参数，形式为
;       (ARG-NAME DEFAULT-VALUE)
; 或者
;       (ARG-NAME)
; 后一种形式没有给出默认值，所以调用
; LABELED-ARG-MACRO-NAME 时必须写出相应的参数。
; ARG-NAME 可以是任何东西：标识符、字符串，甚至数。
;
; 很容易把 define-labeled-arg-macro 推广成
; let-labeled-arg-syntax 或 letrec-labeled-arg-syntax

(define-syntax ssax:define-labeled-arg-macro
  (syntax-rules ()
    ((ssax:define-labeled-arg-macro
       labeled-arg-macro-name
       (positional-macro-name
         (arg-name . arg-def) ...))
      (define-syntax labeled-arg-macro-name
        (syntax-rules ()
          ((labeled-arg-macro-name . kw-val-pairs)
            (letrec-syntax
              ((find
                 (syntax-rules (arg-name ...)
                   ((find k-args (arg-name . default) arg-name
                      val . others)        ; 在 kw-val-pairs 中找到了 arg-name
                    (next val . k-args)) ...
                   ((find k-args key arg-no-match-name val . others)
                     (find k-args key . others))
                   ((find k-args (arg-name default)) ; 这里必须有默认值
                     (next default . k-args)) ...
                   ))
                (next                   ; 把 continuation 打包给 find
                  (syntax-rules ()
                    ((next val vals key . keys)
                      (find ((val . vals) . keys) key . kw-val-pairs))
                    ((next val vals)    ; 处理完了所有参数描述符
                      (rev-apply (val) vals))))
                (rev-apply
                  (syntax-rules ()
                    ((rev-apply form (x . xs))
                      (rev-apply (x . form) xs))
                    ((rev-apply form ()) form))))
              (next positional-macro-name ()
                (arg-name . arg-def) ...))))))))
```

== 附录 B

把 `ssax:define-labeled-arg-macro` 推广到非符号的标签。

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

; 更一般的 define-labeled-arg-macro，标签可以是任何东西
(define-syntax gen:define-labeled-arg-macro
  (syntax-rules ()
    ((gen:define-labeled-arg-macro
       labeled-arg-macro-name
       (positional-macro-name
         (arg-name . arg-def) ...))
      (define-syntax labeled-arg-macro-name
        (syntax-rules ()
          ((labeled-arg-macro-name . kw-val-pairs)
            (select-symbols (arg-name ...)
            (letrec-syntax
              ((find
                 (syntax-rules symbols
                   ((find k-args (arg-name . default) arg-name
                      val . others)        ; 在 kw-val-pairs 中找到了 arg-name
                    (next val . k-args)) ...
                   ((find k-args key arg-no-match-name val . others)
                     (find k-args key . others))
                   ((find k-args (arg-name default)) ; 这里必须有默认值
                     (next default . k-args)) ...
                   ))
                (next                   ; 把 continuation 打包给 find
                  (syntax-rules ()
                    ((next val vals key . keys)
                      (find ((val . vals) . keys) key . kw-val-pairs))
                    ((next val vals)    ; 处理完了所有参数描述符
                      (rev-apply (val) vals))))
                (rev-apply
                  (syntax-rules ()
                    ((rev-apply form (x . xs))
                      (rev-apply (x . form) xs))
                    ((rev-apply form ()) form))))
              (next positional-macro-name ()
                (arg-name . arg-def) ...)))))))))

(define-syntax select-symbols
  (syntax-rules ()
    ((select-symbols "l"
       (letrec-syntax ((find (srules symbols . find-etc)) . ls-etc)
         ls-body)
       sure-symbols ())
      (letrec-syntax ((find (srules sure-symbols . find-etc)) . ls-etc)
         ls-body))
    ((select-symbols "l" k (symbol ...) (el . lst))
      (symbol?? el
        ; el 是符号
        (select-symbols "l" k (symbol ... el) lst)
        ; el 不是符号
        (select-symbols "l" k (symbol ...) lst)))
    ((select-symbols lst k)
      (select-symbols "l" k () lst))))
```
