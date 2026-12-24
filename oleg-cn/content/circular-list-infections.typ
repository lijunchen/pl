#import "../common.typ": *

= 感染循环表：会自我感染的代码 <oleg-circular-list-infections>

#note[原文：#link("https://okmij.org/ftp/Scheme/circular-list-infections.txt")[Virus-like behavior in rings]，随代码存档于新闻组 comp.sources.misc 的 README 文件及 `virus.el`。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#self-infecting")[Self-propagating (infecting) Lisp Code]（已收入本文集的《Scheme 小小奇趣》）。]

comp.theory 上有过关于自修改程序（以及能玩这种把戏的语言）的讨论。这里再给出一个花样：自我感染的代码，也就是一个函数，每次调用都会感染（最终感染它自己），有点像计算机病毒的所作所为。我是在尝试用严格的 LISP 实现环即循环表时，偶然碰到这种（至少对我来说）不寻常的行为的，当时不过是做练习。我说的严格的 LISP，指的是没有变量，没有 `progn()`，也不在表的内部表示上作弊等等的 LISP，也就是 LISP 的一个纯函数式子集。

环是“无穷”数据结构的一个例子：与有限的表不同，环中任何元素总是既有前驱又有后继。因此，环是以“递归的”方式，用链节（link）来实现的。链节由一个链节值和一个函数组成，调用这个函数，就生成下一个链节。函数 `make-ring` 已经显出自我感染的特征：它生成一个数据结构，并把自己作为其中一部分插了进去。三个元素的环是这个样子：

```lisp
求值： (make-ring '(1 2 3))
结果： (1 (lambda nil (list 2 (function
(lambda nil (list 3 (function (lambda nil (make-ring (list 1 2 3))))))))))
```

最奇特的是函数 `reverse-order`。它并不重新排列整个环（那可能要花“无穷”长的时间 -:)），而只修改一个链节。但它也把自己插进了链节的“函数”部分。每当你想取得反转后的表的下一个元素，函数就感染下一个链节，如此等等。也就是说，它不动“宿主”的身体，只稍稍修改“DNA”，而“DNA”的每一次复制，都把感染一直传下去，传下去，再传下去。

完整的代码存档在 comp.sources.misc 中。存档由 README 文件（你正在读的就是）和 `virus.el` 文件组成。后者是处于 Lisp-Interaction 模式的 Emacs 缓冲区的快照。在这种模式下，可以输入表达式并求值，所以你会看到，表达式的下面紧接着就是求值的结果。程序是在 Emacs-18.58 上写的，在 Emacs-19.xx 上也能工作。

代码看起来也许像是 Emacs 专用的，其实不然，它就是普通的 Lisp（只不过我碰巧用 Emacs 作 Lisp 解释器）。代码非常初等，应当能在任何 Lisp 解释器上运行（也许一处都不用改），在 Scheme 上大概也行。

== 文件 virus.el

