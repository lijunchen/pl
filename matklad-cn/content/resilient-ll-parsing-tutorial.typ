#import "../common.typ": *

= 有韧性的 LL 语法分析教程 <matklad-resilient-ll-parsing-tutorial>

#note[原文：#link("https://matklad.github.io/2023/05/21/resilient-ll-parsing-tutorial.html")[Resilient LL Parsing Tutorial]，2023 年 5 月 21 日发布。]

在这篇教程中，我会讲解一种特定的语法分析方法，它能从容地处理语法错误，因而适合于语言服务器，后者在本性上就必须处理不完整的、无效的代码。要讲清问题和解决办法，用一个稍大于平凡的完整例子就行，而且我还想分享几个与韧性没有直接关系的技巧，所以本教程会构建一个完整的、自成一体的语法分析器，而不是抽象地#emph[只]讲韧性。

本教程是描述性的，而不是规范性的：它告诉你#emph[能]做什么，而不是#emph[应当]做什么。

- 如果你想构建生产级的语言服务器，请把它当作想法的宝库，而不是蓝图。
- 如果你想尽快做出能用的东西，我认为今天最好的回答是“直接用 #link("https://tree-sitter.github.io")[Tree-sitter]”，所以最好去读它的文档，而不是本教程。
- 如果你在从零构建 IDE 级的语法分析器，那么这里介绍的技术可能可以直接应用。

== 为什么需要韧性？

来看一个说明动机的例子：

```rust
fn fib_rec(f1: u32,

fn fib(n: u32) -> u32 {
  fib_rec(1, 1, n)
}
```

在这里，用户正在定义辅助函数 `fib_rec`。对语言服务器来说，重要的是这种不完整不要造成妨碍。具体说来：

- 后面的函数 `fib` 应当没有任何错误地得到分析，使语法高亮和语义高亮不受干扰，而且别处对 `fib` 的所有调用都能正确地通过类型检查。

- 函数 `fib_rec` 本身应当识别为部分完整的函数，使语言服务器的各种 assist 能帮助正确地完成它。

- 特别是，聪明的语言服务器其实可以从已有的调用推断出 `fib_rec` 的预期类型，并建议补全整个原型。rust-analyzer 今天还没有这样做，但总有一天应当做到。

推广这个例子，我们想要的语法分析器，应当在可行的范围内识别出尽可能多的语法结构。它应当能够把错误局部化：一个函数中的错误，一般不应当妨碍对不相关函数的分析。由于代码是从左到右读写的，语法分析器还应当识别各种语法构造的有效的部分前缀。

学术文献提出了看待这个问题的另一种视角：错误恢复。语法分析器不只是识别不完整的构造，还可以尝试猜测最小的编辑，来补全这个构造，去掉语法错误。从这个角度看，上面的例子更像是 #display[`fn fib_rec(f1: u32, /* ) {} */`，]其中注释里的东西由语法分析器自动插入。

对语言服务器来说，韧性是更有成效的框架：不完整的代码就是基本事实，只有用户才知道怎样正确地补全它。语言服务器只能提供猜测和建议，而如果利用语法分析之后的语义信息，它们会更精确。

在产生易于理解的语法错误方面，错误恢复的效果可能更好；但在语言服务器中，#emph[语法]错误的错误信息是否清晰，重要性相对较低，因为随着输入同步地在编辑器中直接标出这类错误，通常能提供更紧密、更有用的隐性反馈。

== 实现错误韧性的方法

处理语法分析器错误的经典办法，是在语言的文法中显式地编码错误产生式和同步词法单元。这种办法与韧性这个框架不太相合：你不会想预料每个可能的错误，因为可能性实在太多。你想做的是，尽可能多地恢复出有效的语法树，并大体上忽略任意的无效部分。

Tree-sitter 做的事更有意思。它是 #strong[G]LR 语法分析器，即非确定性地尝试许多种可能的 LR（自底向上的）分析，并寻找其中最好的。这使得 Tree-sitter 能识别树中许多完整而有效的小片段，但可能难以把它们组装成不完整的大片段。在我们的例子 #display[`fn fib_rec(f1: u32,`] 中，Tree-sitter 正确地把 `f1: u32` 识别为形式参数，却没有把 `fib_rec` 识别为函数。

自顶向下的（LL）语法分析范式，使识别有效的小片段更难，但自然地允许不完整的大节点。因为代码是自顶向下、从左到右写的，对典型的不完整代码模式，LL 似乎有优势。而且，要使 LL 语法分析有韧性，其实不需要做什么特别的事。大概就是……不要在遇到第一个错误时就崩溃，其他一切大体上就自然成立了。

不过细节很琐碎，所以在本文的其余部分，我们会写出一个手写的、递归下降 + Pratt 的、有韧性的语法分析器的完整实现。

== 介绍 L

由于我缺乏想象力，我们要分析的玩具语言就叫 `L`。它是 Rust 的一个子集，其特性刚好足以让人犯一些语法错误。下面是斐波那契：

```rust
fn fib(n: u32) -> u32 {
    let f1 = fib(n - 1);
    let f2 = fib(n - 2);
    return f1 + f2;
}
```

注意，没有基本情形，因为 L 没有 `if` 的语法。下面用 #link("https://rust-analyzer.github.io/blog/2020/10/24/introducing-ungrammar.html")[ungrammar] 给出它确实具有的语法：

