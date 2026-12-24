#import "../common.typ": *

= TypeScript 用来写编译器出人意料地还不错 <matklad-typescript-is-surprisingly-ok-for-compilers>

#note[原文：#link("https://matklad.github.io/2023/08/17/typescript-is-surprisingly-ok-for-compilers.html")[TypeScript is Surprisingly OK for Compilers]，2023 年 8 月 17 日发布。]

在为类似编译器的东西选择实现语言时，历史上有两种主要的趋势。

对于更以语言为中心的任务，如形式规格说明，或者玩具性质的业余语言，OCaml 最合理。例如，见 #link("https://plzoo.andrej.com")[plzoo] 或 #link("https://github.com/WebAssembly/spec/tree/653938a88c6f40eb886d5980ca315136eb861d03/interpreter")[WebAssembly 参考解释器]。

对于以实现为中心、可用于生产的东西，往往选择 C++：LLVM、clang、v8、HotSpot 全都是 C++。

如今，Rust 是这幅图景中出色的新成员。它最直接地受到 ML 和 C++ 的影响，结合了两者的长处，甚至还带来了自己的新东西，如无缝的、安全的多线程。尽管如此，Rust 仍大大偏向于谱系中“可用于生产”的一侧。虽然它的某些方面，如“直接就能用”的构建系统，也有助于制作原型，但由于必须对数据的物理布局建模，仍要付出额外的复杂性税。开始用 Rust 构建编译器时，通常的建议是避免指针，使用下标。下标很棒！在大型代码库中，它们带来更大程度的解耦（附表可以留在相关的模块中）、更好的性能（下标是 `u32`，会推动你采用“数组的结构体”布局），以及更灵活的计算策略（下标更容易序列化，也更容易接入增量编译框架）。但它们确实使小规模编程烦人得多，对业余爱好者的鼓捣来说，这是致命的。

但 OCaml 很陈旧累赘！有更好的东西吗？今天，我意识到 TypeScript 其实可能还不错？考虑到这门语言的工作方式，这并不真的令人惊讶，但我以前从来没有想到过把 TypeScript 看作 ML 的等价物。

那么，让我们用 TS 写一个小小的、小小的类型检查器！

当然，从 #link("https://deno.land")[deno] 开始。详见#link("https://matklad.github.io/2023/02/12/a-love-letter-to-deno.html")[#emph[一封写给 Deno 的情书]]，但太长不看版是，deno 为 TypeScript 提供了开箱即用的体验。这是 OCaml 的痛点，而 Rust 在这方面比 OCaml 和 C++ 都做得好。但 deno 做得比 Rust 更好！它只是单个二进制文件，自带 lint 和格式化，没有编译步骤，还有内建的任务运行器和监视模式。对快速的程序设计语言理论 hack 来说，这是梦寐以求的配置！

然后还有 TypeScript 本身，它有足够灵活、而又不拘礼节的类型系统。

让我们从定义 AST 开始。由于是在 hack，我们不会费心把它做成对 IDE 友好的具体语法树，或者对增量友好的“只存储相对偏移”的树，而只是给 AST 节点标上在文件中的位置：

```ts
export interface Location {
  file: string;
  line: number;
  column: number;
}
```

即使在这里，也已经能看到 TypeScript 的高层性质：字符串就是 `string`，也不必考虑 `usize` 与 `u32`，因为数就是 `number`。

通常，把表达式定义为和类型。由于我们想给每个表达式标上位置，这种表示会略有不便，所以我们把东西稍微拆分一下：

```ts
export interface Expr {
    location: Location;
    kind: ExprKind;
}

export type ExprKind = ExprBool | ExprInt | ... ;
```

还有一件事：由于我们要的是快速的东西，会把推断出的类型直接存储在 AST 节点中。尽管如此，我们仍希望把原始的 AST 与经过类型检查的 AST 分开，所以这里要做的是，以它所存储的关联数据作为 `Expr` 的参数。刚刚分析好的表达式会用 `void` 作数据，而类型检查器会把它设为 `Type`。得到的是这样：

