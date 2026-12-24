#import "../common.typ": *

= 函数式语言中的面向对象，以及指针即闭包 <oleg-oop-in-fp>

#note[原文：#link("https://okmij.org/ftp/Scheme/oop-in-fp.txt")[Re: FP, OO and relations. Does anyone trump the others?] 与 #link("https://okmij.org/ftp/Scheme/pointer-as-closure.txt")[C pointer \<-\> Scheme closure: how to emulate & in Scheme]。前者于 1999 年 12 月 29 日发布在新闻组 comp.lang.smalltalk、comp.lang.functional 和 comp.lang.scheme 上，后者于 2002 年 2 月 26 日发布在 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/#pure-oo")[Purely-functional Object-Oriented System]（已收入本文集的《Scheme 杂集》）。]

== 用函数式语言实现面向对象系统

在函数式语言中实现面向对象系统，其实相当容易。

根据经典定义，“对象具有状态、行为和标识；相似对象的结构和行为定义在它们共同的类中；实例与对象这两个术语可以互换。”［见面向对象 FAQ，#link("http://www.cyberdyne-object-sys.com/oofaq2/")］

先看行为，它往往理解为能够给对象发送消息，而对象作出答复。换句话说，我们调用对象的分派函数，把消息的指示符连同其他参数一起传给它，该函数的结果就是答复。在外部世界看来，这个分派函数就是对象的表示，它#emph[就是]对象。对象还必须封装并维护状态，所以分派函数应当是闭包。至于标识，则要看分派函数是纯函数，还是能够响应某些消息而变更自己的状态（“封闭的”变量）。

1992 年，Ken Dickey 写了一篇引人入胜的论文“Scheming with Objects”［#link("ftp://ftp.cs.indiana.edu/pub/scheme-repository/doc/pubs/swob.txt")］。它的开头是这样的：“有一种说法，据说出自 Norman Adams：‘对象是穷人的闭包。’本文讨论什么是闭包，对象与闭包有何关系，用代码示例把这些抽象的想法具体化，并实现一个 Scheme 对象系统，解决沿途发现的问题。”

他的论文真的用 Scheme 实现了一个面向对象系统。不过它大量依靠自定义的语法形式，好让对象和类的定义尽可能看起来眼熟。下面的清单 1 给出一个轻便得多的版本，它有意只用 Scheme 最基本的构造，实现了一个基于委托的面向对象系统（如 Self 和 Javascript）。在清单 1 中，闭包不是纯的（它们能变更自己的状态）。不过，用纯函数式语言同样可以很容易地实现同一个面向对象系统，见清单 2；它用的还是 Scheme，不过只用其纯函数式的子集。清单 1 是另一篇（一直没有抽空写完的）帖子的一部分，那篇帖子谈的是逆变以及它为什么重要。

请注意，清单 2 演示了一个完备的面向对象系统，有封装、对象标识、继承和多态，而且没有赋值！

用函数式语言也可以实现有类和实例的两层面向对象系统。CLOS 就是一个非常先进的例子，它有泛型函数和多方法。

Marcin 'Qrczak' Kowalczyk 写道：

#quote(block: true)[
怎样定义一种范式能够模拟另一种范式？毕竟，用任何图灵完备的语言都能为任何实际的语言写出解释器。我们不会仅仅因为函数式语言和面向对象语言的编译器以 C 为目标语言，就说 C 语言能模拟函数式范式和面向对象范式。

我们希望翻译后的程序与实现语言“融合”得足够好。恐怕这只能是非常不形式化的……
]

Matthias Felleisen 写过一篇论文，讲的正是这个题目：“On the Expressive Power of Programming Languages”［#link("http://www.cs.rice.edu/CS/PLT/Publications/")］。他提出了一个有意思的形式定义，据此可以判断一门语言什么时候严格地比另一门语言更有表达力。例如，他#emph[证明了]按值调用的 lambda 演算的表达力严格弱于按名调用的 lambda 演算（如果我没有记错的话）。

*清单 1.* 一个简单的、基于委托的面向对象系统（有封装和继承）。对象的标识由谓词 `eq?` 判定。消息 `set-x!` 改变对象的状态，但不影响它的标识。

```scheme
(define (make-point-2D x y)
  (define (get-x) x)
  (define (get-y) y)
  (define (set-x! new-x) (set! x new-x))
  (define (set-y! new-y) (set! y new-y))
  (lambda (selector . args)     ; 分派器
      (case selector
        ((get-x) (apply get-x args))
        ((get-y) (apply get-y args))
        ((set-x!) (apply set-x! args))
        ((set-y!) (apply set-y! args))
        (else (error "don't understand " selector)))))

(define (make-point-3D x y z)
                ; 也就是说，point-3D _继承_ point-2D
  (let ((parent (make-point-2D x y)))
    (define (get-z) z)
    (define (set-z! new-z) (set! z new-z))
    (lambda (selector . args)
      (case selector
        ((get-z) (apply get-z args))
        ((set-z!) (apply set-z! args))
                ; 其余的一切都委托给父对象
        (else (apply parent (cons selector args)))))))

(define a-point-2D (make-point-2D 5 6))
(define a-point-3D (make-point-3D 7 8 9))
(a-point-2D 'get-x) => 5
(a-point-3D 'get-x) => 7
(a-point-2D 'set-y! 10)
(a-point-3D 'set-z! 11)
(a-point-2D 'get-y) => 10
(a-point-3D 'get-z) => 11
(define b-point-2D (make-point-2D 5 10))

        ; a-point-2D 与 b-point-2D 目前状态相同
(equal? (list (a-point-2D 'get-x) (a-point-2D 'get-y))
        (list (b-point-2D 'get-x) (b-point-2D 'get-y))) ==> #t

        ; 但它们是不同的对象
(eq? a-point-2D b-point-2D) ==> #f
```

