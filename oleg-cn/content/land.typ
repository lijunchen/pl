#import "../common.typ": *

= LAND\*：带局部绑定的 AND <oleg-land>

#note[原文：#link("https://okmij.org/ftp/Scheme/land.txt")[LAND\*: an AND with local bindings]，1998 年 2 月 22 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/util.html#LAND")[AND-LET\*: an AND with local bindings]（已收入本文集的《Scheme 实用函数》）。]

和普通的 `AND` 一样，特殊形式 `LAND*` 按次序逐个求值它的参数（都是表达式），直到第一个产生 `#f` 的参数为止。与 `AND` 不同的是，一个表达式的非 `#f` 结果可以绑定到新的变量，供后面的表达式使用。#footnote[译注　这个形式后来以 `and-let*` 之名成为 SRFI-2。]

== 动机

当普通的 `AND` 由#emph[真正的]布尔表达式组成时：

```scheme
(AND E1 E2 ...)
```

表达式 `E2` 如果得到求值，就知道 `E1` 返回的是非 `#f`。不仅如此，`E2` 还确切地知道 `E1` 的结果是什么，那就是 `#t`，因此可以利用这个知识。然而，如果 `E1` 是#emph[扩展的]布尔表达式，`E2` 就不再能知道 `E1` 返回的究竟是哪个非 `#f` 值。很可能求值 `E1` 花了不少工夫，而得到的结果（数、向量、字符串等）对 `E2` 也许有用。可惜，`AND` 形式只检查结果是不是 `#f`，然后就把它扔掉。`E2` 如果需要它，就得重新计算。这里提议的特殊形式 `LAND*`，让组成它的表达式能够拿到已求值表达式的结果，不必重做一遍。

== 应用示例

下面这段代码（取自我的树堆软件包）

```scheme
(let ((new-root (node:dispatch-on-key root key ...)))
  (if new-root (set! root new-root)))
```

可以优雅地改写成

```scheme
(land* ((new-root (node:dispatch-on-key root key ...)))
       (set! root new-root))
```

`land*` 很常见的一种用途，是在关联表中查找与给定键关联的值，查找失败时返回 `#f`：

```scheme
; 标准的实现
(define (look-up key alist)
  (let ((found-assoc (assq key alist)))
    (and found-assoc (cdr found-assoc))))

; 更优雅的解法
(define (look-up key alist)
  (cdr (or (assq key alist) '(#f . #f))))

; 这个实现与后一种同样优雅，又与前一种同样高效。
; 事实上，它展开之后 _恰好_ 就是前一种
(define (look-up key alist)
  (land* ((x (assq key alist))) (cdr x)))
```

== 推广 cond：LAND\* 与 =>

推广的 `cond`：

```scheme
(or
 (land* (bindings-cond1) body1)
 (land* (bindings-cond2) body2)
 (begin else-clause))
```

`=>`（`cond` 的“发送”）只能用在 `cond` 中，`LAND*` 则不限于此。`LAND*` 还可以用来推广 `cond`，因为 `=>` 只限于发送单个值，而 `LAND*` 允许任意多个绑定（依次进行）：

```scheme
(or
 (land* ((c (read-char)) ((not (eof-object? c))))
        (string-set! some-str i c) (++! i))
 (begin (do-process-eof)))
```

== LAND\* 与带守卫的编程

`LAND*` 还让人想起另一个概念，即带守卫的编程：可以把 `LAND*` 形式看作一串#emph[有守卫的]表达式。在普通的程序中，各个形式可以产生结果，把它们绑定到变量，再让其他形式使用这些结果。`LAND*` 的不同之处在于，它会检查产生的每个结果是否“有意义”（即不是 `#f`）。第一次“失败”就触发守卫，放弃序列的其余部分（反正执行下去大概也没有意义）。

== 实现问题

下面的附录 A 和附录 B 给出所提议的 `LAND*` 形式的形式语法和指称语义。顺便说一句，谁要是有用 Prolog、ML 或 Haskell 写的 Scheme 解释器，马上就能实现这个语义。在 Scheme 中，用 `define-syntax` 来写 `LAND*` 轻而易举。可惜 Gambit 没有这种机制。因此，`LAND*` 实现为宏，把 `LAND*` 表达式转换成由 `AND` 和 `LET` 表达式构成的“树”。例如，

