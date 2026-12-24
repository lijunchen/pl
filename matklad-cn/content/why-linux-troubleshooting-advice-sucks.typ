#import "../common.typ": *

= 为什么 Linux 的排错建议很糟糕 <matklad-why-linux-troubleshooting-advice-sucks>

#note[原文：#link("https://matklad.github.io/2022/10/19/why-linux-troubleshooting-advice-sucks.html")[Why Linux Troubleshooting Advice Sucks]，2022 年 10 月 19 日发布。]

这篇短文讲怎样写出更好的排错文档，起因是我昨天花了一个晚上，想让笔记本电脑的内置显示屏在 Linux 上工作。

最终替我解决黑屏问题的，是 NixOS wiki 上的这条建议：

#boxed(title: [第 12 代（Alder Lake）])[
使用较新的第 12 代 Alder Lake 的 iRISxe 集成显卡芯片时，X Server 可能无法启动。如果是这样，可以给内核一个提示，告诉它使用什么驱动程序。首先在终端中运行下面的命令，确认显卡芯片的设备 ID：

```console
$ nix-shell -p pciutils --run "lspci | grep VGA"
00:02.0 VGA compatible controller: Intel Corporation Device 46a6 (rev 0c)
```

在这个例子中，“46a6”是设备 ID。然后可以把下面的内容加到配置中，并重新启动：

```
boot.kernelParams = [ "i915.force_probe=46a6" ];
```
]

虽然与我之前试过的十几种办法不同，这个办法奏效了，但我认为它有一个非常常见的缺陷，这是排错文档的通病。你能看出来吗？

这条建议告诉你补救办法（“加上这个内核参数”），却没有解释怎样验证问题确实在此。也就是说，如果潜在的问题是没有加载内核驱动程序，那么知道怎样检查正在使用哪个内核驱动程序，对我会大有帮助，这样就可以做到以下两点：

- 在加上参数#emph[之前]，检查 `46a6` 没有驱动程序
- 在修正#emph[之后]，验证确实使用了 `i915`。

如果“修正办法”没有附带相应的“诊断办法”，非常常见的结果是：

+ 应用网上某个随机找来的修正办法
+ 观察到最终的问题（黑屏）没有解决
+ 纳闷属于下面两种情形中的哪一种：
  - 修正办法与这个问题无关，
  - 修正办法与问题有关，但应用得不对。

所以，呼吁大家行动起来：如果你在编写任何种类的文档，在解释怎样#emph[修正]问题之前，先教会用户怎样#emph[诊断]它。

在 `git` 方面帮助别人时，要从解释 `git log` 和 `git status` 开始，而不是从 `git reset` 或 `git reflog` 开始。

#divider

虽然本文听起来可能有那么一点点生气，但我想明确地说，我永远感激所有为在桌面上使用 Linux 编写#emph[任何]文档的人。到现在，我运行它已经 10 多年了，但对怎样从第一性原理出发调试问题，仍然一窍不通。要不是有那么多 wiki、stackoverflow 和随手发在论坛上的帖子，我根本用不了这个操作系统，所以谢谢你们所有人！