*清单 2.* 同样的系统，但采用纯函数式风格。此外，下面的系统还实现了多态。每个消息都返回一个表：表头是处理了该消息、具有新状态的对象；表的其余部分是消息的结果（如果有的话）。判定对象的标识时，把谓词 `eq?` 应用于 `identify` 消息的结果。和前面一样，方法 `set-x` “改变”对象的状态，但保持它的标识；当然，这只是一种说法。代码见 #link("https://okmij.org/ftp/Scheme/pure-oo-system.scm")。

我还可以进一步阐述，不过天色已晚，我想回家了……

== C 的指针与 Scheme 的闭包

C 的指针，与能够响应消息 `ref` 和 `set` 的 Scheme 闭包，两者之间有着深刻的联系。这意味着，可以在 Scheme 中精确地模拟 `&` 的语义。另一方面，也可以说 C 有一种受限形式的闭包。

为了演示这种联系，本文把两个 C 代码片段几乎逐字地改写成 Scheme。这两个 C 示例依靠指针，让被调用的函数共享和变更调用者的局部变量。这种技术很容易推广，使之也支持指针算术。

需要使用指针的 C 代码：函数 `swap`

```c
void swap(int * px, int * py)
{
  int temp = * px;
  *px = * py;
  *py = temp;
}

int main(void)
{
  int x = 1, y = 2;
  printf("Before: x=%d y=%d\n",x,y);
  swap(&x,&y);
  printf("After: x=%d y=%d\n",x,y);
}
```

对指针解引用，可以读取它所指的值，也可以变更它所指的值。用 C 的术语说，指针可以解引用为右值或左值。在下面的 Scheme 代码中，我们更明确地区分这两种用法。反正在两种语言中，从语法上都能看出两者的差别。

上述片段用 Scheme 写成：

```scheme
(define (swap px py)
  (let ((temp (* px)))
    ((*= px) (* py))
    ((*= py) temp)))

(define (test1)
  (let ((x 1) (y 2))
    (for-each display
       (list "Before: x= " x " and y= " y #\newline))
    (swap (& x) (& y))
    (for-each display
       (list "After: x= " x " and y= " y #\newline))))

(test1)
```

`&` 的定义和重新定义的 `*` 见附录。

再举一个例子，这次用到指向指针的指针：

```c
void modify(int ** p, int * py)
{
  **p = *py * *py;
  *p = py;
}

int main(void)
{
  int x = 1, y = 2;
  int * px = &x;
  int ** pp = & px;
  printf("Before: x=%d y=%d **p=%d\n",x,y,**pp);
  modify(pp,&y);
  printf("After: x=%d y=%d **p=%d\n",x,y,**pp);
}
```

用 Scheme 做同样的事：

```scheme
(define (modify p py)
  ((*= (* p)) (* (* py) (* py)))
  ((*= p) py)
)

(define (test2)
  (let* ((x 1) (y 2)
        (px (& x))
        (pp (& px)))
    (for-each display
         (list "Before: x= " x " and y= " y " and **p=" (* (* pp)) #\newline))
    (modify pp (& y))
    (for-each display
         (list "After: x= " x " and y= " y " and **p=" (* (* pp)) #\newline))
))

(test2)
```

看起来一样，效果也真的一样。

=== 附录

```scheme
; 创建指针，确切地说，是相应的 Scheme 闭包

; 最初的文章使用下面的低级宏
;(define-macro (& x)
;  `(lambda (action)
;     (case action
;       ((ref) ,x)
;       ((set) (lambda (new-val) (set! ,x new-val))))))

; 用 syntax-rules 写成的同一个宏
(define-syntax &
  (syntax-rules ()
   ((& x)
    (lambda (action)
     (case action
       ((ref) x)
       ((set) (lambda (new-val) (set! x new-val))))))))

; 把指针解引用为右值

(define (p-ref ptr)
  (ptr 'ref))

; 把指针解引用为左值，并更新
; 它所指的变量

(define (*= ptr)
  (ptr 'set))

; 用 C 风格的解引用重载运算 *，
; 这样就可以写 (* p)，而不是 (p-ref p)

(let ((old-* *))
  (set! *
        (lambda args
          (if (and (pair? args) (null? (cdr args)) (procedure? (car args)))
              (p-ref (car args))
              (apply old-* args)))))
```
