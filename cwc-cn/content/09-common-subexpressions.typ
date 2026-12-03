#import "../common.typ": *

= 第 9 章 公共子表达式

当程序两次执行同一项计算时，可以复用第一次的结果，省去第二次计算。这称为“公共子表达式消除”。当然，要把它实现为一项优化，必须能够静态地识别出一个带有重复计算的操作序列。

我们说，如果运算符 #b[op];#sub[$2$]; 在由运算符 #b[op];#sub[$1$]; 绑定的变量 $v_(1)$ 的作用域内绑定了变量 $v_(2)$，并且我们可以在编译时算出 $v_(2)$ 总是与 $v_(1)$ 具有相同的值，那么我们就可以消除 #b[op];#sub[$2$];，并在所有地方用 $v_(1)$ 代换 $v_(2)$。因此，我们版本的公共子表达式消除（CSE）要求被消除的表达式必须在词法上被一个等价的表达式所支配。

作为例子，考虑 ML 表达式：

```sml
val z = a*b*c+a*b*c
```

它将被翻译为如下 CPS：

```sml
PRIMOP(*,[VAR a, VAR b], [u], [
 PRIMOP(*, [VAR u, VAR c], [v], [
  PRIMOP(*, [VAR a, VAR b], [w], [
   PRIMOP(*, [VAR w, VAR c], [x], [
    PRIMOP(+, [VAR v, VAR x], [z], [ ...
```

现在，运算符 #tt("PRIMOP(*,[VAR a, VAR b],[w]...)"); 位于由一个相同计算绑定的变量 $u$ 的作用域中。因此该运算符可以被删除，$w$ 的使用可以被替换为 $u$：

```sml
PRIMOP(*,[VAR a, VAR b], [u], [
 PRIMOP(*, [VAR u, VAR c], [v], [
   PRIMOP(*, [VAR u, VAR c], [x], [
    PRIMOP(+, [VAR v, VAR x], [z], [ ...
```

当然，现在 $x$ 的绑定是多余的，$x$ 可以被替换为 $v$ 的使用：

```sml
PRIMOP(*,[VAR a, VAR b], [u], [
 PRIMOP(*, [VAR u, VAR c], [v], [
    PRIMOP(+, [VAR v, VAR v], [z], [ ...
```

一个非常令人满意的结果！

根据 CPS 的作用域规则，如果变量 $w$ 的作用域中包含一个 #tt("FIX"); 运算符，那么由该 #tt("FIX"); 定义的函数的函数体也在 $w$ 的作用域中。这意味着公共子表达式消除可以跨越函数边界进行：

```sml
SELECT(i,v,w,
 . . .
  FIX([(f,[a,c], SELECT(i,v,u,B))],E)
```

从 $v$ 中选取第 $i$ 个字段在函数 $f$ 之外执行，然后在 $f$ 内部又重复执行。内层的 #tt("SELECT"); 可以被删除，并在 $B$ 中用 $w$ 代换 $u$。这意味着每次调用 $f$（从 $E$ 调用或从 $B$ 递归调用）都会有一些节省。我们忽略了 $w$ 可能必须从 $f$ 的闭包中读取这一事实，而那与刚被消除的 #tt("SELECT"); 一样昂贵！当然，如果 $f$ 是已知函数，就不会有这种开销，除非寄存器中多出的值 $w$ 导致溢出。

我们对 CSE 优化的作用域规则有些严格。有时存在两个互不支配的公共子表达式：

```sml
SWITCH(VAR v, [
   PRIMOP(+, [VAR a, VAR b], x, A),
   B,
   PRIMOP(+, [VAR a, VAR b], y, C)])
```

这里，操作 $a$ + $b$ 在 #tt("SWITCH"); 的两个不同分支中被执行。我们可能希望把 #tt("PRIMOP"); 提升到 #tt("SWITCH"); 之上，并在 $A$ 和 $C$ 中都使用其结果。然而，这样做有两个问题（如第 8 章关于提升的讨论中所述）：

1\. 如果最常执行的是分支 $B$，这会浪费时间；以及

2\. 加法可能溢出，而如果本应执行的是 $B$，就会得到错误的结果。

当然，对于诸如 #tt("SELECT"); 和 #tt("RECORD"); 这样的“纯”运算符，问题 2 并不存在。

然而，考虑下面的例子：

```sml
FIX([(f, [a,c], PRIMOP(+, [VAR x, VAR y], [z], [
                 PRIMOP(+, [VAR z, VAR a], [u], [
                  APP(VAR c, [VAR u])])]))],
    PRIMOP(+, [VAR x, VAR y], [w], [
     APP(VAR f, [VAR w, VAR k])]))
```

加法 $x$+$y$ 有两份拷贝，并且哪一个都不在另一个的作用域中。然而，绑定 $w$ 的#it[加法];完全可以合法地被提升到 #tt("FIX"); 之上：

