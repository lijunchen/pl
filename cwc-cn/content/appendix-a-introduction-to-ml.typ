#import "../common.typ": *

= 附录 A　ML 简介

本附录介绍阅读本书其余示例所需的 ML 语言知识。这里只讨论核心语言，模块系统另见 4.8 节的概述。更详尽的介绍可参阅 Reade \[68\]、Paulson \[67\] 或 Sokolowski \[81\] 的著作。

Standard ML 的一大特色是便于组织数据。与其他语言一样，它有原子类型（如#it[整数];）、笛卡尔积类型（#it[记录];），以及不交并类型（类似 Pascal 的#it[变体];或 C 的#it[联合];）。这些类型在 ML 中组合得尤其安全而自然。

原子类型包括 #it[int];（整数）、#it[real];（浮点数）和 #it[string];（由零个或多个字符组成的序列）。

给定 $n ≥ 2$ 个类型 $t_1, t_2, …, t_n$，可构成笛卡尔积类型 $t_1 × t_2 × … × t_n$。ML 语法用星号 #tt("*"); 表示 $×$。这样的积称为 $n$ 元组。例如，#tt("int*int*string"); 是一个三元组类型，其中的值形如 #tt("(3,6,\"abc\")");。

#it[记录];类型是 $n$ 元组（$n ≥ 0$）的一种语法糖，元组的每个“字段”都有名字。例如，以下类型

```sml
{wheels: int, passengers: int, owner: string}
```

包含这样的值：

```sml
{wheels=4, passengers=6, owner="Fred"}
```

它与 #tt("int*int*string"); 很相似，但两种类型不能互换。

#it[联合];类型的值可以有几种不同的形式。例如，#it[列表];的值可以是一个#it[序对];，也可以是 #it[nil];。与 C 的联合或 Pascal 的变体记录不同，ML 要求每个值携带一个标记，标明它属于哪一种形式。只有先检查标记，才能从值中提取信息，因此 ML 中的联合用起来安全得多。ML 把这种标记称为#it[构造子];。

关键字 #tt("datatype"); 用来声明联合类型。声明中列出各构造子的名称，并指明各自所携带的值的#it[类型];。例如：

```sml
datatype vehicle =
             CAR of {wheels: int, passengers: int, owner: string}
           | TRUCK of real
           | MOTORCYCLE
```

类型 #it[vehicle]; 的值可以是轿车、卡车或摩托车。轿车携带一个记录值（两个整数和一个字符串）。卡车携带一个表示其总重量的实数值。摩托车则无从区分：#tt("MOTORCYCLE"); 不携带值，因此称为#it[常量构造子];。

类型可以是#it[多态];的：同一个函数或构造子可以作用于类型不同、但有相似结构的对象。例如，#it[list]; 数据类型可以用来构造整数列表、实数列表、由整数列表组成的列表等。

```sml
datatype 'a list = nil | :: of 'a * 'a list
```

符号 #tt("::"); 和 #tt("TRUCK");、#tt("nil"); 一样，只是一个标识符。#tt("list"); 前面的#it[类型变量]; #tt("'a"); 表明 #it[list]; 是一个类型构造子，只有将它应用于 #it[int]; 或 #it[string]; 等类型参数，才能得到具体类型。类型构造子写在其参数#it[之后];，所以 #tt("int list"); 表示整数列表的类型。

构造子 #tt("::");（读作“cons”）携带一个类型为 #tt("'a * 'a list"); 的值，即一个序对。第一项的类型为 #tt("'a");，第二项是由 #tt("'a"); 类型的值组成的列表。对于字符串列表，第一项是一个字符串，第二项是另一个字符串列表，即原列表的“尾部”。

#tt("'a"); 可以代表任意类型，例如可以构造 #tt("int list list");，但同一列表的元素必须具有相同类型。如果要把不同种类的对象放进同一列表，可以把一个联合数据类型作为 #tt("list"); 的类型参数。例如，一个 #tt("vehicle list"); 就能同时容纳轿车和卡车。

