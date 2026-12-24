#import "../common.typ": *

= 氛围编程之二 <matklad-vibecoding-2>

#note[原文：#link("https://matklad.github.io/2026/01/20/vibecoding-2.html")[Vibecoding \#2]，2026 年 1 月 20 日发布。]

我感觉今天从 Claude 那里得到了实实在在的价值，想把它记录下来。在采用 AI 方面，我属于最落后的一批，所以不指望能说出什么特别有用或新颖的东西。但我一直在抱怨乏味的 AI 文章太少，所以自己也应当写一篇。

== 问题

在 TigerBeetle，我们非常看重#link("https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/ARCHITECTURE.md#simulation-testing")[确定性模拟测试]，在某种程度上，甚至用它来#link("https://tigerbeetle.com/blog/2025-11-28-tale-of-four-fuzzers/#fuzzer-5-can-i-count-no")[跟踪性能]。尽管如此，在真正的集群上，即在它天然的高海拔栖息地中，验证性能数字仍然至关重要。

为此，需要在云中弄到六台机器，把定制版本的 `tigerbeetle` 二进制文件放上去，把集群的各个副本连接起来，再施加负载。第三个千年已经过去了四分之一个世纪，“在六台机器上运行东西”，应当只比打开终端输入 `ls` 难一点点吧，但我自己却不知道，怎样才能不为此浪费一天。所以，我花了一天时间，用氛围编程造出了自己的方轮子。

#emph[一般]说来，问题是这样的：我想按需启动一批指定规格的临时机器，并以 SIMD 的方式，在上面运行临时的命令。我不想把终端分成六块，手工输入略有不同的命令，但也确实想能够 ssh 到某一台机器上去四处看看。

== 解法

我的解法，想法来自以下三处：

- #link("https://github.com/catern/rsyscall")
- #link("https://peter.bourgon.org/blog/2011/04/27/remote-development-from-mac-to-linux.html")
- #link("https://github.com/dsherret/dax")

`rsyscall` 的核心想法是，可以用直接风格来编写分布式系统。在本地编程时，要做事就发出系统调用：

```zig
const fd = open("/etc/passwd");
```

只要指定在哪台机器上运行系统调用，这种 API 就可以用来在远程机器上做事：

```zig
const fd_local = open(.host, "/etc/passwd");
const fd_cloud = open(.{.addr = "1.2.3.4"}, "/etc/passwd");
```

直接操作是最自然的 API，值得把它扩展到网络的另一头。

#divider

Peter 的文章把类似的想法用于一件具体而日常的事：在 Mac 上开发，在 Linux 上测试。Peter 建议了两个脚本：

`remote-sync` 同步本地项目和远程项目。如果在 `~/p/tb` 文件夹中运行 `remote-sync`，远程机器上就会出现 `~/p/tb`。重活由 `rsync` 来干，包装脚本则负责实现 `DWIM` 行为。

接下来通常运行 #display[`remote-run some --command`，]它在远程机器的对应目录中运行命令，并把输出传回来。

所以，在本地改动了 `tigerbeetle`，想在自己的 Linux 机器上测试时，shell 会话大致是这样的：

```console
$ cd ~/p/tb/work
$ code . # 在这里鼓捣代码
$ remote-sync
$ remote-run ./zig/zig build test
```

最妙的是，shell 补全可以使用。本地命令与远程命令完全相同，连路径都一样，所以我先输入想运行的命令，然后按下 `^A`，在前面加上 `remote-run`（实际上，我有一个别名 `rr`，把同步和运行合在一起）。

重要的不是命令本身，而是思维模型的转变。在传统的 ssh 加 vim 的做法中，本地和远程两台机器各有各的状态，你得同时应付。有了 `remote-sync`，各机器的状态相同，只需要选择命令是在这里还是在那里运行。

只有两台机器时，这种区别似乎无关紧要。但如果想在#emph[六]台机器上运行测试，ssh 的做法就行不通了：你不会想用 vim 把同样的改动重做六次，确实需要把编辑代码的地方与运行代码的（一个或多个）地方分开。这是一种普遍的模式：如果对设计的某个方面没有把握，就试着把核心抽象的数目从 1 增加到 2。