```sml
PRIMOP(+, [VAR x, VAR y], [w], [
 FIX([(f, [a,c], PRIMOP(+, [VAR x, VAR y], [z], [
                  PRIMOP(+, [VAR z, VAR a], [u], [
                   APP(VAR c, [VAR u])])]))],
      APP(VAR f, [VAR w, VAR k]))])
```

这是允许的，因为任何通向 #tt("FIX"); 的控制路径都必然会通向其函数体的第一条指令；因此，在作用域规则允许的情况下，我们可以把指令从 #tt("FIX"); 的函数体中提升到其正上方。（作用域规则禁止这样做的唯一情况是所讨论的指令引用了由该 #tt("FIX"); 定义的某个函数。）

现在，$z$ 的绑定位于 $w$ 的作用域内，因此可以进行一次 CSE 优化：

```sml
PRIMOP(+, [VAR x, VAR y], [w], [
 FIX([(f, [a,c],  PRIMOP(+, [VAR w, VAR a], [u], [
                   APP(VAR c, [VAR u])]))],
      APP(VAR f, [VAR w, VAR k]))])
```

为了看到这类优化的威力，我们考虑循环不变量提升：即把循环中每次都计算相同值的一个计算移到循环之上，使它只执行一次。我们取如下循环：

```sml
let fun loop(0,s) = s
      | loop(i,s) = loop(i-1,a+b+s)
 in loop(n,0)
end
```

这（经过一些优化后）被翻译为如下 CPS：

```sml
FIX([(loop, [i, s, c],
           PRIMOP(ieql, [VAR i, INT 0], [
            APP(VAR c, [VAR s]),
            PRIMOP(-, [VAR i, INT 1], [j], [
             PRIMOP(+, [VAR a, VAR b], [x], [
              PRIMOP(+, [VAR x, VAR s], [y], [
               APP(VAR loop, [VAR j, VAR y, VAR c]
                                         )])])])]))],
    APP(VAR loop, [VAR n, INT 0, VAR k]))
```

我们希望提升循环不变的计算 $a$ + $b$，但我们不能确定 $n >$ 0，因此这一变换是不可能的。然而，β 展开阶段很可能会把循环的第一次迭代展开：

```sml
FIX([(loop, [i, s, c],
           PRIMOP(ieql, [VAR i, INT 0], [
            APP(VAR c, [VAR s]),
            PRIMOP(-, [VAR i, INT 1], [j], [
             PRIMOP(+, [VAR a, VAR b], [x], [
              PRIMOP(+, [VAR x, VAR s], [y], [
               APP(VAR loop, [VAR j, VAR y, VAR c])])])])]))],
 PRIMOP(ieql, [VAR n, INT 0], [
  APP(VAR k, [INT 0]),
  PRIMOP(-, [VAR n, INT 1], [j'], [
   PRIMOP(+, [VAR a, VAR b], [x'], [
    PRIMOP(+, [VAR x', INT 0], [y'], [
     APP(VAR loop, [VAR j', VAR y', VAR k])])])])]))
```

现在，若干操作——包括比较——都可以被提升到 #tt("FIX"); 之上；此外，加法 $x$ + 0 也可以被化简：

```sml
PRIMOP(ieql, [VAR n, INT 0], [
 APP(VAR k, [INT 0]),
 PRIMOP(-, [VAR n, INT 1], [j'], [
  PRIMOP(+, [VAR a, VAR b], [x'], [
   FIX([(loop, [i, s, c],
              PRIMOP(ieql, [VAR i, INT 0], [
               APP(VAR c, [VAR s]),
               PRIMOP(-, [VAR i, INT 1], [j], [
                PRIMOP(+, [VAR a, VAR b], [x], [
                 PRIMOP(+, [VAR x, VAR s], [y], [
                  APP(VAR loop, [VAR j, VAR y, VAR c])])])])]))],
        APP(VAR loop, [VAR j', VAR x', VAR k]))])])])
```

最后，$x$ 的绑定位于 $x^(\′)$ 的作用域内，因此可以进行一次 CSE 优化：

```sml
PRIMOP(ieql, [VAR n, INT 0], [
 APP(VAR k, [INT 0]),
 PRIMOP(-, [VAR n, INT 1], [j'], [
  PRIMOP(+, [VAR a, VAR b], [x'], [
   FIX([(loop, [i, s, c],
               PRIMOP(ieql, [VAR i, INT 0], [
                APP(VAR c, [VAR s]),
                PRIMOP(-, [VAR i, INT 1], [j], [
                 PRIMOP(+, [VAR x', VAR s], [y], [
                  APP(VAR loop, [VAR j, VAR y, VAR c])])])]))],
        APP(VAR loop, [VAR j', VAR x', VAR k]))])])])
```

这样，循环不变的计算 $a$ + $b$ 就被安全地提升到了循环之外。有意思的是，各个单独的变换——β 展开、代码提升、公共子表达式消除——都对循环一无所知！
