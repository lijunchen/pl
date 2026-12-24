#import "../common.typ": *

= 今日所学：NixOS 的 dotfiles 符号链接 <matklad-symlinking-nixos-dotfiles>

#note[原文：#link("https://matklad.github.io/2026/05/21/symlinking-nixos-dotfiles.html")[TIL: Symlinking NixOS Dotfiles]，2026 年 5 月 21 日发布。]

在 NixOS 上管理 dotfiles 的标准答案是 #link("https://github.com/nix-community/home-manager")[home-manager]。我从来没有用过它，由于两条审美上的反对意见和一条实际的反对意见：

- 我避免使用依赖，特别是在 nix 中，它在依赖管理方法的数目上可以与 Python 匹敌。
- home-manager 只为当前用户安装包，这在非 NixOS 系统上是合理的。但在单用户的桌面系统上，我更喜欢只有一组包。
- 把 dotfiles 的事实来源放在 nix store 中，就要求重新构建系统才能改变配置，这妨碍了 Emacs 风格的直接摆弄。

我喜欢的做法是，把 dotfiles 与 `flake.nix` / `configuration.nix` 存储在同一个仓库中，并就地创建符号链接。

这里的问题是，NixOS 似乎没有“原生的”方法来说明 `/a/b/c` 应当是指向 `/c/d/e` 的符号链接。或者说，其实有？

如果#link("https://search.nixos.org/options?query=symlink")[在选项中搜索] `symlink`，就会得知 #link("https://search.nixos.org/options?query=environment.etc#show=option%253Aenvironment.etc")[`environment.etc`]，它允许配置符号链接，但只能用于 `/etc` 中的东西，不能用于 `~/.config`。

对后者，可以使用 #link("https://www.gnu.org/software/stow/")[gnu stow] 或其他某个 dotfiles 链接管理器，但#emph[只是]管理符号链接这个问题的复杂性，不值得再加一个依赖。#link("https://github.com/matklad/config/blob/346afb44f0cc50a04b8e7008ab389a90a1dfdd0f/xtool/src/autostart.rs#L75-L105")[手工来做]就可以了。

但是，这个以声明方式配置系统的框架，如果也能让你以声明方式配置符号链接，岂不是很好？原来这是可能的，只不过要绕个弯。名字起得不恰当的 #link("https://www.man7.org/linux/man-pages/man8/systemd-tmpfiles.8.html")[systemd-tmpfiles] 允许由声明式的配置来创建符号链接，而可以用 NixOS 来#link("https://search.nixos.org/options?channel=25.11&query=systemd.tmpfiles.rules")[配置] `systemd-tmpfiles` 本身（感谢 #link("https://discourse.nixos.org/t/managing-config-files-why-not-use-mkoutofstoresymlink-for-everything/77643/21")[NobbZ]！）。

例如，如果我想把 `~/dotfiles/git/config` 链接到 `.config/git/config`：

```nix
{
  systemd.tmpfiles.rules = [
    "L+ /home/matklad/.config/git/config - - - - /home/matklad/dotfiles/git/config"
  ];
}
```

它与定制的脚本或#link("https://github.com/feel-co/smfh")[更专用的东西]相比如何，我目前没有看法。
