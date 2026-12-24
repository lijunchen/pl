#import "../common.typ": *

= 氛围编程之二 <matklad-vibecoding-2>

#note[原文：#link("https://matklad.github.io/2026/01/20/vibecoding-2.html")[Vibecoding \#2]，2026 年 1 月 20 日发布。]

我感觉今天从 Claude 那里得到了实实在在的价值，想把它记录下来。在采用 AI 方面，我处于队伍的末尾，所以不指望能说出特别有用或新颖的东西。然而，我一直在抱怨缺少乏味的 AI 文章，所以自己也应当写一篇。

== 问题陈述

在 TigerBeetle，我们非常看重#link("https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/ARCHITECTURE.md#simulation-testing")[确定性模拟测试]。在某种程度上，我们甚至用它来#link("https://tigerbeetle.com/blog/2025-11-28-tale-of-four-fuzzers/#fuzzer-5-can-i-count-no")[跟踪性能]。不过，在真正的集群上，即在其自然的高海拔栖息地中，验证性能数字仍然至关重要。

为此，需要在云中取得六台机器，把定制版本的 `tigerbeetle` 二进制文件放到上面，把集群的各副本连接起来，然后用负载来冲击它们。感觉第三个千年已经过去了四分之一个世纪，“在六台机器上运行东西”应当只比打开终端并输入 `ls` 难一点点，但我个人不知道怎样才能不浪费一天就解决它。所以，我花了一天时间，用氛围编程造出了自己的方轮子。

问题的#emph[一般]形状是，我想按需启动一批具有给定规格的临时机器，并以 SIMD 的方式在上面运行临时的命令。我不想在分成六块的终端中手工输入略有不同的命令，但也确实想能够 ssh 到特定的机器上去四处探查。

== 解决办法

我的解决办法的想法来自以下三个来源：

- #link("https://github.com/catern/rsyscall")
- #link("https://peter.bourgon.org/blog/2011/04/27/remote-development-from-mac-to-linux.html")
- #link("https://github.com/dsherret/dax")

`rsyscall` 的大想法是，可以用直接风格来编写分布式系统。在本地编程时，通过发出系统调用来做事：

```zig
const fd = open("/etc/passwd");
```

如果指定想在哪台机器上运行系统调用，这种 API 就可以用来在远程机器上做事：

```zig
const fd_local = open(.host, "/etc/passwd");
const fd_cloud = open(.{.addr = "1.2.3.4"}, "/etc/passwd");
```

直接操作是最自然的 API，把它扩展到网络边界之外是值得的。

#divider

Peter 的文章把类似的想法应用于一项狭窄的日常任务：在 Mac 上开发，在 Linux 上测试。Peter 建议了两个脚本：

`remote-sync` 同步本地项目和远程项目。如果在 `~/p/tb` 文件夹中运行 `remote-sync`，`~/p/tb` 就会出现在远程机器上。由 `rsync` 来做重活，而包装脚本实现 `DWIM` 行为。

通常接着运行 #display[`remote-run some --command`，]它在远程机器上相应的目录中运行命令，并把输出转发回来。

所以，当我想在自己的 Linux 机器上测试对 `tigerbeetle` 的本地改动时，shell 会话大致是这样的：

```console
$ cd ~/p/tb/work
$ code . # 在这里鼓捣代码
$ remote-sync
$ remote-run ./zig/zig build test
```

杀手级特性是 shell 补全可以使用。我先利用本地命令与远程命令相同（包括路径等等）这一点，输入想运行的命令，然后按下 `^A`，在前面加上 `remote-run`（实际上，我有 `rr` 别名，它把同步和运行结合在一起）。

这里重要的不是命令本身，而是思维模型的转变。在传统的 ssh 加 vim 设置中，不得不同时应付状态各自独立的两台机器，即本地的和远程的。使用 `remote-sync` 时，各机器的状态相同，只需要选择是在这里还是在那里运行命令。

只有两台机器时，区别感觉是学究式的。但如果想在#emph[六]台机器上运行测试，ssh 的做法就失败了：你不会想用 vim 把对源文件的改动重做六次，而确实想把编辑代码的地方与运行代码的（一个或多个）地方分开。这是一般的模式：如果对设计的某个特定方面没有把握，就试着把核心抽象的基数从 1 增加到 2。

#divider

