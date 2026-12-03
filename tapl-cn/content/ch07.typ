= 第 7 章　λ 演算的 ML 实现 <tapl-7>

本章以第 4 章的算术表达式解释器和第 6 章对变量绑定与代换的处理为基础，构造无类型 λ 演算的解释器。#footnote[本章大部分内容研究纯无类型 λ 演算（图 5-3），相应的实现名为 `untyped`；`fulluntyped` 实现还包含数和布尔值等扩展。]

将前述定义直接译为 OCaml，就能得到一个可执行的无类型 λ 项求值器。与第 4 章一样，我们只展示核心算法，略去词法分析、语法分析、打印等细节问题。

== 7.1　项与上下文 <tapl-7-1>

直接转写定义 6.1.2，就能得到表示项的抽象语法树数据类型：
```ocaml
type term =
    TmVar of int
  | TmAbs of term
  | TmApp of term * term
```
变量表示为一个数——即其 de Bruijn 索引；抽象只携带一个子项，表示抽象体；应用则携带参与应用的两个子项。

不过，实现中实际使用的定义还会多携带一些信息。首先，与先前一样，最好为每个项标注一个 `info` 类型的元素，记录最初读入该项时的文件位置，这样错误打印例程就能将用户（甚至自动将用户的文本编辑器）引导至出错的准确位置：
```ocaml
type term =
    TmVar of info * int
  | TmAbs of info * term
  | TmApp of info * term * term
```
其次，出于调试目的，在每个变量节点上额外携带一个数作为一致性检查颇有裨益。我们约定，这第二个数始终保存该变量出现处上下文的总长度：
```ocaml
type term =
    TmVar of info * int * int
  | TmAbs of info * term
  | TmApp of info * term * term
```
每当打印变量时，我们都核验这个数是否与当前上下文的实际长度相符；若不相符，就说明某处漏掉了一次移位操作。

最后一项改进同样与打印有关。虽然内部用 de Bruijn 索引来表示项，但呈现给用户时显然不能如此：我们应当在语法分析阶段将普通表示转换为无名项，在打印时再还原为普通形式。这并不困难，但也不能过于朴素（例如一律为变量生成全新的符号名），否则打印出的项中，绑定变量名就会与原程序里的名字毫无瓜葛。解决之道是为每个抽象标注一个字符串，作为绑定变量名的提示：
```ocaml
type term =
    TmVar of info * int * int
  | TmAbs of info * string * term
  | TmApp of info * term * term
```
对项的基本操作（尤其是代换）不对这些字符串做任何特殊处理，只是把它们原样保留并传递下去，不作名字冲突、变量捕获之类的检查。当打印例程需要为绑定变量生成新名字时，先尝试使用给定的提示；若该名字与当前上下文中已用的名字冲突，则尝试相近的名字，不断添加撇号，直到找到尚未被占用的名字为止。这就确保了打印出的项，除了多出几个撇号外，基本符合用户的预期。

打印例程本身如下：
```ocaml
let rec printtm ctx t = match t with
    TmAbs(fi,x,t1) ->
      let (ctx',x') = pickfreshname ctx x in
      pr "(lambda "; pr x'; pr ". "; printtm ctx' t1; pr ")"
  | TmApp(fi, t1, t2) ->
      pr "("; printtm ctx t1; pr " "; printtm ctx t2; pr ")"
  | TmVar(fi,x,n) ->
      if ctxlength ctx = n then
        pr (index2name fi ctx x)
      else
        pr "[bad index]"
```
它使用数据类型 `context`：
```ocaml
type context = (string * binding) list
```
该类型只是由字符串及相应 `binding` 组成的列表。目前，绑定本身极其简单：
```ocaml
type binding = NameBind
```
它不携带任何额外信息。后面（第 10 章）我们将为 `binding` 类型引入其他分支，用以记录与变量关联的类型假设及其他类似信息。

打印函数还依赖几个底层函数：`pr` 将字符串输出到标准输出流；`ctxlength` 返回上下文的长度；`index2name` 根据变量的索引查找其字符串名字。最有意思的是 `pickfreshname`：它接受上下文 `ctx` 和提示字符串 `x`，找出一个与 `x` 相近且尚未出现在 `ctx` 中的名字 `x'`，将 `x'` 加入 `ctx` 形成新上下文 `ctx'`，再将 `ctx'` 和 `x'` 作为序对一并返回。

本书配套网站上 `untyped` 实现中实际的打印函数比这里更复杂一些，还额外处理了两个问题。第一，遵循“应用左结合、抽象体尽量向右延伸”的约定，尽可能省去括号。第二，为一个底层的*美化打印*模块（OCaml 的 `Format` 库）生成排版指令，由该模块决定断行与缩进。

== 7.2　移位与代换 <tapl-7-2>

