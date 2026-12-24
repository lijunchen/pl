#import "../common.typ": *

= make.ts <matklad-make-ts>

#note[原文：#link("https://matklad.github.io/2026/01/27/make-ts.html")[make.ts]，2026 年 1 月 27 日发布。]

#kbd("Up Enter") #kbd("Up Up Enter") #kbd("Up Up Up Enter")

听起来熟悉吗？以前，我就是这样来运行基准测试和其他需要反复执行一系列命令的实验的：先手工输入一次，然后依靠 shell 历史（也许再加上几个终端分屏）来重现。过去几年中，我得到了好得多的工作流程模式，即 `make.ts`。开始处理多进程应用程序之后，我不得不采用它，因为在那里，手工输入命令几乎不可行。事后看来，我本应早几年就采用这种工作流程。

== 模式

用一个（git 忽略的）文件来作交互式的脚本编写。不是直接在终端中输入命令，而是先把它写到文件中，然后运行文件。就我来说，我在 `make.ts` 中输入东西，然后在终端中运行 `./make.ts`（好吧，为此我需要#emph[一次] #kbd("Up Enter")）。

我想在这里说清楚，我不是在提倡编写“正规的”脚本，只是把交互式的临时命令捕获到持久的文件中。当然，任何想#emph[反复]执行的命令都属于构建系统。令人惊讶的是，即使是较复杂的一次性命令，也能从通过文件来运行中受益，因为要试好几次才能把它们写对！

相对于 #kbd("Up Up Up") 工作流程，它有许多好处：

- 真正的命令往往会变得很长，使用真正的二维文本编辑器，比使用 shell 的行编辑器舒服得多。
- 如果需要不止一条命令，可以写好几条，仍然用单个按键来运行全部（在用 `make.ts` 之前，我常因此构造出相当可怕的 && 合取式）。
- 列出了一系列命令之后，就会推动自己在接下来的几分钟内增量地改进它们，使它们幂等，并以其他方式投资于自己的工作流程，而不会从一开始就掉进 YAGNI 的坑里。
- 在（比如说）交互式地运行了一系列临时的基准测试之后，到了某个时候，你可能会意识到，自己更想写一个正规的脚本，用不同的参数来执行一组基准测试。使用文件的做法，脚本的主体就已经实现了，只需要包上几个 for 和 if。
- 最后，如果恰好在处理多进程的项目，会发现以声明的方式来管理并发更容易，即从单个脚本中生成进程树，而不是在终端分屏之间切换。

== 细节

给脚本使用一致的文件名。我使用 `make.ts`，所以在我处理的大多数项目的根目录中都有 `make.ts`。相应地，在项目的 `.git/info/exclude` 中有 `make.ts` 这一行，它就是不共享的 `.gitignore` 文件。固定的名字降低了固定成本：每当需要复杂的交互时，不必为新文件想名字，只要打开已有的 `make.ts`，抹掉其中的内容，就可以开始鼓捣。类似地，我的 shell 历史中有 `./make.ts`，所以 #link("https://fishshell.com/docs/current/interactive.html#autosuggestions")[fish 的自动建议]对我有效。有一段时间，我用 VS Code 任务来运行 `make.ts`，不过现在用#link("https://matklad.github.io/2025/08/31/vibe-coding-terminal-editor.html")[终端编辑器]。

脚本以 hash bang 开头，在我这里是 #display[`#!/usr/bin/env -S deno run --allow-all`，]并对文件执行 #display[`chmod a+x make.ts`，]使它易于运行。

用满足以下条件的语言来编写脚本：

- 你用起来顺手，
- 不需要庞大的设置，
- 容易生成子进程，
- 对并发有良好的支持。

对我来说，那就是 TypeScript。现代的 JavaScript 足够顺手，而结构化的渐进类型恰到好处，既能给你合理的代码补全，又仍然允许用足够多的、处处是字符串的字典来强行解决任何问题。

JavaScript 的带标签模板语法非常适合编写脚本的用例：

```ts
function $(literal, ...interpolated) {
  console.log({ literal, interpolated });
}

const dir = "hello, world";
$`ls ${dir}`;
```

会打印出

```json
{
    literal: [ "ls ", "" ],
    interpolated: [ "hello, world" ]
}
```

这里发生的是，`$` 得到反引号内的字面字符串片段的列表，然后单独得到要插入到其间的值的列表。它#emph[可以]把一切拼接为单个字符串，但不是非这样做不可。这正是生成进程所需要的，在那里，你想把字符串的数组传给 `exec` 系统调用。

具体地说，我在 Deno 中使用 #link("https://github.com/dsherret/dax")[dax] 库，Deno 是出色的单个二进制文件、功能齐备的脚本环境（见#link("https://matklad.github.io/2023/02/12/a-love-letter-to-deno.html")[\<3 Deno]）。Bun 自带类似 dax 的库，是不错的替代品（不过由于 `deno fmt` 和 `deno lsp`，我个人坚持使用 Deno）。也可以使用著名的 zx，但要注意，它#link("https://google.github.io/zx/configuration#shell")[用你的 shell 作中间人]，我认为这样做很马虎（#link("https://julialang.org/blog/2012/03/shelling-out-sucks/")[解释]）。

