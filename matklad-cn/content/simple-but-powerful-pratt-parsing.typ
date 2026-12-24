#import "../common.typ": *

= 简单而强大的 Pratt 语法分析 <matklad-simple-but-powerful-pratt-parsing>

#note[原文：#link("https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing.html")[Simple but Powerful Pratt Parsing]，2020 年 4 月 13 日发布。]

欢迎阅读我这篇关于 Pratt 语法分析的文章，它可是语法分析界的“单子教程”。讲 Pratt 语法分析的文章多到已经有了一篇#link("https://www.oilshell.org/blog/2017/03/31.html")[综述] :)

本文的具体目标是：

- 指出所谓的左递归问题被夸大了。
- 抱怨 BNF 不足以表示中缀表达式。
- 描述并实现 Pratt 语法分析算法，只讲核心，不引入类似 DSL 的抽象。
- 让我自己理解这个算法，希望是最后一次。我曾经#link("https://github.com/rust-analyzer/rust-analyzer/blob/c388130f5ffbcbe7d3131213a24d12d02f769b87/crates/ra_parser/src/grammar/expressions.rs#L280-L281")[实现过]一个生产级的 Pratt 语法分析器，但那段代码我现在已经不能一眼看懂了 :-)

本文假定读者相当熟悉语法分析技术，例如，不会解释什么是上下文无关文法。

== 引言

语法分析是编译器把词法单元的#emph[序列]变成#emph[树]形表示的过程：

```
                            Add
                语法分析器  / \
 "1 + 2 * 3"    ------->   1  Mul
                              / \
                             2   3
```

完成这项任务的方法很多，大致可以分为两大类：

- 用 DSL 描述语言的抽象文法；
- 手写语法分析器。

Pratt 语法分析是手写语法分析器时最常用的技术之一。

== BNF

语法分析理论的巅峰，是发现了用来把线性结构解码成树的上下文无关文法记法（常用 BNF 具体语法来书写）：

```ungrammar
Item =
    StructItem
  | EnumItem
  | ...

StructItem =
    'struct' Name '{' FieldList '}'

...
```

我还记得自己曾为这个想法着迷，尤其是它与自然语言句子结构的相似之处。然而，一旦讲到表达式的描述，我的乐观很快就消退了。自然的表达式文法确实能让人看出什么是表达式。

```ungrammar
Expr =
    Expr '+' Expr
  | Expr '*' Expr
  | '(' Expr ')'
  | 'number'
```

这个文法看起来很棒，但它其实是有歧义的、不精确的，需要改写，才能用来自动生成语法分析器。具体说来，需要指定运算符的优先级和结合性。修正后的文法是这样的：

```ungrammar
Expr =
    Factor
  | Expr '+' Factor

Factor =
    Atom
  | Factor '*' Atom

Atom =
    'number'
  | '(' Expr ')'
```

在我看来，在这个新的表述中，表达式的“形状”完全丢失了。而且，我上了三四#emph[门]形式语言的课，才能有把握地自己写出这个文法。

这就是我喜爱 Pratt 语法分析的原因：它是对递归下降语法分析算法的增强，在分析表达式时使用优先级和结合性这些自然的说法，而不是把文法弄得晦涩难懂的技巧。

== 递归下降与左递归

手写语法分析器最简单的技术是递归下降，它把文法建模为一组相互递归的函数。例如，上面的 item 文法片段可以写成这样：

```rust
fn item(p: &mut Parser) {
    match p.peek() {
        STRUCT_KEYWORD => struct_item(p),
        ENUM_KEYWORD   => enum_item(p),
        ...
    }
}

fn struct_item(p: &mut Parser) {
    p.expect(STRUCT_KEYWORD);
    name(p);
    p.expect(L_CURLY);
    field_list(p);
    p.expect(R_CURLY);
}

...
```

传统上，教科书把左递归文法称作这种方法的阿喀琉斯之踵，并以这个缺点来引出更高级的 LR 语法分析技术。有问题的文法可以是这样的：

```ungrammar
Sum =
    Sum '+' Int
  | Int
```

的确，如果天真地编写 `sum` 函数，它不会有什么用：