```ungrammar
File = Fn*

Fn = 'fn' 'name' ParamList ('->' TypeExpr)? Block

ParamList = '(' Param* ')'
Param = 'name' ':' TypeExpr ','?

TypeExpr = 'name'

Block = '{' Stmt* '}'

Stmt =
  StmtExpr
| StmtLet
| StmtReturn

StmtExpr = Expr ';'
StmtLet = 'let' 'name' '=' Expr ';'
StmtReturn = 'return' Expr ';'

Expr =
  ExprLiteral
| ExprName
| ExprParen
| ExprBinary
| ExprCall

ExprLiteral = 'int' | 'true' | 'false'
ExprName = 'name'
ExprParen = '(' Expr ')'
ExprBinary = Expr ('+' | '-' | '*' | '/') Expr
ExprCall = Expr ArgList

ArgList = '(' Arg* ')'
Arg = Expr ','?
```

这里的元语法类似于 BNF，但有两处重要的不同：

- 记号有更明确的规定，也更为人熟悉（递归的正则表达式），
- 它描述的是语法#emph[树]，而不是字符串（词法单元的#emph[序列]）。

单引号表示终结符：`'fn'` 和 `'return'` 是关键字，`'name'` 代表任何标识符词法单元，如 `foo`，而 `'('` 是标点。不加引号的名字是非终结符。例如，`x: i32,` 就是 `Param` 的一个例子。不加引号的标点是 ungrammar 自身的元符号，语义与正则表达式相同。重复零次或多次是 `*`，零次或一次是 `?`，`|` 是选择，`()` 用来分组。

这份文法没有精确地规定语法。例如，`Param` 的规则 #display[`Param = 'name' ':' Type ','?`] 说，`Param` 语法节点有一个可选的逗号，但上面的 `ungrammar` 没有说明是否允许尾随的逗号。

总的说来，`L` 的内容很少：程序是一系列函数声明，每个函数有函数体，它是语句的序列，而表达式的种类非常简朴，连 `if` 都没有。尽管如此，要分析这一切，我们仍需要花些时间。但你现在就可以在#link("https://matklad.github.io/2023/05/21/resilient-ll-parsing-tutorial.html#playground")[原文网页]的文本框中试用最终的结果。语法树会随着输入自动更新。请务必故意犯些错误，看看怎样恢复出部分的树。

== 设计树

L 的传统 AST 大致是这样的：

```rust
struct File {
  functions: Vec<Function>
}

struct Function {
  name: String,
  params: Vec<Param>,
  return_type: Option<TypeExpr>,
  block: Block,
}
```

要扩展这个结构，使它有韧性，并不简单。有两个问题：琐碎内容（trivia）和错误。

对于有韧性的语法分析，我们希望 AST 包含源文本的每个细节。我们其实不想使用#emph[抽象]语法树，而需要#emph[具体]语法树。在传统的 AST 中，树的结构是严格定义的：任何语法节点都有固定数目的子节点。但树中的任何地方都可以有任意数目的注释和空白，要在结构中为它们腾出空间，需要对数据作一些琐碎的操作。类似地，错误（例如意外的词法单元）可以出现在树中的任何地方。

在 AST 范式中处理它们的一个技巧，是把琐碎内容和错误词法单元附加到其他词法单元上。也就是说，对于 #display[`fn /* name of the function -> */ f() {}`] 这样的东西，词法单元 `fn` 和 `f` 会是 AST 的显式组成部分，而注释和周围的空白会属于挂在词法单元 `fn` 上的琐碎内容词法单元的集合。

这里的一个复杂之处是，可以出现在任何地方的，并不总是只有词法单元，有时也可以是完整的树。例如，注释可能支持 markdown 语法，而你可能真的想正确地分析它（例如，为了解析指向声明的链接）。语法错误也可能跨越整棵子树。例如，在分析 Rust 中的 `pub(crate) nope` 时，聪明的做法是把 `pub(crate)` 分析为可见性修饰符，并把它嵌套在更大的 `Error` 节点中。

SwiftSyntax 一丝不苟地在 AST 节点的任意两个字段之间加上错误占位符，从而产生了 #display[`unexpectedBetweenModifiersAndDeinitKeyword`] 之类的东西（#link("https://github.com/apple/swift-syntax/blob/66450960b1ed88b842d63f7a38254aaba08bbd4d/Sources/SwiftSyntax/generated/syntaxNodes/SyntaxDeclNodes.swift#L1368")[源代码]、#link("https://swiftpackageindex.com/apple/swift-syntax/508.0.1/documentation/swiftsyntax/classdeclsyntax#instance-properties")[文档]）。

IntelliJ 和 rust-analyzer 使用的另一种做法，是把语法树当作多少带有动态类型的数据结构：

```rust
enum TokenKind {
  ErrorToken, LParen, RParen, Eq,
  ...
}

struct Token {
  kind: TokenKind,
  text: String,
}

enum TreeKind {
  ErrorTree, File, Fn, Param,
  ...
}

struct Tree {
  kind: TreeKind,
  children: Vec<Child>,
}

enum Child {
  Token(Token),
  Tree(Tree),
}
```

这个结构对语法树的形状完全没有强加任何约束，所以自然能在任何地方容纳错误。可以在这个动态的基础之上，再加一层类型良好的 API。这种表示的一项额外好处是，不同的语言可以使用相同的树#emph[类型]；对通用工具来说，这是必要条件。

对语法树表示的细节的讨论超出了本文的范围，因为这个主题很庞大，而且没有明显胜出的方案。要了解它，请看看 Roslyn、SwiftSyntax、rowan 和 IntelliJ。

为简化起见，我们会忽略注释和空白，虽然在真正的实现中绝对需要它们。一种办法是，像这里这样，先不管注释来作语法分析，然后在单独的一遍中把注释附加到节点上。附加注释需要一些启发式方法，例如，非文档注释一般应当成为其后的语法节点的一部分。

