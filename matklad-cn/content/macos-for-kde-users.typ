#import "../common.typ": *

= 写给 KDE 用户的 MacOS <matklad-macos-for-kde-users>

#note[原文：#link("https://matklad.github.io/2025/02/23/macos-for-kde-users.html")[MacOS for KDE Users]，2025 年 2 月 23 日发布。]

我从大约 2012 年起一直使用 Linux（先是 Arch，从 2015 年起是 NixOS），如今换到了 MacOS。本文记录我的经验。

我喜欢当专家级的用户：对每天使用的工具，我会投入时间理解它们怎样工作，并努力学会每一个技巧。偶尔，我会干脆自己造一个。对身为工具制造者和工具使用者的我来说，精髓在于：

工具的作者是相应领域中世界上最好的专家。他们公然无视 #link("https://xkcd.com/1205/")[xkcd:\//1205]，花费自己的大量时间来弄清什么行得通、什么行不通。然后，他们把这些知识编码到所写的工具中，供所有用户免费使用。身为工具的作者，你的目标是可扩展地节省时间，把自己的专长传授给用户。身为工具的使用者，成功之道是学会工具本来的用法，而不是把它塑造成#emph[你]认为有用的形式。

所以，在换到 MacOS 时，我真的很想#emph[领会]系统背后的想法，而不是试图把它做成拙劣的 Linux 克隆。我没有成功：面向我这种人的资源，要么不存在，要么用 Google 搜不到。唯一的例外是下面这篇极其出色、强烈推荐的文章：

#link("https://blog.xoria.org/macos-tips/")

（它部分是我发牢骚的结果 :）

那么，让我把自己学到的东西补充上去！

== 为什么要换？

偏爱 Mac 而不是 Linux 的有些理由，与十年前相同：

硬件的做工略好一些。MacBook 是强大的长方形石板，这种设计由斯坦利·库布里克发明，此后从未遭到超越。PC 笔记本电脑一般要么性能不足，要么像一棵 LED 圣诞树。磁吸充电器很不错，朝接口的大致方向一扔就能接上，被电线绊一下也同样轻松地断开。笔记本电脑的扬声器是真的存在的。诸如此类。

软件往往更经常地直接就能用！有意思的是，这一点没有变：Linux 当然有了进步！Wi-Fi 往往开箱即用，而我记得它在 10 年前非常让人头痛。但外设变得更复杂了：如今有几个网络摄像头、三个麦克风、一些要管理的蓝牙，这些加在一起，在 Linux 上仍然很痛苦。

不过，这两点在许多年前就是真的，却没有把我引诱到黑暗面。

那么，改变了的是下面这些：

CPU 有了突飞猛进的提高。它非常快、非常凉、非常安静，耗电非常少。这其实正是我最近几台 Linux 机器最让我恼火的地方：计算能力的提高，代价是噪音非常明显地增大。

我在心理上准备好跳入远程开发的设置了。也就是说，在此之前，我把笔记本电脑看作主要的开发机器，它要做所有的编译和测试，理想情况下还应当有几分像部署环境。现在，我把它看作瘦客户端，它只存放代码和编辑器，不一定#emph[运行]我所构建的东西。真正的工作则发生在某台面目模糊的“远程机器”上。

一个典型的例子：最初在开发 IntelliJ Rust 和 rust-analyzer 时，我重现 Windows 特有 bug 的办法是，双启动到我的（游戏用）Windows，并在那里工作。我对这种设置越来越沮丧，因为它需要在我只是偶尔使用的操作系统上，重新创建我那非常舒适的开发环境。此外，还有安全方面的顾虑：让我的 Windows 系统轻易访问我的 SSH 密钥，我不放心。

所以，到了某个时候，我换成了另一种设置：不启动真正的 Windows，而是在我的 Linux 机器上启动 Windows 虚拟机。而且关键的是，真正的开发仍在 Linux 宿主机上进行，Windows 只用来运行代码。

这就是我打算在 Mac 上作开发的方式：用 Mac 来承载代码编辑器的 GUI，而对真正运行我所开发的代码的机器保持不可知。

同样重要的是，我们作远程开发的#emph[方式]似乎正在慢慢变好。传统的远程方法（ssh 和 X 转发）是在远程主机上运行目标应用程序，然后透明地来回传输界面和用户交互。它效果不佳，原因与不能透明地用 RPC 来替换同步函数调用相同：延迟是存在的，失败是存在的，状态同步是存在的。假装分布式系统不是分布式系统，并没有用处。

我#emph[认为]，更有成效的远程开发方式是，让应用程序在本地运行，但明确地知道存在另一台计算机。而 VS Code 或 WezTerm 这样的较新的应用程序就是这样工作的。可惜，我们没有按照这些原则工作的好 shell（或者干脆说，根本没有好的 shell，但我有点扯远了，趁还停得下来就先打住）。

