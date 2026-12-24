#import "../common.typ": *

= 用信号处理器切换线程 <oleg-exceptions-threads>

#note[原文：#link("https://okmij.org/ftp/Scheme/exceptions-threads.txt")[Re: exception handling in scheme]，2000 年 2 月 26 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/OS-interf.html#signals-threads")[Signals and threads]（已收入本文集的《文件、目录、网络及其他 OS/POSIX 接口》）。]

David Rush 写道：

#quote(block: true)[这种做法（［信号到达时］调用一个 thunk）似乎很常见，但把当前 continuation 作为参数提供给信号处理器，好像更合理。那样我们就真的能直接用 Scheme 来写线程调度系统之类的东西了……]

看来，用 thunk 作信号处理器就够了。信号处理器正常返回时，被中断的计算恢复执行。因此，信号处理器可以利用它自己的 continuation 来切换线程。下面的清单 1 演示了这个想法。它使用非抢占式的“中断”，所以应当能在每个 Scheme 系统上运行。不过，如果你恰好有 Gambit-C 系统，就可以把清单 2 插入清单 1 中注明的地方。这样，用户定义的信号到达时，就会发生#emph[抢占式的]重新调度。可以执行 `kill -USR1 pid`，促使系统从一个线程切换到另一个线程。

清单 1：

```scheme
; 线程是带一个参数的过程（应当忽略该参数）

(define (make-thread pid)
  (define (fib n) (if (< n 2) 1 (+ (fib (- n 1)) (fib (- n 2)))))
  (lambda (dummy)
    (do () (#f)
      (display "Thread ") (display pid) (newline)
      (display "\tcomputed: ")
      (display (fib 27)) ; 作一些无用的计算
      (newline)
      (check-interrupt))))

        ; 检查有没有中断，有就处理
        ; 处理中断时，进入全局的 thunk user-interrupt
        ; 目前的实现总是会处理“中断”
(define (check-interrupt)
  (user-interrupt))

        ; jobqueue 是（或将是）由各线程的 continuation
        ; 组成的循环表。
        ; jobqueue 指向当前线程
(define jobqueue #f)

        ; 让给另一个线程。这实现了轮转调度
        ; 注意，jobqueue 是 _循环_ 表……
(define (yield)
  (display "\nrescheduling...\n")
  (call-with-current-continuation
   (lambda (k)
     (set-car! jobqueue k)
     (set! jobqueue (cdr jobqueue))
     ((car jobqueue) #f))))

(define user-interrupt yield)


; 如果使用 Gambit-C，就在这里插入清单 2

        ; 启动……
(set! jobqueue (list (make-thread 1) (make-thread 2)))
(set-cdr! (cdr jobqueue) jobqueue)
((car jobqueue) #f)     ; 运行第一个线程……
```

清单 2：

```scheme
; 以下代码为 Gambit 专用

(c-declare
"#include <signal.h>
typedef void (*SIGNAL_HANDLER)(int);
static void our_signal_handler(int x)
   {  ___raise_interrupt (___INTR_USER); }
")

(define intern-os-signal ; 信号编号……
  (c-lambda (unsigned-int) void "sigset(___arg1,our_signal_handler);"))


(set! check-interrupt (lambda () #f))  ; 在这里不需要了……
                       ; 因为现在使用抢占式中断……

(set! ##user-interrupt yield)
(intern-os-signal 16) ; 捕获 SIGUSR1

; Gambit 专用代码结束……
```

要编译它，先把插入了清单 2 的清单 1 保存为文件 `simple-multi-threading.scm`，然后执行：

```bash
gsc simple-multi-threading.scm
gcc simple-multi-threading.c simple-multi-threading_.c
        -o simple-multi-threading -lgambc -ldl -lm
./simple-multi-threading &
kill -USR1 pid # 促使重新调度……
```

注意，清单 2 中的 `sigset` 是 Solaris 专用的，在其他平台上可能要换成 `signal`。gcc 命令行上的选项 `-ldl` 也是 Solaris 专用的，在其他操作系统上可能要用 `-ldld`，或者什么都不用。