`dax` 使生成单个程序变得方便，而 `async/await` 则极其适合照看一群进程：

```ts
await Promise.all([
    $`sleep 5`,
    $`sleep 10`,
]);
```

== 具体的例子

下面是我今天早些时候应用这种模式的过程。我想测量 TigerBeetle 集群怎样从主副本崩溃中恢复。手工的做法是，为几台云主机创建一批 ssh 会话，格式化数据文件，启动各副本，然后制造一些负载。我#emph[几乎]已经开始给终端分屏，但接着想到，可以用聪明的方式来做。

第一步是交叉编译二进制文件，把它上传到云主机，并运行集群（使用我几周前写的 #link("https://matklad.github.io/2026/01/20/vibecoding-2.html")[box]）：

```ts
#!/usr/bin/env -S deno run --allow-all
import $ from "jsr:@david/dax@0.44.2";

await $`./zig/zig build -Drelease -Dtarget=x86_64-linux`;
await $`box sync 0-5 ./tigerbeetle`;
await $`box run 0-5
    ./tigerbeetle format --cluster=0 --replica-count=6 --replica=?? 0_??.tigerbeetle`;
await $`box run 0-5
    ./tigerbeetle start --addresses=?0-5? 0_??.tigerbeetle`;
```

第二次运行上面的脚本时，我意识到需要先杀掉旧的集群，所以“交互式地”插入了两条新的命令：

```ts
await $`./zig/zig build -Drelease -Dtarget=x86_64-linux`;
await $`box sync 0-5 ./tigerbeetle`;

await $`box run 0-5 rm 0_??.tigerbeetle`.noThrow();
await $`box run 0-5 pkill tigerbeetle`.noThrow();

await $`box run 0-5
    ./tigerbeetle format --cluster=0 --replica-count=6 --replica=?? 0_??.tigerbeetle`;
await $`box run 0-5
    ./tigerbeetle start --addresses=?0-5? 0_??.tigerbeetle`;
```

到了这时，我花力气写这个文件而不是逐条输入命令，已经得到了回报！

下一步是与集群并行地运行基准测试负载：

```ts
await Promise.all([
    $`box run 0-5 ./tigerbeetle start     --addresses=?0-5? 0_??.tigerbeetle`,
    $`box run 6   ./tigerbeetle benchmark --addresses=?0-5?`,
])
```

我不需要为两个进程使用两个终端，而且可以复制、粘贴并编辑大体相同的命令。

再下一步，我其实想杀掉其中一个副本，还想捕获实时的日志，以便实时地看到集群怎样反应。在这里，box 的 `0-5` 多路复用语法就不够用了，但由于这是 JavaScript，我可以直接写一个 for 循环：

```ts
const replicas = range(6).map((it) =>
    $`box run ${it}
        ./tigerbeetle start --addresses=?0-5? 0_??.tigerbeetle
        &> logs/${it}.log`
        .noThrow()
        .spawn()
);

await Promise.all([
    $`box run 6 ./tigerbeetle benchmark --addresses=?0-5?`,
    (async () => {
        await $.sleep("20s");
        console.log("REDRUM");
        await $`box run 1 pkill tigerbeetle`;
    })(),
]);

replicas.forEach((it) => it.kill());
await Promise.all(replicas);
```

到了这时，我确实需要两个终端。一个运行 `./make.ts`，显示基准测试本身的日志，另一个运行 `tail -f logs/2.log`，来观察下一个将成为主副本的副本。

我肯定已经越过了值得编写脚本的那条线，但巧妙之处在于，到这一点为止的演化是渐进的。没有这样的不连续性：需要花 15 分钟，试图把来自五个终端的各种临时命令整理成单个连贯的脚本，因为它一开始就在文件中。

然后，脚本就很容易演化。一旦意识到，最好也对另一个作为基线的 TigerBeetle 版本运行同样的基准测试，就把 `./tigerbeetle` 替换为 `./${tigerbeetle}`，并把一切包装到下面的函数中

```ts
async function benchmark(tigerbeetle: string) {
    // ...
}

const tigerbeetle = Deno.args[0]
await benchmark(tigerbeetle);
```

```console
$ ./make.ts tigerbeetle-baseline
$ ./make.ts tigerbeetle
```

再鼓捣一下，最后就得到对参数矩阵的可重复的基准测试安排：

```ts
for (const attempt of [0, 1])
for (const tigerbeetle of ["baseline", "tigerbeetle"])
for (const mode of ["normal", "viewchange"]) {
    const results = $.path(
        `./results/${tigerbeetle}-${mode}-${attempt}`,
    );
    await benchmark(tigerbeetle, mode, results);
}
```

要点就是这样。不要让 shell 历史成为你的源头，先把它捕获到文件中！