总之，是快速的 CPU 和对远程开发的新关注打动了我，我现在是 Mac 用户了。

== 管理软件

用了多年 NixOS 之后，我确信以下两项功能是有用的：

- 维护机器上所安装软件的规范的、人可阅读的列表，它放在 git 仓库中，并能高保真地复制特定的配置。
- 能够临时安装软件，一旦不再使用，就不留痕迹地自动删除。

我对 Nix 对这些想法的实现不太满意：它是现有的最好实现，但仍然不够好。此外，虽然 Nix 在 MacOS 上可用，但使用它就是在与平台对抗。

所以我坚持用 homebrew。关键在于，我用 Brewfile 来管理包的声明。我强烈推荐这篇文章：

#link("https://matthiasportzel.com/brewfile/")

太长不看版是，我运行

```console
brew bundle install --cleanup --file=~/config/Brewfile --no-lock
```

它就使安装的软件与配置文件中所列的同步。如果想临时安装某个应用程序，就使用“普通的” `brew install` 命令，而在下一次 `brew bundle install` 时，这个应用程序就会删除。

每次都输入整条命令很快就会令人厌倦（即使有 `fish` shell 的智能历史），所以我还有一个小小的 Rust 工具来管理我的配置，它毫无想象力地叫做 `config`（#link("https://github.com/matklad/config/blob/master/tools/config/src/main.rs")[源代码]），可以这样用：

```console
$ config brew # 运行 bundle install。
$ config edit # 在编辑器中打开配置。
$ config link # 为 dotfiles 创建符号链接。
```

与在 NixOS 中一样，我不用 home-manager 或 gnu stow 之类的花哨东西来管理 dotfiles，只有一个小小的脚本，把 dotfiles 仓库中的配置链接到各种工具预期能找到其设置的地方。

== 没有 lockfile

虽然 Brewfile 支持 lockfile，但我没有使用。我的理由如下。在 GNU/Linux 系统中，可以依靠的部分，即保证接口稳定、其稳定性有专门把关者的部分，是内核。其他一切都是由许多不同组件组合而成的，由不同的实体维护，稳定程度各不相同。关键在于，与构建面向用户的桌面软件有关的大多数接口，都在内核之外。所以，#emph[真的]需要用 nix 来钉住#emph[一切]，以确保即使 X/wayland 在更新之后出了问题，至少也可以毫无痛苦地回滚。

在 Mac 上，基本系统要广泛得多。我实际上不必担心浏览器会出问题，因为它由 Apple 交付，而 Apple 当然有组织能力来使升级平稳。

所以，只有最终的应用程序本身容易出问题，而在那里，我想把一切都超级严格地锁定，好处不大。

到目前为止，还没有遇到反例，系统或软件的升级都很平稳。有一次，由于我的非 QWERTY 键盘布局，Ghostty 的升级出了问题，但降级很容易，只要

```
curl https://raw.githubusercontent.com/Homebrew/homebrew-cask/99378d4eaa63a12947b8eccd526a6d9d27564cce/Casks/g/ghostty.rb > ghostty.rb
brew uninstall ghostty && brew install --cask ./ghostty.rb
```

说到布局，我还没有弄清怎样在重启之后的登录屏幕上使用我的布局，即 workman。

== 管理窗口

在管理窗口方面，我的习惯有点古怪。我不使用平铺式窗口管理器。我#emph[还]只使用单个显示器（把笔记本电脑接到外部显示器时，我会合上盖子）。我一次只能用一个应用程序来工作，而且喜欢让它全屏。所以，我需要的与其说是窗口管理，不如说是在全屏应用程序之间快速切换的能力。

Windows 7 通过两项功能完美地搞定了这种用法：

#emph[第一]，可以把若干应用程序固定在开始菜单旁边。然后，可以用 #kbd("Win + 1")、#kbd("Win + 2")、#kbd("Win + 3") 来切换应用程序。按下快捷键时，如果应用程序还没有运行，就启动它，否则就把它的窗口带到最前面。

#emph[第二]，Windows 7 实现了轻量的平铺：#kbd("Win + Up") 最大化窗口，而 #kbd("Win + Left") 和 #kbd("Win + Right") 把它平铺到屏幕的相应一半。

如今 MacOS 开箱即有类似的轻量平铺，所以这一点不错。

不过，应用程序的切换开箱时并不好用。可以使应用程序全屏，让它占据整个虚拟桌面。但令人恼火的是，在这样的全屏应用程序之间切换，会触发无法关闭的动画。我记得十多年前在工作用的 Mac 上就为此苦苦挣扎过，所以至少接口的稳定性令人振奋（不过说真的，也许我记错了，但 Mac OS 看起来与许多年前差不多一模一样，这#emph[是]好事）。

