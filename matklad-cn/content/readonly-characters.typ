#import "../common.typ": *

= 只读字符非常重要 <matklad-readonly-characters>

#note[原文：#link("https://matklad.github.io/2025/11/10/readonly-characters.html")[Readonly Characters Are a Big Deal]，2025 年 11 月 10 日发布。]

我喜欢以 #link("https://magit.vc")[Magit] 为代表的 Emacs 用户体验。我认为它是与 UNIX 管道同等地位的用户界面范式：#display[#link("https://matklad.github.io/2023/03/08/an-engine-for-an-editor.html")[#emph[编辑器的引擎]]]

管道给你的是一维的、只读的字符流，它擅长批处理。Emacs 则完全是交互式的、可变的、二维的带属性文本缓冲区。

今天我意识到，Emacs 文本缓冲区的一个重要特性是只读字符（#link("https://www.gnu.org/software/emacs/manual/html_node/elisp/Special-Properties.html#:~:text=read-only")[手册]）。

与在任何编辑器中一样，可以把整个 Emacs 缓冲区标记为只读。但也可以把个别子串标记为只读，这样，除了特定的范围之外，可以在任何地方编辑，见#link("https://asciinema.org/a/755010")[这段终端录像]。

对双向交互来说，这是有用的特性。考虑我目前使用的#link("https://matklad.github.io/2025/08/31/vibe-coding-terminal-editor.html")[编辑器内终端]，它是这样的：

#listing(highlight: "3")[
```
./zig/zig build fuzz -- message_bus

= time: 3s =

info(fuzz): Fuzz seed = 2355780251053186744
info(message_bus_fuzz): command weight: reserved = 0
info(message_bus_fuzz): command weight: ping = 0
info(message_bus_fuzz): command weight: pong = 0
info(message_bus_fuzz): command weight: ping_client = 0
info(message_bus_fuzz): command weight: pong_client = 0
info(message_bus_fuzz): command weight: request = 0
info(message_bus_fuzz): command weight: prepare = 37
info(message_bus_fuzz): command weight: prepare_ok = 0
```
]

第一行是要执行的命令，由我手工输入，然后按下“提交”快捷键来真正运行命令。然后是状态行，它显示命令到目前为止运行了多久，以及退出码（在命令终止时）。状态行由“终端”本身确定。最后是命令本身的输出，它实时更新。

在这种界面中，用户可以修改命令，但对编辑器来说它是只读的。状态则相反：编辑器每秒更新它，但应当防止用户触碰它。而输出可以由双方以 CRDT 的方式编辑（在把输出粘贴到其他地方之前，我经常觉得就地编辑它很有用）。

可惜，在 VS Code 中，我不能防止用户编辑状态，所以我的实现有点粗糙，而我认为，这触及了核心，说明了为什么我不认为 VS Code 是我想编写的那种交互式工具的好平台。

只读范围很难实现！#link("https://lord.io/text-editing-hates-you-too/")[文本编辑]本来就已经在恨你了，而这个特性还要求在修改之下以聪明的方式跟踪文本属性（见#link("https://www.gnu.org/software/emacs/manual/html_node/elisp/Sticky-Properties.html")[粘性属性]），#emph[并且]会反过来影响修改本身！难怪 VS Code 底层的编辑器引擎 Monaco 在某个时候#link("https://github.com/microsoft/monaco-editor/issues/874")[失去了这种能力]。

不过，我感觉“是否支持粘性的只读属性？”是很好的试金石，可以用来检查编辑器能否无缝地支持像 Magit 那样的交互式应用程序。用过 `M-x` 吗？嗯，minibuffer 中回显的 `M-x` 就是只读的！
