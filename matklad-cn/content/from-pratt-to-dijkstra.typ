#import "../common.typ": *

= 从 Pratt 到 Dijkstra <matklad-from-pratt-to-dijkstra>

#note[原文：#link("https://matklad.github.io/2020/04/15/from-pratt-to-dijkstra.html")[From Pratt to Dijkstra]，2020 年 4 月 15 日发布。]

本文是关于 Pratt 语法分析的#link("https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing")[前一篇文章]的续篇。在这里，我们要研究自顶向下的运算符优先级分析（即 Pratt 语法分析）与更著名的调度场（shunting yard）算法之间的关系。剧透：它们是同一个算法，区别在于实现风格，是用递归（Pratt），还是用手工维护的栈（Dijkstra）。

与前一篇教学文章不同，这一篇将是一堆枯燥得让人受不了的技术细节：我们只是慢慢地、机械地一路重构，直到胜利。具体说来，

+ 首先重构 Pratt 语法分析器，把控制流的变化减到最少。
+ 然后，在得到只有一个 `return`、只有一次递归调用的代码之后，用显式的栈取代递归。
+ 最后，理顺迭代版本的控制流。
+ 这时，我们就有了货真价实的调度场算法。

为了进一步揭示两者的联系，我们还会验证，最初的递归表述与迭代表述以相同的次序产生语法节点。

说真的，本文最激动人心的就是结论，而你已经知道了 :)

== 起点

上一次，我们最后得到了下面的代码：

```rust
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
```

首先，为了不完全淹没在琐碎的细节中，我们把它简化，去掉对下标运算符 `[]` 和三元运算符 `?:` 的支持。保留括号、左结合与右结合的运算符，以及一元负号（在调度场算法中处理起来有点棘手）。所以，这就是我们的起点：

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
```

我喜欢这段代码的一点是，它把所有的特殊情形和控制流都坦率地摆在面前。这是一段“不知羞耻地变绿”（shameless green）的代码！不过，前缀、中缀和后缀运算符之间显然有一堆重复。第一步，就是把控制流简化到其核心。

== 最小化

首先，合并后缀和中缀的情形，因为它们几乎相同。想法是把 `!` 的优先级从 `(11, ())` 改为 `(11, 100)`，其中 `100` 是一个特殊的、极强的优先级，表示这个“二元”运算符的右侧为空。我们现在处理得相当粗糙，不过等重构完其余部分，这些 hack 都会消失。

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    if min_bp == 100 {
        return None;
    }
    let mut lhs = match lexer.next() {
        Token::Atom(it) => S::Atom(it),
        Token::Op('(') => {
            let lhs = expr_bp(lexer, 0).unwrap();
            assert_eq!(lexer.next(), Token::Op(')'));
            lhs
        }
        Token::Op(op) => {
            let ((), r_bp) = prefix_binding_power(op);
            let rhs = expr_bp(lexer, r_bp).unwrap();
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

        if let Some((l_bp, r_bp)) = infix_binding_power(op) {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            let rhs = expr_bp(lexer, r_bp);
            let mut args = Vec::new();
            args.push(lhs);
            args.extend(rhs);
            lhs = S::Cons(op, args);
            continue;
        }

        break;
    }

    Some(lhs)
}
```

没错，我们就是检查硬编码的常量 `100`，并到处使用一堆 unwrap。但代码已经变小了。

对前缀运算符也如法炮制。需要把对它们的处理移到循环中，还需要把 `lhs` 变成可选的，而这现在已不成问题，因为整个函数返回的就是 `Option`。可喜的是，这样就能去掉 `if 100` 这个疣子。比较麻烦的是处理优先级：负号的结合力取决于它处在中缀位置还是前缀位置。我们的解决办法，就是给 `binding_power` 函数加上一个 `prefix: bool` 参数。

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    let mut lhs = match lexer.peek() {
        Token::Atom(it) => {
            lexer.next();
            Some(S::Atom(it))
        }
        Token::Op('(') => {
            lexer.next();
            let lhs = expr_bp(lexer, 0).unwrap();
            assert_eq!(lexer.next(), Token::Op(')'));
            Some(lhs)
        }
        _ => None,
    };

    loop {
        let op = match lexer.peek() {
            Token::Eof => break,
            Token::Op(op) => op,
            t => panic!("bad token: {:?}", t),
        };

        if let Some((l_bp, r_bp)) =
            binding_power(op, lhs.is_none())
        {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            let rhs = expr_bp(lexer, r_bp);
            let mut args = Vec::new();
            args.extend(lhs);
            args.extend(rhs);
            lhs = Some(S::Cons(op, args));
            continue;
        }

        break;
    }

    lhs
}

