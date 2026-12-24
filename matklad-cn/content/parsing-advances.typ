#import "../common.typ": *

= 断言语法分析在推进 <matklad-parsing-advances>

#note[原文：#link("https://matklad.github.io/2025/12/28/parsing-advances.html")[Parsing Advances]，2025 年 12 月 28 日发布。]

我发现自己又在写一个玩具语法分析器，圣诞假期就是用来干这个的。它大致遵循#link("https://matklad.github.io/2023/05/21/resilient-ll-parsing-tutorial.html")[#emph[有韧性的 LL 语法分析教程]]。这不是因为我需要韧性，主要是因为我觉得，产生语法树和一组诊断信息，比遇到第一个错误就放弃，更自然地适合这个问题。

这种做法的一个实际陷阱是无限循环/递归。韧性有时意味着#emph[不]消费词法单元，而如果在循环中或 Pratt 递归调用中这样做，就会得到恼人的、难以调试的错误：

```
running 1 test from ./src/corpus_test.ts
corpus ...Task test deno test --allow-read=./src/corpus --allow-write=./src/corpus "--" "--update"
Check src/corpus_test.ts

<--- Last few GCs --->
4,[26641:0x9d1574000]     7390 ms: Mark-Compact (reduce) 3924.9 (3927.3) -> 3924.9 (3926.3) MB, pooled: 0.0 MB, 1224.00 / 0.00 ms (+ 0.3 ms in 1 steps since start of marking, biggest step 0.3 ms, walltime since start of marking 1232 ms) (average mu = 0.200,[26641:0x9d1574000]     8804 ms: Mark-Compact (reduce) 4009.9 (4011.3) -> 4009.9 (4011.3) MB, pooled: 0.0 MB, 1294.67 / 0.00 ms (+ 0.2 ms in 1 steps since start of marking, biggest step 0.2 ms, walltime since start of marking 1302 ms) (average mu = 0.141,

#
# Fatal JavaScript out of memory: Ineffective mark-compacts near heap limit
#
==== C stack trace ===============================

    0   deno                                0x0000000102ce8404 v8::base::debug::StackTrace::StackTrace() + 24
    1   deno                                0x0000000102ceeb9c v8::platform::(anonymous namespace)::PrintStackTrace() + 24
    2   deno                                0x0000000102ce4094 v8::base::FatalOOM(v8::base::OOMType, char const*) + 68
    3   deno                                0x0000000102d3a7a8 v8::internal::V8::FatalProcessOutOfMemory(v8::internal::Isolate*, char const*, v8::OOMDetails const&) + 296
    4   deno                                0x0000000102f37378 v8::internal::Heap::stack() + 0
    5   deno                                0x0000000102f3581c v8::internal::Heap::CheckMemoryPressure() + 0
    6   deno                                0x0000000102ead4f8 v8::internal::StackGuard::HandleInterrupts(v8::internal::StackGuard::InterruptLevel) + 504
    7   deno                                0x000000010335fe44 v8::internal::Runtime_HandleNoHeapWritesInterrupts(int, unsigned long*, v8::internal::Isolate*) + 304
    8   deno                                0x00000001043887b4 Builtins_CEntry_Return1_ArgvOnStack_NoBuiltinExit + 84
    9   ???                                 0x0000000126997874 0x0 + 4942559348
    10  ???                                 0x000000012698a758 0x0 + 4942505816
...
```

举个具体的例子，也许会用这样的代码来对函数的参数列表作语法分析：

```ts
const result: ast.Expression[] = [];
p.expect("(");
while (!p.eof() && !p.at(")")) {
  result.push(expression(p));
  if (!p.at(")")) p.expect(",");
}
p.expect(")");
return result;
```

这里的隐式契约是，即使源代码中有错误，`expression` 也至少消费一个词法单元。如果有某个词法单元使 `expression` 什么也不消费就退出，代码就会永远循环下去，而你会需要用调试器来得到栈踪迹！

我传统上解决这个问题的方法，是结合两种技巧：

#emph[燃料：]语法分析器有 `fuel: Cell<u32>` 字段，连“只读的”向前看方法也会使它减少，而每当语法分析器消费一个词法单元时，就把它加满。燃料有助于使语法分析器比较干净地崩溃，不过崩溃处通常仍与有问题的函数隔着好几个栈帧。