第三个组成部分，即 `dax` 库，相当平凡，就是用于编写 shell 脚本的 JavaScript 库。值得注意的方面有：

- JavaScript 的#link("https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals")[模板字面量]，它使得可以用构造上就安全的方式来实现命令插值。在处理 #display[#raw(" $`ls ${paths}`")]时，从来不会具体地形成字符串，一路到 `exec` 系统调用都是数组（#link("https://matklad.github.io/2021/07/30/shell-injection.html")[关于这个主题的更多内容]）。

- JavaScript 的 async/await，它使管理#emph[并发]进程（本地的或远程的）变得自然：

  ```ts
  await Promise.all([
    $`sleep 5`,
    $`remote-run sleep 5`,
  ]);
  ```

- 此外，具体到 deno，它#link("https://docs.deno.com/api/deno/~/Deno.CommandOptions.detached")[英勇地努力]施行进程层面的结构化并发，确保脚本所生成的进程不会比脚本本身活得更久，除非明确地标记为 `detached`，这是 UNIX 的一个#link("https://github.com/oconnor663/duct.py/blob/0764961a8c799873a9375d4100ae9ddbee624594/gotchas.md#killing-grandchild-processes")[酸]#link("http://catern.com/process.html#orgaf6e157")[点]。

#divider

把这三个想法结合起来，我现在有了叫做 `box` 的 deno 脚本，它提供多路复用的界面，用来在临时的集群上运行临时的代码。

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

我喜欢它！还没有在实战中用过，但这是我长期以来一直想要的东西，现在我有了

== 结构

实现上述内容的问题在于，我对现代的云毫无实际经验。我今天才创建自己的 AWS 账户，而光是看着控制台的界面，就激起了我重读《城堡》的冲动。它不对我的胃口。但我有一个假说：AI 应当擅长应付巴洛克式的云 API，而它大体上成立。

我从几段粗略的、极其高层面的描述开始，说明想得到什么。根本不是规格说明，只是朝着未知的未知大致地比划一下。然后，我让 ChatGPT 把那两段话扩展为差不多完整的规格说明，好交给 agent 去实现。

这个阶段使我发现了一堆未知的东西。例如，我根本没有想到，需要以某种方式来标识机器，ChatGPT 建议使用随机的十六进制数，而我意识到，自己确实需要 0,1,2 这样的命名方案，才能简洁地指定成批的机器。在思考这一点时，我意识到，顺序编号的方案还有一个优点：我#emph[不能]同时运行两个集群，对我的用例来说，这是可取的性质。如果忘了关掉某台机器，我宁愿在试图重新创建同名机器时得到错误，而不是悄无声息地避开冲突。类似地，原来权限和网络访问规则的问题也需要考虑，还有我需要哪个区域、哪个镜像。

有了规格说明文档，我就转向 Claude code，来做真正的实现工作。第一步是进一步改进规格说明，问 Claude 有没有什么不清楚的地方。那里有几处有意思的澄清。

首先，ChatGPT 最初的规格说明没有理解我所说的“当前目录映射”的想法，即我想让本地的 `~/p/tb/work` 出现为远程的 `~/p/tb/work`，即使两边的 `~` 不同。ChatGPT 生成了不正确的描述#emph[和]不正确的例子。我手工纠正了例子，但没能写出简洁而正确的描述。Claude 从例子出发修正了它。我感觉自己需要更多地内化这一点：对目前这一批 AI 来说，例子似乎比规则有价值得多。

其次，规格说明中包括了我的愿望：一旦不再使用机器，就自动关机，只是为了确保离开房间时不会忘记关灯。Claude 盘问我在那里#emph[究竟]想要什么，而我要求它按我的意思做就行。

规格说明最后是 6KiB 的英语散文。最终的实现是 14KiB 的 TypeScript。我没有使规格说明与实现保持完全同步，但我认为两者最后相当接近。这意味着，散文式的规格说明比代码稍微紧凑一些，但没有#emph[紧凑多少]。

我的下一步是试着一次就让它写出来（one-shot）。好吧，这很尴尬，而且我通常避免在这个博客中说脏话，但我刚才把它误打成了“one-shit”，嗯，这个传神的描述，我没法再改进了。结果就是不好（稍后会更多地谈论为什么），所以我几乎立即就决定把它扔掉，开始采用更增量的做法。

