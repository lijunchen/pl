#import "../common.typ": *

= 把 XML 当作 Scheme，把 Scheme 当作 XML <oleg-xml-as-scheme>

#note[原文：#link("https://okmij.org/ftp/Scheme/XML-as-Scheme-1.txt")[XML as Scheme, or Scheme as XML] 与 #link("https://okmij.org/ftp/Scheme/XML-as-Scheme-2.txt")[XML as Scheme, Scheme as XML; XEXPR considered invalid]，分别于 2001 年 1 月 6 日和 1 月 17 日发布在新闻组 comp.lang.scheme 和 comp.text.xml 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#executable-XML")[XEXPR, SXML, and "executable" XML code]（已收入本文集的《XML 与 Scheme》）。]

== 把 XML 嵌入 Scheme

W3C 技术说明 XEXPR 把 Scheme 嵌入 XML。另一条路是把 XML 嵌入 Scheme。这种嵌入，即 SXML［1］，有明确的定义：SSAX 解析器［2］接受良构的 XML 文档，返回相应的 S 表达式。按照 SXML 的设计，它可以指称可执行的 Scheme 代码。也就是说，SSAX 解析器的输出不仅是“数据”，而且是（符合 R5RS 语法定义的）“表达式”。

SXML 的美化打印器［1］接受 S 表达式（它可以指称 Scheme 数据，也可以指称 Scheme 代码），把它变成 HTML 或 XML。本文其余部分将说明，这个过程在某种意义上是可逆的。也就是说，我们可以在 Scheme 的代码或数据与 XML 之间机械地来回转换，可以用 XML（即 Scheme）来写对#emph[任意] XML 文档（即 S 表达式）的变换。这个断言的某些部分先前已经演示过［1，3］。本文着重讨论代码的变换，以及把 XML 看作可执行的代码。

第一个例子，来看下面这个取自 SRFI-13 的 Scheme 表达式：

```scheme
(string-join '("foo" "bar" "baz") ":")
```

应用变换

```scheme
(SRV:send-reply
  (post-order
   (with-input-from-string
     "(string-join '(\"foo\" \"bar\" \"baz\") \":\")"
    read)
  bind3))
```

得到

```xml
<string-join>
   <list><str>foo</str><str>bar</str><str>baz</str></list>
   <str>:</str>
</string-join>
```

`post-order` 和 `bind3` 的定义见附录。

如果把上面的 XML 字符串交给 SSAX 解析器：

```scheme
(call-with-input-string doc-string
    (lambda (port)
      (SSAX:XML->SXML port '())))
```

（假定 `doc-string` 绑定到该 XML 字符串），就大致回到了起点：

```scheme
(string-join (list (str "foo") (str "bar") (str "baz")) (str ":"))
```

这个 S 表达式是真正的 Scheme 表达式，可以直接求值。只要把 `str` 定义为恒等函数，结果就与原表达式的结果相同。

下面再举几个例子。和前面一样，用 `post-order` 函数和附录中定义的 `bind3` 绑定，把 Scheme 表达式转换成 XML；用 SSAX 解析器把 XML 变成 SXML。

```
Scheme: (string-join '() ":" 'suffix)
XML:
<string-join><empty/><str>:</str><qsymb>suffix</qsymb></string-join>
SXML: (string-join (empty) (str ":") (qsymb "suffix"))
```

应当把 `empty` 定义为返回 `'()`，把 `qsymb` 定义为 `string->symbol`。

```
Scheme: (+ 1 (* 2 3))
XML: <plus><num>1</num>
           <star> <num>2</num><num>3</num> </star>
     </plus>
SXML: (plus (num "1") (star (num "2") (num "3")))
```

如果把 `num` 定义为 `string->number`，把 `plus` 绑定到加法过程，把 `star` 绑定到乘法过程，甚至可以计算这个表达式。

```
Scheme: (if (> 1 2) #t (if #f #f))
XML: <if><_Ex3E><num>1</num><num>2</num></_Ex3E>
         <true/><if><false/><false/></if>
     </if>
SXML: (if (_Ex3E (num "1") (num "2")) (true) (if (false) (false)))
```

同样，只要给出过程 `true` 和 `false` 的平凡绑定，Scheme->XML->SXML 变换就是恒等变换。

SXML 美化打印器依靠函数 `post-order`，它遍历 SXML（或者更一般地，任何 Scheme 表达式），按后序求值各个节点。函数 `post-order` 可以用来直接求值 Scheme 表达式。例如，

