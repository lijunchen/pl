#import "../common.typ": *

= 用 SXML 写 LaTeX/PDF 数学论文 <oleg-sxml-math>

#note[原文：#link("https://okmij.org/ftp/Scheme/sxml-math.txt")[Writing LaTeX/PDF mathematical papers with SXML]，2005 年 4 月 26 日发布在 ssax-sxml 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#Math-authoring")[Writing LaTeX/PDF mathematical papers with SXML]（已收入本文集的《XML 与 Scheme》）。]

我想介绍一个相当不平凡的例子：用 SXML 写一篇理论计算机科学论文。SXML 不仅帮助转写（手写的）数学记法；就连证明本身，也是在 Emacs/SXML 中作出来的，而不是在纸上。

这篇论文是一份技术报告：

How to remove a dynamic prompt: static and dynamic delimited continuation operators are equally expressible \
#link("http://www.cs.indiana.edu/cgi-bin/techreports/TRNNN.cgi?trnum=TR611")

它证明的是有关定界 continuation 的命题。严格的证明不可或缺，因为一涉及定界 continuation，直觉就常常失灵。

这篇论文的“主文件”见 #link("https://okmij.org/ftp/Scheme/impromptu-shift-tr.scm")。文件的第一部分是报告的 SXML 源码，第二部分是格式化程序，它把 SXML 转成 LaTeX（最终再由 LaTeX 构建出 PDF）。

和一般的理论论文一样，这份报告有相当多的希腊字母、各种花体符号、上标、下标和几种箭头。把 SXML 代码的片段与打印出来的（或在屏幕上看到的）技术报告中的相应位置加以比较，很有启发。

下面是 SXML 与 LaTeX 对照的一个例子，即引理 2 的陈述和证明。

SXML 源码：

```scheme
(p "Lemma 2.")
(peq #f
  ($ (red* (B (C (shift g (H (compose h' g f') (lambda (f) e)))))
           (shift g (H (lambda (x) (h' (g (B (C (f' x))))))
                       (lambda (f) e)))))
)

(pn "Informally, the translation image of " ($ (control f e)) " can be
lifted out of " ($ (B (C))) " with the latter context fragment added
to the captured continuation.  Indeed,")

(peq #f
 (align-left
  ($ (B (C (shift g (H (compose h' g f') (lambda (f) e))))))
  (explain "Definition of " ($ (B)))
  ($ (equiv ""
       (h' (reset (HV (C (shift g (H (compose h' g f') (lambda (f) e)))))))))
  (explain "(S2), along with the fact " ($ (HV e)) " may be subsumed ")
  (explain "as a part of a non-reset-crossing context " ($ (C)))
  ($ (red ""
       (h' (reset (let ((g (lambda (x) (reset (HV (C x))))))
                  (H (compose h' g f') (lambda (f) e)))))))
  (explain ($ (H a b)) " is a value, apply (S1) and then (H')")
  ($ (red* ""
       (let ((g (lambda (x) (reset (HV (C x))))))
         (shift g' (H (compose h' g' h' g f') (lambda (f) e))))))
  ($ (equiv ""
       (shift g' (H (lambda (x) (h' (g' (h' (reset (HV (C (f' x))))))))
                    (lambda (f) e)))))
  ($ (equiv ""
       (shift g' (H (lambda (x) (h' (g' (B (C (f' x))))))
                    (lambda (f) e)))))
))
```

生成的 LaTeX 代码：#footnote[译注　为便于排版，这里在原来很长的行中加了换行。]

