#import "../common.typ": *

= 盒子里的 CI <matklad-ci-in-a-box>

#note[原文：#link("https://matklad.github.io/2026/02/06/ci-in-a-box.html")[CI In a Box]，2026 年 2 月 6 日发布。]

我写了 #link("https://matklad.github.io/2026/01/20/vibecoding-2.html")[`box`]，它是 ssh 的薄包装，用来在远程机器上运行命令。我想要有 box 那种形状的 CI 接口：

#listing(cap: [./.ci/make.ts])[
```ts
const repository = "git@forge.com/me/my-project";
const commit_sha = Deno.env["COMMIT"];

const runners = await Promise.all(
    ["windows-latest", "mac-latest", "linux-latest"]
        .map((os) => $`box create ${os}`)
);

await Promise.all(runners.map(async ($runner) => {
    await $`box run ${runner}
        git clone ${repository} .`;

    await $`box run ${runner}
        git switch --detach ${commit_sha}`;

    await $`box run ${runner}
        ./zig/download.ps1`;

    await $`box run ${runner}
        ./zig/zig build test`;
}));
```
]

也就是说，控制 CI 的机器运行用户提供的脚本，其状态码就是 CI 运行的最终结果。这个脚本不直接运行项目的测试。它调用外部的代理二进制文件，由后者把命令转发到执行机，执行机具有所需的任何操作系统、CPU 和其他环境。

困难的问题在 #display[`["windows-latest", "mac-latest", "linux-latest"]`]这一部分：

- 其中一个不是 UNIX。
- 其中一个有许可证和硬件的约束，使按分钟计费的虚拟机很棘手（但不是不可能，因为 GitHub Actions 就做到了）。
- 它们全都是移动的靶子，需要#emph[有人]来做操作系统升级的工作，而这#link("https://www.azabani.com/2025/12/18/shoestring-web-engine-ci.html#:~:text=have%20to%20be-,done%20by%20hand,-.%20And%20this%20is")[可能要用鼠标点来点去]。

关于 CI 的议论让我觉得好笑：人人都抱怨糟糕的 YAML，而它#emph[确实]糟糕，但大部分 YAML（以及随之而来的可重现性和调试方面的问题）是可以避免的。在下面这个刻度盘上选取合适的位置：

- 编写 bash 脚本，
- #link("https://www.teamten.com/lawrence/writings/java-for-everything.html")[用你已经在用的语言]编写脚本，
- 使用#link("https://neugierig.org/software/blog/2026/01/smallest-build-system.html")[小型的构建系统]，
- 使用中等规模的构建系统，如 `make` 或 `zig build`，或者
- 使用大型的构建系统，如 `nix` 或 `buck2`。

不能只靠写一点点文本就做到的，是得到异构的执行机群。而如果你所构建的软件中有一些是跨平台的，就需要异构的执行机群。

#divider

如果你走这条路，请注意

#quote(block: true, attribution: [#link("https://www.chiark.greenend.org.uk/~cjwatson/blog/ssh-quoting.html")[Colin Watson 谈 SSH 的引用]])[
SSH 线协议只接受单个字符串作为命令，并预期远端会把它传给 shell。
]

换句话说，虽然 SSH 支持像 #display[`ssh $HOST cmd arg1 arg2`]这样的语法，但它只是盲目地用空格把所有参数连接起来。想到我们的整个云基础设施都建立在 #link("https://matklad.github.io/2021/07/30/shell-injection.html")[shell 注入]之上，真是好笑！

这一点，再加上需要确保执行远程命令之后没有意外地留下进程，意味着如果要构建可靠的东西，就不能“直接”使用 SSH。
