#import "../common.typ": *

= 有韧性的 LL 语法分析教程 <matklad-resilient-ll-parsing-tutorial>

#note[原文：#link("https://matklad.github.io/2023/05/21/resilient-ll-parsing-tutorial.html")[Resilient LL Parsing Tutorial]，2023 年 5 月 21 日发布。]

这篇教程讲解一种语法分析方法，它能从容地应对语法错误，因而适合用于语言服务器，因为语言服务器天生就要处理不完整的、无效的代码。要讲清问题和解决办法，用一个比玩具稍大一点的完整例子就行，而且我还想分享几个与韧性没有直接关系的技巧，所以本教程会构建一个完整的、自成一体的语法分析器，而不是抽象地#emph[只]讲韧性。

本教程只作描述，不立规矩：它告诉你#emph[能]做什么，而不是#emph[应当]做什么。

- 如果你想构建生产级的语言服务器，请把它当作点子库，而不是蓝图。
- 如果你想尽快做出能用的东西，我认为今天最好的回答是“直接用 #link("https://tree-sitter.github.io")[Tree-sitter]”，所以最好去读它的文档，不必读本教程。
- 如果你要从零构建 IDE 级的语法分析器，那么这里介绍的技术也许可以直接拿来用。

== 为什么需要韧性？

先看一个例子，它说明了为什么需要有韧性的语法分析：

```rust
fn fib_rec(f1: u32,

fn fib(n: u32) -> u32 {
  fib_rec(1, 1, n)
}
```

用户正在定义辅助函数 `fib_rec`，还没有写完。对语言服务器来说，重要的是别让它妨碍其他事情。具体说来：

- 后面的函数 `fib` 应当能正确分析，没有任何错误，这样，语法高亮和语义高亮不受干扰，别处对 `fib` 的调用也都能正确地通过类型检查。

- 函数 `fib_rec` 本身应当识别为写了一部分的函数，这样，语言服务器的各种 assist 就能帮助用户正确地写完它。

- 特别是，聪明的语言服务器其实可以从已有的调用推断出 `fib_rec` 应有的类型，并建议补全整个原型。rust-analyzer 今天还没有这样做，但总有一天应当做到。

推而广之，我们希望语法分析器尽可能多地识别出语法结构。它应当能把错误限制在局部：一个函数中的错误，一般不应当妨碍分析不相关的函数。由于代码是从左到右读写的，对各种语法构造，只写了开头一部分的，只要有效，也应当能识别。

学术文献提出了看待这个问题的另一种视角：错误恢复。语法分析器不只是识别不完整的构造，还可以猜测一种最小的编辑，把构造补全，去掉语法错误。从这个角度看，上面的例子更像是 #display[`fn fib_rec(f1: u32, /* ) {} */`，]其中注释里的东西由语法分析器自动插入。

对语言服务器来说，从韧性的角度看更有成效：不完整的代码就是事实，只有用户才知道怎样正确地补全它。语言服务器只能猜测和建议，而如果用上语法分析之后得到的语义信息，猜得会更准。

要给出易于理解的语法错误，错误恢复的效果可能更好；但在语言服务器中，#emph[语法]错误的信息是否清晰，相对没有那么重要，因为用户一边输入，编辑器一边就地标出错误，这种无声的反馈通常更及时，也更有用。

== 实现错误韧性的方法

处理语法错误的经典办法，是在语言的文法中明确地写出错误产生式和同步词法单元。如果目标是韧性，这种办法就不太合适：没有人想预料每个可能的错误，因为可能性实在太多。我们想做的，是尽可能多地恢复出有效的语法树，至于无效的部分，不管是什么，大体上忽略就好。

Tree-sitter 的做法更有意思。它是 #strong[G]LR 语法分析器，也就是非确定性地尝试许多种可能的 LR（自底向上的）分析，从中寻找最好的。这样，Tree-sitter 能识别树中许多完整而有效的小片段，但可能很难把它们组装成不完整的大片段。在我们的例子 #display[`fn fib_rec(f1: u32,`] 中，Tree-sitter 正确地把 `f1: u32` 识别为形式参数，却没有把 `fib_rec` 识别为函数。