很酷的则是，用 #link("https://www.hammerspoon.org")[hammerspoon] 编写脚本来实现我想要的功能是多么容易：

```
local apps =
{
    F1 = "Ghostty",
    F2 = "Visual Studio Code",
    F3 = "Safari",
    F4 = "Slack",
}

for key, app in pairs(apps) do
    hs.hotkey.bind({"cmd"}, key, function()
        hs.application.launchOrFocus(app)
    end)
end
```

把这个脚本与 Linux 上的等价物作比较，很有启发：

#listing(cap: [win-or-app.sh])[
```bash
#!/bin/sh

function find_window {
    windows=$(wmctrl -lx | awk -v name="$1" '$3 ~ name' | grep -v "Hangouts")
}

key=$1
bin=$2
shift 2
args=$@

find_window $key
if [ $? != 0 ];
then
    $bin $args
    sleep 0.2
fi
find_window $key

set -- $windows
if [ $1 ]; then
    wmctrl -ia $1
fi
```
]

#listing(cap: [xbindkeysrc])[
```
"~/config/scripts/win-or-app.sh jetbrains-idea-ce idea"
  Control + F2

"~/config/scripts/win-or-app.sh Chromium.Chromium chromium-browser"
  Control + F3
```
]

在那里，我不得不把好几个部分串起来：

- 用 `wmctrl` 列出窗口，
- 用一个 hack 来运行二进制文件，等待，并在延迟之后抓取其窗口来取得焦点，
- 用 `xbindkeys` 设置快捷键，
- 并用 `bash` 来运行一切。

当然，随着向 wayland 的过渡，Linux 版本失效了。

所以，虽然在这方面，开箱即用的 Mac 不如 Windows 7 或 KDE（后者如今也内建了这项功能），但要让它做我想做的事，其实比 Linux 更容易！同样，桌面软件有稳定的接口非常有帮助！

与此类似，在 Linux 上，我有 `ctrlc` / `ctrlv` 命令行别名来包装剪贴板操作工具，而在 Mac 上，`pbcopy` / `pbpaste` 不需要任何额外参数就能做到我所需要的。

== 键盘

我的工作流程的最大改进之一，是多年前换到了#link("https://manybutfinite.com/post/home-row-computing/")[基准键位行计算]。基本的观察是，方向键是最经常需要的键之一，而它们却要求手腕完全离开基准键位行。Emacs 的 #kbd("ctrl+n")、#kbd("ctrl+p")、#kbd("ctrl+f")、#kbd("ctrl+b") 虽然可怕，但连它们也比方向键好，因为使用它们不需要打断打字的流畅。

但你完全可以把方向键放到基准键位行上！一种简单的版本是，使 #kbd("Caps Lock + hjkl") 在设备层面上充当方向键。或者像我如今这样，用 #kbd("space + ijkl")。如果使用像 Moonlander 那样的可编程键盘，这种功能是理所当然的。但在普通的笔记本电脑键盘上也可以做到，而且在那里更有价值！

MacOS 上这方面的标准应用程序是 #link("https://karabiner-elements.pqrs.org")[Karabiner-Elements]。它由两部分组成：提供虚拟键盘的驱动程序，据我了解，这是极其出色的软件，任何替代项目都使用它；然后是用来配置这个驱动程序的 GUI……

我本来下定决心使用 Mac 原生的 karabiner，而不是任何 Linux 入侵者的工具，但 GUI 部分实在不好。配置键盘是 GUI 的#emph[绝佳]用例。例如，Moonlander 的配置工具是一流的：

#link("https://configure.zsa.io/moonlander/layouts/default/latest/0")

但 Karabiner 其实缺少这种 GUI。如果避开 GUI，可以用 JSON 来配置，但那是我见过的最冗长的 JSON 配置格式，根本不能直接使用。

所以，我用了在 Linux 上使用的同一个解决办法，即 #link("https://github.com/jtroo/kanata")[kanata]。它是可爱的 Rust 工具，用简单的 S 表达式来配置。它最近获得了对 Mac 的支持，使用的就是上述来自 Karabiner 项目的驱动程序。它没有为 Mac 打包，所以#link("https://github.com/Homebrew/homebrew-core/pull/196811")[我把它加到了 homebrew]，这相当容易（绝对比弄清怎样用 nix 打包东西更容易）。给好奇的人看看，下面是我使用的配置：