```ts
export interface Expr<T> {
  location: Location;
  data: T;
  kind: ExprKind<T>;
}

export type ExprKind<T> =
  | ExprBool<T>
  | ExprInt<T>
  | ExprBinary<T>
  | ExprControl<T>;
```

`ExprBinary` 的定义可以是这样的：

```ts
export interface ExprBinary<T> {
  op: BinaryOp;
  lhs: Expr<T>;
  rhs: Expr<T>;
}

export enum BinaryOp {
  Add, Sub, Mul, Div,
  Eq, Neq,
  Lt, Gt, Le, Ge,
}
```

注意，我没有为（例如）`AddExpr` 和 `SubExpr` 引入单独的类型：所有二元表达式的形状都相同，所以一个类型就够了！

但这里需要一点小小的调整。我们的 `Expr` 种类定义为联合类型。要对联合类型的值作匹配，需要一点运行时类型信息。然而，TypeScript 的核心性质之一，就是它不增加任何运行时行为。所以，如果想对表达式的种类作匹配（我们当然想！），就需要给编译器帮个忙，手工包含一点 RTTI。那就是 `tag` 字段：

#listing(highlight: "2")[
```ts
export interface ExprBinary<T> {
  tag: "binary";
  op: BinaryOp;
  lhs: Expr<T>;
  rhs: Expr<T>;
}
```
]

`tag: "binary"` 的意思是，`tag` 唯一可能的运行时值是字符串 `"binary"`。

与各种二元表达式类似，布尔字面量表达式和整数字面量表达式的形状#emph[几乎]相同。说几乎，是因为载荷（`boolean` 或 `number`）不同。TypeScript 允许我们简洁地对此作抽象：

```ts
export type ExprBool<T> = ExprLiteral<T, boolean, "bool">;
export type ExprInt<T> = ExprLiteral<T, number, "int">;

export interface ExprLiteral<T, V, Tag> {
  tag: Tag;
  value: V;
}
```

最后，对控制流表达式，目前只加入 `if`：

```ts
export type ExprControl<T> = ExprIf<T>;

export interface ExprIf<T> {
  tag: "if";
  cond: Expr<T>;
  then_branch: Expr<T>;
  else_branch: Expr<T>;
}
```

ast 的定义到此结束！接着来看类型推断！从类型开始：

```ts
type Type = TypeBool | TypeInt;

interface TypeBool {
  tag: "Bool";
}
const TypeBool: TypeBool = { tag: "Bool" };

interface TypeInt {
  tag: "Int";
}
const TypeInt: TypeInt = { tag: "Int" };
```

我们的类型非常简单，本来可以用 #display[`type Type = "Int" | "Bool"`，]但让我们做得更有企业风范一些！我们为整数类型和布尔类型定义单独的类型。由于这些类型是单例，还提供了规范的定义。这里又是一个 TypeScript 特有的现象。由于 TypeScript 完全抹去类型，与类型有关的一切都居于单独的命名空间。所以，类型和值可以共用同一个名字。我们正是用这一点来定义单例的！

最后，可以利用以关联数据为参数的表达式，写出如下的签名：

```ts
function infer_types(expr: ast.Expr<void>): ast.Expr<Type>
```

正如罐头标签上所写，`inter_types` 把 `Type` 信息填入 void！让我们来填充细节！

```ts
function infer_types(expr: ast.Expr<void>): ast.Expr<Type> {
  switch (expr.kind.tag) {
    cas
  }
}
```

如果这时按下 Enter，编辑器会补全成：

```ts
function infer_types(expr: ast.Expr<void>): ast.Expr<Type> {
  switch (expr.kind.tag) {
    case "bool":
    case "int":
    case "binary":
    case "if":
  }
}
```

不过有一个问题。我们在这里真正想写的，是像 #display[`const inferred_type = switch(..)`] 这样的东西，但在 TypeScript 中，`switch` 是语句，不是表达式。那就来定义一个泛型访问者！

