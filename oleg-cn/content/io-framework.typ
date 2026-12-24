#import "../common.typ": *

= 输入输出框架提案 <oleg-io-framework>

#note[原文：#link("https://okmij.org/ftp/Scheme/io.txt")[I/O Framework Proposal]。索引页条目见 #link("https://okmij.org/ftp/Haskell/Iteratee/#for-layering")[Justifying layered streams for input processing]（已收入本文集的《增量的多层输入处理与汇集枚举》）。]

== 原则

*这是一个框架.* 本文档提议一个框架，用来构建各种管道（duct）。提案还定义了几种标准的管道，如固定块和可变块的输入输出管道、文件管道和进程管道（pipe）。每种管道都可以扩展（在上面再叠一层）。

本提案不关心管道实现的低层细节。例如，访问方法（即“URL 方案”）“`firewire:`”，可以通过链接外部（外部函数）Firewire 协议库来实现，也可以用适当定义的 peek 和 poke 函数来实现。

访问设备寄存器和 I/O 空间、处理中断、访问 I/O 卡上的固件，都明确不在本提案之列。顺便说一句，这些低层功能都可以通过外部函数接口做到。

*分层至关重要.* 分层是一项主要特性。一个 I/O 流可以叠在另一个 I/O 流之上，如此等等，形成层次结构乃至有向无环图。例如，最底层的流可以按八位组或以太网帧读取数据，它上面的流可以提供字符或字节的抽象，别的流则可以负责把数据组装成字、数据结构或字符。#emph[常常]有用的一种做法，是叠加这样一个流：它从低层的流中至多只能读取 N 个单位（八位组、位等），此后新的流就应返回 EOF。叠加的流可以透明地累计所读数据的 SHA-1 摘要，事后再检查签名。重要的是能在运行时压入和剥去各层；处理携带多部分消息的 HTTP 流时，后者不可或缺。字符编码的一切问题都可以交给高层的流。

一层之下的底层管道，总可以通过属性 `parent-duct` 取得。利用这个属性，可以在整串的层中穿行，读取或设置任何一层的属性。不会隐式地作同步。这可能造成不一致，正如先用 `fopen()` 打开流，再对该流的 `fileno()` 的结果调用 `lseek()` 也可能造成不一致一样。如果是在分布式环境中工作，就很难在“协议”中保证一致性。

*可扩展性.* 框架必须允许增加新的管道类型，例如用来支持包括终端在内的各种特殊设备，支持 mmap、firewire、SCSI、光纤通道等协议，以及同步和异步的输入输出。

有了可扩展性和通用性，我们就不必在本提案中描述所有可能的输入输出行为。因此，本提案可以放心地把终端 I/O、HTTP 协议、TLS 协议等交给其他 SRFI。本提案只规定最低限度的内容：能够扩展成任何其他东西的“`null:`”管道、固定缓冲区和可变缓冲区的输入输出、普通文件的输入输出、进程管道的输入输出。

*它不是 POSIX，但应能在 POSIX 上运行.* 我们不应认为自己受 POSIX 约束，只需确保我们想出来的东西能以某种方式用 POSIX 实现。也许一个 Scheme 函数会对应几个 POSIX 调用，反过来也可能。许多 POSIX 接口都明显带有 C 缺少元组和列表数据类型的痕迹。此外，我们的 Scheme 输入输出函数不必一字不差地遵循 POSIX 语义。尽管如此，对数据传输的控制，应当达到一些用户所期待、所需要的程度。所以，POSIX 的很大一部分乃至全部功能都会以某种方式提供。但是我们明确声明，不以在每个细节上都符合 POSIX 为目标。

*输入输出的单位各不相同.* 输入输出的单位，就是通过管道读或写的一份不可分割的数据。实际上，管道以单位的向量来传输数据。不同的管道对单位有不同的看法：有的处理八位组（小整数），有的处理字符，有的处理帧，有的处理大整数或浮点数，有的处理用户定义的结构。单位的（位）长可以固定，也可以变化。用户可以查询管道的单位大小（以八位组或位计）。

所有的读写接口都特意对单位保持多态。传输数据的方法接受由待传输的单位组成的向量，或者用来装入传入数据的向量。向量可以是 `u8vector`、`f64vector`（SRFI-4）等同质向量，可以是字符串，也可以是真正的 Scheme 向量。

