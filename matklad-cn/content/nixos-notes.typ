#import "../common.typ": *

= NixOS 笔记 <matklad-nixos-notes>

#note[原文：#link("https://matklad.github.io/2017/03/25/nixos-notes.html")[NixOS Notes]，2017 年 3 月 25 日发布。]

我最近买了一台新笔记本电脑，正好借机重新审视一下我的 #link("http://nixos.org/")[NixOS] 配置。

和往常一样，有些凑合的办法和不那么显而易见的事情，我想记录下来，以备万一 :)

== 不能用，就更新

我起初试着安装稳定版 16.09，但 live CD 没能正常启动 X 服务器。换用当时还是测试版的 17.03，问题就轻松解决了。

== UEFI

这是我第一台用 #link("https://en.wikipedia.org/wiki/Unified_Extensible_Firmware_Interface")[UEFI] 而不是 BIOS 的机器。一切都直接能用，让我又惊又喜。文档中关于 UEFI 只有短短一段，但需要的全在里面了。我这边唯一的小波折，是同时启用了 GRUB 和 `systemd-boot`：其实根本不需要 GRUB，`system-boot` 就是一个包办一切的引导加载程序。

== 不能用，就先解决显而易见的问题

全部装完之后，迎接我的不是桌面环境，而是一片空白的屏幕（用 live CD 时一切正常）。我调试了很久很久，而修正的办法却极其简单：在 `xserver` 的配置中加上 `videoDrivers = [ "intel" ];`，再把 `"noveau"` 加到 `blacklistedKernelModules` 中。

== Rust

据我所知，nix 是管理 Linux 桌面的最佳方式，而 #link("https://github.com/rust-lang-nursery/rustup.rs")[rustup] 是管理 Rust 工具链最方便的方式。可惜，让 rustup 与 NixOS 和睦相处并不容易（更新：nixpkgs 现在已经打包了 rustup，直接能用）。rustup 会下载编译器和 Cargo 的二进制文件，但 NixOS 没有常规的加载器，所以无法运行未经修改的二进制文件。

我想出的解决办法是一个可怕的 hack，与 NixOS 的一切理念背道而驰。请看：

```nix
environment.extraInit = let loader = "ld-linux-x86-64.so.2"; in ''
  export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:/run/current-system/sw/lib:${pkgs.stdenv.cc.cc.lib}/lib"
  ln -fs ${pkgs.stdenv.cc.libc.out}/lib/${loader} /lib64/${loader}
'';
```

它让为 x64 Linux 编译的二进制文件看得见加载器和共享库（rustup 需要 `zlib`）。

== IDEA

还有一个软件，我希望比其他软件包更新得更勤一些，那就是 #link("https://www.jetbrains.com/idea/")[IntelliJ IDEA]（我写不少 Kotlin 和 Rust）。NixOS 有一个极其方便的机制可以做到：#link("https://nixos.org/wiki/Nix_Modifying_Packages#Overriding_Existing_Packages")[`packageOverrides`]。我的 `~/nixpkgs/config.nix` 如下：

```nix
{
  packageOverrides = pkgs: rec {
    idea-community = let
      version = "2017.1";
      sha256 = "750b517742157475bb690c1cc8f21ac151a754a38fec5c99a4bb473efd71da5d";
    in
      pkgs.idea.idea-community.overrideDerivation (attrs: rec {
        inherit version;
        name = "idea-community-${version}";
        src = pkgs.fetchurl {
          inherit sha256;
          url = "https://download.jetbrains.com/idea/ideaIC-${version}.tar.gz";
        };
      });
  };
}
```

这样就能在稳定的 NixOS 通道上使用最新的 IDEA。