```ts
export type Visitor<T, R> = {
  bool(kind: ExprBool<T>): R;
  int(kind: ExprInt<T>): R;
  binary(kind: ExprBinary<T>): R;
  if(kind: ExprIf<T>): R;
};

export function visit<T, R>(
  expr: Expr<T>,
  v: Visitor<T, R>,
): R {
  switch (expr.kind.tag) {
    case "bool": return v.bool(expr.kind);
    case "int": return v.int(expr.kind);
    case "binary": return v.binary(expr.kind);
    case "if": return v.if(expr.kind);
  }
}
```

有了 `visit`，就可以顺手地对表达式作匹配：

```ts
function infer_types(expr: ast.Expr<void>): ast.Expr<Type> {
  const ty = visit(expr, {
    bool: () => TypeBool,
    int: () => TypeInt,
    binary: (kind: ast.ExprBinary<void>) => result_type(kind.op),
    if: (kind: ast.ExprIf<void>) {
      ...
    },
  });
  ...
}

function result_type(op: ast.BinaryOp): Type {
  switch (op) { // 有点啰嗦，但会自动补全！
    case ast.BinaryOp.Add: case ast.BinaryOp.Sub:
    case ast.BinaryOp.Mul: case ast.BinaryOp.Div:
      return TypeInt

    case ast.BinaryOp.Eq: case ast.BinaryOp.Neq:
      return TypeBool

    case ast.BinaryOp.Lt: case ast.BinaryOp.Gt:
    case ast.BinaryOp.Le: case ast.BinaryOp.Ge:
      return TypeBool
  }
}
```

在继续之前，让我们稍微推广一下这个访问模式！回想一下，我们的表达式以关联数据的类型为参数，而类型检查器形状的变换，本质上是 #display[`Expr<U> -> Expr<V>`] 的变换。

让我们把它变成泛型的！

```ts
export function transform<U, V>(expr: Expr<U>, v: Visitor<V, V>): Expr<V> {
```

transform 通过应用访问者 `f`，把携带 `T` 的表达式映射为携带 `V` 的表达式。重要的是，它是 `Visitor<V, V>`，而不是 `Visitor<U, V>`。这违反直觉，但是正确的：我们自底向上地运行变换，先变换叶节点。所以，等到访问内部节点时，所有子表达式都已经变换过了！

`transform` 的主体很啰嗦，但很规整、方正，会自动补全自己：

```ts
export function transform<U, V>(expr: Expr<U>, v: Visitor<V, V>): Expr<V> {
  switch (expr.kind.tag) {
    case "bool":
      return {
        location: expr.location,
        data: v.bool(expr.kind),
        kind: expr.kind, <1>
      };
    case "int":
      return {
        location: expr.location,
        data: v.int(expr.kind),
        kind: expr.kind,
      };
    case "binary": {
      const kind: ExprBinary<V> = { <2>
        tag: "binary",
        op: expr.kind.op,
        lhs: transform(expr.kind.lhs, v),
        rhs: transform(expr.kind.rhs, v),
      };
      return {
        location: expr.location,
        data: v.binary(kind), <2>
        kind: kind,
      };
    }
    case "if": {
      const kind: ExprIf<V> = {
        tag: "if",
        cond: transform(expr.kind.cond, v),
        then_branch: transform(expr.kind.then_branch, v),
        else_branch: transform(expr.kind.else_branch, v),
      };
      return {
        location: expr.location,
        data: v.if(kind),
        kind: kind,
      };
    }
  }
}
```

#callouts[
+ 注意，这里的 `expr.kind` 既是 `Expr<U>` 又是 `Expr<V>`：字面量不依赖于这个类型参数，而 TypeScript 足够聪明，能看出这一点，不需要我们手工以不同的类型重新组装同一个值。
+ `Visitor<V, V>` 的魔法就发生在这里。
]

不过，这里的代码相当规整！所以到了这时，我们也许会想起 TypeScript 其实是动态类型的语言，可以用 `Object.keys` 写出泛型的遍历，#emph[同时保留静态的函数签名]。我不认为在这里需要这样做，但知道可以这样做，让人安心！

#emph[现在]，实现类型推断应当轻而易举！不过，我们需要某种方式来产生类型错误。用 TypeScript，以副作用把错误积累到数组中会很简单，但让我们把类型错误真正地表示为一种特定类型的实例，即 `TypeError`（有意的双关）：