移位的定义（6.2.1）几乎可以逐个符号译为 OCaml：
```ocaml
let termShift d t =
  let rec walk c t = match t with
      TmVar(fi,x,n) -> if x>=c then TmVar(fi,x+d,n+d)
                       else TmVar(fi,x,n+d)
    | TmAbs(fi,x,t1) -> TmAbs(fi, x, walk (c+1) t1)
    | TmApp(fi,t1,t2) -> TmApp(fi, walk c t1, walk c t2)
  in walk 0 t
```
这里的内部移位 $scripts(class("normal", ↑))_c^d (t)$ 由内部函数调用 `walk c t` 来表示。由于 `d` 从不改变，无需在每次调用 `walk` 时传递它，在 `walk` 的变量分支用到时直接使用外层绑定的 `d` 即可。顶层移位 $scripts(class("normal", ↑))^d (t)$ 则由 `termShift d t` 表示。（注意 `termShift` 本身没有标记为递归，因为它所做的只是调用一次 `walk`。）

类似地，代换函数几乎直接来自定义 6.2.4：
```ocaml
let termSubst j s t =
  let rec walk c t = match t with
      TmVar(fi,x,n) -> if x=j+c then termShift c s
                       else TmVar(fi,x,n)
    | TmAbs(fi,x,t1) -> TmAbs(fi, x, walk (c+1) t1)
    | TmApp(fi,t1,t2) -> TmApp(fi, walk c t1, walk c t2)
  in walk 0 t
```
在项 $t$ 中用项 $s$ 代换编号为 $j$ 的变量，这一代换 $[j ↦ s]t$ 在此处写作 `termSubst j s t`。与原定义的唯一区别在于，这里把对 `s` 的全部移位放在 `TmVar` 分支中一次性完成，而非每穿过一个绑定子就将 `s` 向上移一位。这意味着每次调用 `walk` 时参数 `j` 都不变，因此可以从内层定义中省去它。

读者或许已经注意到，`termShift` 和 `termSubst` 的定义非常相似，区别仅在于遇到变量时采取的操作不同。本书配套网站提供的 `untyped` 实现利用了这一观察，将移位和代换操作都表述为更一般函数 `tmmap` 的特例。给定项 `t` 和函数 `onvar`，`tmmap onvar t` 返回一个与 `t` 形状相同的项，只是其中的每个变量都被替换为对该变量调用 `onvar` 的结果。这一记法上的技巧在一些规模较大的演算中能省去大量繁琐重复的代码，§25.2 将作更详细的说明。

在 λ 演算的操作语义中，唯一用到代换的地方是 β 归约规则。如前所述，这条规则实际上执行了几个步骤：先将用来代换绑定变量的项向上移一位，再执行代换，最后因绑定变量已被消耗，将整个结果向下移一位。下面的定义封装了这一连串操作：
```ocaml
let termSubstTop s t =
  termShift (-1) (termSubst 0 (termShift 1 s) t)
```

== 7.3　求值 <tapl-7-3>

与第 4 章一样，求值函数依赖辅助谓词 `isval`：
```ocaml
let rec isval ctx t = match t with
    TmAbs(_,_,_) -> true
  | _ -> false
```
单步求值函数直接转写自求值规则，只不过随项一同传入了上下文 `ctx`。目前的 `eval1` 函数尚未用到这一参数，但后文一些更复杂的求值器会需要它：
```ocaml
let rec eval1 ctx t = match t with
    TmApp(fi,TmAbs(_,x,t12),v2) when isval ctx v2 ->
      termSubstTop v2 t12
  | TmApp(fi,v1,t2) when isval ctx v1 ->
      let t2' = eval1 ctx t2 in
      TmApp(fi, v1, t2')
  | TmApp(fi,t1,t2) ->
      let t1' = eval1 ctx t1 in
      TmApp(fi, t1', t2)
  | _ ->
      raise NoRuleApplies
```
除了多出一个 `ctx` 参数，多步求值函数与先前相同：
```ocaml
let rec eval ctx t =
  try let t' = eval1 ctx t
      in eval ctx t'
  with NoRuleApplies -> t
```

*7.3.1　习题〔推荐，★★★，↛〕*　修改这个实现，采用习题 5.3.8 引入的“大步”求值形式。□

== 7.4　注记 <tapl-7-4>

本章对代换的处理虽足以满足本书所需，却远非这一课题的定论。特别是，我们求值器中的 β 归约规则会“急切地”用实参值代换函数体中的绑定变量。注重速度而非简洁性的函数式语言解释器（和编译器）则采用另一种策略：它们并不真正执行代换，而只是将绑定变量名与实参值之间的关联记录在一个称为*环境*的辅助数据结构中，并在对项求值时一路携带该环境；等到遇到变量时，再从当前环境中查出它的值。这一策略可以通过将环境视作某种*显式代换*来建模——即将代换机制从元语言移入对象语言，使其本身成为求值器所操纵的项之语法的一部分，而不再是项上的外部操作。Abadi、Cardelli、Curien 和 Lévy（1991a）最早研究了显式代换，此后这一方向已发展为一个活跃的研究领域。

#quote(block: true, attribution: [Brian Cantwell Smith])[把某样东西实现出来，并不意味着你就理解了它。]