问：位怎么办？用布尔值的向量，还是用紧凑的 `u8vector`？

*它不是字符输入输出.* 字符输入输出（连同编码、区域设置等问题）属于更高层的管道。分层之后，就能（用低层的流）读取原始字节，暂停和恢复字符的编码，读取半个字符，随时改变编码，等等。处理含有多部分数据的 HTTP 流时，这些都是必须做的。本提案能够容纳各式各样的字符输入输出，但把它留给别的 SRFI。

*它既不冒险，也不是未经检验.* 本提案的总体思路，与 OpenSSL 的 Basic IO 层［BIO］以及 Java 2 微型版（J2ME）的“connection”［J2ME］密切相关。这些都是成熟的、广泛使用的实现。有些想法和灵感借自 NetGraph［NetGraph］和 Plan9。本提案中没有什么冒险或未经检验的东西。

*只有五个函数.* 本提案定义了一种数据结构，即 `OS:duct`，以及它上面的仅仅五个函数，而且 `read` 和 `write` 不在其中！这些函数是：`OS:duct-open`、`OS:duct-extend`、`OS:duct?`、`OS:duct-property-get` 和 `OS:duct-property-set!`。其他各种输入输出函数，包括 `read-char`、`peek-char`、`write-char` 和 `ioctl`，都可以用这五个基本函数来实现。

*属性.* 数据的传输和控制，全都通过读写#emph[属性]来进行。属性可以是“真实的”（即数据结构中的槽），也可以是“虚拟的”。属性可以只读、只写，或者可读可写。用户绝不应假定，赋给任意属性的值以后还能从该属性中取回。内核黑客不难看出，我们的属性就是“设备寄存器”。必须指出，有些属性的值可以是过程，而过程在 Scheme 中是一等的。

我们之所以把包括读、写和关闭在内的所有操作都实现为读取或设置属性，是为了可扩展性。高层的流可以“拦截”对某个属性或某组属性的读写操作。此外，把一切都归结为读取或设置属性，使我们的接口很通用；任何涉及输入输出的提案都必须如此。

顺便说一句，SNMP 协议就完全是用读取和设置属性来定义的。事实证明，这个协议很灵活，能够管理数量庞大的各种设备。SNMP 也很轻量，容易实现，甚至可以在固件中实现。

*小语言.* 要打开管道，用户必须提交描述目标资源的 URL。要读、写或以其他方式操纵该资源，用户必须读写适当的管道属性。URL 以及 MIB（管理信息库，SNMP 术语，指属性的集合）都是“小语言”。不管小语言的想法在有些人看来多么要不得，我们认为，就通用性和可扩展性而言，这是最好的办法。必须指出，许多其他广泛使用的协议和交互方式，如 HTTP、SNMP、SMTP、/proc 文件系统，也都是用小语言表述的。

具体的管道可以选择把 URL 以及读取和设置属性的动作隐藏在过程式接口的后面，从而给程序员披上一层“眼熟”的 API 外衣。

*错误.* 错误产生异常，如异常 SRFI 和 I/O 条件 SRFI 所述。

*阻塞.* 创建管道时，用户可以指定所希望的阻塞行为。I/O 操作可以无限期地阻塞；可以阻塞一段时间后超时（抛出异常）；也可以根本不阻塞，而是或者调用指定的 `yield` 函数，或者立即从读写函数返回，不传输任何数据。已有管道的阻塞行为可以改变。

像对待 NaN 那样对待超时，会比较容易。每次操作之后都检查超时，实在太麻烦，正如每次算术运算之后都检查溢出或坏数也很麻烦一样。例如，在 Metcast 中，对请求的答复必须在合理的时间内生成。如果花的时间太长，我就中止查询，做好清理。究竟是哪个 I/O 操作或数据库交互阻塞了，对我其实并不重要。再说，如果答复要花太长的时间，客户端或网络服务器反正也会因超时而断开连接。我有一个专门的函数 `within-timeout`，在查询处理的顶层执行。看来 Erlang 也提倡类似的模式，即工作进程与监督进程。监督进程负责监视工作进程，（通过心跳或其他手段）检查它是否在合理的时间内有所进展。如果工作进程看来阻塞了，就把它杀掉重启。