另一个设计选择是错误信息的处理。一种办法是把错误信息当作语法树本身的属性，或者由树的结构推断出来，或者直接就地存储。另一种办法是，把错误看作语法分析过程的副作用（这样，在重构等过程中手工构造的树就不会带有任何错误信息，即使它们是无效的）。

下面是我们的语言 L 的词法单元种类和树种类的全集：

```rust
enum TokenKind {
  ErrorToken, Eof,

  LParen, RParen, LCurly, RCurly,
  Eq, Semi, Comma, Colon, Arrow,
  Plus, Minus, Star, Slash,

  FnKeyword, LetKeyword, ReturnKeyword,
  TrueKeyword, FalseKeyword,

  Name, Int,
}

enum TreeKind {
  ErrorTree,
  File, Fn, TypeExpr,
  ParamList, Param,
  Block,
  StmtLet, StmtReturn, StmtExpr,
  ExprLiteral, ExprName, ExprParen,
  ExprBinary, ExprCall,
  ArgList, Arg,
}
```

需要注意的是：

- 显式的 `Error` 种类；
- 没有空白和注释，这是不现实的简化；
- 虚拟的词法单元 `Eof` 简化了语法分析，不再需要处理 `Option<Token>`；
- 标点按它们是什么来命名，而不是按它们通常的含义：用 `Star`，而不用 `Mult`；
- 为各种括号命名的一套好名字是 #display[`{L,R}{Paren,Curly,Brack,Angle}`。]

== 词法分析器

这里不讲词法分析器，就假设我们有 #display[`fn lex(text: &str) -> Vec<Token>`] 函数。有两点值得一提：

- 词法分析器本身也应当有韧性，但这很容易：对任何不是有效词法单元的东西，都产生 `Error` 词法单元。
- 手写词法分析器有点繁琐，但相对于其他一切来说非常简单。如果你在挑选词法分析器生成器时陷入分析瘫痪，不妨快刀斩乱麻，手写一个。

== 语法分析器

有了同构的语法树，语法分析的任务就有了优雅的形式化：我们要在词法单元的流中插入额外的括号。

```
+-Fun
|      +-Param
|      |
[fn f( [x: Int] ) {}]
     |            |
     |            +-Block
     +-ParamList

```

注意，带有额外括号的词法单元序列仍然是扁平的序列。语法分析会分为两个阶段：

- 在第一阶段，语法分析器产生扁平的事件列表，
- 在第二阶段，把列表转换为树。

下面是语法分析器的基本设置：

```rust
enum Event {
  Open { kind: TreeKind }, <2>
  Close,
  Advance,
}

struct MarkOpened {
  index: usize,
}

struct Parser {
  tokens: Vec<Token>,
  pos: usize,
  fuel: Cell<u32>, <4>
  events: Vec<Event>,
}

impl Parser {
  fn open(&mut self) -> MarkOpened { <1>
    let mark = MarkOpened { index: self.events.len() };
    self.events.push(Event::Open { kind: TreeKind::ErrorTree });
    mark
  }

  fn close(  <1>
    &mut self,
    m: MarkOpened,
    kind: TreeKind, <2>
  ) {
    self.events[m.index] = Event::Open { kind };
    self.events.push(Event::Close);
  }

  fn advance(&mut self) { <1>
    assert!(!self.eof());
    self.fuel.set(256); <4>
    self.events.push(Event::Advance);
    self.pos += 1;
  }

  fn eof(&self) -> bool {
    self.pos == self.tokens.len()
  }

  fn nth(&self, lookahead: usize) -> TokenKind { <3>
    if self.fuel.get() == 0 { <4>
      panic!("parser is stuck")
    }
    self.fuel.set(self.fuel.get() - 1);
    self.tokens.get(self.pos + lookahead)
      .map_or(TokenKind::Eof, |it| it.kind)
  }

  fn at(&self, kind: TokenKind) -> bool { <3>
    self.nth(0) == kind
  }

  fn eat(&mut self, kind: TokenKind) -> bool { <3>
    if self.at(kind) {
      self.advance();
      true
    } else {
      false
    }
  }

  fn expect(&mut self, kind: TokenKind) {
    if self.eat(kind) {
      return;
    }
    // TODO：报告错误。
    eprintln!("expected {kind:?}");
  }

  fn advance_with_error(&mut self, error: &str) {
    let m = self.open();
    // TODO：报告错误。
    eprintln!("{error}");
    self.advance();
    self.close(m, ErrorTree);
  }
}
```

#callouts[
+ `open`、`advance` 和 `close` 构成了构造事件流的基础。
+ 注意，`kind` 存储在 `Open` 事件中，却由 `close` 方法提供。这是为了灵活性：有时，只有在分析之后，才能决定语法节点的类型。其工作方式是，`open` 方法返回一个 `Mark`，随后把它传给 `close`，来修改相应的 `Open` 事件。
+ 有一组短小而方便的方法，用来在词法单元的序列中导航：

  - `nth` 是前瞻方法。注意它不返回 `Option`，而对“越界”的下标使用特殊值 `Eof`。这简化了调用处，“没有更多词法单元”和“词法单元的种类不对”总是以同样的方式处理。
  - `at` 是一种方便的特化，用来检查下一个词法单元是否为特定的种类。
  - `eat` 是 `at` 加上消耗下一个词法单元。
  - `expect` 是 `eat` 加上报告错误。

  这些方法不是非常正交的基，但对语法分析来说是方便的基。最后，`advance_with_error` 会越过任何词法单元，但同时把它包装在错误节点中。
