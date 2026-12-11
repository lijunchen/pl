#import "../common.typ": *

= 第 5 章 到 CPS 的转换

做完语言特有的优化和表示决策之后，就要把被编译的程序转换为 continuation-passing style。做法是递归遍历源语言的抽象语法树；在 Standard ML of New Jersey 中，我们遍历的是 #it[lambda 语言];表达式，即抽象语法树的一个简化版本。

转换函数 $cal(F)$ 接收两个参数：一个 lambda 语言表达式 $E$，以及一个类型为 $italic("value") → italic("cexp")$ 的“continuation”函数 $c$。结果是一个 continuation 表达式：原来的 lambda 表达式转换为 CPS，并#it[嵌套在] $c$ 所产生的 continuation 表达式（#it[cexp];）之中。

函数 $c$ 不是目标语言（CPS）的 continuation 表达式，也不是#it[call-with-current-continuation];意义上的元语言 continuation。说它是 continuation，取的是一种较为非正式的意义：它只是作为参数传给 $cal(F)$ 的一个函数，由 $cal(F)$ 把它应用于参数 $E$ 的翻译结果。

== 5.1　变量与常量

要把变量 $v$ 转换为 CPS，只需把它交给 continuation：

#align(center)[
$cal(F)$(#tt("L.VAR"); $v \, c$) = $c$(#tt("VAR"); $v$)
]

注意，lambda 语言的变量和 CPS 语言的变量用的是同一种表示，即图 2.1 和图 4.1 中的 #tt("var");。这样做并非必需，但能让 $cal(F)$ 的实现少些啰嗦。还要注意，为了与 CPS 运算符区分，本章中 lambda 语言的运算符都带有前缀 “#tt("L.");”。

数值常量的转换与变量的转换完全一样：