在我的#link("https://matklad.github.io/2025/08/31/vibe-coding-terminal-editor.html")[上一篇氛围文章]中，我注意到 LLM 擅长闭合回路。这里的一种变体是，LLM 擅长产生结果，但不一定是好的代码。我相当确信，如果当时让 agent 迭代最初的脚本，并真的对着 AWS #emph[运行]它，我会得到能用的东西。我不想走那条路，原因有三：

- 启动虚拟机需要时间，这会显著降低 agent 迭代的吞吐量。
- 我绝不会让 agent 使用真正的 AWS 账户来运行，因为 AWS 没有万无一失的方法来限制费用。
- 我相当确信，这个脚本会成为我的工作流程的一部分，至少持续好几年，所以我#emph[更]在意长期的代码维护，而不是立即的结果。

而且，如前所述，代码感觉不好，具体的原因如下：

- 它不是我会写出的代码，缺少我的个性，这使我难以一眼就理解它。
- 代码没有任何个性可言。它也许能用，不是“天真的坏”，不像学习编程时写下的第一段代码，但那里没有任何好的东西。
- 我从来不会事先就知道代码#emph[应当]是什么样子。我不设计解决办法，而是在重构的过程中发现它们。我最好的一些工作，是花一个安静的周末，重写在我之前实现的大型子系统，因为手头有了#emph[某个]实现，我就有可能看到#emph[需要]做的事的真正的、美丽的核心。面对一堆倾倒出来的劣质代码，我甚至没有机会看出可能有什么不对。
- 特别是，在打磨代码时（就像锻造铁器一样），经常会回到需求，并改变它们。还记得我那个有歧义的“关闭空闲集群”的请求吗？Claude 试图按我的意思做，创造出由 bash 脚本、时间戳文件、PAM 策略和 systemd 单元构成的可怕的一团乱麻。但那里的正确答案是“要不干脆不要这个功能？”（相比之下，8 小时后直接关掉机器，只要一行代码）。

增量的做法效果好得多，Claude 擅长填空。对 `box-v2`，我所做的第一件事就是手工输入：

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

然后，我要求 Claude 完成 `CLIParse` 函数，并对结果感到满意。注意#display[#link("https://haskellforall.com/2026/01/prompting-101-show-dont-tell")[《Show, Don’t Tell》]]

我没有#emph[要求] Claude 避免抛出异常，而要快速失败。我只是给出 `fatal` 函数，其余的由它来补全。

我不能说 `CLIParse` #emph[内部]的代码是一流的。我多半会写出更斯巴达式的东西。但重要的是，在这个层次上，我不在意。对 CLI 参数作语法分析的抽象，在我看来感觉是对的，而细节以后总可以修正。整个氛围编程的会话就是这样展开的：我提供结构，Claude 按编号填色。

特别是，有了那个 CLI 语法分析的结构，Claude 没有费多大力气就以令人满意的方式加入了新的子命令和新的参数。唯一的麻烦是，当我要求给 `sync` 加入可选的路径时，它采用了 `string | null`，而我强烈偏爱 `string | undefined`。显然，在 JavaScript 中最好选定一种空值并坚持使用它。而 `undefined` 不可避免，这就预先决定了赢家。由于这个参数是以增量的小改动加入的，纠正方向是平凡的。

null 与 undefined 的问题，也许说明了我为什么抱怨代码缺少个性。`| null` 是默认的、没有作出选择的选择。`| undefined` 则是一种洞见，我个人是从 VS Code 的 LSP 实现中学到的。

手写骨架/氛围编程填充内脏的做法，不仅对 CLI 有效。我写下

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

然后要求 Claude 根据 SPEC.md 写出特定函数的函数体。

与 CLI 不同，Claude 自己没能遵循这种模式。只有一个例子时，它并不显然，但总体的结构是，`instanceXXX` 是对单台机器的 AWS 层面的操作，而 `mainXXX` 是 CLI 层面的控制流，处理循环和并行。当我要求 Claude 实现 `box run`，而自己#emph[没有]作 `main` / `instance` 的拆分时，Claude 没有注意到这一点，需要纠正方向。

== 实现

#emph[然而]，在实际的逻辑方面，Claude #emph[大获]成功。要写出下面的代码，我得花好几个小时来获取特定的、不可重用的知识：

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

