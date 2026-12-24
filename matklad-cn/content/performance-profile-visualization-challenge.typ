#import "../common.typ": *

= 性能剖析可视化挑战 <matklad-performance-profile-visualization-challenge>

#note[原文：#link("https://matklad.github.io/2025/05/06/performance-profile-visualization-challenge.html")[Performance Profile Visualization Challenge]，2025 年 5 月 6 日发布。]

我爱作性能剖析！剖析工具多种多样，提供的信息像一座宝库。如果大致知道代码的哪里慢，要弄清它为什么慢，通常不成问题。但我觉得困难的，是#emph[很快地]找出大致该看哪里。如今，我相当擅长用三分法查找性能问题，如果一心要找出瓶颈，通常几个小时就能做到。然而，我不知道有什么工具，能在几分钟内自动而可靠地找出瓶颈。我的问题不是剖析器给的信息不够，而是给得#emph[太多]了，要由人来分辨什么是信号、什么是噪声。

今天，我偶然发现了 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.39/src/vsr/replica_test.zig")[TigerBeetle 的测试]中一个巨大的性能漏洞，足有 10 倍，追根溯源，竟只是一行代码。哪种剖析器能可靠地找出有问题的那一行，并把它突出显示为性能问题的#emph[唯一]根源？

挑战可以这样重现：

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

如你所见，运行它要花相当长的时间。现在，我注释掉一行代码，运行时间就大幅缩短，几乎快了 10 倍：

```console
$ vim src/mystery.zig
$ /usr/bin/time ./zig/zig build test -- Cluster
       16.51 real        12.34 user         4.15 sys
$ git diff --stat
 src/redacted.zig | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
```

请找出我注释掉的那一行！当然，你可以直接去看 TigerBeetle 最近的 pull request，这样做也没有错，但我想，不马上说出答案会更有趣 :D

如果你不懂 Zig，不用担心！它是用陌生的语言写成的，用怪异的构建系统来构建，而且是间接地运行的，这正是挑战的一部分！理想情况下，剖析工作一开始用的工具，不应当要求对受测系统作多少改动。

这里#emph[不]现实的，是热点实在太集中了：单单一行代码就占了 90% 的运行时间！通常，情况远没有这么分明。但即使在这种荒唐的场景中，我也花了很久才找到它，久得让人难为情！我是不是在以错误的方式使用错误的工具？

请把你的解决办法公开发布出来，好让大家都能学会更高效地作剖析！