```rust
fn sum(p: &mut Parser) {
    // 尝试第一种选择
    sum(p); <1>
    p.expect(PLUS);
    int(p);

    // 如果失败，再尝试第二种
    ...
}
```

#callouts[
+ 到这里会立即陷入循环，使栈溢出
]

理论上的修正要改写文法，消除左递归。但在实践中，对手写语法分析器来说，解决办法简单得多：摆脱纯粹的#emph[递归]范式，使用循环：

```rust
fn sum(p: &mut Parser) {
    int(p);
    while p.eat(PLUS) {
        int(p);
    }
}
```

== Pratt 语法分析的一般形态

只用循环，不足以分析中缀表达式。Pratt 语法分析#emph[既]用循环，#emph[又]用递归：

```rust
fn parse_expr() {
    ...
    loop {
        ...
        parse_expr()
        ...
    }
}
```

它不仅会把你的思维送进一个莫比乌斯带形状的仓鼠转轮，还能处理结合性和优先级！

== 从优先级到结合力

我得坦白一件事：“高优先级”和“低优先级”总让我犯糊涂。在 `a + b * c` 中，加法的优先级较低，但它却在分析树的顶端……

所以，我觉得用结合力（binding power）来思考更直观。

```
表达式： A       +       B       *       C
结合力：     3       3       5       5
```

`*` 更强，它更有力量把 `B` 和 `C` 抓在一起，所以这个表达式分析为 `A + (B * C)`。

那结合性呢？在 `A + B + C` 中，所有运算符似乎力量相同，不清楚该先折叠哪个 `+`。不过，这也可以用力量来建模，只要让它稍微不对称：

```
表达式：    A       +       B       +       C
结合力： 0      3      3.1      3      3.1     0
```

在这里，我们把 `+` 右边的力量稍稍加大了一点，使它把右操作数抓得更紧。我们还在两端加了零，因为两边都没有运算符来结合。这里，第一个 `+`（而且只有第一个）对两个参数都抓得比邻居紧，所以可以归约它：

```
表达式：   (A + B)     +     C
结合力： 0         3    3.1    0
```

现在可以折叠第二个加号，得到 `(A + B) + C`。或者用语法树的说法：第二个 `+` 喜欢右操作数胜过左操作数，所以它急着去抓 `C`。趁它忙着，第一个 `+` 就把 `A` 和 `B` 都抓住了，因为没有人来争抢。

Pratt 语法分析所做的，就是从左到右处理字符串，找出这些比邻居更强的厉害运算符。我们差不多可以开始写代码了，不过先看看另一个贯穿全文的例子。我们用函数复合运算符 `.`（点）作为结合力很高的#emph[右]结合运算符。也就是说，`f . g . h` 分析为 `f . (g . h)`，或者用力量来表示：

```
  f     .    g     .    h
0   8.5    8   8.5    8   0
```

== 最小的 Pratt 语法分析器

我们要分析的表达式，其基本原子是#emph[单字符]的数和变量，运算符则用标点。让我们定义一个简单的词法分析器：

```rust
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Token {
    Atom(char),
    Op(char),
    Eof,
}

struct Lexer {
    tokens: Vec<Token>,
}

impl Lexer {
    fn new(input: &str) -> Lexer {
        let mut tokens = input
            .chars()
            .filter(|it| !it.is_ascii_whitespace())
            .map(|c| match c {
                '0'..='9' |
                'a'..='z' | 'A'..='Z' => Token::Atom(c),
                _ => Token::Op(c),
            })
            .collect::<Vec<_>>();
        tokens.reverse();
        Lexer { tokens }
    }

    fn next(&mut self) -> Token {
        self.tokens.pop().unwrap_or(Token::Eof)
    }
    fn peek(&mut self) -> Token {
        self.tokens.last().copied().unwrap_or(Token::Eof)
    }
}
```

为了确保#strike[优先级]结合力正确，我们会把中缀表达式转换成一种堪称黄金标准的无歧义记法（不知为何在波兰不太流行）——S 表达式： \
`1 + 2 * 3 == (+ 1 (* 2 3))`。