自顶向下的（LL）语法分析，则更难识别有效的小片段，但自然地允许不完整的大节点。代码是自顶向下、从左到右写的，所以对常见的不完整代码，LL 似乎有优势。而且，要让 LL 语法分析有韧性，其实不需要做什么特别的事。大概就是……遇到第一个错误时不要崩溃，其他一切差不多就水到渠成了。

不过细节很琐碎，所以在本文的其余部分，我们会手写一个完整的、有韧性的语法分析器，方法是递归下降 + Pratt。

== L 语言

我缺乏想象力，所以这里要分析的玩具语言就叫 `L`。它是 Rust 的一个子集，特性不多，刚好够让人犯一些语法错误。下面是斐波那契：

```rust
fn fib(n: u32) -> u32 {
    let f1 = fib(n - 1);
    let f2 = fib(n - 2);
    return f1 + f2;
}
```

注意，没有基本情形，因为 L 没有 `if` 语法。它确实有的语法，用 #link("https://rust-analyzer.github.io/blog/2020/10/24/introducing-ungrammar.html")[ungrammar] 写出来是这样：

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

这里的元语法类似于 BNF，但有两点重要的不同：

- 记号的规定更明确，大家也更熟悉（就是递归的正则表达式），
- 它描述的是语法#emph[树]，而不是字符串（词法单元的#emph[序列]）。

单引号表示终结符：`'fn'` 和 `'return'` 是关键字，`'name'` 代表任何标识符，如 `foo`，而 `'('` 是标点。不加引号的名字是非终结符。例如，`x: i32,` 就是一个 `Param`。不加引号的标点是 ungrammar 自身的元符号，含义与正则表达式中相同：`*` 是重复零次或多次，`?` 是零次或一次，`|` 是选择，`()` 用来分组。

这份文法没有把语法规定得很精确。例如，`Param` 的规则 #display[`Param = 'name' ':' Type ','?`] 说，`Param` 语法节点有一个可选的逗号，但上面的 `ungrammar` 没有说明是否允许尾随的逗号。

总的说来，`L` 的内容很少：程序是一系列函数声明，每个函数有函数体，函数体是一串语句，表达式的种类也很简朴，连 `if` 都没有。尽管如此，要分析这一切，还是得花些时间。不过，现在就可以在#link("https://matklad.github.io/2023/05/21/resilient-ll-parsing-tutorial.html#playground")[原文网页]的文本框中试用最终的结果。语法树会随着输入自动更新。请务必故意犯些错误，看看怎样恢复出部分的树。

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

要让这个结构有韧性，并不简单。有两个问题：琐碎内容（trivia）和错误。

要作有韧性的语法分析，我们希望 AST 包含源文本的每个细节。其实，我们要的不是#emph[抽象]语法树，而是#emph[具体]语法树。传统的 AST 结构很严格：任何语法节点都有固定数目的子节点。但树中的任何地方都可以有任意多的注释和空白，要在结构中为它们腾出位置，就得对数据作一些琐碎的处理。类似地，错误（例如意外的词法单元）也可能出现在树中的任何地方。

在 AST 的框架中，有一个处理技巧：把琐碎内容和错误词法单元挂在其他词法单元上。也就是说，像 #display[`fn /* name of the function -> */ f() {}`] 这样的代码，词法单元 `fn` 和 `f` 会是 AST 中明确的组成部分，而注释和周围的空白，则归入挂在 `fn` 上的一组琐碎内容。

麻烦的是，可以随处出现的，并不总是词法单元，有时也可以是完整的树。例如，注释可能支持 markdown 语法，而你可能真的想正确地分析它（例如，为了解析指向声明的链接）。语法错误也可能涉及整棵子树。例如，在分析 Rust 中的 `pub(crate) nope` 时，聪明的做法是把 `pub(crate)` 分析为可见性修饰符，再放进更大的 `Error` 节点中。

