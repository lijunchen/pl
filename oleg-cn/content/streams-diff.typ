#import "../common.typ": *

= 以流的方式比较两个 SXML 文档 <oleg-streams-diff>

#note[原文：#link("https://okmij.org/ftp/Scheme/streams-diff.txt")[Stream-wise processing (differencing) of two SXML documents]，2005 年 8 月 23 日发布在 ssax-sxml 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#SXML-diff")[Joint processing of two immutable SXML documents with update cursors]（已收入本文集的《XML 与 Scheme》）。]

如果能把树当作流来处理，比较树往往就更容易，因为可以齐步或以不同的步调走过两棵树。著名的“相同边缘”（same fringe）问题就是很好的例子：判定两棵树的边缘（即叶子的序列）是否相同。

本文描述一个不那么平凡的例子：检测两个 SXML 文档中对应段落的字符内容有何差别。为简单起见，假定两个文档的段落数相同。比较段落时，不理会标记的变化（如加上强调），也不理会字符内容怎样划分成字符串。例如，下面两个段落应当看作相同：

```scheme
(p "This" " " "is a " (strong "simple") " example!")
(p "This is a simple " (br) (em "example") "!")
```

段落包在什么样的节、章之中，也不理会。返回的结果是两个 SXML 文档，其中发生变化的段落都加了标注（包在元素 `changed` 中）。可见这个例子不仅涉及 SXML 文档的遍历，也涉及它的函数式更新。总之，本文着重说明怎样以（叠加的）流来处理数据。

这个例子的完整代码已提交到 SSAX-SXML 的 CVS 仓库，文件是 `SSAX/examples/streams-diff.scm`，很快就能通过 ViewCVS 看到。

把树或任何其他可枚举的数据结构变成流，最简单的办法是通过 zipper。Huet 的 zipper 见［1－2］中的参考文献。不过这里的 zipper 不一样：它和转换过程都不依赖于数据结构，只依赖于枚举器的#emph[接口]。它不是数据结构的导数（微积分意义上的），而是枚举器的导数。

除了按“自然次序”（即枚举的次序）走过数据结构之外，还能更新节点，返回改变了的数据结构。这是纯函数式的更新：原来的树完好无损，所以可以轻而易举地“回滚”更新。如果枚举器保持共享（见［3］），更新后的数据结构就与原来的数据结构共享尽可能多的内容。还可以给遍历中的某些点加上书签，反复地返回那里。

本文假定枚举器的接口如下：

```
ENUM :: TRAVERSAL-FN -> TREE
```

枚举器接受遍历函数

```
TRAVERSAL-FN :: NODE -> NODE
```

把它应用于所考虑的数据结构，返回（可能改变了的）数据结构。遍历函数接收当前节点，返回替换节点（可以与输入的节点相同）。

这里的 zipper 不过是带有两个成分的记录，即当前节点和使 zipper 前进的过程：

```scheme
(define-record-type *zipper*
      (make-zipper z-curr-node z-k)
      zipper?
      (z-curr-node curr-node)
      (z-k next))
```

把枚举器变成 zipper（也就是对枚举器“求导”）的过程非常简单：

```scheme
; enum->stream :: ENUM -> ZIPPER or TREE
(define (enum->stream enum)
  (reset (enum (lambda (node) (shift f (make-zipper node f))))))
```

它依靠定界 continuation 操作符 `shift` 和 `reset`［4］。这不足为奇，因为 Huet 的 zipper 实质上就是表示为数据结构的定界 continuation。

SXML 的遍历操作符 `pre-post-order` 是适合变成流的枚举器。其实更合适的是定义在 `SSAX/examples/sxml-to-sxml.scm` 中的 `pre-post-order`（因为它按确定的从左到右的次序遍历）。

于是，第一个例子是给 SXML 文档的各节依次编号。给定文档

```scheme
(define doc1
  '(*TOP*
     (Section (@)
       (p "par 1")
       (Section (@ (class "subsection"))
         (p "par 11")))
     (Section (@) (p "par 2"))))
```