fn binding_power(op: char, prefix: bool) -> Option<(u8, u8)> {
    let res = match op {
        '=' => (2, 1),
        '+' | '-' if prefix => (99, 9),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '!' => (11, 100),
        '.' => (14, 13),
        _ => return None,
    };
    Some(res)
}
```

细心的读者可能已经注意到，这里“没有操作数”的情形用的是 `99` 而不是 `100`。眼下这还不重要，但到下一步就重要了。

我们已经统一了前缀、中缀和后缀运算符。合乎逻辑的下一步，是把原子当作零元运算符！也就是说，把 `92` 分析成 S 表达式 `(92)`，其 `lhs` 和 `rhs` 都是 `None`。为此，使用结合力 `(99, 100)`。到了这个阶段，就可以不再区分原子词法单元和运算符词法单元，让词法分析器直接返回底层的 `char`。我们还要去掉 `S::Atom`，于是得到这个较大的改动：

```rust
enum S {
    Cons(char, Vec<S>),
}

impl fmt::Display for S {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            S::Cons(head, rest) => {
                if rest.is_empty() {
                    write!(f, "{}", head)
                } else {
                    write!(f, "({}", head)?;
                    for s in rest {
                        write!(f, " {}", s)?
                    }
                    write!(f, ")")
                }
            }
        }
    }
}

struct Lexer {
    tokens: Vec<char>,
}

impl Lexer {
    fn new(input: &str) -> Lexer {
        let mut tokens = input
            .chars()
            .filter(|it| !it.is_ascii_whitespace())
            .collect::<Vec<_>>();
        tokens.reverse();
        Lexer { tokens }
    }

    fn next(&mut self) -> Option<char> {
        self.tokens.pop()
    }
    fn peek(&mut self) -> Option<char> {
        self.tokens.last().copied()
    }
}

fn expr(input: &str) -> S {
    let mut lexer = Lexer::new(input);
    expr_bp(&mut lexer, 0).unwrap()
}

fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    let mut lhs = match lexer.peek() {
        Some('(') => {
            lexer.next();
            let lhs = expr_bp(lexer, 0).unwrap();
            assert_eq!(lexer.next(), Some(')'));
            Some(lhs)
        }
        _ => None,
    };

    loop {
        let token = match lexer.peek() {
            Some(token) => token,
            None => break,
        };

        if let Some((l_bp, r_bp)) =
            binding_power(token, lhs.is_none())
        {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            let rhs = expr_bp(lexer, r_bp);
            let mut args = Vec::new();
            args.extend(lhs);
            args.extend(rhs);
            lhs = Some(S::Cons(token, args));
            continue;
        }

        break;
    }

    lhs
}

