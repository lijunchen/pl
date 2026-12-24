#import "../common.typ": *

= ; echo “Shell 注入” <matklad-shell-injection>

#note[原文：#link("https://matklad.github.io/2021/07/30/shell-injection.html")[; echo "Shell Injection"]，2021 年 7 月 30 日发布。]

本文是对 #link("https://en.wikipedia.org/wiki/Code_injection#Shell_injection")[shell 注入]的入门介绍，这是一种安全漏洞，使攻击者能在用户的机器上执行任意代码。人们对这个问题已有充分的研究，也有简单而高效的解决办法。要让库的 API 保护应用程序开发者免受 shell 注入之害，也相对容易。

我写这篇文章有两个原因。第一，今年我已经在#link("https://old.reddit.com/r/rust/comments/ls096k/rust_cmd_lib_v010_to_write_shellscript_like_tasks/goqlv3m/")[三个]#link("https://lobste.rs/s/9yu5sl/after_discussion_here_i_created_lib_for#c_ckkova")[不同的]#link("https://lobste.rs/s/p1hict/zxpy_tool_for_shell_scripting_python#c_zuaapx")[库]中指出过这个问题。看来，这个问题虽然研究得很充分，却并不广为人知，所以把一些事情重复一遍也许会有帮助。第二，我最近报告了 VS Code 某个 API 的一个相关问题，我想把本文用作一条扩展的 GitHub 评论 :-)

== 脚本被攻陷奇案

当一个程序需要执行另一个程序，而其中一个参数由用户/攻击者控制时，就可能发生 shell 注入。作为示范例子，让我们快速写一个脚本，从 stdin 读取一列 URL，并对其中每一个运行 `curl`。

这不现实，但短小而能说明问题。用 NodeJS 写，脚本可以是这样的：

#listing(cap: [curl-all.js])[
```js
const readline = require('readline');

const util = require('util');
const exec = util.promisify(require('child_process').exec);

async function main() {
  const input = readline.createInterface({
    input: process.stdin,
    output: process.stdout,
    terminal: false,
  });

  for await (const line of input) {
    if (line.trim().length > 0) {
      const { stdout, stderr } = await exec(`curl ${line}`);
      console.log({ stdout, stderr });
    }
  }
}

main()
```
]

我本想用 Rust 来写，可惜它不会受到这种攻击 :)

值得注意的是这一行：

```js
const { stdout, stderr } = await exec(`curl ${line}`);
```

在这里，我们使用 node 的 #link("https://nodejs.org/api/child_process.html#child_process_child_process_exec_command_options_callback")[`exec`] API 来启动 `curl` 子进程，把一行输入作为参数传入。

对简单的情形似乎有效？

```console
$ cat urls.txt
<https://example.com>

$ node curl-all.js < urls.txt
{
  stdout: '<!doctype html>...</html>\n',
  stderr: '% Total    % Received ...'
}
```

但如果输入稍微更有想象力一些呢？

```console
$ node main.js < malice_in_the_wonderland.txt
{
  stdout: 'PWNED, reading your secrets from /etc/passwd\n' +
    'root:x:0:0:System administrator:/root:/bin/fish\n' +
    '...' +
    'matklad:x:1000:100::/home/matklad:/bin/fish\n',
  stderr: "curl: try 'curl --help' for more information\n"
}
```

感觉不妙：脚本似乎以某种方式读取了我的 `/etc/passwd` 的内容。这是怎么发生的？我们只调用了 `curl` 啊。

== 启动进程

要理解刚才发生了什么，需要稍微了解一下启动进程一般是怎样工作的。这一节有些 UNIX 特有的内容，在 Windows 上，实现方式有点不同。不过，总体的结论也同样成立。

以命令行参数运行程序的主要 API 是 `exec` 函数族。例如，这是 `execve`：

```c
int execve(const char *pathname, char *const argv[],
           char *const envp[]);
```

它接受程序名（`pathname`）、命令行参数列表（`argv`）和新进程的环境变量列表（`envp`），并用它们来运行指定的二进制文件。这究竟是怎样发生的，是一个情节曲折的迷人故事，但超出了本文的范围。

不过奇怪的是，底层的系统 API 想要的是参数数组，而 node 的 `child_process.exec` 函数却只接受一个字符串：`exec("curl http://example.com")`。

