#import "../common.typ": *

= 最糟糕的 Zig 版本管理器 <matklad-the-worst-zig-version-manager>

#note[原文：#link("https://matklad.github.io/2023/06/02/the-worst-zig-version-manager.html")[The Worst Zig Version Manager]，2023 年 6 月 2 日发布。]

#listing(cap: [./getzig.ps1])[
```
#!/bin/sh
echo `# <#`

mkdir -p ./zig

wget https://ziglang.org/download/0.10.1/zig-linux-x86_64-0.10.1.tar.xz -O ./zig/zig-linux-x86_64-0.10.1.tar.xz
tar -xf ./zig/zig-linux-x86_64-0.10.1.tar.xz -C ./zig --strip-components=1
rm ./zig/zig-linux-x86_64-0.10.1.tar.xz

echo "Zig installed."
./zig/zig version

exit
#> > $null

Invoke-WebRequest -Uri "https://ziglang.org/download/0.10.1/zig-windows-x86_64-0.10.1.zip" -OutFile ".\zig-windows-x86_64-0.10.1.zip"
Expand-Archive -Path ".\zig-windows-x86_64-0.10.1.zip" -DestinationPath ".\" -Force
Remove-Item -Path " .\zig-windows-x86_64-0.10.1.zip"
Rename-Item -Path ".\zig-windows-x86_64-0.10.1" -NewName ".\zig"

Write-Host "Zig installed."
./zig/zig.exe version
```
]

#display[#link("https://github.com/matklad/hello-getzig")]

较长的版本：

Zig 让我深有共鸣的价值观之一，是对依赖的审慎态度。Zig 努力不对环境要求太多，使得只要能运行 `zig version`，就可以合理地确信其他一切也都能用。这是最近在 Zig 发行版中加入 HTTP 客户端的主要动机之一。今天，构建软件需要从互联网下载各种组件，而如果 Zig 希望用 Zig 构建的软件封闭而自足，就需要提供从 HTTP 服务器下载文件的能力。

要做到自足，有一个障碍：最初怎样得到 Zig？对这个问题的一种回答是“从你的发行版的包管理器”。这个回答不太令人满意，至少在这门语言既过了 1.0、又在开发上处于半冻结状态之前是如此。即使到了那时，如果你的“发行版”是 Windows 呢？`CONTRIBUTING.md` 的“安装 Zig”一节应当涵盖多少种发行版？

另一种回答是版本管理器，像 `rustup`、`nvm` 或 `asdf` 那样。这些工具效果很好，但相当复杂，并依赖于环境的各种微妙性质，如 `PATH`、shell 激活脚本和 busybox 风格的多用途可执行文件。而且，嗯，这也只是把难题往后推：可以用 `zvm` 来得到 Zig，但怎样得到 `zvm`？

我喜欢我们在 #link("https://github.com/tigerbeetledb/tigerbeetle/blob/56d14e82769deb6817809f866253220ae0f499d1/scripts/install_zig.sh")[TigerBeetle] 中的做法。我们不使用 `PATH` 中的 `zig`，而是直接把正确版本的 Zig 放入仓库根目录下的 `./zig` 文件夹，并这样运行它：

```console
$ ./zig/zig build test
```

突然之间，大片的复杂性就消失了。小测验时间：如果需要把一个目录加到 `PATH`，应当编辑哪个脚本，才能使图形环境和终端都受到影响？

最后，另一个有意思的案例是 Gradle。通常 Gradle 是反面的例子，但他们安装 Gradle 自身的办法确实不错。标准的模式是存放两个脚本，`gradlew.sh` 和 `gradlew.bat`，它们通过下载一个 jar 文件来自举正确版本的 Gradle（不过 java 本身不是这样自举的）。

所有这些做法都在努力克服的，是自举的问题。一般说来，如果需要把任何事情自动化，可以写一个程序来做。但你需要某个预先存在的程序运行器！而开箱即用的好选择根本没有：bash 和 powershell 勉强过得去，但只是勉强，而且它们彼此不同。“bash”和 coreutils 的那套工具还会随具体的 Unix 而不同。但这里根本没有好的解决办法：如果想自动地自举，就必须从普遍可用的工具开始。

但是，也许有某种脚本语言是 Windows 与 Unix 共有的？#link("https://github.com/cspotcode")[\@cspotcode] 提出了#link("https://cspotcode.com/posts/polyglot-powershell-and-bash-script")[一种可怕的变通办法]。可以写一个脚本，它#emph[既]是 bash 脚本，#emph[又]是 powershell 脚本。而且，它甚至不是太太丑！

```
!/bin/bash
echo `# <#`

echo "Bash!"

exit
#> > $null

Write-Host "PowerShell!"
```

所以，这里有一个关于封闭的 Zig 版本管理工作流程的想法。有一个规范的、短小的 `getzig.ps1` PowerShell/sh 脚本，各个项目原样地把它收入仓库。运行这个脚本，会下载合适版本的 Zig，并把它放到仓库内的 `./zig/zig`（`.gitignore` 包含 `/zig`）。构建、测试和其他工作流程都使用 `./zig/zig`，而不依赖全局的系统状态（`$PATH`）。

`getzig.ps1` 的概念验证见本文开头。注意，我不懂 bash 和 powershell，也不知道怎样安全地从互联网下载文件，所以上面的概念验证大部分是由 Chat GPT 写的。但它在我的机器上似乎能用。我克隆 #link("https://github.com/matklad/hello-getzig")，并在 NixOS 和 Windows 10 上都运行

```console
$ ./getzig.ps1
$ ./zig/zig run ./hello.zig
```

它就打印出 hello。

如果有人想把这个想法做成真正的东西，下面是可能的要求：

- 单个多语言的 `getzig.sh.ps1` 很可爱，但使用几个不同的脚本也不成大问题。

- 脚本的大小#emph[可能]是问题，因为要把它们收入每个仓库。我会说，合并的 `getzig.sh.ps1` 以 512 行作为复杂度上限是合理的。

- 这个脚本必须在所有四种主要的桌面操作系统上“直接就能用”：Linux、Mac、Windows 和 WSL。

- 这个脚本应当对 `curl` / `wget` 和 `bash` / `sh` 是多态的。

- 如果不能绝对在任何地方都能用，也没关系：对冷门的平台，手工下载/构建 Zig 也是可以接受的工作流程。

- 这个脚本应当自动检测合适的宿主平台和架构。

- Zig 的版本应当在单独的 `zig-version.txt` 文件中指定。

- 下载文件之后，应当验证其完整性。因此，`zig-version.txt` 应当在版本之外还包含散列值。由于不同平台的下载内容不同，我想这里需要 Zig 上游的一些帮助。特别是，每个发布的 Zig 版本应当包含一个跨平台的清单文件，列出各平台二进制文件的散列值和 url。`zig-version.txt` 中包含的散列值应当是清单的散列值。
