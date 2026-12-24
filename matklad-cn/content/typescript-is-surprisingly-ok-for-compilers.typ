#import "../common.typ": *

= TypeScript 用来写编译器出人意料地还不错 <matklad-typescript-is-surprisingly-ok-for-compilers>

#note[原文：#link("https://matklad.github.io/2023/08/17/typescript-is-surprisingly-ok-for-compilers.html")[TypeScript is Surprisingly OK for Compilers]，2023 年 8 月 17 日发布。]

要写编译器一类的东西，选择什么语言来实现？历史上主要有两种趋势。

如果更以语言为中心，如形式规格说明，或者业余的玩具语言，OCaml 最合适。例如 #link("https://plzoo.andrej.com")[plzoo] 或 #link("https://github.com/WebAssembly/spec/tree/653938a88c6f40eb886d5980ca315136eb861d03/interpreter")[WebAssembly 参考解释器]。

如果以实现为中心，要用于生产，往往选择 C++：LLVM、clang、v8、HotSpot 全都是 C++。

如今，又有了出色的新成员 Rust。它受 ML 和 C++ 的影响最直接，结合了两者的长处，甚至还带来了自己的新东西，如无缝的、安全的多线程。尽管如此，Rust 还是大大偏向“可用于生产”的一侧。虽然它的某些方面，如“直接就能用”的构建系统，也有助于制作原型，但由于必须对数据的物理布局建模，总得多交一份复杂性的税。用 Rust 写编译器，通常的建议是一开始就避免指针，使用下标。下标很棒！在大型代码库中，它们使解耦更彻底（附表可以留在相关的模块中），性能更好（下标是 `u32`，会推动你采用“数组的结构体”布局），计算策略也更灵活（下标更容易序列化，也更容易接入增量编译框架）。但编写小规模的程序时，它们确实烦人得多，而对业余爱好者来说，这一条就足以劝退。

但 OCaml 又老又累赘！有更好的东西吗？今天，我意识到 TypeScript 其实可能还不错？想想这门语言是怎样工作的，这并不令人惊讶，但我以前从来没有想到，可以把 TypeScript 当作 ML 来用。

那么，让我们用 TS 写一个小小、小小的类型检查器！

当然，从 #link("https://deno.land")[deno] 开始。详见#link("https://matklad.github.io/2023/02/12/a-love-letter-to-deno.html")[#emph[一封写给 Deno 的情书]]，但太长不看版是，用 deno 来写 TypeScript，开箱即用。这是 OCaml 的痛点，Rust 在这方面比 OCaml 和 C++ 都做得好，而 deno 比 Rust 做得更好！它只是一个二进制文件，自带 lint 和格式化，没有编译步骤，还有内建的任务运行器和监视模式。要快速摆弄程序设计语言理论，这是梦寐以求的配置！

还有 TypeScript 本身，它的类型系统足够灵活，又不繁文缛节。

让我们先定义 AST。既然是随手写着玩，就不费心把它做成对 IDE 友好的具体语法树，也不做成对增量友好的“只存储相对偏移”的树，只给 AST 节点标上在文件中的位置：

```ts
export interface Location {
  file: string;
  line: number;
  column: number;
}
```

即使在这里，也已经能看出 TypeScript 是高层语言：字符串就是 `string`，也不必考虑 `usize` 还是 `u32`，因为数就是 `number`。

通常，表达式会定义为和类型。但我们想给每个表达式标上位置，这样表示就不太方便，所以稍微拆分一下：

```ts
export interface Expr {
    location: Location;
    kind: ExprKind;
}

export type ExprKind = ExprBool | ExprInt | ... ;
```

还有一件事：既然图快，推断出的类型就直接存储在 AST 节点中。不过，原始的 AST 与经过类型检查的 AST，仍然要区分开来，所以 `Expr` 要带一个参数，就是它所存储的关联数据。刚刚分析好的表达式用 `void` 作数据，类型检查器再把它变成 `Type`。写出来是这样：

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

注意，我没有分别为（例如）`AddExpr` 和 `SubExpr` 引入类型：所有二元表达式的形状都相同，所以一个类型就够了！

但这里需要一点小小的调整。`Expr` 的种类定义为联合类型，要对它的值作匹配，就需要一点运行时类型信息。但 TypeScript 的核心性质之一，就是不增加任何运行时行为。所以，如果想对表达式的种类作匹配（当然想！），就得帮编译器一把，手工加上一点 RTTI，也就是 `tag` 字段：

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

`tag: "binary"` 的意思是，`tag` 在运行时的值只可能是字符串 `"binary"`。

与各种二元表达式类似，布尔字面量和整数字面量的形状#emph[几乎]相同。说几乎，是因为载荷（`boolean` 或 `number`）不同。在 TypeScript 中，可以干净利落地对此作抽象：

```ts
export type ExprBool<T> = ExprLiteral<T, boolean, "bool">;
export type ExprInt<T> = ExprLiteral<T, number, "int">;

export interface ExprLiteral<T, V, Tag> {
  tag: Tag;
  value: V;
}
```