希望得到

```scheme
(*TOP*
  (section
    (@ (counter 1))
    (p "par 1")
    (section
      (@ (counter 2) (class "subsection"))
      (p "par 11")))
  (section (@ (counter 3)) (p "par 2")))
```

也就是给每一节加上属性 `counter`。

完成这项工作的代码如下：

```scheme
(define (number-sections doc)
  (let loop
    ((counter 1)
     (cursor
       (enum->stream
         (lambda (traversal-fn)
           (pre-post-order doc
             `((*text* . ,(lambda (tag str) str)) ; 基本上就是恒等
                (*default* . ,(lambda x x))       ; 同上
                (Section
                  ((@ *preorder*        ; 节内的属性节点
                     . ,(lambda (tag . elems)
                          (cons tag (traversal-fn elems)))))
                  . ,(lambda x x))))))))          ; 其他情况，恒等
    (if (zipper? cursor)
      (loop (+ 1 counter)
        ((next cursor) `((counter  ,counter) . ,(curr-node cursor))))
      cursor                            ; 不是 zipper，那就是结果
      )))
```

看来 `pre-post-order` 与流式处理相得益彰。在样式表中定义感兴趣的节点，其余的由 zipper 来处理。在上面的例子中，流由所有 `Section` 节点的属性表组成。

使用前序，不仅可以依次移动，还可以上下左右移动，既能增加节点，也能删除节点。详见［2，3］。

现在来看主要的例子。假定有一个由段落（元素 `p`）组成的文档。段落可以包在其他元素中，如节和章。段落具有混合内容，既有文本，也有附加的标记，例如 `em`、字体标注等。假定有一个编辑过的文档：没有删去段落，也没有增加新的段落。不过，章节可能重新安排过，段落中的文本可能编辑过，标记可能有所增减。要做的是找出字符内容改变了的段落，给它们加上标注，也就是包在元素 `changed` 中。比较段落时，不理会标记的变化，也不理会字符内容怎样划分成字符串。

下面是一个 SXML 文档和编辑过的文档：

```scheme
(define docl
  '(*top*
     (Section 1
       (p "This" " " "is a " (strong "simple") " example!")
       (p "Second paragraph.")
       (p (@ (id "1")) "Third paragraph.")
       )))

(define docr
  '(*top*
     (Section 1
       (p "This is a simple " (br) (em "example") "!")
       (Section 11 (p "2nd" " paragraph."))
       (Section 12 (p "Third paragraph" "."))
       )))
```

加上标注之后，两个文档是：

```scheme
(*TOP*
  (section
    1
    (p "This" " " "is a " (strong "simple") " example!")
    (changed (p "Second paragraph."))
    (p (@ (id "1")) "Third paragraph.")))
(*TOP*
  (section
    1
    (p "This is a simple " (br) (em "example") "!")
    (section 11 (changed (p "2nd" " paragraph.")))
    (section 12 (p "Third paragraph" "."))))
```

定义在 `streams-diff.scm` 中的函数 `diff-cc`，把文档转换成字符流的流，比较起来就很容易了。顺便说一句，这里没有复制任何字符串。

== 参考资料

［1］#link("https://okmij.org/ftp/Scheme/zipper-in-scheme.txt")（已收入本文集的《Scheme 中的 zipper：遍历函数的导数》） \
［2］#link("http://www.haskell.org/pipermail/haskell/2005-April/015769.html") \
［3］#link("http://www.haskell.org/pipermail/haskell/2005-May/015844.html")

［4］Danvy 和 Filinski 的 `shift`/`reset` 实现见 `SSAX/lib/shift-reset.scm`，它应当能在任何 R5RS Scheme 系统上工作。对 Danvy/Filinski 代码的出色解释，见 Martin Gasbichler and Michael Sperber, Final Shift for Call/cc: Direct Implementation of Shift and Reset, ICFP'02: ACM SIGPLAN Notices, 37, N9, pp. 271-282.
