#import "../common.typ": *

= 在脚本中使用长选项 <matklad-use-long-options-in-scripts>

#note[原文：#link("https://matklad.github.io/2025/03/21/use-long-options-in-scripts.html")[Use Long Options in Scripts]，2025 年 3 月 21 日发布。]

许多命令行工具的选项都有短形式（`-f`）和长形式（`--force`）。短形式供交互使用。在脚本中，请使用长形式。

也就是说，在终端中输入 #display[`$ git switch -c my-new-branch`]

而在发布基础设施的脚本中，写

```zig
try shell.exec("git fetch origin --quiet", .{});
try shell.exec(
    "git switch --create release-{today} origin/main",
    .{ .today = stdx.DateUTC.now() },
);
```

读者一看就懂，长形式的选项在这方面要强得多。
