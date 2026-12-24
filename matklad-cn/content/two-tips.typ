#import "../common.typ": *

= 两条工作流程的诀窍 <matklad-two-tips>

#note[原文：#link("https://matklad.github.io/2024/10/08/two-tips.html")[Two Workflow Tips]，2024 年 10 月 8 日发布。]

最近，我的工作流程中加入了几样东西，要是多年前就知道该多好。本文就来讲一讲。

== 分屏并转到定义

转到定义超级有用（总的来说，导航比代码补全重要得多）。但我使用“转到定义”时，往往并不真的想#emph[转]到那里，不再回来。我想留在原处，只是需要多了解一点光标处的东西。

我发现，这时特别有效的做法是，把屏幕一#emph[分]为二，在新的分屏中执行“转到定义”。这样，既能看到原来的上下文，又能看到定义，想走多远，可以自己选择。下面是一个例子：我想理解 `apply` 函数是怎样工作的，而要理解#emph[它]，就想快速看一眼 `FuzzOp` 的定义：

#video("https://github.com/user-attachments/assets/0adc0f3c-ec7e-49a6-9e7e-f93f30704fdd")

对类似的事情，VS Code 其实有一等的 UI，叫做“速览定义”，但它实在不好用：它会打开某种单独的弹出窗口，用户体验另搞一套。把分屏与转到定义这两个现有的基本功能组合起来，要好得多。

注意，在上面的例子中，我确实把焦点移到了新的分屏。我也试过让焦点留在原来的分屏，但事实证明，移到新的分屏要好得多。哪个分屏会成为“主要的”，事先并不总是知道，而移动焦点之后就很灵活：可以四处移动，可以关闭这个分屏，也可以关闭另一个。

我强烈推荐为这个动作加一个快捷键，最好与普通的转到定义的快捷键“配对”。我用 #kbd(", .") 来转到定义，因此 #kbd(", >") 就是分屏的版本：

```json
{ "key": ", .",       "command": "editor.action.revealDefinition" },
{ "key": ", shift+.", "command": "editor.action.revealDefinitionAside" },
```

== , . <matklad-two-tips-2>

没错，你没有看错。#kbd(", .")，即逗号后面跟着句点，就是我转到定义的快捷键。这不是某种邪恶的 vim 模式。我用的是平平无奇的非模态编辑，用 #kbd("ctrl + c") 复制，用 #kbd("Home") 移到行首，用 #kbd("ctrl + Backspace") 删除一个词（不过多亏了 #link("https://github.com/jtroo/kanata")[`kanata`]，像 #kbd("Home")、#kbd("Backspace") 或方向键这样的键就在我的基准键位行上）。

不过，我有许多快捷键序列，都以 `,` 作为第一个按键。也就是说，#kbd(", .") 不是同时按下 #kbd(", + .")，而是先按 #kbd(",")，再单独按 #kbd(".")。所以，按下 #kbd(",") 时，编辑器并不真的输入逗号，而是等着我把快捷键按完。这样的快捷键我有许多，下面只是其中几个：

- #kbd(", .") 转到定义，
- #kbd(", >") 在分屏中转到定义，
- #kbd(", r") 运行（run）任务，
- #kbd(", e s") 编辑（#emph[e]dit）选区，对它排序（sort），#kbd(", e C") 转换为驼峰写法（camel#emph[C]ase），
- #kbd(", o g") 打开（#emph[o]pen）#link("https://github.com/kahole/edamagit")[VS Code 的 magit]，#kbd(", o k") 打开键位绑定。
- #kbd(", w") 把选区重新在 80 列处换行（#emph[w]rap；我刚刚就用它来排版上一条），#kbd(", p") 美观打印（#emph[p]retty-print）整个文件。

我用过许多不同的快捷键方案，到目前为止，这是最方便的一种。那怎样输入逗号呢？我把 #kbd(", Space") 和 #kbd(", Enter") 分别绑定为插入逗号加空格和逗号加换行，这样大多数情形就都有了。还有 #kbd(", ,")，它只输入一个逗号。

较长的序列不好记，所以我把逗号与 #link("https://github.com/VSpaceCode/vscode-which-key")[whichkey] 配合使用，这样，输入 #kbd(", e") 之后，看到的其实是一个编辑操作的菜单：

#pic(image("figures/two-tips-57f50d23-8c4d-4ec3-a1f0-51fce46bf4d0.png", alt: ""))

这个可怕的想法诞生于 Susam Pal 的脑中，其官方名字（应当说恰如其分）是 #display[#link("https://susam.github.io/devil/")[恶魔模式（Devil Mode）]。]

我强烈推荐试一试！偶尔才做一次的动作，用它来触发再好不过。它不适合的是需要重复的动作。例如，如果想逐个浏览编译错误，把 #kbd(", e") 绑定到“下一个错误”多半不是好主意，因为要往下走三个错误，就得输入 `, e , e , e`，相当累人。

这其实很常见，有#emph[许多]东西，你都可能想前前后后逐个浏览：

- 补全建议
- 编译器错误
- 文本搜索结果
- 引用搜索结果
- 合并冲突
- 工作树的改动

要为它们全都记住不同的快捷键，实在恼人，不是吗？要是“下一个/上一个”有一对通用的快捷键就好了……

这里的关键在于，很少需要同时逐个浏览几类不同的东西。所以，我把历史悠久的 #kbd("ctrl+n") 和 #kbd("ctrl+p") 绑定为#emph[重复]最近一次的“下一个/上一个”。于是，如果最近一次是转到下一处工作树的改动，那么 #kbd("ctrl+n") 就转到再下一处改动。但如果我接着要看下一个编译错误，随后的 #kbd("ctrl+n") 就会继续逐个浏览编译错误。用来开头的，是一组以 #kbd(", n") 打头的快捷键：

- #kbd(", n e") 下一个错误（error）
- #kbd(", n c") 下一处改动（change）
- #kbd(", n C") 下一处合并冲突（Conflict）
- #kbd(", n r") 下一处引用（reference）
- #kbd(", n f") 下一处查找结果（find）
- #kbd(", n .") 上一处编辑

我不知道是否有现成的 VS Code 扩展能做到这一点，我是在#link("https://github.com/matklad/config/blob/0f690f89c80b0e246909b54a0e97c67d5ce6ab0c/my-code/src/main.ts#L63-L96")[自己的个人扩展]中实现它的。

希望这有用！现在，去亲自与恶魔做一笔交易吧！