fn binding_power(op: char, prefix: bool) -> Option<(u8, u8)> {
    let res = match op {
        '0'..='9' | 'a'..='z' | 'A'..='Z' => (99, 100),
        '=' => (2, 1),
        '+' | '-' if prefix => (99, 9),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '!' => (11, 100),
        '.' => (14, 13),
        _ => return None,
    };
    Some(res)
}
```

一元 `-` 的“假”结合力是 `99`，这一点到这个阶段就变得重要了。分析完 `1 - 2` 中的第一个常量后，`r_bp` 是 `100`，我们必须避免吃掉后面的减号。

主循环之外唯一剩下的是括号。可以用优先级 `(99, 0)` 来处理：在 `(` 之后，我们进入一个新的上下文，其中允许所有的运算符。

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    let mut lhs = None;

    loop {
        let token = match lexer.peek() {
            Some(token) => token,
            None => break,
        };

        if let Some((l_bp, r_bp)) =
            binding_power(token, lhs.is_none())
        {
            if l_bp < min_bp {
                break;
            }
            lexer.next();

            let rhs = expr_bp(lexer, r_bp);
            if token == '(' {
                assert_eq!(lexer.next(), Some(')'));
                lhs = rhs;
                continue;
            }

            let mut args = Vec::new();
            args.extend(lhs);
            args.extend(rhs);
            lhs = Some(S::Cons(token, args));
            continue;
        }

        break;
    }

    lhs
}

fn binding_power(op: char, prefix: bool) -> Option<(u8, u8)> {
    let res = match op {
        '0'..='9' | 'a'..='z' | 'A'..='Z' => (99, 100),
        '(' => (99, 0),
        '=' => (2, 1),
        '+' | '-' if prefix => (99, 9),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '!' => (11, 100),
        '.' => (14, 13),
        _ => return None,
    };
    Some(res)
}
```

或者，稍微清理一下控制流之后：

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    let mut lhs = None;

    loop {
        let token = match lexer.peek() {
            Some(token) => token,
            None => return lhs,
        };

        let r_bp = match binding_power(token, lhs.is_none()) {
            Some((l_bp, r_bp)) if min_bp <= l_bp => r_bp,
            _ => return lhs,
        };

        lexer.next();

        let rhs = expr_bp(lexer, r_bp);
        if token == '(' {
            assert_eq!(lexer.next(), Some(')'));
            lhs = rhs;
            continue;
        }

        let mut args = Vec::new();
        args.extend(lhs);
        args.extend(rhs);
        lhs = Some(S::Cons(token, args));
    }
}
```

它仍然看得出是 Pratt 语法分析，有其典型的形态：

```rust
fn parse_expr() {
    loop {
        ...
        parse_expr()
        ...
    }
}
```

接下来要做的，是机械地用手工维护的栈取代递归。

== 从递归到栈

这是一种通用的变换，而且（我认为）可以机械地完成。变换中值得注意的部分，是递归调用本身和返回。前面那些重构的根本目的，就是把递归调用减少到一处。那里还有两个 `return` 语句，所以把它们也压缩成一个：

```rust
fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    let mut lhs = None;

    loop {
        let token = lexer.peek();
        let (token, r_bp) =
            match binding_power(token, lhs.is_none()) {
                Some((t, (l_bp, r_bp))) if min_bp <= l_bp => {
                    (t, r_bp)
                }
                _ => return lhs,
            };

        lexer.next();

        let rhs = expr_bp(lexer, r_bp);
        if token == '(' {
            assert_eq!(lexer.next(), Some(')'));
            lhs = rhs;
            continue;
        }

        let mut args = Vec::new();
        args.extend(lhs);
        args.extend(rhs);
        lhs = Some(S::Cons(token, args));
    }
}

fn binding_power(
    op: Option<char>,
    prefix: bool,
) -> Option<(char, (u8, u8))> {
    let op = op?;
    let res = match op {
        '0'..='9' | 'a'..='z' | 'A'..='Z' => (99, 100),
        '(' => (99, 0),
        '=' => (2, 1),
        '+' | '-' if prefix => (99, 9),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '!' => (11, 100),
        '.' => (14, 13),
        _ => return None,
    };
    Some((op, res))
}
```

接下来，应当把跨递归调用仍然活跃的局部变量具体化为一个数据结构。如果有不止一处递归调用，还得把控制流也具体化为枚举，不过我们很有先见之明，已经只留下了一处递归调用。

那么，先引入 `Frame` 结构体，但暂时还不真正加上栈。

```rust
struct Frame {
    min_bp: u8,
    lhs: Option<S>,
    token: Option<char>,
}