第二种技巧是，在头脑中维护一张地图，记录哪些函数总是至少消费输入中的一个词法单元，哪些函数可能什么也不消费就退出。每当编写循环或递归调用时，就查阅这张地图，以确保至少调用一个会消费词法单元的函数。既难又容易出错！

嗯，我想自己今天想出了更好的办法！可以断言语法分析器在你预期它推进时确实推进了。#emph[较小的]好处是，如果语法分析器没有推进，就会立即得到错误。#emph[较大的]好处是，这些断言把关于推进函数的思维地图具体化到源代码中，所以不必再放在头脑中了！

事后看来，这似乎是显然的想法，但是，嗯，我写了不止一个语法分析器才想出来！

具体地说，我想出了下面的基本语法分析器 API：

```ts
class Parser {
  private tokens: ast.Token[];
  private index: number = 0;
  private advances: number[] = [];

  advance_push() {
    this.advances.push(this.index);
  }
  advance_pop() {
    const advance = this.advances.pop();
    assert(advance !== undefined);
    assert(advance < this.index);
  }
  advance_drop() {
    const advance = this.advances.pop();
    assert(advance !== undefined);
  }
}
```

而下面就是导致本文开头那个错误的、有 bug 的函数：

```ts
function expression_pratt(
  p: Parser,
  left: ast.TokenTag,
): ast.Expression {
  let lhs: ast.Expression = expression_delimited(p);

  while (p.at("(")) {
    lhs = expression_call(p, lhs);
  }

  while (true) {
    const right = p.token();
    if (expression_pratt_right_binds_tighter(left, right.tag)) {
      const rhs = expression_pratt(p, right.tag);
      lhs = {
        tag: "ExpressionBinary",
        location: right.location,
        operator: right.tag as ast.BinaryOperation,
        lhs,
        rhs,
      };
    } else {
      return lhs;
    }
  }
}
```

同一个函数，但带有关于推进的断言：

#listing(highlight: "12,24,27")[
```ts
function expression_pratt(
  p: Parser,
  left: ast.TokenTag,
): ast.Expression {
  let lhs: ast.Expression = expression_delimited(p);

  while (p.at("(")) {
    lhs = expression_call(p, lhs);
  }

  while (true) {
    p.advance_push();
    const right = p.token();
    if (expression_pratt_right_binds_tighter(left, right.tag)) {
      const rhs = expression_pratt(p, right.tag);
      lhs = {
        tag: "ExpressionBinary",
        location: right.location,
        operator: rhs.tag as ast.BinaryOperation,
        lhs,
        rhs,
      };
    } else {
      p.advance_drop();
      return lhs;
    }
    p.advance_pop();
  }
}
```
]

新的错误信息：

```
running 1 test from ./src/corpus_test.ts
corpus ... FAILED (11ms)

 ERRORS

corpus => ./src/corpus_test.ts:47:6
error: Error: assertion failed
  if (!condition) throw new Error("assertion failed");
                        ^
    at assert (./src/stdx.ts:2:25)
    at Parser.advance_pop (./src/parse.ts:132:5)
    at expression_pratt (./src/parse_grammar.ts:169:7)
    at expression (./src/parse_grammar.ts:143:10)
    at expression_block (./src/parse_grammar.ts:305:21)
    at declaration_fun (./src/parse_grammar.ts:73:7)
    at declaration (./src/parse_grammar.ts:25:12)
    at Module.file (./src/parse_grammar.ts:10:15)
    at Module.parse (./src/parse.ts:13:18)
    at ast_dump (./src/corpus_test.ts:85:22)
```

以及修正：

#listing(highlight: "5")[
```ts
  while (true) {
    p.advance_push();
    const right = p.token();
    if (expression_pratt_right_binds_tighter(left, right.tag)) {
      p.bump();
      const rhs = expression_pratt(p, right.tag);
      lhs = {
        tag: "ExpressionBinary",
        location: right.location,
        operator: rhs.tag as ast.BinaryOperation,
        lhs,
        rhs,
      };
    } else {
      p.advance_drop();
      return lhs;
    }
    p.advance_pop();
  }
```
]