SwiftSyntax 一丝不苟，在 AST 节点的任意两个字段之间都加上错误占位符，于是就有了 #display[`unexpectedBetweenModifiersAndDeinitKeyword`] 之类的东西（#link("https://github.com/apple/swift-syntax/blob/66450960b1ed88b842d63f7a38254aaba08bbd4d/Sources/SwiftSyntax/generated/syntaxNodes/SyntaxDeclNodes.swift#L1368")[源代码]、#link("https://swiftpackageindex.com/apple/swift-syntax/508.0.1/documentation/swiftsyntax/classdeclsyntax#instance-properties")[文档]）。

IntelliJ 和 rust-analyzer 采用另一种做法，把语法树当作多少有些动态类型的数据结构：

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

这个结构对语法树的形状完全没有约束，所以不管错误出现在哪里，都自然能容纳。在这个动态的基础之上，可以再加一层类型良好的 API。这种表示还有一个好处，就是不同的语言可以使用相同的树#emph[类型]；通用的工具非要如此不可。

语法树具体怎样表示，超出了本文的范围，因为这个主题很庞大，而且没有哪种方案明显胜出。想了解的话，可以看看 Roslyn、SwiftSyntax、rowan 和 IntelliJ。

为简单起见，我们会忽略注释和空白，虽然真正的实现绝对少不了它们。一种办法是，像这里这样，作语法分析时先不管注释，然后再单独走一遍，把注释挂到节点上。怎样挂，需要一些启发式的规则，例如，非文档注释一般应当归入它后面的语法节点。

另一个设计选择是怎样处理错误信息。一种办法是把错误信息当作语法树本身的属性，要么由树的结构推断出来，要么直接就地存储。另一种办法是，把错误看作语法分析过程的副作用（这样，重构等过程中手工构造的树，即使是无效的，也不会带有任何错误信息）。

下面是我们的语言 L 的全部词法单元种类和树的种类：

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

- 有明确的 `Error` 种类；
- 没有空白和注释，这是不现实的简化；
- 有了虚拟的词法单元 `Eof`，语法分析更简单，不再需要处理 `Option<Token>`；
- 标点按它们是什么来命名，而不是按通常的含义：用 `Star`，而不用 `Mult`；
- 各种括号有一套好名字，即 #display[`{L,R}{Paren,Curly,Brack,Angle}`。]

== 词法分析器

这里不讲词法分析器，就假设我们有 #display[`fn lex(text: &str) -> Vec<Token>`] 函数。有两点值得一提：

- 词法分析器本身也应当有韧性，但这很容易：凡不是有效词法单元的东西，都产生 `Error` 词法单元。
- 手写词法分析器有点繁琐，但比起其他一切来非常简单。如果你面对各种词法分析器生成器，迟迟拿不定主意，不妨快刀斩乱麻，手写一个。

== 语法分析器

有了同构的语法树，语法分析的任务就可以优雅地形式化：在词法单元的流中插入额外的括号。

```
+-Fun
|      +-Param
|      |
[fn f( [x: Int] ) {}]
     |            |
     |            +-Block
     +-ParamList

```

注意，加上额外括号之后，词法单元的序列仍然是扁平的。语法分析分为两个阶段：

- 第一阶段，语法分析器产生扁平的事件列表，
- 第二阶段，把列表转换为树。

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
+ 有了 `open`、`advance` 和 `close`，就可以构造事件流。
+ 注意，`kind` 存储在 `Open` 事件中，却是在调用 `close` 时才给出的。这是为了灵活：有时，要等分析完了，才能决定语法节点的类型。具体的办法是，`open` 方法返回一个 `Mark`，以后把它传给 `close`，来修改相应的 `Open` 事件。
+ 有一组短小而方便的方法，用来在词法单元的序列中移动：

  - `nth` 用来向前看。注意它不返回 `Option`，下标“越界”时返回特殊值 `Eof`。这样，调用处更简单，“没有更多词法单元”和“词法单元的种类不对”总是以同样的方式处理。
  - `at` 是它的一个方便的特例，检查下一个词法单元是不是某个种类。
  - `eat` 是 `at` 加上消耗下一个词法单元。
  - `expect` 是 `eat` 加上报告错误。

  这些方法不是非常正交的一组基，但用来作语法分析很方便。最后，`advance_with_error` 会越过任何词法单元，但同时把它放进错误节点中。
