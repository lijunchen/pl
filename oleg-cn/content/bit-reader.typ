#import "../common.typ": *

= 读取二进制数据：IEEE 浮点数与任意位数 <oleg-bit-reader>

#note[原文：#link("https://okmij.org/ftp/Scheme/bit-reader.txt")[\_wide-range\_ optimized bit reader and its performance] 与 #link("https://okmij.org/ftp/Scheme/reading-IEEE-floats.txt")[Reading IEEE binary floats in R5RS Scheme]，分别于 2000 年 10 月 22 日和 3 月 8 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/binary-io.html#bit-reader")[Reading variable number of bits from a sequential input stream]（已收入本文集的《二进制 I/O 及其应用》）。]

== 用 R5RS Scheme 读取 IEEE 二进制浮点数

Daniel Ortmann 写道：

#quote(block: true)[
读了#emph[许多]函数式编程的论文，又把能在 AIX 上编译的 Scheme 和 ML 大都装了一遍之后，我想写的第一个实用程序需要

- 从模拟器的图形输出文件中读几行文本；
- 读一些数，它们是 4 字节的 IEEE 单精度浮点数，或者 8 字节的双精度浮点数。

在 guile 和 scsh 中，全军覆没。就连在了不起的 O'Caml 中也全军覆没。:-(

看来唯一切实可行的办法，是把专门的 C 代码编译进语言实现中。
]

看来，有办法用 R5RS Scheme 读取 IEEE 二进制浮点数。唯一的假设是：`char->integer` 的参数是单个 8 位 ASCII 字符，它返回的整数与参数具有相同的位模式。许多 Scheme 都满足这个假设，包括 Gambit（顺便说一句，它支持 Unicode 和 UTF-8）。

清单 2 是 C 代码，它把一批有代表性的 IEEE 浮点数写入二进制文件。样例包括正负最小浮点数、正负最大浮点数和机器精度（epsilon）。注意，单是以可移植的格式写浮点数，就比看上去更有难度。清单 1 是 R5RS Scheme 代码，它从文件中读取二进制浮点数，再打印出来。代码不处理 +Inf、-Inf 和 NaN，不过要补上也很容易。

原来在 Scheme 中也能摆弄位：无非是算术而已……

C 代码在 SunSparc/Solaris 2.6 上用 gcc 2.95.2 编译；Scheme 代码由同一平台上的 Gambit-C 3.0 和 i686（Pentium III）上的 Bigloo 2.4b 解释执行。请注意，要在 Bigloo 下运行这份代码（其他一些 Scheme 系统或许也是如此），必须把 `(expt 2 full-exp)` 改成 `(expt 2.0 full-exp)`，下面的源代码中已经注明。

关于二进制解析、位流，以及从文件中读取（变化很大的）可变位数，见下一节。

清单 1：

```scheme
; 从文件中读取一组 IEEE 754 浮点数。
; 这些数以大端格式写成。
; IEEE 754 的参考资料，可见
; http://www.cs.auckland.ac.nz/~jham1/07.211/floats.html

(define (read-byte port)
  (let ((c (read-char port)))
    (and (not (eof-object? c)) (char->integer c))))

(define (combine . bytes)
  (let loop ((bytes bytes) (accum 0))
    (if (null? bytes) accum
        (loop (cdr bytes)
              (+ (* 256 accum) (car bytes))))))

(define (read-float port)
  (let* ((b1 (read-byte port))
         (b2 (read-byte port))
         (b3 (read-byte port))
         (b4 (read-byte port)))
    (and b1 b2 b3 b4
         (let* ((sign-neg
                (and (> b1 127) (begin (set! b1 (- b1 128)) #t)))
                (full-exp (+ (* 2 b1)
                             (if (> b2 127)
                                 (begin (set! b2 (- b2 128)) 1) 0)))
                (num
                 (if (= 255 full-exp)
                     #f         ; 不处理 NaN、+Inf 和 -Inf
                     ; 对于 Bigloo，把 (expt 2 full-exp)
                     ; 改成 (expt 2.0 full-exp)
                     (* (expt 2 full-exp)
                        (combine
                         (if (zero? full-exp) b2 (+ b2 128))
                         b3 b4)
                        (if (zero? full-exp) 1.401298464324817e-45
                            7.006492321624085e-46)))))
           (if sign-neg (and num (- num)) num)))))

; 主循环
(call-with-input-file "/tmp/a"
  (lambda (port)
    (let loop ((num (read-float port)))
      (cond
       ((not num) (display "Done\n"))
       (else
        (display num) (newline)
        (loop (read-float port)))))))

; 解读主循环的输出时，请记住，
; 单精度浮点数只精确到 7 位十进制数字。
```