fn expr_bp(lexer: &mut Lexer, min_bp: u8) -> Option<S> {
    let mut top = Frame {
        min_bp,
        lhs: None,
        token: None,
    };

    loop {
        let token = lexer.peek();
        let (token, r_bp) =
            match binding_power(token, top.lhs.is_none()) {
                Some((t, (l_bp, r_bp))) if top.min_bp <= l_bp => {
                    (t, r_bp)
                }
                _ => return top.lhs,
            };
        lexer.next();

        top.token = Some(token);
        let rhs = expr_bp(lexer, r_bp);
        if token == '(' {
            assert_eq!(lexer.next(), Some(')'));
            top.lhs = rhs;
            continue;
        }

        let mut args = Vec::new();
        args.extend(top.lhs);
        args.extend(rhs);
        top.lhs = Some(S::Cons(token, args));
    }
}
```

现在，加上 `stack: Vec<Frame>`。奇迹就在这里发生。我们仍保留局部变量 `top`：把栈表示为 `(T, Vec<T>)` 而不仅仅是 `Vec<T>`，可以在编译时保证它不为空。我们把递归调用 `expr_bp(lexer, r_bp)` 换成压栈。调用之后的所有操作都移到 `return` 的地方，而 `return` 本身则换成弹栈。

```rust
fn expr_bp(lexer: &mut Lexer) -> Option<S> {
    let mut top = Frame {
        min_bp: 0,
        lhs: None,
        token: None,
    };
    let mut stack = Vec::new();

    loop {
        let token = lexer.peek();
        let (token, r_bp) =
            match binding_power(token, top.lhs.is_none()) {
                Some((t, (l_bp, r_bp))) if top.min_bp <= l_bp => {
                    (t, r_bp)
                }
                _ => {
                    let res = top;
                    top = match stack.pop() {
                        Some(it) => it,
                        None => return res.lhs,
                    };

                    if res.token == Some('(') {
                        assert_eq!(lexer.next(), Some(')'));
                        top.lhs = res.lhs;
                        continue;
                    }

                    let mut args = Vec::new();
                    args.extend(top.lhs);
                    args.extend(res.lhs);
                    top.lhs =
                        Some(S::Cons(res.token.unwrap(), args));
                    continue;
                }
            };
        lexer.next();

        stack.push(top);
        top = Frame {
            min_bp: r_bp,
            lhs: None,
            token: Some(token),
        };
    }
}
```

瞧！递归不见了，测试也仍然通过！不过，让我们进一步清理一下。首先，把 `)` 更多地当作普通运算符来对待。它的正确结合力与 `(` 相反，是 `(0, 100)`：

```rust
fn expr_bp(lexer: &mut Lexer) -> Option<S> {
    let mut top = Frame {
        min_bp: 0,
        lhs: None,
        token: None,
    };
    let mut stack = Vec::new();

    loop {
        let token = lexer.peek();
        let (token, r_bp) =
            match binding_power(token, top.lhs.is_none()) {
                Some((t, (l_bp, r_bp))) if top.min_bp <= l_bp => {
                    (t, r_bp)
                }
                _ => {
                    let res = top;
                    top = match stack.pop() {
                        Some(it) => it,
                        None => return res.lhs,
                    };

                    let mut args = Vec::new();
                    args.extend(top.lhs);
                    args.extend(res.lhs);
                    top.lhs =
                        Some(S::Cons(res.token.unwrap(), args));
                    continue;
                }
            };
        lexer.next();
        if token == ')' {
            assert_eq!(top.token, Some('('));
            let res = top;
            top = stack.pop().unwrap();
            top.lhs = res.lhs;
            continue;
        }

        stack.push(top);
        top = Frame {
            min_bp: r_bp,
            lhs: None,
            token: Some(token),
        };
    }
}

fn binding_power(
    op: Option<char>,
    prefix: bool,
) -> Option<(char, (u8, u8))> {
    let op = op?;
    let res = match op {
        '0'..='9' | 'a'..='z' | 'A'..='Z' => (99, 100),
        '(' => (99, 0),
        ')' => (0, 100),
        '=' => (2, 1),
        '+' | '-' if prefix => (99, 9),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '!' => (11, 100),
        '.' => (14, 13),
        _ => return None,
    };
    Some((op, res))
}
```

最后，注意 `match` 内部的 `continue` 有点浪费：执行到它时，会再次 `peek` 同一个词法单元。所以，只重复执行 match，直到确定能够前进为止。这样，还可以把 `peek() / next()` 这一对换成单单一个 `next()`。

```rust
fn expr_bp(lexer: &mut Lexer) -> Option<S> {
    let mut top = Frame {
        min_bp: 0,
        lhs: None,
        token: None,
    };
    let mut stack = Vec::new();

    loop {
        let token = lexer.next();
        let (token, r_bp) = loop {
            match binding_power(token, top.lhs.is_none()) {
                Some((t, (l_bp, r_bp))) if top.min_bp <= l_bp => {
                    break (t, r_bp)
                }
                _ => {
                    let res = top;
                    top = match stack.pop() {
                        Some(it) => it,
                        None => return res.lhs,
                    };

                    let mut args = Vec::new();
                    args.extend(top.lhs);
                    args.extend(res.lhs);
                    top.lhs =
                        Some(S::Cons(res.token.unwrap(), args));
                }
            };
        };

        if token == ')' {
            assert_eq!(top.token, Some('('));
            let res = top;
            top = stack.pop().unwrap();
            top.lhs = res.lhs;
            continue;
        }

        stack.push(top);
        top = Frame {
            min_bp: r_bp,
            lhs: None,
            token: Some(token),
        };
    }
}
```

你猜怎么着？这就是调度场算法，有着#emph[它的]典型形态：

```rust
loop {
    let token = next_token();
    while stack.top.priority > token.priority {
        stack.pop()
    }
}
```

为了让这一点更有说服力，我们把从栈中弹出的词法单元打印出来，以验证不需要对树作任何额外的调整就能得到逆波兰记法，正如最初的算法描述那样：

```rust
use std::{fmt, io::BufRead};

enum S {
    Cons(char, Vec<S>),
}

impl fmt::Display for S {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            S::Cons(head, rest) => {
                if rest.is_empty() {
                    write!(f, "{}", head)
                } else {
                    write!(f, "({}", head)?;
                    for s in rest {
                        write!(f, " {}", s)?
                    }
                    write!(f, ")")
                }
            }
        }
    }
}

