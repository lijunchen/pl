#import "../common.typ": *

= 索引 <ssa-index>

本索引沿用英文原书词条的字母排序（首为符号，其后依次为 A–Z），页码对应英文原书印刷页码，便于对照检索；词条中在译名后以括号加注英文原词。原书草稿的索引编制于部分章节（第 7、8、16、17、19、22 章）尚未并入之时，其页码与正文不符，译本已按原书页边的索引标记逐一校正；上述各章的术语原索引未收。

#[
  #let entry(head, ..subs) = {
    par(head)
    for s in subs.pos() {
      context if target() == "html" {
        par[#html.elem("span", attrs: (class: "idx-sub"))[]#s]
      } else {
        block(spacing: 0.42em, inset: (left: 1.1em), s)
      }
    }
  }
  #set text(size: 8.6pt)
  #set par(leading: 0.62em, spacing: 0.42em, first-line-indent: 0pt, justify: false)
  #set block(spacing: 0.42em)
  #show: body => context if target() == "html" { body } else { columns(2, gutter: 1.8em, body) }

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[Symbols])))

  #entry([$gamma$ 函数（$gamma$-function），8])
  #entry([$phi$ 归约（$phi$ reduction, reduction），284])
  #entry([$phi$ 移除（$phi$ removal, reduction），284])
  #entry([$phi_"entry"$ 函数（$phi_"entry"$-function），195])
  #entry([$phi_"entry"$ 节点（$phi_"entry"$-node），131])
  #entry([$phi_"exit"$ 函数（$phi_"exit"$-function），195])
  #entry([$phi_"exit"$ 节点（$phi_"exit"$-node），132])
  #entry([$phi_"if"$ 函数（$phi_"if"$-function），8, 195, 283, 285])
  #entry([$psi$-SSA 形式（$psi$-SSA form），287])
  #entry([$psi$-T-SSA，212, 213])
  #entry([$psi$ 置换（$psi$-permutation），210])
  #entry([$psi$ 投影（$psi$-projection），209, 289])
  #entry([$psi$ 提升（$psi$-promotion），210])
  #entry([$psi$ 归约（$psi$-reduction），209])
  #entry([$Phi$ 函数（$Phi$-function），141])
  #entry([$phi$ 函数（$phi$-function），7])
  #entry([$phi$ 函数，作为多路选择器（$phi$-function, as multiplexer），7, 8, 115, 258])
  #entry([$phi$ 函数，降级（$phi$-function, lowering），298])
  #entry([$phi$ 函数，并行语义（$phi$-function, parallel semantic of），8])
  #entry([$phi$ 函数操作数，非拆分的（$phi$-function operands, non-split），302])
  #entry([$phi$ 函数操作数，拆分的（$phi$-function operands, split），302])
  #entry([$phi$ 网（$phi$-web），21, 36, 298, 302])
  #entry([$phi$ 网，发现（$phi$-web, discovery），36, 304])
  #entry([$psi$ 函数（$psi$-function），206, 288])
  #entry([$psi$ 网（$psi$-web），213–215])
  #entry([$sigma$ 函数（$sigma$-function），174, 185, 258])
  #entry([$psi$ 内联（$psi$-inlining），209])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[A])))

  #entry([亲和（affinity），304])
  #entry([激进合并（aggressive coalescing），37])
  #entry([别名分析（Alias analysis），361, 362])
  #entry([$alpha$ 重命名（$alpha$-renaming），70])
  #entry(
    [分析（analysis）],
    [空指针，179, 181],
    [范围，170, 177, 180],
  )
  #entry([分析，需求驱动的（analysis, demand-driven），198])
  #entry([分析，符号（analysis, symbolic），197])
  #entry([应用程序二进制接口（application binary interface），300])
  #entry([可用（available），145])
  #entry([可用，可能（available, can be），145])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[B])))

  #entry([回边（back edge），54, 55, 118])
  #entry([后端，编译器（back-end, compiler），12, 206])
  #entry([后向分析（backward analysis），113, 115, 176])
  #entry([基本块早点（basic-block early），310])
  #entry([基本块出口（basic-block exit），305])
  #entry([基本块晚点（basic-block late），310])
  #entry([位集（bitsets），122])
  #entry(
    [块（block）],
    [下沉，79],
  )
  #entry([分支合并（branch coalescing），292])
  #entry([分支指令问题（branch instruction problem），300, 301])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[C])))

  #entry([C-SSA，22, 211])
  #entry([调用约定（calling conventions），253, 298])
  #entry([CFG 合并（CFG merge），263])
  #entry([递归链（chain of recurrences），133])
  #entry([混沌迭代（chaotic iteration），177])
  #entry([弦图（chordal graph），19])
  #entry([电路的空间组合（circuits, spatial combination of），348])
  #entry([电路的时间组合（circuits, temporal combination of），348])
  #entry([类推断（class inference），178, 180])
  #entry([cmov，257])
  #entry([cmov 指令（cmov, instruction），257])
  #entry([合并（coalescing），213, 287])
  #entry([合并，激进（coalescing, aggressive），298])
  #entry([合并，保守（coalescing, conservative），298])
  #entry([合并，变量的（coalescing, of variables），36])
  #entry([代码生成（code generation），253])
  #entry([代码选择（code selection），203, 253])
  #entry([公共子表达式消除（common subexpression elimination），139])
  #entry([组合式等式推理（compositional equational reasoning），70])
  #entry([条件传送（conditional move），283])
  #entry([合取谓词合并（conjunctive predicate merge），286])
  #entry([保守合并（conservative coalescing），37])
  #entry([常量传播（constant propagation），209, 255])
  #entry([构造，见 SSA])
  #entry([构造，$psi$-SSA 的（construction, of $psi$-SSA），208])
  #entry([continuation 传递风格（continuation passing style），70])
  #entry([控制依赖（control dependency），346])
  #entry([控制流图（control-flow graph），7, 189])
  #entry([常规，见 SSA])
  #entry(
    [常规 SSA（conventional SSA），36, 258],
    [C-SSA，298],
  )
  #entry([常规 SSA 形式（conventional SSA form），36])
  #entry([常规 SSA 形式，CSSA（conventional SSA form, CSSA），35])
  #entry([常规 SSA，C-SSA（conventional SSA, C-SSA），36, 298])
  #entry([常规，使 SSA 成为（conventional, making SSA），38])
  #entry([复制，插入（copies, insertion），298])
  #entry([复制折叠（copy folding），16, 286, 300, 306])
  #entry([复制模式，$phi$ 运算的语义（copy mode, semantic of $phi$-operator），310])
  #entry([复制传播（copy-propagation），40])
  #entry([CPS，见 continuation])
  #entry([关键边（critical edge），36, 144, 186, 297])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[D])))

  #entry([数据依赖（data dependency），346])
  #entry([数据流分析（data-flow analysis），10, 113])
  #entry([数据流分析，稠密（data-flow analysis, dense），10])
  #entry([数据流分析，非零值（data-flow analysis, non-zero value），10, 255])
  #entry([数据流分析，稀疏（data-flow analysis, sparse），11])
  #entry([数据流图（data-flow graph），189])
  #entry([解合并（de-coalescing），308])
  #entry([死 $phi$ 函数（dead $phi$-functions），39])
  #entry([死代码消除（dead code elimination），39, 183, 202, 209, 297, 300])
  #entry([死代码消除，部分（dead code elimination, partial），150])
  #entry([死节点消除（dead node elimination），202])
  #entry([专用寄存器（dedicated registers），255, 298])
  #entry([定值-使用链（def-use chains），11, 15, 32, 39, 126, 208, 288])
  #entry([定值，$phi$ 函数的（definitions, of $phi$-functions），115])
  #entry([稠密分析（dense analysis），171])
  #entry([依赖，反（dependence, anti-），288])
  #entry([依赖，控制（dependence, control-），207, 260, 281, 288])
  #entry([依赖，数据（dependence, data-），281, 288])
  #entry([依赖，流（dependence, flow-），206])
  #entry(
    [消解，见 SSA，22],
    [SSA，85],
  )
  #entry([消解，SSA（destruction, SSA），122])
  #entry([直接风格（direct style），73])
  #entry([可忽略模型（dismissible model），283])
  #entry([DJ 图（DJ-graph），31, 45, 46])
  #entry([支配（dominance），18])
  #entry([支配边，D 边（dominance edge, D-edge），31])
  #entry([支配边界（dominance frontier），45])
  #entry([支配边界边，DF 边（dominance frontier edge, DF-edge），31, 46])
  #entry([支配边界，构造（dominance frontier, construction），32])
  #entry([支配边界，DF（dominance frontier, DF），29, 45])
  #entry([支配性质（dominance property），29, 306])
  #entry([支配性质，具有该性质的 SSA 形式（dominance property, SSA form with），35])
  #entry([严格支配（dominates, strictly），29])
  #entry(
    [支配者（dominator）],
    [直接，18],
    [树，18, 46, 308, 309],
  )
  #entry([下安全（downsafe），144])
  #entry(
    [丢弃（dropping）],
    [$lambda$，78],
    [参数，80],
  )
  #entry([重复边问题（duplicated edge problem），300, 301])
  #entry([重复边（duplicated edges），297])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[E])))

  #entry([早点，基本块的（early point, of a basic block），310])
  #entry([边分割（edge splitting），36, 37, 297])
  #entry([空块消除（empty block elimination），297, 300])
  #entry([入口节点（entry node），120])
  #entry([EPIC，257])
  #entry([可产生异常的指令（excepting instruction），259])
  #entry([表达式 SSA 形式（expression SSA form），142])
  #entry([表达式树（expression tree），140])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[F])))

  #entry([因子化冗余图（factored redundancy graph），141])
  #entry([直落（fall-through），148])
  #entry([故障安全（fault safety），148])
  #entry([布图规划（floor-planing），355])
  #entry([形式参数（formal parameters），68])
  #entry([前向控制流图（forward control flow graph），16, 54, 113, 118])
  #entry([前向迭代支配边界（forward iterated dominance frontier），56])
  #entry([前向控制流图，修改的（forward control flow graph, modified），123])
  #entry([FPGA，345])
  #entry([自由，见变量])
  #entry([完全冗余（full redundancy），140])
  #entry([完全可预期，见下安全])
  #entry([函数式语言（functional language），12, 345])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[G])))

  #entry([门（gate），206])
  #entry([门控指令（gated instruction），283])
  #entry([门控单赋值（gated single assignment），195, 204])
  #entry([门控 SSA（gated SSA），350])
  #entry([门控 SSA 形式（Gated-SSA form），206, 285])
  #entry([门控函数（gating functions），195])
  #entry([全局值编号（global value numbering），209, 306])
  #entry([守卫（guard），205, 206, 289])
  #entry([GVN-PRE，156])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[H])))

  #entry([硬件编译（hardware compilation），341])
  #entry([硬件循环（hardware loop），254, 256, 300])
  #entry([超块（hyper-block），262, 349])
  #entry([超块形成（hyperblock formation），291])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[I])))

  #entry([if 转换（if-conversion），208, 259, 281])
  #entry([直接，见支配者])
  #entry([增量更新，SSA 的（incremental update, of SSA），290])
  #entry([诱导变量识别（induction variable recognition），129, 209])
  #entry([$phi$ 函数插入，悲观的（insertion of $phi$-function, pessimistic），40, 63, 65])
  #entry([插入，$phi$ 函数的（insertion, of $phi$-function），28, 45])
  #entry([指令（instruction），255])
  #entry([指令级并行，ILP（Instruction Level Parallelism, ILP），281])
  #entry([指令调度，预处理（instruction scheduling, prepass），262])
  #entry(
    [指令集体系结构（instruction set architecture），300],
    [ISA，253, 254, 298],
  )
  #entry([指令，kill（instruction, kill），256])
  #entry([指令，谓词定值（instruction, predicate define），257])
  #entry([指令，伪（instruction, pseudo-），256])
  #entry([冲突（interference），19, 23, 214, 215, 297, 303, 304])
  #entry([冲突检查（interference check），307])
  #entry([冲突图（interference graph），19, 304, 305])
  #entry([冲突，保守（interference, conservative），306])
  #entry([冲突，基于相交（interference, intersection based），307])
  #entry([冲突，强（interference, strong），302])
  #entry([冲突，终极（interference, ultimate），305])
  #entry([冲突，更新（interference, updating），306])
  #entry([冲突，基于值（interference, value based），306, 307])
  #entry([内部节点（interior node），174])
  #entry([不变式（invariants），258])
  #entry([不可约（irreducible），120])
  #entry([不可约 CFG（irreducible CFG），56, 87, 114])
  #entry([隔离，$phi$ 节点的（isolation, of $phi$-node），299, 305])
  #entry([迭代支配边界（iterated dominance frontier），45, 48, 53])
  #entry([迭代支配边界，$"DF"^+$（iterated dominance frontier, $"DF"^+$），29])
  #entry([迭代后支配边界（iterated post-dominance frontier），182])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[J])))

  #entry([汇合边，J 边（join edge, J-edge），31, 46])
  #entry([汇合节点（join node），17, 46])
  #entry([汇合集（join set），29])
  #entry([跳转线程化（jump threading），60])
  #entry(
    [即时编译器（just-in-time compiler）],
    [JIT，299],
  )
  #entry([即时编译器，JIT（just-in-time compiler, JIT），12])
  #entry([$lambda$ 丢弃（$lambda$-dropping），78])
  #entry([$lambda$ 记号（$lambda$-notation），71])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[L])))

  #entry([晚点，基本块的（late point, of a basic block），310])
  #entry([最近公共祖先（least common ancestor），128])
  #entry([let 绑定（let-binding），68])
  #entry([let 范式（let-normal form），75])
  #entry([letrec，87])
  #entry([活跃范围钉定（live range pinning），256, 300])
  #entry([活跃范围，作为支配树的子树（live range, as a dominator sub-tree），309])
  #entry([入口活跃（live-in），115, 116])
  #entry([出口活跃（live-out），115])
  #entry([活跃范围（live-range），18, 21, 28, 114, 115, 216])
  #entry([活跃范围分割（live-range splitting），28, 33, 59])
  #entry(
    [活跃性（liveness），19, 113, 114, 214, 253],
    [$phi$ 函数，115, 305, 310],
  )
  #entry([活跃性检查（liveness check），122, 216, 307])
  #entry([加载，可忽略异常的（load, dismissible），259, 284])
  #entry([加载，推测（load, speculative），284])
  #entry([局部变量（local variable），39])
  #entry([查找表（lookup table），353])
  #entry([循环头（loop header），118])
  #entry([循环嵌套森林（loop nesting forest），45, 53, 87, 113, 258])
  #entry([循环闭合（loop-closed），83])
  #entry([丢失复制问题（lost-copy problem），85, 299, 300, 305])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[M])))

  #entry([具体化，复制的（materialization, of copies），310])
  #entry([最小 SSA（minimal SSA），18])
  #entry([最小 SSA 形式（minimal SSA form），28, 35, 287])
  #entry([最小，使 SSA 成为（minimal, making SSA），40, 66])
  #entry([最小，使 SSA 成为非（minimal, making SSA non-），40])
  #entry([单子式 IR（monadic IR），90])
  #entry([多路选择器（multiplexer），350])
  #entry([多路选择器，逻辑电路（multiplexer, logic circuit），345])
  #entry([多路选择模式，$phi$ 运算的语义（multiplexing mode, semantic of $phi$-operator），305])
  #entry([迷思（myths），13])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[N])))

  #entry([名字，见变量])
  #entry([非严格（non-strict），18])
  #entry([规范化 $psi$（normalized-$psi$），213])
  #entry([空指针分析（null pointer analysis），179, 181])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[O])))

  #entry([操作数，间接（operand, indirect），255])
  #entry([操作数，显式（operands, explicit），254])
  #entry([操作数，隐式（operands, implicit），254])
  #entry([操作（operation），255])
  #entry([运算符（operator），255])
  #entry(
    [最外层排除循环（outermost excluding loop），120],
    [OLE，120],
  )
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[P])))

  #entry([并行复制（parallel copies），36, 174, 256, 258, 299, 300, 302])
  #entry([并行复制，串行化（parallel copy, sequentialization of），38, 311])
  #entry([并行执行（parallel execution），288])
  #entry([并行化（parallelisation），192, 194, 203])
  #entry([并行性（parallelism），281])
  #entry([参数丢弃（parameter dropping），80])
  #entry([部分积归约树（partial product reduction tree），352])
  #entry([部分冗余（partial redundancy），140])
  #entry([部分冗余消除（partial redundancy elimination），209])
  #entry([按变量划分的格（partitioned lattice per variable），172])
  #entry([按变量划分的问题（partitioned variable problems），172])
  #entry([路径复制（path duplication），60, 285, 291])
  #entry([PDG，谓词节点（PDG, predicate nodes），192])
  #entry([PDG，区域节点（PDG, region nodes），192])
  #entry([PDG，语句节点（PDG, statement nodes），192])
  #entry([phi-lists，261])
  #entry([phi-ops，261])
  #entry([phi 网（phiweb），140, 211])
  #entry([PHP，359])
  #entry([钉定 $phi$ 网（pin-$phi$-web），303])
  #entry([钉定（pinning），213, 256, 300])
  #entry([PLV 问题（PLV problems），172])
  #entry([PRE，见冗余消除，140])
  #entry([PRE，计算最优性（PRE, computational optimality），143])
  #entry([PRE，正确性（PRE, correctness），143])
  #entry([PRE，生存期最优性（PRE, lifetime optimality），144])
  #entry([PRE，加载的（PRE, of loads），151])
  #entry([PRE，加载与存储的（PRE, of loads and stores），150])
  #entry([PRE，存储的（PRE, of stores），151])
  #entry([PRE，安全性（PRE, safety），143])
  #entry([PRE，推测（PRE, speculative），147])
  #entry([谓词（predicate），205, 206])
  #entry([谓词提升（predicate promotion），260])
  #entry([谓词化执行（predicated execution），205, 257, 281, 287])
  #entry([谓词化切换指令（predicated switching instruction），260])
  #entry([谓词化切换，SSA（predicated switching, SSA-），260])
  #entry([谓词化（predication），209])
  #entry([谓词化，完全（predication, full），282])
  #entry([谓词化，部分（predication, partial），210, 283])
  #entry([程序依赖图（program dependence graph），192, 203, 260, 350])
  #entry([程序切片（program slicing），204])
  #entry([投影（projection），289])
  #entry([剪枝 SSA（pruned SSA），20])
  #entry([剪枝 SSA 形式（pruned SSA form），35, 66, 287])
  #entry([剪枝 SSA，构建（pruned SSA, building），39])
  #entry([伪寄存器（pseudo registers, see pseudo registers）])
  #entry([PVP，172])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[R])))

  #entry([范围分析（range analysis），170, 177, 180, 255])
  #entry([可达，被某个定值（reachable, by a definition），28, 54])
  #entry([到达定值（reaching definition），34])
  #entry([可约 CFG（reducible CFG），40, 55, 66, 86, 113, 116, 120])
  #entry([可约循环（reducible loop），53, 129])
  #entry(
    [冗余（redundancy）],
    [词法，140],
  )
  #entry(
    [冗余消除（redundancy elimination），139],
    [完全，139],
    [部分，139],
    [语法驱动，139],
    [值驱动，139],
  )
  #entry([引用透明性（referential transparency），6, 69, 350])
  #entry([区域节点（region node），350])
  #entry([寄存器分配（register allocation），12, 19, 37, 253, 256])
  #entry([寄存器提升（register promotion），149])
  #entry([寄存器元组（register tuples），256])
  #entry([寄存器，状态（registers, status），255])
  #entry([重新实体化（rematerialization），203])
  #entry([重命名，表达式的（renaming, of expressions），142])
  #entry([重命名，变量的（renaming, of variable），28, 33, 45, 208, 286, 297])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[S])))

  #entry([标量演化（scalar evolution），203])
  #entry([调度（scheduling），281])
  #entry(
    [作用域（scope）],
    [静态，69],
  )
  #entry([脚本语言，动态语言（Scripting language, Dynamic language），359])
  #entry([select 指令（select, instruction），254, 257, 281, 283])
  #entry([半剪枝 SSA（semi-pruned SSA），39])
  #entry(
    [副作用（side effect）],
    [表达式，140],
    [语句，140],
  )
  #entry([SIMD，254])
  #entry([单定值性质（single definition property），28, 205])
  #entry([单入口节点／单出口节点，SESE（single-entry-node/single-exit-node, SESE），284])
  #entry([单入口单出口区域（single-entry-single-exit region），261])
  #entry([稀疏分析（sparse analysis），171])
  #entry([稀疏集（sparseset），122])
  #entry([推测（speculation），210, 211, 255, 282, 283, 287, 288])
  #entry([推测执行（speculative execution），281])
  #entry([分割策略（splitting strategy），180])
  #entry(
    [SSA],
    [构造，27],
    [常规，22],
    [消解，22, 27, 85, 211],
    [最小，18, 45],
    [迷思，13],
    [剪枝，20],
    [变换后的，22],
  )
  #entry([SSA 消解（SSA destruction），35, 297])
  #entry([SSA 图（SSA graph），190])
  #entry([SSA 图，基于需求的（SSA graph, demand-based），190])
  #entry([SSA，消解（SSA, destruction），297])
  #entry([SSA，图（SSA, graph），189])
  #entry([SSA，机器级（SSA, machine level），297])
  #entry([SSA，更新（SSA, updating），298])
  #entry([SSAPRE，140, 143, 258])
  #entry([SSAPRE，安全性准则（SSAPRE, safety criterion），144])
  #entry([SSI，见静态单信息，173])
  #entry([SSI 消解（SSI destruction），186])
  #entry([SSU，见静态单使用，152])
  #entry([SSUPRE，153])
  #entry([栈指针（stack pointer），301])
  #entry([静态单信息（Static Single Information），169, 170, 173])
  #entry([静态单使用（static single use），153, 176, 187])
  #entry([存储，谓词化（store, predicated-），260])
  #entry([强度削减（strength reduction），203])
  #entry([严格 SSA 形式（strict SSA form），35, 113])
  #entry([严格，使 SSA 成为（strict, making SSA），38])
  #entry([严格，使 SSA 成为非（strict, making SSA non-），40])
  #entry([严格性（strictness），18])
  #entry([交换问题（swap problem），85, 300])
  #entry([符号寄存器，见伪寄存器])
  #entry([同步数据流（synchronous data flow），345])
  #entry([SystemC，343])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[T])))

  #entry([T-SSA，22])
  #entry([尾复制（tail duplication），291])
  #entry([尾递归（tail-recursive），73])
  #entry([临时变量，见伪寄存器])
  #entry([top（top, top），10])
  #entry([变换后的，见 SSA])
  #entry([变换后的 SSA，T-SSA（transformed SSA, T-SSA），36, 259])
  #entry([暂态信息（transient information），258])
  #entry([退出 SSA 的翻译（translation out of SSA），22])
  #entry([树扫描（tree scan），20, 122])
  #entry([两地址模式（two-address mode），254, 256, 297, 301])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[U])))

  #entry([未定义代码消除（undefined code elimination），183])
  #entry([未定义变量（undefined variable），35])
  #entry([展开（unrolling），84])
  #entry([向上暴露的使用（upward exposed use），19, 114, 115])
  #entry([使用-定值链（use-def chain），15, 39, 133, 190])
  #entry([使用，$phi$ 函数的（uses, of $phi$-functions），115])
  #entry([使用，$psi$ 函数的（uses, of $psi$-functions），214, 215])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[V])))

  #entry([值编号（value numbering），154])
  #entry([值编号，全局（value numbering, global），154])
  #entry([值编号，乐观（value numbering, optimistic），155])
  #entry([值状态依赖图（value state dependence graph），198])
  #entry(
    [变量（variable）],
    [自由，69],
    [名字，33],
    [版本，33],
  )
  #entry([变量名（variable name），7, 21, 28])
  #entry([变量重命名（variable renaming），183])
  #entry([变量版本（variable version），142, 297])
  #entry([Verilog，341])
  #entry([版本，见变量])
  #entry([超长指令字，VLIW（Very Long Instruction Word, VLIW），281])
  #entry([VHDL，341])
  #entry([虚拟隔离，$phi$ 节点的（virtual isolation, of $phi$-node），309])
  #entry([虚拟寄存器，见伪寄存器])
  #entry([Vivado，343])
  #entry([VLIW，254, 346])
  #entry([VSDG，198])
  #entry([VSDG，$gamma$ 节点（VSDG, $gamma$-nodes），200])
  #entry([VSDG，$theta$ 节点（VSDG, $theta$-nodes），200])
  #entry([VSDG，串行化边（VSDG, serializing edge），200])
  #entry([VSDG，状态节点（VSDG, state nodes），200, 202])
  #entry([VSDG，值节点（VSDG, value nodes），200])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[W])))

  #entry([WCET，260])
  #entry([网，见 $phi$ 网，263])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[X])))

  #entry([Xilinx LUT，354])
]
