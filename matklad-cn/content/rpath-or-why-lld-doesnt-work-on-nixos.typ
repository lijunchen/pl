#import "../common.typ": *

= RPATH，或者为什么 lld 在 NixOS 上不能用 <matklad-rpath-or-why-lld-doesnt-work-on-nixos>

#note[原文：#link("https://matklad.github.io/2022/03/14/rpath-or-why-lld-doesnt-work-on-nixos.html")[RPATH, or why lld doesn't work on NixOS]，2022 年 3 月 14 日发布。]

我学到了一件但愿自己不知道的事。作为报复，我要把它写下来，好让你，我亲爱的读者，也知道这件事。除非你对 Rust、NixOS 和动态链接三者全都感兴趣，而且有些经验，否则多半会想跳过本文。

== 问题

我使用 NixOS 和 Rust。链接 Rust 代码时，我很想使用 LLVM 的链接器 lld，因为它快得多。可惜，这常常导致在运行所得的二进制文件时出错：

```
error while loading shared libraries: libbla.so.92:
cannot open shared object file: No such file or directory
```

让我们来看看这是怎么回事！

== 基线

我们用 `evdev-rs` 作为贯穿全文的例子。它是 Linux 上 evdev 共享库的绑定。首先，用默认的链接器构建它，这直接就能用（哈哈，才不是呢，这可是 NixOS）。

获取这个 crate：

```console
$ git clone git@github.com:ndesh26/evdev-rs.git
$ cd evdev-rs
```

并运行示例：

```console
$ cargo run --example evtest
    Updating crates.io index
  Downloaded libc v0.2.120
  Downloaded 1 crate (574.7 KB) in 1.10s
   Compiling cc v1.0.73
   Compiling pkg-config v0.3.24
   Compiling libc v0.2.120
   Compiling log v0.4.14
   Compiling cfg-if v1.0.0
   Compiling bitflags v1.3.2
   Compiling evdev-sys v0.2.4
error: failed to run custom build command for `evdev-sys`
<---SNIP--->
  Couldn't find libevdev from pkgconfig
<---SNIP--->
```

这当然不会直接就能用，而是吐出巨长的错误信息，其中包含一行重要的内容：我们缺少 `libevdev` 库。由于这是 NixOS，我们不会野蛮地把它安装到全局，而是用 `nix-shell` 创建一个隔离的环境：

#listing(cap: [shell.nix])[
```nix
with import <nixpkgs> {};
mkShell {
    buildInputs = [
        pkg-config
        libevdev
    ];
}
```
]

并激活它：

```console
$ nix-shell
```

这个环境给了我们两样东西：`pkg-config` 二进制文件和 `evdev` 库。`pkg-config` 可以算是 UNIX 上的半个 C 包管理器：它不能安装库，但能帮助定位库。让我们向它询问 `libevdev`：

```console
$ pkg-config --libs libevdev
-L/nix/store/62gwpvp0c1i97lr84az2p0qg8nliwzgh-libevdev-1.11.0/lib -levdev
```

本质上，它把库的短名字（`libevdev`）解析为库所在目录的完整路径：

```console
$ exa -l /nix/store/62gwpvp0c1i97lr84az2p0qg8nliwzgh-libevdev-1.11.0/lib
libevdev.la
libevdev.so -> libevdev.so.2.3.0
libevdev.so.2 -> libevdev.so.2.3.0
libevdev.so.2.3.0
pkgconfig
```

`libevdev.so.2.3.0` 文件是真正的动态库。那些符号链接是 C 包管理器的另一小部分，实现了大致的 semver：版本要求 `libevdev.so.2` 解析为版本 `libevdev.so.2.3.0`。

总之，这已足够好用，使我们终于能运行示例了：

```console
$ cargo run --example evtest
    Finished dev [unoptimized + debuginfo] target(s) in 0.01s
     Running `target/debug/examples/evtest`
Usage: evtest /path/to/device
```

成功！

好——吧，现在让我们来做一开始就想做的事，把 cargo 配置成使用 `lld`，以获得快如闪电的链接速度。

== lld

需要写进 `.cargo/config` 的咒语是（承蒙 \@lnicola 提供）：

```toml
[build]
rustflags = ["-Clink-arg=-fuse-ld=lld"]
```