大多数数据结构都#it[不可变];，无法用赋值语句修改。例如，若变量 $a$ 保存前面描述 Fred 的六座轿车的记录，则无法把 #it[passengers]; 字段改为 7，也不能让 $a$ 改指另一条记录。若要表示七座轿车，可以新建一条记录，取值如下：

```sml
{wheels=4, passengers=7, owner="Fred"}
```

再把新记录绑定到变量 $b$。

不过这条规则有个例外。ML 专门提供了一种表示#it[可变引用];的数据类型 #it[ref];：

```sml
datatype 'a ref = ref of 'a
```

这个内建数据类型有其特殊之处。相比之下，#it[list]; 虽然也是 Standard ML 预定义的，却完全可以由用户自己定义。具体来说，若 $r$ 是一个引用变量（类型如 #tt("int ref");），就可以用赋值运算符 #tt(":="); 改变它所保存的值。如果记录或元组的某个字段是引用，例如：

```sml
{wheels=4, passengers=ref 6, owner="Fred"}
```

那么也可以给该字段所引用的单元赋一个新值。注意，此时记录具有下面的类型：

```sml
{wheels: int, passengers: int ref, owner: string}
```

这与最初描述 Fred 的轿车的记录类型不同。

== A.1 表达式

ML 的表达式有以下几种形式。

#align(center)[
#it[exp]; $→$ #it[id];
]

表达式可以只是一个标识符。ML 有两种标识符。#it[字母数字标识符];以字母开头，后接字母或数字，这一点与 Pascal 相同，但 ML 还允许使用下划线和单引号。#it[符号标识符];可以由以下字符任意组合而成：#tt("!%&$+-/:<=>?");#tt("@");#tt("\\~\\^|#*`");。某些字母数字组合是#it[保留字];，如 #tt("let"); 和 #tt("end");；某些符号组合也是保留字，如 #tt("|"); 和 #tt("=>");。

#align(center)[
#it[exp]; $→$ #it[exp id exp];
]

中缀运算符可以写在两个表达式之间，如 #tt("a+b");、#tt("(a+b)*c"); 或 #tt("a*b+c");。与 Pascal 或 C 一样，不同运算符有不同的优先级。在 ML 中，任何标识符都可声明为指定优先级的中缀运算符。#tt("+"); 和 #tt("*"); 也只是普通标识符，只是默认就有中缀用法。

#align(center)[
#it[exp]; $→$ #b[(];#it[exp];#b[)];
]

用括号括起表达式不会改变其含义。和 Pascal 一样，可用括号改变运算符通常的结合顺序。

#align(center)[
#it[exp]; $→$ #it[exp exp];
]

在 ML 中，将函数应用于实参，只需先写函数，再写实参。因此，#tt("f x"); 表示把 $f$ 应用于 $x$。写成 #tt("f(x)"); 更像 Pascal，但这对括号并非必需，写成 #tt("(f)x"); 也一样。表达式也可以求值为函数：如果 #tt("g y"); 返回一个函数，那么 #tt("(g y) x"); 就把该函数应用于 #tt("x");。事实上，函数应用是左结合的，因此 #tt("g y x"); 和 #tt("(g y) x"); 的解析结果相同。反过来，函数调用的实参也可以是一次函数调用，如 #tt("f(g y)");，甚至可以写 #tt("(g y)(h x)");。ML 的每个函数都恰好接受一个参数。

#align(center)[
#it[exp]; $→$ #it[id]; \
#it[exp]; $→$ #it[id exp]; \
#it[exp]; $→$ #it[exp id exp];
]

可以用常量数据构造子构造数据类型的值（上述三条规则中的第一条），也可以把携带值的构造子应用于一个实参（第二条）。若构造子携带二元组，可将它声明为#it[中缀];构造子，写在两个实参#it[之间];（第三条）。列表构造子 #tt("::"); 就是一例：#tt("3::nil"); 把 #tt("::"); 应用于序对 #tt("(3,nil)");，得到单元素列表。由于 #tt("::"); 被声明为右结合，#tt("1::2::3::4::nil"); 表示含四个整数的列表。

#align(center)[
#it[exp]; $→$ #b[(];#it[exp];#b[,]; #it[exp];#b[)]; \
#it[exp]; $→$ #b[(];#it[exp];#b[,]; #it[exp];#b[,]; #it[exp];#b[)];
]