== OS:duct

本提案定义了抽象数据类型 `OS:duct`。`OS:duct` 的对象由谓词 `OS:duct?` 识别。管道通常是一个记录或闭包，它是属性的列表。有些属性，乃至所有属性，都可以是虚拟的。

在参考实现［待写］中，管道是记录，属性的列表是关联表；不过，散列表是更好的选择。属性的列表是记录的一个字段。表示某种特定管道的记录，可以含有供自己私用的其他字段。

提案定义了两个创建管道的函数，一个读取属性的函数和一个设置属性的函数。

=== 创建管道

```
过程： OS:duct-open URL PROPERTY ... -> DUCT
```

`OS:duct-open` 是管道的工厂。

其中 `URL` 是 URL：

```
- 相对的 POSIX 文件名
- 绝对的 POSIX 文件名
file://absolute-POSIX-file-name
http://...
ftp://...
tcp://host-name-or-ip:duct
string:
string:char-data
| command
pipe:command
null:
```

`PROPERTY` 是 `(PROP-NAME PROP-VALUE)` 或 `PROP-NAME`，后者是 `(PROP-NAME #t)` 的简写。许多属性有默认值。`PROP-NAME` 是符号。

一般来说，传给 `OS:duct-open` 的属性是管道属性的子集。通常（虽然并不总是）可以用 `OS:duct-property-get` 和 `OS:duct-property-set!`，从创建好的管道中读取（有时还可以设置）曾传给 `OS:duct-open` 的属性。

`OS:duct-open` 返回创建的管道，或者抛出异常（见 I/O 条件 SRFI）。

=== 在一个管道上创建另一个管道

过程 `OS:duct-open` 可以用来在已有的一个或几个管道上叠加透明或半透明的层。这时，URL 类似于“`input-buffer:`”或“`mime-layer:`”，而其中一个 `PROPERTY` 通常是 `(parent-duct a-parent-duct)`。例子见讨论页。

如果有一个管道 `duct-a`，把它作为 `parent-duct` 传给 `OS:duct-open`，从而在它上面叠加 `duct-b`，那么仍然可以使用 `duct-a`。“扩展”管道并不会破坏低层的管道。不过必须小心，在操纵低层的管道之前，要先对高层的管道作 `sync`。

管道的扩展是动态的：可以给管道加一层，再把加上的层抛开而使用父管道，再给同一个基本管道加上另一层，等等。事实上，处理含有多部分答复的 HTTP 流时，就必须能够动态地加层。

=== 管道谓词

```
过程： OS:duct? DUCT -> BOOL
```

=== 读取与设置

```
过程：OS:duct-property-get DUCT PROP-NAME -> VALUE

过程：OS:duct-property-set! DUCT PROP-NAME NEW-VALUE
```

可以理解，并不是所有的管道属性都可以设置。许多可设置的属性可以是“虚拟的”。所有的 `fcntl` 和 `ioctl` 操作都可以这样来做。例如，要关闭套接字，可以写

```scheme
(OS:duct-property-set! duct 'shutdown 'sender)
```

== 一般属性

（用 SNMP 的术语说）这就是 MIB。也许我们应当在某种程度上采用 MIB 的格式？顺便说一句，SNMP 就是以一份框架文档，加上一组针对各种具体 MIB 的 RFC 来规定的。本提案就是这份框架文档。

下面是属性及其取值范围的不完全列表。高层的管道可以提供更多的属性。有些属性可以用在 `OS:duct-open` 中，有些不可以，还有一些（对特定类型的管道来说）则必须用。所谓属性的默认值，是指该属性可以传给 `OS:duct-open` 而用户没有传时它所取的值。

/ `schema`: 字符串，只读。管道的类型，往往是打开管道所用 URL 的“方案”（schema）部分。`OS:duct-extend` 可以显式地指定这个属性；`OS:duct-open` 不可以使用这个属性。
/ `name`: 任何 Scheme 对象。管道的特定实例的名字、标识。文件管道以文件名命名。
/ `read?`: 布尔值。管道是否可读。\
  ???：后文规定，只有可读的管道才有属性 `read-fn`。那么 `read?` 是不是应当只供打开时使用？
