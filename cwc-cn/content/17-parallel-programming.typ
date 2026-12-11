#import "../common.typ": *

= 第 17 章 并行程序设计

借助 #it[call-with-current-continuation]; 原语，Standard ML of New Jersey 能支持多种共享内存的并行与并发程序设计模型。例如：

- #it[Concurrent ML]; 是对 Hoare 的#it[通信顺序进程];模型 \[49, 50\] 的推广。在 Concurrent ML 中，不同线程通过单向通道进行同步通信 \[70, 71, 73\]。

- #it[ML-Threads]; \[31\] 的灵感来自 Modula-2+ 的线程（共享变量和锁的轻量级进程）\[22, 23\]。后者以 Mesa 进程 \[56\] 为基础，而 Mesa 进程又推广了 Hoare 的#it[管程]; \[48\]。

- 一种类似于 Multilisp \[44\] 的 #it[future]; 机制，使严格求值的函数式语言也能以图归约的方式进行同步。

在每种模型中，我们都从一种常规的顺序程序设计语言（如 Standard ML、C 或 Modula-2）出发，添加用来启动新线程以及在线程间通信、同步的原语。这里的线程是共享内存的执行流，也叫轻量级进程。

要在多处理器上实现上述任何一种并行程序设计语言，都需解决两个问题：

1\. #b[调度];执行线程：管理就绪线程的队列和等待其他线程产生事件的队列；封装线程状态，使当前线程能把控制权交给调度器，再由调度器恢复另一个线程先前封装的状态。

2\. #b[多处理器执行];：安排多个处理器同时在同一地址空间中运行，实现处理器间的通信，并对在多个处理器上运行的程序进行并发垃圾回收。

要解决这些问题，编译器、运行时系统及垃圾回收器、调度器与操作系统必须相互配合。例如，编译器必须生成可重入代码，使两个不同的线程同时执行同一个函数时，也不会破坏彼此的变量。运行时系统必须允许每个线程拥有自己的局部存储。操作系统应支持非阻塞输入输出，以免一个线程尝试读取输入时妨碍其他线程运行。

#it[call-with-current-continuation]; 能把线程状态简洁地封装成一个 continuation。这样，几乎整个#b[调度];问题都可以在源语言层面（本例中就是 ML）解决，无需编译器或运行时系统参与 \[93\]。

为说明这一点，我们先介绍一个极其简单的并发程序包在单处理器上的实现。后文再讨论多处理器的问题。

== 17.1　协程与信号量

为说明如何在不修改编译器和运行时系统的情况下实现线程，我们用协程和信号量构造一个很粗略的并发计算模型。这种模型的层次较低，还得靠程序员自己避免竞态条件，我们并不提倡将它直接用作编程语言。不过，它倒能用一个简短的例子说明如何以一等 continuation 实现调度器。

并发包的签名包含启动新线程的函数 #tt("fork");、类型 #tt("semaphore");，以及该类型上的两个操作 #tt("P"); 和 #tt("V");：

```sml
signature COROUTINES =
 sig  val fork:  (unit->unit) -> unit
      val yield: unit -> unit
      type semaphore
      val semaphore: unit -> semaphore
      val P: semaphore -> unit
      val V: semaphore -> unit
 end
```

给定函数 $f$，#tt("fork(");$f$#tt(")"); 会启动 $f$ 并行运行。实际效果是，对 $f()$ 的调用立即返回，$f$ 与调用方同时运行。不过，这个包没有抢占式调度，因此每个线程都应定期调用 #tt("yield");，给其他线程一些运行时间。

信号量是一种特殊变量，有#it[空闲];和#it[占用];两种状态。线程对空闲的信号量执行 $P$，信号量就变为占用；对已占用的信号量执行 $P$，线程就会阻塞，直到其他线程执行 $V$。对已占用的信号量执行 $V$ 时，若没有线程因对它执行 $P$ 而阻塞，它就变为空闲；否则就从等待的线程中恢复一个。对空闲信号量执行 $V$ 的行为未定义。

我们写一个简单的程序来演示协程和信号量的用法。有两个整数数组 $A$ 和 $B$。一个线程从 $A$ 中取数，加倍后放入 $B$；另一个线程从 $B$ 中取数，减半后放回 $A$。但要等对方把值放入数组后，线程才能将其取出，也就是说，不能把同一个值取两次。同样，要等对方读走输出数组某个槽位中的旧值后，线程才能向该槽位写入新值。这种交互方式让人想到“I 结构”\[16\]。

