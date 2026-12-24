#import "../common.typ": *

= 剖析挑战的结果 <matklad-profiling-challenge-results>

#note[原文：#link("https://matklad.github.io/2025/05/19/profiling-challenge-results.html")[Profiling Challenge Results]，2025 年 5 月 19 日发布。]

几天前，我发布了

#display[#link("https://matklad.github.io/2025/05/06/performance-profile-visualization-challenge.html")[性能剖析可视化挑战]]

```console
# 克隆仓库
$ git clone https://github.com/tigerbeetle/tigerbeetle
$ cd tigerbeetle
$ git switch --detach 0e8be09fb44058c4b37af1fa66458f692e840f8b

# 先构建一次代码，把编译结果缓存起来
$ ./zig/download.sh
$ ./zig/zig build test -- Cluster

# 这就是我们要优化的命令
$ /usr/bin/time ./zig/zig build test -- Cluster
      151.46 real       146.78 user         4.56 sys
```

上面代码中的性能 bug #emph[巨大]，而且非常明显，要找到它其实不难。挑战在于#emph[很快地]找到它，在于把结果可视化，直接指出罪魁祸首，而不是把无数的表格、图形、时间线和火焰堆到用户面前。

有 bug 的那一行如下：

```zig
// 出于性能考虑，不在每个 tick 都运行。
if (i % 100 == 0) JournalChecker.check(replica);
```

逻辑没有错！问题在于笔误：这里该用虚拟时间的计数器 `tick`，却用了副本的下标 `i`。所以，检查不是每 100 个 tick 运行一次，而是每个 tick 都运行，但只针对副本 0。

对我来说，这次剖析挑战的结果喜忧参半。看来，下次遇到这样的事，我还是会浪费一些时间！

旁白：其实，它#emph[现在]就遇到了，而 matklad 只是在拖延，不肯老老实实去作真正的剖析，却又写了一篇文章。

#divider

唯一完整的解法由 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2941#issuecomment-2857976709")[\@vimpostor] 给出，使用的是 #link("https://github.com/KDAB/hotspot")[KDAB/hotspot]。

结果真的很了不起：

#quote(block: true)[
转到“By File”标签页，按“Cycles:Pu (incl.)”排序，找到第一个不属于 Zig 工具链的文件，那一行就直接显示在最上面：
]

#pic(image("figures/profiling-challenge-results-05d19e02-e31c-49aa-a04c-a427466e3267.png", alt: ""))

那个 `cluster.zig:502` 正是出问题的那一行。这正是我想要的！诚然，要知道先点“By File”标签页，再点“Cycles:Pu”（`Pu` 到底是谁？），#emph[确实]很玄妙，但我可以接受。更大的问题是，#emph[我]运行 hotspot 时，根本没有“By File”标签页 =/ 我想这是某个较新的功能（我的版本是 `1.5.90`）？热切期待！

总之，\@vimpostor，你就是本次挑战的正式获胜者，虽然我重现不了你的结果！

#divider

MacOS 上的解法由 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2941#issuecomment-2869660869")[\@delamarch3] 给出，使用的是 Instruments：

#quote(block: true)[
我在 xcode 的 instruments 中，用 cycles CPU 计数器找到了那行代码。默认每 1M 个事件采样一次，粒度不够细，只能找到函数，找不到具体的行，所以我改成了 750K。
]

#pic(image("figures/profiling-challenge-results-434536c7-fd4a-4a89-8be8-98674f3413a1.png", alt: ""))

我对此心情非常复杂。Instruments 是个庞然大物，单是找到在哪里改采样率就是个挑战。等我改了，它又报出一个晦涩的错误，失败了。换了一种方法，我总算得到了与截图类似的画面。我的心情确实复杂：问题在于，得先点对函数，才能看到对的那一行，而哪个函数才对，并不明显！它夹在一叠最热的函数中间！

#divider

最后，\@pierricgimmig 分享了这段用 #link("https://github.com/google/orbit")[Orbit] 作剖析的很酷的视频：

#link("https://www.youtube.com/watch?v=FUh6ZgxeqRs")

看起来确实很棒、很简单，只花了 15 秒就得到了合理的结果，并找出了那一簇热点函数。但它其实没有显示出有问题的那行代码！

视频关注的反而是 `stdx.zeroed` 及其调用者 `check`，它们就在真正的问题下面。而这#emph[恰恰]就是我自己真正作这次剖析时掉进去的陷阱！

我的剖析器指向 `stdx.zeroed`，所以我首先去优化#emph[它]，以为问题在于边界检查没有消除，使它在 debug 模式下慢得可怕，但这没有结果。然后，我花了一些时间看 `check`，琢磨怎样让它快一些：引入某种缓存，或者把检查提前到修改数据的时候。那很难，我泄了气，把整件事搁下了。到了一天结束，我正在关闭编辑器窗口，又用全新的眼光看了一眼，才偶然注意到 `check` 的调用处！

#divider

总结一下，我的感觉是，如果每天都作剖析，心里清楚该看什么、最好忽略什么，剖析就很容易。如果像我这样，每隔几个月才打开一次剖析器，那么每次都要浪费大量时间才能进入状态。至少在那个应该更新一些的 hotspot 版本出来之前是这样！