```rust
use std::fmt;

enum S {
    Atom(char),
    Cons(char, Vec<S>),
}

impl fmt::Display for S {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            S::Atom(i) => write!(f, "{}", i),
            S::Cons(head, rest) => {
                write!(f, "({}", head)?;
                for s in rest {
                    write!(f, " {}", s)?
                }
                write!(f, ")")
            }
        }
    }
}
```

我们先从最简单的开始：由原子以及 `+` 和 `*` 两个中缀二元运算符构成的表达式：

```rust
fn expr(input: &str) -> S {
    let mut lexer = Lexer::new(input);
    expr_bp(&mut lexer)
}

fn expr_bp(lexer: &mut Lexer) -> S {
    todo!()
}

#[test]
fn tests() {
    let s = expr("1 + 2 * 3");
    assert_eq!(s.to_string(), "(+ 1 (* 2 3))")
}
```

那么，总的做法与处理左递归时大致相同：先分析第一个数，然后循环，消费运算符并做……某件事？

```rust
fn expr_bp(lexer: &mut Lexer) -> S {
    let lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.next() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        todo!()
    }

    lhs
}

#[test]
fn tests() {
    let s = expr("1"); <1>
    assert_eq!(s.to_string(), "1");
}
```

#callouts[
+ 注意，这个简单的测试已经能通过了！
]

我们想用上结合力的想法，所以要计算运算符左右两边的结合力。我们用 `u8` 表示结合力，因此结合性就用加 `1` 来表示。我们还把结合力 `0` 留给输入的结尾，所以运算符的结合力最低为 `1`。

```rust
fn expr_bp(lexer: &mut Lexer) -> S {
    let lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };
        let (l_bp, r_bp) = infix_binding_power(op);

        todo!()
    }

    lhs
}

fn infix_binding_power(op: char) -> (u8, u8) {
    match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        _ => panic!("bad op: {:?}", op)
    }
}
```

现在到了微妙的地方，要把递归引进来了。考虑这个例子（下面标着结合力）：

```
a   +   b   *   c   *   d   +   e
  1   2   3   4   3   4   1   2
```

光标位于第一个 `+`，我们知道左边的 `bp` 是 `1`，右边的是 `2`。`lhs` 中存着 `a`。`+` 之后的下一个运算符是 `*`，所以不应当把 `b` 加到 `a` 上。问题在于，我们还没看到下一个运算符，只是刚越过 `+`。能加上前瞻吗？看来不行：得越过 `b`、`c` 和 `d`，才能找到下一个结合力更低的运算符，这听起来是无界的。但我们已经有了线索！我们当前的右优先级是 `2`，要能折叠这个表达式，就得找到下一个优先级更低的运算符。那就从 `b` 开始递归调用 `expr_bp`，同时告诉它，一旦 `bp` 降到 `2` 以下就停下来。这就需要给主函数加上 `min_bp` 参数。

看哪，我们有了一个功能完整的最小 Pratt 语法分析器：

```rust
fn expr(input: &str) -> S {
    let mut lexer = Lexer::new(input);
    expr_bp(&mut lexer, 0) <5>
}

fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S { <1>
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        let (l_bp, r_bp) = infix_binding_power(op);
        if l_bp < min_bp { <2>
            break;
        }

        lexer.next(); <3>
        let rhs = expr_bp(lexer, r_bp);

        lhs = S::Cons(op, vec![lhs, rhs]); <4>
    }

    lhs
}

fn infix_binding_power(op: char) -> (u8, u8) {
    match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        _ => panic!("bad op: {:?}", op),
    }
}

#[test]
fn tests() {
    let s = expr("1");
    assert_eq!(s.to_string(), "1");

    let s = expr("1 + 2 * 3");
    assert_eq!(s.to_string(), "(+ 1 (* 2 3))");

    let s = expr("a + b * c * d + e");
    assert_eq!(s.to_string(), "(+ (+ a (* (* b c) d)) e)");
}
```

#callouts[
+ `min_bp` 参数是关键的新增内容。`expr_bp` 现在分析的是结合力相对较高的表达式。一旦看到比 `min_bp` 弱的东西，它就停下来。
+ 这里就是“它停下来”的地方。
+ 在这里，我们越过运算符本身，并作递归调用。注意，我们用 `l_bp` 与 `min_bp` 比较，用 `r_bp` 作为递归调用的新 `min_bp`。所以，可以把 `min_bp` 看作当前表达式左边那个运算符的结合力。
+ 最后，分析出正确的右侧之后，组装出新的当前表达式。
+ 递归从结合力零开始。别忘了，在开头处，左边运算符的结合力是最低的，即零，因为那里其实没有运算符。
]