#figure(
  [
```sml
fun back_and_forth(initial) =
let open Coroutines
   fun busy() = let val s = semaphore()
                 in P s; s
                end
   val free = semaphore
   type slot = {value: int ref, put: semaphore, get: semaphore}
   fun nlist 0 f = nil | nlist i f = f i :: nlist (i-1) f
   val A = arrayoflist(
             map(fn i => {value=ref i, put=busy(), get=free()})
                initial)
   val B = arrayoflist(nlist 10
             (fn j => {value=ref 0, put=free(), get=busy()}))
   val Alen = Array.length A and Blen = Array.length B
   fun thread1 (i,j) =
             let val {value=Av,put=Ap,get=Ag} = A sub i
                 val {value=Bv,put=Bp,get=Bg} = B sub j
                 val x = (P Ag; !Av)
              in V Ap; P Bp; Bv := 2*x; V Bg;
                 yield();
                 thread1((i+1) mod Alen, (j+1) mod Blen)
             end
   fun thread2 (i,j) =
             let val {value=Av,put=Ap,get=Ag} = A sub i
                 val {value=Bv,put=Bp,get=Bg} = B sub j
                 val x = (P Bg; !Bv)
              in V Bp; P Ap; Av := x div 2; V Ag;
                 yield();
                 thread2((i+1) mod Alen, (j+1) mod Blen)
             end
 in fork(fn()=>thread1(0,0)); thread2(0,0)
end
```
  ],
  caption: [图 17.1　使用协程和信号量的程序。], numbering: none, supplement: none,
)

#figure(
  [
```sml
structure Coroutines : COROUTINES =
struct
    val queue : unit cont list ref = ref nil
    fun enqueue k = queue := !queue @ [k]
    fun dispatch() = let val head::rest = !queue
                      in queue := rest; throw head ()
                     end
    fun fork f = callcc(fn k => (enqueue k; f(); dispatch()))
    fun yield() = if random() then ()
                  else callcc(fn k => (enqueue k; dispatch()))
    datatype sem = FREE | BUSY of unit cont list
    type semaphore = sem ref
    fun semaphore () = ref FREE
    fun P sem = case !sem
                 of FREE => sem := BUSY nil
                  | BUSY waiters =>
                         callcc(fn k =>
                                (sem := BUSY(waiters@[k]);
                                 dispatch()))
    fun V sem = case !sem
                 of BUSY nil => (sem := FREE)
                  | BUSY(w::rest) => (sem := BUSY rest;
                                      enqueue w)
end
```
  ],
  caption: [图 17.2　协程与信号量的实现。], numbering: none, supplement: none,
)

注意，在 ML 中 #tt("@"); 表示列表拼接。

每个“槽位”由一个 #it[int ref]; 和两个信号量实现。槽满时，#b[put]; 已占用，#b[get]; 空闲；槽空时，#b[put]; 空闲，#b[get]; 已占用#footnote[译注　原文此处对信号量状态的描述有误，这里按图 17.1 的程序改正。]。线程在向槽位写入前须对 #b[put]; 执行 $P$，写入后对 #b[get]; 执行 $V$，通知对方数据已就绪。取出数据时则对调这两个信号量。

完整程序见图 17.1。列表 #it[initial]; 指定数组 $A$ 的初始内容，数组 $B$ 开始时有十个空槽位。

这个协程包的实现比使用它的程序还简单。我们需要一个存放就绪线程的#it[运行队列];。每个挂起的线程用一个 #it[unit cont]; 表示，对这个 continuation 执行 throw，传入一个占位的 unit 值，即可恢复线程。队列本身是一个引用，指向挂起线程的列表。入队时将线程追加到表尾，出队时从表头取出（当然还有更高效的队列实现）。#it[enqueue]; 将线程加入队尾；#it[dispatch]; 则从队列中取出一个线程并恢复其执行。

#it[fork];$(f)$ 先用 #tt("callcc"); 创建一个 continuation $k$，用来恢复 #it[fork]; 的调用方；然后将 $k$ 入队，并执行函数 $f$。于是“子”线程在运行，“父”线程则在运行队列中等待。子线程想必会不时调用 #it[yield]; 让出执行权，而每次让出后终会恢复执行。最后 $f$ 返回，我们用 #it[dispatch]; 调度另一个线程，子线程就此终止（#it[dispatch]; 从不“返回”），运行队列与各信号量等待队列中的线程总数随之减一。

#it[yield]; 更简单：用 #tt("callcc"); 封装当前线程的状态，将它入队，再调度运行队列的队首线程。不过，也不必每次都真的让出执行权；为了好玩，可以随机抛一枚硬币，只在反面朝上时才让出。

信号量表示为一个 #it[ref];，所指的值属于一个数据类型，它有 #tt("BUSY"); 和 #tt("FREE"); 两个构造子。已占用的信号量还带有一个列表，其中是试图对它执行 $P$ 而被阻塞的线程。信号量刚创建时是空闲的。