我想谨慎一些：我不能担保上面片段的#emph[正确性]，特别是#emph[完整性]。然而，考虑到这个问题的性质，我可以直接运行代码并看到结果，所以我觉得没问题。如果我自己来写，也完全会采用试错的做法。

然后是综合：在实现了好几个实例命令之后，我注意到，其中许多都从查询 AWS 开始，把像“1”这样的符号化的机器名解析为 AWS 的名字/IP。这时我意识到，解析符号名是这个问题的基本组成部分，而且它应当只发生一次，这就得到了以下重构之后的代码形状：

```ts
async function main() {
  const cli = CLIParse(Deno.args);
  const instances = await instanceMap();

  if (cli.tag === "create") return await mainCreate(instances, cli.count);
  if (cli.tag === "destroy") return await mainDestroy(instances, cli.boxes);
  ...
}
```

Claude 提取逻辑还可以，但搞乱了整体的代码布局，所以最后的代码移动由我来做。“上下文”参数要放在#emph[最前面]，而不是最后，由于视觉上的对齐，共同的前缀比共同的后缀更有价值。

最初“一次写出”的实现也没有作事先的查询。这是一个例子，说明有的问题形状，我只有在近距离地处理代码时才会发现。

#divider

当然，脚本第一次并没有完美地工作，我们需要在真正的机器上作不少次迭代，既为了修正编码的 bug，也为了填补规格说明中的空白。这是一次有意思的经历：以极快的速度把新手错误犯了一遍。Claude 制造了天真的 bug，但也擅长修正它们。

例如，当我第一次在 `box create` 之后尝试 `box ssh` 时，得到了错误。把它粘贴给 Claude，立即就显示出了问题。最初，代码执行的是 #display[`aws ec2 wait instance-running`]而不是 #display[`aws ec2 wait instance-status-ok`。]

前者检查实例在逻辑上是否已创建，后者则等到操作系统启动完毕。两者都存在是合理的，区别也很清楚（而且同样清楚的是，操作系统启动完毕 != SSH 守护进程已启动）。Claude 在这里的价值在于，为我已经知道存在的概念提供了具体的名字。

另一个有趣的问题与磁盘有关。我注意到，虽然实例有 SSD，但其实没有使用它。我要求 Claude 把它挂载为 home，但没有成功。Claude 立即要求我运行 #display[`$ box run 0 cat /var/some/unintuitive/long/path.log`，]而那份日志立即显示出了问题。这很了不起！在我典型的 Linux 调试日中，50% 的时间浪费在不知道存在某份有用的日志上，而另外 50% 则用来寻找我知道应当存在于#emph[某处]的日志。

在这次修正之后，我不能再 SSH 了。粘贴错误之后，立即就得到了答案：由于在 `/home` 上挂载，我们覆盖了先前配置的 ssh 密钥。

这样的迭代还有几次。新手错误#emph[确实]犯了，但调试和修正它们的速度，比我个人的知识所允许的快#emph[得多]（而且，我还是觉得，那是琐碎的知识，而不是深刻的、可重用的知识，所以我很乐意把它委托出去！）。

最后，它的工作令人满意，而且，我很乐意维护这些代码，至少在我个人需要它的范围内。在这里，很难衡量生产力的提升，但光是考虑到使它工作所需的 CLI 标志的数目，我就相当确信节省了时间，即使把写作本文也算进去！

== 尾声

我最近读了 Hamming（汉明距离和汉明码的那个 Hamming）的《The Art of Doing Science and Engineering》，其中有一个故事让我难以忘怀：

#quote(block: true)[
我在贝尔电话实验室的一位心理学家朋友，曾经做过一台机器，上面有大约 12 个开关，以及一盏红灯和一盏绿灯。你设置开关，按下按钮，就会亮起红灯或绿灯。第一个人试了 20 次之后，写下关于怎样使绿灯亮起的理论。把这个理论交给下一个受害者，那个人也试 20 次，并写下自己的理论，如此无休止地继续下去。这项测试所宣称的目的是研究理论怎样演化。

但我的朋友，以其为人，已经把灯连接到了一个随机源！有一天，这位朋友对我说，在所有测试中（他们全都是贝尔电话实验室的高级科学家），没有一个人说过其中不含信息。我立即指出，他们当中没有一个是统计学家或信息论学者，而这正是对随机性了如指掌的两类人。一查，果然如我所料！
]