+ 手写语法分析器时，很容易不小心写出永远循环或永远递归的代码。为了简化调试，加入显式的“燃料”概念会有帮助：每当语法分析器有进展时就补充燃料，每当没有进展时就消耗燃料。
]

把扁平的事件列表变换为树的函数有点费事。它要同时应付三样东西：事件的迭代器、词法单元的迭代器，以及由部分构造好的节点组成的栈（我们预期栈在最后只包含一个节点）。

```rust
impl Parser {
  fn build_tree(self) -> Tree {
    let mut tokens = self.tokens.into_iter();
    let mut events = self.events;
    let mut stack = Vec::new();

    // 特殊情形：弹出最后一个 `Close` 事件，
    // 以确保在循环内部栈非空。
    assert!(matches!(events.pop(), Some(Event::Close)));

    for event in events {
      match event {
        // 开始新的节点；只要把一棵空树压入栈。
        Event::Open { kind } => {
          stack.push(Tree { kind, children: Vec::new() })
        }

        // 一棵树完成了。
        // 把它从栈中弹出，附加到新的当前树。
        Event::Close => {
          let tree = stack.pop().unwrap();
          stack
            .last_mut()
            // 如果在这个循环之前没有弹出最后一个 `Close`，
            // 这个 unwrap 就会因为它而触发。
            .unwrap()
            .children
            .push(Child::Tree(tree));
        }

        // 消耗一个词法单元，把它附加到当前树
        Event::Advance => {
          let token = tokens.next().unwrap();
          stack
            .last_mut()
            .unwrap()
            .children
            .push(Child::Token(token));
        }
      }
    }

    // 我们的语法分析器会保证所有的树都已关闭，
    // 并覆盖全部的词法单元。
    assert!(stack.len() == 1);
    assert!(tokens.next().is_none());

    stack.pop().unwrap()
  }
}
```

== 文法

终于来到有韧性的语法分析器这个真正的主题了。现在，我们要把 L 的完整文法写成一系列函数。通常，像 `fn advance` 这样的原子的语法分析操作，和像 `fn parse_fn` 这样的文法产生式，都实现为 `Parser` 结构体的方法。我更喜欢把两者分开，对后一类使用独立的函数，因为这样代码更易读一些。

让我们从分析顶层开始。

```rust
use TokenKind::*;
use TreeKind::*;

// File = Fn*
fn file(p: &mut Parser) {
  let m = p.open(); <1>

  while !p.eof() { <2>
    if p.at(FnKeyword) {
      func(p)
    } else {
      p.advance_with_error("expected a function"); <3>
    }
  }

  p.close(m, File);  <1>
}
```

#callouts[
+ 把整个东西包装在 `File` 节点中。
+ 使用 `while` 循环，把文件分析为一系列函数。重要的是，要分析整个文件；只有到达 eof 时才跳出循环。
+ 为了不困在这个循环中，至关重要的是，每次迭代至少消耗一个词法单元。如果词法单元是 `fn`，我们至少会分析函数的一部分。否则，就消耗这个词法单元，并把它包装在错误节点中。
]

现在来分析函数：

```rust
// Fn = 'fn' 'name' ParamList ('->' TypeExpr)? Block
fn func(p: &mut Parser) {
  assert!(p.at(FnKeyword)); <1>
  let m = p.open(); <2>

  p.expect(FnKeyword);
  p.expect(Name);
  if p.at(LParen) { <3>
    param_list(p);
  }
  if p.eat(Arrow) {
    type_expr(p);
  }
  if p.at(LCurly) { <3>
    block(p);
  }

  p.close(m, Fn); <2>
}
```

#callouts[
+ 分析函数时，我们断言当前的词法单元是 `fn`。这与调用处的检查 #display[`if p.at(FnKeyword)`] 有些重复，但这种重复其实有助于可读性。
+ 同样，用一对 `open`/`close` 包围函数体。
+ 虽然参数列表和函数体是必需的，我们仍在它们之前加上 `at` 检查。我们仍然可以通过分析语法树的结构来报告语法错误（或者，如果愿意，也可以在 `else` 分支中作为语法分析的副作用来报告）。干脆去掉 `if`，无条件地尝试分析 `param_list`，也不算错，但 `if` 有助于减少连锁的错误。
]

现在是参数列表：

```rust
// ParamList = '(' Param* ')'
fn param_list(p: &mut Parser) {
  assert!(p.at(LParen));
  let m = p.open();

  p.expect(LParen); <1>
  while !p.at(RParen) && !p.eof() { <2>
    if p.at(Name) { <3>
      param(p);
    } else {
      break; <3>
    }
  }
  p.expect(RParen); <1>

  p.close(m, ParamList);
}
```

#callouts[
+ 在内部，我们有分析括号列表的标准代码形状。可以把它提取为高阶函数，但手工把代码写出来也不成问题。这段代码以消耗相应的括号开始和结束。
+ 在正常情形下，我们循环到右括号为止。但也可能根本没有右括号，所以还加上了 `eof` 条件。一般说来，我们所写的每个循环都会附带 `&& !p.eof()`。
+ 与任何循环一样，需要确保每次迭代至少消耗一个词法单元，以免困住。如果当前的词法单元是标识符，就没有问题，因为我们至少会分析参数的某个部分。
]

到这里，分析参数几乎没有什么新东西：