```latex
Lemma 2.

\addvspace{\smallskipamount}\par\noindent{}\begin{tabular}{cr}
\parbox{4.4in}{\centering{}$\mathcal{B}\!\left[\mathcal{C}\!\left[\mathbf{shift}\;g.
\mathsf{H}\,(h'\,\cdot\,g\,\cdot\,f')(\lambda f.e)\right]\right]\,\vartriangleright^{*}
\,\mathbf{shift}\;g.\mathsf{H}\,(\lambda x.h'(g(\mathcal{B}\!\left[
\mathcal{C}\!\left[f'x\right]\right])))(\lambda f.e)$} & \\\end{tabular}

\addvspace{\smallskipamount}\noindent{}Informally, the translation
image of $\mathbf{control}\;f.e$ can be
lifted out of $\mathcal{B}\!\left[\mathcal{C}\!\left[\right]\right]$
with the latter context fragment added
to the captured continuation.  Indeed,

\addvspace{\smallskipamount}\par\noindent{}\begin{tabular}{cr}
\parbox{4.4in}{\centering{}\parbox[t]{8in}{\vspace{-\smallskipamount}\begin{tabbing}
$\mathcal{B}\!\left[\mathcal{C}\!\left[\mathbf{shift}\;g.\mathsf{H}\,(h'\,\cdot\,g
\,\cdot\,f')(\lambda f.e)\right]\right]$\\\{ Definition of $
\mathcal{B}\!\left[\right]$ \}\\$\,\equiv\,h'(\mathbf{reset}\;\mathsf{HV}\,(
\mathcal{C}\!\left[\mathbf{shift}\;g.\mathsf{H}\,(h'\,\cdot\,g\,\cdot\,f')(
\lambda f.e)\right]))$\\\{ (S2), along with the fact $\mathsf{HV}
\,e$ may be subsumed  \}\\\{ as a part of a non-reset-crossing context $
\mathcal{C}\!\left[\right]$ \}\\$\,\vartriangleright\,h'(\mathbf{reset}\;\mathrm{let}
\,g\!=\!\lambda x.\mathbf{reset}\;\mathsf{HV}\,(\mathcal{C}\!\left[x\right])
\,\mathrm{in}\,\mathsf{H}\,(h'\,\cdot\,g\,\cdot\,f')(\lambda f.e))$\\\{ $\mathsf{H}
\,ab$ is a value, apply (S1) and then (H') \}\\$\,\vartriangleright^{*}\,\mathrm{let}
\,g\!=\!\lambda x.\mathbf{reset}\;\mathsf{HV}\,(\mathcal{C}\!\left[x\right])
\,\mathrm{in}\,\mathbf{shift}\;g'.\mathsf{H}\,(h'\,\cdot\,g'\,\cdot\,h'\,\cdot\,g\,\cdot
\,f')(\lambda f.e)$\\$\,\equiv\,\mathbf{shift}\;g'.\mathsf{H}\,(\lambda x.h'(g'(h'(
\mathbf{reset}\;\mathsf{HV}\,(\mathcal{C}\!\left[f'x\right])))))(\lambda f.e)$\\$
\,\equiv\,\mathbf{shift}\;g'.\mathsf{H}\,(\lambda x.h'(g'(\mathcal{B}\!\left[
\mathcal{C}\!\left[f'x\right]\right])))(\lambda f.e)$\end{tabbing}
\vspace{-\medskipamount}}} & \\\end{tabular}
```

SXML->LaTeX 格式化程序与 SLaTeX 很不相同。我们关心的不是 Scheme 代码的排版。我们的目标，是把 Scheme 记法用作数学记法的一种易于键入、易于操作的实现。最后的结果必须是常规的数学记法：`(lambda (x) (f g))` 排成 $lambda x. f g$，`(compose f g h)` 排成 $f dot.c g dot.c h$，`(let ((x 1)) body)` 排成 $"let" x = 1 "in" italic("body")$，而变换后的 A 归约到变换后的 B，即 `(red* *A *B)`，排成 $overline(A) triangle.r^* overline(B)$。

引理 2 的证明不仅仅是用 SXML 转写下来的，它就是#emph[在] SXML #emph[中作出来的]。的确，计算机科学中的许多证明都以等价变换为基础：从源表达式开始，把其中某一部分换成另一个表达式，如此等等，直到得出目标表达式。换句话说，取源表达式，复制一份，加以改动；再复制，改动另一部分；依此类推。SXML 记法清楚地显示表达式的结构，而在 Emacs 中，又能突出显示括号中的子表达式，并作剪切和粘贴，好处极大。