最后，控制流表达式目前只加入 `if`：

```ts
export type ExprControl<T> = ExprIf<T>;

export interface ExprIf<T> {
  tag: "if";
  cond: Expr<T>;
  then_branch: Expr<T>;
  else_branch: Expr<T>;
}
```

ast 的定义到此结束！接着来看类型推断！先是类型：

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

我们的类型非常简单，本来写 #display[`type Type = "Int" | "Bool"`] 也行，但还是做得更有企业风范一些吧！整数和布尔各定义一个类型。这两个类型都是单例，所以还给出了规范的实例。这里又有一个 TypeScript 特有的现象：由于它会完全抹去类型，与类型有关的一切都处在单独的命名空间中，所以类型和值可以同名。单例正是这样定义的！

最后，既然表达式以关联数据为参数，就可以写出这样的签名：

```ts
function infer_types(expr: ast.Expr<void>): ast.Expr<Type>
```

正如字面所说，`inter_types` 把 `Type` 信息填入 void！让我们来补上细节！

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

不过有一个问题。这里真正想写的，是像 #display[`const inferred_type = switch(..)`] 这样的东西，但在 TypeScript 中，`switch` 是语句，不是表达式。那就来定义一个泛型的访问者！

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

有了 `visit`，对表达式作匹配就很顺手了：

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

在继续之前，让我们把这个访问模式稍微推广一下！回想一下，表达式以关联数据的类型为参数，而类型检查器一类的变换，本质上就是 #display[`Expr<U> -> Expr<V>`。]

让我们把它变成泛型的！

```ts
export function transform<U, V>(expr: Expr<U>, v: Visitor<V, V>): Expr<V> {
```

transform 应用访问者 `f`，把携带 `T` 的表达式映射为携带 `V` 的表达式。要注意，它是 `Visitor<V, V>`，而不是 `Visitor<U, V>`。这违反直觉，却是正确的：变换是自底向上的，先变换叶节点。所以，访问内部节点时，所有子表达式都已经变换过了！

`transform` 的主体很啰嗦，但很规整，方方正正，几乎可以靠自动补全来写完：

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
+ 注意，这里的 `expr.kind` 既是 `Expr<U>` 又是 `Expr<V>`：字面量不依赖于这个类型参数，而 TypeScript 足够聪明，能看出这一点，不需要我们手工把同一个值以不同的类型重新组装一遍。
+ `Visitor<V, V>` 的魔法就发生在这里。
]

不过，这里的代码相当规整！所以，到这时也许会想起，TypeScript 其实是动态类型的语言，可以用 `Object.keys` 写一个泛型的遍历，#emph[而函数的静态签名保持不变]。我认为这里不需要这样做，但知道可以这样做，心里踏实！

#emph[现在]，实现类型推断应当轻而易举！不过，还需要有办法报告类型错误。用 TypeScript，完全可以靠副作用把错误积累到数组中，但我们不妨把类型错误表示为某个特定类型的实例，即 `TypeError`（有意的双关）：

```ts
type Type = TypeBool | TypeInt | TypeError;

interface TypeError {
  tag: "Error";
  location: ast.Location;
  message: string;
}
```

要检查 if 和二元表达式，还需要一个比较类型的工具函数：

```ts
function type_equal(lhs: Type, rhs: Type): boolean {
  if (lhs.tag == "Error" || rhs.tag == "Error") return true;
  return lhs.tag == rhs.tag;
}
```

我们让 `Error` 类型等于其他任何类型，以防止连锁的报错。这些都准备好之后，类型检查器终于成形了：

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

细心的读者会注意到，访问者函数现在多了一个 `ast.Location` 参数。TypeScript 允许只在需要的地方写出这个参数，所以不太啰嗦。

今天就到这里！最终的结果相当整洁。写到这一步，需要敲不少键盘，但 TypeScript 的自动补全帮了大忙！更重要的是，几乎不用与语言搏斗，写出来的东西感觉很自然，直接对应于问题的形状。

结论我还不完全确定，但我想，以后要写各种小型的语言 hack，我会首选 TypeScript。它的生产力出人意料地高，是三个方面共同作用的结果：

- deno 是完美的脚本运行时！小巧、封闭、强大，处处为高效的开发流程着想。
- TypeScript 的工具非常棒：IDE 帮得上忙，效率高（而且有了 deno，连配置都不需要）
- 这门语言在运行时和编译时都很强大。类型可以玩得相当花哨，但如果需要非常高阶的代码，也可以直接逃到动态的世界。

#divider

开玩笑的，还有一件可爱的东西。假设我们想要大量的语法糖，还想要类型安全的脱糖。为此，可以稍微调整一下定义：`Expr` 和 `ExprKind` 不再以关联数据为参数，而是互相以对方为参数，`Expr` 以整个 `ExprKind` 为参数，反之亦然：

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

这样，脱糖就可以写得类型安全！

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
