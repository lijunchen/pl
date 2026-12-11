#heading(level: 1, numbering: none)[索引]

词条沿用英文原书的排列顺序，页码对应原书印刷版。

#let entry(term, ..subentries) = {
  block(above: 0.35em, below: 0pt, sticky: subentries.pos().len() > 0, par(term))
  for subentry in subentries.pos() {
    block(above: 0.35em, below: 0pt, inset: (left: 1em), par(subentry))
  }
}

#columns(2, gutter: 2em)[
  #set text(size: 0.9em)
  #set par(first-line-indent: 0pt, hanging-indent: 0.8em, justify: false, leading: 0.35em)
  #entry([η 归约，185])
  #entry([68020，#emph[见]; MC68020])
  #entry([抽象机，#emph[见];“机器”下的“抽象机”])
  #entry([抽象语法，9])
  #entry([访问链，103])
  #entry([访问路径，12, 34, 61, 128, 156])
  #entry([活动记录，103])
  #entry([Ada, 7])
  #entry([跨度相关地址，167])
  #entry([寻址方式，155])
  #entry([`alength`, 32])
  #entry([别名，9, 171])
  #entry([分配率，196, 197])
  #entry([交替使用临时寄存器，173])
  #entry([answer，24])
  #entry([`APP`, 12, 14, 34])
  #entry([`arbitrarily`, 24])
  #entry(
    [参数],
    [原子参数，11, 13],
    [消除，72, 184, 185],
    [扁平化，70–2, 184, 185],
    [多参数，16, 58],
  )
  #entry(
    [算术，57],
    [有限精度，23],
  )
  #entry([`ARRAY`, 25])
  #entry([数组边界检查，30])
  #entry([汇编语言，1, 10, 154])
  #entry([赋值，31, 32])
  #entry([异步信号，212])
  #entry([回填，10])
  #entry([基准程序，179])
  #entry([β 收缩，68, 183])
  #entry([β 展开，81, 83–92, 184, 185, 190, 191])
  #entry([β 归约，4])
  #entry([BIBOP, 40, 211])
  #entry([块结构，5])
  #entry([布尔惯用写法优化，75, 185])
  #entry([绑定变量，18])
  #entry([`boxed`, 30])
  #entry([装箱值，39, 62])
  #entry(
    [分支],
    [折叠，184, 185],
    [优化，74],
    [预测，160],
  )
  #entry([字节，25, 32])
  #entry([`BYTEARRAY`, 25])
  #entry([C 语言，7])
  #entry(
    [缓存，187],
    [与垃圾回收的关系，227],
    [效率，180, 194, 195],
    [MIPS, 181],
    [未命中，181, 182],
    [与堆大小的关系，196],
  )
  #entry([call-with-current-continuation，#emph[见]; callcc])
  #entry([按值调用，4])
  #entry([callcc, 64–6, 215])
  #entry([被调用者保存，#emph[见];寄存器])
  #entry([CAML, 200, 202])
  #entry([级联优化，78])
  #entry([`cexp`, 12])
  #entry([Church–Rosser 性质，68])
  #entry([封闭函数，19])
  #entry(
    [闭包，11, 18, 103, 148],
    [变换，10, 18, 103–24],
    [扁平闭包，142, 186],
    [用于链接的闭包，148],
    [链接闭包，142, 186],
    [合并闭包，93, 143],
    [记录，18],
  )
  #entry([代码生成，161, 165])
  #entry([公共子表达式消除，99–102, 139, 184, 185])
  #entry([通信顺序进程，215])
  #entry(
    [比较],
    [折叠，74],
    [运算符，13, 59],
  )
  #entry([编译单元，16, 20, 147])
  #entry([编译时间，198])
  #entry([计算机，#emph[见];机器])
  #entry([`CON`, 50, 60])
  #entry([并发，#emph[见];并行程序设计])
  #entry([Concurrent ML, 215])
  #entry([条件分支，28, 58])
  #entry(
    [常量，155],
    [折叠，68–76, 184, 185],
  )
  #entry(
    [构造子，11, 38, *229*],
    [常量，39],
    [异常，42, 61, 63],
    [表示，39–43, 60],
  )
  #entry([continuation，2, 15, 17, 59])
  #entry([continuation-passing style，2, 9, 11])
  #entry([控制依赖，223])
  #entry([控制流，13])
  #entry([协程，216])
  #entry([CPS，#emph[见];continuation-passing style])
  #entry([CPS 转换，9, 55–66])
  #entry([数据上限，#emph[见];寄存器])
  #entry([数据指针，#emph[见];寄存器])
  #entry([数据表示，37])
  #entry([数据流分析，5, 22])
  #entry(
    [数据类型，11, 37, *38*, *229*],
    [特殊类型，62],
  )
  #entry([死变量，70, 79, 183])
  #entry([`DECON`, 50, 61])
  #entry([可指称值，24])
  #entry([丢弃参数，#emph[见];“参数”下的“消除”])
  #entry([`dvalue`, 24])
  #entry([Edinburgh ML, 200])
  #entry([枚举，39])
  #entry([环境，33])
  #entry([相等性，24, 27, 29])
  #entry([逃逸函数，16, 76, 156, 161])
  #entry([η 归约，76, 82, 184])
  #entry([`eval`, 26])
  #entry(
    [异常],
    [构造子，42],
    [抛出，28],
  )
  #entry(
    [异常处理器，17, 25, 32, 63–4],
    [优化，75],
  )
  #entry([外部量，26])
  #entry([`FIX`, 12, 14, 35])
  #entry([不动点，11])
  #entry([参数扁平化，#emph[见];“参数”下的“扁平化”])
  #entry(
    [浮点，155, 162],
    [CPS 运算符，33],
    [VAX, 166],
  )
  #entry([`fn`, 232])
  #entry([FORTRAN, 1])
  #entry([自由变量，10, 18, 20, *21*, 148])
  #entry([`FUNC`, 25])
  #entry(
    [函数],
    [定义，59],
    [已知函数，161],
    [嵌套函数，5, 7, 10, 20],
    [开放函数，103],
    [形参，#emph[见];寄存器],
    [用户函数，17],
  )
  #entry([函数，递归，11, 14, 36])
  #entry([函子，41, 53])
  #entry([未来值（future），215])
  #entry(
    [垃圾回收],
    [避免回收，122, 123],
    [低成本回收，124],
    [并发回收，221],
    [保守式回收，148],
    [效率分析，205–6],
    [分代回收，25, 31, 32, 207, 227],
    [hash consing，27],
    [堆大小与存活数据量之比，181],
    [其他语言中的回收，7],
    [接口，144, 148–51, 154–6, 162],
    [测量，180, 193, 196, 197, 203],
    [空间复杂度，133],
    [无标记回收，40, 45, 162],
    [与分配的关系，197],
    [与闭包策略的关系，113, 143–4],
  )
  #entry([`gethdlr`, 32])
  #entry([图着色，159])
  #entry([`HANDLE`, 50, 63])
  #entry([Haskell, 7])
  #entry([堆，24])
  #entry(
    [堆上限检查，150, 156],
    [MC68020, 169],
    [MIPS 与 SPARC，169],
    [VAX, 166],
  )
  #entry([堆大小，181])
  #entry([高阶函数，7])
  #entry(
    [提升，93–7, 141],
    [提至条件表达式之前，224],
    [用于公共子表达式消除，100],
    [效果测量，184, 185],
  )
  #entry([I 结构，218])
  #entry([不可变数据，8, 14, 25, 104, 230])
  #entry([内联展开，4，#emph[见]; β 展开])
  #entry([索引跳转，13])
  #entry([不可区分的对象，27])
  #entry([指令计数，182])
  #entry([指令调度，#emph[见];调度])
  #entry([`INT`, 12, 13, 24])
  #entry(
    [整数],
    [算术，161],
    [任意精度，40],
  )
  #entry([互锁测试并置位，219])
  #entry([中断，212])
  #entry([逆 η 归约，185])
  #entry([逆 η 归约，76, 81, 184])
  #entry([`LABEL`, 12, 20])
  #entry([标签，155])
  #entry([λ 语言，50, 55])
  #entry([λ 演算，1, 4, 9, 18])
  #entry([惰性语言，7, 9])
  #entry([Lazy-ML, 134])
  #entry(
    [长度],
    [数组或字符串的长度，32],
  )
  #entry([词法分析，9])
  #entry([词法作用域，34])
  #entry([轻量级进程，215–20])
  #entry([界限检查，#emph[见];堆上限检查])
  #entry([链接装入器，148])
  #entry([链接，26])
  #entry([Lisp, 4, 5, 7, 8, 38, 40, 152, 172, 202, 207, 208, 210, 228, 232])
  #entry([列表，230])
  #entry([活跃变量，22, 134–45, 156])
  #entry([`loc`, 24])
  #entry([位置，24])
  #entry(
    [循环，101, 160, 225],
    [展开，86, 225],
  )
  #entry([循环不变计算，97, 101–2, 223])
  #entry(
    [机器],
    [抽象机，147],
    [MC68020，#emph[见]; MC68020],
    [MIPS，#emph[见]; MIPS],
    [SPARC，#emph[见]; SPARC],
    [VAX，#emph[见]; VAX],
    [冯·诺依曼机，4, 11, 18, 147, 155],
  )
  #entry([机器码，18])
  #entry([`makeref`, 32])
  #entry([`makerefunboxed`, 32])
  #entry([`maxint`, 23])
  #entry([MC68020, 151, 153, 156, 168–9, 200])
  #entry([合并闭包，#emph[见];“闭包”下的“合并闭包”])
  #entry([Mesa, 215])
  #entry([`minint`, 23])
  #entry([MIPS, 151, 153, 169–74, 180–2, 186, 195, 197, 200])
  #entry([Miranda, 7])
  #entry(
    [ML, *6*],
    [简介，229–38],
  )
  #entry([ML-Threads, 215])
  #entry([Modula, 133])
  #entry([Modula-2+, 215])
  #entry([模块，52–3])
  #entry([管程，215])
  #entry([摩托罗拉 68020，#emph[见]; MC68020])
  #entry([Multilisp, 215])
  #entry([多处理器并行，215, 220])
  #entry([多路分支，13])
  #entry([可变数据，9, 25])
  #entry([相互递归，#emph[见];递归函数])
  #entry([Oberon, 134])
  #entry([`OFFp`, 12, 35, 61])
  #entry([`OFFSET`, 12, 14, 34])
  #entry(
    [优化],
    [跨函数边界，5],
    [跨模块边界，186],
    [CPS 转换之前，37],
    [级联，78],
    [所需的数据结构，80],
  )
  #entry([ORBIT, 158])
  #entry([求值顺序，1, 13])
  #entry([`ordof`, 31])
  #entry([溢出，25, 28])
  #entry([并行程序设计，215–21])
  #entry([语法分析，9])
  #entry([Pascal, 2, 7, 18, 123])
  #entry([模式，233])
  #entry([模式匹配，38])
  #entry([相对 PC 的地址，150, 156, 167, 170])
  #entry([PDG，#emph[见];程序依赖图])
  #entry([流水线互锁，6, 171])
  #entry(
    [指针],
    [与整数的区分，39],
  )
  #entry([Poly/ML, 200, 201])
  #entry([多态类型，7, 37])
  #entry([多态类型，*230*])
  #entry([Poplog ML, 200])
  #entry([位置无关代码，150])
  #entry([`PRIM`, 50])
  #entry([`PRIMOP`, 12])
  #entry([`primop`, 12, 50, 58])
  #entry([程序依赖图，4])
  #entry([Prolog, 17])
  #entry([四元式，4])
  #entry([`RAISE`, 50, 63])
  #entry([范围分析，184, 185])
  #entry([`rangechk`, 29])
  #entry([可达值，136–45, 148])
  #entry([`REAL`, 12, 13, 24])
  #entry([`RECORD`, 12, 14, 24, 34, 56])
  #entry([记录创建，167])
  #entry([记录优化，73])
  #entry([记录类型，37, *229*])
  #entry([递归函数，#emph[见];“函数，递归”])
  #entry([reducemore, 192])
  #entry(
    [寄存器],
    [分配，6, 20],
    [交替使用，173],
    [与访问路径的关系，73],
    [作为垃圾回收的根，145, 148–9],
    [指派，158–60, 177],
    [中断时的处理，212–3],
    [被调用者保存，114–22, 124, 152, 185],
    [闭包指针，106],
    [数据上限，150, 151],
    [数据指针，151],
    [异常指针，32, 63, 151],
    [浮点，147, 154, 157, 162–3],
    [用于 CPS 变量，158, 161],
    [函数形参，71, 72, 106, 152, 158, 161],
    [指令计数，182],
    [整数，147],
    [跳往寄存器指定的地址，156, 161–2],
    [掩码，145, 149, 156, 176],
    [MC68020 上的寄存器，151, 156, 168–9],
    [MIPS 和 SPARC 上的寄存器，169–74],
    [VAX 上的寄存器，165–8],
    [目标机上的数量，22, 73, 109, 111, 112, 153, 189, 203],
    [有限寄存器规则，22],
    [专用寄存器，151–3],
    [溢出，#emph[见];寄存器溢出],
    [存储指针，151],
    [定向，#emph[见];“寄存器”下的“指派”],
    [临时寄存器，173],
    [传送，4],
    [窗口，169],
  )
  #entry([返回地址，2, 59])
  #entry([返回值，16])
  #entry([运行时数据格式，210])
  #entry([运行时系统，25])
  #entry([安全点，149, 156, 212])
  #entry(
    [调度],
    [指令，6, 10, 170, 184, 186],
    [进程，215],
  )
  #entry([Scheme, 7, 11, 133])
  #entry([作用域规则，17])
  #entry([词法作用域，17])
  #entry([`SELECT`, 12, 14, 34, 56])
  #entry([选择操作优化，69, 183])
  #entry([`SELp`, 12, 35, 61])
  #entry(
    [语义],
    [CPS 的语义，23–36],
    [ML 的语义，8],
  )
  #entry([信号量，216])
  #entry([`sethdlr`, 32])
  #entry(
    [副作用，5, 24, 57，#emph[另见];不可变数据],
    [分析，74],
  )
  #entry([信号，异步，212])
  #entry([`slength`, 32])
  #entry([Smalltalk, 7])
  #entry([空间复杂度，133–45])
  #entry([跨度相关指令，167])
  #entry([SPARC, 151, 153, 169–74, 200, 201])
  #entry([寄存器溢出，10, 22, 69, 100, 119, 125–32, 139, 151, 153, 189])
  #entry([SSA，#emph[见];静态单赋值形式])
  #entry(
    [栈，136],
    [在并行语言中，220],
  )
  #entry([栈指针，165])
  #entry([Standard ML，#emph[见]; ML])
  #entry([Standard ML of New Jersey, 9])
  #entry([静态绑定，7])
  #entry([静态单赋值形式，4, 228])
  #entry([存储，24, 25])
  #entry([`store`, 32])
  #entry([存储指针，#emph[见];寄存器])
  #entry([严格语言，4, 7])
  #entry([`STRING`, 12, 13, 25])
  #entry([字符串，32, 55, 63])
  #entry([`string2real`, 23])
  #entry([结构，52])
  #entry([`subscript`, 30])
  #entry([代换，5])
  #entry([`SWITCH`, 12, 13, 35, 62, 73])
  #entry([`SWITCH` 优化，184, 185])
  #entry([语法，9])
  #entry([标记位，161])
  #entry([运行时标记，40])
  #entry([尾调用，14, 66])
  #entry([尾递归，134])
  #entry(
    [尾递归],
    [消除，3],
  )
  #entry([定向，#emph[见];“寄存器”下的“指派”])
  #entry(
    [临时寄存器],
    [交替使用，173],
  )
  #entry([线程，#emph[见];轻量级进程])
  #entry([throw，#emph[见]; callcc])
  #entry([延迟计算（thunk），9])
  #entry([元组，37, 38, 58, *229*])
  #entry([元组运算符，11])
  #entry(
    [类型],
    [检查，9],
    [CPS 记法中的类型，225],
    [推断，7, 237],
  )
  #entry([`UARRAY`, 25])
  #entry([非装箱值，24, 32])
  #entry([`unboxedassign`, 31, 32])
  #entry([`unboxedupdate`, 31])
  #entry([去柯里化，76–8, 81, 184, 185, 188])
  #entry([并类型，#emph[见];数据类型])
  #entry([`value`, 12, 13])
  #entry([`VAR`, 12, 13])
  #entry([`var`, 12])
  #entry([变量绑定，18])
  #entry([变体记录，11, 37])
  #entry([VAX, 115, 154, 165–8, 200])
  #entry([向量化，6])
]