把两个以上（含两个）表达式用逗号隔开并用括号括起，就构成了 ML 的 $n$ 元组。对元组表达式求值时，会在内存中建立一条记录。这有点像 Lisp 的 #it[cons]; 或 Pascal 的 #it[new]; 加初始化赋值。记录 #tt("(3,\"a\",7)"); 是一个三元组，依次含整数、字符串和整数。它不同于 #tt("((3,\"a\"),7)");，后者是一个二元组，第一项本身也是个二元组，第二项是整数。

函数只能取一个实参的限制可能显得很苛刻。实际上，常用的做法是给函数传入一个 $n$ 元组，如 #tt("f(x,y,z)");。写出来就像熟悉的 $n$ 参数函数调用。

#align(center)[
#it[exp]; $→ \{$#it[exprow];$\}$ \
#it[exprow]; $→$ #it[id]; #tt("= exp"); \
#it[exprow]; $→$ #it[exprow]; #tt(","); #it[id]; #tt("= exp");
]

记录表达式用花括号括起一系列字段表达式，每个表达式都配有字段名。字段名无需预先声明。

#align(center)[
#it[exp]; $→$ #tt("let"); #it[dec]; #tt("in"); #it[exp]; #tt("end");
]

#tt("let"); 表达式引入局部声明 #it[dec];，该声明所定义的名字只在 #tt("let"); 和 #tt("end"); 之间可见。声明的各种形式见 A.3 节。

#align(center)[
#it[exp]; $→$ #tt("fn"); #it[pat]; #tt("=>"); #it[exp];
]

关键字 #tt("fn"); 读作 #it[lambda];，用来定义匿名函数。文法符号 #it[pat]; 表示#it[模式];，最简单的模式就是一个标识符（详见下文）。例如，函数 #tt("fn x => x+3"); 将实参加三，故 #tt("(fn x=>x+3)7"); 的值为 10。

lambda 表达式可以嵌套。例如，#tt("fn x=> fn y=>x+y"); 是一个返回函数的函数。ML 采用词法（静态）作用域，所以在任何上下文中，#tt("(fn x=> fn y=>x+y)3"); 和 #tt("fn y=>3+y"); 都具有相同的含义。嵌套 lambda 提供了构造多参数函数的另一种办法。若 $f$ 为 #tt("fn x=>fn y=>fn z=>x+y+z");，便可用 #tt("f a b c"); 依次将 $f$ 应用于三个参数。这时称 $f$ 为“柯里化”函数。

实际上，#tt("fn"); 表达式的语法比上述文法规则所示的更丰富。更精确的形式如下：

#align(center)[
#it[exp]; $→$ #tt("fn"); #it[match];
]

其中，#it[match]; 是由竖线分隔的一系列规则：

#align(center)[
#it[match]; $→$ #it[rule]; \
#it[match]; $→$ #it[match]; #tt("|"); #it[rule]; \
#it[rule]; $→$ #it[pat]; #tt("=>"); #it[exp];
]

将一个由多条规则定义的函数应用于实参时，会依次检查各个模式，直到找到第一个匹配的模式，然后求值该模式对应的表达式。

#align(center)[
#it[exp]; $→$ #tt("case"); #it[exp]; #tt("of"); #it[match];
]

#tt("case"); 表达式先对其 #it[exp]; 部分求值，然后依次尝试 #it[match]; 中的各个模式。找到首个匹配的模式后，就绑定其中的变量（若有），并对该规则右侧的表达式求值。

== A.2 模式

最简单的#it[模式];是单个变量，它总能匹配。其他模式还有以下几种。

#align(center)[
#it[pat]; $→$ #it[constant];
]

当模式是整数、实数或字符串常量 $c$ 时，它仅匹配值 $c$。实参若不等于 $c$，匹配即失败。编译时的类型检查保证常量的类型（如 int）一定与实参的类型相同。

#align(center)[
#it[pat]; $→$ #it[id];
]