```ts
type Type = TypeBool | TypeInt | TypeError;

interface TypeError {
  tag: "Error";
  location: ast.Location;
  message: string;
}
```

要检查 if 和二元表达式，还需要比较类型的工具函数：

```ts
function type_equal(lhs: Type, rhs: Type): boolean {
  if (lhs.tag == "Error" || rhs.tag == "Error") return true;
  return lhs.tag == rhs.tag;
}
```

我们使 `Error` 类型等于其他任何类型，以防止连锁的失败。有了所有这些机制，类型检查器终于成了：

```ts
function infer_types(expr: ast.Expr<void>): ast.Expr<Type> {
  return ast.transform(expr, {
    bool: (): Type => TypeBool,
    int: (): Type => TypeInt,

    binary: (kind: ast.ExprBinary<Type>, location: ast.Location): Type => {
      if (!type_equal(kind.lhs.data, kind.rhs.data)) {
        return {
          tag: "Error",
          location,
          message: "binary expression operands have different types",
        };
      }
      return result_type(kind.op);
    },

    if: (kind: ast.ExprIf<Type>, location: ast.Location): Type => {
      if (!type_equal(kind.cond.data, TypeBool)) {
        return {
          tag: "Error",
          location,
          message: "if condition is not a boolean",
        };
      }
      if (!type_equal(kind.then_branch.data, kind.else_branch.data)) {
        return {
          tag: "Error",
          location,
          message: "if branches have different types",
        };
      }
      return kind.then_branch.data;
    },
  });
}

function result_type(op: ast.BinaryOp): Type {
    ...
}
```

细心的读者会注意到，我们的访问者函数现在多接受一个 `ast.Location` 参数。TypeScript 允许只在需要的情形下使用这个参数，从而减少了啰嗦。

今天就到这里！最终的结果相当整洁。要写到这一步，需要敲一些键盘，但 TypeScript 的自动补全确实有帮助！更重要的是，几乎没有与语言搏斗，而且结果感觉相当自然，直接对应于问题的形状。

我对结论还不完全确定，但我想，我会用 TypeScript 作为各种小型语言 hack 的首选工具。由于三个方面的汇合，它的生产力出人意料地高：

- deno 是完美的脚本运行时！小巧、封闭、强大，并为高效的开发流程作了优化。
- TypeScript 的工具非常棒：IDE 很有帮助，生产力高（而 deno 确保它也不需要任何配置）
- 这门语言在运行时和编译时都很强大。在类型上可以玩得相当花哨，但如果需要非常高阶的代码，也可以直接逃到动态的世界。

#divider

开玩笑的，这里还有一件可爱的东西。假设我们想要大量的语法糖，还想要类型安全的脱糖。为此可以稍微调整一下我们的设置：不再让 `Expr` 和 `ExprKind` 以关联数据为参数，而是循环地让 `Expr` 以整个 `ExprKind` 为参数，反之亦然：

```ts
interface Expr<K> {
  location: Location,
  kind: K,
}

interface ExprBinary<E> {
  op: BinaryOp,
  lhs: E,
  rhs: E,
}
```

这样就能以类型安全的方式来表达脱糖！

```ts
// 基本的、原始的表达式。
type ExprKindCore<E> =
    ExprInt<E> | ExprBinary<E> | ExprIf<E>

// 本身是原始表达式，
// 或者可以脱糖为原始表达式的表达式。
type ExprKindSugar<E> = ExprKindCore<E>
    | ExprCond<E> | ExprUnless<E>

type ExprCore = Expr<ExprKindCore<ExprCore>>;
type ExprSugar = Expr<ExprKindSugar<ExprSugar>>;

// 脱糖的原理是缩减表达式种类的集合。
function desugar(expr: ExprSugar): ExprCore

// 一步脱糖接受一个（可能是糖的）表达式，
// 其子表达式都已经脱糖，
// 并产生等价的核心表达式。
function desugar_one(
    expr: ExprKindSugar<ExprCore>,
): ExprKindCore<ExprCore>
```
