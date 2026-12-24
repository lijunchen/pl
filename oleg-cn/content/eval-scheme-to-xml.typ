#import "../common.typ": *

= 把 Scheme 求值成 XML/HTML <oleg-eval-scheme-to-xml>

#note[原文：#link("https://okmij.org/ftp/Scheme/eval-Scheme-to-XML.txt")[Evaluating Scheme to XML/HTML]，2000 年 7 月 27 日发布在新闻组 comp.lang.scheme 上，后来增补了注释。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#eval-SXML")[Evaluating SXML: XSL Transformations in Scheme]（已收入本文集的《XML 与 Scheme》）。]

John Clonts 写道：

#quote(block: true)[
我想做这样的事：

```scheme
(define john '(name "John Clonts"))
(define (xml expr)
   (define (name x)(string-append "<name>" x "</name>"))
   (eval expr))
(xml john)
```
]

看来更容易的办法，是实现 `eval` 的一部分，够达到目的就行。`string-append` 是昂贵的操作，最好推迟到最后一刻。事实上，不论“标记”多么复杂，只需应用它一次。标记“表达式”可以盘根错节，任意深地嵌套。下面的函数 `by-value` 实现了按值调用的求值器。整段代码看上去很像用 Scheme 自身写成的专用 Scheme 求值器。

```scheme
(define john '(name "John Clonts"))
(define (xml expr)
  (define (name x) `("<name>" ,x "</name>"))
  (define (p . x) `("<p>" ,@x "</p>"))
  (define (url ref caption) (list "<a href=\"" ref "\">"
                                  caption "</a>"))

  (define tags `((name . ,name) (p . ,p) (url . ,url)))

                       ; 给定 S 表达式 (tag args ...)
                       ; （称为“原子的”），把它看作应用，
                       ; 将标签（tag 所指称的过程）
                       ; 应用于参数。
                       ; 在原子表达式中，假定 args 都是 _值_。
  (define (my-apply atomic) ; 假定 atomic 形如 '(tag args ...)
    (or (pair? atomic)
        (error "argument must look like an application: " atomic))
    (let ((handler
           (cond
            ((assq (car atomic) tags) => cdr)
            (else (error "invalid tag: " (car atomic))))))
      (apply handler (cdr atomic))))

                          ; 把由片段组成的树转换成字符串
  (define (flatten-stringify tree)
    (let loop ((tree tree) (result '()))
      (cond
       ((null? tree) (apply string-append (reverse result)))
       ((pair? (car tree))
        (loop (cons (caar tree) (append (cdar tree) (cdr tree)))
              result))
       (else (loop (cdr tree) (cons (car tree) result))))))

                       ; 用按值语义“求值” expr。
                       ; 也就是说，把所有的应用归约成值；
                       ; 最深处的应用最先处理。
  (define (by-value expr)
    (if (not (pair? expr))
        expr
        (let ((new-expr (map by-value expr))) ; 先做嵌套的应用
          (if (symbol? (car new-expr))        ; 结果如果像应用，
              (my-apply new-expr)             ; 就执行它
              new-expr))))

  (flatten-stringify (by-value expr)))
```

```scheme
(xml john) => "<name>John Clonts</name>"
```

注意嵌套：

```scheme
(xml '((url "mypage.html" (name "John Clonts's page"))
       (p "my paragraph")))
=>
"<a href=\"mypage.html\"><name>John Clonts's page</name></a><p>my
paragraph</p>"
```

注意嵌套，以及过程 `p` 数目可变的“参数”：

```scheme
(xml `((p "par1") (p "par2") (p "This is " ,john " page")))
=>
"<p>par1</p><p>par2</p><p>This is <name>John Clonts</name> page</p>"
```

同上，但增加了一层分组：

```scheme
(xml `( ((p "par1") (p "par2")) (p "This is " ,john " page") ))
"<p>par1</p><p>par2</p><p>This is <name>John Clonts</name> page</p>"
```

下面是一个更好的例子。

```scheme
(define tree1
  '(html
    (head (title "Slides"))
    (body
     (p (@ (align "center"))
        (table (@ (style "font-size: x-large"))
               (tr
                (td (@ (align "right")) "Talks ")
                (td (@ (align "center")) " = ")
                (td " slides + transition"))
               (tr (td)
                   (td (@ (align "center")) " = ")
                   (td " data + control"))
               (tr (td)
                   (td (@ (align "center")) " = ")
                   (td " programs"))))
     (ul
      (li (a (@ (href "slides/slide0001.gif")) "Introduction"))
      (li (a (@ (href "slides/slide0010.gif")) "Summary")))
     )))