若模式是此前由 #tt("datatype"); 声明定义的常量构造子，它只匹配该常量本身。编译时的类型检查保证实参属于相应的数据类型。若一个标识符没有被 #tt("datatype"); 声明为构造子，它就表示 #it[match]; 中的一个变量，其行为截然不同（见下文）。这很容易让人混淆，也常常引入错误。按照惯例，构造子名称以大写字母开头（可惜 #tt("nil"); 是个例外），变量名称则不用大写开头。遵循这项惯例能缓解上述问题。

#align(center)[
#it[pat]; $→$ #it[id pat];
]

若模式由构造子应用于模式 $p$ 而成，则匹配须满足两个条件：实参由同一个构造子构成，#it[并且]; $p$ 能匹配该构造子在实参中携带的值。因此模式 #tt("TRUCK 3.5"); 匹配表达式 #tt("TRUCK(2.5+1.0)"); 构造的值，但不匹配 #tt("MOTORCYCLE"); 或 #tt("TRUCK(3.0)");。

#align(center)[
#it[pat]; $→$ #b[(];#it[pat];#b[)];
]

模式可以加括号以消除语法歧义，其含义不变。

#align(center)[
#it[pat]; $→$ #b[(];#it[pat];#b[,]; #it[pat];#b[)]; \
#it[pat]; $→$ #b[(];#it[pat];#b[,]; #it[pat];#b[,]; #it[pat];#b[)];
]

对于任意 $n ≥ 2$，一个 $n$ 元组模式匹配一个 $n$ 元组实参，当且仅当模式中的每个元素都匹配实参的对应元素。静态类型检查保证实参确为元组，并且元数正好为 $n$。

#align(center)[
#it[pat]; $→ \{$#it[patrow];$\}$ \
#it[patrow]; $→$ #it[id]; #tt("="); #it[pat]; #tt(","); #it[patrow]; \
#it[patrow]; $→$ \
#it[patrow]; $→$ #tt("...");
]

记录模式是一系列 #it[id];#tt("=");#it[pat];，其中 #it[id]; 是记录的字段标签。与元组模式一样，只有所有列出的字段都匹配实参中的对应字段，整个模式才匹配。记录模式可用省略号（#tt("...");）结尾，这时实参的其余字段自动匹配，但这些字段的名称必须能在编译时确定。

#align(center)[
#it[pat]; $→$ #tt("_");
]

下划线 #tt("_"); 是通配模式，匹配任意实参。

#align(center)[
#it[pat]; $→$ #it[id];
]

若模式是一个未声明为构造子的标识符，就会把一个新变量绑定到实参，因此总能匹配。例如，函数 #tt("fn x=>x+3"); 的模式 #tt("x"); 就是一个变量。每次将该函数应用于实参，都会产生 #tt("x"); 的一个新绑定，取值为该实参。$x$ 的作用域覆盖函数的整个右侧，即 #tt("x+3");，所以这个函数将实参加三。静态类型检查保证实参必为整数。

函数 #tt("fn(a,b)=>a+b*2"); 的形参是一个序对（二元组）模式。序对的第一项绑定到变量 $a$，第二项绑定到变量 $b$。可见，尽管 ML 要求所有函数都恰好接受一个参数，还是可以用常见写法模拟多参数函数。

再看一个函数，它分别处理空列表、单元素列表和更长的列表：

```sml
fn nil => 0
 | x::nil => 1
 | z => 2
```

第一条规则只匹配空列表。第二条规则匹配一个 #it[cons]; 单元，条件是头部和尾部分别匹配。头部总能匹配（因为 #tt("x"); 是变量），尾部则只匹配空列表（#tt("nil");），因此这条规则匹配长度为一的列表。最后一条规则匹配所有未被前两条匹配的值。

== A.3 声明

ML 有多种声明，每一种都以不同的关键字引入。

#align(center)[
#it[dec]; $→$ #tt("val"); #it[pat]; #tt("="); #it[exp];
]

#tt("val"); 声明可用于定义新变量。例如，#tt("val x=5"); 将 $x$ 绑定到 5。此处的模式是简单的变量模式，总能匹配。

#tt("val"); 声明也可用来提取记录中的字段：

```sml
val (a,(b,c),d) = g(x)
```