所以，没错，这 40 行#emph[就是] Pratt 语法分析算法。它们很微妙，但只要理解了，其他一切都只是直截了当的添加。

== 锦上添花

现在，我们来加入各种奇怪的表达式，展示这个算法的威力和灵活性。首先，加入一个高优先级的、右结合的函数复合运算符 `.`：

#listing(highlight: "5")[
```rust
fn infix_binding_power(op: char) -> (u8, u8) {
    match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        '.' => (6, 5),
        _ => panic!("bad op: {:?}", op),
    }
}
```
]

没错，只有一行！注意，运算符的左边结合得更紧，这就得到了想要的右结合性：

```rust
let s = expr("f . g . h");
assert_eq!(s.to_string(), "(. f (. g h))");

let s = expr(" 1 + 2 + f . g . h * 3 * 4");
assert_eq!(s.to_string(), "(+ (+ 1 2) (* (* (. f (. g h)) 3) 4))");
```

现在，加入一元的 `-`，它比二元算术运算符结合得紧，但比复合运算符松。这需要改变循环的开头，因为不能再假定第一个词法单元是原子，还需要处理负号。不过，让类型来引导我们吧。首先从结合力开始。由于这是一元运算符，它其实只有右边的结合力，所以，咳，就这样写吧：

```rust
fn prefix_binding_power(op: char) -> ((), u8) { <1>
    match op {
        '+' | '-' => ((), 5),
        _ => panic!("bad op: {:?}", op),
    }
}

fn infix_binding_power(op: char) -> (u8, u8) {
    match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        '.' => (8, 7), <2>
        _ => panic!("bad op: {:?}"),
    }
}
```

#callouts[
+ 这里返回一个占位的 `()`，以表明这是前缀运算符而不是后缀运算符，因而只能结合右边的东西。
+ 注意，由于要把一元 `-` 插在 `.` 和 `*` 之间，需要把 `.` 的优先级上移二。一般的规则是：以奇数优先级为基准，如果运算符是二元的，就为结合性再加一。对一元负号来说这无所谓，用 `5` 或 `6` 都可以，但坚持用奇数更一致。
]

把它插入 `expr_bp`，就得到：

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S {
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            todo!()
        }
        t => panic!("bad token: {:?}", t),
    };
    ...
}
```

现在，我们只有 `r_bp`，没有 `l_bp`，那就从主循环中复制粘贴一半代码？别忘了，递归调用用的是 `r_bp`。

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S {
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            let rhs = expr_bp(lexer, r_bp);
            S::Cons(op, vec![rhs])
        }
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        let (l_bp, r_bp) = infix_binding_power(op);
        if l_bp < min_bp {
            break;
        }

        lexer.next();
        let rhs = expr_bp(lexer, r_bp);

        lhs = S::Cons(op, vec![lhs, rhs]);
    }

    lhs
}

#[test]
fn tests() {
    ...

    let s = expr("--1 * 2");
    assert_eq!(s.to_string(), "(* (- (- 1)) 2)");

    let s = expr("--f . g");
    assert_eq!(s.to_string(), "(- (- (. f g)))");
}
```

有趣的是，这种纯机械的、由类型驱动的变换竟然可行。当然，也可以推理它为什么可行。论证是一样的：消费了前缀运算符之后，操作数由结合得更紧的运算符构成，而我们恰好有一个函数，能分析比指定结合力更紧的表达式。

好吧，事情越来越傻了。既然对前缀运算符用 `((), u8)`“就是管用”，那 `(u8, ())` 能处理后缀运算符吗？我们来为阶乘加上 `!`。它应当比 `-` 结合得更紧，因为 `-(92!)` 显然比 `(-92)!` 更有用。于是，老一套：新的优先级函数，上移 `.` 的优先级（在 Pratt 语法分析器中，这一点#emph[的确]烦人），复制粘贴代码……

