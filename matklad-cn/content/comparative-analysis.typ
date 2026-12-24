#import "../common.typ": *

= 比较分析 <matklad-comparative-analysis>

#note[原文：#link("https://matklad.github.io/2023/09/13/comparative-analysis.html")[Comparative Analysis]，2023 年 9 月 13 日发布。]

大多数语言提供 6 个比较运算符：

```
<
<=
>
>=
=
!=
```

这也太多了！前一阵，我注意到自己涉及比较的代码往往难以理解，并隐藏着 bug。我想出了一些减少复杂性的经验法则，想分享一下。

核心的想法是规范化。`x < y` 和 `y > x` 的意思相同，而如果使用它们的频率大致相等，就需要花费额外的脑力，在头脑中把两个版本合并为单一的“x 微小，y 巨大”的概念。

#link("https://en.wikipedia.org/wiki/Number_line")[数轴]是比较的绝佳直觉和可视化。如果把东西从小到大排列，即 #display[`A B C D`，]就能得到次序的直观概念，而不需要使用比较运算符。你还接通了已有的直觉，即排序函数按升序排列数组。

所以，作为第一条经验法则：#display[#strong[强烈地偏好 `<` 和 `<=`，而不是 `>` 和 `>=`]]而且，使用比较时，要用数轴的直觉。

一些代码片段：

检查点是否在区间之内：

```zig
lo <= x and x <= hi
```

检查点是否在区间之外：

```zig
x < lo or hi < x
```

线段 `a` 在线段 `b` 之内：

```zig
b.start <= a.start and a.end <= b.end
```

线段 `a` 和 `b` 不相交（要么 `a` 在 `b` 的左边，要么 `a` 在 `b` 的右边）：

```zig
a.end < b.start or b.end < a.start
```

有序比较的一种特别常见的情形，是检查下标是否在数组的界限之内。在这里，数轴的法则与另一条重要的法则一起起作用：#display[#strong[以肯定的形式陈述不变式]]

下标的不变式写作 #display[`index < xs.len()`，]

在源代码中，应当尽可能让它恰好以这种形式出现。具体说来，

```zig
if (index >= xs.len) {

}
```

很难写对，因为它写的是不变式的反面，并涉及额外的心理否定（这很微妙：虽然没有字面上的否定运算符，但你绝对会把它看作不变式的否定）。如果可能，应当把代码改造为

```zig
if (index < xs.len) {

} else {

}
```