这里，$g(x)$ 必须返回一个三元组，其中第二项是一个序对。三元组的首项和末项分别绑定到 $a$ 和 $d$，序对的两项分别绑定到 $b$ 和 $c$。

最后，也可以写出不保证一定匹配成功的 #tt("val"); 声明，例如：

```sml
val TRUCK gross_weight = v
```

若车辆 $v$ 确为卡车，变量 #tt("gross_weight"); 便绑定到 #tt("TRUCK"); 构造子携带的值。否则，#tt("val"); 声明匹配失败，引发 #tt("Bind"); 异常。

#align(center)[
#it[dec]; $→$ #tt("val rec"); #it[pat]; #tt("="); #it[exp];
]

通常，#tt("val"); 声明所绑定的标识符，其作用域#it[不包括];该声明中的表达式 #it[exp];。但关键字 #tt("rec"); 表示递归声明，此时 #it[exp]; 必须以关键字 #tt("fn"); 开头。例如，计算列表长度的函数可声明为：

```sml
val rec length = fn nil => 0 | fn a::r => 1+length(r)
```

#align(center)[
#it[dec]; $→$ #tt("fun"); #it[clauses];
]

#tt("val rec"); 声明有一种用起来更方便的语法糖。下面列出几个例子，以及不用 #tt("fun"); 时的等价写法：

```sml
fun length nil = 0         val rec length = fn nil => 0
  | length (a::r) =                          | (a::r) =>
         1+length(r)                             1+length(r)

fun f a b c = a+b+c        val rec f = fn a=>fn b=>fn c=>a+b+c
```

注意，即使 $f$ 不递归，加上关键字 #tt("rec"); 也无妨。

#align(center)[
#it[dec]; $→$ #tt("datatype"); #it[datbind];
]

数据类型声明所用的语法见本附录开头。

#align(center)[
#it[dec]; $→$ #tt("type"); #it[type-binding];
]

用类型缩写声明的新名字，与一个已有的（可能尚未命名的）类型等价。例如：

```sml
type intpair = int*int
type comparison = int*int -> bool
```

现在 #it[intpair]; 与 #it[int]; $×$ #it[int]; 是同一类型，而 #it[comparison]; 是“从整数序对到布尔值的函数”这一类型的缩写。类型缩写也可以带参数，例如：

```sml
type 'a pair = 'a * 'a
type 'b predicate = 'b -> bool
```

#align(center)[
#it[dec]; $→$ #it[dec dec];
]

任何允许一条声明的地方，都可连续写多条声明。后面的声明可以使用前面声明所绑定的标识符。

#align(center)[
#it[dec]; $→$ #b[其他形式];
]

还有一些其他种类的声明，这里限于篇幅无法逐一说明。

== A.4 一些例子

为说明 ML 的用法，下面讲解本书其他章节中的几个例子。先看第 83 页的 #tt("countzeros"); 程序：

```sml
fun count p = let fun f (a::r) = if p a then 1+f(r) else f r
                    | f nil = 0
               in f
              end

fun curry f x y = f(x,y)

val countzeros = count (curry (fn (w,z)=> w=z) 0)
```

函数 #tt("count"); 接受参数 #tt("p");，返回另一个接受列表参数的函数，后者返回整数。更简单的理解是，#tt("count"); 是一个有两个参数的#it[柯里化];函数。它的类型为：

```sml
count:  ('a -> bool) -> (('a list) -> int)
count:  ('a -> bool) -> 'a list -> int
```

上面把同一个类型写了两遍。第二种写法只保留必需的括号（注意 #tt("->"); 是右结合的）。

编译器可自动推断 #tt("count"); 的类型，事实上其他函数也一样。在这里，#tt("p"); 被应用于一个实参，因此必为函数；这次应用的结果又被用作 #tt("if"); 表达式的条件，因此 #tt("p"); 必须返回 #tt("bool");。第二个实参分别写成 #tt("a::r"); 和 #tt("nil");，说明它必为列表。同一个 #tt("a"); 还被传给了 #tt("p");，因此列表元素的类型必须与 #tt("p"); 的参数类型相同。最后，#tt("then"); 分支返回的表达式 #tt("1+count(r)"); 表明，#tt("count"); 接受两个参数后得到的是整数。

