#import "../common.typ": *

= Linux 桌面小技巧 <matklad-linux-desktop-tips>

#note[原文：#link("https://matklad.github.io/2019/06/20/linux-desktop-tips.html")[Linux Desktop Tips]，2019 年 6 月 20 日发布。]

这些年来，我积累了不少技巧和 hack，让“Linux 桌面”对我来说更顺手。今天我又发现了一个：让 Firefox 在关闭时最小化。看来正好趁此机会写写我一直以来的做法！

== 窗口切换

我一直不明白多桌面、平铺式窗口管理器，或者 Mac 那种“全屏窗口在桌面之外”有什么吸引力。它们当然能让你把几个应用程序同时排得整整齐齐，但我从来不需要纵览所有的应用程序。我大多数时候需要的，是切换到某个特定的应用程序，比如浏览器。

Windows 有一个特性完全符合这种工作方式。如果把一个应用程序固定到开始菜单，那么 #kbd("win + number") 就会启动或聚焦这个应用。也就是说，如果它已经在运行，就会把它的窗口提到前面并获得焦点。

不知为什么，我试过的 Linux 窗口管理器都没有自带这个功能。把启动应用程序绑定到快捷键很容易，可是我很少需要一个以上的 Firefox 实例！

幸好，有了 #link("https://github.com/mkropat/jumpapp")[jumpapp]，就能正确地实现这一点。

全局快捷键我用的是 #link("https://wiki.archlinux.org/index.php/Xbindkeys")[Xbindkeys]，配置如下：

#listing(cap: [\~/.xbindkeysrc])[
```
"jumpapp -m kitty"
  F1

"jumpapp -m firefox"
  F2

"jumpapp -m code"
  F3
```
]

注意，我绑定 #kbd("F?") 键时不加任何修饰键：应用程序很少用到这些键，留给个人使用非常方便。

== 下拉式终端

我一直喜欢 Quake 风格的终端，按一个键就能把它调到前面。因此，我在很长时间里离不开 #link("https://kde.org/applications/system/org.kde.yakuake")[yakuake]。

有了 `jumpapp`，任何终端都可以这样用，所以我现在用的是全屏的 #link("https://sw.kovidgoyal.net/kitty/")[kitty]。

== 窗口平铺

对我来说切换窗口和应用程序很容易，所以通常只看一个最大化的窗口。不过，有时我喜欢把两个窗口并排放置，例如一个编辑器和一个用于预览的浏览器。为此动用完整的平铺式窗口管理器是小题大做，不过 Windows 的另一个特性派得上用场。在 Windows 中，#kbd("Win + ←") 和 #kbd("Win + →") 会把当前窗口平铺到屏幕的左侧和右侧。幸好，大多数窗口管理器#emph[确实]内置了这个特性，包括 KWin 和 Openbox（我用得最多的两个）。

== 屏幕空间

这一点很微妙！一方面，因为我一次只用一个最大化的窗口，较小的显示器用起来也很舒服。我给笔记本电脑买了外接显示器，甚至还有些失望：原来，更大的屏幕对我并没有什么帮助！另一方面，我又非常希望自己拥有的每一个像素都得到充分利用。

我试过使用全屏窗口，但不太方便，原因有二：

- 托盘区可以显示当前时间、其他状态信息和通知，很有用。
- 全屏与 `jumpapp` 的窗口切换配合得不好。

经过一些试验，我定下了如下的配置：

- 使用最大化而非全屏的窗口。

- 窗口最大化时，隐藏边框和标题栏。在 `kwin` 中，要做到这一点，可以在 `~/.config/kwinrc` 中加上：

  ```
  [Windows]
  BorderlessMaximizedWindows=true
  ```

- 为了仍能用鼠标关闭或最小化窗口，我使用 #link("https://store.kde.org/p/998910/")[Active Window Menu] 这个 Plasmoid。它把窗口标题和关闭、最大化、最小化按钮塞进桌面面板，不多占一个像素：

  #pic(image("figures/active-window.png", alt: ""))

我还注意到，我看屏幕下方的次数要多得多。因此，我把桌面面板移到了上方。你可以想象 Mac 的 dock 对我来说有多不方便：它在显示器最重要的区域浪费了那么多像素 :-)

== 按键绑定

用了几年 Emacs，又几度短暂地造访 Vim 之国以后，我对方向键产生了深深的厌恶。倒不是说它们使我变慢，而是它们让我分心，因为我得想着移动双手。

有很长一段时间，我试图把方向键从生活中驱逐出去，办法是让每个应用程序都认识 #kbd("ctrl+b")、#kbd("ctrl+f") 之类的按键。但这始终是一场毫无胜算的打地鼠游戏。

好得多的办法是 #link("https://manybutfinite.com/post/home-row-computing/")[Home Row Computing]。我在底层把 #kbd("CapsLock + i/j/k/l") 重新绑定为方向键。这在所有应用中都有效，与 #kbd("alt") 和 #kbd("shift") 修饰键一起用也没问题。