```lisp
;------------------------------------------------------------------------
;                       摆弄环，即循环表
;
; 环的一个链节是一个表，其中
; (car link) 是当前元素
; (car (cdr link)) 是一个函数，返回下一个链节

(defun Rcar (R)                         ; 环 R 的 car
  (car R))
Rcar

(defun Rcdr (R)                         ; 环 R 的 cdr，给出下一个链节
  (funcall (car (cdr R))))
Rcdr

; 把表变成环
; 注意，我们用同样的技巧，临时造出函数体，
; 再用 eval 把它变成函数

; 下面的代码绝对没法看懂。最好先求值
; (make-ring '(1 2 3))，弄明白这里在搞什么名堂

(defun make-ring (L)
  (defun quote-ring (L)
    (list 'function (list 'lambda '() (list 'make-ring (cons 'list L)))))
  (defun add-elem (L orig-L Res-list)
    (if (cdr L)
        (list 'list (car L) (list 'function
              (list 'lambda nil (add-elem (cdr L) orig-L Res-list))))
        (list 'list (car L) (quote-ring orig-L))
        ))
  (eval (add-elem L L nil)))
make-ring

(setq fg (make-ring '(1 2 3)))
(1 (lambda nil (list 2 (function (lambda nil (list 3 (function (lambda nil (make-ring (list 1 2 3))))))))))


; 几个操作环的函数

(defun nth (n R)                        ; R 的第 n 个元素，
  (if (= n 0)                           ; 从 0 开始编号
      (Rcar R)
    (nth (1- n) (Rcdr R))))
nth

(nth 0 fg)
1

(nth 1 fg)
2
                                        ; 把环中连续 no-elems 个
                                        ; 元素写进表里
(defun ring-to-list (no-elems R)
  (if (< no-elems 0)
      nil
    (append (list (Rcar R)) (ring-to-list (1- no-elems) (Rcdr R)))))
ring-to-list

(ring-to-list 7 fg)
(1 2 3 1 2 3 1 2)

; 把环向左旋转
(defun left-rotate (R) (Rcdr R))
left-rotate

(ring-to-list 7 (left-rotate fg))
(2 3 1 2 3 1 2 3)

(ring-to-list 7 (left-rotate (left-rotate fg)))
(3 1 2 3 1 2 3 1)


; 向右旋转
; 注意，不可能查出环中含有多少个元素
; （除非作弊，去摆弄环的内部表示）。的确，如果只有
; Rcar 和 Rcdr，就无法区分头和尾。
; 观察周期性也没有用。对任意 N>0，考虑由 N 个 1
; 后跟一个 0 组成的环：必须扫描环的 N+1 个元素，
; 才不会误以为这个环只由一个 1 组成。
; 无论如何，可以定义函数 right-rotate，不去求环的长度，
; 就返回向右旋转的环。不过，需要知道任何环的
; 最大大小。

(defconst max-ring-size 15 "任何环的最大“大小”")
max-ring-size

                                        ; 检查两个环是否
                                        ; 相同
(defun rings-the-same-p (R1 R2)         ; 如果多达 max-ring-size 个
  (defun the-same-up-to-n (n R1 R2)     ; 元素都相匹配，
    (or                                 ; 就认为两个环相同
     (= 0 n)
     (and
      (eq (Rcar R1) (Rcar R2))
      (the-same-up-to-n (1- n) (Rcdr R1) (Rcdr R2)))))
  (the-same-up-to-n max-ring-size R1 R2))
rings-the-same-p

(rings-the-same-p fg fg)
t

(rings-the-same-p (Rcdr fg) fg)
nil

                                        ; 向右旋转。我们利用了这样
                                        ; 一个事实：把环向左旋转
                                        ; 足够多次，就得到
                                        ; 向右旋转的环
                                        ; (left-rotate (right-rotate R)) = R
(defun right-rotate (R)
  (defun right-rotated-p (R1 R2)        ; R1 是不是向右旋转的 R2
    (rings-the-same-p (left-rotate R1) R2))
  (defun try-rotate (R1 R2)
    (let
        ((candidate (left-rotate R1)))
      (if (right-rotated-p candidate R2)
        candidate
        (try-rotate candidate R2))))
  (try-rotate R R))
right-rotate

(ring-to-list 7 (right-rotate fg))
(3 1 2 3 1 2 3 1)

(ring-to-list 7 (right-rotate (right-rotate fg)))
(2 3 1 2 3 1 2 3)


                                        ; 这不就像病毒在计算机
                                        ; 系统中传播吗？
(defun reverse-order (R)
  (list (Rcar R) (list 'lambda '()
                       (list 'reverse-order (list 'quote (right-rotate R))))))
reverse-order

(reverse-order fg)
(1 (lambda nil (reverse-order (quote (3 (lambda nil (make-ring (list 1 2 3))))))))

(ring-to-list 7 fg)
(1 2 3 1 2 3 1 2)

(ring-to-list 7 (reverse-order fg))
(1 3 2 1 3 2 1 3)

(ring-to-list 13 (make-ring '(1 2 3 4 5)))
(1 2 3 4 5 1 2 3 4 5 1 2 3 4)

(ring-to-list 13 (reverse-order (make-ring '(1 2 3 4 5))))
(1 5 4 3 2 1 5 4 3 2 1 5 4 3)
```
