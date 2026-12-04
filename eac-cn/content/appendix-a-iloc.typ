#import "../common.typ": *
#import "figures/app-a.typ" as figs

= 附录 A　ILOC

== A.1　引言

ILOC 是一种面向简单抽象 RISC 机器的线性汇编代码。本书所使用的 ILOC 是莱斯大学（Rice University）“大规模标量编译器项目”（Massively Scalar Compiler Project，简称 #b[MSCP];）中所用中间表示（IR）的简化版本。例如，此处定义的 ILOC 仅假设两种基本数据类型：未指定长度的整数，以及单个字符。而在 MSCP 编译器中，该 IR 支持的数据类型远比这丰富得多。

ILOC 抽象机拥有无限多个寄存器。它提供寄存器到寄存器操作、加载与存储操作、比较操作以及分支操作，并支持四种内存寻址模式：直接寻址（direct）、地址立即数（address-immediate）、地址偏移（address-offset）以及立即数（immediate）。源操作数在操作发射所在周期的起始时刻读取；结果操作数在操作完成所在周期的末尾定义。

除指令集之外，这台机器的其余细节均未作限定。本书中的绝大多数示例假定一台简单的机器：它只有一个功能单元，并按 ILOC 操作在程序中的出现次序依次执行它们。当采用其他配置时，我们会予以明确说明。

一个 ILOC 程序由一个顺序的指令列表构成，如下所示：

