#import "../common.typ": *

= “火力线”谜题的多种解 <oleg-lines-of-fire>

#note[原文：#link("https://okmij.org/ftp/Prolog/Lines-of-Fire.html")[Many solutions to the "Lines of Fire"]，作者最后更新于 1998 年 8 月 7 日。]

这封写给 Ecco 博士的信回答了他的谜题“火力线”（Lines of Fire，Dennis E. Shasha，Dr.Dobb's Journal，1998 年 7 月）中的三个问题。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/Lines-of-Fire.prl")[`Lines-of-Fire.prl`]（7K） \
解这道谜题所用的 Prolog 源代码。下面的信谈的就是这段代码以及它找到的解。

#link("https://okmij.org/ftp/Prolog/Lines-of-Fire-DB.prl")[`Lines-of-Fire-DB.prl`]（5K） \
谜题前提的事实数据库：哪些山头可以互相开火。

#link("http://www.ddj.com/ddj/1998/1998_07/SHAS/SHAS.htm")[Dennis E. Shasha, #emph[Lines of Fire]]，Dr.Dobb's Journal，1998 年 7 月 \
谜题原文。

=== 版本

当前版本为 1.0，1998 年 7 月 7 日。

亲爱的 Ecco 博士：

如果 Solo 上校一开始可以占领三座山头（以便完全控制山谷，也就是能向其余所有山头开火），他的选择就#emph[多得很]。例如，他可以占领山头 `[24,23,13]`，或 `[24,23,6]`，或 `[24,15,5]`，或 `[24,15,4]`，或 `[24,14,5]`，或 `[24,13,23]`，或 `[24,13,5]`，或 `[24,13,4]`，或 `[24,6,23]`，或 `[24,6,4]`，或 `[24,5,15]`，或 `[24,5,14]`，或 `[24,5,13]`，或 `[24,4,15]`，或 `[24,4,13]`，或 `[24,4,6]`。这些是第一座山头为 24 号时的解。第一座山头取 23 号、20 号等等时，解也很多。解太多了，这封信里列不下。上面代码 `Lines-of-Fire.prl` 中的下列 Prolog 谓词会把它们全部打印出来：

```prolog
?- nl, print('Looking for three dominant hills'), nl,
   all_hills(Hills),
   member(X,Hills), safe_from(X,Hills,Remaining),
   member(Y,Hills), safe_from(Y,Remaining,R2),
   member(Z,Hills), safe_from(Z,R2,[]),
   print([X,Y,Z]), nl, fail.
```

纯粹出于好奇，我想看看有没有两座就能控制全局的山头：

```prolog
?- nl, print('Looking for two dominant hills'), nl,
   all_hills(Hills),
   member(X,Hills), safe_from(X,Hills,Remaining),
   member(Y,Hills), safe_from(Y,Remaining,[]),
   print([X,Y]),nl.
```

结果是：

```
	Looking for two dominant hills
	no
```

第二个问题问的是：如果 Solo 上校一开始可以占领两座山头，他有什么必胜策略。下面是我的代码打印出来的：

```
Looking for two partly dominant hills
[24,5]
[14,5]
[5,24]
[5,14]
```

这表明，如果 Solo 上校占领 24 号和 5 号山头，那么无论敌人选哪些山头（比如 22、18、16 或 6 号），他总能找到一座安全的山头，与 24 号和 5 号一起控制山谷。这样，这座山头连同 24 号和 5 号，留给敌人登陆的山头不超过 5 座，而敌人从这些山头最多只能打到 25-10=15 座山头。另一个解是 5 号和 14 号（你的答案里登出了这个解，DDJ 1998 年 8 月）。在我的 PowerMac 8500/132 上，用 OpenProlog 1.0.3d33，算出这些解不到 10 秒。

注意，上面的条件比所要求的更强：我们实际上问的是，在我方走三步（敌方走一步）之后胜负是否就已分出。如果允许下得更久（分析得更深），解还会更多。例如，Solo 上校可以先登上 16 号和 24 号山头，或 15 号和 24 号，或 14 号和 24 号，或 6 号和 24 号，或 4 号和 24 号，或 20 号和 23 号，等等。解太多了：我看着程序一个个往外吐，看烦了，就把它停了。不过，如有必要，我可以让程序跑完，把所有的解都打印出来。无论如何，如果 Solo 上校占领了比如 16 号和 24 号山头，那么不管敌人能占哪些山头，他都有必胜策略。这个策略也许要走三步以上才能分出胜负，可结果是一样的：敌人至多能占 5 座山头，从这些山头至多能向 25-10=15 座山头开火。而 Solo 上校从他登上的 10 座山头（中的某些）出发，至少能向 25-5=20 座山头开火。

如果 Solo 上校第一步只能占一座山头呢？这是你的谜题中的第三个问题。有没有哪一座山头能保证胜利？答案是没有。在我的 PowerMac 8500/132 上跑了大约 5 分钟，谓词 main1 考察了所有组合，回答 no。所以，不存在这样的山头：Solo 上校只要占了它，不管敌人怎么走都能稳操胜券。

我觉得这个否定的结果不太令人满意，想得到点肯定的东西。于是我着手证明一条反向的定理，实际上是它的一个更强的版本：不管 Solo 上校第一步、第二步怎么走，他的对手总能只用两步就让未被打到的山头少于 10 座。因此，如果 Solo 上校第一步只能占一座山头，敌人就有一个两步的必胜策略，正如下面的谓词所表明的：

```
	main_aff.
	yes
```

上面源代码中的谓词 `find_two_enemy_hills(X,Y,Hills)` 会针对 Solo 上校可能走的每一种头两步，打印出这一策略。
