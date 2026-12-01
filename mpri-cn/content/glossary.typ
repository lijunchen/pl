#heading(numbering: none)[附录　正文保留的英文术语]

本表按主题列出讲义中保留英文的术语。释义取正文中的用法，节号链接到相关讨论。

#{
  set par(first-line-indent: 0pt, justify: false)
  set text(size: 9.5pt)
  let terms(..cells) = table(
    columns: (1.1fr, 2fr, auto),
    align: (left, left, right),
    stroke: none, inset: (x: 3pt, y: 4pt),
    table.header([*英文术语*], [*本文中的含义*], [*正文节号*], table.hline(stroke: 0.5pt)),
    ..cells.pos(),
  )

  heading(level: 2, numbering: none)[类型、多态与求值]
  terms(
    [HOAS（higher-order abstract syntax）], [用宿主语言的绑定来表示对象语言的绑定。例如用 OCaml 函数的形参表示一个 $lambda$-项所绑定的变量。], [#ref(<gloss-hoas>, supplement: none)],
    [call/cc], [call-with-current-continuation 的简写。它把当前续延作为值传给函数，调用该续延就能回到捕获时的控制上下文。], [#ref(<gloss-typing>, supplement: none)],
    [typing], [使 $Gamma tack M : tau$ 成立的一对 $(Gamma, tau)$，同时记录项的类型和它所依赖的环境。], [#ref(<gloss-typing>, supplement: none)],
    [principal typing；principal typings property], [若一个项的某个 typing 的所有实例恰好就是该项的全部 typing，则前者是它的 principal typing。若每个良类型项都有这样的 typing，系统就具有这一性质。], [#ref(<gloss-principal-typing>, supplement: none)],
    [latent effect], [求值函数本身时尚未发生、调用它时才可能发生的效应，例如抛出异常。], [#ref(<gloss-latent-effect>, supplement: none)],
    [inhabitant], [具有给定类型的项。例如恒等函数具有类型 $forall alpha. alpha -> alpha$。], [#ref(<gloss-inhabitant>, supplement: none)],
    [free theorem], [仅由多态类型及其参数性就能推出的行为性质，无须检查函数实现。正文也用 Theorems for free 作标题。], [#ref(<gloss-inhabitant>, supplement: none)、#ref(<gloss-free-theorem>, supplement: none)],
    [retyping context；retyping function], [前者包住一个项，改变其类型并保持类型擦除结果。后者用函数表达这种变换。], [#ref(<gloss-retyping-context>, supplement: none)、#ref(<gloss-retyping-fn>, supplement: none)],
    [type containment], [Mitchell 定义的类型间关系，允许在类型内部变换量词等结构，以获得更一般的实例关系。], [#ref(<gloss-type-containment>, supplement: none)],
    [non-expansive term；expansive expression], [前者属于语法上可保证求值时不分配新引用单元的一类项。超出这一类的表达式在值限制中按 expansive expression 处理。], [#ref(<gloss-non-expansive-term>, supplement: none)],
    [exposed], [在这里指不位于任何 $lambda$-抽象之下的子项。放宽值限制时要检查这类子项中类型变量的出现位置。], [#ref(<gloss-non-expansive-term>, supplement: none)],
    [type-and-capability system], [在类型之外追踪程序持有哪些操作权限，以判断哪些表达式可能分配或修改状态。], [#ref(<gloss-non-expansive-term>, supplement: none)],
  )

  heading(level: 2, numbering: none)[闭包转换、GADT 与高阶类型]
  terms(
    [CPS（continuation-passing style）], [把“取得结果之后还要做什么”写成显式的续延参数。函数把结果传给续延，函数调用都处在尾位置。], [#link(<gloss-cps>)[#text(fill: black)[5（引言）]]],
    [closure-passing；environment-passing], [两种闭包布局。前者把代码指针和环境放在同一块内存中，后者让闭包指向单独存放的环境。], [#ref(<gloss-closure-passing>, supplement: none)],
    [fix-pack], [递归闭包的一种编码，在环境中预留指回闭包本身的字段，供递归调用使用。], [#ref(<gloss-fix-pack>, supplement: none)],
    [object-as-record-of-methods；object-as-record-of-functions], [把对象表示为一组可调用成员组成的记录。讲义用这两种说法联系方法调用、闭包和相互递归函数的表示。], [#ref(<gloss-closure-passing>, supplement: none)、#ref(<gloss-object-encoding>, supplement: none)],
    [iso-existential type], [通过声明引入的存在类型。打包和解包操作显式地联系抽象类型与其表示。], [#ref(<gloss-iso-existential-type>, supplement: none)],
    [coercion；equality coercion], [在 System Fc 中，两个类型相等的证据可以显式地作用于项，使它按另一侧的类型使用。], [#ref(<gloss-coercion>, supplement: none)],
    [outside-in], [GADT 类型推断中的策略，让类型信息从外部流入引入局部相等假设的上下文。], [#ref(<gloss-coercion>, supplement: none)],
    [ambivalent types], [处理 GADT 所引入的局部类型相等时，用来刻画哪些类型出现位置可能有歧义、需要标注的机制。], [#ref(<gloss-coercion>, supplement: none)],
    [kind；kinding], [kind 对类型表达式分类。例如，接收普通类型并返回普通类型的构造子具有箭头形的 kind。kinding 判断给出类型表达式所属的 kind。], [#ref(<gloss-kind>, supplement: none)],
    [small kind；large kind], [直谓 kind 多态中的两个层次。small kind 可以作为量化变量的取值，允许对这些变量作全称量化的是 large kind。], [#ref(<sec-fw-kinds>, supplement: none)],
    [equirecursive kinds], [把递归 kind 与其展开视为相等，因而 kind 本身也能满足递归方程。], [#ref(<gloss-equirecursive-kinds>, supplement: none)],
    [productive；guarded recursive kinds], [前者要求递归 kind 的展开是受控的（有产出的），使类型相等仍有良好定义；后者指采用守卫条件的递归 kind。], [#ref(<gloss-equirecursive-kinds>, supplement: none)],
    [generative functor；applicative functor], [在 ML 模块系统中，前者每次应用都能产生新的抽象类型。后者应用于同一模块参数时，结果中的对应抽象类型相容。], [#ref(<gloss-generative-functor>, supplement: none)],
  )

  heading(level: 2, numbering: none)[逻辑关系]
  terms(
    [bisubstitution], [把每个程序变量映到一对相关值。取各对的左、右分量便得到两个代换，分别用于待比较的两个项。], [#ref(<gloss-bisubstitution>, supplement: none)],
    [Identity extension], [若用观察等价解释每个类型变量，则整个类型的关系解释也给出代换后类型上的观察等价。], [#ref(<gloss-identity-extension>, supplement: none)],
    [step-indexing；step-indexed logical relations], [用自然数标记关系可观察多少步。处理递归类型时，展开一次就消耗一步，从而可以按索引递归定义关系。], [#ref(<gloss-step-indexing>, supplement: none)],
  )

  heading(level: 2, numbering: none)[约束求解与类型重建]
  terms(
    [ground type；ground assignment], [在第 9 章的一阶约束中，ground type 是不含变量的类型。ground assignment 为每个类型变量指定这样的类型。], [#ref(<gloss-ground-type>, supplement: none)],
    [ground typing], [环境中的各个类型以及项的结果类型都是 ground type 的 typing。], [#ref(<gloss-ground-typing>, supplement: none)],
    [ground instance], [类型模式实例化后得到的不含变量的类型。], [#ref(<gloss-ground-instance>, supplement: none)],
    [solved form], [约束重写达到的范式。在讲义的求解系统中，它要么是 false，要么可满足。], [#ref(<gloss-solved-form>, supplement: none)],
    [multi-equation], [类型的多重集，要求其中所有类型相等。合一算法用它取代普通的二元等式。], [#ref(<gloss-solved-form>, supplement: none)],
    [extrusion；fusion], [前者在满足变量新鲜条件时扩大存在量词的作用域。后者合并含有同一变量的 multi-equation。], [#ref(<gloss-solved-form>, supplement: none)],
    [decomposition；naming], [前者把同一构造子的两个应用分解为对应参数间的等式。后者给非变量类型参数引入新变量及相应等式。], [#ref(<gloss-solved-form>, supplement: none)],
    [clash；occurs check], [前者检测不同构造子被迫相等的冲突。后者检测迫使类型包含自身的循环，在有限类型模型中这种约束无解。], [#ref(<gloss-solved-form>, supplement: none)],
    [partial occurs check], [只在部分类型结构内追踪循环。讲义的 OCaml 例子在遇到对象或变体类型时停止检查。], [#ref(<gloss-partial-occurs-check>, supplement: none)],
    [error propag.；administrative rules], [error propag. 将失败传播到整个约束。三条整理规则 elim dupl.、elim triv.、elim true 分别消去重复项、平凡约束和合取中的 true。], [#ref(<gloss-solved-form>, supplement: none)],
    [most general unifier（MGU）], [使等式成立的最一般代换。其他任何合一子都可由它再复合一个代换得到。], [#ref(<gloss-most-general-unifier>, supplement: none)],
    [principal；principality], [在这里，若其他每个类型重建都是某个重建的特例，就称该重建是 principal。principality 指存在这种最一般结果的性质。], [#ref(<gloss-ground-instance>, supplement: none)、#ref(<gloss-principal>, supplement: none)],
    [persistent constraint], [求解时保留的约束结点，用来记录源程序的绑定或实例化位置，供之后重建显式类型项。], [#ref(<gloss-principal>, supplement: none)],
    [resolved；resolved form], [resolved 标记已经处理、为类型重建而保留的结点。从 resolved form 去掉这类结点，就得到等价的 solved form。], [#ref(<gloss-principal>, supplement: none)],
    [semi-unification], [求一个共同代换，使每个指定的类型实例关系都成立。讲义用它说明带多态递归的类型推断为何不可判定。], [#ref(<gloss-semi-unification>, supplement: none)],
    [MLF], [为部分类型推断设计的 System F 扩展。程序员只需标注被多态使用的函数参数，系统推断其余类型信息。], [#ref(<gloss-mlf>, supplement: none)],
    [contractive], [这里对递归类型体的限制要求其最外层是类型构造子应用，例如展开一步就能看到和类型。], [#ref(<gloss-partial-occurs-check>, supplement: none)],
  )

  heading(level: 2, numbering: none)[重载、字典与模块]
  terms(
    [typecase], [按运行时类型选择执行分支。例如，重载运算可以根据传入的类型选择实现。], [#ref(<gloss-typecase>, supplement: none)],
    [elaboration], [依据类型信息把源表达式变成内部语言中的显式表达式。例如，将重载方法调用展开为带字典参数的函数应用。], [#ref(<gloss-elaboration>, supplement: none)],
    [name mangling], [将类型等信息编码进标识符或符号名（如 print_int、print_string 或编译器生成的链接名），以区分不同类型上的同名操作。], [#ref(<gloss-polytypic-function>, supplement: none)],
    [polytypic function], [按类型结构定义的函数。由基本类型以及和、积等构造上的规则，就能得到它在复合类型上的行为。], [#ref(<gloss-polytypic-function>, supplement: none)],
    [concretization], [改变类型类字典表示的一种保类型编译。例如传递构造字典的推导树，再解释它以选择方法实现。], [#ref(<gloss-concretization>, supplement: none)],
    [guarded abstract data types], [讲义在讨论 concretization 时对 GADT 所用的原文名称，指可用守卫条件约束构造子结果类型的广义代数数据类型（原文将 algebraic 写作 abstract）。], [#ref(<gloss-concretization>, supplement: none)],
    [modular implicits；modular explicits], [前者根据所需签名推断隐式模块参数；后者提供可显式传递模块参数的依赖函数，作为展开后的目标语言构造。], [#ref(<gloss-modular-implicits>, supplement: none)],
    [let-directional typing；omnidirectional type inference], [前者以 let 绑定确定类型信息传播的方向。后者允许多个方向的信息共同参与推断，用于协调核心语言与模块之间的依赖。], [#ref(<gloss-modular-implicits>, supplement: none)],
    [applicative module；transparent ascription], [在 applicative 模块语义中能追踪由同一模块路径决定的类型身份。transparent ascription 使签名约束后仍可追踪模块身份，有助于辨认别名。], [#ref(<gloss-applicative-module>, supplement: none)],
    [canonical structures；implicits], [Coq 的 canonical structures 利用已登记的结构求解推断中的未知量；Scala 的 implicits 则按所需类型查找可用的隐式值。], [#link(<gloss-ch10-conclusion>)[#text(fill: black)[10（结论）]]],
  )
}