```

`tree1` 是 HTML 文档的 SXML 表示，Shriram Krishnamurthi 曾把这份文档用作例子。`tree1` 是数据结构！

下面的过程产生的结果，恰如所料：

```scheme
(SRV:send-reply
 (post-order tree1
   `((@
      ((*default*       ; 对属性的局部覆盖
        . ,(lambda (attr-key value) ((enattr attr-key) value))))
      . ,(lambda (trigger value) (list '@ value)))
     (*default* . ,(lambda (tag elems) (apply (entag tag) elems)))
     (*text* . ,(lambda (trigger str) str)) ; 字符串求值为自身
     ))
)
```

`post-order` 是按值调用的求值器。它按后序遍历由 SXML 表达式组成的树，把树变换成另一棵树。后者展平并转成字符串之后，就得到 HTML 或 XML。其实，如果结果是要写出去的，展平和转成字符串就只需“假想”，不必真的执行。上面代码的最后七行构成了一个通用解释器，能处理#emph[每一段] Scheme 化的 XML 或 HTML 代码。不需要预先声明标签。需要的话，仍然可以引入自定义的“不规则”标签。详情见 #link("https://okmij.org/ftp/Scheme/xml.html")（已收入本文集的《XML 与 Scheme》）。

自定义标签可以非常有用，例如：

```scheme
(define (mode-show-form arg-res)
  (SRV:send-reply
   (post-order
    `(html:begin "Retrieving SIGMET Advisories"
       (body (@ (BGCOLOR "#99ffcc") (TEXT "#000000")
                (LINK "#0000FF") (VLINK "#663399")
                (LEFTMARGIN "8") (TOPMARGIN "8"))
         (h1 "Retrieving SIGMET Advisories")
         (p ,(and (string? arg-res) arg-res))
         (form (@ (METHOD "POST") (ACTION ,(cgi#self-url)))
            (h3 (@ (align "center")) "Query all outstanding SIGMETs")
            "within "
            (my-input-text 3 ,(cgi#dist :as-name-value-io))
            " NM of a station "
            (my-input-text 4 ,(cgi#call_id :as-name-value-io))
            (br)
            (font (@ (size "-1"))
                  "i.e., within 100 nautical miles of a station KDFW")
            (br) "&nbsp;" (br)
            (b "Reported since")
            (my-input-text 5 ,(cgi#time-mod-since :as-name-value-io))
            " minutes ago"
            (p (input (@ (type "SUBMIT") (name "do-retrieve-by-station")
                         (value "Retrieve")))))
         (p (hr) ,(and (procedure? arg-res) arg-res))
         ))
                ; 变换规则
    `((@
      ((*default*       ; 对属性的局部覆盖
        . ,(lambda (attr-key value) ((enattr attr-key) value))))
      . ,(lambda (trigger value) (list '@ value)))
     (*default* . ,(lambda (tag elems) (apply (entag tag) elems)))
     (*text* . ,(lambda (trigger str) str))

                ; 自定义标签
                ; 处理 (my-input-text size other-attrs-string)
     (my-input-text . ,(lambda (tag elems)
                      (let ((size (and (pair? elems) (car elems))))
                        (assert (number? size))
         (list "<INPUT TYPE=TEXT " (cdr elems)
               " SIZE=" size " MAXLENGTH=" size ">\n"))))
                ; 处理顶层元素：
                ; 元素 (html:begin title <html-body>)
     (html:begin . ,(lambda (tag elems)
                      (let ((title (and (pair? elems) (car elems))))
                        (assert (string? title))
        (list "Content-type: text/html"         ; HTTP 头部
              "\n\n"                            ; 两个换行结束头部
              "<HTML><HEAD><TITLE>" title "</TITLE></HEAD>\n"
              (cdr elems)
              "</HTML>"))))
     ))
))
```