SXML->LaTeX 格式化程序中不平凡的部分是对括号的处理。例如，`f` 对 `g` 的应用写作 `(f g)`，在顶层我们希望把它排成 $f g$，不要多余的括号。然而，如果这个应用出现在另一个应用中，如 `(h (f g))`，结果就必须是 $h (f g)$，现在括号是必需的。可是，`(C (f g))` 应当排成 $cal(C)[f g]$，`f g` 周围没有圆括号，因为上下文 `C` 有自己的方括号。

因此，排版的规则是：复杂上下文中的复杂表达式必须用圆括号括起来，否则就不应当括。于是，要判断是否需要括号，就必须知道上下文和表达式两方面的性质。上下文分为简单的和复杂的：顶层上下文是简单的，上下文 `(h \hole)` 是复杂的。表达式也分为简单的和复杂的：`(f g)` 复杂，`f` 简单。这种分类其实并不那么直截了当，例如，`(overbar (sub f "1"))` 也是#emph[简单]表达式。下标、上标、变换标记之类的装饰，可能使表达式看上去复杂，但不影响分类。还有一个微妙之处：我们把 `reset0` 排成 `\mathbf{reset_0}`，下标在装饰之内；另一方面，我们把 `(M1 x)` 排成 `\mathcal{M}_1[x]`，下标必须在 `mathcal` 的作用范围之外，否则就会排得面目全非。

数学表达式的排版由函数 `typeset-exp tag exp` 完成，它定义在文件 `impromptu-shift-tr.scm` 的后半部分。这个函数处理许多格式化杂务，例如把名字末尾的数字降为下标。表示变换的打头字符 `*` 自动翻译成上划线。这样，只用一条针对 `M` 的规则，就能把 `(*M1 x)` 排成 $overline(cal(M)_1)[x]$。

我差一点就用了 `shift`/`reset`，但最终还是决定采用简单的环境传递。如 Ariola、Herbelin 和 Sabry（ICFP04）所示，动态作用域是定界 continuation 所固有的。因此，函数 `typeset-exp` 依靠的是动态作用域，它以常规方式通过环境传递来实现。我们使用两个动态作用域的变量：`&paren`（布尔标志，表明上下文是否意味着需要外围的括号）和 `&decor`（装饰的表）。改写规则也是环境的一部分，是其中不变的部分。

下面是格式化应用 `(a b ...)` 的过程：

```scheme
(define (handle-app envp app)
  (let ((env (ext-paren envp #t))) ; 使用括号
    (let ((hd (handle env (car app))))
      (if (procedure? hd)
        (apply hd envp (cdr app))
        (add-paren envp
          (cons hd (map (lambda (x) (handle env x)) (cdr app))))))))
```

它接收当前的环境（`envp`，即父环境）和 `app`，后者是表 `(a b ...)`。过程用 `&paren` 到 `#t` 的绑定来扩展 `envp`，意思是应用的上下文是复杂的，所以表达式 `a`、`b` 等如果也复杂，就需要用括号括起来。然后，在这样扩展的环境中格式化 `a`、`b` 等各个部分；如果#emph[父]上下文 `envp` 有要求，就把结果用括号括起来。有一点使事情变得复杂：`a` 可能是“宏”。例如，`(let ((x 1)) body)` 虽然看上去像应用，其实是宏。在当前环境中，`let` 解析为过程：

```scheme
(let
  . ,(lambda (_)
       (lambda (envp bindings body)
         (let ((env (ext-paren envp #f)))
           (add-paren envp
             (list "\\mathrm{let}\\,"
               (handle env (caar bindings)) "\\!=\\!"
               (handle env (cadar bindings))
               "\\,\\mathrm{in}\\," (handle env body)))))))
```

我们把其余的参数传给该过程，让它来作格式化。`let` 宏特意把动态绑定 `&paren` 设为 `#f`：格式化 `let` 的主体时，不加外围的括号。