+ 手写语法分析器时，很容易不小心写出永远循环或永远递归的代码。为了便于调试，不妨明确地引入“燃料”的概念：语法分析器每有进展，就补充燃料，没有进展时，就消耗燃料。
]

把扁平的事件列表变换为树，这个函数有点复杂。它要同时应付三样东西：事件的迭代器、词法单元的迭代器，以及一个栈，栈里是构造了一部分的节点（我们预期，最后栈里只剩一个节点）。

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

终于来到真正的主题，即有韧性的语法分析器了。现在，我们要把 L 的完整文法写成一系列函数。通常，像 `fn advance` 这样的基本操作，和像 `fn parse_fn` 这样的文法产生式，都实现为 `Parser` 结构体的方法。我更喜欢把两者分开，后一类用独立的函数，因为这样代码更好读一些。

让我们从顶层开始。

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
+ 把整个东西放进 `File` 节点中。
+ 用 `while` 循环，把文件分析为一系列函数。重要的是，要分析整个文件；只有到达 eof 时才跳出循环。
+ 为了不困在这个循环中，每次迭代必须至少消耗一个词法单元。如果词法单元是 `fn`，至少会分析函数的一部分。否则，就消耗这个词法单元，把它放进错误节点中。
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
+ 同样，函数的主体用一对 `open`/`close` 包围。
+ 参数列表和函数体虽然是必需的，前面仍要加上 `at` 检查。语法错误照样可以报告，只要分析语法树的结构就行（如果愿意，也可以在 `else` 分支中报告，作为语法分析的副作用）。干脆去掉 `if`，无条件地去分析 `param_list`，也不算错，但有了 `if`，连锁的错误会少一些。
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
+ 函数内部，是分析带括号的列表的标准写法。可以把它提取为高阶函数，但手工写出来也不成问题。这段代码的开头和结尾，分别消耗左括号和右括号。
+ 正常情形下，循环到右括号为止。但也可能根本没有右括号，所以还要加上 `eof` 条件。一般说来，我们写的每个循环都会带上 `&& !p.eof()`。
+ 与任何循环一样，每次迭代必须至少消耗一个词法单元，以免困住。如果当前的词法单元是标识符，就没有问题，因为至少会分析参数的一部分。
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
+ 只有这里有点意思。参数列表由逗号分隔，允许尾随逗号，要分析它，只要检查参数之后的词法单元是不是 `)` 就够了。三种情形都能正确处理：
  - 如果下一个词法单元是 `)`，就到了列表的末尾，不需要逗号；
  - 如果下一个词法单元是 `,`，就正确地越过它；
  - 最后，如果是其他任何东西，那就不是 `)`，所以还没有到列表的最后一个元素，会正确地报告错误。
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

这里值得注意的是命名。这个产生式特意叫做 `TypeExpr`，而不是 `Type`，以免日后混淆。比如 #display[`fib(92)`，]它是#emph[表达式]，求值得到#emph[值]。类型也是如此。例如，#display[`Foo<Int>`] 还不是类型，而是表达式，可以（在编译时）“求值”为类型（如果 `Foo` 是类型别名，结果可能是像 `Pair<Int, Int>` 这样的东西）。

分析块要复杂一些：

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

块中可以有许多种语句，所以在循环体中，要根据第一个词法单元来分支。照例，需要维持“循环体至少消耗一个词法单元”这条不变式。`let` 和 `return` 语句很容易，第一个词法单元是固定的，必定会消耗掉。表达式语句（像 `1 + 1;` 这样的）就更有意思了，因为表达式可以由许多不同的词法单元开头。目前，我们先把难题往后推，要求 `stmt_expr` 来处理它（也就是由它保证至少消耗一个词法单元）。

语句本身很简单：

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

表达式很棘手，向来如此。先只处理界限清楚的情形，如字面量和括号：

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

在兜底的分支中，我们注意消耗掉词法单元，好让 `block` 中的语句循环总能前进。

下一个要处理的表达式是 `ExprCall`。这需要一些准备。看这个例子：#display[`f(1)(2)`。]