```rust
// Param = 'name' ':' TypeExpr ','?
fn param(p: &mut Parser) {
  assert!(p.at(Name));
  let m = p.open();

  p.expect(Name);
  p.expect(Colon);
  type_expr(p);
  if !p.at(RParen) { <1>
    p.expect(Comma);
  }

  p.close(m, Param);
}
```

#callouts[
+ 这是唯一有意思的地方。要分析由逗号分隔的、可带尾随逗号的参数列表，只要检查参数之后的词法单元是不是 `)` 就够了。这正确地处理了所有三种情形：
  - 如果下一个词法单元是 `)`，我们就位于列表的末尾，不需要逗号；
  - 如果下一个词法单元是 `,`，我们就正确地越过它；
  - 最后，如果下一个词法单元是其他任何东西，那么它不是 `)`，所以我们不在列表的最后一个元素处，会正确地给出错误。
]

分析类型很简单：

```rust
// TypeExpr = 'name'
fn type_expr(p: &mut Parser) {
  let m = p.open();
  p.expect(Name);
  p.close(m, TypeExpr);
}
```

这里值得注意的是命名。这个产生式特意命名为 `TypeExpr`，而不是 `Type`，以避免以后的混乱。考虑 #display[`fib(92)`。]它是#emph[表达式]，求值得到#emph[值]。类型也是如此。例如，#display[`Foo<Int>`] 还不是类型，而是可以（在编译时）“求值”为类型的表达式（如果 `Foo` 是类型别名，结果可能是像 `Pair<Int, Int>` 这样的东西）。

分析块稍微费事一些：

```rust
// Block = '{' Stmt* '}'
//
// Stmt =
//   StmtLet
// | StmtReturn
// | StmtExpr
fn block(p: &mut Parser) {
  assert!(p.at(LCurly));
  let m = p.open();

  p.expect(LCurly);
  while !p.at(RCurly) && !p.eof() {
    match p.nth(0) {
      LetKeyword => stmt_let(p),
      ReturnKeyword => stmt_return(p),
      _ => stmt_expr(p),
    }
  }
  p.expect(RCurly);

  p.close(m, Block);
}
```

块可以包含许多不同种类的语句，所以在循环体中，我们根据第一个词法单元来分支。照例，需要维持“循环体至少消耗一个词法单元”这条不变式。对 `let` 和 `return` 语句，这很容易，它们会消耗固定的第一个词法单元。对表达式语句（像 `1 + 1;` 这样的东西），就更有意思了，因为表达式可以由许多不同的词法单元开头。目前，我们先把难题往后推，要求 `stmt_expr` 来处理它（也就是保证至少消耗一个词法单元）。

语句本身是直截了当的：

```rust
// StmtLet = 'let' 'name' '=' Expr ';'
fn stmt_let(p: &mut Parser) {
  assert!(p.at(LetKeyword));
  let m = p.open();

  p.expect(LetKeyword);
  p.expect(Name);
  p.expect(Eq);
  expr(p);
  p.expect(Semi);

  p.close(m, StmtLet);
}

// StmtReturn = 'return' Expr ';'
fn stmt_return(p: &mut Parser) {
  assert!(p.at(ReturnKeyword));
  let m = p.open();

  p.expect(ReturnKeyword);
  expr(p);
  p.expect(Semi);

  p.close(m, StmtReturn);
}

// StmtExpr = Expr ';'
fn stmt_expr(p: &mut Parser) {
  let m = p.open();

  expr(p);
  p.expect(Semi);

  p.close(m, StmtExpr);
}
```

同样，对 `stmt_expr`，我们把“必须消耗一个词法单元”的不变式推给了 `expr`。

表达式很棘手，它们总是这样。首先，只处理界限清楚的情形，如字面量和括号：

```rust
fn expr(p: &mut Parser) {
  expr_delimited(p)
}

fn expr_delimited(p: &mut Parser) {
  let m = p.open();
  match p.nth(0) {
    // ExprLiteral = 'int' | 'true' | 'false'
    Int | TrueKeyword | FalseKeyword => {
      p.advance();
      p.close(m, ExprLiteral)
    }

    // ExprName = 'name'
    Name => {
      p.advance();
      p.close(m, ExprName)
    }

    // ExprParen   = '(' Expr ')'
    LParen => {
      p.expect(LParen);
      expr(p);
      p.expect(RParen);
      p.close(m, ExprParen)
    }

    _ => {
      if !p.eof() {
        p.advance();
      }
      p.close(m, ErrorTree)
    }
  }
}
```

在兜底的分支中，我们注意消耗掉词法单元，以确保 `block` 中的语句循环总能取得进展。

下一个要处理的表达式是 `ExprCall`。这需要一些准备。考虑这个例子：#display[`f(1)(2)`。]

在这里，我们想要下面的括号结构：

```
+-ExprCall
|
|   +-ExprName
|   |       +-ArgList
|   |       |
[ [ [f](1) ](2) ]
  |    |
  |    +-ArgList
  |
  +-ExprCall
```

问题是，当语法分析器位于 `f` 时，它还不知道应当产生多少个 `Open` 事件。

解决这个问题的办法是，加入一个 API，可以回过头去，把新的 `Open` 事件注入到现有事件的中间。

```rust
struct MarkOpened {
  index: usize,
}

struct MarkClosed {
  index: usize,
}

impl Parser {
  fn open(&mut self) -> MarkOpened {
    let mark = MarkOpened { index: self.events.len() };
    self.events.push(Event::Open { kind: TreeKind::ErrorTree });
    mark
  }

  fn close(
    &mut self,
    m: MarkOpened,
    kind: TreeKind,
  ) -> MarkClosed { <1>
    self.events[m.index] = Event::Open { kind };
    self.events.push(Event::Close);
    MarkClosed { index: m.index }
  }

  fn open_before(&mut self, m: MarkClosed) -> MarkOpened { <2>
    let mark = MarkOpened { index: m.index };
    self.events.insert(
      m.index,
      Event::Open { kind: TreeKind::ErrorTree },
    );
    mark
  }
}
```