```rust
let (l_bp, ()) = postfix_binding_power(op);
if l_bp < min_bp {
    break;
}

let (l_bp, r_bp) = infix_binding_power(op);
if l_bp < min_bp {
    break;
}
```

等等，这里不对劲。分析完前缀表达式之后，看到的可能是后缀运算符，也可能是中缀运算符。可是遇到不认识的运算符我们就放弃了，这行不通……所以，让 `postfix_binding_power` 返回 option，以应对运算符不是后缀的情形：

#listing(highlight: "19-27,50-56")[
```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S {
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            let rhs = expr_bp(lexer, r_bp);
            S::Cons(op, vec![rhs])
        }
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        if let Some((l_bp, ())) = postfix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            lhs = S::Cons(op, vec![lhs]);
            continue;
        }

        let (l_bp, r_bp) = infix_binding_power(op);
        if l_bp < min_bp {
            break;
        }

        lexer.next();
        let rhs = expr_bp(lexer, r_bp);

        lhs = S::Cons(op, vec![lhs, rhs]);
    }

    lhs
}

fn prefix_binding_power(op: char) -> ((), u8) {
    match op {
        '+' | '-' => ((), 5),
        _ => panic!("bad op: {:?}", op),
    }
}

fn postfix_binding_power(op: char) -> Option<(u8, ())> {
    let res = match op {
        '!' => (7, ()),
        _ => return None,
    };
    Some(res)
}

fn infix_binding_power(op: char) -> (u8, u8) {
    match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        '.' => (10, 9),
        _ => panic!("bad op: {:?}"),
    }
}

#[test]
fn tests() {
    let s = expr("-9!");
    assert_eq!(s.to_string(), "(- (! 9))");

    let s = expr("f . g !");
    assert_eq!(s.to_string(), "(! (. f g))");
}
```
]

有趣的是，新旧测试都通过了。

现在，可以加入一种新的表达式：带括号的表达式。其实并不难，本可以一开始就做，但放在这里处理更合理，稍后你就会明白为什么。括号只是一种基本表达式，处理方式与原子类似：

```rust
let mut lhs = match lexer.next() {
    Token::Atom(it) => S::Atom(it),
    Token::Op('(') => {
        let lhs = expr_bp(lexer, 0);
        assert_eq!(lexer.next(), Token::Op(')'));
        lhs
    }
    Token::Op(op) => {
        let ((), r_bp) = prefix_binding_power(op);
        let rhs = expr_bp(lexer, r_bp);
        S::Cons(op, vec![rhs])
    }
    t => panic!("bad token: {:?}", t),
};
```

可惜，下面的测试失败了：

```rust
let s = expr("(((0)))");
assert_eq!(s.to_string(), "0");
```

panic 来自后面的循环：我们唯一的终止条件是到达 eof，而 `)` 肯定不是 eof。最简单的修正办法，是让 `infix_binding_power` 对不认识的运算符返回 `None`。这样，它又变得与 `postfix_binding_power` 相似了！

#listing(highlight: "4-8,34-44,67-75")[
```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S {
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op('(') => {
            let lhs = expr_bp(lexer, 0);
            assert_eq!(lexer.next(), Token::Op(')'));
            lhs
        }
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            let rhs = expr_bp(lexer, r_bp);
            S::Cons(op, vec![rhs])
        }
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        if let Some((l_bp, ())) = postfix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            lhs = S::Cons(op, vec![lhs]);
            continue;
        }

        if let Some((l_bp, r_bp)) = infix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }

            lexer.next();
            let rhs = expr_bp(lexer, r_bp);

            lhs = S::Cons(op, vec![lhs, rhs]);
            continue;
        }

        break;
    }

    lhs
}

fn prefix_binding_power(op: char) -> ((), u8) {
    match op {
        '+' | '-' => ((), 5),
        _ => panic!("bad op: {:?}", op),
    }
}

fn postfix_binding_power(op: char) -> Option<(u8, ())> {
    let res = match op {
        '!' => (7, ()),
        _ => return None,
    };
    Some(res)
}

fn infix_binding_power(op: char) -> Option<(u8, u8)> {
    let res = match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        '.' => (10, 9),
        _ => return None,
    };
    Some(res)
}
```
]