#align(center)[
$cal(F)$(#tt("L.REAL"); $r \, c$) = $c$(#tt("REAL"); $r$) \
$cal(F)$(#tt("L.INT"); $i \, c$) = $c$(#tt("INT"); $i$)
]

我们选择把单字符字符串表示为非装箱整数（即 ASCII 字符码），而把空字符串和多字符字符串表示为指针（即 CPS 的 #tt("STRING"); 对象）。这种双重表示是否划算，尚有争议：它为单字符字符串节省了空间和时间，代价是要不断检查操作数用的是哪种表示。这种双重表示绝不是 CPS 语言或运行时系统强加的，只是我们在表示 ML 程序时所做的一个选择。无论如何，到 CPS 的转换并不太难：

#align(center)[
$cal(F)$(#tt("L.STRING"); $s \, c$) = $c$(if size$(s) = 1$ then #tt("INT");(ord($s$)) else #tt("STRING"); $s$)
]

== 5.2　记录与选择

构建记录以及从记录中选取都比较直接。我们注意不产生空的（零长度的）记录，因为运行时系统不喜欢它们；空记录改用整数零来表示：

#align(center)[
$cal(F)$(#tt("L.RECORD nil");$\, c$) = $c$(#tt("INT"); 0) \
$cal(F)$(#tt("L.RECORD"); $arrow(A) \, c$) = $cal(F)_(l)$($arrow(A) \, λ arrow(a) \.$#tt("RECORD");(map($λ v \.$($v \,$ #tt("OFFp"); 0)) $arrow(a) \,$ #b[x];$\, c$(#tt("VAR"); #b[x];)))
]

在非平凡的情形中，$arrow(A)$ 是一个 lambda 表达式列表。辅助函数 $cal(F)_(l)$ 转换这个列表，把各个结果绑定到一个 CPS 变量列表 $arrow(a)$ 上。函数 $λ arrow(a) \. \. \.$ 产生一个 #tt("RECORD"); #it[cexp];；而 $cal(F)_(l)(arrow(A) \, \. \. \.)$ 产生的 #it[cexp]; 绑定了变量 $arrow(a)$，$cal(F)_(l)$ 就把这个 #tt("RECORD"); 放在该 #it[cexp]; 的内部。因此，上式中的 #tt("RECORD"); 处于其所有参数的作用域之内。这里创建了一个新变量 #b[x];：形式上它由 #tt("RECORD"); 运算符绑定，用来保存新创建的记录，然后被传给 $c$。我们用粗体表示新引入到表达式中的 CPS 变量。注意，变量 $arrow(a)$ 并不是在这里新引入的；它们是在对 $cal(F)$ 的递归调用中创建的，再作为参数传给#it[元变量] $arrow(a)$——这一点颇为微妙，读者知道了也许有帮助，也许没有。所谓#it[元变量];，是指编译器的变量，而不是被编译代码的变量。

$cal(F)_(l)$ 的定义是

#align(center)[
$cal(F)_(l)(arrow(A) \, c) =$ let $g$($E$#tt("::");$arrow(R) \, arrow(w)$) = $cal(F)$($E \, λ v \. g$($arrow(R) \, v$#tt("::");$arrow(w)$)) \
$g$(#tt("nil");$\, arrow(w)$) = $c$(reverse $arrow(w)$) \
in $g$($arrow(A) \,$ #tt("nil");)
]

$cal(F)$ 依次转换列表 $arrow(A)$ 中的每个表达式，然后由 continuation $(λ v \. \. \.)$ 转换其余的表达式。全部转换完毕后，变量列表 $arrow(w)$ 就保存了所有结果（注意 $arrow(w)$ 是倒序累积的，需要反转）。这时就可以把原来的列表 continuation $c$ 应用于这个变量列表。

从记录中选取相当容易：

#align(center)[
$cal(F)$(#tt("L.SELECT");($i \, E$)$\, c$) = $cal(F)$($E \, λ v \.$#tt("SELECT");($i \, v \,$ #b[w];$\, c$(#tt("VAR"); #b[w];)))
]

要对“从表达式 $E$ 中选取”求值，必须先（通过调用 $cal(F)$）对 $E$ 求值，然后才能应用 CPS 的 #tt("SELECT"); 运算符。凡是说“转换”的地方，都可以换成“求值”；这样往往更容易想象程序运行时会发生什么。

和上面一样，$w$ 是一个新造的、不在别处出现的变量，用来保存新取出的值。

这里举个例子可能会有帮助。我们来翻译 ML 表达式 #tt("(4,#1(m))");，它翻译为 lambda 语言是：

```sml
L.RECORD[ L.INT 4, L.SELECT(0, L.VAR m) ]
```

（回想一下，记录字段在 ML 中从 #tt("#1"); 开始编号，在 lambda 语言和 CPS 中则从 0 开始）。然后，我们在上下文 $c_(0)$ 中对它应用 $cal(F)$：

#align(center)[
$cal(F)$(#tt("L");$\.$#tt("RECORD");\[#tt("L");$\.$#tt("INT 4");$\,$ #tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\, c_(0)$) = \
$cal(F)_(l)$(\[#tt("L");$\.$#tt("INT 4");$\,$ #tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\,$ \
$λ arrow(a) \.$#tt("RECORD");(map($λ v \.$($v \,$ #tt("OFFp"); 0)) $arrow(a) \,$ #b[x];$\, c_(0)$(#tt("VAR"); #b[x];)))
]

令上式中的 $c_(1)$ = $λ arrow(a) \. \. \.$ ($\. \. \.$ #b[x];))，则有：

#align(center)[
$cal(F)_(l)$(\[#tt("L");$\.$#tt("INT 4");$\,$ #tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\, c_(1)$) = \
$g_(c_(1))$(\[#tt("L");$\.$#tt("INT 4");$\,$ #tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\,$ #tt("nil");) = \
$cal(F)$(#tt("L");$\.$#tt("INT 4");$\, λ v \. g_(c_(1))$ (\[#tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\,$ \[$v$\])) = \
($λ v \. g_(c_(1))$ (\[#tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\,$ \[$v$\])) (#tt("INT"); 4) = \
$g_(c_(1))$(\[#tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)\]$\,$ \[#tt("INT 4");\]) = \
$cal(F)$(#tt("L");$\.$#tt("SELECT");(#tt("0");$\,$ #tt("L");$\.$#tt("VAR m");)$\, λ v \. g_(c_(1))$ (#tt("nil");$\, v$ :: \[#tt("INT"); 4\])) = \
$cal(F)$(#tt("L");$\.$#tt("VAR m");$\, λ u \.$#tt("SELECT");(#tt("0");$\, u \,$ #tt("w");$\, g_(c_(1))$(#tt("nil");$\,$ \[#tt("VAR w");$\,$ #tt("INT 4");\]))) = \
#tt("SELECT");(#tt("0");$\,$ #tt("VAR m");$\,$ #tt("w");$\, g_(c_(1))$(#tt("nil");$\,$ \[#tt("VAR w");$\,$ #tt("INT 4");\])) = \
#tt("SELECT");(#tt("0");$\,$ #tt("VAR m");$\,$ #tt("w");$\, c_(1)$(\[#tt("INT 4");$\,$ #tt("VAR w");\])) = \
#tt("SELECT");(#tt("0");$\,$ #tt("VAR m");$\,$ #tt("w");$\,$ \
#tt("RECORD");(\[(#tt("INT 4");$\,$ #tt("OFFp 0");)$\,$ (#tt("VAR w");$\,$ #tt("OFFp 0");)\]$\,$ #tt("x");$\, c_(0)$(#tt("VAR x");)))#footnote[译注　原书最后三步中 #tt("SELECT"); 的第一个参数误作 #tt("i");，这里按前一步改为 #tt("0");。]
]

注意，$u$ 和 $v$ 不像 #tt("m"); 和 #tt("w"); 那样是 CPS 的变量。元变量 $v$ 被绑定到 CPS 常量 #tt("INT 4");，而 $u$ 被绑定到 CPS 变量 #tt("VAR m");。

== 5.3　原始算术运算符

原始运算符（#it[primop];）可以按返回结果的数目以及是否分支来分类，大致有四类：

1\. 接收 $n$ 个参数、返回一个结果、并且只以一种方式继续的运算符。这包括所有算术运算符，如整数加、整数取负、浮点乘，也包括从 ref 单元读取之类的运算符。

2\. 接收 $n$ 个参数、不返回结果、并且只以一种方式继续的运算符。这些运算符（ref 赋值、数组更新、设置当前异常处理器）只是为了对存储的副作用而执行。

3\. 接收 $n$ 个参数、不返回结果、并以两种方式之一继续的运算符。这些是条件分支：整数大于、浮点小于、是否装箱？等等。

4\. 需要特殊翻译的不寻常运算符，如#it[call-with-current-continuation];。

每一类运算符，依其参数是一个还是多个，又以两种方式之一转换为 continuation-passing style。原因在于，Standard ML（以及 mini-ML）的多参数函数（形式上）只传一个参数，即由各实际参数组成的 $n$ 元组；但只有一个实际参数时，就省去 $n$ 元组。下面是单参数算术原始操作的情形：

#align(center)[
$cal(F)$(#tt("L.APP");(#tt("L.PRIM"); $i \, E$)$\, c$) = $cal(F)$($E \, λ v \.$#tt("PRIMOP");($i \,$ \[$v$\]$\,$ \[#b[w];\]$\,$ \[$c$(#tt("VAR"); #b[w];)\]))
]

其中，像往常一样，粗体变量 #b[w]; 是一个新的、不同的变量。

如果 lambda 语言的原始操作出现在其他上下文中（即没有直接应用于参数），可以先在 lambda 语言中做一次逆 η 归约，使之匹配上面的模式：

#align(center)[
#tt("L.PRIM"); $i$ $→$ #tt("L.FN");(#b[x];$\,$ #tt("L.APP");(#tt("L.PRIM"); $i \,$ #tt("L.VAR"); #b[x];))
]

如果一个 $n$ 参数原始操作（$n > 1$）应用于一个记录，转换很简单：

#align(center)[
$cal(F)$(#tt("L.APP");(#tt("L.PRIM"); $i \,$ #tt("L.RECORD"); $arrow(A)$)$\, c$) = $cal(F)_(l)$($arrow(A) \, λ arrow(a) \.$#tt("PRIMOP");($i \, arrow(a) \,$ \[#b[w];\]$\,$ \[$c$(#tt("VAR"); #b[w];)\]))
]

这里 $arrow(A)$ 是 $n$ 个参数表达式的列表，$arrow(a)$ 是保存其求值结果的变量列表。

如果一个 $n$ 参数原始操作应用于记录以外的东西，可以先在 lambda 语言中做一个简单的变换；为便于阅读，我们改用源语言来写这一变换：

#align(center)[
#tt("p");$(E) →$ #tt("let val"); $(v_(1) \, v_(2) \, \. \. \. \, v_(n)) = E$ #tt("in p");$(v_(1) \, v_(2) \, \. \. \. \, v_(n))$ #tt("end");
]

当然，在 lambda 语言中，#tt("let"); 和模式匹配要用 #tt("FN");、#tt("APP"); 和 #tt("SELECT"); 运算符来表达。

对于不返回结果的原始操作，转换算法 $cal(F)$ 只是把一个占位符 (0) 传给 continuation $c$：

#align(center)[
$cal(F)$(#tt("L.APP");(#tt("L.PRIM"); $i \, E$)$\, c$) = $cal(F)$($E \, λ v \.$#tt("PRIMOP");($i \,$ \[$v$\]$\,$ \[ \]$\,$ \[$c$(#tt("INT"); 0)\]))
]

转换完成后还要优化 CPS 表达式；在大多数上下文中，占位符 #tt("INT"); 0 很可能在那时就被消除。

接收多个参数、或需要逆 η 归约的无结果原始操作，所用的变换与返回结果的算术原始操作相同。赋值（#tt(":=");）和 #tt("update"); 就属于这一类原始操作。

下面考虑分支原始操作。在 ML（以及 mini-ML）中，诸如 $>$ 和 = 之类的比较运算符返回一个布尔结果；布尔类型只是一个数据类型，带有两个常量构造子 #tt("false"); 和 #tt("true");，分别表示为整数 0 和 1。而在 CPS 语言中，比较原始操作不返回结果，而是从两个不同的 continuation 中选择一个。为了弥合这一细微的语义差距，我们让这两个 continuation 分别把 1 和 0 传给原来的 continuation。

先看单参数情形，例如测试 $x$ 是否表示为指针的 #tt("boxed");$(x)$。一种朴素的方法是：

#align(center)[
$cal(F)$(#tt("L.APP");(#tt("L.PRIM"); $i \, E$)$\, c$) = $cal(F)$($E \, λ v \.$#tt("PRIMOP");($i \,$ \[$v$\]$\,$ \[ \]$\,$ \[$c$(#tt("INT"); 1)$\, c$(#tt("INT"); 0)\]))
]

这并不完全正确：$c$ 是一个构造 CPS 表达式的元语言函数，把它应用于两个不同的参数，会产生同一 CPS 代码的两份不同拷贝，代码规模可能因此指数级膨胀。我们必须做到只调用 $c$ 一次：先定义一个 CPS 函数，其函数体包含表达式 $c$，然后写出对该函数的两次应用：

#align(center)[
$cal(F)$(#tt("L.APP");(#tt("L.PRIM"); $i \, E$)$\, c$) = \
$cal(F)$($E \, λ v \.$#tt("FIX");(\[(#b[k];$\,$ \[#b[x];\]$\, c$(#tt("VAR"); #b[x];))\]$\,$ #tt("PRIMOP");($i \,$ \[$v$\]$\,$ \[ \]$\,$ \[#tt("APP");(#tt("VAR"); #b[k];$\,$ #tt("INT"); 1)$\,$ \
#tt("APP");(#tt("VAR"); #b[k];$\,$ #tt("INT"); 0)\])))
]

对于多参数比较运算符，以及需要逆 η 归约的运算符，变换与算术运算符的类似。

原始操作 #tt("callcc");（call-with-current-continuation）和 #tt("throw");（调用一个 continuation）的转换在 5.9 节中讨论。

== 5.4　函数调用

lambda 语言中的一个函数定义翻译为 CPS 语言中的一个函数定义。不过，CPS 函数多接收一个参数：函数退出时要调用的 continuation #b[k];。把这个 continuation 函数应用于 lambda 函数的结果，这一步现在是显式的：

#align(center)[
$cal(F)$(#tt("L.FN");$(v \, E)\, c$) = #tt("FIX");(\[(#b[f];$\,$ \[$v \,$ #b[k];\]$\, cal(F)$($E \, λ z \.$#tt("APP");(#tt("VAR"); #b[k];$\,$ \[$z$\])))\]$\, c$(#tt("VAR"); #b[f];))
]

这个函数取名为 #b[f];，接收（原来的）参数 $v$ 以及一个 continuation 参数 #b[k];。#b[f]; 的函数体由转换 $E$ 得到：$E$ 完成时，会把结果绑定到某个变量 $z$（或产生某个常量 $z$），然后把 #b[k]; 应用于它。最后，我们把 $c$ 应用于 #b[f];，把这个函数交给期待它的上下文。

要翻译 lambda 语言的函数调用，必须定义一个 continuation 函数 #b[r];，作为“返回地址”。lambda 函数 $F$ 和 lambda 参数 $E$ 都必须求值，求得的值分别用 $f$ 和 $e$ 指代。然后，CPS 语言的 #tt("APP"); 把函数 $f$ 应用于参数 $e$ 和 continuation $r$。

#align(center)[
$cal(F)$(#tt("L.APP");$(F \, E)\, c$) = \
#tt("FIX");(\[(#b[r];$\,$ \[#b[x];\]$\, c$(#tt("VAR"); #b[x];))\]$\, cal(F)$($F \, λ f \. cal(F)$($E \, λ e \.$#tt("APP");($f \,$ \[$e \,$ #tt("VAR"); #b[r];\]))))
]

== 5.5　相互递归函数

lambda 语言和 CPS 语言都能定义一组相互递归、在某个有限作用域内可见的函数，因此转换并不困难：

#align(center)[
$cal(F)$(#tt("L.FIX");$(arrow(h) \, arrow(b) \, E)\, c$) = #tt("FIX");$(g(arrow(h) \, arrow(b))\, cal(F)(E \, c))$
]

其中函数 $g$ 被应用于函数名列表和函数体列表：

#align(center)[
$g$($h_(1)$#tt("::");$arrow(h) \,$ #tt("L.FN");$(v \, B)$#tt("::");$arrow(b)$) = ($h_(1) \,$ \[$v \,$ #b[w];\]$\, cal(F)$($B \, λ z \.$#tt("APP");(#tt("VAR"); #b[w];$\,$ \[$z$\])))#tt("::");$g(arrow(h) \, arrow(b))$ \
$g$(#tt("nil");$\,$ #tt("nil");) \= #tt("nil");
]

== 5.6　数据构造子

lambda 语言有专门的运算符来应用数据构造子，CPS 语言则没有。翻译时，我们先用 lambda 语言的 #tt("RECORD"); 等运算符改写构造子应用，再把改写结果翻译为 CPS。由于每个构造子的表示都已经确定，这相当简单：

#align(center)[
$cal(F)$(#tt("L.CON");(#tt("CONSTANT"); $i \, E$)$\, c$) \= $cal(F)$(#tt("L.INT"); $i \, c$) \
$cal(F)$(#tt("L.CON");(#tt("TAGGED"); $i \, E$)$\, c$) \= $cal(F)$(#tt("L.RECORD");\[$E \,$ #tt("L.INT"); $i$\]$\, c$) \
$cal(F)$(#tt("L.CON");(#tt("TRANSPARENT");$\, E$)$\, c$) \= $cal(F)(E \, c)$ \
$cal(F)$(#tt("L.CON");(#tt("TRANSB");$\, E$)$\, c$) \= $cal(F)(E \, c)$ \
$cal(F)$(#tt("L.CON");(#tt("TRANSU");$\, E$)$\, c$) \= $cal(F)(E \, c)$
]

常量构造子就表示为一个整数。带标记的构造子是一个二元素记录；我们任意规定值在第一位，标记在第二位。透明构造子（有三种）对它们所应用的表达式没有任何影响。

用于异常类型的变量标记构造子，表示稍微复杂一些：标记不是常量整数，而要从某个变量出发，沿一条 #tt("SELECT"); 路径找到。这对应于如下情形：在另一个 ML 模块中定义的异常被应用于一个参数；要从那个模块中取出异常构造子，可能需要一连串选取。链 $(v \, p)$ 用 CPS 路径记法（#tt("SELp"); 和 #tt("OFFp");）来表达，可以直接用在经 CPS 转换的表达式中：

#align(center)[
$cal(F)$(#tt("L.CON");(#tt("VARIABLE");($v \, p$)$\, E$)$\, c$) = \
$cal(F)$($E \, λ w \.$#tt("RECORD");(\[($w \,$ #tt("OFFp"); 0)$\, (v \, p)$\]$\,$ x$\, c$(#tt("VAR"); x)))
]

最后是“常量”异常构造子，即在 ML 中不应用于参数的那些。它们的表示必须与带标记的异常构造子非常相似；事实上，必须用一个二元素记录，把它们应用于一个形式上的参数。这与普通数据类型的常量构造子不同。差别的根源在于：普通的常量构造子是小整数，可以与应用带标记构造子时所用的装箱记录区分开；而异常的常量构造子本身已经是指针（它们是 #it[string ref];），不容易与二元素记录区分开。

即便如此，何时创建这个二元素记录仍有选择：是在声明异常构造子时，还是在应用它时？构造子的每次应用都会产生操作上等价的记录，所以在声明时创建更为高效。因此，要“应用”一个常量异常构造子（于一个无关紧要的占位参数），只需取出已经存在的二元素记录：

#align(center)[
$cal(F)$(#tt("L.CON");(#tt("VARIABLEc");($v \, p$)$\, E$)$\, c$) = \
#tt("RECORD");(\[$(v \, p)$\]$\,$ #b[w];$\,$ #tt("SELECT");($0\,$ #b[w];$\,$ #b[x];$\, c$(#tt("VAR"); #b[x];)))
]

构建一个 #tt("RECORD"); 然后立即从中选取，只是为了形式上的需要：路径记法 $(v \, p)$ 很容易作为记录字段翻译为 CPS，而这里的 #tt("RECORD"); 和 #tt("SELECT"); 会被 CPS 优化阶段迅速优化掉。

还需要说明 lambda 语言的解构运算符（#tt("DECON");）如何转换为 CPS。这相当简单：对普通的带标记构造子，只需取出第一个元素（回想一下，标记是第二个元素）；对透明构造子，什么也不用做：

#align(center)[
$cal(F)$(#tt("L.DECON");(#tt("TAGGED");($i$)$\, E$)$\, c$) \= $cal(F)$(#tt("L.SELECT");$(0\, E)\, c$) \
$cal(F)$(#tt("L.DECON");(#tt("TRANSPARENT");$\, E$)$\, c$) \= $cal(F)(E \, c)$ \
$cal(F)$(#tt("L.DECON");(#tt("TRANSB");$\, E$)$\, c$) \= $cal(F)(E \, c)$ \
$cal(F)$(#tt("L.DECON");(#tt("TRANSU");$\, E$)$\, c$) \= $cal(F)(E \, c)$ \
$cal(F)$(#tt("L.DECON");(#tt("VARIABLE");$\, E$)$\, c$) \= $cal(F)$(#tt("L.SELECT");$(0\, E)\, c$)
]

当然，#tt("L.DECON"); 不能应用于用“常量”构造子 #tt("CONSTANT"); 和 #tt("VARIABLEc"); 构造的值。

== 5.7　case 语句

为 case 语句生成代码并不太难，因为大部分繁重的工作已经由“匹配编译器”完成（见 4.2 节和 4.5 节）。剩下的是 lambda 语言中简单的 #tt("SWITCH"); 运算符。它接收一个待求值的表达式，以及一个由“构造子–表达式”对组成的列表；哪个构造子匹配，就对与之配对的表达式求值。

还可以有一个默认情形，在没有构造子匹配时使用。如果没有默认情形，而显式情形又都不匹配，就是错误的。这与 Standard ML 不同：在 Standard ML 中，如果没有情形匹配，就会抛出系统定义的 “Match” 异常；而在 lambda 语言中，凡是不穷尽的匹配，都必须在 #tt("SWITCH"); 表达式中写入一个默认情形，显式抛出该异常。

最后，对于构造子数目有限的数据类型，#tt("SWITCH"); 运算符还有一个参数，列出该类型所有可能的构造子表示；据此可以消除无用的测试（即不可能违反的范围检查），有助于生成好的代码。

把 lambda 语言的 #tt("SWITCH"); 翻译为 CPS 并不完全平凡。首先，如果数据类型既有装箱构造子又有非装箱构造子，就必须测试参数的“装箱性”。然后，在非装箱情形中，必须把一个整数值与若干整数常量比较；在装箱情形中（如果装箱构造子不止一个），从二元素记录中取出标记字之后，情况也相同。

把一个值与若干整数比较，看它是哪一个（从而确定执行哪个 continuation），有几种方法。可以使用一串“比较并分支”，这等价于#it[线性查找];；可以递归地与范围内的中位整数比较，即使用#it[二分查找];；还可以使用#it[跳转表];，在常数时间内找到正确的 continuation。

如果只有少数几种情形，线性查找就很好；如果情形很多，并且稀疏地分布在整数的可能取值范围内，二分查找效果最好；如果情形很多且分布密集，跳转表效果最好。

这三种方法可以巧妙地结合起来 \[20\]：密集分布的情形聚成一“簇”，每一簇都有自己的跳转表；再用二分查找来确定测试值位于哪一簇中。很小的簇（例如少于五种情形）则使用线性查找。

我们实现了这一技术。这也许有些小题大做，因为大多数数据类型并没有太多构造子；但我们不希望含有大型数据类型（或对整数值的大型 case 语句）的程序因此吃亏。这样的程序常常是生成出来的，例如出自语法分析器生成器，以及其他以源代码为输出的程序。

有四种“特殊”数据类型具有无限多个构造子：整数、实数、字符串和异常类型，值得逐一讨论。

对整数的 switch 表达式，可以用与普通数据构造子相同的办法处理，即一棵由索引跳转组成的树。

对实数的 switch 表达式无法利用索引跳转，但当然可以使用二叉决策树，确保判定时间是情形数目的对数。不过，为了让交叉编译完全精确，Standard ML of New Jersey 目前在最终的机器码生成之前，不对浮点字面量作任何解释。因此，对实数的模式匹配，我们使用简单的（可能很慢的）线性查找。

我们把单字符字符串表示为非装箱的，其他所有字符串都表示为装箱的，所以对字符串的 switch 首先要测试参数的装箱性。非装箱情形像整数一样处理，很高效；装箱情形则用线性查找处理，其中要调用一个用 ML 编写的字符串相等函数，代价高昂。原则上，装箱情形可以使用基于单个字符或字符串长度的决策树，但我们没有费这个事。最后，异常构造子的标记值在编译时未知，因此不可能预先计算决策树，只能使用线性查找，逐一比较 ref 单元的指针。

== 5.8　异常处理

lambda 语言中用于异常处理的原语是 #tt("RAISE"); 和 #tt("HANDLE");：前者对一个 #it[exn]; 类型的表达式求值，然后抛出该异常；后者对其第一个参数求值，如果发生异常，就把第二个参数应用于该异常。第二个参数是一个类型为 $italic("exn") → A$ 的表达式，其中 $A$ 是第一个参数的类型。

这类异常处理器至少有两种实现方式。我们选择在存储中设置一个特定位置，存放当前异常处理器；每个异常处理器只是一个接收 #it[exn]; 参数的 continuation。#tt("HANDLE"); 只是在进入时安装一个新的异常处理器，在退出时重新安装先前的处理器。#tt("RAISE"); 只是把它的参数传给当前处理器。这种方法所需的原始运算符是 #it[get-handler];（取处理器）和 #it[set-handler];（设处理器）。这一方案有一个小变体，是对这个位置使用读取和赋值运算符；但我们选择了专门的运算符，这样异常处理器的实现就可以不同于普通的 ref，实现者有更多自由。特别地，可以用一个机器寄存器来保存当前的异常处理器 continuation。

另一种处理异常的方法，是给 CPS 中的每个函数增加一个额外的参数：当前异常处理器。函数可以不改动当前处理器，把它原样传给所调用的每个函数；也可以把另一个处理器传给所调用的函数，这样就“安装”了一个新处理器。这种方法至少与基于存储的方法一样高效，因为（在实现中）不改动的参数通常不需要任何指令就能传给另一个函数；而且，实现也许能更容易地优化对处理器的操纵。

然而，“额外参数”方法有一个严重的问题。典型机器上的算术运算符在溢出（或除以零）时会自动发出信号，而我们希望运行时系统能通过抛出一个 ML 异常来处理这个信号。为此，运行时系统必须能够找到异常处理器。如果处理器放在一个已知位置，运行时系统就能找到它；如果处理器只是一个函数参数，那么对程序的变换可能会把它藏到运行时系统无法理解的地方，或者改变它的表示，或者把它完全内联展开。

因此，#tt("HANDLE"); 的翻译必须先保存旧处理器 #b[h];；然后构造一个 continuation #b[k];，对应于整个 #tt("handle"); 表达式的上下文；再构造并安装一个新的异常处理器 #b[n];；最后执行 #tt("handle"); 表达式的第一个操作数 $A$，其 continuation 会重新安装 #b[h];，然后调用 #b[k];。

新处理器 #b[n]; 如果被调用，会先重新安装 #b[h];，然后对 #tt("HANDLE"); 表达式的第二个操作数 $B$ 求值，并以 #b[k]; 继续。

#align(center)[
$cal(F)$(#tt("L.HANDLE");$(A \, B)\, c$) = \
#tt("PRIMOP");(#tt("gethdlr");$\,$ \[ \]$\,$ \[#b[h];\]$\,$ \
#tt("FIX");(\[(#b[k];$\,$ \[#b[x];\]$\, c$(#tt("VAR"); #b[x];))$\,$ \
(#b[n];$\,$ \[#b[e];\]$\,$ #tt("PRIMOP");(#tt("sethdlr");$\,$ \[#tt("VAR"); #b[h];\]$\,$ \[ \]$\,$ \[ \
$cal(F)$($B \, λ f \.$#tt("APP");($f \,$ \[#tt("VAR"); #b[e];$\,$ #tt("VAR"); #b[k];\]))\]))\]$\,$ \
#tt("PRIMOP");(#tt("sethdlr");$\,$ \[#tt("VAR"); #b[n];\]$\,$ \[ \]$\,$ \
\[$cal(F)$($A \, λ v \.$#tt("PRIMOP");(#tt("sethdlr");$\,$ \[#tt("VAR"); #b[h];\]$\,$ \[ \]$\,$ \[#tt("APP");(#tt("VAR"); #b[k];$\,$ \[$v$\])\]))\])))
]

抛出异常要简单得多：

#align(center)[
$cal(F)$(#tt("L.RAISE"); $E \, c$) = $cal(F)$($E \, λ w \.$#tt("PRIMOP");(#tt("gethdlr");$\,$ \[ \]$\,$ \[#b[h];\]$\,$ \[#tt("APP");(#tt("VAR"); #b[h];$\,$ \[$w$\])\]))
]

我们先对异常值 $E$ 求值，求得的值用元变量 $w$ 指代；然后取出当前处理器 #b[h];，把它应用于 $w$。

== 5.9　call-with-current-continuation

Standard ML of New Jersey 有一组原语 \[37\]，程序可以用它们直接操纵自己的 continuation：

```sml
type 'a cont
val callcc : ('a cont -> 'a) -> 'a
val throw : 'a cont -> 'a -> 'b
```

表达式的 continuation 是一种抽象，表示系统将如何处理该表达式的值。例如，在表达式

```sml
if a orelse b then foo() else goo()
```

中，表达式 #tt("a orelse b"); 的 continuation 可以用文字描述为“如果值为真，就计算 foo()，否则计算 goo()，然后在 #b[if]; 表达式的上下文中继续”。表达式的 continuation 通常是隐含的，而有了原语 #tt("callcc");，程序员就可以捕获并使用这些 continuation。

#tt("callcc");（call-with-current-continuation）运算符接收一个函数作为参数，并把它应用于当前 continuation。类型为 $α$ 的表达式，其 continuation 的类型是 $α$ #it[cont];，并且是一等对象。要捕获上述 #tt("a orelse b"); 的 continuation，可以写#footnote[译注　原书下面一行末尾误作 #tt("goo");，漏了 #tt("()");，这里补上。]：

```sml
if callcc(fn k => a orelse b) then foo() else goo()
```

这里，#tt("callcc"); 应用的 continuation 绑定到 $k$，从而被捕获，但没有被使用。由于没有使用它，#tt("if"); 所测试的谓词就是表达式 #tt("a orelse b"); 的结果。要使用 continuation $k$，就必须用某个参数调用它；这时计算会继续下去，就好像该参数的值是 #tt("callcc"); 应用的结果一样。这称为向 continuation #it[抛出];一个值，做法是把 #tt("throw"); 应用于 continuation 和该值。

```sml
if callcc(fn k => (throw k false) orelse b) then foo() else goo()
```

这里向 continuation $k$ 抛出值 #it[false];，于是 #tt("orelse b"); 被直接忽略，#tt("callcc"); 应用返回 #it[false];，然后对 #tt("goo()"); 求值。

和 #tt("raise"); 表达式一样，#tt("throw"); 表达式返回的类型不受约束，原因也相同：这两种表达式都永远不会返回。

#tt("callcc"); 有一个不那么有趣的用途：代替异常处理器。例如，

```sml
exception Prod

fun prod l = let fun loop [] = 1
                   | loop(0::r) = raise Prod
                   | loop(a::r) = a * loop r
             in loop l handle Prod => 0
             end
```

可以用 #tt("callcc"); 写成如下形式：

```sml
fun prod l = callcc(fn exit =>
                       let fun loop [] = 1
                             | loop(0::r) = throw exit 0
                             | loop(a::r) = a * loop r
                       in loop l
                       end)
```

但 continuation 比异常处理器更一般，可以用来实现复杂的控制结构。第 17 章会进一步讨论这一点。

#tt("callcc"); 有一种朴素的（但有助于说明原理的）实现方法，就是以显而易见的方式抓取 continuation：

#align(center)[
$cal(F)_("naive")$(#tt("L.APP");(#tt("L.PRIM L.callcc");$\, F$)$\, c$) = \
#tt("FIX");(\[(#b[k];$\,$ \[#b[x];\]$\, c$(#tt("VAR"); #b[x];))\]$\, cal(F)$($F \, λ v \.$#tt("APP");($v \,$ \[#tt("VAR"); #b[k];$\,$ #tt("VAR"); #b[k];\]))) \
$cal(F)_("naive")$(#tt("L.APP");(#tt("L.PRIM L.throw");$\, E$)$\, c$) = \
$cal(F)$($E \, λ k \.$#tt("FIX");(\[(#b[f];$\,$ \[#b[x];$\,$ #b[j];\]$\,$ #tt("APP");($k \,$ \[#tt("VAR"); #b[x];\]))\]$\, c$(#tt("VAR"); #b[f];)))
]

#tt("callcc"); 表达式的上下文 $c$ 被抽象为一个函数 #b[k];$(x)$，它只是对 continuation 表达式 $c(x)$ 求值。然后，#tt("callcc"); 的参数 $F$ 被应用于 (#b[k];$\,$ #b[k];)。第一个 #b[k]; 是 $F$ 的“参数”，第二个是 $F$ 的“continuation”；因此，如果 $F$ 只是返回，#b[k]; 就是 continuation；如果 $F$ 向它的参数抛出值，#b[k]; 也是 continuation。#tt("callcc"); 的有趣用法，是让 $F$ 把 #b[k]; 保存在某个数据结构中，或者传给另一个函数。

至于 #tt("throw"); $E thin A$，就是把 $E$ 求值为一个 continuation 变量 $k$，再把 $k$ 应用于求值后的 $A$。定义中的 #tt("FIX"); 只是为了表达 ML 中柯里化的 #tt("throw"); 运算符。

朴素方法并不完全正确，因为我们希望每个 continuation 继承其创建者的异常处理器，而不是其调用者的。正确地操纵处理器之后，#tt("callcc"); 的翻译是#footnote[译注　原书下式中 $#b[k];^(\′)$ 的函数体中误作 #tt("APP");(#tt("VAR"); #b[k];$\,$ \[#tt("VAR"); #b[x];\])，但 #b[x]; 在此处并不在作用域内，这里改为 $#b[x];^(\′)$。]：

#align(center)[
$cal(F)$(#tt("L.APP");(#tt("L.PRIM L.callcc");$\, F$)$\, c$) = \
#tt("PRIMOP");(#tt("gethdlr");$\,$ \[ \]$\,$ \[#b[h];\]$\,$ \[ \
#tt("FIX");(\[(#b[k];$\,$ \[#b[x];\]$\, c$(#tt("VAR"); #b[x];))$\,$ \
($#b[k];^(\′) \,$ \[$#b[x];^(\′)$\]$\,$ #tt("PRIMOP");(#tt("sethdlr");$\,$ \[#tt("VAR"); #b[h];\]$\,$ \[ \]$\,$ \[ #tt("APP");(#tt("VAR"); #b[k];$\,$ \[#tt("VAR"); $#b[x];^(\′)$\])\]))\]$\,$ \
$cal(F)$($F \, λ v \.$#tt("APP");($v \,$ \[#tt("VAR"); $#b[k];^(\′) \,$ #tt("VAR"); #b[k];\])))\]) \
$cal(F)$(#tt("L.APP");(#tt("L.PRIM L.throw");$\, E$)$\, c$) = $cal(F)_("naive")$(#tt("L.APP");(#tt("L.PRIM L.throw");$\, E$)$\, c$)
]

注意，在这一表述中，#tt("throw"); 运算符不必知道对异常处理器的操纵。之所以要构造两个独立的函数 $k$ 和 $k^(\′)$，是因为如果 $f$ 只是直接返回（调用它的 continuation），返回后就不需要重置异常处理器——lambda 语言中的任何函数都保证，离开时处理器与进入时相同。由于 $k$ 本质上与 $c$ 相同，#tt("callcc"); 在许多情况下可以是尾递归的；如果使用 $k^(\′)$，就不会产生尾调用。

保存异常处理器还有一种方法：把每个具体化的 continuation（即每个由 #tt("callcc"); 保存的 continuation）表示为一对底层 continuation，一个用于正常调用，一个用作异常处理器。这样，#tt("throw"); 在调用正常 continuation 之前，就必须先安装异常处理器。其缺点是每次 #tt("callcc"); 都要多创建一个记录；但也有一个所谓的优点，就是可以写出一个函数

```sml
handler_of : 'a cont -> exn cont
```

用来取出任何具体化 continuation 的异常处理器。

然而，有 #tt("handler_of"); 这样的函数并不是好事。信号处理器可以随时抓取当前 continuation \[72\]；有了它，再加上 #tt("handler_of");，任何异常就都可能在任何程序片段中抛出。这会损害优化编译器（以及阅读程序的人）推理控制流的能力。
