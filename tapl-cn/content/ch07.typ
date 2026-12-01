= 第 7 章　λ 演算的 ML 实现 <tapl-7>

本章在第 4 章的算术表达式解释器与第 6 章对变量绑定和替换的处理基础上，构造无类型 λ 演算的解释器。#footnote[本章大部分内容研究纯无类型 λ 演算（图 5-3）。相应的实现名为 `untyped`。`fulluntyped` 实现还包括数和布尔值等扩展。]

将前述定义直接翻译成 OCaml，就能得到一个可执行的无类型 λ 项求值器。与第 4 章一样，只展示核心算法，略去词法分析、语法分析、打印等问题的细节。

== 7.1　项与上下文 <tapl-7-1>

直接转写定义 6.1.2，就能得到表示项的抽象语法树的数据类型。
```ocaml
type term =
    TmVar of int
  | TmAbs of term
  | TmApp of term * term
```
变量表示成一个数，即其 de Bruijn index。抽象的表示只携带其体这一个子项。应用则携带参与应用的两个子项。

不过，实际实现使用的定义还会携带少量额外信息。首先，与以前一样，最好给每个项标注一个 `info` 类型的元素，记录最初读到该项时的文件位置，这样错误打印例程就能引导用户（甚至自动引导用户的文本编辑器）到出错的准确位置。
```ocaml
type term =
    TmVar of info * int
  | TmAbs of info * term
  | TmApp of info * term * term
```
其次，为方便调试，可以在每个变量节点携带一个额外的数，用来检查一致性。约定这第二个数总是记录该变量出现处上下文的总长度。
```ocaml
type term =
    TmVar of info * int * int
  | TmAbs of info * term
  | TmApp of info * term * term
```
每次打印变量都核实这个数是否与当前上下文的实际长度相符，如有出入，就说明哪儿漏了一次移位。

最后一项改进也与打印相关。虽然内部用 de Bruijn index 表示项，给用户看时显然应该用普通表示。因此，语法分析时将普通表示转换为无名项，打印时再还原。转换并不难，但不能太过随意（例如一律为绑定变量生成全新的名字），否则打印出的项中，绑定变量名与原程序中的名字会毫无关系。可以给每个抽象标注一个字符串，为选择绑定变量名提供提示。
```ocaml
type term =
    TmVar of info * int * int
  | TmAbs of info * string * term
  | TmApp of info * term * term
```
对项做替换等基本操作时，只需把这些字符串原样保留。它们只是打印用的提示，因而不用检查名字冲突或变量捕获。打印例程需要给绑定变量起新名时，先试用提供的提示。若它与当前上下文已使用的名字冲突，就试用类似的名字，逐个添加撇号，直到找到尚未使用的名字。这就保证了打印出的项，除了少数撇号外，仍接近用户的预期。

打印例程本身如下。
```ocaml
let rec printtm ctx t = match t with
    TmAbs(fi,x,t1) ->
      let (ctx',x') = pickfreshname ctx x in
      pr "(lambda "; pr x'; pr ". "; printtm ctx' t1; pr ")"
  | TmApp(fi,t1,t2) ->
      pr "("; printtm ctx t1; pr " "; printtm ctx t2; pr ")"
  | TmVar(fi,x,n) ->
      if ctxlength ctx = n then
        pr (index2name fi ctx x)
      else
        pr "[bad index]"
```
打印函数使用的上下文类型定义如下。
```ocaml
type context = (string * binding) list
```
列表的每个元素都是一个序对，由一个字符串和相应的绑定组成。目前，绑定的定义十分简单。
```ocaml
type binding = NameBind
```
唯一的构造子 `NameBind` 不携带其他信息。到第 10 章会为 `binding` 类型引入其他分支，记录与变量关联的类型假设及其他类似信息。

打印函数还依赖几个底层函数。`pr` 把字符串送到标准输出流，`ctxlength` 返回上下文长度，`index2name` 根据变量的索引查出其字符串名字。最有意思的是 `pickfreshname`，它取上下文 `ctx` 与提示字符串 `x`，找出一个与 `x` 相似而尚未列入 `ctx` 的名字 `x'`，将其加入 `ctx` 得到新上下文 `ctx'`，最后把 `ctx'` 和 `x'` 作为一对返回。

书籍网站的 `untyped` 实现中实际的打印函数比这里复杂一些，还处理两个问题。第一，根据应用左结合、抽象的体尽量向右延伸的约定，尽可能省去括号。第二，为一个底层的格式化输出模块（OCaml 的 `Format` 库）生成格式指令，由它决定断行和缩进。