struct Lexer {
    tokens: Vec<char>,
}

impl Lexer {
    fn new(input: &str) -> Lexer {
        let mut tokens = input
            .chars()
            .filter(|it| !it.is_ascii_whitespace())
            .collect::<Vec<_>>();
        tokens.reverse();
        Lexer { tokens }
    }

    fn next(&mut self) -> Option<char> {
        self.tokens.pop()
    }
}

fn expr(input: &str) -> S {
    let mut lexer = Lexer::new(input);
    eprintln!("{}", input);
    let res = expr_bp(&mut lexer).unwrap();
    eprintln!("{}\n", res);
    res
}

struct Frame {
    min_bp: u8,
    lhs: Option<S>,
    token: Option<char>,
}

fn expr_bp(lexer: &mut Lexer) -> Option<S> {
    let mut top = Frame {
        min_bp: 0,
        lhs: None,
        token: None,
    };
    let mut stack = Vec::new();

    loop {
        let token = lexer.next();
        let (token, r_bp) = loop {
            match binding_power(token, top.lhs.is_none()) {
                Some((t, (l_bp, r_bp))) if top.min_bp <= l_bp =>{
                    break (t, r_bp)
                }
                _ => {
                    let res = top;
                    top = match stack.pop() {
                        Some(it) => it,
                        None => {
                            eprintln!();
                            return res.lhs;
                        }
                    };

                    let mut args = Vec::new();
                    args.extend(top.lhs);
                    args.extend(res.lhs);
                    let token = res.token.unwrap();
                    eprint!("{} ", token);
                    top.lhs = Some(S::Cons(token, args));
                }
            };
        };

        if token == ')' {
            assert_eq!(top.token, Some('('));
            let res = top;
            top = stack.pop().unwrap();
            top.lhs = res.lhs;
            continue;
        }

        stack.push(top);
        top = Frame {
            min_bp: r_bp,
            lhs: None,
            token: Some(token),
        };
    }
}

fn binding_power(
    op: Option<char>,
    prefix: bool,
) -> Option<(char, (u8, u8))> {
    let op = op?;
    let res = match op {
        '0'..='9' | 'a'..='z' | 'A'..='Z' => (99, 100),
        '(' => (99, 0),
        ')' => (0, 100),
        '=' => (2, 1),
        '+' | '-' if prefix => (99, 9),
        '+' | '-' => (5, 6),
        '*' | '/' => (7, 8),
        '!' => (11, 100),
        '.' => (14, 13),
        _ => return None,
    };
    Some((op, res))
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
        "(+ (+ 1 2) (* (* (. f (. g h)) 3) 4))"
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

    let s = expr("(1 + 2) * 3");
    assert_eq!(s.to_string(), "(* (+ 1 2) 3)");

    let s = expr("1 + (2 * 3)");
    assert_eq!(s.to_string(), "(+ 1 (* 2 3))");
}
```

```
1
1
1

1 + 2 * 3
1 2 3 * +
(+ 1 (* 2 3))

a + b * c * d + e
a b c * d * + e +
(+ (+ a (* (* b c) d)) e)

f . g . h
f g h . .
(. f (. g h))

 1 + 2 + f . g . h * 3 * 4
1 2 + f g h . . 3 * 4 * +
(+ (+ 1 2) (* (* (. f (. g h)) 3) 4))

--1 * 2
1 - - 2 *
(* (- (- 1)) 2)

--f . g
f g . - -
(- (- (. f g)))

-9!
9 ! -
(- (! 9))

f . g !
f g . !
(! (. f g))

(((0)))
0
0

(1 + 2) * 3
1 2 + 3 *
(* (+ 1 2) 3)

1 + (2 * 3)
1 2 3 * +
(+ 1 (* 2 3))
```

其实，用最初的递归表述也能做到这一点。在构造 `S` 节点的每一处放上 `print` 语句，就会以逆波兰记法打印出表达式，这证明递归算法所作的步骤与调度场算法相同，次序也相同。

证毕。

本文与前一篇文章的代码在这里：#link("https://github.com/matklad/minipratt")。