解释一下：

- `-C` 设置代码生成选项 `link-arg=-fuse-ld=lld`。
- `link-arg` 的意思是，`rustc` 会把“-fuse-ld=lld”传给链接器。
- 由于链接器一点也不令人困惑，这里的“链接器”其实是整个 gcc/clang。也就是说，`rustc` 不直接调用链接器，而是调用 `cc`，再由#emph[它]去调用链接器。
- 所以，`-fuse-ld`（与 `-C` 不同，我#emph[认为]这是一个不可分割的选项，而不是 `-f use-ld`）是 gcc/clang 的参数，要求它使用 `lld` 链接器。
- 还请注意，是 `lld` 而不是 `ldd`；令人困惑的是，后者也存在，做的却是完全不同的事。

总之，最终的结果是，我们把链接器从 `ld`（默认的、慢的 GNU 链接器）换成了 `lld`（快的 LLVM 链接器）。

而这就出问题了！

#emph[构建]代码仍然正常：

```console
$ cargo build --example evtest
   Compiling libc v0.2.120
   Compiling pkg-config v0.3.24
   Compiling cc v1.0.73
   Compiling log v0.4.14
   Compiling cfg-if v1.0.0
   Compiling bitflags v1.3.2
   Compiling evdev-sys v0.2.4 (/home/matklad/tmp/evdev-rs/evdev-sys)
   Compiling evdev-rs v0.5.0 (/home/matklad/tmp/evdev-rs)
    Finished dev [unoptimized + debuginfo] target(s) in 2.87s
```

但#emph[运行]二进制文件失败了：

```console
$ cargo run --example evtest
    Finished dev [unoptimized + debuginfo] target(s) in 0.01s
     Running `target/debug/examples/evtest`
target/debug/examples/evtest: error while loading shared libraries:
libevdev.so.2: cannot open shared object file: No such file or directory
```

== rpath

好，现在怎么办？现在，让我们来理解为什么第一个例子，即使用 `ld` 而不是 `lld` 的那个，不可能奏效 :-)

提醒一下，我们使用的是 NixOS，所以没有 `/usr/lib` 那样的全局文件夹来存放所有的共享库。回到 `pkgconfig` 的例子，

```console
$ pkg-config --libs libevdev
-L/nix/store/62gwpvp0c1i97lr84az2p0qg8nliwzgh-libevdev-1.11.0/lib -levdev
```

`libevdev.so` 深藏在散列值之后。所以，在编译时，需要 `pkg-config` 二进制文件，由 `libevdev` 这个名字得到实际的位置。

然而，由于这是动态库，我们不仅在编译时需要它，在运行时也需要它。在运行时，加载器（也称为动态链接器（它的二进制文件名大概是 `ld-linux-x86-64.so`，但尽管有 `.so` 后缀，它却是可执行文件（我没开玩笑，这东西确实就是这么令人困惑）））会加载可执行文件连同它所需的共享库。通常，加载器在众所周知的位置查找库，如上面提到的 `/usr/lib` 或 `LD_LIBRARY_PATH`。所以，我们需要#emph[某种东西]来告诉加载器，`libevdev` 位于 `/nix/store/$HASH/lib`。

这某种东西就是 rpath（也称为 RUNPATH），它大体上就是 `LD_LIBRARY_PATH`，只不过硬编码在可执行文件中。可以用 `readelf` 来查看程序的 rpath。

用默认链接器链接二进制文件时，结果如下（为清楚起见略作编辑）：

```console
$ readelf -d target/debug/examples/evtest | rg PATH
 0x000000000000001d (RUNPATH)            Library runpath: [
    /nix/store/a9m53x4b3jf6mp1ll9acnh55lnx48hcj-nix-shell/lib64
    /nix/store/a9m53x4b3jf6mp1ll9acnh55lnx48hcj-nix-shell/lib
    /nix/store/62gwpvp0c1i97lr84az2p0qg8nliwzgh-libevdev-1.11.0/lib
    /nix/store/z56jcx3j1gfyk4sv7g8iaan0ssbdkhz1-glibc-2.33-56/lib
    /nix/store/c9f15p1kwm0mw5p13wsnvd1ixrhbhb12-gcc-10.3.0-lib/lib
]
```