对空闲信号量执行 $P$，只需将其置为占用（等待列表为空）并返回。对已占用的信号量执行 $P$，则将当前线程加入等待列表，再从运行队列中调度一个就绪线程。

对没有等待线程的已占用信号量执行 $V$，只需将它置为空闲。若有线程等待，则从列表中取出任意一个，加入运行队列。

由于这是一个协程包，绝不会有两个线程同时运行，所以不必担心 $P$ 与 $V$（或两个 $P$ 等）同时执行的情况。若是真正的多处理器版本，或采用抢占式调度的单处理器版本，就要使用常见的互斥技术，例如原子的测试并置位指令。

== 17.2　更好的程序设计模型

用 $P$ 和 $V$ 来编写并发线程，抽象层次相当低。为了编程方便，也为了应用更健壮，我们可能更愿意使用管程、同步通道、future、有向逻辑变量 \[53\] 或 I 结构。这些模型都可用 $P$ 和 $V$ 实现。不过，也许最好把 #tt("callcc"); 与#it[原子测试并置位];指令视为原语，因为信号量本身已经引入了排队的概念，而每个并发包的实现可能各有偏好的队列组织方式。

如上一节所示，#tt("callcc"); 是管理线程与恢复点的利器，简洁而富有表达力。不过我们还希望它足够高效：并行程序多半会频繁使用并发原语（在本例中是 $P$、$V$、#it[fork]; 和 #it[yield];），这些原语的执行成本应当很低。

在采用运行时栈的语言实现中，#it[call-with-current-continuation]; 必须复制栈，而 #it[throw]; 必须恢复栈。栈可以增长到任意高度，因此 #tt("callcc"); 的代价可能很高。要部分避开这个问题，可以让栈保持较小，一旦过大就将它转存到由垃圾回收器管理的堆上；但这又会带来许多新的麻烦 \[47\]。

Standard ML of New Jersey 没有运行时栈，因而没有要复制的东西。捕获当前 continuation（以及执行 throw）的代价，不超过一次普通过程调用加上安装一个异常处理器，大约十来条指令，具体取决于 continuation 中自由变量的个数。用这样的系统来实现并发包很有吸引力，目前至少有两个这样的包正在认真开发 \[73, 31\]。

== 17.3　多处理器

#it[call-with-current-continuation]; 很好地解决了多#it[线程];的问题。若希望这些线程运行在多个#it[处理器];上，则还有一些工作要做 \[31\]。

我们先考虑处理器数量固定且全部专用于同一个并行程序的情况。需要管理的资源包括寄存器、栈、堆和输入输出等。

原则上，SML/NJ 不使用运行时栈，但 ML 函数可以调用使用栈的 C 函数。在我们的运行时系统中，执行 C 函数的线程绝不会被抢占（C 代码中没有“安全点”，见 16.6 节）。因此#it[每个处理器];有一段栈空间就足够了，无须为每个线程各备一个栈。

堆该如何处理？如果多个处理器同时在同一个堆上分配对象，就需要某种锁机制，以免它们把新记录写在同一个位置。但分配操作如此频繁，每次都加锁的代价难以承受。更好的办法是让每个处理器都在堆中自己专属的区域内分配。也就是说，分给每个处理器一大块连续的空闲空间，并保证任意两个处理器的分配区域不重叠。如果某个处理器分配得比其他处理器快，就会先用完自己的那块；这时再给它一块即可。等到空闲块全部用完，就必须启动垃圾回收。

同样，空间块只需#it[每个处理器];一块，无须#it[每个线程];一块。同一处理器上的不同线程不可能同时分配，它们既不能同时运行，也不会在一次分配操作的中途被抢占。

任何线程都可能执行会阻塞的输入或输出操作。这时处理器应当设法转去执行另一个就绪线程。最后，在实际的多计算机系统上，操作系统会在各个客户进程之间重新分配处理器，因而一个进程能使用的处理器数目未必固定。只要操作系统接口设计得当，这两个问题都能解决 \[3\]。

== 17.4　多处理器垃圾回收

需要垃圾回收时，自然想利用一下多个处理器。基本思路有两种：

1\. 让垃圾回收器在所有处理器上并行运行 \[44\]。

2\. 让垃圾回收器与部分正在分配对象的线程同时运行 \[36, 10\]。

这两种思路都已有相当充分的研究，也无疑都还有进一步的工作可做。我们倾向于后一种方案，理由如下：若垃圾回收的开销约为 5%，一个专门回收的处理器大约能跟上 20 个处理器的分配速度；而且只要增加系统内存，就可以按需要调整回收开销。当然，如果系统的处理器远多于 20 个，两种方式可能需要结合使用。
