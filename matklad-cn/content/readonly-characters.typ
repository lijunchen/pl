#import "../common.typ": *

= 只读字符非常重要 <matklad-readonly-characters>

#note[原文：#link("https://matklad.github.io/2025/11/10/readonly-characters.html")[Readonly Characters Are a Big Deal]，2025 年 11 月 10 日发布。]

我喜欢 Emacs 的用户体验，#link("https://magit.vc")[Magit] 就是它的代表。我认为，它作为一种用户界面范式，与 UNIX 管道地位相当：#display[#link("https://matklad.github.io/2023/03/08/an-engine-for-an-editor.html")[#emph[编辑器的引擎]]]

管道给你的是一维的、只读的字符流，擅长批处理。Emacs 则完全是另一回事：交互式的、可变的二维缓冲区，其中的文本带有属性。

今天我意识到，Emacs 的文本缓冲区有一个重要的特性，就是只读字符（#link("https://www.gnu.org/software/emacs/manual/html_node/elisp/Special-Properties.html#:~:text=read-only")[手册]）。

与任何编辑器一样，可以把整个 Emacs 缓冲区标记为只读。但也可以只把个别子串标记为只读，这样，除了特定的范围，其他地方都可以编辑，见#link("https://asciinema.org/a/755010")[这段终端录像]。

要作双向交互，这个特性很有用。来看我目前使用的#link("https://matklad.github.io/2025/08/31/vibe-coding-terminal-editor.html")[编辑器内终端]，它是这样的：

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

第一行是要执行的命令，由我手工输入，然后按下“提交”快捷键，才真正运行。接着是状态行，显示命令到目前为止运行了多久，以及退出码（在命令终止时）。状态行由“终端”自己填写。最后是命令本身的输出，实时更新。

在这种界面中，命令由用户修改，对编辑器来说则是只读的。状态正好相反：编辑器每秒更新它，而用户不应当能碰它。至于输出，双方可以像 CRDT 那样同时编辑（把输出粘贴到其他地方之前，我经常觉得，就地编辑一下很有用）。

可惜，在 VS Code 中，我没法防止用户编辑状态，所以我的实现有点粗糙。我想写的，正是这一类交互式工具，而我不认为 VS Code 是合适的平台，我想，根本的原因就在这里。

只读范围很难实现！#link("https://lord.io/text-editing-hates-you-too/")[文本编辑]本来就已经在恨你了，而这个特性还要求在文本不断修改时，聪明地跟踪文本属性（见#link("https://www.gnu.org/software/emacs/manual/html_node/elisp/Sticky-Properties.html")[粘性属性]），#emph[并且]又会反过来影响修改本身！难怪 VS Code 底层的编辑器引擎 Monaco 在某个时候#link("https://github.com/microsoft/monaco-editor/issues/874")[失去了这种能力]。

不过，我觉得“是否支持粘性的只读属性？”是很好的试金石，可以检验编辑器能否很好地支持像 Magit 那样的交互式应用程序。用过 `M-x` 吗？嗯，minibuffer 中回显的 `M-x` 就是只读的！
