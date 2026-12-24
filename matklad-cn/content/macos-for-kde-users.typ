#import "../common.typ": *

= 写给 KDE 用户的 MacOS <matklad-macos-for-kde-users>

#note[原文：#link("https://matklad.github.io/2025/02/23/macos-for-kde-users.html")[MacOS for KDE Users]，2025 年 2 月 23 日发布。]

我从 2012 年前后起一直使用 Linux（先是 Arch，从 2015 年起是 NixOS），如今换到了 MacOS。本文记录我的经验。

我喜欢当专家级的用户：对每天使用的工具，我会花时间弄懂它们怎样工作，努力学会每一个技巧。偶尔，我会干脆自己造一个。我既是工具的制造者，又是工具的使用者，在我看来，精髓在于：

工具的作者是世界上最懂相应领域的专家。他们公然无视 #link("https://xkcd.com/1205/")[xkcd:\//1205]，花费自己的大量时间来弄清什么行得通、什么行不通，然后把这些知识写进工具，供所有用户免费使用。身为工具的作者，你的目标是把自己的专长传授给用户，从而大规模地节省时间。身为工具的使用者，成功之道是学会工具本来的用法，而不是把它塑造成#emph[你]认为有用的样子。

所以，换到 MacOS 时，我真的很想#emph[领会]系统背后的想法，而不是把它弄成拙劣的 Linux 克隆。我没有成功：面向我这种人的资料，要么不存在，要么用 Google 搜不到。唯一的例外是下面这篇极其出色、强烈推荐的文章：

#link("https://blog.xoria.org/macos-tips/")

（它的出现，部分要归功于我的牢骚 :）

那么，让我把自己学到的东西补充上去！

== 为什么要换？

相比 Linux，更喜欢 Mac 的理由，有些与十年前相同：

硬件的做工略好一些。MacBook 是一块强大的长方形石板，这种设计由斯坦利·库布里克发明，此后从未有人超越。PC 笔记本电脑一般要么性能不足，要么像一棵挂满 LED 的圣诞树。磁吸充电器很不错，朝接口的大致方向一扔就能接上，被电线绊一下也同样轻松地断开。笔记本电脑的扬声器是真的听得见的。诸如此类。

软件往往更经常地直接就能用！有意思的是，这一点居然没有变，虽然 Linux 肯定有了进步！现在 Wi-Fi 往往开箱即用，而我记得，它在 10 年前让人非常头痛。但外设变得更复杂了：如今有几个摄像头、三个麦克风，还要管理一些蓝牙设备，这些加在一起，在 Linux 上仍然很痛苦。

不过，这两点在许多年前就已如此，却没有把我引诱到黑暗面。

那么，变化了的是下面这些：

CPU 有了突飞猛进的提高。它非常快、非常凉、非常安静，耗电非常少。这其实正是我最近几台 Linux 机器最让我恼火的地方：计算能力提高了，噪音也明显大了许多。

我在心理上已经准备好改用远程开发。也就是说，在此之前，我把笔记本电脑看作主要的开发机器，所有的编译和测试都由它来做，理想情况下还应当有几分像部署环境。现在，我把它看作瘦客户端，只存放代码和编辑器，不一定#emph[运行]我所构建的东西。真正的工作则发生在某台面目模糊的“远程机器”上。

一个典型的例子：最初开发 IntelliJ Rust 和 rust-analyzer 时，要重现 Windows 特有的 bug，我的办法是重启到我那个（游戏用的）Windows，在那里工作。我对这种做法越来越不满，因为我只是偶尔使用这个操作系统，却得在上面重建我那非常舒适的开发环境。此外，还有安全方面的顾虑：让 Windows 系统轻易就能访问我的 SSH 密钥，我不放心。

于是后来，我换了一种做法：不启动真正的 Windows，而是在 Linux 机器上启动 Windows 虚拟机。而且关键的是，真正的开发仍在 Linux 宿主机上进行，Windows 只用来运行代码。

我打算在 Mac 上也这样作开发：Mac 只负责代码编辑器的 GUI，至于我所开发的代码究竟在哪台机器上运行，则无所谓。

同样重要的是，我们作远程开发的#emph[方式]似乎正在慢慢变好。传统的方法（ssh 和 X 转发）是在远程主机上运行目标应用程序，然后透明地来回传输界面和用户交互。它效果不佳，道理就像不能透明地用 RPC 来替换同步函数调用一样：延迟是存在的，失败是存在的，状态同步是存在的。明明是分布式系统，假装它不是，并没有用处。

我#emph[认为]，更有成效的远程开发方式是，让应用程序在本地运行，但明确地知道另有一台计算机。VS Code 或 WezTerm 这样的较新的应用程序，就是这样工作的。可惜，我们还没有一个按照这些原则工作的好 shell（或者干脆说，根本没有好的 shell，不过我有点扯远了，趁还停得下来，就此打住）。

总之，快速的 CPU，加上对远程开发的新关注，打动了我，我现在是 Mac 用户了。

== 管理软件

用了多年 NixOS 之后，我确信以下两项功能很有用：

