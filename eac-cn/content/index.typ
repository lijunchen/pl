#import "../common.typ": *

= 索引

本索引沿用英文原书词条的字母排序（首词为符号，其后依次为 A–Z），页码对应英文原书第 3 版印刷页码，便于对照检索；词条中酌情在译名后以括号加注英文原词或常用缩写。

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

  #entry([$epsilon.alt$-产生式（$epsilon.alt$-production），103])
  #entry([$epsilon.alt$-转移（$epsilon.alt$-transition），46, 60, 62, 78])
  #entry(
    [$phi.alt$ 函数（$phi.alt$-function），193–196, 423, 469, 470, 545],
    [参数，196, 470],
    [多余的，195],
    [插入，195, 471, 545],
    [插入算法，471, 472, 477, 479, 515],
  )
  #entry([$r_"arp"$（活动记录指针寄存器），19])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[A])))

  #entry(
    [抽象语法树（Abstract syntax tree, AST），163, 164, 166, 167, 169],
    [构造，167, 217, 224],
    [近源码，212],
    [结构，167],
  )
  #entry([接受动作（Accept action），123, 124, 136, 215])
  #entry(
    [访问链（Access links），300, 301, 303],
    [链，303],
    [讨论，302],
    [与全局 display 表的比较，302],
    [使用，301],
  )
  #entry([动作表（Action table），122, 123])
  #entry([激活（Activation），279])
  #entry(
    [活动记录（Activation record, AR），251, 254, 273, 282, 283, 287, 293, 315, 431, 578, 680, 719, 724, 748, 759],
    [分配，285–287, 307],
    [合并，287],
    [堆分配，286, 312],
    [栈分配，286],
    [静态分配，287],
  )
  #entry([活动记录指针（Activation record pointer, ARP），252, 283, 284, 286, 331, 335, 338, 540, 584, 586, 599, 671, 677, 679, 698])
  #entry([活跃值（Active value），197])
  #entry([实参（Actual parameter），174, 249, 277, 283, 294, 339])
  #entry(
    [地址计算（Address calculation），68, 193, 298, 301, 342, 343, 383–385, 389, 673],
    [运行时，390],
  )
  #entry([寻址模式（Address modes），581])
  #entry(
    [地址空间（Address space）],
    [正在执行的进程，727],
    [物理地址空间，254, 255, 269],
    [虚拟地址空间，253, 254],
  )
  #entry(
    [可寻址性（Addressability），282, 298, 304, 307, 319],
    [访问链，300],
    [数据结构，305, 306],
    [display 表，302],
    [名称，278],
    [槽位，284, 303],
    [静态链，300],
  )
  #entry([提前编译器（Ahead-of-time compiler, AOT），4, 713–715, 718, 720, 735])
  #entry([代数恒等式（Algebraic identities），396, 399, 450, 521, 522, 544, 571, 588, 595, 614, 732])
  #entry([Algol 标识符（Algol identifier），43, 88])
  #entry([类 Algol 语言（Algol-like language, ALL），35, 39, 93, 142, 186, 232, 275, 278, 281, 282, 288, 370, 431])
  #entry([别名（Alias），295, 296])
  #entry([对齐约束（Alignment restriction），260])
  #entry(
    [分配（Allocation）],
    [AR, 285–287],
    [分块连续，188, 777],
    [代价，287],
    [堆，286],
    [内存，278],
    [对象记录，290],
  )
  #entry(
    [分配器（Allocator），188],
    [首次适应，310–312],
    [线性扫描，723],
    [内存，286],
    [多池，310, 312],
    [寄存器，192, 199, 202, 335, 338, 386, 395, 417, 433, 488, 537, 541, 542, 552, 576–578, 597, 626, 628, 636, 663–712, 723, 770, 772],
  )
  #entry([选择运算（Alternation），36–38])
  #entry([二义性（Ambiguity），92])
  #entry(
    [二义或有歧义的（Ambiguous），92],
    [歧义分支，174],
    [二义文法，92, 93, 98, 139, 141, 610],
    [歧义跳转，181],
    [歧义引用，401],
    [有歧义值，198],
  )
  #entry([可预期性（Anticipability），465])
  #entry([可预期表达式（Anticipable expressions），457, 465, 530, 533])
  #entry([反依赖（Antidependence），628–630])
  #entry([基于内存池的分配（Arena-based allocation），312, 776, 779])
  #entry(
    [算术（Arithmetic）],
    [运算，97, 206, 243, 341, 350, 361, 390, 416, 581],
    [运算符，12, 21, 96, 330],
    [优先级，97, 406],
  )
  #entry(
    [数组（Array）],
    [按列主序，383],
    [相容性，243],
  )
  #entry(
    [数组元素（Array element），68, 199, 255, 256, 344, 346, 401, 703],
    [地址表达式，384],
    [单个元素，173],
    [引用，17, 111],
    [值，703],
  )
  #entry(
    [数组地址计算（Array-address calculation），255, 256, 341–347],
    [一维数组，341, 342],
    [参数数组，346, 347],
    [二维数组，342–346, 383, 388],
  )
  #entry([自动变量（Automatic variable），201, 251])
  #entry([可用性（Availability），464])
  #entry([可用表达式（Available expressions），457, 464])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[B])))

  #entry(
    [后端（Back end），7–10, 18, 23, 24],
    [生成器，578],
  )
  #entry([无回溯文法（Backtrack-free grammar），106, 111])
  #entry([巴科斯-诺尔范式（Backus-Naur form），89, 99])
  #entry(
    [后向（Backward）],
    [后向分支，549, 721],
    [后向数据流问题，451],
  )
  #entry(
    [基（Base）],
    [基地址，298],
    [基名，471],
  )
  #entry([基本块（Basic block），170, 180, 391])
  #entry([批量回收器（Batch collectors），315])
  #entry([偏置着色（Biased coloring），700])
  #entry(
    [二元 / 二叉（Binary）],
    [二元加法，330],
    [二元节点，218, 604, 605, 616],
    [二元运算，336, 396],
    [二元运算符，143, 157],
    [二分查找，190, 329, 362, 364, 365, 374],
    [二叉树，330, 778, 779, 784, 791],
  )
  #entry([位向量（Bit vectors），773])
  #entry([分块连续分配（Block contiguous allocation），188, 777])
  #entry(
    [布尔（Boolean）],
    [比较，16],
    [取反，143],
    [转换，248],
    [表达式，349],
    [运算，349],
    [运算符，330, 349],
    [值，349],
  )
  #entry(
    [自底向上（Bottom-up）],
    [分配遍，707],
    [框架，216],
    [信息流，216],
    [语法分析器，85, 86, 98, 118–120, 122],
    [遍历，247, 596, 706],
  )
  #entry([自底向上重写系统（Bottom-up rewrite system, BURS），596, 609, 614])
  #entry(
    [分支（Branch）],
    [歧义分支，174],
    [条件分支，16, 176, 225, 350, 352, 353],
    [显式分支，74],
    [直落分支，182],
    [未跳转分支，176, 352],
    [PC 相对分支，182],
    [跳转分支，176, 352],
    [分支目标，181],
  )
  #entry([无分支代码（Branch-free code），170])
  #entry([分支逻辑（Branching logic），68])
  #entry([`break` 语句（Break statement），361, 508])
  #entry([Brzozowski 算法（Brzozowski’s algorithm），78–80])
  #entry([桶散列（Bucket hashing），785])
  #entry([字节码（Bytecode），4, 177])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[C])))

  #entry(
    [缓存（Cache），268],
    [命中率，268],
    [内联缓存，292],
    [高速缓存存储器，267, 268],
    [方法缓存，292],
    [性能，267],
  )
  #entry([调用图（Call graph），174, 497])
  #entry([按名调用绑定（Call-by-name binding），297])
  #entry([按引用调用绑定（Call-by-reference binding），294–296, 304])
  #entry([按值调用绑定（Call-by-value binding），294–296])
  #entry([按值-结果调用绑定（Call-by-value result binding），295])
  #entry([调用图构造（Call-graph construction），497])
  #entry([被调用者（Callee），276])
  #entry([被调用者保存寄存器（Callee-saves register），285])
  #entry([调用者（Caller），276])
  #entry([调用者保存寄存器（Caller-saves register），285])
  #entry([调用序列（Calling sequence），277])
  #entry([`case` 语句（Case statement），362])
  #entry([弦图（Chordal graph），704])
  #entry([色数（Chromatic number），684])
  #entry(
    [类（Class），233],
    [向下转型，322],
    [类层次分析，174],
    [实例，233],
    [方法，233],
    [向上转型，322],
  )
  #entry([经典表达式文法（Classic expression grammar），96])
  #entry([干净溢出（Clean spilling），701])
  #entry([干净值（Clean value），670])
  #entry([封闭类结构（Closed class structure），235])
  #entry(
    [闭包（Closure），281],
    [闭包运算符，38],
    [闭包性质，42, 44],
  )
  #entry([无闭包正则表达式（Closure-free regular expressions），77])
  #entry(
    [合并（Coalescing），395, 687],
    [迭代合并，700],
  )
  #entry(
    [代码（Code）],
    [代码提升，537],
    [代码移动，383],
  )
  #entry([代码生成器生成器（Code-generator generator），578])
  #entry([按列主序（Column-major order），256])
  #entry([补偿代码（Compensation code），642])
  #entry([编译单元（Compilation unit），439])
  #entry([编译器（Compiler），1, 2])
  #entry([补集（Complement），39])
  #entry([完全 FA（Complete FA），44])
  #entry([条件码（Condition code），353])
  #entry(
    [条件（Conditional）],
    [条件分支，16, 176, 225, 350, 352, 353],
    [条件传送，352, 353, 356, 357, 762],
  )
  #entry([NFA 的格局（Configuration of an NFA），47])
  #entry([相容的（Conformable），240])
  #entry([保守合并（Conservative coalescing），699])
  #entry(
    [常量（Constant）],
    [常量折叠，396–398, 443],
    [常量池，184, 187, 202],
  )
  #entry(
    [常量传播（Constant propagation）],
    [稀疏条件常量传播算法，553–558],
    [稀疏简单常量传播算法，493–496],
  )
  #entry(
    [上下文无关文法（Context-free grammar），85, 88–91],
    [$epsilon.alt$-产生式，103],
    [二义性，92],
    [无回溯文法，106],
    [巴科斯-诺尔范式，89],
    [推导，90],
    [提取左公因子，111],
    [左递归，102],
    [最左推导，92],
    [非终结符，89],
    [预测文法，106],
    [产生式，89],
    [右递归，103],
    [最右推导，92],
    [句子，89],
    [句型，90],
    [终结符，89],
    [无用产生式，148],
  )
  #entry(
    [控制流图（Control-flow graph, CFG），86, 87, 162, 170, 180, 357, 392, 393, 450, 451, 522, 524, 597, 598, 643, 644, 726, 733, 735, 763, 779],
    [构造，364],
    [表示形式，779],
  )
  #entry([控制流操作（Control-flow operations），763])
  #entry([复制折叠（Copy folding），488])
  #entry([复制（Copying），315])
  #entry([复制式回收器（Copying collectors），315])
  #entry([关键边（Critical edge），487, 536])
  #entry([关键路径（Critical path），628])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[D])))

  #entry([数据区（Data area），200, 201, 251])
  #entry([数据依赖图（Data-dependence graph），172])
  #entry(
    [数据流分析（Data-flow analysis），17, 418–424, 449–516],
    [可用表达式，464],
    [后向问题，451],
    [#sc[DEDef], 465],
    [定值（Def），172],
    [#sc[DefKill], 457, 465],
    [支配方程，452],
    [#sc[ExprKill], 457, 466],
    [流不敏感，467],
    [前向问题，453],
    [不可约图，505, 506],
    [迭代算法，421],
    [#sc[LiveOut], 419, 457],
    [可能修改问题，467],
    [可能引用问题，468],
    [全路径交汇解，454],
    [乐观主义，495],
    [悲观主义，495],
    [可约图，505],
    [返回跳跃函数，503],
    [#sc[UEExpr], 457, 466],
    [#sc[UEVar], 419, 457],
    [使用（use），172],
    [#sc[VarKill], 419],
  )
  #entry(
    [死（Dead），313],
    [死 $phi.alt$ 函数，472, 475, 478, 515],
    [死辅助结构，777],
    [死代码，522, 528, 567, 733],
    [死代码消除，4, 344, 444, 521, 559, 588, 595, 723, 781],
    [死循环结构，318],
    [死效应，589],
    [死亡对象，315],
    [死操作，528, 591],
    [死序列，540],
    [死空间，313],
    [死值，592],
  )
  #entry(
    [释放（Deallocation），278],
    [代价，318],
    [显式释放，287, 317],
    [隐式释放，287, 313],
    [释放时间有界，314],
  )
  #entry([先定义后使用（Define-before-use），145])
  #entry([定义性出现（Defining occurrence），220])
  #entry([定值（Definition），172])
  #entry([去优化（Deoptimization），742])
  #entry([依赖分析（Dependence analysis），17])
  #entry([依赖图（Dependence graph），620])
  #entry([推导（Derivation），14, 90])
  #entry([推导出（Derives），86])
  #entry([破坏性操作（Destructive operation），176])
  #entry(
    [确定有限自动机（Deterministic finite automaton, DFA），45–47, 88, 137, 188, 609],
    [接受机制，47],
    [最小化，54–59, 78–80, 753],
  )
  #entry([直接地址计算（Direct address computation），363])
  #entry([有向无环图（Directed acyclic graph, DAG），166, 168, 170, 610, 614, 624, 658])
  #entry([脏值（Dirty value），670])
  #entry([分派（Dispatch），291])
  #entry([display 表（Display），302])
  #entry([发散（Diverge），280])
  #entry(
    [支配（Dominance），392, 452],
    [支配边界，472, 473],
    [迭代支配边界，515],
    [支配树，474],
  )
  #entry([内情向量（Dope vector），346])
  #entry([双重缓冲（Double buffering），71])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[E])))

  #entry([运行耗时（Elapsed time），16, 21])
  #entry([枚举类型（Enumerated type），244])
  #entry([尾声序列（Epilog sequence），304, 305])
  #entry([错误状态（Error state），30])
  #entry([转义序列（Escape sequence），39])
  #entry([执行历史（Execution history），278])
  #entry([显式释放（Explicit deallocation），287, 317])
  #entry(
    [扩展基本块（Extended basic block, EBB），392, 411, 544, 642],
    [非平凡 EBB，412],
    [路径，412, 544],
    [树形结构，413],
  )

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[F])))

  #entry([直落分支（Fall-through branch），176])
  #entry([数组的伪零址（False zero of an array），341])
  #entry(
    [有限（Finite）],
    [有限自动机，32],
    [有限闭包，38, 43],
    [有限降链性质，459],
  )
  #entry([FIRST 集（FIRST set），107])
  #entry([首次适应分配器（First-fit allocator），310–312])
  #entry([不动点计算（Fixed-point computation），53])
  #entry([流不敏感（Flow insensitive），467])
  #entry([FOLLOW 集（FOLLOW set），109])
  #entry([形参（Formal parameter），277, 294])
  #entry([前向分支（Forward branch），427])
  #entry([前向数据流问题（Forward data-flow problem），451])
  #entry([自由变量（Free variable），231])
  #entry([前端（Front end），7–11, 15])
  #entry([函数原型（Function prototype），241])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[G])))

  #entry(
    [垃圾回收（Garbage collection），313, 315],
    [复制式回收器，317],
    [分代回收器，317],
    [标记-清扫，317],
    [停止-复制，317],
  )
  #entry([通用寄存器（General purpose register, GPR），671, 673])
  #entry([分代回收器（Generational collectors），317])
  #entry(
    [全局（Global）],
    [全局公共子表达式消除，464],
    [全局数据流分析，419],
    [全局方法，392],
    [全局名称，475],
    [全局优化，392],
    [全局作用域，185],
  )
  #entry([全局 display 表（Global display），300, 302, 307])
  #entry([转移表（Goto tables），122, 123])
  #entry(
    [文法（Grammar），11],
    [二义文法，92, 93, 98, 139, 141, 610],
    [上下文无关文法，85],
    [语言文法，27, 28],
  )
  #entry([图着色（Graph coloring），665])
  #entry([图式中间表示（Graphical intermediate representations），776])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[H])))

  #entry([句柄（Handle），119])
  #entry(
    [散列（Hash）],
    [散列冲突，188],
    [散列函数，783],
    [散列映射，188],
  )
  #entry(
    [散列表（Hash table）],
    [替代技术，190],
    [设计，783],
    [实现，783],
    [开放寻址，786],
    [开散列，785],
    [作用，775],
  )
  #entry(
    [堆（Heap），253, 309],
    [堆分配，286],
    [首次适应分配，310],
    [垃圾回收，315],
    [管理代价，290],
    [多池分配器，312],
    [引用计数，314],
    [运行时堆，309],
  )
  #entry([Hopcroft 算法（Hopcroft’s algorithm），54–59, 61, 75, 79–81, 83])

  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[I])))
  #entry(
    [if-then-else],
    [二义性，93],
    [LR(1) 构造，138],
  )
  #entry([ILOC, 757–768])
  #entry([直接支配节点（IDOM），452])
  #entry([隐式释放，287, 313])
  #entry([诱导变量，560])
  #entry([继承，233])
  #entry([继承层次，185, 233, 234])
  #entry([启动间隔，648])
  #entry(
    [内联],
    [方法缓存，292],
    [替换，431],
  )
  #entry(
    [指令],
    [调度，18, 617–662],
    [选择，18, 575–616],
  )
  #entry([指令集架构（ISA），3, 4, 8, 167, 176, 177, 260, 298, 339, 349, 350, 427, 575, 576, 627])
  #entry([指令级并行（ILP），403, 410, 416, 621, 623, 626])
  #entry([冲突，668])
  #entry([冲突图，669, 685])
  #entry(
    [中间表示（IR），7, 159–207, 757],
    [权威 IR，164],
    [衍生 IR，164],
    [实现，775],
  )
  #entry([解释器，3])
  #entry(
    [过程间，174],
    [数据流分析，174],
    [优化，393],
  )
  #entry([区间图，705])
  #entry(
    [过程内，174],
    [数据流分析，419],
    [优化，392],
  )
  #entry([不规则实体，202])
  #entry([发射槽，618])
  #entry([迭代合并，700])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[J])))
  #entry(
    [JAVA, 3, 4, 25, 29, 35, 36, 39, 40, 97, 161, 176, 177, 185, 186, 202, 234–237, 242, 286, 347, 361, 379, 500, 503, 658, 713, 714, 769, 783],
    [表达式，240],
    [HotSpot 服务器编译器，198, 204, 736, 738],
  )
  #entry([JAVA 虚拟机（JVM），4, 177, 198, 310, 500])
  #entry([汇合点，450])
  #entry(
    [跳转],
    [跳跃函数，501],
    [立即数跳转操作，763],
    [跳转表，363],
  )
  #entry(
    [即时编译器，4, 713–755],
    [JIT 开销，715],
    [JIT 时，714],
  )
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[K])))
  #entry([核心调度，655])
  #entry([关键字，29])
  #entry([被杀死的值，400])
  #entry([Kleene 闭包，37, 38, 42, 43, 75])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[L])))
  #entry([LALR(1), 153])
  #entry([惰性代码外提（LCM），529, 530])
  #entry([叶过程，287, 541])
  #entry([提取左公因子，111])
  #entry(
    [左递归，102, 103],
    [直接左递归，102–104],
    [消除，102],
    [间接左递归，104, 105],
  )
  #entry([最左推导，92])
  #entry([词素，28])
  #entry(
    [词法],
    [层级，227],
    [作用域，185, 227],
  )
  #entry([生命周期，194, 201, 395])
  #entry([线性中间形式，781])
  #entry([线性扫描寄存器分配器，667, 705, 706, 709, 723])
  #entry([线性函数测试替换（LFTR），553, 559, 560, 567, 568])
  #entry(
    [链接约定，277, 304–308, 369–372],
    [尾声序列，304, 305],
    [返回后序列，304, 306],
    [调用前序列，304, 305],
    [序言序列，304, 305],
  )
  #entry(
    [活跃，20],
    [活跃范围，424, 666, 675],
    [活跃变量，306, 418, 457],
  )
  #entry(
    [LL(1)],
    [条件，111],
    [语法分析器，86],
  )
  #entry(
    [局部],
    [最优性，607],
    [优化，391],
  )
  #entry([局部值编号（LVN），396, 397, 496, 520–522, 529, 723, 725])
  #entry([前瞻符号，101])
  #entry(
    [循环],
    [融合，415],
    [不变，17],
    [核心，648],
    [展开，384],
  )
  #entry([循环携带依赖，653])
  #entry([循环闭合分支，549])
  #entry([循环不变代码外提，530])
  #entry(
    [LR(1)],
    [规范项目集族，132],
    [闭包函数，130],
    [goto 函数，131],
    [项目，128],
    [LR(1) 项目，128],
    [语法分析器，86],
    [语法分析算法，122],
    [移进-归约冲突，140],
  )
  #entry([左值（Lvalue），334])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[M])))
  #entry(
    [机器],
    [相关的，518],
    [无关的，518],
  )
  #entry([标记位，315])
  #entry([标记-清扫回收器，314, 315])
  #entry([最大吞噬词法分析器，65])
  #entry([极大 SSA，471])
  #entry([MAXLIVE, 677])
  #entry([交汇算子，454])
  #entry(
    [内存],
    [寻址模式，757],
    [分配，278, 286, 309–318],
    [访存受限，386],
    [模型，197],
  )
  #entry(
    [方法，233],
    [缓存，292],
    [调用，290],
  )
  #entry([微语法，28])
  #entry([模调度，653])
  #entry([单调函数，53])
  #entry([多重继承，237])
  #entry([多池分配器，310, 312])
  #entry([多重集区分，190])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[N])))
  #entry(
    [名称],
    [等价，246],
    [name mangling, 299],
    [解析，184, 227],
  )
  #entry([命名约定，759])
  #entry([NaN, 399])
  #entry([非阻塞操作，621])
  #entry([非确定有限自动机（NFA），45–50, 97, 715, 718])
  #entry([非终结符，89])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[O])))
  #entry([对象，233])
  #entry([栈上代码替换，747])
  #entry(
    [开放],
    [类结构，235],
    [开散列，785],
  )
  #entry(
    [操作],
    [调度，623],
    [操作树，596],
  )
  #entry([算子强度削减，383, 558–568])
  #entry([乐观算法，495])
  #entry(
    [优化，10, 379–447, 517–573, 663–712],
    [Clean 算法，524],
    [代码提升，537],
    [常量传播，493],
    [死代码消除，522],
    [消除不可达代码，527],
    [消除无用代码，522],
    [消除无用控制流，524],
    [发现未初始化变量，418],
    [全局优化，393],
    [全局代码布局，424],
    [全局作用域，392],
    [内联替换，431],
    [过程间优化，393],
    [过程内优化，393],
    [惰性代码外提，529],
    [线性函数测试替换，567],
    [局部作用域，391],
    [局部值编号，395],
    [循环展开，415],
    [循环外提分支，550],
    [算子强度削减，558],
    [过程布局，435],
    [区域作用域，392],
    [重命名，551],
    [优化序列，568],
    [超级块克隆，548],
    [超局部值编号，411],
    [树高平衡，402],
    [全程序优化，393],
    [全程序作用域，393],
  )
  #entry([优化器，9, 15])
  #entry([有序链表，771])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[P])))
  #entry([页，255])
  #entry(
    [参数绑定],
    [按名调用，297],
    [按引用调用，295],
    [按值调用，294],
    [按值-结果调用，295],
  )
  #entry([参数多态，250, 266])
  #entry([语法分析树，92, 94–98, 166])
  #entry([语法分析器，14, 85–157])
  #entry(
    [语法分析，85–157],
    [自底向上语法分析器，98],
    [LL(1) 文法，115],
    [LL(1) 语法分析器，114],
    [LR(1) 语法分析器，121],
    [语法分析器生成器，115],
    [递归下降，112],
    [自顶向下语法分析器，98],
  )
  #entry(
    [部分的],
    [部分死的，733],
    [部分冗余的，529],
  )
  #entry([模式树，596])
  #entry([PC 相对分支，182])
  #entry([窥孔优化，223, 576, 588])
  #entry([物理寄存器，19, 665])
  #entry([流水线，621])
  #entry([多态，233])
  #entry([正闭包，38])
  #entry([后支配，524])
  #entry([后序编号，455])
  #entry([返回后序列，304, 306])
  #entry([幂集，47])
  #entry([调用前序列，304, 305])
  #entry([谓词执行，352])
  #entry([预测文法，106])
  #entry([重定目标过程，8])
  #entry([产生式，89])
  #entry([收益性，381])
  #entry([序言序列，304])
  #entry([提升，542])
  #entry([剪枝 SSA 形式，479])
  #entry([伪冲突，669])
  #entry([伪操作，182])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[Q])))
  #entry([限定名，235])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[R])))
  #entry([范围检查，347])
  #entry([可达性，465])
  #entry([到达定值，457, 464])
  #entry([实时回收器，318])
  #entry([接收者，233])
  #entry([识别器，28])
  #entry([递推，652])
  #entry(
    [递归下降，112],
    [语法分析器，86, 114],
  )
  #entry([归约-归约错误，141])
  #entry([可约图，505])
  #entry([冗余，394, 529])
  #entry(
    [引用],
    [计数，314],
    [引用性出现，220],
    [引用串，680],
  )
  #entry([区域常量，560])
  #entry([区域方法，392])
  #entry(
    [寄存器],
    [类别，671],
    [压力，335, 669],
    [拾荒，701],
  )
  #entry(
    [寄存器分配，18, 192, 199, 202, 335, 338, 386, 395, 417, 433, 488, 537, 541, 542, 552, 576–578, 597, 626, 628, 636, 663–712, 723, 770, 772],
    [色数，684],
    [内存模型，197],
    [恢复，680],
    [溢出，680],
  )
  #entry(
    [正则表达式（RE），36, 38, 40, 42, 87, 715, 724, 752],
    [无环，188],
    [无闭包，204],
    [定义，38],
    [示例，39],
    [有限闭包，38],
    [模式匹配，40],
    [正闭包，38],
    [优先级，38],
    [搜索，718],
  )
  #entry([正则语言，36, 42, 91])
  #entry([关系表达式，349])
  #entry([消除间接左递归，105])
  #entry([保留字，29])
  #entry([恢复活跃范围，664, 674])
  #entry([返回地址，280])
  #entry([逆后序（RPO），455, 456, 458])
  #entry([右递归，103])
  #entry([最右推导，92])
  #entry([按行主序，256])
  #entry(
    [运行时],
    [地址计算，390],
    [堆，253, 309],
    [优化，713–755],
  )
  #entry([右值（Rvalue），334])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[S])))
  #entry([优化的安全性，381, 388])
  #entry([标量优化，517])
  #entry(
    [词法分析器，13, 27, 84],
    [生成器，63, 80],
  )
  #entry(
    [调度，21, 22, 617–662],
    [后向调度，638],
    [平衡调度，637, 658],
    [正确调度，625],
    [调度长度，619, 625],
    [软件流水线，648, 651–657],
  )
  #entry([作用域，184])
  #entry([优化作用域，391])
  #entry([半格，493])
  #entry([句子，89])
  #entry([句型，90])
  #entry([串行化边，632])
  #entry([集合划分，54])
  #entry([影子索引变量，359])
  #entry([移进-归约错误，140])
  #entry([短路求值，351])
  #entry([单语句块，171])
  #entry([软件流水线，648])
  #entry([面条代码，69])
  #entry(
    [溢出活跃范围，199, 664, 674],
    [溢出位置，671],
    [溢出度量，692],
  )
  #entry([栈式分配，286])
  #entry(
    [静态，201],
    [分配，287],
    [分析，450, 451],
    [绑定，227],
    [坐标，228],
    [分派，291],
    [距离，301],
    [静态链，300],
    [变量，201],
  )
  #entry(
    [静态单赋值形式（SSA），190, 193–196, 469–496],
    [复制插入，485],
    [插入 $phi.alt$ 函数，475],
    [极大 SSA 形式，471],
    [名称，471],
    [重命名变量，479],
    [半剪枝 SSA 形式，472],
  )
  #entry([停止-复制回收器，317])
  #entry([存储类别，251])
  #entry([强度削减，383, 558–568])
  #entry([严格支配，473])
  #entry([子类，185, 233])
  #entry([子集构造，49–54, 78])
  #entry([子类型多态，234])
  #entry([超级块克隆，549])
  #entry([超类，185, 233, 234])
  #entry([超类与子类，185])
  #entry([超局部值编号（SVN），411–413])
  #entry([超标量处理器，623])
  #entry([符号表，60, 183])
  #entry([语法类别，27])
  #entry([语法，11])
  #entry([语法树，92])
  #entry([语法驱动翻译，209–273])
  #entry([与语法相关的树，166])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[T])))
  #entry([尾调用，360, 539, 540])
  #entry([跳转分支，176, 352])
  #entry([终结符，89])
  #entry([Thompson 构造，48])
  #entry([三阶段编译器，9])
  #entry([用后即弃代码生成，724])
  #entry([词法单元（token），28])
  #entry([自顶向下语法分析器，98])
  #entry([踪迹构造，643, 644, 723, 727–735])
  #entry([跳板函数，260])
  #entry([转移函数表，152])
  #entry([树高平衡，395, 402–410])
  #entry([类型签名，241])
  #entry([类型，239–250, 265–267])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[U])))
  #entry(
    [无歧义],
    [无二义文法，119, 120],
    [无歧义值，198],
  )
  #entry([全域散列函数，784])
  #entry([不可达的，522])
  #entry([展开并压紧（unroll-and-jam），415])
  #entry([未跳转分支，352])
  #entry([向上暴露，404])
  #entry([使用，172])
  #entry([无用的，522])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[V])))
  #entry([值编号，394])
  #entry([向量，256])
  #entry([极忙表达式，465])
  #entry(
    [超长指令字（VLIW）],
    [DSP 编译器，656, 657],
    [处理器，623],
  )
  #entry(
    [虚拟],
    [地址，253–255],
    [地址空间布局，254],
    [虚拟机，4],
    [内存，191],
    [虚方法，291],
    [名称，191],
    [寄存器，19, 191, 665],
  )
  #entry([可见性，237])
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[W])))
  #entry([空白，61])
  #entry(
    [全程序],
    [方法，393],
    [优化，393],
  )
  #block(above: 0.9em, below: 0.2em, sticky: true, par(text(size: 1.08em, strong[Z])))
  #entry([零代价拆分，702])
]