让我们来弄清楚！为此，我们会使用 #link("https://strace.io")[strace] 工具。这个工具检查（跟踪）程序所调用的所有系统调用。我们让 `strace` 专门寻找 `execve`，以了解 node 的 `exec` 怎样映射到底层系统的 API。我们需要 `--follow` 参数来跟踪所有进程，而不只是顶层进程。为了减少输出，只打印 `execve`，我们使用 `--trace` 标志：

```console
$ strace --follow --trace execve node main.js < urls.txt
execve("/bin/node", ["node", "curl-all.js"], 0x7fff97776be0)
...
execve("/bin/sh", ["/bin/sh", "-c", "curl https://example.com"], 0x3fcacc0)
...
execve("/bin/curl", ["curl", "https://example.com"], 0xec4008)
```

我们在这里看到的第一个 `execve`，是最初对 `node` 二进制文件本身的调用。最后一个是我们想做的事：以单个参数（一个 url）启动 `curl`。而中间那个，是 node 的 `exec` 实际上所做的。

让我们仔细看看：

```
/bin/sh -c "curl https://example.com"
```

在这里，node 以两个参数调用 `sh` 二进制文件（系统的 shell）：`-c`，以及我们最初传给 `child_process.exec` 的字符串。`-c` 代表 command，指示 shell 把这个值解释为 shell 命令，对它作语法分析，然后运行它。

换句话说，node 不是直接运行命令，而是让 shell 来干重活。但 shell 是 shell 语言的解释器，通过精心构造 `exec` 的输入，就可以让它运行任意代码。具体说来，上面那个糟糕的例子中所用的载荷就是这样：

#listing(cap: [malice#emph[in]the\_wonderland.txt])[
```
; echo 'PWNED, reading your secrets from /etc/passwd' && cat /etc/passwd
```
]

经过字符串插值，得到的命令是

```
/bin/sh -c "curl; echo '...' && cat /etc/passwd"
```

也就是说，先运行 `curl`，再运行 `echo`，然后读取 `/etc/passwd`。

== 研究历史的人注定要重蹈覆辙

node 中有一个等价的安全 API：#link("https://nodejs.org/api/child_process.html#child_process_child_process_spawn_command_args_options")[`spawn`]。与 `exec` 不同，它使用参数数组，而不是单个字符串。

```js
-  exec(`curl ${line}`)
+ spawn("curl", line)
```

在内部，这个 API 绕过 shell，直接使用 `execve`。因此，它不会受到 shell 注入：攻击者可以用恶意的参数运行 `curl`，但不能运行 `curl` 以外的东西。

注意，用 `spawn` 来实现 `exec` 很容易：

```js
function myExec(cmd) {
  return spawn("/bin/sh", "-c", cmd)
}
```

在许多语言中，这都是常见的模式：

- 有一个 `exec` 风格的函数，它接受字符串，在幕后启动 `/bin/sh -c`；
- 这个函数的文档中有一大段免责声明，说把它用于用户输入是个坏主意；
- 有一个安全的替代函数，它以数组的形式接受参数，直接启动进程。

既然可以有安全的版本，而且还更直接，为什么要提供可以遭人利用的 API？我不知道，但我猜大多只是历史原因。C 有 #link("https://en.cppreference.com/w/c/program/system")[`system`]，Perl 的反引号直接与之对应，Ruby 的反引号来自 Perl，Python 干脆就有 `system`，而 node 很可能受到了所有这些脚本语言的影响。

注意，安全并不是基于 `/bin/sh -c` 的 API 的唯一问题。想了解其余的问题，请读#link("https://julialang.org/blog/2012/03/shelling-out-sucks/")[另一篇文章]。

== 要点

如果你是#strong[应用程序开发者]，要意识到存在这个问题。仔细阅读语言的文档：启动进程的函数很可能有两种。注意 shell 注入与 #link("https://en.wikipedia.org/wiki/SQL_injection")[SQL 注入]和 #link("https://en.wikipedia.org/wiki/Cross-site_scripting")[XSS] 的相似之处。

如果你#strong[开发库]，以便人们方便地使用外部进程，那就只使用并公开底层平台中不经过 shell 的 API。

如果你#strong[构建新平台]，一开始就不要提供 `bin/sh -c` API。要像 #link("https://deno.land/manual@v1.12.2/examples/subprocess")[deno] 那样（还有 Go、Rust、Julia），不要像 #link("https://nodejs.org/api/child_process.html#child_process_child_process_exec_command_options_callback")[node] 那样（还有 Python、Ruby、Perl、C）。如果由于历史原因#emph[不得不]维护这样的 API，就要清楚地记载 shell 注入的问题。说明怎样手工执行 `/bin/sh -c`，可能也是个好主意。