- 机器上装了哪些软件，有一份规范的、人可以阅读的列表，放在 git 仓库中，能高保真地重现特定的配置。
- 能够临时安装软件，一旦不再使用，就自动删除，不留痕迹。

对 Nix 怎样实现这些想法，我不太满意：它是现有最好的，但仍然不够好。此外，虽然 Nix 在 MacOS 上也能用，但那就是在与平台对抗。

所以我还是用 homebrew。关键在于，我用 Brewfile 来声明要装哪些包。我强烈推荐这篇文章：

#link("https://matthiasportzel.com/brewfile/")

太长不看版是，我运行

```console
brew bundle install --cleanup --file=~/config/Brewfile --no-lock
```

所安装的软件就会与配置文件中所列的同步。如果想临时安装某个应用程序，就用“普通的” `brew install` 命令，下一次运行 `brew bundle install` 时，它就会自动删除。

每次都输入整条命令，很快就会厌烦（即使 `fish` shell 有智能历史），所以我还写了一个小小的 Rust 工具来管理我的配置，它毫无想象力地叫做 `config`（#link("https://github.com/matklad/config/blob/master/tools/config/src/main.rs")[源代码]），可以这样用：

```console
$ config brew # 运行 bundle install。
$ config edit # 在编辑器中打开配置。
$ config link # 为 dotfiles 创建符号链接。
```

与在 NixOS 中一样，我不用 home-manager 或 gnu stow 之类的花哨东西来管理 dotfiles，只有一个小小的脚本，把 dotfiles 仓库中的配置链接到各种工具去找设置的地方。

== 没有 lockfile

虽然 Brewfile 支持 lockfile，但我没有使用。我的理由如下。在 GNU/Linux 系统中，真正可以依靠的部分是内核：它保证接口稳定，还有专人把关。其他一切都是由许多不同的组件组合而成的，维护者各不相同，稳定程度也不一。关键在于，构建面向用户的桌面软件时，要用到的接口大多在内核之外。所以，#emph[真的]需要用 nix 来钉住#emph[一切]，这样，即使 X/wayland 在更新之后出了问题，至少还可以毫无痛苦地回滚。

在 Mac 上，基本系统包含的东西要多得多。我实际上不必担心浏览器会出问题，因为它由 Apple 交付，而 Apple 当然有足够的组织能力，让升级平稳进行。

所以，容易出问题的只有最终的应用程序本身。而对它们来说，把一切都锁得死死的，我想好处不大。

到目前为止，还没有遇到反例，系统或软件的升级都很平稳。有一次，由于我的键盘布局不是 QWERTY，Ghostty 升级之后出了问题，但降级很容易，只要

```
curl https://raw.githubusercontent.com/Homebrew/homebrew-cask/99378d4eaa63a12947b8eccd526a6d9d27564cce/Casks/g/ghostty.rb > ghostty.rb
brew uninstall ghostty && brew install --cask ./ghostty.rb
```

说到布局，重启之后，怎样在登录屏幕上使用我的布局（workman），我还没有弄清。

== 管理窗口

在管理窗口方面，我的习惯有点古怪。我不使用平铺式窗口管理器，#emph[而且]只使用单个显示器（把笔记本电脑接到外部显示器时，我会合上盖子）。我一次只能用一个应用程序，而且喜欢让它全屏。所以，我需要的与其说是窗口管理，不如说是在全屏应用程序之间快速切换。

Windows 7 用两项功能完美地满足了这种用法：

#emph[第一]，可以把若干应用程序固定在开始菜单旁边，然后用 #kbd("Win + 1")、#kbd("Win + 2")、#kbd("Win + 3") 来切换。按下快捷键时，如果应用程序还没有运行，就启动它，否则就把它的窗口提到最前面。

#emph[第二]，Windows 7 实现了轻量的平铺：#kbd("Win + Up") 最大化窗口，而 #kbd("Win + Left") 和 #kbd("Win + Right") 把它平铺到屏幕的相应一半。

如今 MacOS 也自带类似的轻量平铺，所以这一点不错。

不过，自带的应用程序切换并不好用。你可以让应用程序全屏，占据整个虚拟桌面。但令人恼火的是，在这样的全屏应用程序之间切换，会触发没法关闭的动画。我记得，十多年前在工作用的 Mac 上，我就为此苦苦挣扎过，所以至少，接口的稳定性令人欣慰（不过说真的，也许我记错了，但 Mac OS 看起来与许多年前几乎一模一样，这#emph[是]好事）。

好在，用 #link("https://www.hammerspoon.org")[hammerspoon] 编写脚本，就能非常容易地实现我想要的功能：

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

把它与 Linux 上的同类脚本作比较，很有启发：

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

在 Linux 上，我不得不把好几样东西串起来：

- 用 `wmctrl` 列出窗口，
- 用一个 hack 来运行二进制文件，等待一段时间，再找到它的窗口，让它获得焦点，
- 用 `xbindkeys` 设置快捷键，
- 用 `bash` 来运行这一切。

当然，换到 wayland 之后，Linux 版本就失效了。