#callouts[
+ 在这里，我们调整 `close`，使它也返回 `MarkClosed`，这样就可以回过头去，在它之前加入新的事件。
+ 新的 API。它类似于 `open`，但还接受一个 `MarkClosed`，其中带有某个 `Open` 事件的下标，我们要在这个事件之前注入新的 `Open`。在目前的实现中，为简单起见，我们直接在向量的中间注入，这在最坏情形下是 O(N) 的操作。真正的解决办法是使用基于下标的链表。也就是说，`open_before` 可以把新的 open 事件压入列表的末尾，并给旧的事件加上指向新插入事件的指针。要存储指针，需要一个额外的字段：

  ```rust
  struct Event {
    Open {
      kind: TreeKind,
      // 指向列表中更后面的那个 Open 事件，
      // 它在逻辑上先于这一个发生。
      open_before: Option<usize>,
    },
  }
  ```

  `build_tree` 中的循环需要沿着 `open_before` 链接走。
]

有了这个新的 API，就可以分析函数调用：

```rust
fn expr_delimited(p: &mut Parser) -> MarkClosed { <1>
  ...
}

fn expr(p: &mut Parser) {
  let mut lhs = expr_delimited(p); <1>

  // ExprCall = Expr ArgList
  while p.at(LParen) { <2>
    let m = p.open_before(lhs);
    arg_list(p);
    lhs = p.close(m, ExprCall);
  }
}

// ArgList = '(' Arg* ')'
fn arg_list(p: &mut Parser) {
  assert!(p.at(LParen));
  let m = p.open();

  p.expect(LParen);
  while !p.at(RParen) && !p.eof() { <3>
    arg(p);
  }
  p.expect(RParen);

  p.close(m, ArgList);
}

// Arg = Expr ','?
fn arg(p: &mut Parser) {
  let m = p.open();

  expr(p);
  if !p.at(RParen) { <4>
    p.expect(Comma);
  }

  p.close(m, Arg);
}
```

#callouts[
+ `expr_delimited` 现在返回 `MarkClosed`，而不是 `()`。这不需要改动代码，因为各处对 `close` 的调用已经位于尾部位置。
+ 要分析函数调用，我们检查是否位于 `(`，如果是，就使用 `open_before` API。
+ 到现在，分析参数列表应当已是例行公事。同样，由于表达式可以由许多不同的词法单元开头，我们没有在循环体中加上 `if p.at` 检查，而是要求 `arg` 至少消耗一个词法单元。
+ 在 `arg` 内部，我们使用已经熟悉的构造来分析可选的尾随逗号。
]

现在只剩下二元表达式了。我们会用 Pratt 语法分析器来处理它们。这段代码确实很棘手，所以我有一篇专门的文章，解释它究竟是怎样工作的：

#display[#link("https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing.html")[#emph[简单而强大的 Pratt 语法分析]]。]

在这里，我只把一页代码倒出来，不多作解释：

```rust
fn expr(p: &mut Parser) {
  expr_rec(p, Eof); <2>
}

fn expr_rec(p: &mut Parser, left: TokenKind) { <1>
  let mut lhs = expr_delimited(p);

  while p.at(LParen) {
    let m = p.open_before(lhs);
    arg_list(p);
    lhs = p.close(m, ExprCall);
  }

  loop {
    let right = p.nth(0);
    if right_binds_tighter(left, right) { <1>
      let m = p.open_before(lhs);
      p.advance();
      expr_rec(p, right);
      lhs = p.close(m, ExprBinary);
    } else {
      break;
    }
  }
}

fn right_binds_tighter( <1>
  left: TokenKind,
  right: TokenKind,
) -> bool {
  fn tightness(kind: TokenKind) -> Option<usize> {
    [
      // 优先级表：
      [Plus, Minus].as_slice(),
      &[Star, Slash],
    ]
    .iter()
    .position(|level| level.contains(&kind))
  }

  let Some(right_tightness) = tightness(right) else { <3>
    return false
  };
  let Some(left_tightness) = tightness(left) else {
    assert!(left == Eof);
    return true;
  };

  right_tightness > left_tightness
}
```

#callouts[
+ 在这个版本的 pratt 中，我传递的不是数值式的优先级，而是实际的词法单元（这是从 #link("https://www.scattered-thoughts.net/writing/better-operator-precedence/")[jamii 的文章]学来的）。所以，要决定在 Pratt 循环中是跳出还是递归，我们就问两个词法单元中哪一个结合得更紧，并据此行动。
+ 开始分析表达式时，左边还没有运算符，所以我直接传入 `Eof` 作为虚设的词法单元。
+ 这段代码自然地处理了下一个词法单元不是运算符的情形（即表达式已经完整，或者有某种语法错误）。
]

就是这些！我们已经分析了整个 L！

== 基本的韧性

来看看我们的基本语法分析器有多少韧性。检查一下说明动机的那个例子：

```rust
fn fib_rec(f1: u32,

fn fib(n: u32) -> u32 {
  return fib_rec(1, 1, n);
}
```

在这里，语法分析器产生的语法树，令人惊讶地恰好就是我们想要的：

