#import "../common.typ": *

= make.ts <matklad-make-ts>

#note[原文：#link("https://matklad.github.io/2026/01/27/make-ts.html")[make.ts]，2026 年 1 月 27 日发布。]

#kbd("Up Enter") #kbd("Up Up Enter") #kbd("Up Up Up Enter")

听起来熟悉吗？以前，我就是这样来运行基准测试，以及其他需要反复执行一系列命令的实验的：先手工输入一次，然后靠 shell 历史（也许再加上几个终端分屏）来重现。过去几年中，我找到了好得多的工作方式，即 `make.ts`。开始处理多进程应用程序之后，手工输入命令几乎行不通，我是不得已才采用它的。事后看来，早几年就该这样做了。

== 模式

用一个（git 忽略的）文件来作交互式的脚本编写。不直接在终端中输入命令，而是先把它写到文件中，然后运行文件。就我来说，我在 `make.ts` 中输入东西，然后在终端中运行 `./make.ts`（好吧，为此我需要#emph[一次] #kbd("Up Enter")）。

我想在这里说清楚，我不是在提倡编写“正规的”脚本，只是把交互式的临时命令保存到文件中。当然，任何想#emph[反复]执行的命令，都应当写进构建系统。令人惊讶的是，即使是一次性的命令，只要稍微复杂一些，通过文件来运行也有好处，因为要试好几次才能把它写对！

与 #kbd("Up Up Up") 相比，这种方式有许多好处：

- 真正的命令往往会变得很长，用真正的二维文本编辑器来写，比用 shell 的行编辑器舒服得多。
- 如果需要不止一条命令，可以写好几条，仍然只按一个键就全部运行（在用 `make.ts` 之前，我常因此写出相当可怕的一长串 &&）。
- 一系列命令列在那里，你就会忍不住在接下来的几分钟内逐步改进它们，使它们幂等，并以其他方式改善自己的工作流程，却又不会一开始就掉进 YAGNI 的坑里。
- 比如说，交互式地运行了一系列临时的基准测试之后，你可能会意识到，不如写一个正规的脚本，用不同的参数来执行一组基准测试。如果一直用文件，脚本的主体就已经有了，只需要包上几个 for 和 if。
- 最后，如果你恰好在做多进程的项目，会发现用声明的方式来管理并发更容易：从单个脚本中生成一棵进程树，而不必在终端分屏之间切换。

== 细节

脚本的文件名要保持一致。我用的是 `make.ts`，所以我做的大多数项目，根目录中都有 `make.ts`。相应地，项目的 `.git/info/exclude` 中有 `make.ts` 这一行，这个文件就相当于不共享的 `.gitignore`。名字固定，固定成本就低：每当需要复杂的交互时，不必为新文件想名字，只要打开已有的 `make.ts`，抹掉其中的内容，就可以开始鼓捣。同样，我的 shell 历史中有 `./make.ts`，所以 #link("https://fishshell.com/docs/current/interactive.html#autosuggestions")[fish 的自动建议]能派上用场。有一段时间，我用 VS Code 任务来运行 `make.ts`，不过现在用#link("https://matklad.github.io/2025/08/31/vibe-coding-terminal-editor.html")[终端编辑器]。

脚本以 hash bang 开头，在我这里是 #display[`#!/usr/bin/env -S deno run --allow-all`，]并对文件执行 #display[`chmod a+x make.ts`，]这样就很容易运行。

编写脚本的语言，应当满足以下条件：

- 你用起来顺手，
- 不需要大费周章地安装配置，
- 容易启动子进程，
- 对并发有良好的支持。

对我来说，那就是 TypeScript。现代的 JavaScript 用起来足够顺手，而结构化的渐进类型恰到好处，既能给出像样的代码补全，又仍然允许你用一大堆处处是字符串的字典，来强行解决任何问题。

JavaScript 的带标签模板语法，非常适合用来编写脚本：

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

这里发生的是，`$` 得到两个列表，一个是反引号内的字面字符串片段，另一个是要插到其间的值。它#emph[可以]把一切拼接为单个字符串，但不是非这样做不可。启动进程正需要这样，因为传给 `exec` 系统调用的，应当是字符串的数组。

具体地说，我在 Deno 中使用 #link("https://github.com/dsherret/dax")[dax] 库。Deno 只有单个二进制文件，功能齐备，是出色的脚本环境（见#link("https://matklad.github.io/2023/02/12/a-love-letter-to-deno.html")[\<3 Deno]）。Bun 自带类似 dax 的库，也是不错的选择（不过由于 `deno fmt` 和 `deno lsp`，我个人还是用 Deno）。也可以使用著名的 zx，但要注意，它#link("https://google.github.io/zx/configuration#shell")[用你的 shell 作中间人]，我认为这样做很马虎（#link("https://julialang.org/blog/2012/03/shelling-out-sucks/")[解释]）。

`dax` 使启动单个程序变得方便，而 `async/await` 则极其适合照看一群进程：

```ts
await Promise.all([
    $`sleep 5`,
    $`sleep 10`,
]);
```

== 具体的例子

今天早些时候，我就用了这种模式，过程如下。我想测量 TigerBeetle 集群在主副本崩溃之后怎样恢复。手工的做法是，打开一批 ssh 会话，连到几台云主机，格式化数据文件，启动各副本，然后制造一些负载。我#emph[差一点]就开始给终端分屏了，但转念一想，可以用聪明的办法。

第一步是交叉编译二进制文件，上传到云主机，并运行集群（使用我几周前写的 #link("https://matklad.github.io/2026/01/20/vibecoding-2.html")[box]）：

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

第二次运行上面的脚本时，我意识到得先杀掉旧的集群，所以“交互式地”插入了两条新的命令：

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

到了这时，没有逐条输入命令，而是花力气写了这个文件，就已经得到了回报！

下一步，在集群运行的同时，运行基准测试负载：

```ts
await Promise.all([
    $`box run 0-5 ./tigerbeetle start     --addresses=?0-5? 0_??.tigerbeetle`,
    $`box run 6   ./tigerbeetle benchmark --addresses=?0-5?`,
])
```

两个进程不需要两个终端，而且命令大体相同，复制、粘贴、改一改就行。

再下一步，我其实想杀掉其中一个副本，还想捕获实时的日志，以便即时看到集群怎样反应。在这里，box 的 `0-5` 多路复用语法就不够用了，但既然这是 JavaScript，直接写一个 for 循环就行：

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

到了这时，我确实需要两个终端。一个运行 `./make.ts`，显示基准测试本身的日志，另一个运行 `tail -f logs/2.log`，观察下一个将成为主副本的副本。

写到这里，早已值得写成脚本了，但妙就妙在，它是一步步演化到这里的，中间没有断层。不必专门花 15 分钟，把散落在五个终端里的各种临时命令整理成一个连贯的脚本，因为它一开始就在文件中。

接下来，脚本也很容易继续演化。一旦意识到，最好也对另一个作为基线的 TigerBeetle 版本运行同样的基准测试，就把 `./tigerbeetle` 替换为 `./${tigerbeetle}`，把一切包装到下面的函数中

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

再鼓捣一下，最后就得到一套可重复的基准测试安排，涵盖各种参数的组合：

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

要点就是这样。不要把 shell 历史当作源头，先写到文件中！
