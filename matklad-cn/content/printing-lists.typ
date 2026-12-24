#import "../common.typ": *

= 打印列表 <matklad-printing-lists>

#note[原文：#link("https://matklad.github.io/2026/08/14/printing-lists.html")[Printing Lists]，2026 年 8 月 14 日发布。]

要打印以逗号分隔的列表，一种简洁的惯用法是，在元素之前先有选择地打印逗号：

```zig
for (items, 0..) |item, item_index| {
    if (item_index > 0) std.debug.print(", ");
    std.debug.print("{}", .{item});
}
```