```ungrammar
File
  Fn
    'fn'
    'fib_rec'
    ParamList
      '('
      (Param 'f1' ':' (TypeExpr 'u32') ',')
    error: expected RParen

  Fn
    'fn'
    'fib'
    ...
```

对第一个不完整的函数，我们得到了 `Fn`、`Param` 和 `ParamList`，理应如此。第二个函数的分析没有任何错误。

有意思的是，我们没有为使语法分析有韧性作多少明确的努力，就得到了这个极好的结果，它是“在出错时不失败”的自然产物。下面这些要素帮了我们：

- 同构的语法树支持任意的畸形代码，
- 任何语法构造都是从左到右分析的，有效的前缀总能得到识别，
- `file` 中的顶层循环是贪婪的：它要么分析一个函数，要么跳过单个词法单元，再次尝试分析函数。这样，如果某处有有效的函数，就能识别出来。

思考最后一种情形，既揭示了目前代码的局限，又指明了改进的途径。一般说来，语法分析是由一系列嵌套的循环来工作的：

```rust
loop { // 分析函数的列表

  loop { // 分析函数内部的语句列表

    loop { // 分析表达式的列表

    }
  }
}
```

如果在某个循环内部出了问题，我们的选择是：

- 跳过一个词法单元，继续当前循环的下一次迭代，
- 跳出内层循环，让外层循环来处理恢复。

最外层的循环必须使用“跳过词法单元”的办法，因为它需要消耗所有的输入词法单元。

== 提高韧性

现在，每个循环要么总是跳过，要么总是跳出。这不是最优的。考虑这个例子：

```rust
fn f1(x: i32,

fn f2(x: i32,, z: i32) {}

fn f3() {}
```

在这里，对 `f1`，我们想跳出 `param_list` 循环，而我们的代码正是这样做的。但对 `f2`，错误是重复的逗号（用户马上就会在 `x` 与 `z` 之间加入新的参数），所以在这里我们想跳过。我们没有这样做，结果 `f2` 的语法树惨不忍睹：

```ungrammar
Fn
  'fn'
  'f2'
  ParamList
    '('
    (Param 'x' ':' (TypeExpr 'i32') ',')
(ErrorTree ',')
(ErrorTree 'z')
(ErrorTree ':')
(ErrorTree 'i32')
(ErrorTree ')')
(ErrorTree '{')
(ErrorTree '}')
```

对于参数，合理的做法是跳过词法单元，直到看到意味着参数列表结束的东西。例如，如果在分析参数列表时看到词法单元 `fn`，那就最好停下。如果看到不那么醒目的词法单元，最好把它吞掉。让我们来实现这个想法：

#listing(highlight: "1,11-14")[
```rust
const PARAM_LIST_RECOVERY: &[TokenKind] = &[Arrow, LCurly, FnKeyword];
fn param_list(p: &mut Parser) {
  assert!(p.at(LParen));
  let m = p.open();

  p.expect(LParen);
  while !p.at(RParen) && !p.eof() {
    if p.at(Name) {
      param(p);
    } else {
      if p.at_any(PARAM_LIST_RECOVERY) {
        break;
      }
      p.advance_with_error("expected parameter");
    }
  }
  p.expect(RParen);

  p.close(m, ParamList);
}
```
]

在这里，我们使用辅助函数 `at_any`，它类似于 `at`，但接受词法单元的列表。真正的实现会为此使用位集。

现在，这个例子得到了正确的分析：

```ungrammar
File
  Fn
    'fn'
    'f1'
    ParamList
      '('
      (Param 'x' ':' (TypeExpr 'i32') ',')
      error: expected RParen
  Fn
    'fn'
    'f2'
    ParamList
      '('
      (Param 'x' ':' (TypeExpr 'i32') ',')
      ErrorTree
        error: expected parameter
        ','
      (Param 'z' ':' (TypeExpr 'i32'))
      ')'
    (Block '{' '}')
  Fn
    'fn'
    'f3'
    (ParamList '(' ')')
    (Block '{' '}')
```

在一般情形下，什么是合理的 `RECOVERY` 集？我不知道这个问题的答案，但形式文法理论中的 #dfn[follow] 集给出了很好的直觉。我们想要的并不#emph[恰好]是 #dfn[follow] 集：对 `ParamList`，`{` 在 #dfn[follow] 中，我们确实希望它成为恢复集的一部分；但 `fn` #emph[不]在 #dfn[follow] 中，而在它那里恢复却很重要。包含 `fn`，是因为它在 `Fn` 的 #dfn[follow] 中，而 `ParamList` 是 `Fn` 的子节点：我们还想把祖先的 #dfn[follow] 集递归地包含到恢复集中。

对表达式和语句，我们面临相反的问题：`block` 和 `arg_list` 的循环急切地消耗错误的词法单元，但有时更明智的做法是跳出循环。

考虑这个例子：

```rust
fn f() {
  g(1,
  let x =
}

fn g() {}
```

它给出了又一棵惨不忍睹的语法树，其中完全漏掉了函数 `g`：

```ungrammar
File
  Fn
    'fn'
    'f'
    (ParamList '(' ')')
    Block
      '{'
      StmtExpr
        ExprCall
          (ExprName 'g')
          ArgList
            '('
            (Arg (ExprLiteral '1') ',')
            (Arg (ErrorTree 'let'))
            (Arg (ExprName 'x'))
            (Arg (ErrorTree '='))
            (Arg (ErrorTree '}'))
            (Arg (ErrorTree 'fn'))
            Arg
              ExprCall
                (ExprName 'g')
                (ArgList '(' ')')
            (Arg (ErrorTree '{'))
            (Arg (ErrorTree '}'))
```