== 7.2　移位与替换 <tapl-7-2>

移位的定义（6.2.1）几乎可以逐个符号译为 OCaml。
```ocaml
let termShift d t =
  let rec walk c t = match t with
      TmVar(fi,x,n) -> if x>=c then TmVar(fi,x+d,n+d)
                       else TmVar(fi,x,n+d)
    | TmAbs(fi,x,t1) -> TmAbs(fi, x, walk (c+1) t1)
    | TmApp(fi,t1,t2) -> TmApp(fi, walk c t1, walk c t2)
  in walk 0 t
```
带 cutoff 参数的移位 $scripts(↑)_c^d (t)$ 对应于内部函数调用 `walk c t`。由于 $d$ 从不改变，每次调用 `walk` 无需传递它。在 `walk` 的变量分支需要它时，直接使用外层绑定的 `d` 即可。顶层移位 $scripts(↑)^d (t)$ 表示为 `termShift d t`。（注意 `termShift` 本身未标为递归，因为它只调用 `walk` 一次。）

类似地，替换函数几乎直接来自定义 6.2.4。
```ocaml
let termSubst j s t =
  let rec walk c t = match t with
      TmVar(fi,x,n) -> if x=j+c then termShift c s
                       else TmVar(fi,x,n)
    | TmAbs(fi,x,t1) -> TmAbs(fi, x, walk (c+1) t1)
    | TmApp(fi,t1,t2) -> TmApp(fi, walk c t1, walk c t2)
  in walk 0 t
```
调用 `termSubst j s t` 就得到 `[j ↦ s]t`，即在项 $t$ 中以项 $s$ 替换编号为 $j$ 的变量。与原定义的唯一区别是，关于 $s$ 的所有移位在 `TmVar` 分支一次完成，因此无需在每次穿过绑定子时将 $s$ 向上移动一位。这样，每次调用 `walk` 时参数 $j$ 都相同，内层定义可以省去这个参数。

读者也许已注意到 `termShift` 与 `termSubst` 的定义非常相似，只有遇到变量时采取的行动不同。书籍网站的 `untyped` 实现利用这一点，把移位和替换都表示为更一般的函数 `tmmap` 的特例。给定项 `t` 和函数 `onvar`，`tmmap onvar t` 的结果与 `t` 形状相同，其中每个变量都被替换为对它调用 `onvar` 的结果。这一记号上的技巧能让一些较大的演算省去不少繁琐重复的代码，§25.2 将详细说明。

在 λ 演算的操作语义中，替换只用在 β 归约规则里。如前所述，该规则实际上执行几个操作。先将要代替绑定变量的项向上移一位，再执行替换，最后由于绑定变量已被消耗，将整个结果向下移一位。下面的定义封装了这一系列步骤。
```ocaml
let termSubstTop s t =
  termShift (-1) (termSubst 0 (termShift 1 s) t)
```

== 7.3　求值 <tapl-7-3>

与第 4 章一样，求值函数用辅助谓词 `isval` 判断一个项是否为值。
```ocaml
let rec isval ctx t = match t with
    TmAbs(_,_,_) -> true
  | _ -> false
```
单步求值函数是求值规则的直接转写，只是随项一起传入了一个上下文 `ctx`。目前的 `eval1` 没有使用它，但后面一些更复杂的求值器将需要它。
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
除了 `ctx` 参数，多步求值函数与以前相同。
```ocaml
let rec eval ctx t =
  try let t' = eval1 ctx t
      in eval ctx t'
  with NoRuleApplies -> t
```

*7.3.1　习题〔推荐，★★★，↛〕*　修改这个实现，采用习题 5.3.8 引入的“大步”求值形式。□

== 7.4　注记 <tapl-7-4>

本章处理替换的方式足以满足本书的需要，但关于这个主题，还有很多可说的。特别是，求值器的 β 归约规则“急切地”用实参值替换函数体中的绑定变量。追求速度的函数式语言解释器（和编译器）采用另一种策略。可以先把绑定变量名与实参值之间的关联记在一个称为*环境*的辅助数据结构中，求值时携带这个环境，遇到变量时才从当前环境中查出它的值。可以把环境视为某种*显式替换*，从而对此策略建模。也就是说，把替换机制从元语言移到对象语言，使其成为求值器所操纵的项的语法的一部分，而不再只是项上的外部操作。Abadi、Cardelli、Curien 与 Lévy（1991a）最早研究了显式替换，此后它已发展为一个活跃的研究领域。

#quote(block: true)[实现了某个东西，并不意味着你理解它。——Brian Cantwell Smith]