/ `write?`: 布尔值。管道是否可写。\
  ???：只供打开时使用？
/ `append?`: 布尔值，默认为 `#f`。写入管道时，是否总是把数据附加到“目标资源”的末尾。对有些管道来说，这个属性没有意义。
/ `eof?`: 布尔值，默认为 `#f`。管道目前是否处于 EOF。对有些管道来说，这个属性可以设置。
/ `eof-handler`: 过程或 `#f`。遇到 EOF 时做什么。`#f` 表示读取立即结束，传输 0 字节。如果是过程，则它带一个参数，即当前的管道；它的返回结果不予理会。默认值是抛出 EOF 异常的过程。不论怎样处理 EOF，属性 `eof?` 都会置为真。
/ `fail?`: 布尔值，默认为 `#f`。\
  ???：把 `fail?` 和 `eof?` 设为 `#f`，等价于 C 的 `clearerr()` 函数。\
  C++ 的流还有另一个属性 `bad`，流无法打开时就设置它。C++ 引入这个属性，是因为流往往由构造函数打开，而构造函数无法返回失败的标志。那是在 C++ 有异常之前。既然我们有异常，就不需要用一个字段来标明创建对象失败。
/ `schemas`: 只供打开时使用的属性。允许用来打开管道的方案的列表。默认是符号 `'schemas-all`。当我们试图打开的文件，其名字得自从网络收到的数据时，这个属性很有用。我们不希望系统对这样的文件名作过于宽松的解释（结果，客户端如果设法在文件名中塞进前缀 `pipe:`，就会打开通往 shell 的进程管道）。
/ `timeout`: 多态，默认为 0。毫秒数或其他合适的时间值，即 I/O 的超时，操作超时即中止。\
  值为 0：操作可以阻塞到完成为止。\
  值为 `#f`：操作不阻塞。如果操作不能不阻塞地立即完成，读或写就返回，计数为 0。\
  值为 thunk：如果请求的操作即将阻塞，就调用该 thunk。如果（当）thunk 返回，就重试操作。
/ `unit`: 汇集或 `#f`，只读。这个属性表明传输的单位。值 `#f` 表示该属性不适用（例如管道不作任何 I/O，即“null”管道），或者单位的大小可变。如果值不是 `#f`，它就是类型相应的汇集（如果汇集是一般的向量，则至少有 1 个元素）。例如，如果传输的单位是字节，属性 `unit` 的值就是 `u8vector`；如果传输的单位是字符，属性 `unit` 就是字符串。
/ `available-read`: 整数或 `#f`，只读。可以不阻塞地立即从管道读取的单位数。它可以是精确的计数，也可以是（偏低的）估计。例如，如果至少有一个单位的数据立即可用，就可以把该属性设为 1。值 0 表示没有#emph[立即]可用的数据。值 `#f` 表示没有这种信息（例如因为管道只写，或者已经关闭）。\
  应当强调，#emph[一般]来说，我们无法知道下一次读操作会不会阻塞。在这种一般的情形下，属性 `available-read` 的值就是 `#f`。但在某些特定的情形下，管道可以肯定至少能不阻塞地给出 n 个单位，例如这些单位已经在它的缓冲区里了。这时，管道可以把 `available-read` 设为 n，或者不超过 n 的其他数。属性是动态的：读操作之后，`available-read` 几乎肯定会变。\
  只有可读的管道才有这个属性。
/ `out-waiting`: 整数或 `#f`，只读。只有可写的管道才有这个属性。\
  ???：待定
/ `parent-duct`: `OS:duct` 或 `#f`。当前管道之下的低层管道。
/ `sync`、`sync-recursively`: 布尔值，只写（所设的值不予理会）。设置属性 `sync`，就使管道与它底层的管道或操作系统“同步”。换句话说，这个操作把尚未写出的数据提交给低层的管道，或者丢弃预读的数据，可比较 C++ iostream 的 `sync()`。\
  设置属性 `sync-recursively`，还会对底层的管道调用 `sync-recursively`。之后，数据就完全提交了。对文件管道来说，`sync-recursively` 执行 `fsync()`，保证所有尚未完成的写操作都已提交。