```
(defcfg
  process-unmapped-keys yes
  concurrent-tap-hold   yes
)

(defsrc
        esc  f1   f2   f3   f4   f5   f6   f7   f8   f9    f10  f11  f12
        grv  1    2    3    4    5    6    7    8    9     0    -    =    bspc
        tab  q    w    e    r    t    y    u    i    o     p    [    ]    \
        caps a    s    d    f    g    h    j    k    l     ;    '    ret
        lsft z    x    c    v    b    n    m    ,    .     /    rsft
        lctl lalt lmet           spc            rmet ralt)

(deflayer qwerty
        esc  🔅    🔆   f3   f4   f5   f6   ◀◀   ▶⏸   ▶▶    🔇   🔉   🔊
        grv  1    2    3    4    5    6    7    8    9     0    -    =    bspc
        tab  q    w    e    r    t    y    u    i    o     p    [    ]    \
        esc  a    s    d    f    g    h    j    k    l     ;    '    ret
        lsft @lc  @la  @lm  v    b    n    m    @rm  @ra   @rc  rsft
        lctl lalt lmet           @sp            rmet ralt)

(deflayer motion
        esc  f1   f2   f3   f4   f5   f6   f7   f8   f9    f10  f11  f12
        grv  @1   @2   @3   @4   @5    6    7    8    9     0    -    =    bspc
        tab  q    w    e    r    t    y    pgup up   pgdn  p    [    ]    \
        esc  a    s    d    f    g    bspc lft  down rght del   '    ret
        lsft @lc @la   @lm  v    b    ret  m M-lft M-rght /    rsft
        lctl lalt lmet           @sp            rmet ralt)

(defalias
    1  M-f1
    2  M-f2
    3  M-f3
    4  M-f4
    5  M-f5
    sp (tap-hold-release-keys 200 200 spc (layer-toggle motion) (a    s    d    f    g))
    lc (tap-hold 200 200 z lctl)
    la (tap-hold 200 200 x lalt)
    lm (tap-hold 200 200 c lmet)
    rm (tap-hold 200 200 , rmet)
    ra (tap-hold 200 200 . lalt)
    rc (tap-hold 200 200 / rctl))
```

fn/地球键有些古怪之处，所以我需要手工重新加入媒体控制键。

== 标准快捷键

Mac 的一个很酷的地方是，前面提到的 Emacs 快捷键，如 #kbd("ctrl+a") 或 #kbd("ctrl+e")，往往几乎处处都能用。几乎，但不完全是：我#emph[想]它们在 Slack 中不起作用？这不是 Mac 的过错，但仍然大大降低了其效用。

类似地，移到行首的“正常”方法是 #kbd("Home") 还是 #kbd("Cmd+Left")，也有些分歧。我用下面的 `DefaultKeyBinding.Dict` 文件解决了：

#listing(cap: [\~/Library/KeyBindings/DefaultKeyBinding.Dict])[
```
{

    "\UF729"   = "moveToBeginningOfLine:";                       /* Home         */
    "$\UF729"  = "moveToBeginningOfLineAndModifySelection:";     /* Shift + Home */
    "\UF72B"   = "moveToEndOfLine:";                             /* End          */
    "$\UF72B"  = "moveToEndOfLineAndModifySelection:";           /* Shift + End  */
}
```
]

总的来说，我对 Mac 的一大希望是整个系统的快捷键保持一致，但这没有完全实现。例如，我本来希望垂直分屏和水平分屏有标准的快捷键，可以在 shell 和编辑器中使用，但看来并非如此。

== 命令面板

不过，有一个一致的快捷键：#kbd("Cmd+Shift+?") 切换“命令面板”，即对应用程序所有菜单的模糊搜索，很像 Emacs 中的 `M-x`。有趣的是，在 Linux 上，我使用 Vivaldi 浏览器就只是为了得到类似 `M-x` 的界面，而在 Mac 上，作为操作系统设计的自然结果，这是开箱即有的。能够用 #kbd("Cmd+Shift+?")、“pin”、#kbd("Enter") 来固定标签页，真是不错。在有专门命令面板的应用程序中，我覆盖 #kbd("Cmd+Shift+?")，让它使用应用程序自己的命令，而且我的 Moonlander 上甚至有这个快捷键的专用按键。

== 游戏

比预期的好得多！我得知了两件事：

#emph[第一]，如今的 Mac 有相当强大的 GPU。例如，《博德之门 3》带着所有花哨的图形原生运行，毫无问题。硬件显然是具备的，虽然软件并不总是具备。

但#emph[第二]，Windows 模拟层非常成熟。例如，《流放之路 2》的 Windows 版本直接就能用。

当然，《异星工厂》有原生版本。

其实，我发现自己如今比使用 Linux/Windows 双启动时玩得更多：安静而又比较凉快的笔记本电脑，为体验增色不少！

#divider

目前就这么多！关于真正地作远程开发，还有一些额外的诀窍，但那要等专门的文章，在此期间可以看看#link("https://peter.bourgon.org/blog/2011/04/27/remote-development-from-mac-to-linux.html")[这个]。