那么 #tt("count"); 的作用是什么？参数 #tt("p"); 是一个谓词，会作用于列表中的每个元素。若列表为空（#tt("count p nil");），则返回 #tt("0");。否则，对首元素应用 #tt("p");：若结果为真，就返回尾部列表的 #tt("count p"); 值加 1；若为假则不加 1。这样，#tt("count"); 得出的就是列表中满足该谓词的元素个数。

函数 #tt("curry"); 的参数 #tt("f"); 是一个接受二元组的函数。#tt("curry f"); 的结果是函数 #tt("fn x=>fn y=>...");，它接受一个实参 #tt("x");，返回另一个接受单个实参 #tt("y"); 的函数 #tt("fn y=>...");。后一个函数的结果就是 #tt("f(x,y)");。因此 #tt("curry f"); 返回 #tt("f"); 的柯里化版本。

#tt("countzeros"); 统计整数列表中零的个数，其做法是把 #tt("count"); 应用于适当的谓词。当然，要让 #tt("count"); 真正开始计数，还须向它传入第二个实参，也就是列表。因此，只有将 #tt("countzeros"); 应用于一个整数列表时，计数工作才会发生。

再看第 27 页的 #tt("eq"); 函数。为简洁起见，下面略去了若干分支：

```sml
fun eq(RECORD(a,i),RECORD(b,j)) =
               arbitrarily(i=j andalso eqlist(a,b), false)
  | eq(INT i, INT j) = i=j
  | eq(STRING a, STRING b) = arbitrarily(a=b, false)
  | eq(ARRAY nil, ARRAY nil) = true
  | eq(ARRAY(a::_), ARRAY(b::_)) = a=b
  | eq(FUNC a, FUNC b) = raise Undefined
  | eq(_,_) = false
and eqlist(a::al, b::bl) = eq(a,b) andalso eqlist(al,bl)
  | eqlist(nil, nil) = true
```

用 #tt("fun"); … #tt("and"); 的语法可以定义两个相互递归的函数 #tt("eq"); 和 #tt("eqlist");。函数 #tt("eq"); 给出了一对值之间指针相等性的语义，两个实参的类型均为 #tt("dvalue");（见第 24 页）。#tt("eqlist"); 则在一对 #tt("dvalue list"); 上模拟指针相等性。

将 #tt("eq"); 的两个实参记为 #tt("x"); 和 #tt("y");。若二者都是 #tt("RECORD");，其字段列表分别绑定到 #tt("a"); 和 #tt("b");，偏移量分别绑定到 #tt("i"); 和 #tt("j");。接着调用函数 #tt("arbitrarily");，向它传入两个实参。第一个实参使用关键字 #tt("andalso"); 对布尔表达式作短路求值，等价于：

```sml
if i=j then eqlist(a,b) else false
```

第二个实参就是 #tt("false");。#tt("arbitrarily"); 任取一个实参作为返回值（见第 3 页）。

因此，比较记录是否相等时，如果 #tt("i=j");，就会调用 #tt("eqlist");；它又可能递归调用 #tt("eq");。

若一个实参是 #tt("RECORD"); 而另一个不是，则首个匹配的模式是 #tt("(_,_)");，对应表达式返回 #tt("false");。

若两个实参都是 #tt("STRING");，则匹配第三个模式。

若两个实参都是 #tt("ARRAY");，则匹配第四或第五个模式，取决于它们的元素列表是否都是 #tt("nil");。

若两个实参都是 #tt("FUNC");，则匹配第六个模式。接着求值 #tt("raise Undefined");，引发异常。此时 #tt("eq"); 完全不返回结果，控制转交给最近一层外围异常处理器。

函数 #tt("eqlist"); 有两个分支，一个匹配非空列表，一个匹配空列表。对于非空列表，先比较首元素，再递归比较其余部分。如果两个列表长度不同，最终就会出现一个列表为 #tt("nil"); 而另一个仍非空的情况。这时两个模式都不匹配，运行时会引发 #tt("Match"); 异常。