/ `close?`: 布尔值。把它设为 `#t` 就关闭管道。
/ `read-fn`、`write-fn`: 读过程与写过程。见下文的 `OS:read` 和 `OS:write`。只有可读的管道才有属性 `read-fn`，只有可写的管道才有属性 `write-fn`。
/ `close-fn`: 带一个参数（OS 管道）的过程，在管道即将关闭时调用。该过程返回后，就设置属性 `closed?`。\
  ???：也许应当叫作 `close-notify-fn`。迄今为止，我们还没有用到它。
/ `sync-fn`: 带一个参数（OS 管道）的过程，用来对管道作 sync（即刷新，flush）。\
  ???：也许应当叫作 `sync-notify-fn`。迄今为止，我们还没有用到它。
/ `buffer-size`: 整数或 `#f`。当前缓冲区的大小，以 I/O 单位计。这个属性与下面的属性 `buffer` 互斥。
/ `buffer`: 向量、字符串、同质向量或 `#f`。当前的 I/O 缓冲区。
/ `read-pos`: 整数或 `#f`，可以是大整数。表示管道中当前位置的整数，含义由管道自行规定。如果不适用（管道不可定位），则为 `#f`。注意，`read-pos` 的结果一般是不透明的整数。只有可读的管道才有这个属性。
/ `write-pos`: 整数或 `#f`，可以是大整数。表示管道中当前位置的整数，单位由管道自行规定。如果不适用（管道不可为写而定位），则为 `#f`。循环缓冲区管道的 `read-pos` 与 `write-pos` 可以正当地不同。只有可写的管道才有这个属性。
/ `ignore`: 整数，只写。跳过指定数目的单位。注意，严格地说，读取属性 `read-pos` 的结果并不给出已读的单位数；在不可定位的管道中，我们也可以跳过一定数目的单位。返回所跳过的单位数；如果不成功或没有实现，则返回 `#f`。

== 读与写

读和写都是通过调用读过程和写过程来进行的，它们存放在属性 `read-fn` 和 `write-fn` 中。这些过程的签名如下：

```
read-proc DUCT VECTOR START END QUALIFIERS ... -> 读出的单位数（整数）
write-proc DUCT VECTOR START END QUALIFIERS ... -> 写入的单位数（整数）
```

其中 `DUCT` 是当前的管道。`VECTOR` 是同质向量、普通向量或字符串。`START` 和 `END` 表示要读或要写的范围，`0 <= START <= END <= (vector-length VECTOR)`。

过程返回实际传输的单位数，它不超过 `(- END START)`。

出错时（有时在遇到 EOF 时，如果要求这样）抛出异常。

需要限定符（`QUALIFIERS`）吗？

== 派生函数

本提案定义了几个便利函数，它们都用五个基本函数实现。有些便利函数在 R5RS 中有定义。

```scheme
(define (OS:duct-read duct buffer start end . others)
     (apply
       (OS:duct-property-get duct 'read-fn) duct buffer start end others))

(define (OS:duct-write duct buffer start end . others)
     (apply
       (OS:duct-property-get duct 'write-fn) duct buffer start end others))

(define (OS:input-duct? duct)
  (and (OS:duct? duct)
    (handle-exceptions exn (begin #f)
      (OS:duct-property-get duct 'read-fn))))

(define (OS:output-duct? duct)
  (and (OS:duct? duct)
    (handle-exceptions exn (begin #f)
      (OS:duct-property-get duct 'write-fn))))

(define (OS:duct-flush duct)
  (OS:duct-property-set! duct 'sync #t))

(define (OS:duct-close duct)
    (OS:duct-property-set! duct 'close? #t))
```

还要定义：

```scheme
read-char
write-char
peek-char
char-ready?
```

== 预定义的管道

*null.*

*固定的输入缓冲区.* 属性：

- `parent-duct`：用来填充缓冲区的管道。该管道应当已经打开，并且能从中读取。
- `buffer`：要使用的缓冲区。缓冲区应当与父管道的传输单位一致。也就是说，如果父管道读取字符，缓冲区可以是字符串（但不能是 `u8vector`）。
- `available-read`：可选的属性。如果设置了且不为 0，就表明给定的输入缓冲区已经装有一定数量的数据。从缓冲区管道读取时，先消费这些数据，然后才用后备的管道来填充缓冲区。
- `read-pos`：可选。如果指定了且大于 0，就把缓冲区中含有有用数据的部分限定为从 `read-pos` 到 `read-pos` + `available-read`（不含）。
- `buffer-size`：这个属性与以上三个属性不相容。如果给出了 `buffer-size`，就是要求管道自行分配给定大小的缓冲区。缓冲区的类型将与父管道的单位类型一致。