```scheme
(LAND* ((my-list (compute-list)) ((not (null? my-list))))
       (do-something my-list))
```

变换为

```scheme
(and (let ((my-list (compute-list)))
       (and my-list  (not (null? my-list)) (begin (do-something my-list)))))
```

我必须承认，`LAND*` 宏是用可悲的反函数式风格写成的。我的借口是，宏的目标是对源代码作语法变换，也就是改写。依我之见，改写多少就意味着肢解。

实现和验证代码见 #link("https://okmij.org/ftp/Scheme/vland.scm")。

== 验证特殊形式之难

验证代码不仅核实一切都按预期工作，还核实 `LAND*` 在该发现语法错误的地方确实能发现。

注意，验证特殊形式比验证普通过程更有挑战性。这件事肯定比下面的片段看上去更费周折：

```scheme
(expect (land* ((x 1)) ) 1)
(must-be-a-syntax-error (land* ( #f (x 1))) )
(expect (land* ( (#f) (x 1)) ) #f)
```

在预期出现#emph[语法]错误的地方捕获错误，恢复过来，再继续执行其他测试用例，这尤其棘手。不言而喻，`expect` 和 `must-be-a-syntax-error` 必须是特殊形式。不仅如此，它们还是#emph[高阶的]特殊形式，看看它们的实现就知道了（见上面的链接）（已收入本文集的《测试函数和特殊形式：捕获预期的错误》）。

验证过程中用到的我的标准“前置代码”，定义见 #link("https://okmij.org/ftp/Scheme/")（已收入本文集的《Scheme 杂集》）。

欢迎评论、提问和建议。

== 附录 A　语法与非形式语义

```
LAND* (CLAWS) BODY
```

其中 `CLAWS` 是由表达式或绑定组成的表：

```
CLAWS ::= '() | (cons CLAW CLAWS)
CLAW ::= (VARIABLE EXPRESSION) | (EXPRESSION) | BOUND-VARIABLE
```

各个 `CLAW` 严格按从左到右的次序求值。对于每个 `CLAW`，先求值 `EXPRESSION` 部分（或者查找 `BOUND-VARIABLE`）。如果结果是 `#f`，`LAND*` 立即返回 `#f`，不再理会其余的 `CLAWS` 和 `BODY`。如果 `EXPRESSION` 求值为非 `#f`，而且 `CLAW` 形如

```
(VARIABLE EXPRESSION)
```

就把 `EXPRESSION` 的值绑定到新创建的 `VARIABLE`。`VARIABLE` 可供#emph[其余的] `CLAWS` 和 `BODY` 使用。和通常一样，所有 `VARIABLE` 都必须互不相同（如同在 `let*` 中）。

所以，`LAND*` 是 `LET*` 与 `AND` 的某种杂交品种。

== 附录 B　形式（指称）语义

```
Eval[ (LAND* (CLAW1 ...) BODY), Env] =
        EvalClaw[ CLAW1, Env ] andalso
        Eval[ (LAND* ( ...) BODY), ExtClawEnv[ CLAW1, Env]]

Eval[ (LAND* (CLAW) ), Env] = EvalClaw[ CLAW, Env ]
Eval[ (LAND* () FORM1 ...), Env] = Eval[ (BEGIN FORM1 ...), Env ]
Eval[ (LAND* () ), Env] = #t

EvalClaw[ BOUND-VARIABLE, Env ] = Eval[ BOUND-VARIABLE, Env ]
EvalClaw[ (EXPRESSION), Env ] = Eval[ EXPRESSION, Env ]
EvalClaw[ (VARIABLE EXPRESSION), Env ] = Eval[ EXPRESSION, Env ]

ExtClawEnv[ BOUND-VARIABLE, Env ] = Env
ExtClawEnv[ (EXPRESSION), Env ] = EnvAfterEval[ EXPRESSION, Env ]
ExtClawEnv[ (VARIABLE EXPRESSION), Env ] =
        ExtendEnv[ EnvAfterEval[ EXPRESSION, Env ],
              VARIABLE boundto Eval[ EXPRESSION, Env ]]
```
