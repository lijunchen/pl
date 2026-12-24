#import "../common.typ": *

= 试着往深一层去修 <matklad-fix-one-level-deeper>

#note[原文：#link("https://matklad.github.io/2024/09/06/fix-one-level-deeper.html")[Try to Fix It One Level Deeper]，2024 年 9 月 6 日发布。]

我今天很有成效！我做了许多互不相关的事情，但它们有一个共同的主题：

有一个 bug！怎样修正它，差不多是显而易见的。但如果不死盯着它，而是看看周围，就会发现这个 bug 很有价值，它指向一个更大的相关问题。所以，与其直接修正 bug，不如绕一点路，堵住一整类 bug 的来路。

下面是一些例子！

早上，我的同事指出，数据库用完磁盘空间时，情形相当紧急，而我们给出的错误信息不够好。我就着手加入了适当的日志信息，把情况说得更清楚。但接着我停了一下，注意到问题更大：我们缺少处理致命错误的基础设施，`NoSpaceLeft` 只是其中一种。所以我顺便把它加上了：#link("https://github.com/tigerbeetle/tigerbeetle/pull/2289")[\#2289]。

然后，我在评审 `@martinconic` 的一个修正笔误的 PR，注意到它还改变了我们 Go 代码的格式。这个问题就大多了，因为它表明，我们不知怎么地没有在 CI 期间运行 `gofmt`。我在 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2287")[\#2287] 中修正了这一点。

然后，是昨天的一个 PR，其中又有一条不太对的日志信息。原因是有两个编译时配置参数很接近，但不完全相同，给弄混了。所以，我没有修正错误信息，而是使这两个参数#emph[完全]相同。但接着我的同事注意到，这一次，我其实没有做到往深一层去修！原来，可以把这个编译时参数完全去掉，我在 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2292")[\#2292] 中这样做了。

但这些全都是随机冒出来的支线任务。我今天本来的主线，是重构一段代码：在#link("https://www.youtube.com/watch?v=C3XAteN_lYk&list=PL9eL-xg48OM3pnVqFSRyBFleHtBBw-nmZ&index=41")[昨天那一集] Iron Beetle 中，我讲得很吃力（自己理解起来也很吃力！）。为了进入状态，我决定先重构#emph[调用]那段逻辑的代码，因为我注意到那里有几处小的风格问题。果然，一动手，我就发现了一点死代码，幸好它不影响正确性，但确实让逻辑变得难懂。在清理它时，我用了自己最喜欢的 Zig 模式之一：#display[`defer assert(postcondition);`]

它当然在模拟器中失败了，而且正是检查后置条件时常见的那种失败：代码中有意料之外的重入。所以我在 slack 上给同事发了这样的话

#quote(block: true)[
我还以为自己加上这个 assert 很聪明，结果现在它失败了，我得去修 TT我想就直接给预取路径加个 `.next_tick` 好了。感觉这里应当有更优雅的解决办法，但我看不出来。
]

但我当然不能就这么“加个 `.next_tick` 了事”，所以我现在正在琢磨，在 #link("https://github.com/ziglang/zig/issues/8220")[\#8220] 之前的 Zig 中，怎样写出#link("https://en.wikipedia.org/wiki/Duff%27s_device")[达夫设备]，好让这类问题大大减少。
