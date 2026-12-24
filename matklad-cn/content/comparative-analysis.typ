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

这也太多了！前一阵，我注意到自己那些涉及比较的代码往往难以理解，还容易藏 bug。我总结出了几条降低复杂性的经验法则，想在这里分享一下。

核心的想法是规范化。`x < y` 和 `y > x` 的意思相同，如果两种写法用得差不多一样多，就得多费一份脑力，在头脑中把它们合并成同一个概念：“x 微小，y 巨大”。

#link("https://en.wikipedia.org/wiki/Number_line")[数轴]为比较提供了绝佳的直觉和图示。把东西从小到大排列，即 #display[`A B C D`，]不用比较运算符，就能直观地看出次序。这也与你已有的直觉接上了：排序函数是按升序排列数组的。

所以，作为第一条经验法则：#display[#strong[尽量用 `<` 和 `<=`，而不用 `>` 和 `>=`]]而且，使用比较时，要运用数轴的直觉。

下面是一些代码片段：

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

有序比较的一种特别常见的情形，是检查数组下标有没有越界。在这里，除了数轴的法则，还有另一条重要的法则：#display[#strong[以肯定的形式陈述不变式]]

下标的不变式写作 #display[`index < xs.len()`，]

在源代码中，应当尽量让它就以这种形式出现。具体说来，

```zig
if (index >= xs.len) {

}
```

很难写对，因为它写的是不变式的反面，头脑中得多作一次否定（这一点很微妙：虽然字面上没有否定运算符，但你绝对是把它当作不变式的否定来想的）。如果可能，应当把代码改造为

```zig
if (index < xs.len) {

} else {

}
```
