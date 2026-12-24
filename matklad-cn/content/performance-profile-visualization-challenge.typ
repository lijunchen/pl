#import "../common.typ": *

= 性能剖析可视化挑战 <matklad-performance-profile-visualization-challenge>

#note[原文：#link("https://matklad.github.io/2025/05/06/performance-profile-visualization-challenge.html")[Performance Profile Visualization Challenge]，2025 年 5 月 6 日发布。]

我爱作性能剖析！有各种各样的剖析工具可用，它们提供了宝库一般的信息。如果大致知道代码的缓慢之处，那么理解它为什么慢，通常不成问题。但我感到困难的是#emph[快速地]找出大致的兴趣点。如今，我相当擅长三分查找性能问题，如果我把找出瓶颈当作使命，通常能在几个小时内做到。然而，我不知道有什么工具能在几分钟内可靠地、自动地找出瓶颈。我的问题不在于剖析器给我的信息不够。我的问题在于，剖析器给出了#emph[太多]信息，而要由人来弄清什么是信号、什么是噪声。

今天，我偶然发现了 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.39/src/vsr/replica_test.zig")[TigerBeetle 的测试]中的一个巨大的、10 倍的性能漏洞，它可以追溯到单独一行代码。哪种剖析器能可靠地找出有问题的那一行，并把它突出显示为性能问题的#emph[唯一]来源？

下面是可重现的挑战设置：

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

如你所见，运行它要花相当长的时间。现在，我注释掉单独一行代码，运行时间就大幅改善，几乎是 10 倍：

```console
$ vim src/mystery.zig
$ /usr/bin/time ./zig/zig build test -- Cluster
       16.51 real        12.34 user         4.15 sys
$ git diff --stat
 src/redacted.zig | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
```

请找出我注释掉的那一行！当然，你可以直接去查看最近的 TigerBeetle pull request，这样做也没有错，但我想，如果不马上说出答案，会更有趣 :D

如果你不懂 Zig，不用担心！这个东西以不熟悉的语言写成，由怪异的构建系统来构建，并间接地运行，这个事实正是挑战的一部分！理想情况下，剖析工具的第一道防线不应当要求对受测系统作多少调整。

这里#emph[不]现实的，是这个热点的倾斜程度：单独一行代码就占了 90% 的运行时间！通常，情况远没有这么泾渭分明。但即使在这种荒唐的场景中，我也花了多得令人尴尬的时间才找到它！我是不是在以错误的方式使用错误的工具？

请把你的解决办法公开发布在某处，使我们都能学会更高效地作剖析！