#figs.app-a-bnf(
  [#it[IlocProgram]], [$arrow.r$], [#it[InstructionList]],
  [#it[InstructionList]], [$arrow.r$], [#it[Instruction]],
  [], [$bar$], [#it[Instruction] #it[InstructionList]],
)

一条指令由一条或多条操作组成，并带有一个可选标号。

#figs.app-a-bnf(
  [#it[Instruction]], [$arrow.r$], [#it[OperationList]],
  [], [$bar$], [#tt("label") #underline(offset: 1.5pt, tt(":")) #it[OperationList]],
)

标号（label）是一个字母数字串，即 $([A"-"Z] bar [a"-"z])([A"-"Z] bar [a"-"z] bar [0"-"9])^*$。标号后紧跟一个冒号。如果代码在某处需要多个标号，我们就在相应位置插入带标号的 `nop` 指令。

一个 #it[OperationList] 要么由单条 #it[Operation] 组成，要么由一组用方括号括起、以分号分隔的 #it[Operation] 列表组成。

#figs.app-a-bnf(
  [#it[OperationList]], [$arrow.r$], [#it[Operation]],
  [], [$bar$], [#underline(offset: 1.5pt, tt("[")) #it[ListOfOps] #underline(offset: 1.5pt, tt("]"))],
  [#it[ListOfOps]], [$arrow.r$], [#it[Operation]],
  [], [$bar$], [#it[Operation] #underline(offset: 1.5pt, tt(";")) #it[ListOfOps]],
  [#it[Operation]], [$arrow.r$], [#it[NormalOp]],
  [], [$bar$], [#it[ControlFlowOp]],
)

一条 ILOC 操作对应于单条机器级操作。每条 #it[Operation] 要么是一条执行计算或数据传送的 #it[NormalOp];，要么是一条用于改变程序控制流的 #it[ControlFlowOp];。

#it[NormalOp] 由一个操作码、一个以逗号分隔的源操作数列表以及一个以逗号分隔的结果操作数列表组成。源操作数与结果操作数之间用符号 `⇒`（读作“into”，意即“写入”）分隔。

#figs.app-a-bnf(
  [#it[NormalOp]], [$arrow.r$], [#it[Opcode] #it[OperandList] $arrow.r.double$ #it[OperandList]],
  [#it[OperandList]], [$arrow.r$], [#it[Operand]],
  [], [$bar$], [#it[Operand] #underline(offset: 1.5pt, tt(",")) #it[OperandList]],
  [#it[Operand]], [$arrow.r$], [#tt("register")],
  [], [$bar$], [#tt("number")],
  [], [$bar$], [#tt("label")],
)

遗憾的是，正如真实的汇编语言一样，操作码与其操作数形式之间的关系并非完全系统化。为每个操作码规定操作数形式最简便的方法便是列表说明。第 A.6 节中的各张表格列出了本书中所出现的每一条 ILOC 操作的完整操作码集合及其操作数。

操作数可以是以下三种类型之一：寄存器（`register`）、数（`number`）或标号（`label`）。每个操作数的类型由操作码以及该操作数在操作中的位置共同决定。在示例中，我们对寄存器既使用数字编号名称（$r_(10)$），也使用符号名称（$r_i$）。数即为简单的正整数。标号则如前所定义，为字母数字串 $([A"-"Z] bar [a"-"z])([A"-"Z] bar [a"-"z] bar [0"-"9])^*$。

#margin-note[虽然标号的定义从形式上也允许 `r10` 和 `ri` 作为标号，但我们避免使用可能产生其他歧义解释的标号。]

算术操作有一个结果；部分存储操作有两个结果，所有分支操作也都有两个结果。

例如，地址立即数存储操作 `storeAI` 具有一个源操作数（一个寄存器）和两个结果操作数（一个寄存器和一个数）。操作 `storeAI` $r_i arrow.r.double r_j, 4$ 将 $4$ 加到 $r_j$ 中的值上以构成一个地址，并将值 $r_i$ 存入该地址处的内存单元。它执行如下动作：$mono("MEMORY")(r_j + 4) arrow.l mono("CONTENTS")(r_i)$。

== A.2　命名约定

本书通篇示例中所用的 ILOC 代码遵循一组简单的命名约定。

+ 变量的内存偏移量通过在变量名前加上 `@` 字符来符号化地表示。
+ 用户可以假定拥有无限供应的寄存器。这些寄存器以简单的整数命名（如 $r_(1776)$），或者以符号名称命名（如 $r_i$）。
+ 寄存器 $r_italic("arp")$ 保留用于指向当前活动记录的指针。因此，操作 `loadAI` $r_italic("arp"), mono("@x") arrow.r.double r_1$ 从当前活动记录中偏移量为 `@x` 处加载一个整数并存入 $r_1$。

ILOC 注释以字符串 `//` 开头，直至该行末尾结束。我们假定词法分析器会滤除这些注释。

== A.3　计算操作

ILOC 中的第一大类操作是基本计算操作集合。ILOC 为这些操作同时提供了三地址的寄存器到寄存器格式，以及以立即数常量作为第二个源操作数的双寄存器格式。

#figs.app-a-op-table(
  title: [寄存器到寄存器操作],
  [`add`], [$r_1, r_2$], [$r_3$], [$r_1 + r_2 arrow.r.double r_3$],
  [`sub`], [$r_1, r_2$], [$r_3$], [$r_1 - r_2 arrow.r.double r_3$],
  [`mult`], [$r_1, r_2$], [$r_3$], [$r_1 times r_2 arrow.r.double r_3$],
  [`div`], [$r_1, r_2$], [$r_3$], [$r_1 div r_2 arrow.r.double r_3$],
  [`lshift`], [$r_1, r_2$], [$r_3$], [$r_1 lt.double r_2 arrow.r.double r_3$],
  [`rshift`], [$r_1, r_2$], [$r_3$], [$r_1 gt.double r_2 arrow.r.double r_3$],
)

前四个操作码实现标准算术操作。后两个操作码实现逻辑移位操作。

真实的 ILOC 处理器或功能完备的编译器需要不止一种算术数据类型。这会导出带类型的操作码或多态操作码。MSCP 编译器曾为各种长度的整数和浮点数以及指针分别配备了互异的算术操作。

下一组操作码指定寄存器-立即数操作。其中每条操作都接收一个寄存器和一个立即数常量值作为输入。非可交换操作具有两种不同的形式，以允许常量在操作中分别作为第一个值或第二个值。例如，`rsubI` 从立即数常量 $c_2$ 中减去 $r_1$ 中的值。

#figs.app-a-op-table(
  title: [寄存器-立即数操作],
  [`addI`], [$r_1, c_2$], [$r_3$], [$r_1 + c_2 arrow.r.double r_3$],
  [`subI`], [$r_1, c_2$], [$r_3$], [$r_1 - c_2 arrow.r.double r_3$],
  [`rsubI`], [$r_1, c_2$], [$r_3$], [$c_2 - r_1 arrow.r.double r_3$],
  [`multI`], [$r_1, c_2$], [$r_3$], [$r_1 times c_2 arrow.r.double r_3$],
  [`divI`], [$r_1, c_2$], [$r_3$], [$r_1 div c_2 arrow.r.double r_3$],
  [`rdivI`], [$r_1, c_2$], [$r_3$], [$c_2 div r_1 arrow.r.double r_3$],
  [`lshiftI`], [$r_1, c_2$], [$r_3$], [$r_1 lt.double c_2 arrow.r.double r_3$],
  [`rshiftI`], [$r_1, c_2$], [$r_3$], [$r_1 gt.double c_2 arrow.r.double r_3$],
)

寄存器-立即数操作基于以下三个独立原因而颇具实用价值：

- 它允许编译器或汇编级程序员直接在操作中使用较小的常量。因此，它减少了对寄存器的需求，还可能省去一条将常量加载进寄存器的操作。
- 它直接从指令流中（因而也即从指令缓存中）“读取”常量。绝大多数处理器对指令和数据分别设有独立的缓存和数据通路；因此，立即数操作消耗的内存接口数据侧资源更少。
- 操作的立即数形式以一种显而易见且易于访问的方式记录了常量的值，这确保了优化与代码生成阶段能够直接看到并利用该值。

== A.4　数据传送操作

ILOC 中的第二大类操作允许编译器或汇编级程序员指定数据传送。本节还包含两类专用操作：条件传送操作，以及 $phi$ 函数（参见第 4.6.2 节）的表示形式。

==== 内存操作

ILOC 提供了一组在内存与寄存器之间搬运值的操作，即加载（`load`）操作与存储（`store`）操作。本书中的示例仅限于整数数据和字符数据；完整版的 ILOC 则需要为种类广泛得多的基本类型提供加载与存储操作。

为了生成高效代码，编译器后端必须有效利用加载和存储操作所提供的寻址模式。ILOC 在加载和存储操作中都提供了多种寻址模式。

#margin-note[绝大多数处理器使用专门的加法器来执行地址计算中的算术运算。因此，将一次加法合并到寻址模式中，就可以腾出另一个功能单元上的一个发射槽。]

#figs.app-a-op-table(
  title: [加载操作],
  [`load`], [$r_1$], [$r_2$], [$mono("MEMORY")(r_1) arrow.r.double r_2$],
  [`loadAI`], [$r_1, c_2$], [$r_3$], [$mono("MEMORY")(r_1 + c_2) arrow.r.double r_3$],
  [`loadAO`], [$r_1, r_2$], [$r_3$], [$mono("MEMORY")(r_1 + r_2) arrow.r.double r_3$],
  [`cload`], [$r_1$], [$r_2$], [#it[字符] #tt("load")],
  [`cloadAI`], [$r_1, c_2$], [$r_3$], [#it[字符] #tt("loadAI")],
  [`cloadAO`], [$r_1, r_2$], [$r_3$], [#it[字符] #tt("loadAO")],
  [`loadI`], [$c_1$], [$r_2$], [$c_1 arrow.r.double r_2$],
)

加载操作在所支持的寻址模式上各有不同。

- #it[直接加载];（direct load）`load` 与 `cload` 使用 $r_1$ 中的值作为地址。
- #it[地址立即数加载];（address-immediate load）`loadAI` 与 `cloadAI` 将立即数常量与源寄存器中的值相加，以构成地址。
- #it[地址偏移加载];（address-offset load）`loadAO` 与 `cloadAO` 将两个源寄存器中的内容相加，以构成地址。
- #it[立即数加载];（immediate load）`loadI` 将常量放入目标寄存器。

一个支持多种值基本类型的完整类 ILOC 中间表示，应当为每一种不同的基本类型配备一条立即数加载操作。

存储操作支持与加载操作相同的寻址模式。

#figs.app-a-op-table(
  title: [存储操作],
  [`store`], [$r_1$], [$r_2$], [$r_1 arrow.r.double mono("MEMORY")(r_2)$],
  [`storeAI`], [$r_1$], [$r_2, c_3$], [$r_1 arrow.r.double mono("MEMORY")(r_2 + c_3)$],
  [`storeAO`], [$r_1$], [$r_2, r_3$], [$r_1 arrow.r.double mono("MEMORY")(r_2 + r_3)$],
  [`cstore`], [$r_1$], [$r_2$], [#it[字符] #tt("store")],
  [`cstoreAI`], [$r_1$], [$r_2, c_3$], [#it[字符] #tt("storeAI")],
  [`cstoreAO`], [$r_1$], [$r_2, r_3$], [#it[字符] #tt("storeAO")],
)

ILOC 没有立即数存储操作。

==== 寄存器到寄存器复制操作

为了在寄存器之间直接搬运值，ILOC 包含一组寄存器到寄存器复制操作。

#figs.app-a-op-table(
  title: [复制操作],
  [`i2i`], [$r_1$], [$r_2$], [$r_1 arrow.r.double r_2$ #it[（针对整数值）]],
  [`c2c`], [$r_1$], [$r_2$], [$r_1 arrow.r.double r_2$ #it[（针对字符值）]],
  [`c2i`], [$r_1$], [$r_2$], [#it[将字符转换为整数]],
  [`i2c`], [$r_1$], [$r_2$], [#it[将整数转换为字符]],
)

`i2i` 和 `c2c` 只是单纯地将一个值从一个寄存器复制到另一个寄存器。相比之下，`c2i` 和 `i2c` 会在复制操作过程中把值转换为另一种类型。

==== 条件传送操作

许多 ISA 提供条件传送操作，根据第三个寄存器中的布尔值，从两个源寄存器中选取一个值。为了便于举例讨论此类操作，ILOC 为整数和字符均提供了四操作数条件传送操作。

体系结构设计师在 ISA 中加入条件传送操作，旨在使编译器在面对特别简单的条件构造时能够避免使用分支。

#figs.app-a-op-table(
  title: [条件传送操作],
  [`c_i2i`], [$r_b, r_1, r_2$], [$r_3$], [$r_1 arrow.r.double r_3$，#it[若] $r_b = mono("true")$ \ $r_2 arrow.r.double r_3$，#it[否则]],
  [`c_c2c`], [$r_b, r_1, r_2$], [$r_3$], [$r_1 arrow.r.double r_3$，#it[若] $r_b = mono("true")$ \ $r_2 arrow.r.double r_3$，#it[否则]],
)

==== 表示 $phi$ 函数

当编译器构建 SSA 形式时，必须对 $phi$ 函数进行表示。在 ILOC 中，表示 $phi$ 函数的自然方式就是将其写作一条 ILOC 操作：

#align(center)[`phi` $r_i, r_j, r_k arrow.r.double r_m$]

用以表示 $phi$ 函数 $r_m arrow.l phi(r_i, r_j, r_k)$。由于 SSA 形式的本质，`phi` 操作可以接收任意数量的源操作数，但它总是只定义单个目标寄存器。以这种方式表示 $phi$ 函数，会在 IR 的实现中引发若干有趣的工程问题。

== A.5　控制流操作

控制流操作使 ILOC 程序能够按顺序组织带标号操作块的执行。ILOC 包含跳转、比较与条件分支操作。为方便第 7.4.2 节的讨论，ILOC 还包含一套用于表示带谓词操作的语法。

尽管控制流操作仍然符合大多数 ILOC 操作的三地址形式，但其各个操作数的含义有所不同。作为视觉提示，凡涉及控制权转移（或向程序计数器赋值）的操作，均使用单线箭头 `→` 来分隔源操作数与目标。

#align(center, table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, center, left, left, left),
  stroke: none,
  inset: (x: 0.42em, y: 0.22em),
  [#it[ControlFlowOp]], [$arrow.r$], [#tt("jumpI")], [], [$arrow.r$ #tt("label")],
  [], [$bar$], [#tt("jump")], [], [$arrow.r$ #tt("register")],
  [], [$bar$], [#it[Branch]], [#tt("register")], [$arrow.r$ #tt("label") #underline(offset: 1.5pt, tt(",")) #tt("label")],
  [], [$bar$], [#it[Compare]], [#tt("register,register")], [$arrow.r.double$ #tt("register")],
))

ILOC 提供了两种风格的 #it[Branch] 和 #it[Compare] 操作，以便第 7.4.2 节讨论各自对应的控制流构造翻译方法。

==== 跳转操作

ILOC 同时具有#it[立即数跳转];（jump immediate）和#it[寄存器跳转];（jump to register）操作。绝大多数示例使用立即数跳转，因为它显式暴露了目标标号。

#figs.app-a-op-table(
  [`jumpI`], [—], [$l_1$], [$l_1 arrow.r mono("PC")$],
  [`jump`], [—], [$r_1$], [$r_1 arrow.r mono("PC")$],
)

`jump` 操作具有二义性，因为其目标地址存放在寄存器中。编译器可能无法推导出一条 `jump` 所对应的正确可能目标标号集合。这一效应会使控制流图（CFG）的构造变得复杂，并可能降低数据流分析所能推导出信息的质量。基于这些原因，凡是可行且切合实际的场合，我们都优先选用 `jumpI` 而非 `jump`。

有时，编译器必须生成 `jump` 而非 `jumpI`。针对这类情形，ILOC 包含一条伪操作（pseudooperation），使编译器能够为一条 `jump` 操作记录其可能的目标标号集合。`tbl` 伪操作接收两个参数：一个寄存器和一个立即数标号。

#figs.app-a-op-table(
  [`tbl`], [$r_1, l_2$], [—], [$r_1$ #it[可能持有] $l_2$],
)

`tbl` 操作只能出现在一条 `jump` 之后。下面这段序列

#align(center, table(
  columns: (auto, auto, auto),
  align: (left, left, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.16em),
  [`jump`], [], [$arrow.r r_i$],
  [`tbl`], [$r_i,$ `L01`], [],
  [`tbl`], [$r_i,$ `L03`], [],
  [`tbl`], [$r_i,$ `L05`], [],
  [`tbl`], [$r_i,$ `L08`], [],
))

断言该 `jump` 的目标必为 `L01`、`L03`、`L05` 或 `L08` 之一，而不会是其他标号。

==== 比较与条件分支

ILOC 支持两种分支模型。图 A.1(a) 所示的标准 ILOC 模型使用一条简单的条件分支操作 `cbr` 以及一组六个返回布尔值的比较操作。`cbr` 测试由比较操作产生的布尔值，并跳转到相应的立即数标号。

#margin-note[ILOC 中的所有分支都同时带有一个真路径标号和一个假路径标号。ILOC 没有“顺序落空（fall-through）”路径的概念。]

第二种分支模型见于图 A.1(b)，它包含一条比较操作和一组六条条件分支操作。该模型刻画了这样一种 ISA 情形：比较操作会设置一个“条件码”（参见第 7.4.2 节）。这种模型将关系运算符的选择推迟到分支操作之中。

在示例中，我们将 `comp` 的目标写作 $italic("cc")_i$，以标明它是一个条件码寄存器。`comp` 操作将集合 `{LT, LE, EQ, GE, GT, NE}` 中的某个值写入 $italic("cc")_i$。条件分支则为这六个值中的每一个都提供了一个变体。

#margin-note[实际 ISA 所支持的条件码寄存器数量各不相同。]

==== 谓词执行

谓词执行（predication）是另一种旨在让编译器或汇编程序员避免使用条件分支的特性。带谓词的操作接收一个布尔值，用以决定该操作的结果是否生效。在 ILOC 中，带谓词的操作写作如下形式：

#align(center)[#tt("(")$r_p$#tt(") ?") `add` $r_1, r_2 arrow.r.double r_3$]

这一记法表明：如果 $r_p$ 包含值 `true`，则 $r_3$ 接收 $r_1$ 与 $r_2$ 的值之和；如果 $r_p$ 不包含 `true`，则 $r_3$ 保持不变。

从原则上讲，任何 ILOC 操作都可以带有谓词。但在实践中，对某些操作（例如 `phi` 或 `jump`）施加谓词并无意义。（带谓词的 `jump` 无非就是一条假路径指向紧邻下一条操作的 `cbr`。）

#eac-fig("A.1", [条件分支语法。], [
  #figs.app-a-cond-table(
    [`cmp_LT`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 < r_2$ \ #it[否则]],
    [`cmp_LE`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 <= r_2$ \ #it[否则]],
    [`cmp_EQ`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 = r_2$ \ #it[否则]],
    [`cmp_GE`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 >= r_2$ \ #it[否则]],
    [`cmp_GT`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 > r_2$ \ #it[否则]],
    [`cmp_NE`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 != r_2$ \ #it[否则]],
    [`cbr`], [$r_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $r_1 = mono("true")$ \ #it[否则]],
  )
  #align(center)[(a) 标准分支语法]
  #v(1.0em)
  #figs.app-a-cond-table(
    [`comp`], [$r_1, r_2$], [$italic("cc")_3$], table.cell(colspan: 2)[#it[设置] $italic("cc")_3$],
    [`cbr_LT`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("LT")$ \ #it[否则]],
    [`cbr_LE`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("LE")$ \ #it[否则]],
    [`cbr_EQ`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("EQ")$ \ #it[否则]],
    [`cbr_GE`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("GE")$ \ #it[否则]],
    [`cbr_GT`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("GT")$ \ #it[否则]],
    [`cbr_NE`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("NE")$ \ #it[否则]],
  )
  #align(center)[(b) 用于建模带条件码 ISA 的分支语法]
])

#margin-note[原书图 A.1(b) 与第 A.6 节汇总表中，`cbr_LT` 至 `cbr_NE` 的源操作数列均写作 $italic("cc")_1$，而含义列仍沿用了上一行 `comp` 的目标寄存器名 $italic("cc")_3$（实指源操作数 $italic("cc")_1$ 中的条件码）。]

== A.6　操作码汇总表

以下各页包含列出了全部 ILOC 操作及其含义的汇总表，仅供查阅参考。

#figs.app-a-op-table(
  title: [算术操作],
  [`nop`], [#it[无]], [#it[无]], [#it[单周期、无副作用操作]],
  table.hline(stroke: 0.5pt),
  [`add`], [$r_1, r_2$], [$r_3$], [$r_1 + r_2 arrow.r.double r_3$],
  [`sub`], [$r_1, r_2$], [$r_3$], [$r_1 - r_2 arrow.r.double r_3$],
  [`mult`], [$r_1, r_2$], [$r_3$], [$r_1 times r_2 arrow.r.double r_3$],
  [`div`], [$r_1, r_2$], [$r_3$], [$r_1 div r_2 arrow.r.double r_3$],
  table.hline(stroke: 0.5pt),
  [`addI`], [$r_1, c_2$], [$r_3$], [$r_1 + c_2 arrow.r.double r_3$],
  [`subI`], [$r_1, c_2$], [$r_3$], [$r_1 - c_2 arrow.r.double r_3$],
  [`rsubI`], [$r_1, c_2$], [$r_3$], [$c_2 - r_1 arrow.r.double r_3$],
  [`multI`], [$r_1, c_2$], [$r_3$], [$r_1 times c_2 arrow.r.double r_3$],
  [`divI`], [$r_1, c_2$], [$r_3$], [$r_1 div c_2 arrow.r.double r_3$],
  [`rdivI`], [$r_1, c_2$], [$r_3$], [$c_2 div r_1 arrow.r.double r_3$],
  table.hline(stroke: 0.5pt),
  [`lshift`], [$r_1, r_2$], [$r_3$], [$r_1 lt.double r_2 arrow.r.double r_3$],
  [`lshiftI`], [$r_1, c_2$], [$r_3$], [$r_1 lt.double c_2 arrow.r.double r_3$],
  [`rshift`], [$r_1, r_2$], [$r_3$], [$r_1 gt.double r_2 arrow.r.double r_3$],
  [`rshiftI`], [$r_1, c_2$], [$r_3$], [$r_1 gt.double c_2 arrow.r.double r_3$],
  table.hline(stroke: 0.5pt),
  [`and`], [$r_1, r_2$], [$r_3$], [$r_1 and r_2 arrow.r.double r_3$],
  [`andI`], [$r_1, c_2$], [$r_3$], [$r_1 and c_2 arrow.r.double r_3$],
  [`or`], [$r_1, r_2$], [$r_3$], [$r_1 or r_2 arrow.r.double r_3$],
  [`orI`], [$r_1, c_2$], [$r_3$], [$r_1 or c_2 arrow.r.double r_3$],
  [`xor`], [$r_1, r_2$], [$r_3$], [$r_1 med italic("xor") med r_2 arrow.r.double r_3$],
  [`xorI`], [$r_1, c_2$], [$r_3$], [$r_1 med italic("xor") med c_2 arrow.r.double r_3$],
)

#figs.app-a-op-table(
  title: [数据传送操作],
  [`loadI`], [$c_1$], [$r_2$], [$c_1 arrow.r.double r_2$],
  [`load`], [$r_1$], [$r_2$], [$mono("MEMORY")(r_1) arrow.r.double r_2$],
  [`loadAI`], [$r_1, c_2$], [$r_3$], [$mono("MEMORY")(r_1 + c_2) arrow.r.double r_3$],
  [`loadAO`], [$r_1, r_2$], [$r_3$], [$mono("MEMORY")(r_1 + r_2) arrow.r.double r_3$],
  table.hline(stroke: 0.5pt),
  [`cload`], [$r_1$], [$r_2$], [#it[字符] #tt("load")],
  [`cloadAI`], [$r_1, c_2$], [$r_3$], [#it[字符] #tt("loadAI")],
  [`cloadAO`], [$r_1, r_2$], [$r_3$], [#it[字符] #tt("loadAO")],
  table.hline(stroke: 0.5pt),
  [`store`], [$r_1$], [$r_2$], [$r_1 arrow.r.double mono("MEMORY")(r_2)$],
  [`storeAI`], [$r_1$], [$r_2, c_3$], [$r_1 arrow.r.double mono("MEMORY")(r_2 + c_3)$],
  [`storeAO`], [$r_1$], [$r_2, r_3$], [$r_1 arrow.r.double mono("MEMORY")(r_2 + r_3)$],
  table.hline(stroke: 0.5pt),
  [`cstore`], [$r_1$], [$r_2$], [#it[字符] #tt("store")],
  [`cstoreAI`], [$r_1$], [$r_2, c_3$], [#it[字符] #tt("storeAI")],
  [`cstoreAO`], [$r_1$], [$r_2, r_3$], [#it[字符] #tt("storeAO")],
  table.hline(stroke: 0.5pt),
  [`i2i`], [$r_1$], [$r_2$], [$r_1 arrow.r.double r_2$ #it[（针对整数）]],
  [`c2c`], [$r_1$], [$r_2$], [$r_1 arrow.r.double r_2$ #it[（针对字符）]],
  [`c2i`], [$r_1$], [$r_2$], [#it[将字符转换为整数]],
  [`i2c`], [$r_1$], [$r_2$], [#it[将整数转换为字符]],
  table.hline(stroke: 0.5pt),
  [`phi`], [$r_1, r_2, r_3$], [$r_4$], [$phi(r_1, r_2, r_3) arrow.r.double r_4$ \ #it[可带任意数量的源操作数]],
  table.hline(stroke: 0.5pt),
  [`c_i2i`], [$r_b, r_1, r_2$], [$r_3$], [$r_1 arrow.r.double r_3$，#it[若] $r_b = mono("true")$ \ $r_2 arrow.r.double r_3$，#it[否则]],
  [`c_c2c`], [$r_b, r_1, r_2$], [$r_3$], [$r_1 arrow.r.double r_3$，#it[若] $r_b = mono("true")$ \ $r_2 arrow.r.double r_3$，#it[否则]],
)

#figs.app-a-op-table(
  title: [跳转操作],
  [`jump`], [—], [$r_1$], [$r_1 arrow.r mono("PC")$],
  [`jumpI`], [—], [$l_1$], [$l_1 arrow.r mono("PC")$],
  [`tbl`], [$r_1, l_2$], [—], [$r_1$ #it[可能持有] $l_2$],
)

#figs.app-a-cond-table(
  title: [标准条件分支语法],
  [`cmp_LT`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 < r_2$ \ #it[否则]],
  [`cmp_LE`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 <= r_2$ \ #it[否则]],
  [`cmp_EQ`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 = r_2$ \ #it[否则]],
  [`cmp_GE`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 >= r_2$ \ #it[否则]],
  [`cmp_GT`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 > r_2$ \ #it[否则]],
  [`cmp_NE`], [$r_1, r_2$], [$r_3$], [$mono("true") arrow.r.double r_3$ \ $mono("false") arrow.r.double r_3$], [#it[若] $r_1 != r_2$ \ #it[否则]],
  [`cbr`], [$r_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $r_1 = mono("true")$ \ #it[否则]],
)

#figs.app-a-cond-table(
  title: [备选条件分支语法],
  [`comp`], [$r_1, r_2$], [$italic("cc")_3$], table.cell(colspan: 2)[#it[将] $italic("cc")_3$ #it[设为以下值之一：] \ `{LT, LE, EQ, GE, GT, NE}`],
  [`cbr_LT`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("LT")$ \ #it[否则]],
  [`cbr_LE`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("LE")$ \ #it[否则]],
  [`cbr_EQ`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("EQ")$ \ #it[否则]],
  [`cbr_GE`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("GE")$ \ #it[否则]],
  [`cbr_GT`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("GT")$ \ #it[否则]],
  [`cbr_NE`], [$italic("cc")_1$], [$l_2, l_3$], [$l_2 arrow.r mono("PC")$ \ $l_3 arrow.r mono("PC")$], [#it[若] $italic("cc")_3 = mono("NE")$ \ #it[否则]],
)
