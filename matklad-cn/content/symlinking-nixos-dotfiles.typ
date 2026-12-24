#import "../common.typ": *

= 今日所学：NixOS 的 dotfiles 符号链接 <matklad-symlinking-nixos-dotfiles>

#note[原文：#link("https://matklad.github.io/2026/05/21/symlinking-nixos-dotfiles.html")[TIL: Symlinking NixOS Dotfiles]，2026 年 5 月 21 日发布。]

在 NixOS 上怎样管理 dotfiles，标准答案是 #link("https://github.com/nix-community/home-manager")[home-manager]。我从来没有用过它，理由有三条，两条是审美上的，一条是实际的：

- 我尽量不用依赖，在 nix 中尤其如此：管理依赖的方法之多，nix 可以与 Python 匹敌。
- home-manager 只为当前用户安装包，这在非 NixOS 系统上是合理的。但在只有一个用户的桌面系统上，我更喜欢只有一组包。
- 如果 dotfiles 以 nix store 中的为准，那么要改变配置，就得重新构建系统，没法像 Emacs 那样随手摆弄。

我喜欢的做法是，把 dotfiles 与 `flake.nix` / `configuration.nix` 放在同一个仓库中，再在原来的位置上创建符号链接。

问题是，要说明 `/a/b/c` 应当是指向 `/c/d/e` 的符号链接，NixOS 似乎没有“原生的”方法。又或者，其实有？

如果#link("https://search.nixos.org/options?query=symlink")[在选项中搜索] `symlink`，就会得知 #link("https://search.nixos.org/options?query=environment.etc#show=option%253Aenvironment.etc")[`environment.etc`]，它允许配置符号链接，但只能用于 `/etc` 中的东西，不能用于 `~/.config`。

对后者，可以使用 #link("https://www.gnu.org/software/stow/")[gnu stow] 或别的 dotfiles 链接管理器，但#emph[只]为管理符号链接就再加一个依赖，不值得。#link("https://github.com/matklad/config/blob/346afb44f0cc50a04b8e7008ab389a90a1dfdd0f/xtool/src/autostart.rs#L75-L105")[手工来做]就可以了。

不过，NixOS 本来就是以声明方式配置系统的框架，如果符号链接也能这样配置，岂不是很好？原来这是可能的，只不过要绕个弯。#link("https://www.man7.org/linux/man-pages/man8/systemd-tmpfiles.8.html")[systemd-tmpfiles]（名字起得很不恰当）可以按照声明式的配置来创建符号链接，而 `systemd-tmpfiles` 本身又可以用 NixOS 来#link("https://search.nixos.org/options?channel=25.11&query=systemd.tmpfiles.rules")[配置]（感谢 #link("https://discourse.nixos.org/t/managing-config-files-why-not-use-mkoutofstoresymlink-for-everything/77643/21")[NobbZ]！）。

例如，如果我想把 `~/dotfiles/git/config` 链接为 `.config/git/config`：

```nix
{
  systemd.tmpfiles.rules = [
    "L+ /home/matklad/.config/git/config - - - - /home/matklad/dotfiles/git/config"
  ];
}
```

这样做，与自己写的脚本或者#link("https://github.com/feel-co/smfh")[更专门的工具]相比如何，我目前没有看法。