现在，来加入数组下标运算符：`a[i]`。它算是什么缀？环缀？如果只是 `a[]`，那显然是后缀。如果只是 `[i]`，那就与括号完全一样。而这正是关键：`i` 部分其实并不参与整个结合力的游戏，因为它的边界没有歧义。那就这样做：

#listing(highlight: "30-36")[
```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S {
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op('(') => {
            let lhs = expr_bp(lexer, 0);
            assert_eq!(lexer.next(), Token::Op(')'));
            lhs
        }
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            let rhs = expr_bp(lexer, r_bp);
            S::Cons(op, vec![rhs])
        }
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        if let Some((l_bp, ())) = postfix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            lhs = if op == '[' {
                let rhs = expr_bp(lexer, 0);
                assert_eq!(lexer.next(), Token::Op(']'));
                S::Cons(op, vec![lhs, rhs])
            } else {
                S::Cons(op, vec![lhs])
            };
            continue;
        }

        if let Some((l_bp, r_bp)) = infix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }

            lexer.next();
            let rhs = expr_bp(lexer, r_bp);

            lhs = S::Cons(op, vec![lhs, rhs]);
            continue;
        }

        break;
    }

    lhs
}

fn prefix_binding_power(op: char) -> ((), u8) {
    match op {
        '+' | '-' => ((), 5),
        _ => panic!("bad op: {:?}", op),
    }
}

fn postfix_binding_power(op: char) -> Option<(u8, ())> {
    let res = match op {
        '!' | '[' => (7, ()), <1>
        _ => return None,
    };
    Some(res)
}

fn infix_binding_power(op: char) -> Option<(u8, u8)> {
    let res = match op {
        '+' | '-' => (1, 2),
        '*' | '/' => (3, 4),
        '.' => (10, 9),
        _ => return None,
    };
    Some(res)
}

#[test]
fn tests() {
    ...

    let s = expr("x[0][1]");
    assert_eq!(s.to_string(), "([ ([ x 0) 1)");
}

```
]

#callouts[
+ 注意，`!` 与 `[` 用了相同的优先级。一般说来，为了保证算法正确，作决定时优先级绝不能相等，这一点很重要。否则，就可能陷入为结合性作微调之前的那种局面，有两个同样好的归约候选。不过，我们只拿右 `bp` 与左 `bp` 比较！所以，两个后缀运算符的优先级相同没有问题，因为它们都是右边的。
]

最后，是所有运算符的终极大魔王，可怕的三元运算符：

```
c ? e1 : e2
```

它是……到处都是缀的运算符？让我们把三元运算符的语法稍微改一改：

```
c [ e1 ] e2
```

再回想一下，`a[i]` 原来是后缀运算符 + 括号……所以，没错，`?` 和 `:` 其实是一对古怪的括号！那就这样处理它吧！那么，优先级和结合性呢？在这里，结合性究竟是什么意思？

```
a ? b : c ? d : e
```

要弄清楚，只要把括号部分压扁：

```
a ?: c ?: e
```

它可以分析为

```
(a ?: c) ?: e
```

或者

```rust
a ?: (c ?: e)
```

哪一种更有用？对于这样的 `?` 链：

```
a ? b :
c ? d :
e
```

右结合的读法更有用。就优先级而言，三元运算符的优先级很低。在 C 中，只有 `=` 和 `,` 的优先级更低。顺便，我们也加入 C 风格的右结合的 `=`。

这就是我们最完整、最完美的简单 Pratt 语法分析器：