#divider

第三个组成部分是 `dax` 库，它相当平常，就是一个编写 shell 脚本的 JavaScript 库。值得注意的有：

- JavaScript 的#link("https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals")[模板字面量]，它使命令插值从构造上就是安全的。处理 #display[#raw(" $`ls ${paths}`")]时，从来不会形成一个字符串，一路到 `exec` 系统调用都是数组（#link("https://matklad.github.io/2021/07/30/shell-injection.html")[关于这个主题的更多内容]）。

- JavaScript 的 async/await，有了它，管理#emph[并发]进程（不论本地还是远程）就很自然：

  ```ts
  await Promise.all([
    $`sleep 5`,
    $`remote-run sleep 5`,
  ]);
  ```

- 此外，具体到 deno，它#link("https://docs.deno.com/api/deno/~/Deno.CommandOptions.detached")[英勇地努力]在进程层面推行结构化并发，确保脚本所启动的进程不会比脚本本身活得更久，除非明确地标记为 `detached`。这是 UNIX 的一个#link("https://github.com/oconnor663/duct.py/blob/0764961a8c799873a9375d4100ae9ddbee624594/gotchas.md#killing-grandchild-processes")[痛]#link("http://catern.com/process.html#orgaf6e157")[处]。

#divider

把这三个想法结合起来，我现在有了一个 deno 脚本，叫做 `box`，可以用来在临时的集群上同时运行临时的代码。

一次会话是这样的：

```console
# 切换到带有本地修改的项目
$ cd ~/p/tb/work
$ git status --short
 M src/lsm/forest.zig

# 启动 3 台机器，打印其 IP
$ box create 3
108.129.172.206,52.214.229.222,3.251.67.25

$ box list
0 108.129.172.206
1 52.214.229.222
2 3.251.67.25

# 把我的代码移到远程机器
$ box sync 0,1,2

# 在机器 0 上运行 pwd 和 ls；现在代码已经在那里了：
$ box run 0 pwd
/home/alpine/p/tb/work

$ box run 0 ls
CHANGELOG.md  LICENSE       README.md     build.zig
docs/         src/          zig/

# 在所有三台机器上设置开发环境并运行构建。
$ box run 0,1,2 ./zig/download.sh
Downloading Zig 0.14.1 release build...
Extracting zig-x86_64-linux-0.14.1.tar.xz...
Downloading completed (/home/alpine/p/tb/work/zig/zig)!
Enjoy!

# 注意：在这里使用本地的提交散列值（*那里*没有 git）。
$ box run 0,1,2 \
    ./zig/zig build -Drelease -Dgit-commit=$(git rev-parse HEAD)

# ?? 会替换为机器的 id
$ box run 0,1,2 \
    ./zig-out/bin/tigerbeetle format \
    --cluster=0 --replica=?? --replica-count=3 \
    0_??.tigerbeetle
2026-01-20 19:30:15.947Z info(io): opening "0_0.tigerbeetle"...

# 清理机器（它们在 8 小时后也会自己关机）
$ box destroy 0,1,2
```

我喜欢它！还没有在实战中用过，但我想要这样的东西已经很久了，现在终于有了

== 结构

要实现上面这些，问题在于，我对现代的云毫无实际经验。我今天才注册了自己的 AWS 账户，光是看着控制台的界面，就很想重读《城堡》。这不是我爱喝的那种普洱。但我猜测，AI 应当擅长应付繁复怪异的云 API，而事实大体上也是如此。

一开始，我写了几段粗略的、极其笼统的话，描述想得到什么。这根本不是规格说明，只是朝着未知的未知大致比划一下。然后，我让 ChatGPT 把这两段话扩展为差不多完整的规格说明，好交给 agent 去实现。