```scheme
(post-order
  (with-input-from-string "(+ 1 (* 2 3))" read)
        ; SXML“标签”的绑定
  `((+ . ,(lambda (trigger . values) (apply + values)))
    (* . ,(lambda (trigger . values) (apply * values)))
    (*text* . ,(lambda (trigger value) value))
    (*default* . ,(lambda (trigger . value)
        (error "undefined " trigger)))))
==> 7
```

这不足为奇，因为 `post-order` #emph[就是] `eval` 的一个实现；或者说，`eval` 就是对 Scheme 表达式树的后序遍历。不过，把 Scheme 代码美化打印成 XML 的那个函数，只要给出适当的“绑定”，就能用来求值 Scheme 代码，这件事仍然很奇妙。

=== 参考资料

［1］#link("https://okmij.org/ftp/Scheme/SXML-short-paper.html")（已收入本文集的《XML 与 Scheme：一个微型报告》）

［2］#link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")（已收入本文集的《XML 与 Scheme》） \
这个 SXML 解析器用 Scheme 写成，能处理 XML 命名空间、CDATA 段、处理指令等。

［3］#link("https://okmij.org/ftp/Scheme/xml.html#eval-SXML")（已收入本文集的《把 Scheme 求值成 XML/HTML》）

=== 附录

```scheme
; Gambit-3.0
(define bind3
  `(
        ; 先处理特殊形式
    (quote
                ; 在 quote 内部局部地覆盖 *default*
                ; '(a b) _不是_ 把 a 应用于 b
      ((*default* . ,(lambda (trigger . value) ; trigger 必须是符号
          (list "<qsymb>" trigger "</qsymb>" value))))
                ; quote 的处理器
      . ,(lambda (trigger . value)
         (cond
           ((not (pair? value)) (error "bad quotation:" value))
           ((pair? (car value)) (list "<list>" value "</list>"))
           ((null? (car value)) (list "<empty/>"))
           (else value))))
    (*text* . ,(lambda (trigger value)
        (cond
          ((number? value) (list "<num>" value "</num>"))
          ((eq? value #t) (list "<true/>"))
          ((eq? value #f) (list "<false/>"))
          (else (list "<str>" value "</str>")))))
    (*default* . ,(lambda (trigger . value)
        (let ((trigger (symbol->goodXML trigger)))
           (list #\< trigger #\> value "</"
            trigger ">\n"))))))

(define (symbol->goodXML symb)
  (define (good-start-char? a-char)
    (or
      (char-alphabetic? a-char)
      (char=? #\_ a-char)))
  (define (good-name-char? a-char)
     (or
        (char-alphabetic? a-char)
        (string-index "0123456789.-_" a-char)))
  (define (every? pred lst)
    (or (null? lst)
      (and (pred (car lst))
           (every? pred (cdr lst)))))
  (let ((strl (string->list (symbol->string symb))))
    (cond
     ((and
        (good-start-char? (car strl))
        (every? good-name-char? (cdr strl)))
        symb)
     ((assq symb
       '((+ . "plus") (- . "minus") (< . "lt") (* . "star")))
       => cdr)
     (else
      (apply string-append (cons "_E"
         (map (lambda (c)
          (string-append "x" (number->string (char->integer c) 16)))
          strl)))))
    ))
```

其他过程定义在 #link("https://okmij.org/ftp/Scheme/SXML-tree-trans.scm") 中。

== Scheme 的 XML 语法，兼论 XEXPR 之无效

下面讨论 Scheme 的 XML 语法，并与 W3C 技术说明所定义的 XEXPR 作比较。这种比较并不公平，因为 XEXPR 是一份无效的提案：比方说，它与它自己的 DTD 相矛盾。

原来，SXML 美化打印器足够通用，能给 Scheme 定义出明确的 XML 语法。这并不简单，下面的 Scheme 表达式或许可以说明这一点：

```scheme
(begin (append a (x y) '(b) '(c "d" 1 (f g) '(h i) `g () '() (()) j)))
```

它在很大程度上是上下文有关的。看上去像是应用的东西，如果前面有引号，其实可能是别的东西。引号里面的引号失去了特殊含义。XML 语法应当能够体现这些细微之处。

Ray Blaak 写道：

#quote(block: true)[
总的说来，我建议不要“随手”定义新的 XML 元素，而应有一组固定的、基本的 Scheme XML 元素（也许可以依照 Scheme 的文法），用户新的定义则作为适当元素的数据。例如，上面的例子也许可以得到：

```xml
<apply>
  <var>string-join</var>
  <list><str>foo</str><str>bar</str><str>baz</str></list>
  <str>:</str>
</apply>
```
]

下面的过程恰好满足你的愿望：

```scheme
(SRV:send-reply
  (post-order
   (with-input-from-string
     "(begin (string-join '(\"foo\" \"bar\" \"baz\") \":\"))"
    read)
  bind4))
```

其中 `bind4` 定义在本节的附录中，SXML 美化打印器定义在前一节中。

下面再举几个例子。和前面一样，用 `post-order` 函数和附录中定义的 `bind4` 绑定，把 Scheme 表达式转换成 XML；用 SSAX 解析器把 XML 变成 SXML。

```
Scheme: (begin (string-join '() ":" 'suffix))
XML:
<begin>
  <apply><var>string-join</var>
       <list/><str>:</str><qsymb>suffix</qsymb>
  </apply>
</begin>

SXML: (begin (apply (var "string-join") (list) (str ":") (qsymb "suffix")))
```

这个表达式的确可以在 Scheme 中求值，只要把 `str` 定义为恒等函数，把 `qsymb` 定义为 `string->symbol`，并让 `var` 成为特殊形式，在当前的词法环境中查找其参数的值：`(define-macro (var arg) (string->symbol arg))`。我们还假定，`apply` 的语法略有扩展（有些实现支持这种扩展）。

```
Scheme: (begin (append a (x y) '(b) '(c "d" 1 (f g) '(h i) `g () '() (()) j)))
XML:
<begin><apply><var>append</var>
  <var>a</var><apply><var>x</var><var>y</var></apply>
<list><qsymb>b</qsymb>
</list>
<list><qsymb>c</qsymb>
<str>d</str><num>1</num><list><qsymb>f</qsymb>
<qsymb>g</qsymb>
</list>
<list><qsymb>quote</qsymb><list><qsymb>h</qsymb>
<qsymb>i</qsymb>
</list>
</list>
<list><qsymb>quasiquote</qsymb>
<qsymb>g</qsymb>
</list>
<list/><list><qsymb>quote</qsymb><list/></list>
<list><list/></list>
<str>j</str></list>
</apply>
</begin>
```

注意，“`<list><list/></list>`”表示由一个空表组成的表。

```scheme
; SXML:
(begin
  (apply (var "append")
         (var "a")
         (apply (var "x") (var "y"))
         (list (qsymb "b"))
         (list (qsymb "c")
               (str "d")
               (num "1")
               (list (qsymb "f") (qsymb "g"))
               (list (qsymb "quote") (list (qsymb "h") (qsymb "i")))
               (list (qsymb "quasiquote") (qsymb "g"))
               (list)
               (list (qsymb "quote") (list))
               (list (list))
               (str "j"))))
```

同样，这也是能够求值的。

```
Scheme: (begin (((x 1) (y 2)) #f))
XML:
<begin><apply><apply><apply><var>x</var><num>1</num></apply>
<apply><var>y</var><num>2</num></apply>
</apply>
<false/></apply>
</begin>
SXML:
(begin
  (apply (apply (apply (var "x") (num "1")) (apply (var "y") (num "2")))
         (false)))
```

最后，来看阶乘函数：

```scheme
(begin
  (define fact (lambda (n) (if (positive? n) (* n (fact (- n 1))) 1)))
  (fact 5))
```

用 XML 可以这样来表达这个函数：

```xml
<begin><define><var>fact</var>
<lambda><args><var>n</var></args>
  <if><apply><var>positive?</var><var>n</var></apply>
   <apply><var>*</var><var>n</var>
       <apply><var>fact</var>
              <apply><var>-</var><var>n</var><num>1</num></apply>
        </apply>
   </apply>
   <num>1</num>
  </if>
</lambda>
</define>

<apply><var>fact</var><num>5</num></apply>
</begin>
```

必须强调，与 XEXPR 不同，上面的 XML 代码真的可以在很大程度上作有效性验证。例如，`<if>` 元素总是含有两个或三个子元素，这个事实可以写进 DTD。相比之下，XEXPR 把 `if` 定义为 `<!ELEMENT if (%expression;)*>`。这就任凭用户把 `if` 应用于任意多个子元素，而没有哪个 XML 解析器能发现错误。事实上，XEXPR 几乎根本无法验证。XEXPR 技术说明中给出的例子就是无效的。例如，该说明提到“`<add>1 2 3</add>`”。可是，XEXPR 的 DTD 定义了

```xml
<!ENTITY % expression "bind|define|get|set
                      |expr|add|subtract|multiply
                      |divide|string|integer|float
                      |true|false|nil|eq|neq|leq
                      |geq|lt|gt|and|or|not|if
                      |switch|do|while|print
                      |println">
<!ELEMENT add (%expression;)*>
```

根据定义，元素 `add` 的内容是元素内容。“`<add>1 2 3</add>`”中出现字符数据，是严重的违规（见 XML 推荐标准第 3 节的有效性约束“Element Valid”以及第 3.2.1 节）。W3C 竟允许个人发表违反自己的 DTD 的 XML 提案，实在可悲。XEXPR 还有更严重的问题：它没有形式定义。例如，提案的正文回避了作用域问题。根据 XEXPR，可以在函数内部定义函数，并把嵌套的函数作为外层函数求值的结果返回。这样的返回值中，自由变量在什么环境中绑定？是词法环境还是动态环境？XEXPR 提案对此只字未提，提案的定义因此不明确。与此形成鲜明对比，本文所讨论的 XML 片段是 Scheme 的另一种语法形式，而 Scheme 语言在 R5RS 中有明确的定义。因此，如果有人坚持要用 XML 来处理 XML，本文就提供了#emph[一种]有明确规定的办法。语言和语法都有严格的定义，得到的 XML 文档可以由解析器来验证。用上述过程把 SSAX 解析器的代码美化打印出来，就能把它变换成 XML 形式。这样，我们就真的有了能够解析和变换自身的 XML 代码。

=== 附录

```scheme
; 浅层地去掉 promise（只深入一层）
(define (unpromise arg)
  (cond
   ((procedure? arg) (arg))
   ((pair? arg)
    (map (lambda (arg) (if (procedure? arg) (arg) arg)) arg))
   (else arg)))

(define (do-eval arg)
  (cond
   ((procedure? arg) (arg))
   ((not (pair? arg)) arg)
   ((pair? (car arg))
    (cons (list "<apply>" (do-eval (car arg)) "</apply>\n")
          (do-eval (cdr arg))))
   (else
    (cons (do-eval (car arg)) (do-eval (cdr arg))))))

; 把 Scheme 的一个子集编译成 XML 的编译器
(define bind4
  `(
        ; 先处理特殊形式
    (quote
     ((*default*                ; 重新定义默认绑定
      . ,(lambda (trigger . value)
           (cons (lambda () (list "<qsymb>" trigger "</qsymb>\n")) value)))
      (quote                    ; 引号里面的引号失去特殊含义
       . ,(lambda (trigger . value)
            (cons (lambda () "<qsymb>quote</qsymb>") value))))
      .
      ,(lambda (trigger . value)
         (letrec ((listify
                   (lambda (val)
                     (cond
                      ((pair? val)
                       (lambda ()
                         (list "<list>"
                               (unpromise (map listify val)) "</list>\n")))
                      ((null? val) (lambda () "<list/>"))
                      ((procedure? val) val)
                      (else (error "wrong value: " val))))))
           (apply listify value))))
    (begin
      . ,(lambda (trigger . value)
           (list "<begin>" (do-eval value) "</begin>")))
    (if
     . ,(lambda (trigger . values)
          (lambda ()
            (list "<if>" (do-eval values) "</if>\n"))))
    (lambda
      . ,(lambda (trigger . values)
           (lambda ()
             (list "\n<lambda><args>" (unpromise (car values)) "</args>\n"
                   (do-eval (cdr values)) "</lambda>\n"))))
    (define
      . ,(lambda (trigger . values)
           (lambda ()
             (list "<define>" (unpromise (car values))
                   (do-eval (cdr values)) "</define>\n"))))
    (*text* . ,(lambda (trigger value)
       (lambda ()
        (cond
          ((number? value) (list "<num>" value "</num>"))
          ((eq? value #t) (list "<true/>"))
          ((eq? value #f) (list "<false/>"))
          (else (list "<str>" value "</str>"))))))
    (*default*
     . ,(lambda (trigger . values)
          ;(cerr "trigger: " trigger (if (procedure? values) "proc" values) nl)
          (cons (lambda () (list "<var>" trigger "</var>")) values)))
    ))
```