清单 2：

```c
/* 把一组样例浮点数以大端格式转储到文件中 */

#include <stdio.h>
#define OUT_FNAME "/tmp/a"

/* 把 datum 以 _大_ 端格式转储到 FILE 中 */
/* 注意！如果你以为可以写
        fwrite(&datum,sizeof(datum),1,fp);
   那么你大概没有考虑字节序以及其他
   因平台而异的数据布局和表示问题。
   下面我们假定浮点数的字节序
   与整数的字节序相同。一般来说，
   并不是所有的平台都如此。
*/
static void write_long(const unsigned int datum, FILE * fp)
{
  const unsigned char b4 = datum;
  unsigned int accum = datum >> 8;
  const unsigned char b3 = accum;
  const unsigned char b2 = (accum >>= 8);
  const unsigned char b1 = (accum >>= 8);
  putc(b1,fp); putc(b2,fp); putc(b3,fp); putc(b4,fp);
}

static const float patterns [] = {
  0.0, -1.0, 1.0/3.0, (float)1.192092896E-07, 1+1.192092896E-07F,
  1e-23, -1e-23,
  (float)3.40282346638528860e+38, (float)-3.40282346638528860e+38,
  (float)1.40129846432481707e-45, (float)-1.40129846432481707e-45,
  (float)3.14159265358979323846};

int main(void)
{
  FILE * fp = fopen(OUT_FNAME,"wb");
  const float * pp;
  if( fp == (FILE*)0 )
    perror("Couldn't open " OUT_FNAME), exit(4);

  for(pp=patterns; pp<patterns+sizeof(patterns)/sizeof(patterns[0]); pp++
)
    write_long(*((int *)pp),fp);
  fclose(fp);
  printf("\nCreated sample file '%s'\n", OUT_FNAME);
  return 0;
}
```

== 适用范围很宽的优化的位读取器

现在宣布一个更好的，也就是更通用、更可移植的位读取器。它是二进制解析框架的第一部分。编写位读取器的代码时，力求尽可能通用、尽可能优化。文末的计时研究说明，这#emph[两个]目标各达到了什么程度。这些计时还能让人了解 Scheme 系统的性能。

位读取器让你从任意的（可能是叠加而成的）流中读取一位。接着可以再读一位，或者两位，或者 3、7、8、23、30、32 位，然后是 33 位、65535 位、81920 位……说的都是位。遵循 Scheme 的传统，位读取器对一次可以试图从流中读取的位数不设任何人为的上限；能限制你的，自然只有流的大小和系统虚拟空间的大小。源代码附带的验证测试真的把一个文件的所有位一口气读出来，也有每次读一位的，还有介于两者之间的许多情形。

位数可变的输入输出，在数据压缩中很常见，也很必要。现在我们可以轻松地实现哈夫曼压缩和其他压缩方案。一次能读取 8 位以上，有时很方便。例如，存储天气模型运行结果的 GRIB 文件，常常用 11 位或 13 位来编码温度、气压等量。有了位数很宽的位读取器，就真的能实现 Langdon 最初的算术压缩思想（只要 IBM 的专利已经过期）。还可以用一次二进制读操作载入私钥，再用 Scheme 的任意精度算术来执行密码学运算。

位读取器有意不预读：不到真正需要某个字节的位（或其中一部分位）的那一刻，就不读那个字节。因此，读取器可以用来#emph[严格]按顺序处理由不同的位流和字节流拼接而成的流，而#emph[不必]使用“退回一个字符”（unread-char）之类的花招。例如，`make-bit-reader` 已用来读取气象数据的 GRIB 文件，这种文件由带有头部和标签的若干位流组成。所以，细心处理字节的缓冲与优化，正是这个位读取器的特色。

位读取器虽然如此通用，却为常见的用途作了优化。在下面讨论的计时基准中，优化过的情形一望便知。

源代码见 #link("https://okmij.org/ftp/Scheme/binary-parse.scm")。

文件开头的注释勾画了整个二进制解析项目。目前，该项目实现了可变位数的读取。代码包括验证测试和计时基准。我在 Gambit-C 3.0 和 MIT Scheme 5d2 下测试过。代码为所需的位逻辑原语准备了 R5RS 版本，因此应当能在任何 R5RS Scheme 系统上工作。