回想一下，这里的根本原因是，我们要求 `expr` 至少消耗一个词法单元，因为不能立即看出哪些词法单元可以作表达式的开头。虽然不能立即看出，但很容易计算，这正是形式文法中的 #dfn[first] 集。

利用它，我们得到：

#listing(highlight: "1-3,15-22,37-41")[
```rust
const STMT_RECOVERY: &[TokenKind] = &[FnKeyword];
const EXPR_FIRST: &[TokenKind] =
  &[Int, TrueKeyword, FalseKeyword, Name, LParen];

fn block(p: &mut Parser) {
  assert!(p.at(LCurly));
  let m = p.open();

  p.expect(LCurly);
  while !p.at(RCurly) && !p.eof() {
    match p.nth(0) {
      LetKeyword => stmt_let(p),
      ReturnKeyword => stmt_return(p),
      _ => {
        if p.at_any(EXPR_FIRST) {
          stmt_expr(p)
        } else {
          if p.at_any(STMT_RECOVERY) {
            break;
          }
          p.advance_with_error("expected statement");
        }
      }
    }
  }
  p.expect(RCurly);

  p.close(m, Block);
}

fn arg_list(p: &mut Parser) {
  assert!(p.at(LParen));
  let m = p.open();

  p.expect(LParen);
  while !p.at(RParen) && !p.eof() {
    if p.at_any(EXPR_FIRST) {
      arg(p);
    } else {
        break;
    }
  }
  p.expect(RParen);

  p.close(m, ArgList);
}
```
]

这就修正了语法树：

```ungrammar
File
  Fn
    'fn'
    'f'
    (ParamList '(' ')')
    Block
      '{'
      StmtExpr
        ExprCall
          (ExprName 'g')
          ArgList
            '('
            (Arg (ExprLiteral '1' ','))
      StmtLet
        'let'
        'x'
        '='
        (ErrorTree '}')
  Fn
    'fn'
    'g'
    (ParamList '(' ')')
    (Block '{' '}')
```

只剩下一个问题了。我们的 `expr` 分析仍然是贪婪的，所以在这样的情形下

```rust
fn f() {
  let x = 1 +
  let y = 2
}
```

`let` 会作为 `+` 的右操作数而被消耗。既然 `expr` 的调用者包含了对 `EXPR_FIRST` 的检查，就不再需要这种贪婪了，如果不能分析出表达式，可以返回 `None`：

#listing(highlight: "1,27-28,35-37")[
```rust
fn expr_delimited(p: &mut Parser) -> Option<MarkClosed> {
  let result = match p.nth(0) {
    // ExprLiteral = 'int' | 'true' | 'false'
    Int | TrueKeyword | FalseKeyword => {
      let m = p.open();
      p.advance();
      p.close(m, ExprLiteral)
    }

    // ExprName = 'name'
    Name => {
      let m = p.open();
      p.advance();
      p.close(m, ExprName)
    }

    // ExprParen   = '(' Expr ')'
    LParen => {
      let m = p.open();
      p.expect(LParen);
      expr(p);
      p.expect(RParen);
      p.close(m, ExprParen)
    }

    _ => {
      assert!(!p.at_any(EXPR_FIRST));
      return None;
    }
  };
  Some(result)
}

fn expr_rec(p: &mut Parser, left: TokenKind) {
  let Some(mut lhs) = expr_delimited(p) else {
    return;
  };
  ...
}
```
]

这给出下面的语法树：

```ungrammar
File
  Fn
    'fn'
    'f'
    (ParamList '(' ')')
    Block
      '{'
      StmtLet
        'let'
        'x'
        '='
        (ExprBinary (ExprLiteral '1') '+')
      StmtLet
        'let'
        'y'
        '='
        (ExprLiteral '2')
      '}'
```

教程到此结束！你现在有能力从零开始，为真正的程序设计语言实现 IDE 级的语法分析器了。

总结一下：

- 有韧性的语法分析，意味着从错误的代码中恢复出尽可能多的语法结构。

- 有韧性的语法分析对 IDE 和语言服务器很重要，因为代码不再有错误时，它们的工作也就基本结束了。

- 有韧性的语法分析与错误恢复和错误修复有关，但又不同。语法分析器不去猜测用户本来想写什么，而是努力理解实际上写了什么。

- 学术文献往往专注于错误修复，而大多忽略了纯粹的韧性。

- 有韧性的语法分析最大的挑战是语法树数据结构的设计。它应当为良构的语法树提供方便的、类型安全的访问，同时允许任意畸形的树。

- 这里的一种可能的设计是，使底层的树成为动态类型的数据结构（像 JSON 那样），并在其上叠加一层有类型的访问函数（本文没有涉及）。

- LL 风格的语法分析器很适合有韧性的语法分析。因为代码是从左到右写的，重要的是语法分析器能识别不完整的语法构造的良构前缀，而 LL 恰好就是这样做的。

- 归根结底，语法分析是由一叠嵌套的 `for` 循环来工作的。在单个 `for` 循环内部，每次迭代时，我们需要在下面几项之间作出决定：

  - 尝试分析序列的一个元素，
  - 跳过意外的词法单元，
  - 跳出嵌套的循环，把恢复委托给父循环。

- #dfn[first] 集、#dfn[follow] 集和恢复集有助于作出具体的决定。

- 无论如何，如果循环试图分析一个元素，对元素的分析#emph[必须]至少消耗一个词法单元（哪怕只是为了报告错误）。

本文的源代码见：#display[#link("https://github.com/matklad/resilient-ll-parsing/blob/master/src/lib.rs#L44")。]