这个阶段让我发现了一堆原先不知道的事。例如，我根本没有想到，机器总得有个标识，ChatGPT 建议使用随机的十六进制数，而我意识到，自己需要的是 0,1,2 这样的命名方案，才能简洁地指定一批机器。想着想着，我又意识到，顺序编号还有一个优点：我#emph[不可能]同时运行两个集群，而这正合我意。如果忘了关掉某台机器，再创建同名机器时，我宁愿看到错误，也不要它悄无声息地避开冲突。类似地，权限和网络访问规则也需要考虑，还有用哪个区域、哪个镜像。

有了规格说明文档，我就转向 Claude code，来做真正的实现工作。第一步是进一步改进规格说明，我问 Claude 有没有什么不清楚的地方。有几处澄清很有意思。

首先，ChatGPT 最初的规格说明没有理解我所说的“当前目录映射”，即我想让本地的 `~/p/tb/work` 对应到远程的 `~/p/tb/work`，即使两边的 `~` 不同。ChatGPT 写出来的描述不对，#emph[而且]例子也不对。我手工改正了例子，但没能写出简洁而正确的描述，而 Claude 根据例子把它改对了。我觉得自己应当牢牢记住这一点：对目前这一代 AI 来说，例子似乎比规则有价值得多。

其次，规格说明中写了我的一个愿望：机器一旦不用了，就自动关机，免得离开房间时忘记关灯。Claude 盘问我#emph[究竟]想要什么，我让它照我的意思看着办。

规格说明最后是 6KiB 的英语文字，最终的实现是 14KiB 的 TypeScript。我没有让两者保持完全同步，但最后应当相当接近。也就是说，用文字写的规格说明比代码紧凑一些，但也没有紧凑#emph[多少]。

下一步，我试着让它一次就写出来（one-shot）。好吧，这很尴尬，我通常避免在这个博客中说脏话，但我刚才把它误打成了“one-shit”，嗯，这个描述太传神了，我没法再改进。结果就是不好（原因稍后再谈），所以我几乎立刻就决定扔掉它，改用更渐进的做法。

在#link("https://matklad.github.io/2025/08/31/vibe-coding-terminal-editor.html")[上一篇氛围文章]中，我注意到 LLM 擅长闭合回路。在这里，换一种说法就是，LLM 擅长产生结果，但产生的不一定是好代码。我相当确信，如果当时让 agent 去反复改进最初的脚本，并且真的在 AWS 上#emph[运行]，我会得到能用的东西。但我不想走那条路，原因有三：

- 启动虚拟机需要时间，这会大大拖慢 agent 反复改进的速度。
- 我绝不会让 agent 使用真正的 AWS 账户，因为 AWS 没有万无一失的办法来限制费用。
- 我相当确信，这个脚本至少在今后几年都会是我工作流程的一部分，所以，比起立即得到结果，我#emph[更]在意代码能不能长期维护。

而且，前面说过，代码感觉不好，具体原因是：

- 我自己不会写出这样的代码，它缺少我的个性，所以我很难一眼看懂。
- 代码没有任何个性可言。它也许能用，也不是那种“天真的坏”，像学编程时写下的第一段代码，但也说不出有什么好。
- 代码#emph[应当]是什么样子，我从来不会事先就知道。解法不是我设计出来的，而是在重构的过程中发现的。我最好的一些工作，就是花一个安静的周末，重写别人先前实现的大型子系统：手头有了#emph[某个]实现，我才有可能看到#emph[需要]做的究竟是什么，看到它真正的、美丽的核心。面对一堆倾倒出来的粗制滥造的代码，我根本没有机会看出可能有什么不对。
- 特别是，在打磨代码时（就像锻打铁器），经常会回过头去修改需求。还记得“关闭空闲集群”那个含糊的要求吗？Claude 想照我的意思办，结果弄出可怕的一团乱麻：bash 脚本、时间戳文件、PAM 策略，还有 systemd 单元。但正确的答案是“要不干脆不要这个功能？”（相比之下，8 小时后直接关机，只要一行代码）。

渐进的做法效果好得多，Claude 擅长填空。写 `box-v2` 时，我所做的第一件事就是手工输入：