`input-buffer:` 层可以支持带缓冲的文件操作、网络操作等。此外，把 `input-buffer:` 管道叠加在 `null:` 管道上，并传给它装有有用数据的缓冲区，就得到以内存为后备的管道，类似于 SRFI-6 的输入字符串端口。

*固定缓冲区.*

*可变缓冲区.*

*文件.*

```
O_NONBLOCK      打开时不阻塞
O_APPEND        每次写都附加
O_CREAT         文件不存在则创建
O_TRUNC         把大小截断为 0
O_EXCL          创建时如果文件已存在则出错
O_SHLOCK        原子地获取共享锁
O_EXLOCK        原子地获取排他锁
O_DIRECT        消除或减少缓存的影响
O_FSYNC         同步写
O_NOFOLLOW      不跟随符号链接
```

- `'create`，布尔值，默认为 `#f`：不存在则创建。
- `append`，即 `fcntl/O_APPEND` 和 `open/O_APPEND`。
- 异常：见 I/O 条件 SRFI 和 open(2) 手册页。
- 属性 `clone`：执行 `fcntl/F_DUPFD`，在新的描述符上克隆管道。
- `close-on-exec`：`fcntl/F_GETFD` 和 `F_SETFD`。
- 属性 `sigio-own`：取得目前接收 SIGIO 和 SIGURG 信号的进程号或进程组；进程组以负值返回。`fcntl/F_GETOWN`、`F_SETOWN`。#footnote[译注　原文写作 `F_GETOWN/F_GETOWN`，后一个当为 `F_SETOWN`。]
- 属性 `async` 应当能赋以进程号和标志。
- `append`、`direct`、`async`：可设置。
- `advisory-lock`：过程或 `#f`。
- `fileno`（原生的句柄：小心使用！）。
- 取得已打开文件的 stat。

*进程管道.*

*clientsocket:.* 属性 `'shutdown`。

其他 URL 方案的名字（ftp、http 等），由别的 SRFI 定义。

== 例子与用例#footnote[译注　原文这一节只列出了题目。]

- 实现字符串管道
- 从普通文件读取（阻塞）
- 附加到文件（没有争用）
- 对文件随机写（使用建议性锁和超时）
- 从进程管道非阻塞地读取
- 在多线程程序中从文件读取
- 从 HTTP 流读取：叠加固定缓冲区的例子
- 其他例子：从 mmap 的文件和套接字读取

== 来源与灵感

- Gambit-C Scheme 系统的管道（duct）
- C++ 流库（旧版）
- Netgraph
- Plan9
- Tcl 的 channel？
- OpenSSL 的 BIO
- SNMP/MIB。SNMP 由一份框架文档和一组针对各种具体 MIB 的 RFC 来规定。

== 参考资料

［BIO］BIO，OpenSSL 的基本 I/O 抽象 \
#link("http://www.openssl.org/docs/crypto/bio.html")

［J2ME］文献待补。

［NetGraph］#link("http://www.FreeBSD.org/cgi/man.cgi?query=netgraph&sektion=4") \
可以看到，这是一种非常灵活的体系结构。人们已经实现了各种协议（如 PPPoE、MAC 地址过滤等等）。不过 Netgraph 在内核中，而我想在用户空间中有类似的东西。看来，其中大部分都可以用套接字和文件句柄作为后端轻松地实现。

［Plan9］最好的去处是 \
#link("http://www.vitanuova.com/inferno/index.html") \
#link("http://www.vitanuova.com/plan9/main.html") \
顺便说一句，Plan9 的文档（特别是 9P 的手册页）#link("http://plan9.bell-labs.com/magic/man2html/5/0intro") 提示了怎样把各种目录函数“折叠”进我们基于文件的框架。不过，目录这个题目也许应当留待以后探讨。

［SNMP］文献待补。