我们想要的括号结构是：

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

问题是，语法分析器走到 `f` 时，还不知道该产生多少个 `Open` 事件。

解决的办法是，加一个 API，可以回过头去，在已有的事件中间插入新的 `Open` 事件。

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
+ 这里调整了 `close`，让它也返回 `MarkClosed`，这样就可以回过头去，在它前面加入新的事件。
+ 新的 API。它类似于 `open`，但还接受一个 `MarkClosed`，其中带有某个 `Open` 事件的下标，新的 `Open` 就插入到这个事件前面。为简单起见，目前的实现直接在向量的中间插入，最坏情形下是 O(N) 的操作。真正的解决办法是使用基于下标的链表。也就是说，`open_before` 可以把新的 open 事件加到列表的末尾，并在旧的事件上记下指向它的指针。要存储指针，需要一个额外的字段：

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

  `build_tree` 中的循环需要沿着 `open_before` 链接往下走。
]

有了这个新的 API，就可以分析函数调用了：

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
+ `expr_delimited` 现在返回 `MarkClosed`，而不是 `()`。代码不需要改动，因为各处对 `close` 的调用本来就在尾部位置。
+ 要分析函数调用，我们检查是否位于 `(`，如果是，就使用 `open_before` API。
+ 到现在，分析参数列表应当已是家常便饭。同样，由于表达式可以由许多不同的词法单元开头，循环体中没有加 `if p.at` 检查，而是要求 `arg` 至少消耗一个词法单元。
+ 在 `arg` 内部，可选的尾随逗号用已经熟悉的写法来分析。
]

现在只剩下二元表达式了。它们用 Pratt 语法分析器来处理。这段代码确实很棘手，所以我专门写了一篇文章，解释它究竟是怎样工作的：

#display[#link("https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing.html")[#emph[简单而强大的 Pratt 语法分析]]。]

这里只把一页代码倒出来，不多作解释：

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
+ 在这个版本的 pratt 中，传递的不是数字表示的优先级，而是词法单元本身（这是从 #link("https://www.scattered-thoughts.net/writing/better-operator-precedence/")[jamii 的文章]学来的）。所以，在 Pratt 循环中是跳出还是递归，就看两个词法单元中哪一个结合得更紧。
+ 开始分析表达式时，左边还没有运算符，所以直接传入 `Eof`，权当占位。
+ 如果下一个词法单元不是运算符（即表达式已经完整，或者有某种语法错误），这段代码也自然能处理。
]

就是这些！整个 L 都能分析了！

== 基本的韧性

来看看我们这个基本的语法分析器有多少韧性。试试开头的那个例子：

```rust
fn fib_rec(f1: u32,

fn fib(n: u32) -> u32 {
  return fib_rec(1, 1, n);
}
```

令人惊讶的是，语法分析器产生的语法树，恰好就是我们想要的：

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

第一个函数虽然不完整，我们仍得到了 `Fn`、`Param` 和 `ParamList`，理应如此。第二个函数的分析没有任何错误。

有意思的是，我们并没有刻意去追求韧性，就得到了这个极好的结果，只要遇到错误时不停下来，它就自然而然地出现了。帮了我们的，是下面这些因素：

- 语法树是同构的，不管多么畸形的代码都能容纳，
- 任何语法构造都是从左到右分析的，有效的前缀总能得到识别，
- `file` 中的顶层循环是贪婪的：它要么分析一个函数，要么跳过一个词法单元，再试着分析函数。这样，只要某处有一个有效的函数，就能识别出来。

仔细想想最后一条，既能看出目前代码的局限，又能看出改进的途径。一般说来，语法分析就是一系列嵌套的循环：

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

最外层的循环只能用“跳过词法单元”的办法，因为它需要消耗所有的输入词法单元。

== 提高韧性

现在，每个循环要么总是跳过，要么总是跳出。这不是最好的办法。看这个例子：

```rust
fn f1(x: i32,

fn f2(x: i32,, z: i32) {}

fn f3() {}
```