```rust
use std::{fmt, io::BufRead};

enum S {
    Atom(char),
    Cons(char, Vec<S>),
}

impl fmt::Display for S {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            S::Atom(i) => write!(f, "{}", i),
            S::Cons(head, rest) => {
                write!(f, "({}", head)?;
                for s in rest {
                    write!(f, " {}", s)?
                }
                write!(f, ")")
            }
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Token {
    Atom(char),
    Op(char),
    Eof,
}

struct Lexer {
    tokens: Vec<Token>,
}

impl Lexer {
    fn new(input: &str) -> Lexer {
        let mut tokens = input
            .chars()
            .filter(|it| !it.is_ascii_whitespace())
            .map(|c| match c {
                '0'..='9'
                | 'a'..='z' | 'A'..='Z' => Token::Atom(c),
                _ => Token::Op(c),
            })
            .collect::<Vec<_>>();
        tokens.reverse();
        Lexer { tokens }
    }

    fn next(&mut self) -> Token {
        self.tokens.pop().unwrap_or(Token::Eof)
    }
    fn peek(&mut self) -> Token {
        self.tokens.last().copied().unwrap_or(Token::Eof)
    }
}

fn expr(input: &str) -> S {
    let mut lexer = Lexer::new(input);
    expr_bp(&mut lexer, 0)
}

fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> S {
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op('(') => {
            let lhs = expr_bp(lexer, 0);
            assert_eq!(lexer.next(), Token::Op(')'));
            lhs
        }
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            let rhs = expr_bp(lexer, r_bp);
            S::Cons(op, vec![rhs])
        }
        t => panic!("bad token: {:?}", t),
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        if let Some((l_bp, ())) = postfix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            lhs = if op == '[' {
                let rhs = expr_bp(lexer, 0);
                assert_eq!(lexer.next(), Token::Op(']'));
                S::Cons(op, vec![lhs, rhs])
            } else {
                S::Cons(op, vec![lhs])
            };
            continue;
        }

        if let Some((l_bp, r_bp)) = infix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            lhs = if op == '?' {
                let mhs = expr_bp(lexer, 0);
                assert_eq!(lexer.next(), Token::Op(':'));
                let rhs = expr_bp(lexer, r_bp);
                S::Cons(op, vec![lhs, mhs, rhs])
            } else {
                let rhs = expr_bp(lexer, r_bp);
                S::Cons(op, vec![lhs, rhs])
            };
            continue;
        }

        break;
    }

    lhs
}

fn prefix_binding_power(op: char) -> ((), u8) {
    match op {
        '+' | '-' => ((), 9),
        _ => panic!("bad op: {:?}", op),
    }
}

fn postfix_binding_power(op: char) -> Option<(u8, ())> {
    let res = match op {
        '!' => (11, ()),
        '[' => (11, ()),
        _ => return None,
    };
    Some(res)
}

fn infix_binding_power(op: char) -> Option<(u8, u8)> {
    let res = match op {
        '=' => (2, 1),
        '?' => (4, 3),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '.' => (14, 13),
        _ => return None,
    };
    Some(res)
}

#[test]
fn tests() {
    let s = expr("1");
    assert_eq!(s.to_string(), "1");

    let s = expr("1 + 2 * 3");
    assert_eq!(s.to_string(), "(+ 1 (* 2 3))");

    let s = expr("a + b * c * d + e");
    assert_eq!(s.to_string(), "(+ (+ a (* (* b c) d)) e)");

    let s = expr("f . g . h");
    assert_eq!(s.to_string(), "(. f (. g h))");

    let s = expr(" 1 + 2 + f . g . h * 3 * 4");
    assert_eq!(
        s.to_string(),
        "(+ (+ 1 2) (* (* (. f (. g h)) 3) 4))",
    );

    let s = expr("--1 * 2");
    assert_eq!(s.to_string(), "(* (- (- 1)) 2)");

    let s = expr("--f . g");
    assert_eq!(s.to_string(), "(- (- (. f g)))");

    let s = expr("-9!");
    assert_eq!(s.to_string(), "(- (! 9))");

    let s = expr("f . g !");
    assert_eq!(s.to_string(), "(! (. f g))");

    let s = expr("(((0)))");
    assert_eq!(s.to_string(), "0");

    let s = expr("x[0][1]");
    assert_eq!(s.to_string(), "([ ([ x 0) 1)");

    let s = expr(
        "a ? b :
         c ? d
         : e",
    );
    assert_eq!(s.to_string(), "(? a b (? c d e))");

    let s = expr("a = 0 ? b : c = d");
    assert_eq!(s.to_string(), "(= a (= (? 0 b c) d))")
}

fn main() {
    for line in std::io::stdin().lock().lines() {
        let line = line.unwrap();
        let s = expr(&line);
        println!("{}", s)
    }
}
```

代码也可以在#link("https://github.com/matklad/minipratt")[这个仓库]中找到，Eof :-)