```ts
type CLI =
  | CLICreate
  | CLIDestroy
  | CLIList
  | CLISync

type BoxList = string[];
type CLICreate = { tag: "create"; count: number };
type CLIDestroy = { tag: "destroy"; boxes: BoxList };
type CLIList = { tag: "list" };
type CLISync = { tag: "sync"; boxes: BoxList; };

function fatal(message: string): never {
  console.error(message);
  Deno.exit(1);
}

function CLIParse(args: string[]): CLI {

}
```

然后，我让 Claude 写完 `CLIParse` 函数，对结果很满意。注意#display[#link("https://haskellforall.com/2026/01/prompting-101-show-dont-tell")[《Show, Don’t Tell》]]

我没有#emph[要求] Claude 不要抛出异常，而要快速失败。我只是给出 `fatal` 函数，其余的它自己就补全了。

`CLIParse` #emph[内部]的代码，说不上是一流的，我自己来写，多半会更简朴。但重要的是，在这个层次上，我不在意。命令行参数的语法分析，这样抽象，我觉得是对的，细节以后总可以再改。整个氛围编程的过程就是这样：我提供结构，Claude 按编号填色。

特别是，有了这个结构，再要加入新的子命令和新的参数，Claude 没费多大力气就做得令人满意。唯一的麻烦是，我让它给 `sync` 加一个可选的路径，它用了 `string | null`，而我强烈偏爱 `string | undefined`。显然，在 JavaScript 中，最好选定一种空值，然后坚持使用，而 `undefined` 反正躲不开，所以赢家早就注定了。由于这只是一处小小的增量改动，纠正起来很容易。

我抱怨代码缺少个性，null 与 undefined 也许就是一个例子。`| null` 是默认的，等于没有选择。`| undefined` 则是一种见识，我自己是从 VS Code 的 LSP 实现中学到的。

手写骨架，用氛围编程填充血肉，这种做法不仅对命令行有效。我写下

```ts
async function main() {
  const cli = CLIParse(Deno.args);

  if (cli.tag === "create") return await mainCreate(cli.count);
  if (cli.tag === "destroy") return await mainDestroy(cli.boxes);
  ...
}

async function mainDestroy(boxes: string[]) {
  for (const box of boxes) {
    await instanceDestroy(box);
  }
}

async function instanceDestroy(id: string) {

}
```

然后让 Claude 根据 SPEC.md 写出某个函数的函数体。

与命令行不同，这一次 Claude 没能自己遵循这种模式。只有一个例子，看不太出来，但总体的结构是，`instanceXXX` 是 AWS 层面的操作，针对单台机器，而 `mainXXX` 是命令行层面的控制流，处理循环和并行。我让 Claude 实现 `box run` 时，自己#emph[没有]先拆分好 `main` / `instance`，结果它没有注意到，需要我来纠正。

== 实现

#emph[不过]，在实际的逻辑方面，Claude #emph[大获]成功。要写出下面的代码，我得花好几个小时，去了解一些具体的、以后也用不上的知识：

```ts
// 创建竞价实例
const instanceMarketOptions = JSON.stringify({
  MarketType: "spot",
  SpotOptions: { InstanceInterruptionBehavior: "terminate" },
});
const tagSpecifications = JSON.stringify([
  { ResourceType: "instance", Tags: [{ Key: moniker, Value: id }] },
]);

const result = await $`aws ec2 run-instances \
  --image-id ${image} \
  --instance-type ${instanceType} \
  --key-name ${moniker} \
  --security-groups ${moniker} \
  --instance-market-options ${instanceMarketOptions} \
  --user-data ${userDataBase64} \
  --tag-specifications ${tagSpecifications} \
  --output json`.json();

const instanceId = result.Instances[0].InstanceId;

// 等待实例进入运行状态
await $`aws ec2 wait instance-status-ok --instance-ids ${instanceId}`;
```

我说话要谨慎：上面这段代码是否#emph[正确]，尤其是是否#emph[完整]，我不能担保。不过，这个问题的好处是，直接运行一下就能看到结果，所以我觉得没关系。如果我自己来写，也完全会反复试错。