对 `f1`，我们想跳出 `param_list` 循环，而代码正是这样做的。但 `f2` 的错误是多了一个逗号（用户马上就会在 `x` 与 `z` 之间加入新的参数），所以这时我们想跳过。代码没有这样做，结果 `f2` 的语法树惨不忍睹：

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

对参数来说，合理的做法是一直跳过，直到看到意味着参数列表结束的东西。例如，如果在分析参数列表时看到词法单元 `fn`，那就最好停下。如果看到的词法单元没有那么醒目，最好把它吞掉。让我们来实现这个想法：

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

这里用了辅助函数 `at_any`，它类似于 `at`，但接受一组词法单元。真正的实现会用位集。

现在，这个例子能正确分析了：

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

在一般情形下，`RECOVERY` 集该怎样取才合理？我不知道答案，但形式文法理论中的 #dfn[follow] 集给出了很好的直觉。我们想要的并不#emph[恰好]是 #dfn[follow] 集：以 `ParamList` 为例，`{` 在 #dfn[follow] 中，我们确实希望恢复集包含它；但 `fn` #emph[不]在 #dfn[follow] 中，而在它那里恢复却很重要。之所以包含 `fn`，是因为它在 `Fn` 的 #dfn[follow] 中，而 `ParamList` 是 `Fn` 的子节点：祖先的 #dfn[follow] 集，也要递归地加入恢复集。

表达式和语句的问题则相反：`block` 和 `arg_list` 的循环急着消耗错误的词法单元，但有时跳出循环才更明智。

看这个例子：

```rust
fn f() {
  g(1,
  let x =
}

fn g() {}
```

又得到一棵惨不忍睹的语法树，函数 `g` 完全漏掉了：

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

回想一下，根本原因在于，我们要求 `expr` 至少消耗一个词法单元，因为不能一眼看出，哪些词法单元可以作表达式的开头。虽然不能一眼看出，但很容易算出来，这正是形式文法中的 #dfn[first] 集。

用上它，就得到：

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

这样，语法树就对了：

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

只剩下一个问题了。`expr` 的分析仍然是贪婪的，所以在这样的情形下

```rust
fn f() {
  let x = 1 +
  let y = 2
}
```

`let` 会当作 `+` 的右操作数而消耗掉。既然 `expr` 的调用者已经检查了 `EXPR_FIRST`，就不再需要这样贪婪了，如果分析不出表达式，返回 `None` 就行：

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

得到的语法树是：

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

教程到此结束！现在，你已经能从零开始，为真正的程序设计语言实现 IDE 级的语法分析器了。

总结一下：

- 有韧性的语法分析，就是从有错误的代码中恢复出尽可能多的语法结构。

- 有韧性的语法分析对 IDE 和语言服务器很重要，因为代码不再有错误时，它们的工作也就基本结束了。

- 有韧性的语法分析与错误恢复、错误修复有关，但又不同。它不去猜测用户本来想写什么，而是努力理解实际上写了什么。

- 学术文献往往专注于错误修复，大多忽略了纯粹的韧性。

- 有韧性的语法分析，最大的挑战是怎样设计语法树的数据结构。对良构的语法树，它要能方便地访问，又类型安全，同时还要允许任意畸形的树。

- 一种可能的设计是，底层的树用动态类型的数据结构（像 JSON 那样），上面再加一层有类型的访问函数（本文没有涉及）。

- LL 风格很适合有韧性的语法分析。因为代码是从左到右写的，对不完整的语法构造，重要的是能识别已经写好的良构前缀，而 LL 恰好就是这样做的。

- 归根结底，语法分析就是一层套一层的 `for` 循环。在某个 `for` 循环内部，每次迭代都要在下面几项之间作出决定：

  - 尝试分析序列的一个元素，
  - 跳过意外的词法单元，
  - 跳出嵌套的循环，把恢复委托给父循环。

- 具体怎样决定，可以借助 #dfn[first] 集、#dfn[follow] 集和恢复集。

- 无论如何，如果循环试图分析一个元素，对元素的分析#emph[必须]至少消耗一个词法单元（哪怕只是为了报告错误）。

本文的源代码见：#display[#link("https://github.com/matklad/resilient-ll-parsing/blob/master/src/lib.rs#L44")。]