果然，我们看到 `libevdev` 的路径就在那里！

使用 `rustflags = ["-Clink-arg=-fuse-ld=lld"]` 时，结果就不同了，rpath 中没有这个库：

```
0x000000000000001d (RUNPATH)            Library runpath: [
    /nix/store/a9m53x4b3jf6mp1ll9acnh55lnx48hcj-nix-shell/lib64
    /nix/store/a9m53x4b3jf6mp1ll9acnh55lnx48hcj-nix-shell/lib
]
```

到这里，我想我们已经知道是怎么回事了。回顾一下：

- 不论用 `ld` 还是 `lld`，编译时都没有问题，因为 `pkg-config` 帮助编译器找到了库。
- 在运行时，用 `lld` 链接的程序找不到共享库，而用 `ld` 链接的程序能正常工作。
- 两个二进制文件的区别，在于二进制文件自身中 rpath 的值。`ld` 不知怎的设法把包含库路径的 rpath 加了进去。正是这个 rpath，使加载器能在运行时定位到库。

一个有意思的观察：NixOS 上的动态链接并不#emph[完全]是动态的。因为可执行文件预期在特定的、以库自身的散列值标记的位置找到共享库，所以不可能#emph[只]升级磁盘上的 `.so`，就让所有二进制文件都用上它。

== 谁来设置 rpath？

到这里，只剩下一个问题：

为什么？

为什么其中一个二进制文件里会有那个神奇的 rpath？答案很简单：要设置 rpath，就在编译时把 `-rpath /nix/store/...` 标志传给链接器。然后，链接器就直接把指定的字符串作为 rpath 字段嵌入可执行文件，并不对它作任何检查。

神奇的、hack 的部分就在这里：把 `-rpath` 参数加到链接器命令行的，是 NixOS 的包装脚本！也就是说，NixOS 上的 `ld` 不是真正的 ld，而是一个 shell 脚本，它在各处作一些额外的手脚，其中就包括 rpath：

```console
$ cat (which ld)
<---SNIP--->

# Three tasks:
#
#   1. Find all -L... switches for rpath
#
#   2. Find relocatable flag for build id.
#
#   3. Choose 32-bit dynamic linker if needed
declare -a libDirs
<---SNIP--->
        case "$prev" in
            -L)
                libDirs+=("$p")
                ;;
<---SNIP--->

    for dir in ${libDirs+"${libDirs[@]}"}; do
        <---SNIP--->
                extraAfter+=(-rpath "$dir")
        <---SNIP--->
    done
<---SNIP--->
/nix/store/sga0l55gm9nlwglk79lmihwb2bpv597j-binutils-2.35.2/bin/ld \
    ${extraBefore+"${extraBefore[@]}"} \
    ${params+"${params[@]}"} \
    ${extraAfter+"${extraAfter[@]}"}
```

这个包装脚本里的内容很多，但就我的理解，与我们有关的是：在编译时以 `-L` 传入的一切，都会嵌入二进制文件的 rpath，这样在运行时也能使用。

现在，来看看 `lld` 的包装：

```console
$ cat (which lld)
@@@@@@@TT@@pHpH<<E8o	8o	wN:HgPHwHpp@p@ @@  Stdpp@p@ Ptd@G@@QtdRtd/nix/store/4s21k8k7p1mfik0b33r2spq5hq7774k1-glibc-2.33-108/lib/ld-linux-x86-64.so.2GNUGNU r	\X
0F                                                                                                                                                                        <C5`
Bx	rZ1V3	y
```

哈哈，才没有呢，根本没有包装！与 `ld` 不同，NixOS 上的 `lld` 是货真价实的二进制文件，这就是我们享受不到好东西的原因！这个问题由 nixpkgs 仓库的 issue \#24744 跟踪 :)

更新：

所以……原来 NixOS 上不止有一个 `lld`。有 `pkgs.lld`，也就是我在本文中一直使用的那个。还有 `pkgs.llvmPackages.bintools` 包，其中也包含 `lld`。而那个版本确实包装在设置 rpath 的 shell 脚本中，与 `ld` 一样。

也就是说，`pkgs.lld` 是错误的 `lld`，正确的是 `pkgs.llvmPackages.bintools`。