我用 #link("https://jlk.fjfi.cvut.cz/arch/manpages/man/xkbcomp.1")[xkbcomp] 加#link("https://github.com/matklad/config/blob/ed588057545276e05ea4979ea7086addc3724a4e/home-row.xkb")[这份配置]来设置。至于它究竟是怎样工作的，我一无所知 :-)

== 文件的组织

我以前把#emph[所有东西]都堆在桌面上。现在我的桌面空空如也，每次启动笔记本电脑，都能欣赏毫无遮挡的《#link("https://upload.wikimedia.org/wikipedia/commons/d/d8/Pieter_Bruegel_the_Elder_-_Hunters_in_the_Snow_%28Winter%29_-_Google_Art_Project.jpg")[雪中猎人]》。

诀窍在于认识到，积攒“垃圾”文件完全正常，“别把垃圾放在桌面上”不是解决办法。不如专门辟出一个囤积的地方。

我有两个这样的地方：

- `~/downloads`，每次重启时自动清空；
- `~/tmp`，我偶尔会手动执行 `rm -fr ~/tmp`。

== Shell

我以前用的是装了一堆插件的 `Zsh`，指望这样能学会 `bash`。可是直到现在，我每次还是得去 Google“bash 里怎么写 `if`”。

因此，我换成了 #link("http://fishshell.com/")[fish]，基本上用默认配置。对我来说，它的杀手锏是自动建议：根据历史记录补全命令。`Zsh` 通过插件也有类似的功能，但在 `fish` 中，这个至关重要的特性开箱即用。

我做的一件略显不寻常的事，是使用两行的提示符，看起来是这样：

```
02:43:39|~/.config
λ
```

两行提示符很棒！总能看到完整的工作目录，而且命令总是出现在同样的位置。提示符中有当前时间也很有用，万一你运行了一条耗时的命令却忘了用 `time` 呢。

== 最小化 Firefox

终于说到写这篇文章的直接起因了！

我用的桌面应用不多，但浏览器里至少开着五个标签页，分别是不同的即时通讯应用。顺便说一句，#link("https://addons.mozilla.org/en-US/firefox/addon/tree-style-tab/")[Tree Style Tab] 是驯服现代“应用”的最佳工具！

问题是，用完 Firefox 之后，我会条件反射地按 #kbd("Alt+F4")，但每次重新启动它都很慢。理想的情况是，关闭时把它最小化，就像我对 qBittorrent 和 Telegram 所做的那样。可惜，Firefox 没有这个内置功能。

我曾经试着用 `Xbindkeys` 和 `Xdotool` 来实现。想法是截获 #kbd("Alt+F4")，如果当前窗口是 Firefox 就把它最小化。效果不太好：为了关闭其他应用程序，我试着把 #kbd("Alt+F4") 转发出去，结果糟糕地递归起来了 :-)

幸好，今天我意识到可以为此写一个 KWin 脚本！结果比预想的难得多，因为文档很少，设置又很麻烦。

#link("https://zren.github.io/2019/03/14/quick-tile-an-app-when-it-opens-using-a-kwin-script")[这篇文章]对我弄清这些东西起了关键作用。谢谢 Chris！

我创建了两个文件：

#listing(cap: [\~/.local/share/kwin/scripts/SmartCloseWindow/metadata.desktop])[
```
[Desktop Entry]
Name=Smart Close Window
Comment=
Icon=preferences-system-windows-script-test

Type=Service

X-Plasma-API=javascript
X-Plasma-MainScript=code/main.js
X-KDE-ServiceTypes=KWin/Script

X-KDE-PluginInfo-Name=SmartCloseWindow # 注意：与目录同名
X-KDE-PluginInfo-Author=matklad
X-KDE-PluginInfo-Email=...
X-KDE-PluginInfo-License=GPL
X-KDE-PluginInfo-Version=3
```
]

#listing(cap: [\~/.local/share/kwin/scripts/SmartCloseWindow/contents/code/main.js])[
```
registerShortcut("Smart Close Window.",
    "Smart Close Window.",
    "alt+f4",
    function () {
        var c = workspace.activeClient;
        if (c.caption.indexOf("Firefox") == -1) {
            c.closeWindow();
        } else {
            c.minimized = true;
        }
    });
```
]

然后，我在 #menu[System Settings › Window Management › KWin Scripts] 中勾选了 `Smart Close Window`，并在 #menu[System Settings › Shortcuts › Global Shortcuts › System Settings] 中添加了快捷键。最后这一步我琢磨了好一阵：看上去脚本里已经设置了快捷键，但不知为什么，这实际上并不起作用。

== Linux 发行版

最后，自从固定使用 #link("https://nixos.org/")[NixOS] 以来，我的日子轻松多了。此前我主要用 #link("https://www.archlinux.org/")[Arch]，也用过一点 #link("https://ubuntu.com/")[Ubuntu]，但 NixOS 要容易掌控得多。强烈推荐你去看看！

== 我的 dotfiles

本文提到的大部分内容，都写进了我的配置仓库：#display[#link("https://github.com/matklad/config")]