如果你在#strong[设计程序设计语言]，要小心对待字符串插值语法。重要的是，字符串插值应当可以用来安全地启动命令。这大体上意味着，库的作者应当能把 `"cmd -j $arg1 -f $arg2"` 字面量拆解成两个（编译时的）数组：`["cmd -j ", " -f "]` 和 `[arg1, arg2]`。如果语言不提供这个特性，库的作者就会去拆分插值之后的字符串，而这是不安全的（不只对调用 shell 如此，对拼接 SQL 或 HTML 也一样）。值得学习的好例子有 JavaScript 的#link("https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals#tagged_templates")[带标签的模板]和 Julia 的#link("https://julialang.org/blog/2013/04/put-this-in-your-pipe/#do-nothing_backticks")[反引号]。

== VS Code 又是怎么回事？

哦对，这才是我写这篇东西的真正原因。这一节的太长不看版是，我想抱怨一下某个具体的 API 设计。

故事始于 #link("https://github.com/rust-analyzer/rust-analyzer/issues/9058")[\#9058]。

我正高高兴兴地改着某个 Rust 库。某一刻，我按下了 #link("https://rust-analyzer.github.io")[rust-analyzer] 中的“运行测试”按钮。出乎意料，我不小心把自己给攻陷了！

```
Executing task: cargo test --doc --- Plotter<D>::line_fill --nocapture

warning: An error occurred while redirecting file 'D'
open: No such file or directory

The terminal process
/bin/fish '-c', 'cargo test --doc --- Plotter<D>::line_fill --nocapture'
failed to launch (exit code: 1).

Terminal will be reused by tasks, press any key to close it.
```

真令人失望。拜托，我帮忙维护的代码里怎么会有 shell 注入？虽然这对 rust-analyzer 来说不是大问题（我们的安全模型假定代码可信，因为按照设计，`rustup`、`cargo` 和 `rustc` 都能执行任意代码），但它绝对是对我审美情趣的沉重打击！

查看 git 历史，正是我在评审时漏掉了“把参数拼接成单个字符串”。所以，我绝对是问题的一部分。但另一部分在于，竟然存在接受单个字符串的 API。

来看看这个 API：

```ts
export class ShellExecution {
  /**
    * 用完整的命令行创建一个 shell 执行。
    *
    * @param commandLine 要执行的命令行。
    * @param options 所启动的 shell 的可选选项。
    */
  constructor(
    commandLine: string,
    options?: ShellExecutionOptions
  );

  /* ... */
}
```

所以，这正是我所描述的东西：一个接受单个字符串的、启动进程的 API。我想，在这里它#emph[也许]甚至是合理的：这个 API 会在图形界面中打开一个真正的 shell，命令结束之后，用户可以与它交互。

总之，四处看了看之后，我很快就找到另一个 API，它#emph[看起来]（响起不祥的背景音乐）正是我要找的：

```ts

export class ShellExecution {
  /**
    * 用命令和参数创建一个 shell 执行。
    * 真正执行时，编辑器会用命令和参数构造出
    * 命令行。这个过程涉及解释，特别是在加引
    * 号方面。如果需要完全控制命令行，请使用
    * 以完整命令行创建 `ShellExecution` 的那个
    * 构造函数。
    *
    * @param command 要执行的命令。
    * @param args 命令的参数。
    * @param options 所启动的 shell 的可选选项。
    */
  constructor(
    command: string | ShellQuotedString,
    args: (string | ShellQuotedString)[],
    options?: ShellExecutionOptions
  );
}
```

这个 API 接受字符串数组。它还试图就加引号说点什么，这是个好兆头！措辞令人费解，但它似乎是在努力向我解释，传入 `["ls", ">", "out.txt"]` 其实不会重定向，因为 `>` 会加上引号。这正是我想要的！两个 API 都没有任何安全说明，这令人担忧，不过算了。

于是，我重构代码，改用第二个构造函数，结果 🥁 🥁 🥁，行为完全一样！原来，这个 API 接受参数数组之后，只是把它们拼接起来，除非我显式地说明每个参数都需要转义。

我抱怨的#emph[正是这一点]：这个 API 看起来对不可信的用户输入是安全的，其实不然。人家讲究“防误用”，它却在“防‘防误用’”。

就是这些，感谢阅读！