所以，虽然在这方面，Mac 自带的功能不如 Windows 7 或 KDE（后者如今也内置了这项功能），但要让它做我想做的事，其实比 Linux 更容易！再说一次，桌面软件有稳定的接口，非常有帮助！

与此类似，在 Linux 上，我得用 `ctrlc` / `ctrlv` 这两个命令行别名，来包装操作剪贴板的工具，而在 Mac 上，`pbcopy` / `pbpaste` 不加任何参数就能满足我的需要。

== 键盘

多年前，我换到了#link("https://manybutfinite.com/post/home-row-computing/")[基准键位行计算]，这是对我的工作流程最大的改进之一。道理很简单：方向键是最常用的键之一，可是要按它们，手腕就得完全离开基准键位行。Emacs 的 #kbd("ctrl+n")、#kbd("ctrl+p")、#kbd("ctrl+f")、#kbd("ctrl+b") 虽然可怕，但连它们也比方向键好，因为不会打断打字的节奏。

但你完全可以把方向键放到基准键位行上！一种简单的办法是，在设备层面上把 #kbd("Caps Lock + hjkl") 当作方向键。或者像我如今这样，用 #kbd("space + ijkl")。如果使用像 Moonlander 那样的可编程键盘，这种功能是理所当然的。但普通的笔记本电脑键盘也可以做到，而且在那里更有价值！

MacOS 上这方面的标准应用程序是 #link("https://karabiner-elements.pqrs.org")[Karabiner-Elements]。它由两部分组成。一是提供虚拟键盘的驱动程序，据我了解，它极其出色，其他同类项目也都用它。二是用来配置这个驱动程序的 GUI……

我本来下定决心使用 Mac 原生的 karabiner，而不用任何来自 Linux 的入侵者，但它的 GUI 部分实在不好。配置键盘是 GUI 的#emph[绝佳]用例。例如，Moonlander 的配置工具就是一流的：

#link("https://configure.zsa.io/moonlander/layouts/default/latest/0")

但 Karabiner 其实没有这种 GUI。不用 GUI，也可以用 JSON 来配置，但那是我见过的最冗长的 JSON 配置格式，根本没法直接使用。

所以，我用的还是在 Linux 上的那个办法，即 #link("https://github.com/jtroo/kanata")[kanata]。它是一个可爱的 Rust 工具，用简单的 S 表达式来配置。它最近开始支持 Mac，使用的就是上述来自 Karabiner 项目的驱动程序。当时还没有人为 Mac 打包，所以#link("https://github.com/Homebrew/homebrew-core/pull/196811")[我把它加到了 homebrew]，这相当容易（绝对比弄清怎样用 nix 打包东西更容易）。如果你好奇，下面是我使用的配置：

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

fn/地球键有些古怪，所以我得手工把媒体控制键重新加进去。

== 标准快捷键

Mac 有一个很酷的地方：前面提到的 Emacs 快捷键，如 #kbd("ctrl+a") 或 #kbd("ctrl+e")，几乎处处都能用。只是几乎：#emph[好像]它们在 Slack 中就不起作用？这不是 Mac 的过错，但仍然使它们的用处打了不少折扣。

类似地，移到行首的“正常”按法，究竟是 #kbd("Home") 还是 #kbd("Cmd+Left")，也有些分歧。我用下面的 `DefaultKeyBinding.Dict` 文件解决了：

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

总的来说，我对 Mac 的一大期望，是整个系统的快捷键保持一致，但这没有完全实现。例如，我本来希望垂直分屏和水平分屏有标准的快捷键，在 shell 和编辑器中都能用，但看来并非如此。

== 命令面板

不过，有一个快捷键倒是一致的：#kbd("Cmd+Shift+?") 打开或关闭“命令面板”，它可以模糊搜索应用程序的所有菜单，很像 Emacs 中的 `M-x`。有趣的是，在 Linux 上，我用 Vivaldi 浏览器，就只是为了得到类似 `M-x` 的界面，而在 Mac 上，这是操作系统的设计自然带来的，开箱即有。依次按 #kbd("Cmd+Shift+?")、“pin”、#kbd("Enter") 就能固定标签页，真是不错。有些应用程序有专门的命令面板，我就把 #kbd("Cmd+Shift+?") 改绑到它自己的命令，我的 Moonlander 上甚至有一个专门的键对应这个快捷键。

== 游戏

比预期的好得多！我了解到两件事：

#emph[第一]，如今的 Mac 有相当强大的 GPU。例如，《博德之门 3》可以原生运行，所有花哨的画面效果都在，毫无问题。硬件显然已经具备，虽然软件并不总是跟得上。

但#emph[第二]，Windows 模拟层非常成熟。例如，《流放之路 2》的 Windows 版本直接就能用。

当然，《异星工厂》有原生版本。

其实，比起当年 Linux/Windows 双启动的时候，我现在玩得更多了：安静而又比较凉快的笔记本电脑，为体验增色不少！

#divider

目前就这么多！关于怎样真正作远程开发，还有一些诀窍，但那要等另写一篇文章，在此期间可以看看#link("https://peter.bourgon.org/blog/2011/04/27/remote-development-from-mac-to-linux.html")[这个]。