然后是归纳：实现了好几个实例命令之后，我注意到，其中许多一开始都要查询 AWS，把像“1”这样的符号名解析为 AWS 的名字/IP。这时我意识到，解析符号名是这个问题的基本组成部分，而且应当只做一次，于是代码重构成了下面的样子：

```ts
async function main() {
  const cli = CLIParse(Deno.args);
  const instances = await instanceMap();

  if (cli.tag === "create") return await mainCreate(instances, cli.count);
  if (cli.tag === "destroy") return await mainDestroy(instances, cli.boxes);
  ...
}
```

提取逻辑，Claude 做得还可以，但把整体的代码布局搞乱了，所以最后还得我自己来挪动代码。“上下文”参数要放在#emph[最前面]，而不是最后，因为这样看起来对齐，共同的前缀比共同的后缀更有价值。

最初“一次写出”的实现，也没有事先统一查询。有些问题的形状，我只有细细打磨代码时才会发现，这就是一例。

#divider

当然，脚本并不是第一次就完美无缺，我们在真正的机器上反复改了好多次，既要修正编码的 bug，也要填补规格说明中的空白。这次经历很有意思：以极快的速度，把新手会犯的错误都犯了一遍。Claude 写出的 bug 很幼稚，但它也很擅长修正。

例如，我第一次在 `box create` 之后运行 `box ssh`，得到了错误。粘贴给 Claude，问题立刻就清楚了。最初，代码执行的是 #display[`aws ec2 wait instance-running`，]而不是 #display[`aws ec2 wait instance-status-ok`。]

前者检查实例在逻辑上是否已经创建，后者则等到操作系统启动完毕。两者都有存在的道理，区别也很清楚（同样清楚的是，操作系统启动完毕 != SSH 守护进程已启动）。这里 Claude 的价值在于，这些概念我早就知道存在，而它能说出具体的名字。

还有一个有趣的问题，与磁盘有关。我注意到，实例虽然有 SSD，却没有用上。我让 Claude 把它挂载为 home，但没有成功。Claude 立即让我运行 #display[`$ box run 0 cat /var/some/unintuitive/long/path.log`，]日志一出来，问题就清楚了。这很了不起！我在 Linux 上调试，典型的一天，50% 的时间浪费在不知道有一份有用的日志，另外 50% 则用来寻找明知存在于#emph[某处]的日志。

这样改了之后，SSH 又连不上了。把错误粘贴进去，立刻就有了答案：挂载 `/home`，把先前配置的 ssh 密钥盖住了。

这样的来回还有几次。新手错误#emph[确实]犯了，但调试和修正的速度，比我凭自己的知识#emph[快得多]（而且，我还是觉得，那都是些琐碎的知识，而不是深刻的、可以反复使用的知识，所以很乐意交给它！）。

最后，它的工作令人满意，而且，至少在我自己需要的范围内，我很乐意维护这些代码。生产力究竟提高了多少，很难衡量，但光看用到了多少命令行标志，我就相当确信省了时间，即使把写作本文也算进去！

== 尾声

我最近读了 Hamming（汉明距离和汉明码的那个 Hamming）的《The Art of Doing Science and Engineering》，其中有一个故事让我难以忘怀：

#quote(block: true)[
我在贝尔电话实验室的一位心理学家朋友，曾经做过一台机器，上面有大约 12 个开关，以及一盏红灯和一盏绿灯。你设置开关，按下按钮，就会亮起红灯或绿灯。第一个人试了 20 次之后，写下关于怎样使绿灯亮起的理论。把这个理论交给下一个受害者，那个人也试 20 次，并写下自己的理论，如此无休止地继续下去。这项测试所宣称的目的是研究理论怎样演化。

但我的朋友，以其为人，已经把灯连接到了一个随机源！有一天，这位朋友对我说，在所有测试中（他们全都是贝尔电话实验室的高级科学家），没有一个人说过其中不含信息。我立即指出，他们当中没有一个是统计学家或信息论学者，而这正是对随机性了如指掌的两类人。一查，果然如我所料！
]