使用示例：

```scheme
(define bit-reader (make-bit-reader (lambda () #b11000101)))
        (bit-reader 3) ==> 6
        (bit-reader 4) ==> 2
```

源代码中的测试驱动程序给出了其他例子。

源代码包括计时基准。下面是在 FreeBSD 4.0 机器（Pentium III/Pentium III Xeon，500 MHz，128 MB 内存）上，用 Gambit-C 3.0 分别以编译和解释方式运行基准的结果。

```
           以不同的位数为块读取一个 10240 字节的文件
      计时（总时间以毫秒计，每次操作的时间以微秒计）

          解释执行                  编译执行
      总计(ms)     每次(us)     || 总计(ms)    每次(us)
char     |   31 |       3.0     ||   11 |       1.07
byte     |   73 |       7.1     ||   15 |       1.46
1 bit    | 1383 |      16.9     ||  471 |       5.75
2        |  896 |      21.9     ||  282 |       6.88
3        |  796 |      29.2     ||  254 |       9.30
4        |  527 |      25.7     ||  149 |       7.28
5        |  631 |      38.5     ||  194 |      11.8
6        |  560 |      41.0     ||  165 |      12.1
7        |  564 |      48.2     ||  165 |      14.1
8        |  153 |      14.9     ||   33 |       3.22
9        |  478 |      52.5     ||  144 |      15.8
10       |  411 |      50.2     ||  124 |      15.1
11       |  414 |      55.6     ||  128 |      17.2
15       |  346 |      63.4     ||  106 |      19.4
16       |  147 |      28.7     ||   31 |       6.05
17       |  337 |      69.9     ||  103 |      21.4
23       |  354 |      99.4     ||  119 |      33.4
24       |  140 |      41.0     ||   32 |       9.38
25       |  352 |     107       ||  121 |      36.9
30       |  320 |     117       ||  115 |      42.1
32       |  246 |      96.1     ||   83 |      32.4
65535    | 3110 | 3110000       || 2601 | 2601000
81920    | 4395 | 4395000       || 3745 | 3745000
```

第一行是基线：用 `read-char` 函数每次一个字符地读取 10240 字节的文件所需的时间。第二行按字节读取文件，也是基线，它显示了 `char->integer` 和简单的条件判断所增加的开销。其余各行给出每次 n 位地读取文件的计时结果，n 从 1 到 81920。第一列是读取整个文件的 CPU 时间（用户态加系统态），单位为毫秒。第二列是位读取器每次应用的 CPU 时间。例如，每次一位地读取文件，要调用位读取器 81920 次；反过来，只调用一次就能取得文件的全部 81920 位。

对于解释执行的代码，系统态 CPU 总时间在所有情形下都不到 8 毫秒，只有按 65535 位（23 毫秒）和 81920 位（16 毫秒）读取时例外。对于编译执行的代码，在所有测试中，读取整个文件的表达式的系统态 CPU 时间从未超过 2 毫秒。

按 1、8、16 或 24 位读取文件的情形，在表中格外突出：它们是优化过的情形。我们还注意到，每次读 2\*n 位一般比每次读 2\*n-1 位或 2\*n+1 位快（n>1）。编译执行的代码读一位只需 5 微秒，大约是读一个字符的 5 倍，只是读一个字节的 4 倍。使用 Gambit 的优化原语 `##fixnum.zero?`、`##fixnum.-` 等，还能进一步减少开销。

```
                垃圾回收次数：解释执行与编译执行
          解释执行         编译执行
char      |   0         |   0
byte      |   2         |   0
1 bit     |  17         |   0
2         |  12         |   0
3         |  10         |   0
4         |   7         |   0
5         |   8         |   0
6         |   7         |   0
7         |   7         |   0
8         |   3         |   0
9         |   6         |   0
10        |   6         |   0
11        |   5         |   0
15        |   5         |   0
16        |   3         |   0
17        |   5         |   0
23        |   5         |   0
24        |   3         |   0
25        |   5         |   0
30        |   5         |   0
32        |   5         |   1
65535     | 136         | 119
81920     | 196         | 174
```

对于编译执行的代码，按字符、按字节，以及每次至多 17 位地读取，都完全没有分配内存。按更多的位数读取（24 位除外）则需要分配内存，大概是为了大整数（BIGNUM）。
