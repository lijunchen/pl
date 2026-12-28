// 《The Garbage Collection Handbook》参考文献（共 600 条），按原书顺序排列，条目保留原文。
#import "../common.typ": *

= 参考文献 <gc-references>

条目保留原文，按原书顺序排列，只改正了少数能够查实的错误。#footnote[译者依据 Crossref 等的登记信息改正了以下条目（以第一作者和发表年份表示）。页码：Blackburn 和 McKinley 2003、Celis 1985、Printezis 2002、Robson 1974、Rodrigues 1998、Sleator 1985；卷期：Kalibera 2011、Stamos 1984、Vuillemin 1980；会议与年份：Palacz 2002（原书作 1994）；人名或题名：Blackburn 2006b、Gidenstam 2009、Gidra 2015、McGachey 2008、Pizlo 2007、Robertz 2003、White 1990、Wilhelm 2008；DOI 或链接：Bacon 2005、Boehm 2004、Chase 1987、Onozawa 2021、Park 1988、Reinking 2021、ISMM 2002，以及五处误作 DOI 的 Handle 编号。——译者注]条目末尾括号中是正文引用该文献之处的原书页码，可点击跳转；会议论文集条目以缩写列目（如 ISMM 2002），其他条目以“In ISMM 2002”的形式引用。

#set par(first-line-indent: 0pt, hanging-indent: 1.6em, spacing: 0.62em, justify: false)
#set text(size: 0.9em)
#show "–": set text(font: "New Computer Modern")

// 引用该文献的原书页码，由原书 PDF 提取。"285@284" 表示第 285 页没有页标（整页为图或算法），跳到第 284 页。
#let cited(..ns) = [（原书第 #ns.pos().map(n => {
  if type(n) == str and n.contains("@") { let (p, a) = n.split("@"); pg(p, at: a) } else { pg(n) }
}).join("、") 页）]

#par[Abhinav and Rupesh Nasre. FastCollect: Offloading generational garbage collection to integrated GPUs. In #emph[Proceedings of the International Conference on Compilers, Architectures and Synthesis for Embedded Systems (CASES’16)], Pittsburgh, PA, 2016. ACM Press. doi: #link("https://doi.org/10.1145/2968455.2968520")[10.1145/2968455.2968520];.#cited(322, 323, 324)] <gc-ref-abhinav-nasre-2016>

#par[Santosh G. Abraham and Janak H. Patel. Parallel garbage collection on a virtual memory system. In #emph[International Conference on Parallel Processing (ICPP’87)], University Park, Pennsylvania, August 1987, pages 243–246. Pennsylvania State University Press. Also technical report CSRD 620, University of Illinois at Urbana-Champaign, Center for Supercomputing Research and Development.#cited("338@337", 340, 341, 352)] <gc-ref-abraham-patel-1987>

#par[Diab Abuaiadh, Yoav Ossia, Erez Petrank and Uri Silbershtein. An efficient parallel heap compaction algorithm. In #link(<gc-ref-proc-oopsla-2004>)[OOPSLA 2004], pages 224–236. doi: #link("https://doi.org/10.1145/1028976.1028995")[10.1145/1028976.1028995];.#cited(36, 42, 50, 318, 319, 342)] <gc-ref-abuaiadh-etal-2004>

#par[Sarita V. Adve and Kourosh Gharachorloo. Shared memory consistency models: A tutorial. WRL Research Report 95/7, Digital Western Research Laboratory, September 1995. #link("https://www.hpl.hp.com/techreports/Compaq-DEC/WRL-95-7.pdf");.#cited(253,)] <gc-ref-adve-gharachorloo-1995>

#par[Sarita V. Adve and Kourosh Gharachorloo. Shared memory consistency models: A tutorial. #emph[IEEE Computer], 29(12):66–76, December 1996. doi: #link("https://doi.org/10.1109/2.546611")[10.1109/2.546611];.#cited(253,)] <gc-ref-adve-gharachorloo-1996>

#par[Ole Agesen. GC points in a threaded environment. Technical Report SMLI TR-98-70, Sun Microsystems Laboratories, Palo Alto, CA, 1998. #link("http://dl.acm.org/citation.cfm?id=974974");.#cited(199, 200)] <gc-ref-agesen-1998>

#par[Shoaib Akram, Jennifer B. Sartor, Kenzo Van Craeynest, Wim Heirman and Lieven Eeckhout. Boosting the priority of garbage: Scheduling collection on heterogeneous multicore processors. #emph[ACM Transactions on Architecture and Code Optimization], 13(1): 4:1–4:25, March 2016. doi: #link("https://doi.org/10.1145/2875424")[10.1145/2875424];.#cited(468,)] <gc-ref-akram-etal-2016>

#par[Rafael Alonso and Andrew W. Appel. An advisor for flexible working sets. In #emph[ACM SIGMETRICS International Conference on Measurement and Modeling of Computer Systems], Boulder, CO, May 1990, pages 153–162. ACM Press. doi: #link("https://doi.org/10.1145/98457.98753")[10.1145/98457.98753];.#cited(220, 221)] <gc-ref-alonso-appel-1990>

#par[Laurent Amsaleg, Michael Franklin and Olivier Gruber. Efficient incremental garbage collection for workstation/server database systems. Technical report, Inria Paris-Rocquencourt, November 1994. #link("https://hal.inria.fr/inria-00074266");. Also University of Maryland Institute for Advanced Computer Studies report UMIACS-TR-94-121.#cited(477,)] <gc-ref-amsaleg-etal-1994>

#par[Laurent Amsaleg, Michael Franklin and Olivier Gruber. Efficient incremental garbage collection for client-server object database systems. In #emph[Twenty-first International Conference on Very Large Databases (VLDB95)], Zurich, Switzerland, September 1995. #link("http://www.vldb.org/conf/1995/P042.PDF");.#cited(477,)] <gc-ref-amsaleg-etal-1995>

#par[Daniel Anderson, Guy E. Blelloch and Yuanhao Wei. Concurrent deferred reference counting with constant-time overhead. In #link(<gc-ref-proc-pldi-2021>)[PLDI 2021];. doi: #link("https://doi.org/10.1145/3453483.3454060")[10.1145/3453483.3454060];.#cited(422,)] <gc-ref-anderson-etal-2021>

#par[Todd A. Anderson. Optimizations in a private nursery-based garbage collector. In #link(<gc-ref-proc-ismm-2010>)[ISMM 2010], pages 21–30. doi: #link("https://doi.org/10.1145/1806651.1806655")[10.1145/1806651.1806655];.#cited(153,)] <gc-ref-anderson-2010>

#par[Todd A. Anderson, Melissa O’Neill and John Sarracino. Chihuahua: A concurrent, moving, garbage collector using transactional memory. In #emph[10th ACM SIGPLAN Workshop on Transactional Computing], Portland, OR, June 2015.#cited(382,)] <gc-ref-anderson-etal-2015>

#par[Andrew W. Appel. Garbage collection can be faster than stack allocation. #emph[Information Processing Letters], 25(4):275–279, 1987. doi: #link("https://doi.org/10.1016/0020-0190(87)90175-X")[10.1016/0020-0190(87)90175-X];.#cited(131, 182)] <gc-ref-appel-1987>

#par[Andrew W. Appel. Simple generational garbage collection and fast allocation. #emph[Software: Practice and Experience], 19(2):171–183, 1989a. doi: #link("https://doi.org/10.1002/spe.4380190206")[10.1002/spe.4380190206];.#cited(127, 128, 129, 131, 132, 136, 137, 150, 207, 208, 220, 221)] <gc-ref-appel-1989a>

#par[Andrew W. Appel. Runtime tags aren’t necessary. #emph[Lisp and Symbolic Computation], 2: 153–162, 1989b. doi: #link("https://doi.org/10.1007/BF01811537")[10.1007/BF01811537];.#cited(181, 183)] <gc-ref-appel-1989b>

#par[Andrew W. Appel. Tutorial: Compilers and runtime systems for languages with garbage collection. In #link(<gc-ref-proc-pldi-1992>)[PLDI 1992];. doi: #link("https://doi.org/10.1145/143095")[10.1145/143095];.#cited(119,)] <gc-ref-appel-1992>

#par[Andrew W. Appel. Emulating write-allocate on a no-write-allocate cache. Technical Report TR-459-94, Department of Computer Science, Princeton University, June 1994. #link("http://www.cs.princeton.edu/research/techreps/TR-459-94");.#cited(105, 175, 176)] <gc-ref-appel-1994>

#par[Andrew W. Appel and Zhong Shao. An empirical and analytic study of stack vs. heap cost for languages with closures. Technical Report CS–TR–450–94, Department of Computer Science, Princeton University, March 1994. #link("http://www.cs.princeton.edu/research/techreps/TR-450-94");.#cited(182,)] <gc-ref-appel-shao-1994>

#par[Andrew W. Appel and Zhong Shao. Empirical and analytic study of stack versus heap cost for languages with closures. #emph[Journal of Functional Programming], 6(1):47–74, January 1996. doi: #link("https://doi.org/10.1017/S095679680000157X")[10.1017/S095679680000157X];.#cited(182,)] <gc-ref-appel-shao-1996>

#par[Andrew W. Appel, John R. Ellis and Kai Li. Real-time concurrent collection on stock multiprocessors. In #link(<gc-ref-proc-pldi-1988>)[PLDI 1988], pages 11–20. doi: #link("https://doi.org/10.1145/53990.53992")[10.1145/53990.53992];.#cited("338@337", 339, 340, 370, 385)] <gc-ref-appel-etal-1988>

#par[Apple. #emph[The Swift Programming Language (Swift 5.5)];. Swift Programming Series. Apple Inc, September 2021.#cited(241,)] <gc-ref-apple-2021>

#par[J. Armstrong, R. Virding, C. Wikström and M. Williams. #emph[Concurrent Programming in Erlang];. Prentice-Hall, second edition, 1996.#cited(152,)] <gc-ref-armstrong-etal-1996>

#par[Matthew Arnold and Barbara G. Ryder. A framework for reducing the cost of instrumented code. In #link(<gc-ref-proc-pldi-2001>)[PLDI 2001], pages 168–179. doi: #link("https://doi.org/10.1145/378795.378832")[10.1145/378795.378832];.#cited(460,)] <gc-ref-arnold-ryder-2001>

#par[Jatin Arora, Sam Westrick and Umut A. Acar. Provably space-efficient parallel functional programming. In #emph[48th Annual ACM SIGPLAN Symposium on Principles of Programming Languages], January 2021. ACM Press. doi: #link("https://doi.org/10.1145/3434299")[10.1145/3434299];.#cited(113, 155)] <gc-ref-arora-etal-2021>

#par[Nimar S. Arora, Robert D. Blumofe and C. Greg Plaxton. Thread scheduling for multiprogrammed multiprocessors. In #emph[10th ACM Symposium on Parallel Algorithms and Architectures], Puerto Vallarta, Mexico, June 1998, pages 119–129. ACM Press. doi: #link("https://doi.org/10.1145/277651.277678")[10.1145/277651.277678];.#cited(281, "285@284", 298)] <gc-ref-arora-etal-1998>

#par[Joshua Auerbach, David F. Bacon, Perry Cheng, David Grove, Ben Biron, Charlie Gracie, Bill McCloskey, Aleksandar Micic and Ryan Sciampacone. Tax-and-spend: Democratic scheduling for real-time garbage collection. In #emph[8th ACM International Conference on Embedded Software], Atlanta, GA, 2008, pages 245–254. ACM Press. doi: #link("https://doi.org/10.1145/1450058.1450092")[10.1145/1450058.1450092];.#cited(448, 464)] <gc-ref-auerbach-etal-2008>

#par[Todd M. Austin, Eric Larson and Dan Ernst. SimpleScalar: An infrastructure for computer system modeling. #emph[Computer], 35(2):59–67, 2002. doi: #link("https://doi.org/10.1109/2.982917")[10.1109/2.982917];.#cited(466,)] <gc-ref-austin-etal-2002>

#par[Thomas H. Axford. Reference counting of cyclic graphs for functional programs. #emph[Computer Journal], 33(5):466–470, 1990. doi: #link("https://doi.org/10.1093/comjnl/33.5.466")[10.1093/comjnl/33.5.466];.#cited(71,)] <gc-ref-axford-1990>

#par[Alain Azagury, Elliot K. Kolodner and Erez Petrank. A note on the implementation of replication-based garbage collection for multithreaded applications and multiprocessor environments. #emph[Parallel Processing Letters], 9(3):391–399, 1999. doi: #link("https://doi.org/10.1142/S0129626499000360")[10.1142/S0129626499000360];.#cited(372,)] <gc-ref-azagury-etal-1999>

#par[Hezi Azatchi and Erez Petrank. Integrating generations with advanced reference counting garbage collectors. In #emph[12th International Conference on Compiler Construction], Warsaw, Poland, May 2003, pages 185–199. Volume 2622 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-36579-6_14")[10.1007/3-540-36579-6\_14];.#cited(416,)] <gc-ref-azatchi-petrank-2003>

#par[Hezi Azatchi, Yossi Levanoni, Harel Paz and Erez Petrank. An on-the-fly mark and sweep garbage collector based on sliding views. In #link(<gc-ref-proc-oopsla-2003>)[OOPSLA 2003], pages 269–281. doi: #link("https://doi.org/10.1145/949305.949329")[10.1145/949305.949329];.#cited(360,)] <gc-ref-azatchi-etal-2003>

#par[Azul. Pauseless garbage collection. White paper AWP–005–020, Azul Systems Inc., July 2008.#cited(386, 404)] <gc-ref-azul-2008>

#par[Azul. Comparison of virtual memory manipulation metrics. White paper, Azul Systems Inc., 2010.#cited(394,)] <gc-ref-azul-2010>

#par[David F. Bacon and V.T. Rajan. Concurrent cycle collection in reference counted systems. In Jørgen Lindskov Knudsen, editor,#emph[ 15th European Conference on Object-Oriented Programming], Budapest, Hungary, June 2001, pages 207–235. Volume 2072 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-45337-7_12")[10.1007/3-540-45337-7\_12];.#cited(64, 72, 76, 77, 79, 114, 167, 413, 420)] <gc-ref-bacon-rajan-2001>

#par[David F. Bacon, Clement R. Attanasio, Han Bok Lee, V.T. Rajan and Stephen E. Smith. Java without the coffee breaks: A nonintrusive multiprocessor garbage collector. In #link(<gc-ref-proc-pldi-2001>)[PLDI 2001], pages 92–103. doi: #link("https://doi.org/10.1145/378795.378819")[10.1145/378795.378819];.#cited(72, 413)] <gc-ref-bacon-etal-2001>

#par[David F. Bacon, Perry Cheng and V.T. Rajan. A real-time garbage collector with low overhead and consistent utilization. In #link(<gc-ref-proc-popl-2003>)[POPL 2003], pages 285–298. doi: #link("https://doi.org/10.1145/604131.604155")[10.1145/604131.604155];. （正文引作 2003a）#cited(349, 439, 442, 443)] <gc-ref-bacon-etal-2003a>

#par[David F. Bacon, Perry Cheng and V.T. Rajan. Controlling fragmentation and space consumption in the Metronome, a real-time garbage collector for Java. In #link(<gc-ref-proc-lctes-2003>)[LCTES 2003], pages 81–92. doi: #link("https://doi.org/10.1145/780732.780744")[10.1145/780732.780744];. （正文引作 2003b）#cited(452, 453)] <gc-ref-bacon-etal-2003b>

#par[David F. Bacon, Perry Cheng and V.T. Rajan. A unified theory of garbage collection. In #link(<gc-ref-proc-oopsla-2004>)[OOPSLA 2004], pages 50–68. doi: #link("https://doi.org/10.1145/1035292.1028982")[10.1145/1035292.1028982];.#cited(81, 85, 141)] <gc-ref-bacon-etal-2004>

#par[David F. Bacon, Perry Cheng, David Grove and Martin T. Vechev. Syncopation: Generational real-time garbage collection in the Metronome. In #link(<gc-ref-proc-lctes-2005>)[LCTES 2005], pages 183–192. doi: #link("https://doi.org/10.1145/1065910.1065937")[10.1145/1065910.1065937];.#cited(447,)] <gc-ref-bacon-etal-2005>

#par[Scott B. Baden. Low-overhead storage reclamation in the Smalltalk-80 virtual machine. In Krasner \[1983\], pages 331–342.#cited(67, 68)] <gc-ref-baden-1983>

#par[Brenda Baker, E.G. Coffman and D.E. Willard. Algorithms for resolving conflicts in dynamic storage allocation. #emph[Journal of the ACM], 32(2):327–343, April 1985. doi: #link("https://doi.org/10.1145/3149.335126")[10.1145/3149.335126];.#cited(145,)] <gc-ref-baker-etal-1985>

#par[Henry G. Baker. List processing in real-time on a serial computer. #emph[Communications of the ACM], 21(4):280–294, 1978. doi: #link("https://doi.org/10.1145/359460.359470")[10.1145/359460.359470];. Also AI Laboratory Working Paper 139, 1977.#cited(144, 293, "338@337", 339, 340, 341, 368, 370, 371, 372, 373, 377, 404, 425, 432, 433)] <gc-ref-baker-1978>

#par[Henry G. Baker. The Treadmill, real-time garbage collection without motion sickness. #emph[ACM SIGPLAN Notices], 27(3):66–70, March 1992a. doi: #link("https://doi.org/10.1145/130854.130862")[10.1145/130854.130862];.#cited(110, 145, 404)] <gc-ref-baker-1992a>

#par[Henry G. Baker. CONS should not CONS its arguments, or a lazy alloc is a smart alloc. #emph[ACM SIGPLAN Notices], 27(3), March 1992b. doi: #link("https://doi.org/10.1145/130854.130858")[10.1145/130854.130858];.#cited(155,)] <gc-ref-baker-1992b>

#par[Henry G. Baker. ‘Infant mortality’ and generational garbage collection. #emph[ACM SIGPLAN Notices], 28(4):55–57, April 1993. doi: #link("https://doi.org/10.1145/152739.152747")[10.1145/152739.152747];.#cited(112,)] <gc-ref-baker-1993>

#par[Jason Baker, Antonio Cunei, Filip Pizlo and Jan Vitek. Accurate garbage collection in uncooperative environments with lazy pointer stacks. In #emph[International Conference on Compiler Construction], Braga, Portugal, March 2007. Volume 4420 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/978-3-540-71229-9_5")[10.1007/978-3-540-71229-9\_5];.] <gc-ref-baker-etal-2007>

#par[Jason Baker, Antonio Cunei, Tomas Kalibera, Filip Pizlo and Jan Vitek. Accurate garbage collection in uncooperative environments revisited. #emph[Concurrency and Computation: Practice and Experience], 21(12):1572–1606, 2009. doi: #link("https://doi.org/10.1002/cpe.1391")[10.1002/cpe.1391];. Supersedes Baker #emph[et al.] \[2007\].#cited(182,)] <gc-ref-baker-etal-2009>

#par[Alexandro Baldassin, João Barreto, Daniel Castro and Paolo Romano. Persistent memory: A survey of programming support and implementations. #emph[ACM Computing Surveys], 54 (7), 2021. doi: #link("https://doi.org/10.1145/3465402")[10.1145/3465402];.#cited(471, 478)] <gc-ref-baldassin-etal-2021>

#par[Subarno Banerjee, David Devecsery, Peter M. Chen and Satish Narayanasamy. Sound garbage collection for C using pointer provenance. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], November 2020. ACM Press.#cited(178,)] <gc-ref-banerjee-etal-2020>

#par[Katherine Barabash and Erez Petrank. Tracing garbage collection on highly parallel platforms. In #link(<gc-ref-proc-ismm-2010>)[ISMM 2010], pages 1–10. doi: #link("https://doi.org/10.1145/1806651.1806653")[10.1145/1806651.1806653];.#cited(321,)] <gc-ref-barabash-petrank-2010>

#par[Katherine Barabash, Yoav Ossia and Erez Petrank. Mostly concurrent garbage collection revisited. In #link(<gc-ref-proc-oopsla-2003>)[OOPSLA 2003], pages 255–268. doi: #link("https://doi.org/10.1145/949305.949328")[10.1145/949305.949328];.#cited(342, 343)] <gc-ref-barabash-etal-2003>

#par[Katherine Barabash, Ori Ben-Yitzhak, Irit Goft, Elliot K. Kolodner, Victor Leikehman, Yoav Ossia, Avi Owshanko and Erez Petrank. A parallel, incremental, mostly concurrent garbage collector for servers. #emph[ACM Transactions on Programming Languages and Systems], 27(6):1097–1146, November 2005. doi: #link("https://doi.org/10.1145/1108970.1108972")[10.1145/1108970.1108972];.#cited(301, 342, 343, 344)] <gc-ref-barabash-etal-2005>

#par[David A. Barrett and Benjamin Zorn. Garbage collection using a dynamic threatening boundary. In #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], La Jolla, CA, June 1995, pages 301–314. ACM SIGPLAN Notices 30(6), ACM Press. doi: #link("https://doi.org/10.1145/207110.207164")[10.1145/207110.207164];.#cited(129,)] <gc-ref-barrett-zorn-1995>

#par[David A. Barrett and Benjamin G. Zorn. Using lifetime predictors to improve memory allocation performance. In #link(<gc-ref-proc-pldi-1993>)[PLDI 1993], pages 187–196. doi: #link("https://doi.org/10.1145/155090.155108")[10.1145/155090.155108];.#cited(120,)] <gc-ref-barrett-zorn-1993>

#par[Joel F. Bartlett. Compacting garbage collection with ambiguous roots. WRL Research Report 88/2, DEC Western Research Laboratory, Palo Alto, CA, February 1988a. #link("https://www.hpl.hp.com/techreports/Compaq-DEC/WRL-88-2.pdf");. Also appears as Bartlett \[1988b\].#cited(32, 110)] <gc-ref-bartlett-1988a>

#par[Joel F. Bartlett. Compacting garbage collection with ambiguous roots. #emph[Lisp Pointers], 1(6): 3–12, April 1988b. doi: #link("https://doi.org/10.1145/1317224.1317225")[10.1145/1317224.1317225];.] <gc-ref-bartlett-1988b>

#par[Joel F. Bartlett. Mostly-Copying garbage collection picks up generations and C++. Technical Note TN–12, DEC Western Research Laboratory, Palo Alto, CA, October 1989a. #link("https://www.hpl.hp.com/techreports/Compaq-DEC/WRL-TN-12.pdf");.#cited(181, 203)] <gc-ref-bartlett-1989a>

#par[Joel F. Bartlett. SCHEME-\>C: a portable Scheme-to-C compiler. WRL Research Report 89/1, DEC Western Research Laboratory, Palo Alto, CA, January 1989b. #link("https://www.hpl.hp.com/techreports/Compaq-DEC/WRL-89-1.pdf");.#cited(180,)] <gc-ref-bartlett-1989b>

#par[George Belotsky. C++ memory management: From fear to triumph. O’Reilly linuxdevcenter.com, July 2003. #link("http://www.linuxdevcenter.com/pub/a/linux/2003/08/07/cpp_mm-3.html");.#cited(3,)] <gc-ref-belotsky-2003>

#par[Mordechai Ben-Ari. Algorithms for on-the-fly garbage collection. #emph[ACM Transactions on Programming Languages and Systems], 6(3):333–344, July 1984. doi: #link("https://doi.org/10.1145/579.587")[10.1145/579.587];.#cited(331,)] <gc-ref-benari-1984>

#par[Emery Berger, Kathryn McKinley, Robert Blumofe and Paul Wilson. Hoard: A scalable memory allocator for multithreaded applications. In #emph[9th International Conference on Architectural Support for Programming Languages and Operating Systems], Cambridge, MA, November 2000, pages 117–128. ACM SIGPLAN Notices 35(11), ACM Press. doi: #link("https://doi.org/10.1145/356989.357000")[10.1145/356989.357000];.#cited(106,)] <gc-ref-berger-etal-2000>

#par[Peter B. Bishop. #emph[Computer Systems with a Very Large Address Space and Garbage Collection];. PhD thesis, MIT Laboratory for Computer Science, May 1977. doi: #link("https://hdl.handle.net/1721.1/16428")[1721.1/16428];. Technical report MIT/LCS/TR–178.#cited(109, 146)] <gc-ref-bishop-1977>

#par[Stephen Blackburn and Kathryn S. McKinley. Immix: a mark-region garbage collector with space efficiency, fast collection, and mutator performance. In #link(<gc-ref-proc-pldi-2008>)[PLDI 2008], pages 22–32. doi: #link("https://doi.org/10.1145/1375581.1375586")[10.1145/1375581.1375586];.#cited(33, 92, 105, 162, 163, 169, 197, 405)] <gc-ref-blackburn-mckinley-2008>

#par[Stephen M. Blackburn. Design and analysis of field-logging write barriers. In #link(<gc-ref-proc-ismm-2019>)[ISMM 2019], pages 103–114. doi: #link("https://doi.org/10.1145/3315573.3329981")[10.1145/3315573.3329981];.#cited(204,)] <gc-ref-blackburn-2019>

#par[Stephen M. Blackburn. We live in interesting times. Keynote talk, June 2022.#cited("xxvii", "xxviii")] <gc-ref-blackburn-2022>

#par[Stephen M. Blackburn and Antony L. Hosking. Barriers: Friend or foe? In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 143–151. doi: #link("https://doi.org/10.1145/1029873.1029891")[10.1145/1029873.1029891];.#cited(214,)] <gc-ref-blackburn-hosking-2004>

#par[Stephen M. Blackburn and Kathryn S. McKinley. In or out? putting write barriers in their place. In #link(<gc-ref-proc-ismm-2002>)[ISMM 2002], pages 175–184. doi: #link("https://doi.org/10.1145/512429.512452")[10.1145/512429.512452];.#cited(84,)] <gc-ref-blackburn-mckinley-2002>

#par[Stephen M. Blackburn and Kathryn S. McKinley. Ulterior reference counting: Fast garbage collection without a long wait. In #link(<gc-ref-proc-oopsla-2003>)[OOPSLA 2003], pages 344–358. doi: #link("https://doi.org/10.1145/949305.949336")[10.1145/949305.949336];.#cited(53, 59, 65, 67, 79, 114, 167, 168, 169, 347)] <gc-ref-blackburn-mckinley-2003>

#par[Stephen M. Blackburn, Sharad Singhai, Matthew Hertz, Kathryn S. McKinley and J. Eliot B. Moss. Pretenuring for Java. In #link(<gc-ref-proc-oopsla-2001>)[OOPSLA 2001], pages 342–352. doi: #link("https://doi.org/10.1145/504282.504307")[10.1145/504282.504307];.#cited(116, 138)] <gc-ref-blackburn-etal-2001>

#par[Stephen M. Blackburn, Richard E. Jones, Kathryn S. McKinley and J. Eliot B. Moss. Beltway: Getting around garbage collection gridlock. In #link(<gc-ref-proc-pldi-2002>)[PLDI 2002], pages 153–164. doi: #link("https://doi.org/10.1145/512529.512548")[10.1145/512529.512548];.#cited(136, 137, 146, 214)] <gc-ref-blackburn-etal-2002>

#par[Stephen M. Blackburn, Perry Cheng and Kathryn S. McKinley. Myths and realities: The performance impact of garbage collection. In #emph[ACM SIGMETRICS International Conference on Measurement and Modeling of Computer Systems], June 2004a, pages 25–36. ACM SIGMETRICS Performance Evaluation Review 32(1), ACM Press. doi: #link("https://doi.org/10.1145/1005686.1005693")[10.1145/1005686.1005693];.#cited(50, 53, 58, 59, 83, 92, 111, 132, 136, 214)] <gc-ref-blackburn-etal-2004a>

#par[Stephen M. Blackburn, Perry Cheng and Kathryn S. McKinley. Oil and water? High performance garbage collection in Java with MMTk. In #emph[26th International Conference on Software Engineering], Edinburgh, May 2004b, pages 137–146. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/ICSE.2004.1317436")[10.1109/ICSE.2004.1317436];.#cited(28, 113, 122, 206, 208)] <gc-ref-blackburn-etal-2004b>

#par[Stephen M. Blackburn, Robin Garner, Chris Hoffman, Asjad M. Khan, Kathryn S. McKinley, Rotem Bentzur, Amer Diwan, Daniel Feinberg, Daniel Frampton, Samuel Z. Guyer, Martin Hirzel, Antony Hosking, Maria Jump, Han Lee, J. Eliot B. Moss, Aashish Phansalkar, Darko Stefanović, Thomas VanDrunen, Daniel von Dincklage and Ben Wiedermann. The DaCapo benchmarks: Java benchmarking development and analysis. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Portland, OR, October 2006a, pages 169–190. ACM SIGPLAN Notices 41(10), ACM Press. doi: #link("https://doi.org/10.1145/1167473.1167488")[10.1145/1167473.1167488];.#cited(11,)] <gc-ref-blackburn-etal-2006a>

#par[Stephen M. Blackburn, Robin Garner, Chris Hoffmann, Asjad M. Khan, Kathryn S. McKinley, Rotem Bentzur, Amer Diwan, Daniel Feinberg, Daniel Frampton, Samuel Z. Guyer, Martin Hirzel, Antony Hosking, Maria Jump, Han Lee, J. Eliot B. Moss, Aashish Phansalkar, Darko Stefanović, Thomas VanDrunen, Daniel von Dincklage and Ben Wiedermann. The DaCapo benchmarks: Java benchmarking development and analysis (extended version). Technical report, The DaCapo Group, 2006b. #link("http://dacapobench.sourceforge.net/dacapo-TR-CS-06-01.pdf");.#cited(64, 120, 131)] <gc-ref-blackburn-etal-2006b>

#par[Stephen M. Blackburn, Matthew Hertz, Kathryn S. Mckinley, J. Eliot B. Moss and Ting Yang. Profile-based pretenuring. #emph[ACM Transactions on Programming Languages and Systems], 29(1):1–57, 2007. doi: #link("https://doi.org/10.1145/1180475.1180477")[10.1145/1180475.1180477];.#cited(116, 138)] <gc-ref-blackburn-etal-2007>

#par[Bruno Blanchet. Escape analysis for object oriented languages: Application to Java. In #link(<gc-ref-proc-oopsla-1999>)[OOPSLA 1999], pages 20–34. doi: #link("https://doi.org/10.1145/320384.320387")[10.1145/320384.320387];.#cited(155,)] <gc-ref-blanchet-1999>

#par[Ricki Blau. Paging on an object-oriented personal computer for Smalltalk. In #emph[ACM SIGMETRICS International Conference on Measurement and Modeling of Computer Systems], Minneapolis, MN, August 1983, pages 44–54. ACM Press. doi: #link("https://doi.org/10.1145/800040.801394")[10.1145/800040.801394];. Also appears as Technical Report UCB/CSD 83/125, University of California, Berkeley, Computer Science Division (EECS).#cited(54,)] <gc-ref-blau-1983>

#par[Guy E. Blelloch and Perry Cheng. On bounding time and space for multiprocessor garbage collection. In #link(<gc-ref-proc-pldi-1999>)[PLDI 1999], pages 104–117. doi: #link("https://doi.org/10.1145/301618.301648")[10.1145/301618.301648];.#cited(272, 305, 307, 308, 425, 426, 427, 428, 429, 430, "431@430", 432, 433, 439, 452, 454)] <gc-ref-blelloch-cheng-1999>

#par[Daniel G. Bobrow. Managing re-entrant structures using reference counts. #emph[ACM Transactions on Programming Languages and Systems], 2(3):269–273, July 1980. doi: #link("https://doi.org/10.1145/357103.357104")[10.1145/357103.357104];.#cited(71,)] <gc-ref-bobrow-1980>

#par[Hans-Juergen Boehm. Mark-sweep vs. copying collection and asymptotic complexity, September 1995. #link("http://www.hboehm.info/gc/complexity.html");.#cited(29,)] <gc-ref-boehm-1995>

#par[Hans-Juergen Boehm. Reducing garbage collector cache misses. In #link(<gc-ref-proc-ismm-2000>)[ISMM 2000], pages 59–64. doi: #link("https://doi.org/10.1145/362422.362438")[10.1145/362422.362438];.#cited(25, 29)] <gc-ref-boehm-2000>

#par[Hans-Juergen Boehm. Destructors, finalizers, and synchronization. In #link(<gc-ref-proc-popl-2003>)[POPL 2003], pages 262–272. doi: #link("https://doi.org/10.1145/604131.604153")[10.1145/604131.604153];.#cited(229, 230, 231, 233)] <gc-ref-boehm-2003>

#par[Hans-Juergen Boehm. The space cost of lazy reference counting. In #emph[31st Annual ACM SIGPLAN Symposium on Principles of Programming Languages], Venice, Italy, January 2004, pages 210–219. ACM SIGPLAN Notices 39(1), ACM Press. doi: #link("https://doi.org/10.1145/964001.964019")[10.1145/964001.964019];.#cited(64,)] <gc-ref-boehm-2004>

#par[Hans-Juergen Boehm. Space efficient conservative garbage collection. In #link(<gc-ref-proc-pldi-1993>)[PLDI 1993], pages 197–206. doi: #link("https://doi.org/10.1145/155090.155109")[10.1145/155090.155109];.#cited(111, 178)] <gc-ref-boehm-1993>

#par[Hans-Juergen Boehm and Mike Spertus. Garbage collection in the next C++ standard. In #link(<gc-ref-proc-ismm-2009>)[ISMM 2009], pages 30–38. doi: #link("https://doi.org/10.1145/1542431.1542437")[10.1145/1542431.1542437];.#cited(3,)] <gc-ref-boehm-spertus-2009>

#par[Hans-Juergen Boehm and Mark Weiser. Garbage collection in an uncooperative environment. #emph[Software: Practice and Experience], 18(9):807–820, 1988. doi: #link("https://doi.org/10.1002/spe.4380180902")[10.1002/spe.4380180902];.#cited(25, 35, 84, 99, 100, 110, 143, 173, 178, 220, 296)] <gc-ref-boehm-weiser-1988>

#par[Hans-Juergen Boehm, Alan J. Demers and Scott Shenker. Mostly parallel garbage collection. In #link(<gc-ref-proc-pldi-1991>)[PLDI 1991], pages 157–164. doi: #link("https://doi.org/10.1145/113445.113459")[10.1145/113445.113459];.#cited(213, "338@337", 339, 340, 349, 352)] <gc-ref-boehm-etal-1991>

#par[Michael Bond and Kathryn McKinley. Tolerating memory leaks. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Nashville, TN, October 2008, pages 109–126. ACM SIGPLAN Notices 43(10), ACM Press. doi: #link("https://doi.org/10.1145/1449764.1449774")[10.1145/1449764.1449774];.#cited(220,)] <gc-ref-bond-mckinley-2008>

#par[Anastasia Braginsky, Alex Kogan and Erez Petrank. Drop the anchor: Lightweight memory management for non-blocking data structures. In #emph[25th ACM Symposium on Parallelism in Algorithms and Architectures], Montréal, Canada, 2013, pages 33–42. ACM Press. doi: #link("https://doi.org/10.1145/2486159.2486184")[10.1145/2486159.2486184];.#cited(421,)] <gc-ref-braginsky-etal-2013>

#par[Tim Brecht, Eshrat Arjomandi, Chang Li and Hang Pham. Controlling garbage collection and heap growth to reduce the execution time of Java applications. In #link(<gc-ref-proc-oopsla-2001>)[OOPSLA 2001], pages 353–366. doi: #link("https://doi.org/10.1145/504282.504308")[10.1145/504282.504308];.#cited(220,)] <gc-ref-brecht-etal-2001>

#par[Tim Brecht, Eshrat Arjomandi, Chang Li and Hang Pham. Controlling garbage collection and heap growth to reduce the execution time of Java applications. #emph[ACM Transactions on Programming Languages and Systems], 28(5):908–941, September 2006. doi: #link("https://doi.org/10.1145/1152649.1152652")[10.1145/1152649.1152652];.#cited(220,)] <gc-ref-brecht-etal-2006>

#par[R.P. Brent. Efficient implementation of the first-fit strategy for dynamic storage allocation. #emph[ACM Transactions on Programming Languages and Systems], 11(3):388–403, July 1989. doi: #link("https://doi.org/10.1145/65979.65981")[10.1145/65979.65981];.#cited(145,)] <gc-ref-brent-1989>

#par[Rodney A. Brooks. Trading data space for reduced time and code space in real-time garbage collection on stock hardware. In #link(<gc-ref-proc-lfp-1984>)[LFP 1984], pages 256–262. doi: #link("https://doi.org/10.1145/800055.802042")[10.1145/800055.802042];.#cited(370, 371, 372, 382, 389, 401, 404, 434, 436, 439, 442, 452, 453, 454, 455)] <gc-ref-brooks-1984>

#par[David R. Brownbridge. Cyclic reference counting for combinator machines. In Jean-Pierre Jouannaud, editor,#emph[ Conference on Functional Programming and Computer Architecture], Nancy, France, September 1985, pages 273–288. Volume 201 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-15975-4_42")[10.1007/3-540-15975-4\_42];.#cited(71,)] <gc-ref-brownbridge-1985>

#par[Rodrigo Bruno, Luís Picciochi Oliveira and Paulo Ferreira. NG2C: Pretenuring garbage collection with dynamic generations for HotSpot big data applications. In #link(<gc-ref-proc-ismm-2017>)[ISMM 2017], pages 2–13. doi: #link("https://doi.org/10.1145/3092255.3092272")[10.1145/3092255.3092272];.#cited(116,)] <gc-ref-bruno-etal-2017>

#par[F. Warren Burton. A buddy system variation for disk storage allocation. #emph[Communications of the ACM], 19(7):416–417, July 1976. doi: #link("https://doi.org/10.1145/360248.360259")[10.1145/360248.360259];.#cited(101,)] <gc-ref-burton-1976>

#par[Albin M. Butters. Total cost of ownership: A comparison of C/C++ and Java. Technical report, Evans Data Corporation, June 2007. #link("http://docplayer.net/24861428-Total-cost-of-ownership-a-comparison-of-c-c-and-java.html");.#cited(1, 4)] <gc-ref-butters-2007>

#par[Zixian Cai, Stephen M. Blackburn, Michael D. Bond and Martin Maas. Distilling the real cost of production garbage collectors. In #emph[IEEE International Symposium on Performance Analysis of Systems and Software], Singapore, May 2022. IEEE Press.#cited(7, 8, 10, 408, 409)] <gc-ref-cai-etal-2022>

#par[Brad Calder, Chandra Krintz, S. John and T. Austin. Cache-conscious data placement. In #emph[8th International Conference on Architectural Support for Programming Languages and Operating Systems], San Jose, CA, October 1998, pages 139–149. ACM SIGPLAN Notices 33(11), ACM Press. doi: #link("https://doi.org/10.1145/291069.291036")[10.1145/291069.291036];.#cited(54,)] <gc-ref-calder-etal-1998>

#par[D.C. Cann and Rod R. Oldehoeft. Reference count and copy elimination for parallel applicative computing. Technical Report CS–88–129, Department of Computer Science, Colorado State University, Fort Collins, CO, 1988.#cited(64,)] <gc-ref-cann-oldehoeft-1988>

#par[Dante Cannarozzi, Michael P. Plezbert and Ron Cytron. Contaminated garbage collection. In #link(<gc-ref-proc-pldi-2000>)[PLDI 2000], pages 264–273. doi: #link("https://doi.org/10.1145/349299.349334")[10.1145/349299.349334];.#cited(155,)] <gc-ref-cannarozzi-etal-2000>

#par[Ting Cao, Stephen M. Blackburn, Tiejun Gao and Kathryn S. McKinley. The yin and yang of power and performance for asymmetric hardware and managed software. In #emph[39th Annual ACM/IEEE International Symposium on Computer Architecture], Portland, OR, June 2012. ACM Press. #link("https://dl.acm.org/doi/10.5555/2337159.2337185");.#cited(468,)] <gc-ref-cao-etal-2012>

#par[Luca Cardelli, James Donahue, Lucille Glassman, Mick Jordan, Bill Kalsow and Greg Nelson. Modula-3 language definition. #emph[ACM SIGPLAN Notices], 27(8):15–42, August 1992. doi: #link("https://doi.org/10.1145/142137.142141")[10.1145/142137.142141];.#cited(370,)] <gc-ref-cardelli-etal-1992>

#par[Patrick J. Caudill and Allen Wirfs-Brock. A third-generation Smalltalk-80 implementation. In #link(<gc-ref-proc-oopsla-1986>)[OOPSLA 1986], pages 119–130. doi: #link("https://doi.org/10.1145/28697.28709")[10.1145/28697.28709];.#cited(120, 144)] <gc-ref-caudill-wirfsbrock-1986>

#par[CC 2005. #emph[14th International Conference on Compiler Construction], Edinburgh, April 2005. Volume 3443 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/b107108")[10.1007/b107108];.] <gc-ref-proc-cc-2005>

#par[Pedro Celis, Per-Åke Larson and J. Ian Munro. Robin Hood hashing. In #emph[26th Annual Symposium on Foundations of Computer Science], Portland, OR, October 1985, pages 281–288. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/SFCS.1985.48")[10.1109/SFCS.1985.48];.#cited(206,)] <gc-ref-celis-etal-1985>

#par[Yang Chang. #emph[Garbage Collection for Flexible Hard Real-time Systems];. PhD thesis, University of York, 2007.#cited(464,)] <gc-ref-chang-2007>

#par[Yang Chang and Andy J. Wellings. Integrating hybrid garbage collection with dual priority scheduling. In #emph[11th International Conference on Embedded and Real-Time Computing Systems and Applications (RTCSA)], August 2005, pages 185–188. IEEE Press, IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/RTCSA.2005.56")[10.1109/RTCSA.2005.56];.#cited(464,)] <gc-ref-chang-wellings-2005>

#par[Yang Chang and Andy J. Wellings. Low memory overhead real-time garbage collection for Java. In #emph[4th International Workshop on Java Technologies for Real-time and Embedded Systems], Paris, France, October 2006a. doi: #link("https://doi.org/10.1145/1167999.1168014")[10.1145/1167999.1168014];.#cited(464,)] <gc-ref-chang-wellings-2006a>

#par[Yang Chang and Andy J. Wellings. Hard real-time hybrid garbage collection with low memory requirements. In #emph[27th IEEE Real-Time Systems Symposium], December 2006b, pages 77–86. doi: #link("https://doi.org/10.1109/RTSS.2006.25")[10.1109/RTSS.2006.25];.#cited(464,)] <gc-ref-chang-wellings-2006b>

#par[Yang Chang and Andy J. Wellings. Garbage collection for flexible hard real-time systems. #emph[IEEE Transactions on Computers], 59(8):1063–1075, August 2010. doi: #link("https://doi.org/10.1109/TC.2010.13")[10.1109/TC.2010.13];.#cited(464,)] <gc-ref-chang-wellings-2010>

#par[David R. Chase. #emph[Garbage Collection and Other Optimizations];. PhD thesis, Rice University, August 1987. doi: #link("https://dl.acm.org/doi/10.5555/914500")[10.5555/914500];.#cited(110,)] <gc-ref-chase-1987>

#par[David R. Chase. Safety considerations for storage allocation optimizations. In #link(<gc-ref-proc-pldi-1988>)[PLDI 1988], pages 1–10. doi: #link("https://doi.org/10.1145/53990.53991")[10.1145/53990.53991];.#cited(110,)] <gc-ref-chase-1988>

#par[A.M. Cheadle, A.J. Field and J. Nyström-Persson. A method specialisation and virtualised execution environment for Java. In David Gregg, Vikram Adve and Brian Bershad, editors,#emph[ 4th ACM SIGPLAN/SIGOPS International Conference on Virtual Execution Environments], Seattle, WA, March 2008, pages 51–60. ACM Press. doi: #link("https://doi.org/10.1145/1346256.1346264")[10.1145/1346256.1346264];.#cited(181, 371)] <gc-ref-cheadle-etal-2008>

#par[Andrew M. Cheadle, Anthony J. Field, Simon Marlow, Simon L. Peyton Jones and R.L While. Non-stop Haskell. In #emph[5th ACM SIGPLAN International Conference on Functional Programming], Montreal, September 2000, pages 257–267. ACM Press. doi: #link("https://doi.org/10.1145/351240.351265")[10.1145/351240.351265];.#cited(180, 181, 182)] <gc-ref-cheadle-etal-2000>

#par[Andrew M. Cheadle, Anthony J. Field, Simon Marlow, Simon L. Peyton Jones and Lyndon While. Exploring the barrier to entry — incremental generational garbage collection for Haskell. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 163–174. doi: #link("https://doi.org/10.1145/1029873.1029893")[10.1145/1029873.1029893];.#cited(103, 181, 182, 371)] <gc-ref-cheadle-etal-2004>

#par[Wen-Ke Chen, Sanjay Bhansali, Trishul M. Chilimbi, Xiaofeng Gao and Weihaw Chuang. Profile-guided proactive garbage collection for locality optimization. In #link(<gc-ref-proc-pldi-2006>)[PLDI 2006], pages 332–340. doi: #link("https://doi.org/10.1145/1133981.1134021")[10.1145/1133981.1134021];.#cited(57,)] <gc-ref-chen-etal-2006>

#par[C.J. Cheney. A non-recursive list compacting algorithm. #emph[Communications of the ACM], 13 (11):677–8, November 1970. doi: #link("https://doi.org/10.1145/362790.362798")[10.1145/362790.362798];.#cited(47, 48, 50, "51@50", "52@50", 53, 54, 55, 59, 145, 151, 152, 158, 166, 305, 310, 326, 368, 427, 434)] <gc-ref-cheney-1970>

#par[Perry Cheng and Guy Blelloch. A parallel, real-time garbage collector. In #link(<gc-ref-proc-pldi-2001>)[PLDI 2001], pages 125–136. doi: #link("https://doi.org/10.1145/378795.378823")[10.1145/378795.378823];.#cited(8, 198, 305, "306@305", 325, 425, 432, 433)] <gc-ref-cheng-blelloch-2001>

#par[Perry Cheng, Robert Harper and Peter Lee. Generational stack collection and profile-driven pretenuring. In #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Montreal, Canada, June 1998, pages 162–173. ACM SIGPLAN Notices 33(5), ACM Press. doi: #link("https://doi.org/10.1145/277650.277718")[10.1145/277650.277718];.#cited(116, 138, 152)] <gc-ref-cheng-etal-1998>

#par[Perry Sze-Din Cheng. #emph[Scalable Real-Time Parallel Garbage Collection for Symmetric Multiprocessors];. PhD thesis, Carnegie Mellon University, September 2001. #link("http://reports-archive.adm.cs.cmu.edu/anon/2001/CMU-CS-01-174.pdf");. SCS Technical Report CMU-CS-01-174.#cited(305, 432)] <gc-ref-cheng-2001>

#par[Chen-Yong Cher, Antony L. Hosking and T.N. Vijaykumar. Software prefetching for mark-sweep garbage collection: Hardware analysis and software redesign. In Shubu Mukherjee and Kathryn S. McKinley, editors,#emph[ 11th International Conference on Architectural Support for Programming Languages and Operating Systems], Boston, MA, October 2004, pages 199–210. ACM SIGPLAN Notices 39(11), ACM Press. doi: #link("https://doi.org/10.1145/1024393.1024417")[10.1145/1024393.1024417];.#cited(30, 55)] <gc-ref-cher-etal-2004>

#par[Trishul M. Chilimbi and James R. Larus. Using generational garbage collection to implement cache-conscious data placement. In #link(<gc-ref-proc-ismm-1998>)[ISMM 1998], pages 37–48. doi: #link("https://doi.org/10.1145/301589.286865")[10.1145/301589.286865];.#cited(57,)] <gc-ref-chilimbi-larus-1998>

#par[Trishul M. Chilimbi, Mark D. Hill and James R. Larus. Cache-conscious structure layout. In #link(<gc-ref-proc-pldi-1999>)[PLDI 1999], pages 1–12. doi: #link("https://doi.org/10.1145/301618.301633")[10.1145/301618.301633];.#cited(54,)] <gc-ref-chilimbi-etal-1999>

#par[Hyeonjoong Cho, Chewoo Na, Binoy Ravindran and E. Douglas Jensen. On scheduling garbage collector in dynamic real-time systems with statistical timing assurances. #emph[Real-Time Systems], 36(1–2):23–46, 2007. doi: #link("https://doi.org/10.1007/s11241-006-9011-0")[10.1007/s11241-006-9011-0];.#cited(464,)] <gc-ref-cho-etal-2007>

#par[Hyeonjoong Cho, Binoy Ravindran and Chewoo Na. Garbage collector scheduling in dynamic, multiprocessor real-time systems. #emph[IEEE Transactions on Parallel and Distributed Systems], 20(6):845–856, June 2009. doi: #link("https://doi.org/10.1109/TPDS.2009.20")[10.1109/TPDS.2009.20];.#cited(464,)] <gc-ref-cho-etal-2009>

#par[Jiho Choi, Thomas Shull and Josep Torrellas. Biased reference counting: Minimizing atomic operations in garbage collection. In #emph[27th International Conference on Parallel Architectures and Compilation Techniques], Limassol, Cyprus, November 2018, page 12. ACM Press. doi: #link("https://doi.org/10.1145/3243176.3243195")[10.1145/3243176.3243195];.#cited(64, 411, 412)] <gc-ref-choi-etal-2018>

#par[Douglas W. Clark and C. Cordell Green. An empirical study of list structure in Lisp. #emph[Communications of the ACM], 20(2):78–86, February 1977. doi: #link("https://doi.org/10.1145/359423.359427")[10.1145/359423.359427];.#cited(77,)] <gc-ref-clark-green-1977>

#par[Cliff Click, Gil Tene and Michael Wolf. The Pauseless GC algorithm. In #link(<gc-ref-proc-vee-2005>)[VEE 2005], pages 46–56. doi: #link("https://doi.org/10.1145/1064979.1064988")[10.1145/1064979.1064988];.#cited(341, 342, 386, 395, 404)] <gc-ref-click-etal-2005>

#par[Daniel Clifford, Hannes Payer, Michael Starzinger and Ben L. Titzer. Allocation folding based on dominance. In #link(<gc-ref-proc-ismm-2014>)[ISMM 2014], pages 15–24. doi: #link("https://doi.org/10.1145/2602988.2602994")[10.1145/2602988.2602994];.#cited(175,)] <gc-ref-clifford-etal-2014>

#par[Daniel Clifford, Hannes Payer, Michael Stanton and Ben L. Titzer. Memento Mori: Dynamic allocation-site-based optimizations. In #link(<gc-ref-proc-ismm-2015>)[ISMM 2015], pages 105–117. doi: #link("https://doi.org/10.1145/2754169.2754181")[10.1145/2754169.2754181];.#cited(242,)] <gc-ref-clifford-etal-2015>

#par[Marshall P. Cline and Greg A. Lomow. #emph[C++ FAQs: Frequently Asked Questions];. Addison-Wesley, 1995.#cited(3,)] <gc-ref-cline-lomow-1995>

#par[William D. Clinger and Lars T. Hansen. Generational garbage collection and the radioactive decay model. In #link(<gc-ref-proc-pldi-1997>)[PLDI 1997], pages 97–108. doi: #link("https://doi.org/10.1145/258915.258925")[10.1145/258915.258925];.#cited(134,)] <gc-ref-clinger-hansen-1997>

#par[Michael Coblenz, Michelle L. Mazurek and Michael Hicks. Garbage collection makes Rust easier to use: A randomized controlled trial of the Bronze garbage collector. In #emph[44th International Conference on Software Engineering], Pittsburg, PA, May 2022, pages 1021–1032. IEEE Computer Society Press. doi: #link("https://doi.org/10.1145/3510003.3510107")[10.1145/3510003.3510107];.#cited(3, 4, 156)] <gc-ref-coblenz-etal-2022>

#par[Joel Coburn, Adrian M. Caulfield, Ameen Akel, Laura M. Grupp, Rajesh K. Gupta, Ranjit Jhala and Steven Swanson. NV-Heaps: Making persistent objects fast and safe with next-generation, non-volatile memories. In Todd Mowry, editor,#emph[ 16th International Conference on Architectural Support for Programming Languages and Operating Systems], Newport Beach, CA, March 2011, pages 105–118. ACM Press. doi: #link("https://doi.org/10.1145/1950365.1950380")[10.1145/1950365.1950380];.#cited(478, 479)] <gc-ref-coburn-etal-2011>

#par[Jacques Cohen and Alexandru Nicolau. Comparison of compacting algorithms for garbage collection. #emph[ACM Transactions on Programming Languages and Systems], 5(4): 532–553, October 1983. doi: #link("https://doi.org/10.1145/69575.357226")[10.1145/69575.357226];.#cited(38,)] <gc-ref-cohen-nicolau-1983>

#par[Nachshon Cohen. Every data structure deserves lock-free memory reclamation. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], October 2018. ACM Press. doi: #link("https://doi.org/10.1145/3276513")[10.1145/3276513];.#cited(422,)] <gc-ref-cohen-2018>

#par[Nachshon Cohen and Erez Petrank. Automatic memory reclamation for lock-free data structures. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Pittsburgh, PA, October 2015. ACM Press. doi: #link("https://doi.org/10.1145/2814270.2814298")[10.1145/2814270.2814298];.#cited(422,)] <gc-ref-cohen-petrank-2015>

#par[George E. Collins. A method for overlapping and erasure of lists. #emph[Communications of the ACM], 3(12):655–657, December 1960. doi: #link("https://doi.org/10.1145/367487.367501")[10.1145/367487.367501];.#cited(2, 61)] <gc-ref-collins-1960>

#par[W.T. Comfort. Multiword list items. #emph[Communications of the ACM], 7(6):357–362, June 1964. doi: #link("https://doi.org/10.1145/512274.512288")[10.1145/512274.512288];.#cited(98,)] <gc-ref-comfort-1964>

#par[Jeremy Condit, Edmund B. Nightingale, Christopher Frost, Engin Ipek, Benjamin C. Lee, Doug Burger and Derrick Coetzee. Better I/O through byte-addressable, persistent memory. In Jeanna Neefe Matthews and Thomas E. Anderson, editors,#emph[ Proceedings of the 22nd ACM Symposium on Operating Systems Principles SOSP], Big Sky, MT, October 2009, pages 133–146. ACM Press. doi: #link("https://doi.org/10.1145/1629575.1629589")[10.1145/1629575.1629589];.#cited(479,)] <gc-ref-condit-etal-2009>

#par[Eric Cooper, Scott Nettles and Indira Subramanian. Improving the performance of SML garbage collection using application-specific virtual memory management. In #link(<gc-ref-proc-lfp-1992>)[LFP 1992], pages 43–52. doi: #link("https://doi.org/10.1145/141471.141501")[10.1145/141471.141501];.#cited(220, 221)] <gc-ref-cooper-etal-1992>

#par[Andreia Correia, Pedro Ramalhete and Pascal Felber. OrcGC: Automatic lock-free memory reclamation. In #emph[26th ACM SIGPLAN Symposium on Principles and Practice of Parallel Programming], February 2021, page 205–218. ACM Press. doi: #link("https://doi.org/10.1145/3437801.3441596")[10.1145/3437801.3441596];.#cited(422,)] <gc-ref-correia-etal-2021>

#par[Erik Corry. Optimistic stack allocation for Java-like languages. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 162–173. doi: #link("https://doi.org/10.1145/1133956.1133978")[10.1145/1133956.1133978];.#cited(155,)] <gc-ref-corry-2006>

#par[Jim Crammond. A garbage collection algorithm for shared memory parallel processors. #emph[International Journal Of Parallel Programming], 17(6):497–522, 1988. doi: #link("https://doi.org/10.1007/BF01407816")[10.1007/BF01407816];.#cited(316, 317)] <gc-ref-crammond-1988>

#par[Mohammad Dashti and Alexandra Fedorova. Analyzing memory management methods on integrated CPU-GPU systems. In #link(<gc-ref-proc-ismm-2017>)[ISMM 2017], pages 59–69. doi: #link("https://doi.org/10.1145/3092255.3092256")[10.1145/3092255.3092256];.#cited(320,)] <gc-ref-dashti-fedorova-2017>

#par[Mohammad Dashti and Alexandra Fedorova. Trash talk: Accelerating garbage collection on integrated GPUs is worthless. #link("https://arxiv.org/pdf/2012.06281.pdf"), December 2020.#cited(321,)] <gc-ref-dashti-fedorova-2020>

#par[Laurent Daynès and Malcolm P. Atkinson. Main-memory management to support orthogonal persistence for Java. In #emph[2nd International Workshop on Persistence and Java (PJW2)], Half Moon Bay, CA, August 1997. #link("https://www.semanticscholar.org/paper/Main-Memory-Management-to-support-Orthogonal-for-Dayn%C3%A8s-Atkinson/0bdabcd014ebb89b9e360280eb163e295fc713f2");.#cited(477,)] <gc-ref-daynes-atkinson-1997>

#par[Ulan Degenbaev, Michael Lippautz and Hannes Payer. Concurrent marking of shape-changing objects. In #link(<gc-ref-proc-ismm-2019>)[ISMM 2019], pages 89–102. doi: #link("https://doi.org/10.1145/3315573.3329978")[10.1145/3315573.3329978];.#cited(242, 243)] <gc-ref-degenbaev-etal-2019>

#par[Alan Demers, Mark Weiser, Barry Hayes, Hans Boehm, Daniel G. Bobrow and Scott Shenker. Combining generational and conservative garbage collection: Framework and implementations. In #emph[17th Annual ACM SIGPLAN Symposium on Principles of Programming Languages], San Francisco, CA, January 1990, pages 261–269. ACM Press. doi: #link("https://doi.org/10.1145/96709.96735")[10.1145/96709.96735];.#cited(122,)] <gc-ref-demers-etal-1990>

#par[Joel E. Denny, Seyong Lee and Jeffrey S. Vetter. NVL-C: Static analysis techniques for efficient, correct programming of non-volatile main memory systems. In #emph[Proceedings of the 25th ACM International Symposium on High-Performance Parallel and Distributed Computing], Kyoto, Japan, May 2016, pages 125–136. ACM Press. doi: #link("https://doi.org/10.1145/2907294.2907303")[10.1145/2907294.2907303];.#cited(478, 479)] <gc-ref-denny-etal-2016>

#par[David Detlefs. Automatic inference of reference-count invariants. In #emph[2nd Workshop on Semantics, Program Analysis, and Computing Environments for Memory Management (SPACE)], Venice, Italy, January 2004a. #link("http://forskning.diku.dk/topps/space2004/space_final/detlefs.pdf");.#cited(162, 354, 355)] <gc-ref-detlefs-2004a>

#par[David Detlefs. A hard look at hard real-time garbage collection. In #emph[7th International Symposium on Object-Oriented Real-Time Distributed Computing], Vienna, May 2004b, pages 23–32. IEEE Press. doi: #link("https://doi.org/10.1109/ISORC.2004.1300325")[10.1109/ISORC.2004.1300325];. Invited paper.#cited(425, 433)] <gc-ref-detlefs-2004b>

#par[David Detlefs, William D. Clinger, Matthias Jacob and Ross Knippel. Concurrent remembered set refinement in generational garbage collection. In #emph[2nd Java Virtual Machine Research and Technology Symposium], San Francisco, CA, August 2002a. USENIX Association. #link("https://www.usenix.org/conference/java-vm-02/concurrent-remembered-set-refinement-generational-garbage-collection");.#cited(97, 207, 209, 210, 213, 343)] <gc-ref-detlefs-etal-2002a>

#par[David Detlefs, Christine Flood, Steven Heller and Tony Printezis. Garbage-First garbage collection. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 37–48. doi: #link("https://doi.org/10.1145/1029873.1029879")[10.1145/1029873.1029879];.#cited(158, 169)] <gc-ref-detlefs-etal-2004>

#par[David L. Detlefs. Concurrent garbage collection for C++. Technical Report CMU-CS-90-119, Carnegie Mellon University, Pittsburgh, PA, May 1990. #link("http://repository.cmu.edu/compsci/1956");.#cited(370,)] <gc-ref-detlefs-1990>

#par[David L. Detlefs, Paul A. Martin, Mark Moir and Guy L. Steele. Lock-free reference counting. In #emph[20th ACM Symposium on Distributed Computing], Newport, Rhode Island, August 2001, pages 190–199. ACM Press. doi: #link("https://doi.org/10.1145/383962.384016")[10.1145/383962.384016];.#cited(410,)] <gc-ref-detlefs-etal-2001>

#par[David L. Detlefs, Paul A. Martin, Mark Moir and Guy L. Steele. Lock-free reference counting. #emph[Distributed Computing], 15:255–271, 2002b. doi: #link("https://doi.org/10.1007/s00446-002-0079-z")[10.1007/s00446-002-0079-z];.#cited(410,)] <gc-ref-detlefs-etal-2002b>

#par[John DeTreville. Experience with concurrent garbage collectors for Modula-2+. Technical Report 64, DEC Systems Research Center, Palo Alto, CA, August 1990. #link("https://www.hpl.hp.com/techreports/Compaq-DEC/SRC-RR-64.pdf");.#cited(370, 412)] <gc-ref-detreville-1990>

#par[L. Peter Deutsch and Daniel G. Bobrow. An efficient incremental automatic garbage collector. #emph[Communications of the ACM], 19(9):522–526, September 1976. doi: #link("https://doi.org/10.1145/360336.360345")[10.1145/360336.360345];.#cited(65, 67, 111)] <gc-ref-deutsch-bobrow-1976>

#par[Sylvia Dieckmann and Urs Hölzle. The allocation behaviour of the SPECjvm98 Java benchmarks. In Rudolf Eigenman, editor,#emph[ Performance Evaluation and Benchmarking with Realistic Applications], chapter 3, pages 77–108. MIT Press, 2001.#cited(64,)] <gc-ref-dieckmann-holzle-2001>

#par[Sylvia Dieckmann and Urs Hölzle. A study of the allocation behavior of the SPECjvm98 Java benchmarks. In Rachid Guerraoui, editor,#emph[ 13th European Conference on Object-Oriented Programming], Lisbon, Portugal, July 1999, pages 92–115. Volume 1628 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-48743-3_5")[10.1007/3-540-48743-3\_5];.#cited(64, 119, 120, 131)] <gc-ref-dieckmann-holzle-1999>

#par[Edsger W. Dijkstra, Leslie Lamport, A.J. Martin, C.S. Scholten and E.F.M. Steffens. On-the-fly garbage collection: An exercise in cooperation. In #emph[Language Hierarchies and Interfaces: International Summer School], volume 46 of #emph[Lecture Notes in Computer Science], pages 43–56. Springer-Verlag, Marktoberdorf, Germany, 1976. doi: #link("https://doi.org/10.1007/3-540-07994-7_48")[10.1007/3-540-07994-7\_48];.#cited(13, 23, 331, "338@337", 339, 349)] <gc-ref-dijkstra-etal-1976>

#par[Edsger W. Dijkstra, Leslie Lamport, A.J. Martin, C.S. Scholten and E.F.M. Steffens. On-the-fly garbage collection: An exercise in cooperation. #emph[Communications of the ACM], 21(11):965–975, November 1978. doi: #link("https://doi.org/10.1145/359642.359655")[10.1145/359642.359655];.#cited(13, 23, 331, "338@337", 339, 340, 349, 359)] <gc-ref-dijkstra-etal-1978>

#par[Robert Dimpsey, Rajiv Arora and Kean Kuiper. Java server performance: A case study of building efficient, scalable JVMs. #emph[IBM Systems Journal], 39(1):151–174, 2000. doi: #link("https://doi.org/10.1147/sj.391.0151")[10.1147/sj.391.0151];.#cited(33, 105, 158, 161, 162, 197)] <gc-ref-dimpsey-etal-2000>

#par[Amer Diwan, J. Eliot B. Moss and Richard L. Hudson. Compiler support for garbage collection in a statically typed language. In #link(<gc-ref-proc-pldi-1992>)[PLDI 1992], pages 273–282. doi: #link("https://doi.org/10.1145/143095.143140")[10.1145/143095.143140];.#cited(190, 191, 194, 195)] <gc-ref-diwan-etal-1992>

#par[Amer Diwan, David Tarditi and J. Eliot B. Moss. Memory subsystem performance of programs using copying garbage collection. In #link(<gc-ref-proc-popl-1994>)[POPL 1994], pages 1–14. doi: #link("https://doi.org/10.1145/174675.174710")[10.1145/174675.174710];.#cited(105, 175)] <gc-ref-diwan-etal-1994>

#par[Julian Dolby. Automatic inline allocation of objects. In #link(<gc-ref-proc-pldi-1997>)[PLDI 1997], pages 7–17. doi: #link("https://doi.org/10.1145/258915.258918")[10.1145/258915.258918];.#cited(156,)] <gc-ref-dolby-1997>

#par[Julian Dolby and Andrew A. Chien. An automatic object inlining optimization and its evaluation. In #link(<gc-ref-proc-pldi-2000>)[PLDI 2000], pages 345–357. doi: #link("https://doi.org/10.1145/349299.349344")[10.1145/349299.349344];.#cited(156,)] <gc-ref-dolby-chien-2000>

#par[Julian Dolby and Andrew A. Chien. An evaluation of automatic object inline allocation techniques. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Vancouver, Canada, October 1998, pages 1–20. ACM SIGPLAN Notices 33(10), ACM Press. doi: #link("https://doi.org/10.1145/286936.286943")[10.1145/286936.286943];.#cited(156,)] <gc-ref-dolby-chien-1998>

#par[Damien Doligez and Georges Gonthier. Portable, unobtrusive garbage collection for multiprocessor systems. In #link(<gc-ref-proc-popl-1994>)[POPL 1994], pages 70–83. doi: #link("https://doi.org/10.1145/174675.174673")[10.1145/174675.174673];.#cited(113, 114, 153, 358, 360, 379)] <gc-ref-doligez-gonthier-1994>

#par[Damien Doligez and Xavier Leroy. A concurrent generational garbage collector for a multi-threaded implementation of ML. In #emph[20th Annual ACM SIGPLAN Symposium on Principles of Programming Languages], Charleston, SC, January 1993, pages 113–123. ACM Press. doi: #link("https://doi.org/10.1145/158511.158611")[10.1145/158511.158611];.#cited(113, 114, 153, 358)] <gc-ref-doligez-leroy-1993>

#par[Tamar Domani, Elliot K. Kolodner and Erez Petrank. A generational on-the-fly garbage collector for Java. In #link(<gc-ref-proc-pldi-2000>)[PLDI 2000], pages 274–284. doi: #link("https://doi.org/10.1145/349299.349336")[10.1145/349299.349336];.#cited(359, 360)] <gc-ref-domani-etal-2000>

#par[Tamar Domani, Elliot K. Kolodner, Ethan Lewis, Erez Petrank and Dafna Sheinwald. Thread-local heaps for Java. In #link(<gc-ref-proc-ismm-2002>)[ISMM 2002], pages 76–87. doi: #link("https://doi.org/10.1145/512429.512439")[10.1145/512429.512439];.#cited(115, 116, 152, 154)] <gc-ref-domani-etal-2002>

#par[Kevin Donnelly, Joe Hallett and Assaf Kfoury. Formal semantics of weak references. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 126–137. doi: #link("https://doi.org/10.1145/1133956.1133974")[10.1145/1133956.1133974];.#cited(241,)] <gc-ref-donnelly-etal-2006>

#par[R. Kent Dybvig, Carl Bruggeman and David Eby. Guardians in a generation-based garbage collector. In #link(<gc-ref-proc-pldi-1993>)[PLDI 1993], pages 207–216. doi: #link("https://doi.org/10.1145/155090.155110")[10.1145/155090.155110];.#cited(232,)] <gc-ref-dybvig-etal-1993>

#par[ECOOP 2007, Erik Ernst, editor. #emph[21st European Conference on Object-Oriented Programming], Berlin, Germany, July 2007. Volume 4609 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/978-3-540-73589-2")[10.1007/978-3-540-73589-2];.] <gc-ref-proc-ecoop-2007>

#par[Daniel R. Edelson. Smart pointers: They’re smart, but they’re not pointers. In #emph[USENIX C++ Conference], Portland, OR, August 1992. USENIX Association.#cited(62, 78)] <gc-ref-edelson-1992>

#par[Toshio Endo, Kenjiro Taura and Akinori Yonezawa. A scalable mark-sweep garbage collector on large-scale shared-memory machines. In #emph[ACM/IEEE Conference on Supercomputing], San Jose, CA, November 1997. doi: #link("https://doi.org/10.1109/SC.1997.10059")[10.1109/SC.1997.10059];.#cited(265, 293, 296, "297@296", 300, 304, 316, 325)] <gc-ref-endo-etal-1997>

#par[A.P. Ershov. On programming of arithmetic operations. #emph[Communications of the ACM], 1(8): 3–6, August 1958. doi: #link("https://doi.org/10.1145/368892.368907")[10.1145/368892.368907];.#cited(180,)] <gc-ref-ershov-1958>

#par[Shahrooz Feizabadi and Godmar Back. Java garbage collection scheduling in utility accrual scheduling environments. In #emph[3rd International Workshop on Java Technologies for Real-time and Embedded Systems (JTRES)], San Diego, CA, 2005. #link("http://people.cs.vt.edu/~gback/papers/jtres2005-cadus.pdf");.#cited(464,)] <gc-ref-feizabadi-back-2005>

#par[Shahrooz Feizabadi and Godmar Back. Garbage collection-aware utility accrual scheduling. #emph[Real-Time Systems], 36(1–2), July 2007. doi: #link("https://doi.org/10.1007/s11241-007-9020-7")[10.1007/s11241-007-9020-7];.#cited(464,)] <gc-ref-feizabadi-back-2007>

#par[Robert R. Fenichel and Jerome C. Yochelson. A Lisp garbage collector for virtual memory computer systems. #emph[Communications of the ACM], 12(11):611–612, November 1969. doi: #link("https://doi.org/10.1145/363269.363280")[10.1145/363269.363280];.#cited(47, 48, 54, 113)] <gc-ref-fenichel-yochelson-1969>

#par[Stephen J. Fink and Feng Qian. Design, implementation and evaluation of adaptive recompilation with on-stack replacement. In #emph[1st International Symposium on Code Generation and Optimization (CGO)], San Francisco, CA, March 2003, pages 241–252. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/CGO.2003.1191549")[10.1109/CGO.2003.1191549];.#cited(201,)] <gc-ref-fink-qian-2003>

#par[David A. Fisher. Bounded workspace garbage collection in an address order preserving list processing environment. #emph[Information Processing Letters], 3(1):29–32, July 1974. doi: #link("https://doi.org/10.1016/0020-0190(74)90044-1")[10.1016/0020-0190(74)90044-1];.#cited(40,)] <gc-ref-fisher-1974>

#par[John P. Fitch and Arthur C. Norman. A note on compacting garbage collection. #emph[Computer Journal], 21(1):31–34, February 1978.#cited(46,)] <gc-ref-fitch-norman-1978>

#par[Robert Fitzgerald and David Tarditi. The case for profile-directed selection of garbage collectors. In #link(<gc-ref-proc-ismm-2000>)[ISMM 2000], pages 111–120. doi: #link("https://doi.org/10.1145/362422.362472")[10.1145/362422.362472];.#cited(6, 81, 214)] <gc-ref-fitzgerald-tarditi-2000>

#par[Christine Flood, Dave Detlefs, Nir Shavit and Catherine Zhang. Parallel garbage collection for shared memory multiprocessors. In #link(<gc-ref-proc-jvm-2001>)[JVM 2001];. #link("http://www.usenix.org/events/jvm01/flood.html");.#cited(38, 40, 264, 294, 296, 298, 299, 300, 304, 308, 315, 317, 318, 325, 326, 391)] <gc-ref-flood-etal-2001>

#par[Christine H. Flood, Roman Kennke, Andrew Dinn, Andrew Haley and Roland Westrelin. Shenandoah: An open-source concurrent compacting garbage collector for OpenJDK. In #emph[ACM International Symposium on Principles and Practice of Programming in Java], Lugano, Switzerland, August 2016, pages 13:1–13:9. ACM. doi: #link("https://doi.org/10.1145/2972206.2972210")[10.1145/2972206.2972210];.#cited(401, 403, 404)] <gc-ref-flood-etal-2016>

#par[John K. Foderaro and Richard J. Fateman. Characterization of VAX Macsyma. In #emph[1981 ACM Symposium on Symbolic and Algebraic Computation], Berkeley, CA, 1981, pages 14–19. ACM Press. doi: #link("https://doi.org/10.1145/800206.806364")[10.1145/800206.806364];.#cited(119,)] <gc-ref-foderaro-fateman-1981>

#par[John K. Foderaro, Keith Sklower, Kevin Layer #emph[et al.];. #emph[Franz Lisp Reference Manual];. Franz Inc., 1985.#cited(29,)] <gc-ref-foderaro-etal-1985>

#par[Daniel Frampton, David F. Bacon, Perry Cheng and David Grove. Generational real-time garbage collection: A three-part invention for young objects. In #link(<gc-ref-proc-ecoop-2007>)[ECOOP 2007], pages 101–125. doi: #link("https://doi.org/10.1007/978-3-540-73589-2_6")[10.1007/978-3-540-73589-2\_6];.#cited(448,)] <gc-ref-frampton-etal-2007>

#par[Keir Fraser. #emph[Practical Lock-Freedom];. PhD thesis, University of Cambridge, 2004. #link("https://www.cl.cam.ac.uk/techreports/UCAM-CL-TR-579.pdf");.#cited(421,)] <gc-ref-fraser-2004>

#par[Edward Fredkin. Trie memory. #emph[Communications of the ACM], 3(9):490–499, September 1960. doi: #link("https://doi.org/10.1145/367390.367400")[10.1145/367390.367400];.#cited(461,)] <gc-ref-fredkin-1960>

#par[Daniel P. Friedman and David S. Wise. Reference counting can manage the circular environments of mutual recursion. #emph[Information Processing Letters], 8(1):41–45, January 1979. doi: #link("https://doi.org/10.1016/0020-0190(79)90091-7")[10.1016/0020-0190(79)90091-7];.#cited(71,)] <gc-ref-friedman-wise-1979>

#par[Ben Gamari and Laura Dietz. Alligator collector: A latency-optimized garbage collector for functional programming languages. In #link(<gc-ref-proc-ismm-2020>)[ISMM 2020], pages 87–99. doi: #link("https://doi.org/10.1145/3381898.3397214")[10.1145/3381898.3397214];.#cited(480,)] <gc-ref-gamari-dietz-2020>

#par[Robin Garner, Stephen M. Blackburn and Daniel Frampton. Effective prefetch for mark-sweep garbage collection. In #link(<gc-ref-proc-ismm-2007>)[ISMM 2007], pages 43–54. doi: #link("https://doi.org/10.1145/1296907.1296915")[10.1145/1296907.1296915];.#cited(26, 28, 31)] <gc-ref-garner-etal-2007>

#par[Robin J. Garner, Stephen M. Blackburn and Daniel Frampton. A comprehensive evaluation of object scanning techniques. In #link(<gc-ref-proc-ismm-2011>)[ISMM 2011], pages 33–42. doi: #link("https://doi.org/10.1145/1993478.1993484")[10.1145/1993478.1993484];.#cited(181,)] <gc-ref-garner-etal-2011>

#par[Alex Garthwaite. #emph[Making the Trains Run On Time];. PhD thesis, University of Pennsylvania, 2005.#cited(206,)] <gc-ref-garthwaite-2005>

#par[Alex Garthwaite, Dave Dice and Derek White. Supporting per-processor local-allocation buffers using lightweight user-level preemption notification. In #link(<gc-ref-proc-vee-2005>)[VEE 2005], pages 24–34. doi: #link("https://doi.org/10.1145/1064979.1064985")[10.1145/1064979.1064985];.#cited(106, 206)] <gc-ref-garthwaite-etal-2005>

#par[Alexander T. Garthwaite, David L. Detlefs, Antonios Printezis and Y. Srinivas Ramakrishna. Method and mechanism for finding references in a card in time linear in the size of the card in a garbage-collected heap. United States Patent 7,136,887 B2, Sun Microsystems, November 2006.#cited(212,)] <gc-ref-garthwaite-etal-2006>

#par[David Gay and Bjarne Steensgaard. Fast escape analysis and stack allocation for object-based programs. In #emph[9th International Conference on Compiler Construction], Berlin, April 2000, pages 82–93. Volume 2027 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-46423-9_6")[10.1007/3-540-46423-9\_6];.#cited(155, 156)] <gc-ref-gay-steensgaard-2000>

#par[GC 1990, Eric Jul and Niels-Christian Juul, editors. #emph[OOPSLA/ECOOP Workshop on Garbage Collection in Object-Oriented Systems], Ottawa, Canada, October 1990. doi: #link("https://doi.org/10.1145/319016.319042")[10.1145/319016.319042];.] <gc-ref-proc-gc-1990>

#par[GC 1991, Paul R. Wilson and Barry Hayes, editors. #emph[OOPSLA Workshop on Garbage Collection in Object-Oriented Systems], October 1991. doi: #link("https://doi.org/10.1145/143776.143792")[10.1145/143776.143792];.] <gc-ref-proc-gc-1991>

#par[GC 1993, J. Eliot B. Moss, Paul R. Wilson and Benjamin Zorn, editors. #emph[OOPSLA Workshop on Garbage Collection in Object-Oriented Systems], October 1993.] <gc-ref-proc-gc-1993>

#par[Jerrin Shaji George, Mohit Verma, Rajesh Venkatasubramanian and Pratap Subrahmanyam. go-pmem: Native support for programming persistent memory in Go. In Ada Gavrilovska and Erez Zadok, editors,#emph[ 2020 USENIX Annual Technical Conference], July 2020, pages 859–872. USENIX Association. #link("https://www.usenix.org/conference/atc20/presentation/george");.#cited(478, 479)] <gc-ref-george-etal-2020>

#par[Andy Georges, Dries Buytaert and Lieven Eeckhout. Statistically rigorous Java performance evaluation. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Montréal, Canada, October 2007, pages 57–76. ACM SIGPLAN Notices 42(10), ACM Press. doi: #link("https://doi.org/10.1145/1297027.1297033")[10.1145/1297027.1297033];.#cited(11, 12)] <gc-ref-georges-etal-2007>

#par[Anders Gidenstam, Marina Papatriantafilou, Håkan Sundell and Philippas Tsigas. Efficient and reliable lock-free memory reclamation based on reference counting. #emph[IEEE Transactions on Parallel and Distributed Systems], 20(8), 2009. doi: #link("https://doi.org/10.1109/TPDS.2008.167")[10.1109/TPDS.2008.167];.#cited(422,)] <gc-ref-gidenstam-etal-2009>

#par[Lokesh Gidra, Gaël Thomas, Julien Sopena and Marc Shapiro. A study of the scalability of stop-the-world garbage collectors on multicores. In #emph[Proceedings of the Eighteenth International Conference on Architectural Support for Programming Languages and Operating Systems (ASPLOS)], Houston, Texas, 2013, pages 229–240. ACM Press. doi: #link("https://doi.org/10.1145/2451116.2451142")[10.1145/2451116.2451142];.#cited(314,)] <gc-ref-gidra-etal-2013>

#par[Lokesh Gidra, Gaël Thomas, Julien Sopena, Marc Shapiro and Nhan Nguyen. NumaGiC: a garbage collector for big data on big NUMA machines. In #emph[Proceedings of the Seventeenth International Conference on Architectural Support for Programming Languages and Operating Systems (ASPLOS)], Istanbul, Turkey, March 2015. doi: #link("https://doi.org/10.1145/2694344.2694361")[10.1145/2694344.2694361];.#cited(314,)] <gc-ref-gidra-etal-2015>

#par[Joseph (Yossi) Gil and Itay Maman. Micro patterns in Java code. In #link(<gc-ref-proc-oopsla-2005>)[OOPSLA 2005], pages 97–116. doi: #link("https://doi.org/10.1145/1094811.1094819")[10.1145/1094811.1094819];.#cited(138,)] <gc-ref-gil-maman-2005>

#par[O. Goh, Yann-Hang Lee, Z. Kaakani and E. Rachlin. Integrated scheduling with garbage collection for real-time embedded applications in CLI. In #emph[9th International Symposium on Object-Oriented Real-Time Distributed Computing], Gyeongju, Korea, April 2006. IEEE Press. doi: #link("https://doi.org/10.1109/ISORC.2006.41")[10.1109/ISORC.2006.41];.#cited(464,)] <gc-ref-goh-etal-2006>

#par[Benjamin Goldberg. Tag-free garbage collection for strongly typed programming languages. In #link(<gc-ref-proc-pldi-1991>)[PLDI 1991], pages 165–176. doi: #link("https://doi.org/10.1145/113445.113460")[10.1145/113445.113460];.#cited(181, 183)] <gc-ref-goldberg-1991>

#par[Benjamin Goldberg. Incremental garbage collection without tags. In #emph[European Symposium on Programming], Rennes, France, February 1992, pages 200–218. Volume 582 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-55253-7_12")[10.1007/3-540-55253-7\_12];.#cited(181,)] <gc-ref-goldberg-1992>

#par[Benjamin Goldberg and Michael Gloger. Polymorphic type reconstruction for garbage collection without tags. In #link(<gc-ref-proc-lfp-1992>)[LFP 1992], pages 53–65. doi: #link("https://doi.org/10.1145/141471.141504")[10.1145/141471.141504];.#cited(181, 183)] <gc-ref-goldberg-gloger-1992>

#par[Marcelo J.R. Gonca̧lves and Andrew W. Appel. Cache performance of fast-allocating programs. In #emph[Conference on Functional Programming and Computer Architecture], La Jolla, CA, June 1995, pages 293–305. ACM Press. doi: #link("https://doi.org/10.1145/224164.224219")[10.1145/224164.224219];.#cited(175,)] <gc-ref-goncalves-appel-1995>

#par[David Goodell, Pavan Balaji, Darius Buntinas, Gábor Dózsa, William Gropp, Sameer Kumar, Bronis R. de Supinski and Rajeev Thakur. Minimizing MPI resource contention in multithreaded multicore environments. In #emph[2010 IEEE International Conference on Cluster Computing], 2010, pages 1–8. doi: #link("https://doi.org/10.1109/CLUSTER.2010.11")[10.1109/CLUSTER.2010.11];.#cited(167,)] <gc-ref-goodell-etal-2010>

#par[James Gosling, Bill Joy, Guy Steele, Gilad Bracha and Alex Buckley. #emph[The Java Language Specification];. Addison-Wesley, Java SE 8 edition, February 2015. #link("https://docs.oracle.com/javase/specs/jls/se8/jls8.pdf");.#cited(377,)] <gc-ref-gosling-etal-2015>

#par[Eiichi Goto. Monocopy and associative algorithms in an extended LISP. Technical Report 74-03, Information Science Laboratories, Faculty of Science, University of Tokyo, 1974.#cited(180,)] <gc-ref-goto-1974>

#par[Michael Gottesman. Ownership SSA. LLVM Developers’ Meeting, 2019. #link("https://www.youtube.com/watch?v=qy3iZPHZ88o");.#cited(64,)] <gc-ref-gottesman-2019>

#par[Jim Gray and Andreas Reuter. #emph[Transaction Processing: Concepts and Techniques];. Morgan Kaufmann, 1993.#cited(473,)] <gc-ref-gray-reuter-1993>

#par[David Gries. An exercise in proving parallel programs correct. #emph[Communications of the ACM], 20(12):921–930, December 1977. doi: #link("https://doi.org/10.1145/359897.359903")[10.1145/359897.359903];.] <gc-ref-gries-1977>

#par[Paul Griffin, Witawas Srisa-An and J. Morris Chang. An energy efficient garbage collector for Java embedded devices. In #link(<gc-ref-proc-lctes-2005>)[LCTES 2005], pages 230–238. doi: #link("https://doi.org/10.1145/1070891.1065943")[10.1145/1070891.1065943];.#cited(77, 183, 466, 467)] <gc-ref-griffin-etal-2005>

#par[Dan Grossman, Greg Morrisett, Trevor Jim, Michael Hicks, Yanling Wang and James Cheney. Region-based memory management in Cyclone. In #link(<gc-ref-proc-pldi-2002>)[PLDI 2002], pages 282–293. doi: #link("https://doi.org/10.1145/512529.512563")[10.1145/512529.512563];.#cited(112,)] <gc-ref-grossman-etal-2002>

#par[Chris Grzegorczyk, Sunil Soman, Chandra Krintz and Rich Wolski. Isla Vista heap sizing: Using feedback to avoid paging. In #emph[5th International Symposium on Code Generation and Optimization (CGO)], San Jose, CA, March 2007, pages 325–340. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/CGO.2007.20")[10.1109/CGO.2007.20];.#cited(221,)] <gc-ref-grzegorczyk-etal-2007>

#par[Adrien Guatto, Sam Westrick, Ram Raghunathan, Umut Acar and Matthew Fluet. Hierarchical memory management for mutable state. In #link(<gc-ref-proc-ppopp-2018>)[PPOPP 2018], pages 81–93. doi: #link("https://doi.org/10.1145/3178487.3178494")[10.1145/3178487.3178494];.#cited(113, 153, 154)] <gc-ref-guatto-etal-2018>

#par[Jorge Guerra, Leonardo Mármol, Daniel Campello, Carlos Crespo, Raju Rangaswami and Jinpeng Wei. Software persistent memory. In #emph[2012 USENIX Annual Technical Conference], Boston, MA, June 2012, pages 319–331. USENIX Association. #link("https://www.usenix.org/conference/atc12/technical-sessions/presentation/guerra");.#cited(478,)] <gc-ref-guerra-etal-2012>

#par[Samuel Guyer and Kathryn McKinley. Finding your cronies: Static analysis for dynamic object colocation. In #link(<gc-ref-proc-oopsla-2004>)[OOPSLA 2004], pages 237–250. doi: #link("https://doi.org/10.1145/1028976.1028996")[10.1145/1028976.1028996];.#cited(116, 139, 149)] <gc-ref-guyer-mckinley-2004>

#par[B.K. Haddon and W.M. Waite. A compaction procedure for variable length storage elements. #emph[Computer Journal], 10:162–165, August 1967.#cited(46,)] <gc-ref-haddon-waite-1967>

#par[Robert H. Halstead. Implementation of Multilisp: Lisp on a multiprocessor. In #link(<gc-ref-proc-lfp-1984>)[LFP 1984], pages 9–17. doi: #link("https://doi.org/10.1145/800055.802017")[10.1145/800055.802017];.#cited(293, 310)] <gc-ref-halstead-1984>

#par[Robert H. Halstead. Multilisp: A language for concurrent symbolic computation. #emph[ACM Transactions on Programming Languages and Systems], 7(4):501–538, October 1985. doi: #link("https://doi.org/10.1145/4472.4478")[10.1145/4472.4478];.#cited(293, 368, 373, 376)] <gc-ref-halstead-1985>

#par[Lars Thomas Hansen. #emph[Older-first Garbage Collection in Practice];. PhD thesis, Northeastern University, November 2000.#cited(134, 135)] <gc-ref-hansen-2000>

#par[Lars Thomas Hansen and William D. Clinger. An experimental study of renewal-older-first garbage collection. In #emph[7th ACM SIGPLAN International Conference on Functional Programming], Pittsburgh, PA, September 2002, pages 247–258. ACM SIGPLAN Notices 37(9), ACM Press. doi: #link("https://doi.org/10.1145/581478.581502")[10.1145/581478.581502];.#cited(134,)] <gc-ref-hansen-clinger-2002>

#par[David R. Hanson. Storage management for an implementation of SNOBOL4. #emph[Software: Practice and Experience], 7(2):179–192, 1977. doi: #link("https://doi.org/10.1002/spe.4380070206")[10.1002/spe.4380070206];.#cited(45,)] <gc-ref-hanson-1977>

#par[Tim Harris and Keir Fraser. Language support for lightweight transactions. In #link(<gc-ref-proc-oopsla-2003>)[OOPSLA 2003], pages 388–402. doi: #link("https://doi.org/10.1145/949305.949340")[10.1145/949305.949340];.#cited(288,)] <gc-ref-harris-fraser-2003>

#par[Timothy Harris. Dynamic adaptive pre-tenuring. In #link(<gc-ref-proc-ismm-2000>)[ISMM 2000], pages 127–136. doi: #link("https://doi.org/10.1145/362422.362476")[10.1145/362422.362476];.#cited(138,)] <gc-ref-harris-2000>

#par[Timothy L. Harris, Keir Fraser and Ian A. Pratt. A practical multi-word compare-and-swap operation. In Dahlia Malkhi, editor,#emph[ International Conference on Distributed Computing], Toulouse, France, October 2002, pages 265–279. Volume 2508 of #emph[Lecture Notes in Computer Science];. doi: #link("https://doi.org/10.1007/3-540-36108-1_18")[10.1007/3-540-36108-1\_18];.#cited(455,)] <gc-ref-harris-etal-2002>

#par[Thomas E. Hart, Paul E. McKenney, Angela Demke Brown and Jonathan Walpole. Performance of memory reclamation for lockless synchronization. #emph[Journal of Parallel Distributed Computing], 67(12):1270–1285, 2007. doi: #link("https://doi.org/10.1016/j.jpdc.2007.04.010")[10.1016/j.jpdc.2007.04.010];.#cited(421,)] <gc-ref-hart-etal-2007>

#par[Pieter H. Hartel. #emph[Performance Analysis of Storage Management in Combinator Graph Reduction];. PhD thesis, Department of Computer Systems, University of Amsterdam, Amsterdam, 1988.#cited(77,)] <gc-ref-hartel-1988>

#par[Wessam Hassanein. Understanding and improving JVM GC work stealing at the data center scale. In #link(<gc-ref-proc-ismm-2016>)[ISMM 2016], pages 46–54. doi: #link("https://doi.org/10.1145/2926697.2926706")[10.1145/2926697.2926706];.#cited(267,)] <gc-ref-hassanein-2016>

#par[Barry Hayes. Using key object opportunism to collect old objects. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Phoenix, AZ, November 1991, pages 33–46. ACM SIGPLAN Notices 26(11), ACM Press. doi: #link("https://doi.org/10.1145/117954.117957")[10.1145/117954.117957];.#cited(25, 105, 120)] <gc-ref-hayes-1991>

#par[Barry Hayes. Finalization in the collector interface. In #link(<gc-ref-proc-iwmm-1992>)[IWMM 1992], pages 277–298. doi: #link("https://doi.org/10.1007/BFb0017196")[10.1007/BFb0017196];.#cited(233,)] <gc-ref-hayes-1992>

#par[Barry Hayes. Ephemerons: A new finalization mechanism. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Atlanta, GA, October 1997, pages 176–183. ACM SIGPLAN Notices 32(10), ACM Press. doi: #link("https://doi.org/10.1145/263698.263733")[10.1145/263698.263733];.#cited(240,)] <gc-ref-hayes-1997>

#par[Laurence Hellyer, Richard Jones and Antony L. Hosking. The locality of concurrent write barriers. In #link(<gc-ref-proc-ismm-2010>)[ISMM 2010], pages 83–92. doi: #link("https://doi.org/10.1145/1806651.1806666")[10.1145/1806651.1806666];.#cited(337, "338@337")] <gc-ref-hellyer-etal-2010>

#par[Fergus Henderson. Accurate garbage collection in an uncooperative environment. In #link(<gc-ref-proc-ismm-2002>)[ISMM 2002], pages 150–156. doi: #link("https://doi.org/10.1145/512429.512449")[10.1145/512429.512449];.#cited(182,)] <gc-ref-henderson-2002>

#par[Roger Henriksson. #emph[Scheduling Garbage Collection in Embedded Systems];. PhD thesis, Lund Institute of Technology, July 1998. #link("https://lucris.lub.lu.se/ws/portalfiles/portal/5860617/630830.pdf");.#cited(425, 434, "435@434", 436, "437@436", 438, 439, 442, 448)] <gc-ref-henriksson-1998>

#par[Maurice Herlihy and J. Eliot B Moss. Lock-free garbage collection for multiprocessors. #emph[IEEE Transactions on Parallel and Distributed Systems], 3(3):304–311, May 1992. doi: #link("https://doi.org/10.1109/71.139204")[10.1109/71.139204];.#cited(265, 372, 373, 374, 375, 376, 404)] <gc-ref-herlihy-moss-1992>

#par[Maurice Herlihy and Nir Shavit. #emph[The Art of Multiprocessor Programming];. Morgan Kaufman, April 2008.#cited("xxviii", 2, 245, 256, 259, 270, 272)] <gc-ref-herlihy-shavit-2008>

#par[Maurice Herlihy and Jeannette M. Wing. Linearizability: A correctness condition for concurrent objects. #emph[ACM Transactions on Programming Languages and Systems], 12(3): 463–492, 1990. doi: #link("https://doi.org/10.1145/78969.78972")[10.1145/78969.78972];.#cited(270,)] <gc-ref-herlihy-wing-1990>

#par[Maurice P. Herlihy and J. Eliot B. Moss. Transactional memory: Architectural support for lock-free data structures. In #emph[20th Annual ACM/IEEE International Symposium on Computer Architecture], San Diego, CA, May 1993, pages 289–300. IEEE Press. doi: #link("https://doi.org/10.1145/165123.165164")[10.1145/165123.165164];.#cited(286, 374)] <gc-ref-herlihy-moss-1993>

#par[Maurice P. Herlihy, Victor Luchangco and Mark Moir. The repeat offender problem: A mechanism for supporting dynamic-sized lock-free data structures. In #emph[16th International Symposium on Distributed Computing], Toulouse, France, October 2002, pages 339–353. Volume 2508 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-36108-1_23")[10.1007/3-540-36108-1\_23];.#cited(421,)] <gc-ref-herlihy-etal-2002>

#par[Matthew Hertz. #emph[Quantifying and Improving the Performance of Garbage Collection];. PhD thesis, University of Massachusetts, September 2006. #link("https://cse.buffalo.edu/~mhertz/thesis.pdf");.#cited(220,)] <gc-ref-hertz-2006>

#par[Matthew Hertz and Emery Berger. Quantifying the performance of garbage collection vs. explicit memory management. In #link(<gc-ref-proc-oopsla-2005>)[OOPSLA 2005], pages 313–326. doi: #link("https://doi.org/10.1145/1094811.1094836")[10.1145/1094811.1094836];.#cited(32, 59)] <gc-ref-hertz-berger-2005>

#par[Matthew Hertz, Yi Feng and Emery D. Berger. Garbage collection without paging. In Vivek Sarkar and Mary W. Hall, editors,#emph[ ACM SIGPLAN Conference on Programming Language Design and Implementation], Chicago, IL, June 2005, pages 143–153. ACM SIGPLAN Notices 40(6), ACM Press. doi: #link("https://doi.org/10.1145/1064978.1065028")[10.1145/1064978.1065028];.#cited(10, 83, 114, 116, 166, 220)] <gc-ref-hertz-etal-2005>

#par[Matthew Hertz, Jonathan Bard, Stephen Kane, Elizabeth Keudel, Tongxin Bai, Kirk Kelsey and Chen Ding. Waste not, want not — resource-based garbage collection in a shared environment. Technical Report TR–951, The University of Rochester, December 2009. doi: #link("https://hdl.handle.net/1802/8838")[1802/8838];.#cited(221, 222)] <gc-ref-hertz-etal-2009>

#par[D.S. Hirschberg. A class of dynamic memory allocation algorithms. #emph[Communications of the ACM], 16(10):615–618, October 1973. doi: #link("https://doi.org/10.1145/362375.362392")[10.1145/362375.362392];.#cited(101,)] <gc-ref-hirschberg-1973>

#par[Martin Hirzel, Amer Diwan and Matthew Hertz. Connectivity-based garbage collection. In #link(<gc-ref-proc-oopsla-2003>)[OOPSLA 2003], pages 359–373. doi: #link("https://doi.org/10.1145/949305.949337")[10.1145/949305.949337];.#cited(149, 150, 169)] <gc-ref-hirzel-etal-2003>

#par[Urs Hölzle. A fast write barrier for generational garbage collectors. In #link(<gc-ref-proc-gc-1993>)[GC 1993];. #link("https://www.cs.utexas.edu/ftp/garbage/GC93/hoelzle.ps");.#cited(209,)] <gc-ref-holzle-1993>

#par[Michihiro Horie, Hiroshi Horii, Kazunori Ogata and Tamiya Onodera. Balanced double queues for GC work-stealing on weak memory models. In #link(<gc-ref-proc-ismm-2018>)[ISMM 2018], pages 109–119. doi: #link("https://doi.org/10.1145/3210563.3210570")[10.1145/3210563.3210570];.#cited(296,)] <gc-ref-horie-etal-2018>

#par[Michihiro Horie, Kazunori Ogata, Mikio Takeuchi and Hiroshi Horii. Scaling up parallel GC work-stealing in many-core environments. In #link(<gc-ref-proc-ismm-2019>)[ISMM 2019], pages 27–40. doi: #link("https://doi.org/10.1145/3315573.3329985")[10.1145/3315573.3329985];.#cited(296,)] <gc-ref-horie-etal-2019>

#par[Morteza Hoseinzadeh and Steven Swanson. Corundum: statically-enforced persistent memory safety. In Tim Sherwood, Emery D. Berger and Christos Kozyrakis, editors, #emph[26th International Conference on Architectural Support for Programming Languages and Operating Systems], April 2021, pages 429–442. ACM Press. doi: #link("https://doi.org/10.1145/3445814")[10.1145/3445814];. ASPLOS 2021 was a virtual event.#cited(478, 479)] <gc-ref-hoseinzadeh-swanson-2021>

#par[Antony L Hosking. Portable, mostly-concurrent, mostly-copying garbage collection for multi-processors. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 40–51. doi: #link("https://doi.org/10.1145/1133956.1133963")[10.1145/1133956.1133963];.#cited(32, 370)] <gc-ref-hosking-2006>

#par[Antony L. Hosking and Jiawan Chen. PM3: An orthogonally persistent systems programming language. In #emph[International Conference on Very Large Data Bases], Edinburgh, Scotland, September 1999, pages 587–598. #link("http://www.vldb.org/conf/1999/P55.pdf");.#cited(477, 478)] <gc-ref-hosking-chen-1999>

#par[Antony L. Hosking and Richard L. Hudson. Remembered sets can also play cards. In #link(<gc-ref-proc-gc-1993>)[GC 1993];. #link("https://www.cs.utexas.edu/ftp/garbage/GC93/hosking.ps");.#cited(213,)] <gc-ref-hosking-hudson-1993>

#par[Antony L. Hosking and J. Eliot B. Moss. Object fault handling for persistent programming languages: A performance evaluation. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Washington, DC, October 1993a. ACM SIGPLAN Notices 28(10), ACM Press. doi: #link("https://doi.org/10.1145/165854.165907")[10.1145/165854.165907];.#cited(477, 478)] <gc-ref-hosking-moss-1993a>

#par[Antony L. Hosking and J. Eliot B. Moss. Protection traps and alternatives for memory management of an object-oriented language. In #emph[14th ACM SIGOPS Symposium on Operating Systems Principles], Asheville, NC, December 1993b, pages 106–119. ACM SIGOPS Operating Systems Review 27(5), ACM Press. doi: #link("https://doi.org/10.1145/168619.168628")[10.1145/168619.168628];.#cited(385, 478)] <gc-ref-hosking-moss-1993b>

#par[Antony L. Hosking, J. Eliot B. Moss and Darko Stefanović. A comparative performance evaluation of write barrier implementations. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Vancouver, Canada, October 1992, pages 92–109. ACM SIGPLAN Notices 27(10), ACM Press. doi: #link("https://doi.org/10.1145/141936.141946")[10.1145/141936.141946];.#cited(143, 144, 204, 205, 207, 208, 210, 213, 214, 217)] <gc-ref-hosking-etal-1992>

#par[Antony L. Hosking, Nathaniel Nystrom, Quintin Cutts and Kumar Brahnmath. Optimizing the read and write barrier for orthogonal persistence. In Ronald Morrison, Mick J. Jordan and Malcolm P. Atkinson, editors,#emph[ 8th International Workshop on Persistent Object Systems (August, 1998)], Tiburon, CA, 1999, pages 149–159. Advances in Persistent Object Systems, Morgan Kaufmann. #link("http://hosking.github.io/links/Hosking+1998POS.pdf");.#cited(349,)] <gc-ref-hosking-etal-1998>

#par[Xianlong Huang, Stephen M. Blackburn, Kathryn S. McKinley, J. Eliot B. Moss, Z. Wang and Perry Cheng. The garbage collection advantage: Improving program locality. In #link(<gc-ref-proc-oopsla-2004>)[OOPSLA 2004], pages 69–80. doi: #link("https://doi.org/10.1145/1028976.1028983")[10.1145/1028976.1028983];.#cited(56, 57, 180)] <gc-ref-huang-etal-2004>

#par[Richard L. Hudson. Finalization in a garbage collected world. In #link(<gc-ref-proc-gc-1991>)[GC 1991];. doi: #link("https://doi.org/10.1145/143776.143792")[10.1145/143776.143792];.#cited(233,)] <gc-ref-hudson-1991>

#par[Richard L. Hudson and Amer Diwan. Adaptive garbage collection for Modula-3 and Smalltalk. In #link(<gc-ref-proc-gc-1990>)[GC 1990];. doi: #link("https://doi.org/10.1145/319016.319042")[10.1145/319016.319042];.#cited(207,)] <gc-ref-hudson-diwan-1990>

#par[Richard L. Hudson and J. Eliot B. Moss. Sapphire: Copying GC without stopping the world. In #emph[Joint ACM-ISCOPE Conference on Java Grande], Palo Alto, CA, June 2001, pages 48–57. ACM Press. doi: #link("https://doi.org/10.1145/376656.376810")[10.1145/376656.376810];.#cited(376, 404)] <gc-ref-hudson-moss-2001>

#par[Richard L. Hudson and J. Eliot B. Moss. Sapphire: Copying garbage collection without stopping the world. #emph[Concurrency and Computation: Practice and Experience], 15(3–5): 223–261, 2003. doi: #link("https://doi.org/10.1002/cpe.712")[10.1002/cpe.712];.#cited(376, 404)] <gc-ref-hudson-moss-2003>

#par[Richard L. Hudson and J. Eliot B. Moss. Incremental collection of mature objects. In #link(<gc-ref-proc-iwmm-1992>)[IWMM 1992], pages 388–403. doi: #link("https://doi.org/10.1007/BFb0017203")[10.1007/BFb0017203];.#cited(115, 136, 143, 146, 149, 168, 214, 220)] <gc-ref-hudson-moss-1992>

#par[Richard L. Hudson, J. Eliot B. Moss, Amer Diwan and Christopher F. Weight. A language-independent garbage collector toolkit. Technical Report COINS 91-47, University of Massachusetts, September 1991. #link("https://web.cs.umass.edu/publication/docs/1991/UM-CS-1991-047.pdf");.#cited(125, 144)] <gc-ref-hudson-etal-1991>

#par[R. John M. Hughes. A semi-incremental garbage collection algorithm. #emph[Software: Practice and Experience], 12(11):1081–1082, November 1982. doi: #link("https://doi.org/10.1002/spe.4380121108")[10.1002/spe.4380121108];.#cited(28,)] <gc-ref-hughes-1982>

#par[A.H. Hunter, Chris Kennelly, Paul Turner, Darryl Gove, Tipp Moseley and Parthasarathy Ranganathan. Beyond malloc efficiency to fleet efficiency: a hugepage-aware memory allocator. In #emph[15th USENIX Symposium on Operating Systems Design and Implementation (OSDI 21)], July 2021, pages 257–273. USENIX Association. #link("https://www.usenix.org/conference/osdi21/presentation/hunter");.#cited("xxviii",)] <gc-ref-hunter-etal-2021>

#par[Ahmed Hussein, Antony L. Hosking, Mathias Payer and Christopher A. Vick. Don’t race the memory bus: Taming the GC leadfoot. In #link(<gc-ref-proc-ismm-2015>)[ISMM 2015];. doi: #link("https://doi.org/10.1145/2754169.2754182")[10.1145/2754169.2754182];. （正文引作 2015a）#cited(467,)] <gc-ref-hussein-etal-2015a>

#par[Ahmed Hussein, Mathias Payer, Antony L. Hosking and Christopher A. Vick. Impact of GC design on power and performance for Android. In #emph[ACM International Systems and Storage Conference], Haifa, Israel, May 2015b. SYSTOR. doi: #link("https://doi.org/10.1145/2757667.2757674")[10.1145/2757667.2757674];.#cited(467,)] <gc-ref-hussein-etal-2015b>

#par[Ahmed Hussein, Mathias Payer, Antony L. Hosking and Chris Vick. One process to reap them all: Garbage collection as-a-Service. In Erez Petrank, Dan Tsafrir and Martin Hirzel, editors,#emph[ Proceedings of the 13th ACM SIGPLAN/SIGOPS International Conference on Virtual Execution Environments], Xi’an, China, March 2017, pages 171–186. ACM Press. doi: #link("https://doi.org/10.1145/3050748.3050754")[10.1145/3050748.3050754];.#cited(468,)] <gc-ref-hussein-etal-2017>

#par[Akira Imai and Evan Tick. Evaluation of parallel copying garbage collection on a shared-memory multiprocessor. #emph[IEEE Transactions on Parallel and Distributed Systems], 4 (9):1030–1040, 1993. doi: #link("https://doi.org/10.1109/71.243529")[10.1109/71.243529];.#cited(310, 311, 312, 313, 326)] <gc-ref-imai-tick-1993>

#par[Mohamed Ismail and G. Edward Suh. Hardware-software co-optimization of memory management in dynamic languages. In #link(<gc-ref-proc-ismm-2018>)[ISMM 2018], pages 45–58. doi: #link("https://doi.org/10.1145/3210563.3210566")[10.1145/3210563.3210566];.#cited(469,)] <gc-ref-ismail-suh-2018>

#par[ISMM 1998, Simon L. Peyton Jones and Richard Jones, editors. #emph[1st ACM SIGPLAN International Symposium on Memory Management], Vancouver, Canada, October 1998. ACM SIGPLAN Notices 34(3), ACM Press. doi: #link("https://doi.org/10.1145/286860")[10.1145/286860];.] <gc-ref-proc-ismm-1998>

#par[ISMM 2000, Craig Chambers and Antony L. Hosking, editors. #emph[2nd ACM SIGPLAN International Symposium on Memory Management], Minneapolis, MN, October 2000. ACM SIGPLAN Notices 36(1), ACM Press. doi: #link("https://doi.org/10.1145/362422")[10.1145/362422];.] <gc-ref-proc-ismm-2000>

#par[ISMM 2002, Hans-J. Boehm and David Detlefs, editors. #emph[3rd ACM SIGPLAN International Symposium on Memory Management], Berlin, Germany, June 2002. ACM SIGPLAN Notices 38(2 supplement), ACM Press. doi: #link("https://doi.org/10.1145/512429")[10.1145/512429];.] <gc-ref-proc-ismm-2002>

#par[ISMM 2004, David F. Bacon and Amer Diwan, editors. #emph[4th ACM SIGPLAN International Symposium on Memory Management], Vancouver, Canada, October 2004. ACM Press. doi: #link("https://doi.org/10.1145/1029873")[10.1145/1029873];.] <gc-ref-proc-ismm-2004>

#par[ISMM 2006, Erez Petrank and J. Eliot B. Moss, editors. #emph[5th ACM SIGPLAN International Symposium on Memory Management], Ottawa, Canada, June 2006. ACM Press. doi: #link("https://doi.org/10.1145/1133956")[10.1145/1133956];.] <gc-ref-proc-ismm-2006>

#par[ISMM 2007, Greg Morrisett and Mooly Sagiv, editors. #emph[6th ACM SIGPLAN International Symposium on Memory Management], Montréal, Canada, October 2007. ACM Press. doi: #link("https://doi.org/10.1145/1296907")[10.1145/1296907];.] <gc-ref-proc-ismm-2007>

#par[ISMM 2008, Richard Jones and Steve Blackburn, editors. #emph[7th ACM SIGPLAN International Symposium on Memory Management], Tucson, AZ, June 2008. ACM Press. doi: #link("https://doi.org/10.1145/1375634")[10.1145/1375634];.] <gc-ref-proc-ismm-2008>

#par[ISMM 2009, Hillel Kolodner and Guy Steele, editors. #emph[8th ACM SIGPLAN International Symposium on Memory Management], Dublin, Ireland, June 2009. ACM Press. doi: #link("https://doi.org/10.1145/1542431")[10.1145/1542431];.] <gc-ref-proc-ismm-2009>

#par[ISMM 2010, Jan Vitek and Doug Lea, editors. #emph[9th ACM SIGPLAN International Symposium on Memory Management], Toronto, Canada, June 2010. ACM Press. doi: #link("https://doi.org/10.1145/1806651")[10.1145/1806651];.] <gc-ref-proc-ismm-2010>

#par[ISMM 2011, Hans Boehm and David Bacon, editors. #emph[10th ACM SIGPLAN International Symposium on Memory Management], San Jose, CA, June 2011. ACM Press. doi: #link("https://doi.org/10.1145/1993478")[10.1145/1993478];.] <gc-ref-proc-ismm-2011>

#par[ISMM 2012, Kathryn McKinley and Martin Vechev, editors. #emph[11th ACM SIGPLAN International Symposium on Memory Management], Beijing, China, June 2012. ACM Press. doi: #link("https://doi.org/10.1145/2258996")[10.1145/2258996];.] <gc-ref-proc-ismm-2012>

#par[ISMM 2013, Erez Petrank and Perry Cheng, editors. #emph[12th ACM SIGPLAN International Symposium on Memory Management], Seattle, WA, June 2013. ACM Press. doi: #link("https://doi.org/10.1145/2491894")[10.1145/2491894];.] <gc-ref-proc-ismm-2013>

#par[ISMM 2014, Samuel Z. Guyer and David Grove, editors. #emph[13th ACM SIGPLAN International Symposium on Memory Management], Edinburgh, June 2014. ACM Press. doi: #link("https://doi.org/10.1145/2602988")[10.1145/2602988];.] <gc-ref-proc-ismm-2014>

#par[ISMM 2015, Mike Bond and Tony Hosking, editors. #emph[14th ACM SIGPLAN International Symposium on Memory Management], Portland, OR, June 2015. ACM Press. doi: #link("https://doi.org/10.1145/2754169")[10.1145/2754169];.] <gc-ref-proc-ismm-2015>

#par[ISMM 2016, Zheng Zhang and Christine Flood, editors. #emph[15th ACM SIGPLAN International Symposium on Memory Management], Santa Barbara, CA, June 2016. ACM Press. doi: #link("https://doi.org/10.1145/2926697")[10.1145/2926697];.] <gc-ref-proc-ismm-2016>

#par[ISMM 2017, Christoph Kirsch and Ben Titzer, editors. #emph[16th ACM SIGPLAN International Symposium on Memory Management], Barcelona, June 2017. ACM Press. doi: #link("https://doi.org/10.1145/3092255")[10.1145/3092255];.] <gc-ref-proc-ismm-2017>

#par[ISMM 2018, Hannes Payer and Jennifer Sartor, editors. #emph[17th ACM SIGPLAN International Symposium on Memory Management], Philadelphia, June 2018. ACM Press. doi: #link("https://doi.org/10.1145/3210563")[10.1145/3210563];.] <gc-ref-proc-ismm-2018>

#par[ISMM 2019, Harry Xu and Jeremy Singer, editors. #emph[18th ACM SIGPLAN International Symposium on Memory Management], Phoenix, AZ, June 2019. ACM Press. doi: #link("https://doi.org/10.1145/3315573")[10.1145/3315573];.] <gc-ref-proc-ismm-2019>

#par[ISMM 2020, Martin Maas and Chen Ding, editors. #emph[19th ACM SIGPLAN International Symposium on Memory Management], June 2020. ACM Press. doi: #link("https://doi.org/10.1145/3381898")[10.1145/3381898];.] <gc-ref-proc-ismm-2020>

#par[ISMM 2021, Tobias Wrigstad and Zhenlin Wang, editors. #emph[20th ACM SIGPLAN International Symposium on Memory Management], June 2021. ACM Press. doi: #link("https://doi.org/10.1145/3459898")[10.1145/3459898];.] <gc-ref-proc-ismm-2021>

#par[ISMM 2022, David Chisnall and Michael Lippautz, editors. #emph[21st ACM SIGPLAN International Symposium on Memory Management], June 2022. ACM Press. doi: #link("https://doi.org/10.1145/3520263")[10.1145/3520263];.] <gc-ref-proc-ismm-2022>

#par[IWMM 1992, Yves Bekkers and Jacques Cohen, editors. #emph[International Workshop on Memory Management], St Malo, France, 17–19 September 1992. Volume 637 of #emph[Lecture Notes in Computer Science], Springer. doi: #link("https://doi.org/10.1007/BFb0017181")[10.1007/BFb0017181];.] <gc-ref-proc-iwmm-1992>

#par[IWMM 1995, Henry G. Baker, editor. #emph[International Workshop on Memory Management], Kinross, Scotland, 27–29 September 1995. Volume 986 of #emph[Lecture Notes in Computer Science], Springer. doi: #link("https://doi.org/10.1007/3-540-60368-9")[10.1007/3-540-60368-9];.] <gc-ref-proc-iwmm-1995>

#par[Balaji Iyengar, Edward Gehringer, Michael Wolf and Karthikeyan Manivannan. Scalable concurrent and parallel mark. In #link(<gc-ref-proc-ismm-2012>)[ISMM 2012], pages 61–72. doi: #link("https://doi.org/10.1145/2258996.2259006")[10.1145/2258996.2259006];. （正文引作 2012a）#cited(315, 391)] <gc-ref-iyengar-etal-2012a>

#par[Balaji Iyengar, Gil Tene, Michael Wolf and Edward Gehringer. The Collie: a wait-free compacting collector. In #link(<gc-ref-proc-ismm-2012>)[ISMM 2012], pages 85–96. doi: #link("https://doi.org/10.1145/2258996.2259009")[10.1145/2258996.2259009];. （正文引作 2012b）#cited(395, 396)] <gc-ref-iyengar-etal-2012b>

#par[Ivan Jibaja, Stephen M. Blackburn, Mohammad R. Haghighat and Kathryn S. McKinley. Deferred gratification: Engineering for high performance garbage collection from the get go. In Jeffrey Vetter, Madanlal Musuvathi and Xipeng Shen, editors,#emph[ Workshop on Memory System Performance and Correctness], San Jose, CA, June 2011. doi: #link("https://doi.org/10.1145/1988915.1988930")[10.1145/1988915.1988930];.#cited(62,)] <gc-ref-jibaja-etal-2011>

#par[Erik Johansson, Konstantinos Sagonas and Jesper Wilhelmsson. Heap architectures for concurrent languages using message passing. In #link(<gc-ref-proc-ismm-2002>)[ISMM 2002], pages 88–99. doi: #link("https://doi.org/10.1145/512429.512440")[10.1145/512429.512440];.#cited(152,)] <gc-ref-johansson-etal-2002>

#par[Mark S. Johnstone. #emph[Non-Compacting Memory Allocation and Real-Time Garbage Collection];. PhD thesis, University of Texas at Austin, December 1997. #link("https://www.cs.utexas.edu/ftp/garbage/johnstone-dissertation.ps.gz");.#cited(161,)] <gc-ref-johnstone-1997>

#par[Richard Jones and Chris Ryder. A study of Java object demographics. In #link(<gc-ref-proc-ismm-2008>)[ISMM 2008], pages 121–130. doi: #link("https://doi.org/10.1145/1375634.1375652")[10.1145/1375634.1375652];.#cited(25, 112, 119, 120)] <gc-ref-jones-ryder-2008>

#par[Richard E. Jones. #emph[Garbage Collection: Algorithms for Automatic Dynamic Memory Management];. Wiley, Chichester, July 1996. #link("http://www.cs.kent.ac.uk/people/staff/rej/gcbook/gcbook.html");. With a chapter on Distributed Garbage Collection by R. Lins.#cited("xxix", 6, 19, 32, 46, 58, 71, 84, "123@122", 125, 130, 144, "148@147", 158, "177@176")] <gc-ref-jones-1996>

#par[Richard E. Jones and Andy C. King. Collecting the garbage without blocking the traffic. Technical Report 18–04, Computing Laboratory, University of Kent, September 2004. #link("http://www.cs.kent.ac.uk/pubs/2004/1970/");. This report summarises King \[2004\].] <gc-ref-jones-king-2004>

#par[Richard E. Jones and Andy C. King. A fast analysis for thread-local garbage collection with dynamic class loading. In #emph[5th IEEE International Workshop on Source Code Analysis and Manipulation (SCAM)], Budapest, September 2005, pages 129–138. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/SCAM.2005.1")[10.1109/SCAM.2005.1];. This is a shorter version of Jones and King \[2004\].#cited(113, 115, 151, 152, 169)] <gc-ref-jones-king-2005>

#par[H.B.M. Jonkers. A fast garbage compaction algorithm. #emph[Information Processing Letters], 9(1): 26–30, July 1979. doi: #link("https://doi.org/10.1016/0020-0190(79)90103-0")[10.1016/0020-0190(79)90103-0];.#cited(36, 41, 42)] <gc-ref-jonkers-1979>

#par[Maria Jump, Stephen M. Blackburn and Kathryn S. McKinley. Dynamic object sampling for pretenuring. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 152–162. doi: #link("https://doi.org/10.1145/1029873.1029892")[10.1145/1029873.1029892];.#cited(138,)] <gc-ref-jump-etal-2004>

#par[JVM 2001. #emph[1st Java Virtual Machine Research and Technology Symposium], Monterey, CA, April 2001. USENIX Association. #link("https://www.usenix.org/legacy/event/jvm01/");.] <gc-ref-proc-jvm-2001>

#par[Ted Kaehler. Virtual memory on a narrow machine for an object-oriented language. In #link(<gc-ref-proc-oopsla-1986>)[OOPSLA 1986], pages 87–106. doi: #link("https://doi.org/10.1145/28697")[10.1145/28697];.#cited(476,)] <gc-ref-kaehler-1986>

#par[Ted Kaehler and Glenn Krasner. LOOM — large object-oriented memory for Smalltalk-80 systems. In Krasner \[1983\], pages 251–271.#cited(476,)] <gc-ref-kaehler-krasner-1983>

#par[Tomas Kalibera. Replicating real-time garbage collector for Java. In #emph[7th International Workshop on Java Technologies for Real-time and Embedded Systems (JTRES)], Madrid, Spain, September 2009, pages 100–109. ACM Press. doi: #link("https://doi.org/10.1145/1620405.1620420")[10.1145/1620405.1620420];.#cited(454,)] <gc-ref-kalibera-2009>

#par[Tomas Kalibera and Richard Jones. Handles revisited: Optimising performance and memory costs in a real-time collector. In #link(<gc-ref-proc-ismm-2011>)[ISMM 2011], pages 89–98. doi: #link("https://doi.org/10.1145/1993478.1993492")[10.1145/1993478.1993492];.#cited(195,)] <gc-ref-kalibera-jones-2011>

#par[Tomas Kalibera, Filip Pizlo, Antony L. Hosking and Jan Vitek. Scheduling hard real-time garbage collection. In #emph[30th IEEE Real-Time Systems Symposium], Washington, DC, December 2009, pages 81–92. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/RTSS.2009.40")[10.1109/RTSS.2009.40];.#cited(464,)] <gc-ref-kalibera-etal-2009>

#par[Tomas Kalibera, Filip Pizlo, Antony L. Hosking and Jan Vitek. Scheduling real-time garbage collection on uniprocessors. #emph[ACM Transactions on Computer Systems], 29(3):8:1–29, August 2011. doi: #link("https://doi.org/10.1145/2003690.2003692")[10.1145/2003690.2003692];.#cited(464,)] <gc-ref-kalibera-etal-2011>

#par[Stefan Karlsson. JDK 8272979: Generational ZGC. Technical report, OpenJDK, October 2022. #link("https://bugs.openjdk.org/browse/JDK-8272979");.#cited(399,)] <gc-ref-karlsson-2022>

#par[Roman Kennke. Shenandoah GC in JDK 13, part 1: Load reference barriers. #emph[Red Hat Developer], June 2019. #link("https://developers.redhat.com/blog/2019/06/27/shenandoah-gc-in-jdk-13-part-1-load-reference-barriers");.#cited(341,)] <gc-ref-kennke-2019>

#par[Haim Kermany and Erez Petrank. The Compressor: Concurrent, incremental and parallel compaction. In #link(<gc-ref-proc-pldi-2006>)[PLDI 2006], pages 354–363. doi: #link("https://doi.org/10.1145/1133981.1134023")[10.1145/1133981.1134023];.#cited(42, 43, 213, 318, 384, 404)] <gc-ref-kermany-petrank-2006>

#par[Hongjune Kim, Seonmyeong Bak and Jaejin Lee. Lightweight and block-level concurrent sweeping for Javascript garbage collection. In #emph[ACM SIGPLAN/SIGBED Conference on Languages, Compilers, and Tools for Embedded Systems], Edinburgh, UK, 2014, pages 155–164. ACM Press. doi: #link("https://doi.org/10.1145/2597809.2597824")[10.1145/2597809.2597824];.#cited(233,)] <gc-ref-kim-etal-2014>

#par[Taehyoun Kim and Heonshik Shin. Scheduling-aware real-time garbage collection using dual aperiodic servers. In #emph[Real-Time and Embedded Computing Systems and Applications], 2004, pages 1–17. Volume 2968 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/978-3-540-24686-2_1")[10.1007/978-3-540-24686-2\_1];.#cited(464,)] <gc-ref-kim-shin-2004>

#par[Taehyoun Kim, Naehyuck Chang, Namyun Kim and Heonshik Shin. Scheduling garbage collector for embedded real-time systems. In #emph[ACM SIGPLAN Workshop on Languages, Compilers, and Tools for Embedded Systems (LCTES)], Atlanta, GA, May 1999, pages 55–64. ACM SIGPLAN Notices 34(7), ACM Press. doi: #link("https://doi.org/10.1145/314403.314444")[10.1145/314403.314444];.#cited(464,)] <gc-ref-kim-etal-1999>

#par[Taehyoun Kim, Naehyuck Chang and Heonshik Shin. Bounding worst case garbage collection time for embedded real-time systems. In #emph[6th IEEE Real-Time Technology and Applications Symposium (RTAS)], Washington, DC, May/June 2000, pages 46–55. doi: #link("https://doi.org/10.1109/RTTAS.2000.852450")[10.1109/RTTAS.2000.852450];.#cited(464,)] <gc-ref-kim-etal-2000>

#par[Taehyoun Kim, Naehyuck Chang and Heonshik Shin. Joint scheduling of garbage collector and hard real-time tasks for embedded applications. #emph[Journal of Systems and Software], 58(3):247–260, September 2001. doi: #link("https://doi.org/10.1016/S0164-1212(01)00042-5")[10.1016/S0164-1212(01)00042-5];.#cited(464,)] <gc-ref-kim-etal-2001>

#par[Andy C. King. #emph[Removing Garbage Collector Synchronisation];. PhD thesis, Computing Laboratory, The University of Kent at Canterbury, 2004. #link("http://www.cs.kent.ac.uk/pubs/2004/1981/");.#cited(151,)] <gc-ref-king-2004>

#par[Kenneth C. Knowlton. A fast storage allocator. #emph[Communications of the ACM], 8(10):623–625, October 1965. doi: #link("https://doi.org/10.1145/365628.365655")[10.1145/365628.365655];.#cited(101,)] <gc-ref-knowlton-1965>

#par[Donald E. Knuth. #emph[The Art of Computer Programming], volume I: Fundamental Algorithms. Addison-Wesley, second edition, 1973.#cited(93, 102)] <gc-ref-knuth-1973>

#par[David G. Korn and Kiem-Phong Vo. In search of a better malloc. In #emph[USENIX Summer Conference], Portland, Oregon, 1985, pages 489–506. USENIX Association.#cited(105, 162)] <gc-ref-korn-vo-1985>

#par[Glenn Krasner, editor. #emph[Smalltalk-80: Bits of History, Words of Advice];. Addison-Wesley, 1983.] <gc-ref-krasner-1983>

#par[Nicolas Krauter, Patrick Raaf, Peter Braam, Reza Salkhordeh, Sebastian Erdweg and André Brinkmann. Persistent software transactional memory in Haskell. #emph[Proceedings of the ACM on Programming Languages], 5(ICFP):63:1–63:29, August 2021. doi: #link("https://doi.org/10.1145/3473568")[10.1145/3473568];.#cited(478, 480)] <gc-ref-krauter-etal-2021>

#par[R. Madhava Krishnan, Jaeho Kim, Ajit Mathew, Xinwei Fu, Anthony Demeri, Changwoo Min and Sudarsun Kannan. Durable transactional memory can scale with TimeStone. In James R. Larus, Luis Ceze and Karin Strauss, editors,#emph[ 25th International Conference on Architectural Support for Programming Languages and Operating Systems], Lausanne, Switzerland, March 2020, pages 335–349. ACM Press. doi: #link("https://doi.org/10.1145/3373376.3378483")[10.1145/3373376.3378483];. ASPLOS 2020 was canceled because of COVID-19.#cited(478,)] <gc-ref-krishnan-etal-2020>

#par[Tomohiro Kudoh, Hideharu Amano, Takashi Matsumoto, Kei Hiraki, Yulu Yang, Katsunobu Nishimura, Koichi Yoshimura and Yasuhito Fukushima. Hierarchical bit-map directory schemes on the RDT interconnection network for a massively parallel processor JUMP-1. In Prithviraj Banerjee, editor,#emph[ Proceedings of the 1995 International Conference on Parallel Processing, Urbana-Champain, Illinois, USA, August 14-18, 1995. Volume I: Architecture], 1995, pages 186–193. CRC Press.#cited(97,)] <gc-ref-kudoh-etal-1995>

#par[Vivek Kumar, Daniel Frampton, Stephen M. Blackburn, David Grove and Olivier Tardieu. Work-stealing without the baggage. In #link(<gc-ref-proc-oopsla-2012>)[OOPSLA 2012], page 297–314. doi: #link("https://doi.org/10.1145/2398857.2384639")[10.1145/2398857.2384639];.#cited(269,)] <gc-ref-kumar-etal-2012>

#par[Vivek Kumar, Stephen M. Blackburn and David Grove. Friendly barriers: Efficient work-stealing with return barriers. In Erez Petrank, Dan Tsafrir and Martin Hirzel, editors,#emph[ 10th ACM SIGPLAN/SIGOPS International Conference on Virtual Execution Environments], Salt Lake City, UT, March 2014. ACM Press. doi: #link("https://doi.org/10.1145/2576195.2576207")[10.1145/2576195.2576207];.#cited(198, 269)] <gc-ref-kumar-etal-2014>

#par[H.T. Kung and S.W. Song. An efficient parallel garbage collection system and its correctness proof. In #emph[IEEE Symposium on Foundations of Computer Science], Providence, Rhode Island, October 1977, pages 120–131. IEEE Press. doi: #link("https://doi.org/10.1109/SFCS.1977.5")[10.1109/SFCS.1977.5];.#cited(352, 358)] <gc-ref-kung-song-1977>

#par[Michael S. Lam, Paul R. Wilson and Thomas G. Moher. Object type directed garbage collection to improve locality. In #link(<gc-ref-proc-iwmm-1992>)[IWMM 1992], pages 404–425. doi: #link("https://doi.org/10.1007/BFb0017204")[10.1007/BFb0017204];.#cited(56, 57)] <gc-ref-lam-etal-1992>

#par[Leslie Lamport. Garbage collection with multiple processes: an exercise in parallelism. In #emph[International Conference on Parallel Processing (ICPP’76)], 1976, pages 50–54. IEEE Press.#cited(353, 354)] <gc-ref-lamport-1976>

#par[Bernard Lang and Francis Dupont. Incremental incrementally compacting garbage collection. In #emph[Symposium on Interpreters and Interpretive Techniques], St Paul, MN, June 1987, pages 253–263. ACM SIGPLAN Notices 22(7), ACM Press. doi: #link("https://doi.org/10.1145/29650.29677")[10.1145/29650.29677];.#cited(143, 157, 158, 159, 169)] <gc-ref-lang-dupont-1987>

#par[LCTES 2003. #emph[ACM SIGPLAN/SIGBED Conference on Languages, Compilers, and Tools for Embedded Systems], San Diego, CA, June 2003. ACM SIGPLAN Notices 38(7), ACM Press. doi: #link("https://doi.org/10.1145/780732")[10.1145/780732];.] <gc-ref-proc-lctes-2003>

#par[LCTES 2005. #emph[ACM SIGPLAN/SIGBED Conference on Languages, Compilers, and Tools for Embedded Systems], Chicago, IL, June 2005. ACM SIGPLAN Notices 40(7), ACM Press. doi: #link("https://doi.org/10.1145/1065910")[10.1145/1065910];.] <gc-ref-proc-lctes-2005>

#par[Dokeun Lee, Youjip Won, Yongjun Park and Seongjin Lee. Two-tier garbage collection for persistent object. In #emph[Proceedings of the 35th Annual ACM Symposium on Applied Computing], New York, NY, USA, March 2020, pages 1246–1255. ACM Press. doi: #link("https://doi.org/10.1145/3341105.3373986")[10.1145/3341105.3373986];.#cited(478,)] <gc-ref-lee-etal-2020>

#par[Ho-Fung Leung and Hing-Fung Ting. An optimal algorithm for global termination detection in shared-memory asynchronous multiprocessor systems. #emph[IEEE Transactions on Parallel and Distributed Systems], 8(5):538–543, May 1997. doi: #link("https://doi.org/10.1109/71.598280")[10.1109/71.598280];.#cited(264, 265)] <gc-ref-leung-ting-1997>

#par[Yossi Levanoni and Erez Petrank. An on-the-fly reference counting garbage collector for Java. In #link(<gc-ref-proc-oopsla-2001>)[OOPSLA 2001], pages 367–380. doi: #link("https://doi.org/10.1145/504282.504309")[10.1145/504282.504309];.#cited(167, 416)] <gc-ref-levanoni-petrank-2001>

#par[Yossi Levanoni and Erez Petrank. An on-the-fly reference counting garbage collector for Java. #emph[ACM Transactions on Programming Languages and Systems], 28(1):1–69, January 2006. doi: #link("https://doi.org/10.1145/1111596.1111597")[10.1145/1111596.1111597];.#cited(114, 416, 420)] <gc-ref-levanoni-petrank-2006>

#par[Yossi Levanoni and Erez Petrank. A scalable reference counting garbage collector. Technical Report CS–0967, Technion — Israel Institute of Technology, Haifa, Israel, November 1999.#cited(68, 360, 416)] <gc-ref-levanoni-petrank-1999>

#par[LFP 1984, Guy L. Steele, editor. #emph[ACM Conference on LISP and Functional Programming], Austin, TX, August 1984. ACM Press. doi: #link("https://doi.org/10.1145/800055")[10.1145/800055];.] <gc-ref-proc-lfp-1984>

#par[LFP 1992. #emph[ACM Conference on LISP and Functional Programming], San Francisco, CA, June 1992. ACM Press. doi: #link("https://doi.org/10.1145/141471")[10.1145/141471];.] <gc-ref-proc-lfp-1992>

#par[libpmemobj, 2022. #link("https://pmem.io/pmdk/libpmemobj");.#cited(480,)] <gc-ref-libpmemobj-2022>

#par[Per Lidén. JEP 377: ZGC: A scalable low-latency garbage collector (production). Technical report, OpenJDK, 2018. #link("http://openjdk.java.net/jeps/377");.#cited(396, 404)] <gc-ref-liden-2018>

#par[Henry Lieberman and Carl E. Hewitt. A real-time garbage collector based on the lifetimes of objects. #emph[Communications of the ACM], 26(6):419–429, June 1983. doi: #link("https://doi.org/10.1145/358141.358147")[10.1145/358141.358147];. Also report TM–184, Laboratory for Computer Science, MIT, Cambridge, MA, July 1980 and AI Lab Memo 569, 1981.#cited(109, 124)] <gc-ref-lieberman-hewitt-1983>

#par[Rafael D. Lins. Cyclic reference counting with lazy mark-scan. #emph[Information Processing Letters], 44(4):215–220, 1992. doi: #link("https://doi.org/10.1016/0020-0190(92)90088-D")[10.1016/0020-0190(92)90088-D];. Also Computing Laboratory Technical Report 75, University of Kent, July 1990.#cited(75, 76)] <gc-ref-lins-1992>

#par[Anton Lorenzen and Daan Leijen. Reference counting with frame limited reuse. In #emph[27th ACM SIGPLAN International Conference on Functional Programming], Nara, Japan, September 2022. ACM Press.#cited(62,)] <gc-ref-lorenzen-leijen-2022>

#par[Robert Lougher. JamVM, 2014. #link("http://jamvm.sourceforge.net");.#cited(480,)] <gc-ref-lougher-2014>

#par[Martin Maas, Philip Reames, Jeffrey Morlan, Krste Asanović, Anthony D. Joseph and John Kubiatowicz. GPUs as an opportunity for offloading garbage collection. In #link(<gc-ref-proc-ismm-2012>)[ISMM 2012], pages 25–36. doi: #link("https://doi.org/10.1145/2258996.2259002")[10.1145/2258996.2259002];.#cited(321, 322, 323, 324)] <gc-ref-maas-etal-2012>

#par[Boris Magnusson and Roger Henriksson. Garbage collection for control systems. In #link(<gc-ref-proc-iwmm-1995>)[IWMM 1995], pages 323–342. doi: #link("https://doi.org/10.1007/3-540-60368-9_32")[10.1007/3-540-60368-9\_32];.#cited(434,)] <gc-ref-magnusson-henriksson-1995>

#par[Jeremy Manson, William Pugh and Sarita V. Adve. The Java memory model. In #emph[32nd Annual ACM SIGPLAN Symposium on Principles of Programming Languages], Long Beach, CA, January 2005, pages 378–391. ACM SIGPLAN Notices 40(1), ACM Press. doi: #link("https://doi.org/10.1145/1040305.1040336")[10.1145/1040305.1040336];.#cited(377,)] <gc-ref-manson-etal-2005>

#par[Sebastien Marion, Richard Jones and Chris Ryder. Decrypting the Java gene pool: Predicting objects’ lifetimes with micro-patterns. In #link(<gc-ref-proc-ismm-2007>)[ISMM 2007], pages 67–78. doi: #link("https://doi.org/10.1145/1296907.1296918")[10.1145/1296907.1296918];.#cited(116, 138)] <gc-ref-marion-etal-2007>

#par[Simon Marlow and Simon L. Peyton Jones. Multicore garbage collection with local heaps. In #link(<gc-ref-proc-ismm-2011>)[ISMM 2011], pages 21–32. doi: #link("https://doi.org/10.1145/1993478")[10.1145/1993478];.#cited(113, 154)] <gc-ref-marlow-jones-2011>

#par[Simon Marlow, Alexey Rodriguez Yakushev and Simon Peyton Jones. Faster laziness using dynamic pointer tagging. In #emph[12th ACM SIGPLAN International Conference on Functional Programming], Freiburg, Germany, September 2007, pages 277–288. ACM Press. doi: #link("https://doi.org/10.1145/1291151.1291194")[10.1145/1291151.1291194];.#cited(371,)] <gc-ref-marlow-etal-2007>

#par[Simon Marlow, Tim Harris, Roshan James and Simon L. Peyton Jones. Parallel generational-copying garbage collection with a block-structured heap. In #link(<gc-ref-proc-ismm-2008>)[ISMM 2008], pages 11–20. doi: #link("https://doi.org/10.1145/1375634.1375637")[10.1145/1375634.1375637];.#cited(122, 139, 308, 312)] <gc-ref-marlow-etal-2008>

#par[Simon Marlow, Simon L. Peyton Jones and Satnam Singh. Runtime support for multicore Haskell. In #emph[14th ACM SIGPLAN International Conference on Functional Programming], Edinburgh, Scotland, September 2009, pages 65–78. ACM Press. doi: #link("https://doi.org/10.1145/1596550.1596563")[10.1145/1596550.1596563];.#cited(308, 326)] <gc-ref-marlow-etal-2009>

#par[Johannes J. Martin. An efficient garbage compaction algorithm. #emph[Communications of the ACM], 25(8):571–581, August 1982. doi: #link("https://doi.org/10.1145/358589.358625")[10.1145/358589.358625];.#cited(42,)] <gc-ref-martin-1982>

#par[A.D. Martinez, R. Wachenchauzer and Rafael D. Lins. Cyclic reference counting with local mark-scan. #emph[Information Processing Letters], 34:31–35, 1990. doi: #link("https://doi.org/10.1016/0020-0190(90)90226-N")[10.1016/0020-0190(90)90226-N];.#cited(75,)] <gc-ref-martinez-etal-1990>

#par[John McCarthy. Recursive functions of symbolic expressions and their computation by machine, Part I. #emph[Communications of the ACM], 3(4):184–195, April 1960. doi: #link("https://doi.org/10.1145/367177.367199")[10.1145/367177.367199];.#cited(2, 20, 31)] <gc-ref-mccarthy-1960>

#par[John McCarthy. History of LISP. In Richard L. Wexelblat, editor,#emph[ History of Programming Languages I], pages 173–185. ACM Press, 1978. doi: #link("https://doi.org/10.1145/800025.1198360")[10.1145/800025.1198360];.#cited("xxvii",)] <gc-ref-mccarthy-1978>

#par[Bill McCloskey, David F. Bacon, Perry Cheng and David Grove. Staccato: A parallel and concurrent real-time compacting garbage collector for multiprocessors. IBM Research Report RC24505, IBM Research, 2008. #link("https://dominoweb.draco.res.ibm.com/98391b79c5acd00b852574440055084e.html");.#cited(396, 455, 457)] <gc-ref-mccloskey-etal-2008>

#par[Phil McGachey and Antony L Hosking. Reducing generational copy reserve overhead with fallback compaction. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 17–28. doi: #link("https://doi.org/10.1145/1133956.1133960")[10.1145/1133956.1133960];.#cited(133,)] <gc-ref-mcgachey-hosking-2006>

#par[Phil McGachey, Ali-Reza Adl-Tabatabai, Richard L. Hudson, Vijay Menon, Bratin Saha and Tatiana Shpeisman. Concurrent GC leveraging transactional memory. In #emph[ACM SIGPLAN Symposium on Principles and Practice of Parallel Programming], Salt Lake City, UT, February 2008, pages 217–226. ACM Press. doi: #link("https://doi.org/10.1145/1345206.1345238")[10.1145/1345206.1345238];.#cited(286, 381)] <gc-ref-mcgachey-etal-2008>

#par[Amirsaman Memaripour and Steven Swanson. Breeze: User-level access to non-volatile main memories for legacy software. In #emph[36th IEEE International Conference on Computer Design (ICCD)], Orlando, FL, October 2018, pages 413–422. IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/ICCD.2018.00069")[10.1109/ICCD.2018.00069];. ISSN: 2576-6996.#cited(478, 479)] <gc-ref-memaripour-swanson-2018>

#par[Maged M. Michael. Hazard pointers: Safe memory reclamation for lock-free objects. #emph[IEEE Transactions on Parallel and Distributed Systems], 15(6):491–504, June 2004. doi: #link("https://doi.org/10.1109/TPDS.2004.8")[10.1109/TPDS.2004.8];.#cited(421,)] <gc-ref-michael-2004>

#par[James S. Miller and Guillermo J. Rozas. Garbage collection is fast, but a stack is faster. Technical Report AIM-1462, MIT AI Laboratory, March 1994. doi: #link("https://hdl.handle.net/1721.1/6622")[1721.1/6622];.#cited(182,)] <gc-ref-miller-rozas-1994>

#par[Man Yue Mo. Chrome in-the-wild bug analysis: CVE-2021-37975, October 2021. #link("https://securitylab.github.com/research/in_the_wild_chrome_cve_2021_37975");.#cited(241,)] <gc-ref-mo-2021>

#par[David A. Moon. Garbage collection in a large LISP system. In #link(<gc-ref-proc-lfp-1984>)[LFP 1984], pages 235–245. doi: #link("https://doi.org/10.1145/800055.802040")[10.1145/800055.802040];.#cited(54, 55, 213, 312)] <gc-ref-moon-1984>

#par[F. Lockwood Morris. A time- and space-efficient garbage compaction algorithm. #emph[Communications of the ACM], 21(8):662–5, 1978. doi: #link("https://doi.org/10.1145/359576.359583")[10.1145/359576.359583];.#cited(41, 46, 316)] <gc-ref-morris-1978>

#par[F. Lockwood Morris. On a comparison of garbage collection techniques. #emph[Communications of the ACM], 22(10):571, October 1979.#cited(41, 46)] <gc-ref-morris-1979>

#par[F. Lockwood Morris. Another compacting garbage collector. #emph[Information Processing Letters], 15(4):139–142, October 1982. doi: #link("https://doi.org/10.1016/0020-0190(82)90094-1")[10.1016/0020-0190(82)90094-1];.#cited(41, 42, 46)] <gc-ref-morris-1982>

#par[J. Eliot B. Moss. Working with persistent objects: To swizzle or not to swizzle? #emph[IEEE Transactions on Software Engineering], 18(8):657–673, August 1992. doi: #link("https://doi.org/10.1109/32.153378")[10.1109/32.153378];.#cited(219,)] <gc-ref-moss-1992>

#par[MPLR 2022, Tobias Wrigstad and Elisa Gonzalez Boix, editors. #emph[ACM SIGPLAN International Conference on Managed Programming Languages and Runtimes], Brussels, Belgium, September 2022. ACM Press.] <gc-ref-proc-mplr-2022>

#par[Todd Mytkowicz, Amer Diwan, Matthias Hauswirth and Peter F. Sweeney. Producing wrong data without doing anything obviously wrong! In Mary Lou Soffa, editor,#emph[ 14th International Conference on Architectural Support for Programming Languages and Operating Systems], Seattle, WA, March 2008, pages 265–276. ACM SIGPLAN Notices 43(3), ACM Press. doi: #link("https://doi.org/10.1145/1508244.1508275")[10.1145/1508244.1508275];.#cited(11,)] <gc-ref-mytkowicz-etal-2008>

#par[John Nagle. Re: Real-time GC (was Re: Widespread C++ competency gap). USENET comp.lang.c++, January 1995.#cited(4,)] <gc-ref-nagle-1995>

#par[Scott Nettles and James O’Toole. Real-time replication-based garbage collection. In #link(<gc-ref-proc-pldi-1993>)[PLDI 1993], pages 217–226. doi: #link("https://doi.org/10.1145/155090.155111")[10.1145/155090.155111];.#cited(372, 377, 404, 426)] <gc-ref-nettles-otoole-1993>

#par[Scott M. Nettles, James W. O’Toole, David Pierce and Nicholas Haines. Replication-based incremental copying collection. In #link(<gc-ref-proc-iwmm-1992>)[IWMM 1992], pages 357–364. doi: #link("https://doi.org/10.1007/BFb0017201")[10.1007/BFb0017201];.#cited(372, 404)] <gc-ref-nettles-etal-1992>

#par[Yang Ni, Vijay Menon, Ali-Reza Adl-Tabatabai, Antony L. Hosking, Richard L. Hudson, J. Eliot B. Moss, Bratin Saha and Tatiana Shpeisman. Open nesting in software transactional memory. In #emph[ACM SIGPLAN Symposium on Principles and Practice of Parallel Programming], San Jose, CA, March 2007, pages 68–78. ACM Press. doi: #link("https://doi.org/10.1145/1229428.1229442")[10.1145/1229428.1229442];.#cited(289,)] <gc-ref-ni-etal-2007>

#par[Ruslan Nikolaev and Binoy Ravindran. Snapshot-free, transparent, and robust memory reclamation for lock-free data structures. In #link(<gc-ref-proc-pldi-2021>)[PLDI 2021];. doi: #link("https://doi.org/10.1145/3453483.3454090")[10.1145/3453483.3454090];.#cited(422,)] <gc-ref-nikolaev-ravindran-2021>

#par[Gene Novark, Trevor Strohman and Emery D. Berger. Custom object layout for garbage-collected languages. Technical report, University of Massachusetts, 2006. #link("https://web.cs.umass.edu/publication/docs/2006/UM-CS-2006-007.pdf");. New England Programming Languages and Systems Symposium, March, 2006.#cited(57,)] <gc-ref-novark-etal-2006>

#par[Cosmin E. Oancea, Alan Mycroft and Stephen M. Watt. A new approach to parallelising tracing algorithms. In #link(<gc-ref-proc-ismm-2009>)[ISMM 2009], pages 10–19. doi: #link("https://doi.org/10.1145/1542431.1542434")[10.1145/1542431.1542434];.#cited(276, 279, "280@279", 314, 315, 326)] <gc-ref-oancea-etal-2009>

#par[Takeshi Ogasawara. NUMA-aware memory manager with dominant-thread-based copying GC. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Orlando, FL, October 2009, pages 377–390. ACM SIGPLAN Notices 44(10), ACM Press. doi: #link("https://doi.org/10.1145/1640089.1640117")[10.1145/1640089.1640117];.#cited(309,)] <gc-ref-ogasawara-2009>

#par[Hiro Onozawa, Tomoharu Ugawa and Hideya Iwasaki. Fusuma: Double-ended threaded compaction. In #link(<gc-ref-proc-ismm-2021>)[ISMM 2021];. doi: #link("https://doi.org/10.1145/3459898.3463903")[10.1145/3459898.3463903];.#cited(42,)] <gc-ref-onozawa-etal-2021>

#par[OOPSLA 1986. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Portland, OR, November 1986. ACM SIGPLAN Notices 21(11), ACM Press. doi: #link("https://doi.org/10.1145/28697")[10.1145/28697];.] <gc-ref-proc-oopsla-1986>

#par[OOPSLA 1999. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Denver, CO, October 1999. ACM SIGPLAN Notices 34(10), ACM Press. doi: #link("https://doi.org/10.1145/320384")[10.1145/320384];.] <gc-ref-proc-oopsla-1999>

#par[OOPSLA 2001. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Tampa, FL, November 2001. ACM SIGPLAN Notices 36(11), ACM Press. doi: #link("https://doi.org/10.1145/504282")[10.1145/504282];.] <gc-ref-proc-oopsla-2001>

#par[OOPSLA 2002. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Seattle, WA, November 2002. ACM SIGPLAN Notices 37(11), ACM Press. doi: #link("https://doi.org/10.1145/582419")[10.1145/582419];.] <gc-ref-proc-oopsla-2002>

#par[OOPSLA 2003. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Anaheim, CA, November 2003. ACM SIGPLAN Notices 38(11), ACM Press. doi: #link("https://doi.org/10.1145/949305")[10.1145/949305];.] <gc-ref-proc-oopsla-2003>

#par[OOPSLA 2004. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Vancouver, Canada, October 2004. ACM SIGPLAN Notices 39(10), ACM Press. doi: #link("https://doi.org/10.1145/1028976")[10.1145/1028976];.] <gc-ref-proc-oopsla-2004>

#par[OOPSLA 2005. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], San Diego, CA, October 2005. ACM SIGPLAN Notices 40(10), ACM Press. doi: #link("https://doi.org/10.1145/1094811")[10.1145/1094811];.] <gc-ref-proc-oopsla-2005>

#par[OOPSLA 2012. #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Tuscon, AZ, October 2012. ACM Press.] <gc-ref-proc-oopsla-2012>

#par[Yoav Ossia, Ori Ben-Yitzhak, Irit Goft, Elliot K. Kolodner, Victor Leikehman and Avi Owshanko. A parallel, incremental and concurrent GC for servers. In #link(<gc-ref-proc-pldi-2002>)[PLDI 2002], pages 129–140. doi: #link("https://doi.org/10.1145/512529.512546")[10.1145/512529.512546];.#cited(300, 301, 304, 312, 325)] <gc-ref-ossia-etal-2002>

#par[Yoav Ossia, Ori Ben-Yitzhak and Marc Segal. Mostly concurrent compaction for mark-sweep GC. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 25–36. doi: #link("https://doi.org/10.1145/1029873.1029877")[10.1145/1029873.1029877];.#cited(346, 385)] <gc-ref-ossia-etal-2004>

#par[Ivor P. Page and Jeff Hagins. Improving the performance of buddy systems. #emph[IEEE Transactions on Computers], C-35(5):441–447, May 1986. doi: #link("https://doi.org/10.1109/TC.1986.1676786")[10.1109/TC.1986.1676786];.#cited(101,)] <gc-ref-page-hagins-1986>

#par[Krzysztof Palacz, Jan Vitek, Grzegorz Czajkowski and Laurent Daynès. Incommunicado: efficient communication for isolates. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Seattle, WA, November 2002, pages 262–274. ACM SIGPLAN Notices 37(11), ACM Press. doi: #link("https://doi.org/10.1145/582419.582444")[10.1145/582419.582444];.#cited(113,)] <gc-ref-palacz-etal-1994>

#par[Stephen K. Park and Keith W. Miller. Random number generators: Good ones are hard to find. #emph[Communications of the ACM], 31(10):1192–1201, October 1988. doi: #link("https://doi.org/10.1145/63039.63042")[10.1145/63039.63042];.#cited(206,)] <gc-ref-park-miller-1988>

#par[Harel Paz and Erez Petrank. Using prefetching to improve reference-counting garbage collectors. In #emph[16th International Conference on Compiler Construction], Braga, Portugal, March 2007, pages 48–63. Volume 4420 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/978-3-540-71229-9_4")[10.1007/978-3-540-71229-9\_4];.#cited(69,)] <gc-ref-paz-petrank-2007>

#par[Harel Paz, David F. Bacon, Elliot K. Kolodner, Erez Petrank and V.T. Rajan. Efficient on-the-fly cycle collection. Technical Report CS–2003–10, Technion University, 2003.#cited(416,)] <gc-ref-paz-etal-2003>

#par[Harel Paz, Erez Petrank, David F. Bacon, Elliot K. Kolodner and V.T. Rajan. An efficient on-the-fly cycle collection. In #link(<gc-ref-proc-cc-2005>)[CC 2005], pages 156–171. doi: #link("https://doi.org/10.1007/978-3-540-31985-6_11")[10.1007/978-3-540-31985-6\_11];. （正文引作 2005a）#cited(416,)] <gc-ref-paz-etal-2005a>

#par[Harel Paz, Erez Petrank and Stephen M. Blackburn. Age-oriented concurrent garbage collection. In #link(<gc-ref-proc-cc-2005>)[CC 2005], pages 121–136. doi: #link("https://doi.org/10.1007/978-3-540-31985-6_9")[10.1007/978-3-540-31985-6\_9];. （正文引作 2005b）#cited(416,)] <gc-ref-paz-etal-2005b>

#par[Harel Paz, David F. Bacon, Elliot K. Kolodner, Erez Petrank and V.T. Rajan. An efficient on-the-fly cycle collection. #emph[ACM Transactions on Programming Languages and Systems], 29 (4):1–43, August 2007. doi: #link("https://doi.org/10.1145/1255450.1255453")[10.1145/1255450.1255453];.#cited(72, 416, 419, 420)] <gc-ref-paz-etal-2007>

#par[E.J.H. Pepels, M.C.J.D. van Eekelen and M.J. Plasmeijer. A cyclic reference counting algorithm and its proof. Technical Report 88–10, Computing Science Department, University of Nijmegen, 1988. #link("https://www.cs.ru.nl/~marko/research/pubs/1988/IR88-10CyclicProof-incl-fig.pdf");.#cited(71,)] <gc-ref-pepels-etal-1988>

#par[Taciano D. Perez, Marcelo V. Neves, Diego Medaglia, Pedro H.G. Monteiro and César A.F. De Rose. Orthogonal persistence in nonvolatile memory architectures: A persistent heap design and its implementation for a Java Virtual Machine. #emph[Software: Practice and Experience], 50(4):368–387, 2020. doi: #link("https://doi.org/10.1002/spe.2781")[10.1002/spe.2781];.#cited(478, 480)] <gc-ref-perez-etal-2020>

#par[James L. Peterson and Theodore A. Norman. Buddy systems. #emph[Communications of the ACM], 20(6):421–431, 1977. doi: #link("https://doi.org/10.1145/359605.359626")[10.1145/359605.359626];.#cited(101,)] <gc-ref-peterson-norman-1977>

#par[Erez Petrank and Elliot K. Kolodner. Parallel copying garbage collection using delayed allocation. #emph[Parallel Processing Letters], 14(2):271–286, June 2004. doi: #link("https://doi.org/10.1142/S0129626404001878")[10.1142/S0129626404001878];.#cited(300, 304)] <gc-ref-petrank-kolodner-2004>

#par[Erez Petrank and Dror Rawitz. The hardness of cache conscious data placement. In #emph[Twenty-ninth Annual ACM SIGPLAN Symposium on Principles of Programming Languages], Portland, OR, January 2002, pages 101–112. ACM SIGPLAN Notices 37(1), ACM Press. doi: #link("https://doi.org/10.1145/503272.503283")[10.1145/503272.503283];.#cited(54,)] <gc-ref-petrank-rawitz-2002>

#par[Pekka P. Pirinen. Barrier techniques for incremental tracing. In #link(<gc-ref-proc-ismm-1998>)[ISMM 1998], pages 20–25. doi: #link("https://doi.org/10.1145/286860.286863")[10.1145/286860.286863];.#cited(23, 337, "338@337", 340, 341)] <gc-ref-pirinen-1998>

#par[Filip Pizlo. Introducing Riptide: WebKit’s retreating wavefront concurrent garbage collector. Technical report, Apple, January 2017. #link("https://webkit.org/blog/7122/introducing-riptide-webkits-retreating-wavefront-concurrent-garbage-collector");.#cited(33, 122, 133, 242, 352)] <gc-ref-pizlo-2017>

#par[Filip Pizlo and Jan Vitek. Memory management for real-time Java: State of the art. In #emph[11th International Symposium on Object-Oriented Real-Time Distributed Computing], Orlando, FL, 2008, pages 248–254. Volume 10499 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1109/ISORC.2008.40")[10.1109/ISORC.2008.40];.#cited(425,)] <gc-ref-pizlo-vitek-2008>

#par[Filip Pizlo, Daniel Frampton, Erez Petrank and Bjarne Steensgaard. Stopless: A real-time garbage collector for multiprocessors. In #link(<gc-ref-proc-ismm-2007>)[ISMM 2007], pages 159–172. doi: #link("https://doi.org/10.1145/1296907.1296927")[10.1145/1296907.1296927];.#cited(454, 455, 460)] <gc-ref-pizlo-etal-2007>

#par[Filip Pizlo, Erez Petrank and Bjarne Steensgaard. A study of concurrent real-time garbage collectors. In #link(<gc-ref-proc-pldi-2008>)[PLDI 2008], pages 33–44. doi: #link("https://doi.org/10.1145/1379022.1375587")[10.1145/1379022.1375587];.#cited(396, 458, 459)] <gc-ref-pizlo-etal-2008>

#par[Filip Pizlo, Lukasz Ziarek, Ethan Blanton, Petr Maj and Jan Vitek. High-level programming of embedded hard real-time devices. In #emph[European Conference on Computer Systems (EuroSys)], Paris, France, April 2010a, pages 69–82. ACM Press. doi: #link("https://doi.org/10.1145/1755913.1755922")[10.1145/1755913.1755922];.#cited(464,)] <gc-ref-pizlo-etal-2010a>

#par[Filip Pizlo, Lukasz Ziarek, Petr Maj, Antony L. Hosking, Ethan Blanton and Jan Vitek. Schism: Fragmentation-tolerant real-time garbage collection. In #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Toronto, Canada, June 2010b, pages 146–159. ACM SIGPLAN Notices 45(6), ACM Press. doi: #link("https://doi.org/10.1145/1806596.1806615")[10.1145/1806596.1806615];.#cited(461, "462@461", 463, 464)] <gc-ref-pizlo-etal-2010b>

#par[PLDI 1988. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Atlanta, June 1988. ACM SIGPLAN Notices 23(7), ACM Press. doi: #link("https://doi.org/10.1145/53990")[10.1145/53990];.] <gc-ref-proc-pldi-1988>

#par[PLDI 1991. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Toronto, Canada, June 1991. ACM SIGPLAN Notices 26(6), ACM Press. doi: #link("https://doi.org/10.1145/113445")[10.1145/113445];.] <gc-ref-proc-pldi-1991>

#par[PLDI 1992. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], San Francisco, CA, June 1992. ACM SIGPLAN Notices 27(7), ACM Press. doi: #link("https://doi.org/10.1145/143095")[10.1145/143095];.] <gc-ref-proc-pldi-1992>

#par[PLDI 1993. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Albuquerque, NM, June 1993. ACM SIGPLAN Notices 28(6), ACM Press. doi: #link("https://doi.org/10.1145/155090")[10.1145/155090];.] <gc-ref-proc-pldi-1993>

#par[PLDI 1997. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Las Vegas, NV, June 1997. ACM SIGPLAN Notices 32(5), ACM Press. doi: #link("https://doi.org/10.1145/258915")[10.1145/258915];.] <gc-ref-proc-pldi-1997>

#par[PLDI 1999. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Atlanta, GA, May 1999. ACM SIGPLAN Notices 34(5), ACM Press. doi: #link("https://doi.org/10.1145/301618")[10.1145/301618];.] <gc-ref-proc-pldi-1999>

#par[PLDI 2000. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Vancouver, Canada, June 2000. ACM SIGPLAN Notices 35(5), ACM Press. doi: #link("https://doi.org/10.1145/349299")[10.1145/349299];.] <gc-ref-proc-pldi-2000>

#par[PLDI 2001. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Snowbird, UT, June 2001. ACM SIGPLAN Notices 36(5), ACM Press. doi: #link("https://doi.org/10.1145/378795")[10.1145/378795];.] <gc-ref-proc-pldi-2001>

#par[PLDI 2002. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Berlin, Germany, June 2002. ACM SIGPLAN Notices 37(5), ACM Press. doi: #link("https://doi.org/10.1145/512529")[10.1145/512529];.] <gc-ref-proc-pldi-2002>

#par[PLDI 2006, Michael I. Schwartzbach and Thomas Ball, editors. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Ottawa, Canada, June 2006. ACM SIGPLAN Notices 41(6), ACM Press. doi: #link("https://doi.org/10.1145/1133981")[10.1145/1133981];.] <gc-ref-proc-pldi-2006>

#par[PLDI 2008, Rajiv Gupta and Saman P. Amarasinghe, editors. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Tucson, AZ, June 2008. ACM SIGPLAN Notices 43(6), ACM Press. doi: #link("https://doi.org/10.1145/1375581")[10.1145/1375581];.] <gc-ref-proc-pldi-2008>

#par[PLDI 2021. #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], London, June 2021. ACM Press.] <gc-ref-proc-pldi-2021>

#par[POPL 1994. #emph[21st Annual ACM SIGPLAN Symposium on Principles of Programming Languages], Portland, OR, January 1994. ACM Press. doi: #link("https://doi.org/10.1145/174675")[10.1145/174675];.] <gc-ref-proc-popl-1994>

#par[POPL 2003. #emph[30th Annual ACM SIGPLAN Symposium on Principles of Programming Languages], New Orleans, LA, January 2003. ACM SIGPLAN Notices 38(1), ACM Press. doi: #link("https://doi.org/10.1145/604131")[10.1145/604131];.] <gc-ref-proc-popl-2003>

#par[POS 1992, Antonio Albano and Ronald Morrison, editors. #emph[5th International Workshop on Persistent Object Systems (September, 1992)], San Miniato, Italy, 1992. Workshops in Computing, Springer. doi: #link("https://doi.org/10.1007/978-1-4471-3209-7")[10.1007/978-1-4471-3209-7];.] <gc-ref-proc-pos-1992>

#par[PPOPP 2018. #emph[ACM SIGPLAN Symposium on Principles and Practice of Parallel Programming], Vienna, February 2018. ACM Press.] <gc-ref-proc-ppopp-2018>

#par[Tony Printezis. Hot-Swapping between a Mark&Sweep and a Mark&Compact Garbage Collector in a Generational Environment. In #link(<gc-ref-proc-jvm-2001>)[JVM 2001];. #link("http://www.usenix.org/events/jvm01/printezis.html");.#cited(6, 45)] <gc-ref-printezis-2001>

#par[Tony Printezis. On measuring garbage collection responsiveness. #emph[Science of Computer Programming], 62(2):164–183, October 2006. doi: #link("https://doi.org/10.1016/j.scico.2006.02.004")[10.1016/j.scico.2006.02.004];.#cited(423, 424, 464)] <gc-ref-printezis-2006>

#par[Tony Printezis and David Detlefs. A generational mostly-concurrent garbage collector. In #link(<gc-ref-proc-ismm-2000>)[ISMM 2000], pages 143–154. doi: #link("https://doi.org/10.1145/362422.362480")[10.1145/362422.362480];.#cited(26, 352, 355)] <gc-ref-printezis-detlefs-2000>

#par[Tony Printezis and Alex Garthwaite. Visualising the Train garbage collector. In #link(<gc-ref-proc-ismm-2002>)[ISMM 2002], pages 50–63. doi: #link("https://doi.org/10.1145/512429.512436")[10.1145/512429.512436];.#cited(24, 77, 149)] <gc-ref-printezis-garthwaite-2002>

#par[Tony Printezis, Malcolm P. Atkinson, Laurent Daynès, Susan Spence and Pete Bailey. The design of a new persistent object store for PJama. In #emph[2nd International Workshop on Persistence and Java (PJW2)], Half Moon Bay, CA, August 1997. #link("https://www.researchgate.net/publication/2355041_The_Design_of_a_new_Persistent_Object_Store_for_PJama/link/0deec535ea2c722cce000000/download");.#cited(477,)] <gc-ref-printezis-etal-1997>

#par[Feng Qian and Laurie Hendren. An adaptive, region-based allocator for Java. In #link(<gc-ref-proc-ismm-2002>)[ISMM 2002], pages 127–138. doi: #link("https://doi.org/10.1145/512429.512446")[10.1145/512429.512446];. Sable Technical Report 2002–1 provides a longer version.#cited(155,)] <gc-ref-qian-hendren-2002>

#par[Christian Queinnec, Barbara Beaudoing and Jean-Pierre Queille. Mark DURING sweep rather than mark THEN sweep. In Eddy Odijk, Martin Rem and Jean-Claude Syre, editors,#emph[ Parallel Architectures and Languages Europe (PARLE)], Eindhoven, The Netherlands, June 1989, pages 224–237. Volume 365 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3540512845_42")[10.1007/3540512845\_42];.#cited(354,)] <gc-ref-queinnec-etal-1989>

#par[Pedro Ramalhete and Andreia Correia. Brief announcement: Hazard eras — non-blocking memory reclamation. In #emph[29th ACM Symposium on Parallelism in Algorithms and Architectures], Washington, DC, 2017, pages 367–369. ACM Press. doi: #link("https://doi.org/10.1145/3087556.3087588")[10.1145/3087556.3087588];.#cited(422,)] <gc-ref-ramalhete-correia-2017>

#par[Alex Reinking, Ningning Xie, Leonardo de Moura and Daan Leijen. Perceus: Garbage free reference counting with reuse. In #link(<gc-ref-proc-pldi-2021>)[PLDI 2021];. doi: #link("https://doi.org/10.1145/3453483.3454032")[10.1145/3453483.3454032];.#cited(62,)] <gc-ref-reinking-etal-2021>

#par[John H. Reppy. A high-performance garbage collector for Standard ML. Technical memorandum, AT&T Bell Laboratories, Murray Hill, NJ, December 1993. #link("http://www.smlnj.org/compiler-notes/93-tr-reppy.ps");.#cited(111, 127, 207, 213)] <gc-ref-reppy-1993>

#par[Carl G. Ritson, Tomoharu Ugawa and Richard Jones. Exploring garbage collection with Haswell hardware transactional memory. In #link(<gc-ref-proc-ismm-2014>)[ISMM 2014], pages 105–115. doi: #link("https://doi.org/10.1145/2602988.2602992")[10.1145/2602988.2602992];.#cited("xxxiii", 286, 287, 382)] <gc-ref-ritson-etal-2014>

#par[Sven Gestegård Robertz and Roger Henriksson. Time-triggered garbage collection: Robust and adaptive real-time GC scheduling for embedded systems. In #link(<gc-ref-proc-lctes-2003>)[LCTES 2003], pages 93–102. doi: #link("https://doi.org/10.1145/780732.780745")[10.1145/780732.780745];.#cited(464,)] <gc-ref-robertz-henriksson-2003>

#par[J.M. Robson. An estimate of the store size necessary for dynamic storage allocation. #emph[Journal of the ACM], 18(3):416–423, July 1971. doi: #link("https://doi.org/10.1145/321650.321658")[10.1145/321650.321658];.#cited(33,)] <gc-ref-robson-1971>

#par[J.M. Robson. Bounds for some functions concerning dynamic storage allocation. #emph[Journal of the ACM], 21(3):491–499, July 1974. doi: #link("https://doi.org/10.1145/321832.321846")[10.1145/321832.321846];.#cited(33,)] <gc-ref-robson-1974>

#par[J.M. Robson. A bounded storage algorithm for copying cyclic structures. #emph[Communications of the ACM], 20(6):431–433, June 1977. doi: #link("https://doi.org/10.1145/359605.359628")[10.1145/359605.359628];.#cited(95,)] <gc-ref-robson-1977>

#par[J.M. Robson. Storage allocation is NP-hard. #emph[Information Processing Letters], 11(3):119–125, November 1980. doi: #link("https://doi.org/10.1016/0020-0190(80)90124-6")[10.1016/0020-0190(80)90124-6];.#cited(98,)] <gc-ref-robson-1980>

#par[Helena C.C.D. Rodrigues and Richard E. Jones. Cyclic distributed garbage collection with group merger. In Eric Jul, editor,#emph[ 12th European Conference on Object-Oriented Programming], Brussels, Belgium, July 1998, pages 260–284. Volume 1445 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/BFb0054095")[10.1007/BFb0054095];. Also UKC Technical report 17–97, December 1997.#cited(62,)] <gc-ref-rodrigues-jones-1998>

#par[Paul Rovner. On adding garbage collection and runtime types to a strongly-typed, statically-checked, concurrent language. Technical Report CSL–84–7, Xerox PARC, Palo Alto, CA, July 1985. #link("http://www.bitsavers.org/pdf/xerox/parc/techReports/CSL-84-7_On_Adding_Garbage_Collection_and_Runtime_Types_to_a_Strongly-Typed_Statically-Checked_Concurrent_Language.pdf");.#cited(4,)] <gc-ref-rovner-1985>

#par[Erik Ruf. Effective synchronization removal for Java. In #link(<gc-ref-proc-pldi-2000>)[PLDI 2000], pages 208–218. doi: #link("https://doi.org/10.1145/349299.349327")[10.1145/349299.349327];.#cited(151,)] <gc-ref-ruf-2000>

#par[Narendran Sachindran and Eliot Moss. MarkCopy: Fast copying GC with less space overhead. In #link(<gc-ref-proc-oopsla-2003>)[OOPSLA 2003], pages 326–343. doi: #link("https://doi.org/10.1145/949305.949335")[10.1145/949305.949335];.#cited(164, 165, 169)] <gc-ref-sachindran-moss-2003>

#par[Narendran Sachindran, J. Eliot B. Moss and Emery D. Berger. MC#super[2]: High-performance garbage collection for memory-constrained environments. In #link(<gc-ref-proc-oopsla-2004>)[OOPSLA 2004], pages 81–98. doi: #link("https://doi.org/10.1145/1028976.1028984")[10.1145/1028976.1028984];.#cited(8, 164, 169)] <gc-ref-sachindran-etal-2004>

#par[Konstantinos Sagonas and Jesper Wilhelmsson. Message analysis-guided allocation and low-pause incremental garbage collection in a concurrent language. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 1–12. doi: #link("https://doi.org/10.1145/1029873.1029875")[10.1145/1029873.1029875];.#cited(152,)] <gc-ref-sagonas-wilhelmsson-2004>

#par[Konstantinos Sagonas and Jesper Wilhelmsson. Efficient memory management for concurrent programs that use message passing. #emph[Science of Computer Programming], 62(2): 98–121, October 2006. doi: #link("https://doi.org/10.1016/j.scico.2006.02.006")[10.1016/j.scico.2006.02.006];.#cited(152,)] <gc-ref-sagonas-wilhelmsson-2006>

#par[Jon D. Salkild. Implementation and analysis of two reference counting algorithms. Master’s thesis, University College, London, 1987.#cited(71,)] <gc-ref-salkild-1987>

#par[Patrick M. Sansom and Simon L. Peyton Jones. Generational garbage collection for Haskell. In John Hughes, editor,#emph[ Conference on Functional Programming and Computer Architecture], Copenhagen, Denmark, June 1993, pages 106–116. ACM Press. doi: #link("https://doi.org/10.1145/165180.165195")[10.1145/165180.165195];.#cited(119,)] <gc-ref-sansom-jones-1993>

#par[Kunal Sareen and Stephen M. Blackburn. Better understanding the costs and benefits of automatic memory management. In #link(<gc-ref-proc-mplr-2022>)[MPLR 2022];.#cited(10, 32, 83)] <gc-ref-sareen-blackburn-2022>

#par[Jennifer B. Sartor and Lieven Eeckhout. Exploring multi-threaded Java application performance on multicore hardware. In #link(<gc-ref-proc-oopsla-2012>)[OOPSLA 2012], pages 281–296. doi: #link("https://doi.org/10.1145/2384616.2384638")[10.1145/2384616.2384638];.#cited(468,)] <gc-ref-sartor-eeckhout-2012>

#par[Jennifer B. Sartor, Wim Heirman, Stephen M. Blackburn, Lieven Eeckhout and Kathryn S. McKinley. Cooperative cache scrubbing. In #emph[Proceedings of the 23rd International Conference on Parallel Architectures and Compilation (PACT’14)], 2014, pages 15–26. ACM Press. doi: #link("https://doi.org/10.1145/2628071.2628083")[10.1145/2628071.2628083];.#cited(469,)] <gc-ref-sartor-etal-2014>

#par[Robert A. Saunders. The LISP system for the Q–32 computer. In E.C. Berkeley and Daniel G. Bobrow, editors,#emph[ The Programming Language LISP: Its Operation and Applications], Cambridge, MA, 1974, pages 220–231. Information International, Inc. #link("http://www.softwarepreservation.org/projects/LISP/book/III_LispBook_Apr66.pdf");.#cited(36,)] <gc-ref-saunders-1974>

#par[Martin Schoeberl. Scheduling of hard real-time garbage collection. #emph[Real-Time Systems], 45 (3):176–213, 2010. doi: #link("https://doi.org/10.1007/s11241-010-9095-4")[10.1007/s11241-010-9095-4];.#cited(464,)] <gc-ref-schoeberl-2010>

#par[Jacob Seligmann and Steffen Grarup. Incremental mature garbage collection using the Train Algorithm. In Oscar Nierstrasz, editor,#emph[ 9th European Conference on Object-Oriented Programming], Aarhus, Denmark, August 1995, pages 235–252. Volume 952 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/3-540-49538-X_12")[10.1007/3-540-49538-X\_12];.#cited(149,)] <gc-ref-seligmann-grarup-1995>

#par[Rifat Shahriyar. #emph[High Performance Reference Counting and Conservative Garbage Collection];. PhD thesis, Australian National University, April 2015. #link("https://openresearch-repository.anu.edu.au/handle/1885/99879");. Code at #link("https://github.com/rifatshahriyar/JikesRVM-3.1.4");.#cited(178,)] <gc-ref-shahriyar-2015>

#par[Rifat Shahriyar, Stephen M. Blackburn and Daniel Frampton. Down for the count? Getting reference counting back in the ring. In #link(<gc-ref-proc-ismm-2012>)[ISMM 2012], pages 73–84. doi: #link("https://doi.org/10.1145/2258996.2259008")[10.1145/2258996.2259008];.#cited(79, 406)] <gc-ref-shahriyar-etal-2012>

#par[Rifat Shahriyar, Stephen Michael Blackburn, Xi Yang and Kathryn S. McKinley. Taking off the gloves with reference counting Immix. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Indianapolis, IN, October 2013, pages 93–110. ACM Press. doi: #link("https://doi.org/10.1145/2509136.2509527")[10.1145/2509136.2509527];.#cited(65, 405, 407)] <gc-ref-shahriyar-etal-2013>

#par[Rifat Shahriyar, Stephen M. Blackburn and Kathryn S. McKinley. Fast conservative garbage collection. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Portland, OR, October 2014, pages 121–139. ACM Press. doi: #link("https://doi.org/10.1145/2660193.2660198")[10.1145/2660193.2660198];.#cited(178,)] <gc-ref-shahriyar-etal-2014>

#par[Robert A. Shaw. #emph[Empirical Analysis of a Lisp System];. PhD thesis, Stanford University, 1988. Technical Report CSL-TR-88-351.#cited(122, 125, 203, 213)] <gc-ref-shaw-1988>

#par[Premkishore Shivakumar and Norman P. Jouppi. CACTI 3.0: An integrated cache timing, power, and area model. Technical Report 2001/2, Compaq Western Research Laboratory, August 2001. #link("https://www.hpl.hp.com/research/cacti/cacti3.pdf");.#cited(466,)] <gc-ref-shivakumar-jouppi-2001>

#par[Yefim Shuf, Manish Gupta, Hubertus Franke, Andrew Appel and Jaswinder Pal Singh. Creating and preserving locality of Java applications at allocation and garbage collection times. In #link(<gc-ref-proc-oopsla-2002>)[OOPSLA 2002], pages 13–25. doi: #link("https://doi.org/10.1145/582419.582422")[10.1145/582419.582422];.#cited(57,)] <gc-ref-shuf-etal-2002>

#par[Thomas Shull, Jian Huang and Josep Torrellas. AutoPersist: an easy-to-use Java NVM framework based on reachability. In #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], Phoeniz, AZ, June 2019a, pages 316–332. ACM Press. doi: #link("https://doi.org/10.1145/3314221.3314608")[10.1145/3314221.3314608];.#cited(478, 480)] <gc-ref-shull-etal-2019a>

#par[Thomas Shull, Jian Huang and Josep Torrellas. QuickCheck: using speculation to reduce the overhead of checks in NVM frameworks. In Jennifer B. Sartor, Mayur Naik and Chris Rossbach, editors,#emph[ Proceedings of the 15th ACM SIGPLAN/SIGOPS International Conference on Virtual Execution Environments], Providence, RI, USA, April 2019b, pages 137–151. ACM Press. doi: #link("https://doi.org/10.1145/3313808.3313822")[10.1145/3313808.3313822];.#cited(480,)] <gc-ref-shull-etal-2019b>

#par[Fridtjof Siebert. Eliminating external fragmentation in a non-moving garbage collector for Java. In #emph[Compilers, Architecture, and Synthesis for Embedded Systems (CASES)], San Jose, CA, November 2000, pages 9–17. ACM Press. doi: #link("https://doi.org/10.1145/354880.354883")[10.1145/354880.354883];.#cited(433, 461, 463)] <gc-ref-siebert-2000>

#par[Fridtjof Siebert. Limits of parallel marking collection. In #link(<gc-ref-proc-ismm-2008>)[ISMM 2008], pages 21–29. doi: #link("https://doi.org/10.1145/1375634.1375638")[10.1145/1375634.1375638];.#cited(292, 293, 324)] <gc-ref-siebert-2008>

#par[Fridtjof Siebert. Concurrent, parallel, real-time garbage-collection. In #link(<gc-ref-proc-ismm-2010>)[ISMM 2010], pages 11–20. doi: #link("https://doi.org/10.1145/1806651.1806654")[10.1145/1806651.1806654];.#cited(296, 298, 299, 326, 433, 461)] <gc-ref-siebert-2010>

#par[Fridtjof Siebert. Guaranteeing non-disruptiveness and real-time deadlines in an incremental garbage collector. In #link(<gc-ref-proc-ismm-1998>)[ISMM 1998], pages 130–137. doi: #link("https://doi.org/10.1145/286860.286874")[10.1145/286860.286874];.#cited(433, 461)] <gc-ref-siebert-1998>

#par[Fridtjof Siebert. Hard real-time garbage collection in the Jamaica Virtual Machine. In #emph[6th International Workshop on Real-Time Computing Systems and Applications (RTCSA)], Hong Kong, 1999, pages 96–102. IEEE Press, IEEE Computer Society Press. doi: #link("https://doi.org/10.1109/RTCSA.1999.811198")[10.1109/RTCSA.1999.811198];.#cited(193,)] <gc-ref-siebert-1999>

#par[David Siegwart and Martin Hirzel. Improving locality with parallel hierarchical copying GC. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 52–63. doi: #link("https://doi.org/10.1145/1133956.1133964")[10.1145/1133956.1133964];.#cited(56, 312, 313, 326)] <gc-ref-siegwart-hirzel-2006>

#par[Jeremy Singer, Gavin Brown, Mikel Lujan and Ian Watson. Towards intelligent analysis techniques for object pretenuring. In #emph[ACM International Symposium on Principles and Practice of Programming in Java], Lisbon, Portugal, September 2007a, pages 203–208. Volume 272 of #emph[ACM International Conference Proceeding Series];. doi: #link("https://doi.org/10.1145/1294325.1294353")[10.1145/1294325.1294353];.#cited(84,)] <gc-ref-singer-etal-2007a>

#par[Jeremy Singer, Gavin Brown, Ian Watson and John Cavazos. Intelligent selection of application-specific garbage collectors. In #link(<gc-ref-proc-ismm-2007>)[ISMM 2007], pages 91–102. doi: #link("https://doi.org/10.1145/1296907.1296920")[10.1145/1296907.1296920];. （正文引作 2007b）#cited(6,)] <gc-ref-singer-etal-2007b>

#par[Vivek Singhal, Sheetal V. Kakkad and Paul R. Wilson. Texas: an efficient, portable persistent store. In #link(<gc-ref-proc-pos-1992>)[POS 1992], pages 11–33. doi: #link("https://doi.org/10.1007/978-1-4471-3209-7")[10.1007/978-1-4471-3209-7];.#cited(219, 477)] <gc-ref-singhal-etal-1992>

#par[KC Sivaramakrishnan, Lukasz Ziarek and Suresh Jagannathan. Eliminating read barriers through procrastination and cleanliness. In #link(<gc-ref-proc-ismm-2012>)[ISMM 2012], pages 49–60. doi: #link("https://doi.org/10.1145/2258996.2259005")[10.1145/2258996.2259005];.#cited(344,)] <gc-ref-sivaramakrishnan-etal-2012>

#par[Daniel Dominic Sleator and Robert Endre Tarjan. Self-adjusting binary search trees. #emph[Journal of the ACM], 32(3):652–686, July 1985. doi: #link("https://doi.org/10.1145/3828.3835")[10.1145/3828.3835];.#cited(95,)] <gc-ref-sleator-tarjan-1985>

#par[Patrick Sobalvarro. A lifetime-based garbage collector for Lisp systems on general-purpose computers. Bachelor of Science thesis AITR-1417, MIT AI Lab, February 1988. doi: #link("https://hdl.handle.net/1721.1/6795")[1721.1/6795];.#cited(208,)] <gc-ref-sobalvarro-1988>

#par[Sunil Soman and Chandra Krintz. Efficient and general on-stack replacement for aggressive program specialization. In #emph[International Conference on Software Engineering Research and Practice (SERP) & Conference on Programming Languages and Compilers, Volume 2], Las Vegas, NV, June 2006, pages 925–932. CSREA Press. #link("https://www.cs.ucsb.edu/~ckrintz/papers/osr.pdf");.#cited(201,)] <gc-ref-soman-krintz-2006>

#par[Sunil Soman, Chandra Krintz and David Bacon. Dynamic selection of application-specific garbage collectors. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 49–60. doi: #link("https://doi.org/10.1145/1029873.1029880")[10.1145/1029873.1029880];.#cited(6, 45, 84)] <gc-ref-soman-etal-2004>

#par[Sunil Soman, Laurent Daynès and Chandra Krintz. Task-aware garbage collection in a multi-tasking virtual machine. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 64–73. doi: #link("https://doi.org/10.1145/1133956.1133965")[10.1145/1133956.1133965];.#cited(113,)] <gc-ref-soman-etal-2006>

#par[Sunil Soman, Chandra Krintz and Laurent Daynès. MTM#super[2]: Scalable memory management for multi-tasking managed runtime environments. In Jan Vitek, editor, #emph[22nd European Conference on Object-Oriented Programming], Paphos, Cyprus, July 2008, pages 335–361. Volume 5142 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/978-3-540-70592-5_15")[10.1007/978-3-540-70592-5\_15];.#cited(113,)] <gc-ref-soman-etal-2008>

#par[Daniel Spoonhower, Guy Blelloch and Robert Harper. Using page residency to balance tradeoffs in tracing garbage collection. In #link(<gc-ref-proc-vee-2005>)[VEE 2005], pages 57–67. doi: #link("https://doi.org/10.1145/1064979.1064989")[10.1145/1064979.1064989];.#cited(157, 158, 162)] <gc-ref-spoonhower-etal-2005>

#par[James W. Stamos. Static grouping of small objects to enhance performance of a paged virtual memory. #emph[ACM Transactions on Computer Systems], 2(2):155–180, May 1984. doi: #link("https://doi.org/10.1145/190.194")[10.1145/190.194];.#cited(54,)] <gc-ref-stamos-1984>

#par[James William Stamos. A large object-oriented virtual memory: Grouping strategies, measurements, and performance. Master’s thesis, Department of Electrical Engineering and Computer Science, Massachusetts Institute of Technology, April 1982. doi: #link("https://hdl.handle.net/1721.1/15807")[1721.1/15807];.#cited(54,)] <gc-ref-stamos-1982>

#par[Thomas A. Standish. #emph[Data Structure Techniques];. Addison-Wesley, 1980.#cited(91, 95)] <gc-ref-standish-1980>

#par[Guy L. Steele. Multiprocessing compactifying garbage collection. #emph[Communications of the ACM], 18(9):495–508, September 1975. doi: #link("https://doi.org/10.1145/361002.361005")[10.1145/361002.361005];.#cited(245, "338@337", 339, 359)] <gc-ref-steele-1975>

#par[Guy L. Steele. Corrigendum: Multiprocessing compactifying garbage collection. #emph[Communications of the ACM], 19(6):354, June 1976. doi: #link("https://doi.org/10.1145/360238.360247")[10.1145/360238.360247];.#cited(165, "338@337", 339, 340, 342, 343, 349, 352, 364)] <gc-ref-steele-1976>

#par[Peter Steenkiste. #emph[Lisp on a Reduced-Instruction-Set Processor: Characterization and Optimization];. PhD thesis, Stanford University, March 1987. Available as Technical Report CSL-TR-87-324.#cited(29,)] <gc-ref-steenkiste-1987>

#par[Peter Steenkiste. The impact of code density on instruction cache performance. In #emph[16th Annual ACM/IEEE International Symposium on Computer Architecture], Jerusalem, Israel, May 1989, pages 252–259. IEEE Press. doi: #link("https://doi.org/10.1145/74925.74954")[10.1145/74925.74954];.#cited(84,)] <gc-ref-steenkiste-1989>

#par[Peter Steenkiste and John Hennessy. Lisp on a reduced-instruction-set processor: Characterization and optimization. #emph[IEEE Computer], 21(7):34–45, July 1988. doi: #link("https://doi.org/10.1109/2.67")[10.1109/2.67];.#cited(29,)] <gc-ref-steenkiste-hennessy-1988>

#par[Bjarne Steensgaard. Thread-specific heaps for multi-threaded programs. In #link(<gc-ref-proc-ismm-2000>)[ISMM 2000], pages 18–24. doi: #link("https://doi.org/10.1145/362422.362432")[10.1145/362422.362432];.#cited(113, 151, 152, 169)] <gc-ref-steensgaard-2000>

#par[Darko Stefanović. #emph[Properties of Age-Based Automatic Memory Reclamation Algorithms];. PhD thesis, University of Massachusetts, 1999.#cited(135, 167)] <gc-ref-stefanovic-1999>

#par[Darko Stefanović and J. Eliot B. Moss. Characterisation of object behaviour in Standard ML of New Jersey. In #emph[ACM Conference on LISP and Functional Programming], Orlando, FL, June 1994, pages 43–54. ACM Press. doi: #link("https://doi.org/10.1145/182409.182428")[10.1145/182409.182428];.#cited(119,)] <gc-ref-stefanovic-moss-1994>

#par[Darko Stefanović, Kathryn S. McKinley and J. Eliot B. Moss. Age-based garbage collection. In #link(<gc-ref-proc-oopsla-1999>)[OOPSLA 1999], pages 370–381. doi: #link("https://doi.org/10.1145/320384.320425")[10.1145/320384.320425];.#cited(135,)] <gc-ref-stefanovic-etal-1999>

#par[Darko Stefanović, Matthew Hertz, Stephen Blackburn, Kathryn McKinley and J. Eliot Moss. Older-first garbage collection in practice: Evaluation in a Java virtual machine. In #emph[Workshop on Memory System Performance], Berlin, Germany, June 2002, pages 25–36. ACM SIGPLAN Notices 38(2 supplement), ACM Press. doi: #link("https://doi.org/10.1145/773146.773042")[10.1145/773146.773042];.#cited(136,)] <gc-ref-stefanovic-etal-2002>

#par[V. Stenning. On-the-fly garbage collection. Unpublished notes, cited by Gries \[1977\], 1976.#cited(339,)] <gc-ref-stenning-1976>

#par[C.J. Stephenson. New methods of dynamic storage allocation (fast fits). In #emph[9th ACM SIGOPS Symposium on Operating Systems Principles], Bretton Woods, NH, October 1983, pages 30–32. ACM SIGOPS Operating Systems Review 17(5), ACM Press. doi: #link("https://doi.org/10.1145/800217.806613")[10.1145/800217.806613];.#cited(95,)] <gc-ref-stephenson-1983>

#par[James M. Stichnoth, Guei-Yuan Lueh and Michal Cierniak. Support for garbage collection at every instruction in a Java compiler. In #link(<gc-ref-proc-pldi-1999>)[PLDI 1999], pages 118–127. doi: #link("https://doi.org/10.1145/301618.301652")[10.1145/301618.301652];.#cited(190, 191, 192, 199)] <gc-ref-stichnoth-etal-1999>

#par[Isabella Stilkerich, Michael Strotz, Christoph Erhardt and Michael Stilkerich. RT-LAGC: Fragmentation-tolerant real-time memory management revisited. In #emph[12th International Workshop on Java Technologies for Real-time and Embedded Systems (JTRES)], Niagara Falls, NY, October 2014. ACM Press. doi: #link("https://doi.org/10.1145/2661020.2661031")[10.1145/2661020.2661031];.#cited(461,)] <gc-ref-stilkerich-etal-2014>

#par[Will R. Stoye, T.J.W. Clarke and Arthur C. Norman. Some practical methods for rapid combinator reduction. In #link(<gc-ref-proc-lfp-1984>)[LFP 1984], pages 159–166. doi: #link("https://doi.org/10.1145/800055.802032")[10.1145/800055.802032];.#cited(77,)] <gc-ref-stoye-etal-1984>

#par[Robert Strandh. An improvement to sliding garbage collection. In #emph[Proceedings of ILC 2014 on 8th International Lisp Conference], Montreal, QC, Canada, 2014, page 97–102. ACM Press. doi: #link("https://doi.org/10.1145/2635648.2635655")[10.1145/2635648.2635655];.#cited(46,)] <gc-ref-strandh-2014>

#par[A. Straw, F. Mellender and S. Riegel. Object management in a persistent Smalltalk system. #emph[Software: Practice and Experience], 19(8):719–737, 1989.#cited(477,)] <gc-ref-straw-etal-1989>

#par[Sun Microsystems. #emph[Memory Management in the Java HotSpot Virtual Machine], April 2006. #link("http://www.oracle.com/technetwork/java/javase/memorymanagement-whitepaper-150215.pdf");. Technical White Paper.#cited(46,)] <gc-ref-sun-2006>

#par[Herb Sutter. The free lunch is over: A fundamental turn toward concurrency in software. #emph[Dr. Dobb’s Journal], 30(3), March 2005. #link("http://www.drdobbs.com/web-development/a-fundamental-turn-toward-concurrency-in/184405990");.#cited(291,)] <gc-ref-sutter-2005>

#par[M. Swanson. An improved portable copying garbage collector. OPnote 86–03, University of Utah, February 1986.#cited(203,)] <gc-ref-swanson-1986>

#par[M. Tadman. Fast-fit: A new hierarchical dynamic storage allocation technique. Master’s thesis, University of California, Irvine, 1978.#cited(95,)] <gc-ref-tadman-1978>

#par[David Tarditi. Compact garbage collection tables. In #link(<gc-ref-proc-ismm-2000>)[ISMM 2000], pages 50–58. doi: #link("https://doi.org/10.1145/362422.362437")[10.1145/362422.362437];.#cited(190, 191, 192, 193)] <gc-ref-tarditi-2000>

#par[Gil Tene, Balaji Iyengar and Michael Wolf. C4: The continuously concurrent compacting collector. In #link(<gc-ref-proc-ismm-2011>)[ISMM 2011], pages 79–88. doi: #link("https://doi.org/10.1145/1993478.1993491")[10.1145/1993478.1993491];.#cited(341, 342, 386, 395)] <gc-ref-tene-etal-2011>

#par[S.P. Thomas, W.T. Charnell, S. Darnell, B.A.A. Dias, P.J. Guthrie, J.P. Kramskoy, J.J. Sexton, M.J. Wynn, K. Rautenbach and W. Plummer. Low-contention grey object sets for concurrent, marking garbage collection. United States Patent 6925637, 1998.#cited(301, 325)] <gc-ref-thomas-etal-1998>

#par[Stephen P. Thomas. #emph[The Pragmatics of Closure Reduction];. PhD thesis, The Computing Laboratory, University of Kent at Canterbury, October 1993.#cited(181,)] <gc-ref-thomas-1993>

#par[Stephen P. Thomas. Having your cake and eating it: Recursive depth-first copying garbage collection with no extra stack. Personal communication, May 1995a.#cited(181,)] <gc-ref-thomas-1995a>

#par[Stephen P. Thomas. Garbage collection in shared-environment closure reducers: Space-efficient depth first copying using a tailored approach. #emph[Information Processing Letters], 56(1):1–7, October 1995b. doi: #link("https://doi.org/10.1016/0020-0190(95)00131-U")[10.1016/0020-0190(95)00131-U];.#cited(181,)] <gc-ref-thomas-1995b>

#par[Stephen P. Thomas and Richard E. Jones. Garbage collection for shared environment closure reducers. Technical Report 31–94, University of Kent and University of Nottingham, December 1994. #link("http://www.cs.kent.ac.uk/pubs/1994/147/");.#cited(181, 201)] <gc-ref-thomas-jones-1994>

#par[Mads Tofte and Jean-Pierre Talpin. Implementation of the typed call-by-value #emph[λ];-calculus using a stack of regions. In #link(<gc-ref-proc-popl-1994>)[POPL 1994], pages 188–201. doi: #link("https://doi.org/10.1145/174675.177855")[10.1145/174675.177855];.#cited("xxx", 112)] <gc-ref-tofte-talpin-1994>

#par[Mads Tofte, Lars Birkedal, Martin Elsman and Niels Hallenberg. A retrospective on region-based memory management. #emph[Higher-Order and Symbolic Computation], 17(3): 245–265, September 2004. doi: #link("https://doi.org/10.1023/B:LISP.0000029446.78563.a4")[10.1023/B:LISP.0000029446.78563.a4];.#cited(156, 169)] <gc-ref-tofte-etal-2004>

#par[David A. Turner. A new implementation technique for applicative languages. #emph[Software: Practice and Experience], 9:31–49, January 1979. doi: #link("https://doi.org/10.1002/spe.4380090105")[10.1002/spe.4380090105];.#cited(71,)] <gc-ref-turner-1979>

#par[Katsuhiro Ueno, Atsushi Ohori and Toshiaki Otomo. An efficient non-moving garbage collector for functional languages. In #emph[16th ACM SIGPLAN International Conference on Functional Programming], Tokyo, Japan, September 2011, pages 196–208. ACM Press. doi: #link("https://doi.org/10.1145/2034773.2034802")[10.1145/2034773.2034802];.#cited(97,)] <gc-ref-ueno-etal-2011>

#par[Tomoharu Ugawa, Richard Jones and Carl G. Ritson. Reference object processing in on-the-fly garbage collection. In #link(<gc-ref-proc-ismm-2014>)[ISMM 2014], pages 59–69. doi: #link("https://doi.org/10.1145/2602988.2602991")[10.1145/2602988.2602991];.#cited("xxxiii", 237, 239)] <gc-ref-ugawa-etal-2014>

#par[Tomoharu Ugawa, Tatsuya Abe and Toshiyuki Maeda. Model checking copy phases of concurrent copying garbage collection with various memory models. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Vancouver, October 2017, page 26. ACM Press. doi: #link("https://doi.org/10.1145/3133877")[10.1145/3133877];.#cited(83,)] <gc-ref-ugawa-etal-2017>

#par[Tomoharu Ugawa, Carl G. Ritson and Richard E. Jones. Transactional Sapphire: Lessons in high-performance, on-the-fly garbage collection. #emph[ACM Transactions on Programming Languages and Systems], 40(4):15:1–15:56, December 2018. doi: #link("https://doi.org/10.1145/3226225")[10.1145/3226225];.#cited("xxxiii", 83, 287, 345, 358, 376, 382, 404)] <gc-ref-ugawa-etal-2018>

#par[Tomoharu Ugawa, Stefan Marr and Richard E. Jones. Profile guided offline optimization of hidden class graphs for JavaScript VMs in embedded systems. In #emph[Proceedings of the 14th ACM SIGPLAN International Workshop on Virtual Machines and Intermediate Languages], 2022, page 11. ACM Press. doi: #link("https://doi.org/10.1145/3563838.3567678")[10.1145/3563838.3567678];.#cited(242,)] <gc-ref-ugawa-etal-2022>

#par[David M. Ungar. Generation scavenging: A non-disruptive high performance storage reclamation algorithm. In #emph[ACM/SIGSOFT/SIGPLAN Software Engineering Symposium on Practical Software Development Environments], Pittsburgh, PA, April 1984, pages 157–167. ACM SIGPLAN Notices 19(5), ACM Press. doi: #link("https://doi.org/10.1145/800020.808261")[10.1145/800020.808261];.#cited(67, 68, 109, 112, 122, 126, 136)] <gc-ref-ungar-1984>

#par[David M. Ungar. #emph[The Design and Evaluation of a High Performance Smalltalk System];. ACM distinguished dissertation 1986. MIT Press, 1986.#cited(119,)] <gc-ref-ungar-1986>

#par[David M. Ungar and Frank Jackson. Tenuring policies for generation-based storage reclamation. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], San Diego, CA, November 1988, pages 1–17. ACM SIGPLAN Notices 23(11), ACM Press. doi: #link("https://doi.org/10.1145/62083.62085")[10.1145/62083.62085];.#cited(120, 122, 127, 129, 143, 144, 146)] <gc-ref-ungar-jackson-1988>

#par[David M. Ungar and Frank Jackson. An adaptive tenuring policy for generation scavengers. #emph[ACM Transactions on Programming Languages and Systems], 14(1):1–27, 1992. doi: #link("https://doi.org/10.1145/111186.116734")[10.1145/111186.116734];.#cited(127, 129, 144)] <gc-ref-ungar-jackson-1992>

#par[Maxime van Assche, Joël Goossens and Raymond R. Devillers. Joint garbage collection and hard real-time scheduling. #emph[Journal of Embedded Computing], 2(3–4):313–326, 2006. #link("http://content.iospress.com/articles/journal-of-embedded-computing/jec00070");. Also published in RTS’05 International Conference on Real-Time Systems, 2005.#cited(464,)] <gc-ref-vanassche-etal-2006>

#par[Martin Vechev. #emph[Derivation and Evaluation of Concurrent Collectors];. PhD thesis, University of Cambridge, 2007.#cited(83, 360)] <gc-ref-vechev-2007>

#par[Martin Vechev, David F. Bacon, Perry Cheng and David Grove. Derivation and evaluation of concurrent collectors. In Andrew P. Black, editor,#emph[ 19th European Conference on Object-Oriented Programming], Glasgow, Scotland, July 2005, pages 577–601. Volume 3586 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/11531142_25")[10.1007/11531142\_25];.#cited("333@332", 360)] <gc-ref-vechev-etal-2005>

#par[Martin T. Vechev, Eran Yahav and David F. Bacon. Correctness-preserving derivation of concurrent garbage collection algorithms. In #link(<gc-ref-proc-pldi-2006>)[PLDI 2006], pages 341–353. doi: #link("https://doi.org/10.1145/1133981.1134022")[10.1145/1133981.1134022];.#cited(352, 360)] <gc-ref-vechev-etal-2006>

#par[Martin T. Vechev, Eran Yahav, David F. Bacon and Noam Rinetzky. CGCExplorer: A semi-automated search procedure for provably correct concurrent collectors. In Jeanne Ferrante and Kathryn S. McKinley, editors,#emph[ ACM SIGPLAN Conference on Programming Language Design and Implementation], San Diego, CA, June 2007, pages 456–467. ACM SIGPLAN Notices 42(6), ACM Press. doi: #link("https://doi.org/10.1145/1250734.1250787")[10.1145/1250734.1250787];.#cited(335,)] <gc-ref-vechev-etal-2007>

#par[VEE 2005, Michael Hind and Jan Vitek, editors. #emph[1st ACM SIGPLAN/SIGOPS International Conference on Virtual Execution Environments], Chicago, IL, June 2005. ACM Press. doi: #link("https://doi.org/10.1145/1064979")[10.1145/1064979];.] <gc-ref-proc-vee-2005>

#par[José Manuel Velasco, David Atienza, Katzalin Olcoz, Francky Catthoor, Francisco Tirado and Jose Manuel Mendias. Energy characterization of garbage collectors for dynamic applications on embedded systems. In #emph[International Workshop on Integrated Circuit and System Design, Power and Timing Modeling, Optimization and Simulation PATMOS 2005], Leuven, Belgium, 2005, pages 69–78.#cited(466,)] <gc-ref-velasco-etal-2005>

#par[Ronald Veldema and Michæl Philippsen. Iterative data-parallel mark&sweep on a GPU. In #link(<gc-ref-proc-ismm-2011>)[ISMM 2011], page 1–10. doi: #link("https://doi.org/10.1145/1993478.1993480")[10.1145/1993478.1993480];.#cited(322, 323)] <gc-ref-veldema-philippsen-2011>

#par[David Vengerov. Modeling, analysis and throughput optimization of a generational garbage collector. In #link(<gc-ref-proc-ismm-2009>)[ISMM 2009], pages 1–9. doi: #link("https://doi.org/10.1145/1542431.1542433")[10.1145/1542431.1542433];.#cited(129,)] <gc-ref-vengerov-2009>

#par[Hans-Nikolai Vießmann, Artjoms Šinkarovs and Sven-Bodo Scholz. Extended memory reuse: An optimisation for reducing memory allocations. In #emph[30th International Symposium on Implementation and Application of Functional Languages], Lowell, MA, USA, 2018, pages 107–118. ACM Press. doi: #link("https://doi.org/10.1145/3310232.3310242")[10.1145/3310232.3310242];.#cited(62,)] <gc-ref-viessmann-etal-2018>

#par[Jean Vuillemin. A unifying look at data structures. #emph[Communications of the ACM], 23(4): 229–239, April 1980. doi: #link("https://doi.org/10.1145/358841.358852")[10.1145/358841.358852];.#cited(95,)] <gc-ref-vuillemin-1980>

#par[Michal Wegiel and Chandra Krintz. The mapping collector: Virtual memory support for generational, parallel, and concurrent compaction. In Susan J. Eggers and James R. Larus, editors,#emph[ 13th International Conference on Architectural Support for Programming Languages and Operating Systems], Seattle, WA, March 2008, pages 91–102. ACM SIGPLAN Notices 43(3), ACM Press. doi: #link("https://doi.org/10.1145/1346281.1346294")[10.1145/1346281.1346294];.#cited(113,)] <gc-ref-wegiel-krintz-2008>

#par[J. Weizenbaum. Recovery of reentrant list structures in SLIP. #emph[Communications of the ACM], 12(7):370–372, July 1969. doi: #link("https://doi.org/10.1145/363156.363159")[10.1145/363156.363159];.#cited(64,)] <gc-ref-weizenbaum-1969>

#par[Adam Welc, Suresh Jagannathan and Antony L. Hosking. Transactional monitors for concurrent objects. In Martin Odersky, editor,#emph[ 18th European Conference on Object-Oriented Programming], Oslo, Norway, June 2004, pages 519–542. Volume 3086 of #emph[Lecture Notes in Computer Science], Springer-Verlag. doi: #link("https://doi.org/10.1007/978-3-540-24851-4_24")[10.1007/978-3-540-24851-4\_24];.#cited(288,)] <gc-ref-welc-etal-2004>

#par[Adam Welc, Suresh Jagannathan and Antony L. Hosking. Safe futures for Java. In #link(<gc-ref-proc-oopsla-2005>)[OOPSLA 2005], pages 439–453. doi: #link("https://doi.org/10.1145/1094811.1094845")[10.1145/1094811.1094845];.#cited(288,)] <gc-ref-welc-etal-2005>

#par[Haosen Wen, Joseph Izraelevitz, Wentao Cai, H. Alan Beadle and Michael L. Scott. Interval-based memory reclamation. In #link(<gc-ref-proc-ppopp-2018>)[PPOPP 2018], pages 1–13. doi: #link("https://doi.org/10.1145/3178487.3178488")[10.1145/3178487.3178488];.#cited(422,)] <gc-ref-wen-etal-2018>

#par[Sam Westrick, Rohan Yadav, Matthew Fluet and Umut A. Acar. Disentanglement in nested-parallel programs. In #emph[46th Annual ACM SIGPLAN Symposium on Principles of Programming Languages], January 2019. ACM Press. doi: #link("https://doi.org/10.1145/3371115")[10.1145/3371115];.#cited(154,)] <gc-ref-westrick-etal-2019>

#par[Derek White and Alex Garthwaite. The GC interface in the EVM. Technical Report SML TR–98–67, Sun Microsystems Laboratories, December 1998. #link("http://dl.acm.org/ft_gateway.cfm?id=974971&type=pdf");.#cited(124,)] <gc-ref-white-garthwaite-1998>

#par[Jon L. White. Address/memory management for a gigantic Lisp environment, or, GC Considered Harmful. In #emph[LISP Conference], Stanford University, CA, August 1980, pages 119–127. ACM Press. doi: #link("https://doi.org/10.1145/800087.802797")[10.1145/800087.802797];.#cited(53, 113)] <gc-ref-white-1980>

#par[Jon L. White. Three issues in object-oriented garbage collection. In #link(<gc-ref-proc-gc-1990>)[GC 1990];. doi: #link("https://doi.org/10.1145/319016.319042")[10.1145/319016.319042];.#cited(145,)] <gc-ref-white-1990>

#par[Seth J. White and David J. Dewitt. A performance study of alternative object faulting and pointer swizzling strategies. In #emph[18th International Conference on Very Large Data Bases], Vancouver, British Columbia, Canada, October 1992.#cited(477,)] <gc-ref-white-dewitt-1992>

#par[Reinhard Wilhelm, Jakob Engblom, Andreas Ermedahl, Niklas Holsti, Stephan Thesing, David B. Whalley, Guillem Bernat, Christian Ferdinand, Reinhold Heckmann, Tulika Mitra, Frank Mueller, Isabelle Puaut, Peter P. Puschner, Jan Staschulat and Per Stenström. The worst-case execution-time problem — overview of methods and survey of tools. #emph[ACM Transactions on Embedded Computer Systems], 7(3), April 2008. doi: #link("https://doi.org/10.1145/1347375.1347389")[10.1145/1347375.1347389];.#cited(464,)] <gc-ref-wilhelm-etal-2008>

#par[Jesper Wilhelmsson. #emph[Efficient Memory Management for Message-Passing Concurrency — part I: Single-threaded execution];. Licentiate thesis, Uppsala University, May 2005.#cited(152,)] <gc-ref-wilhelmsson-2005>

#par[James A. Wilmore. A hierarchical bit-map format for the representation of IC mask data. In #emph[Proceedings of the 17th Design Automation Conference], New York, NY, USA, 1980, page 585–589. DAC ’80, ACM Press. doi: #link("https://doi.org/10.1145/800139.804590")[10.1145/800139.804590];.#cited(97,)] <gc-ref-wilmore-1980>

#par[Paul R. Wilson. A simple bucket-brigade advancement mechanism for generation-based garbage collection. #emph[ACM SIGPLAN Notices], 24(5):38–46, May 1989. doi: #link("https://doi.org/10.1145/66068.66070")[10.1145/66068.66070];.#cited(122,)] <gc-ref-wilson-1989>

#par[Paul R. Wilson. Uniprocessor garbage collection techniques. Technical report, University of Texas, January 1994. #link("https://www.cs.utexas.edu/ftp/garbage/bigsurv.ps");. Expanded version of the IWMM92 paper.#cited(3, 332, 334, 336, 337)] <gc-ref-wilson-1994>

#par[Paul R. Wilson and Mark S. Johnstone. Real-time non-copying garbage collection. In #link(<gc-ref-proc-gc-1993>)[GC 1993];. #link("https://www.cs.utexas.edu/ftp/garbage/GC93/wilson.ps");.#cited(145,)] <gc-ref-wilson-johnstone-1993>

#par[Paul R. Wilson and Thomas G. Moher. A card-marking scheme for controlling intergenerational references in generation-based garbage collection on stock hardware. #emph[ACM SIGPLAN Notices], 24(5):87–92, 1989a. doi: #link("https://doi.org/10.1145/66068.66077")[10.1145/66068.66077];.#cited(208,)] <gc-ref-wilson-moher-1989a>

#par[Paul R. Wilson and Thomas G. Moher. Design of the opportunistic garbage collector. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], New Orleans, LA, October 1989b, pages 23–35. ACM SIGPLAN Notices 24(10), ACM Press. doi: #link("https://doi.org/10.1145/74877.74882")[10.1145/74877.74882];.#cited(122, 124, 126, 127, 208)] <gc-ref-wilson-moher-1989b>

#par[Paul R. Wilson, Michael S. Lam and Thomas G. Moher. Effective “static-graph” reorganization to improve locality in garbage-collected systems. In #link(<gc-ref-proc-pldi-1991>)[PLDI 1991], pages 177–191. doi: #link("https://doi.org/10.1145/113445.113461")[10.1145/113445.113461];.#cited(54, 55, 57, 312)] <gc-ref-wilson-etal-1991>

#par[Paul R. Wilson, Mark S. Johnstone, Michael Neely and David Boles. Dynamic storage allocation: A survey and critical review. In #link(<gc-ref-proc-iwmm-1995>)[IWMM 1995], pages 1–116. doi: #link("https://doi.org/10.1007/3-540-60368-9_19")[10.1007/3-540-60368-9\_19];. （正文引作 1995a）#cited(11, 93)] <gc-ref-wilson-etal-1995a>

#par[Paul R. Wilson, Mark S. Johnstone, Michael Neely and David Boles. Memory allocation policies reconsidered. #link("https://www.cs.utexas.edu/ftp/garbage/submit/PUT_IT_HERE/frag.ps.gz");. Unpublished manuscript, 1995b.#cited(101,)] <gc-ref-wilson-etal-1995b>

#par[David S. Wise. The double buddy-system. Computer Science Technical Report TR79, Indiana University, Bloomington, IN, December 1978. #link("https://www.cs.indiana.edu/ftp/techreports/TR79.pdf");.#cited(101,)] <gc-ref-wise-1978>

#par[David S. Wise. Stop-and-copy and one-bit reference counting. Computer Science Technical Report 360, Indiana University, March 1993a. #link("https://www.cs.indiana.edu/ftp/techreports/TR360.pdf");. See also Wise \[1993b\].#cited(77,)] <gc-ref-wise-1993a>

#par[David S. Wise. Stop-and-copy and one-bit reference counting. #emph[Information Processing Letters], 46(5):243–249, July 1993b. doi: #link("https://doi.org/10.1016/0020-0190(93)90103-G")[10.1016/0020-0190(93)90103-G];.] <gc-ref-wise-1993b>

#par[David S. Wise and Daniel P. Friedman. The one-bit reference count. #emph[BIT], 17(3):351–359, 1977. doi: #link("https://doi.org/10.1007/BF01932156")[10.1007/BF01932156];.#cited(77,)] <gc-ref-wise-friedman-1977>

#par[P. Tucker Withington. How real is “real time” garbage collection? In #link(<gc-ref-proc-gc-1991>)[GC 1991];. doi: #link("https://doi.org/10.1145/143776.143792")[10.1145/143776.143792];.#cited(110, 146)] <gc-ref-withington-1991>

#par[Mario I. Wolczko and Ifor Williams. Multi-level garbage collection in a high-performance persistent object system. In #link(<gc-ref-proc-pos-1992>)[POS 1992], pages 396–418. doi: #link("https://doi.org/10.1007/978-1-4471-3209-7")[10.1007/978-1-4471-3209-7];.#cited(114,)] <gc-ref-wolczko-williams-1992>

#par[Ming Wu and Xiao-Feng Li. Task-pushing: a scalable parallel GC marking algorithm without synchronization operations. In #emph[IEEE International Parallel and Distribution Processing Symposium (IPDPS)], Long Beach, CA, March 2007, pages 1–10. doi: #link("https://doi.org/10.1109/IPDPS.2007.370317")[10.1109/IPDPS.2007.370317];.#cited(304, 314, 326)] <gc-ref-wu-li-2007>

#par[Mingyu Wu, Ziming Zhao, Haoyu Li, Heting Li, Haibo Chen, Binyu Zang and Haibing Guan. Espresso: Brewing Java for more non-volatility with non-volatile memory. In Xipeng Shen, James Tuck, Ricardo Bianchini and Vivek Sarkar, editors,#emph[ 23rd International Conference on Architectural Support for Programming Languages and Operating Systems], Williamsburg, VA, March 2018, pages 70–83. ACM Press. doi: #link("https://doi.org/10.1145/3173162.3173201")[10.1145/3173162.3173201];.#cited(478, 480)] <gc-ref-wu-etal-2018>

#par[Mingyu Wu, Haibo Chen, Hao Zhu, Binyu Zang and Haibing Guan. GCPersist: An efficient GC-assisted lazy persistency framework for resilient Java applications on NVM. In Andrew Baumann and Baris Kasikci, editors,#emph[ 16th ACM SIGPLAN/SIGOPS International Conference on Virtual Execution Environments], Lausanne, Switzerland, March 2020a. ACM Press. doi: #link("https://doi.org/10.1145/3381052.3381318")[10.1145/3381052.3381318];.#cited(481,)] <gc-ref-wu-etal-2020a>

#par[Mingyu Wu, Ziming Zhao, Yanfei Yang, Haoyu Li, Haibo Chen, Binyu Zang, Haibing Guan, Sanhong Li, Chuansheng Lu and Tongbao Zhang. Platinum: A CPU-efficient concurrent garbage collector for tail-reduction of interactive services. In #emph[2020 USENIX Annual Technical Conference (USENIX ATC 20)], July 2020b, pages 159–172. USENIX Association. #link("https://www.usenix.org/conference/atc20/presentation/wu-mingyu");.#cited(383,)] <gc-ref-wu-etal-2020b>

#par[Feng Xian, Witawas Srisa-an, C. Jia and Hong Jiang. AS-GC: An efficient generational garbage collector for Java application servers. In #link(<gc-ref-proc-ecoop-2007>)[ECOOP 2007], pages 126–150. doi: #link("https://doi.org/10.1007/978-3-540-73589-2_7")[10.1007/978-3-540-73589-2\_7];.#cited(113,)] <gc-ref-xian-etal-2007>

#par[Bochen Xu, J. Eliot B. Moss and Stephen M. Blackburn. A model checking framework for a new collector framework. In #link(<gc-ref-proc-mplr-2022>)[MPLR 2022];.#cited(83,)] <gc-ref-xu-etal-2022>

#par[Albert Mingkun Yang and Tobias Wrigstad. Deep dive into ZGC: A modern garbage collector in OpenJDK. #emph[ACM Transactions on Programming Languages and Systems], 44(4): 1–34, 2022. doi: #link("https://doi.org/10.1145/3538532")[10.1145/3538532];.#cited("xxxiii", 83, 396, 399)] <gc-ref-yang-wrigstad-2022>

#par[Albert Mingkun Yang, Erik Österlund and Tobias Wrigstad. Improving program locality in the GC using hotness. In #emph[ACM SIGPLAN Conference on Programming Language Design and Implementation], London, June 2020. ACM Press. doi: #link("https://doi.org/10.1145/3385412.3385977")[10.1145/3385412.3385977];.#cited(398,)] <gc-ref-yang-etal-2020>

#par[Ting Yang, Emery D. Berger, Matthew Hertz, Scott F. Kaplan and J. Eliot B. Moss. Autonomic heap sizing: Taking real memory into account. In #link(<gc-ref-proc-ismm-2004>)[ISMM 2004], pages 61–72. doi: #link("https://doi.org/10.1145/1029873.1029881")[10.1145/1029873.1029881];.#cited(221,)] <gc-ref-yang-etal-2004>

#par[Xi Yang, Stephen M. Blackburn, Daniel Frampton, Jennifer B. Sartor and Kathryn S. McKinley. Why nothing matters: The impact of zeroing. In #emph[ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications], Portland, OR, October 2011, pages 307–324. ACM Press. doi: #link("https://doi.org/10.1145/2048066.2048092")[10.1145/2048066.2048092];.#cited(176,)] <gc-ref-yang-etal-2011>

#par[Xi Yang, Stephen M. Blackburn, Daniel Frampton and Antony L. Hosking. Barriers reconsidered, friendlier still! In #link(<gc-ref-proc-ismm-2012>)[ISMM 2012], pages 37–48. doi: #link("https://doi.org/10.1145/2258996.2259004")[10.1145/2258996.2259004];.#cited(202,)] <gc-ref-yang-etal-2012>

#par[Taiichi Yuasa. Real-time garbage collection on general-purpose machines. #emph[Journal of Systems and Software], 11(3):181–198, March 1990. doi: #link("https://doi.org/10.1016/0164-1212(90)90084-Y")[10.1016/0164-1212(90)90084-Y];.#cited("338@337", 340, 341, 342, 349, 352, 358, 364, 407, 426)] <gc-ref-yuasa-1990>

#par[Karen Zee and Martin Rinard. Write barrier removal by static analysis. In #link(<gc-ref-proc-oopsla-2002>)[OOPSLA 2002], pages 191–210. doi: #link("https://doi.org/10.1145/582419.582439")[10.1145/582419.582439];.#cited(139, 149, 173, 349)] <gc-ref-zee-rinard-2002>

#par[Chengliang Zhang, Kirk Kelsey, Xipeng Shen, Chen Ding, Matthew Hertz and Mitsunori Ogihara. Program-level adaptive memory management. In #link(<gc-ref-proc-ismm-2006>)[ISMM 2006], pages 174–183. doi: #link("https://doi.org/10.1145/1133956.1133979")[10.1145/1133956.1133979];.#cited(222,)] <gc-ref-zhang-etal-2006>

#par[W. Zhao, K. Ramamritham and J.A. Stankovic. Scheduling tasks with resource requirements in hard real-time systems. #emph[IEEE Transactions on Software Engineering], SE-13 (5):564–577, May 1987. doi: #link("https://doi.org/10.1109/TSE.1987.233201")[10.1109/TSE.1987.233201];.#cited(464,)] <gc-ref-zhao-etal-1987>

#par[Wenyu Zhao, Steve Blackburn and Kathryn S. McKinley. Low-latency, high-throughput garbage collection. In #emph[Proceedings of the 43rd ACM SIGPLAN Conference on Programming Language Design and Implementation], San Diego, CA, June 2022a. ACM Press. doi: #link("https://doi.org/10.1145/3519939.3523440")[10.1145/3519939.3523440];.#cited(65, 68, 79, 138, 205, 347, 368, 405, 408)] <gc-ref-zhao-etal-2022a>

#par[Wenyu Zhao, Steve Blackburn and Kathryn S. McKinley. Low-latency, high-throughput garbage collection (extended version). arXiv:2210.17175v1, October 2022b. #link("https://arxiv.org/abs/2210.17175v1");.#cited(65, 68, 79, 138, 205, 368, 405)] <gc-ref-zhao-etal-2022b>

#par[Benjamin Zorn. Barrier methods for garbage collection. Technical Report CU-CS-494-90, University of Colorado, Boulder, November 1990. #link("https://scholar.colorado.edu/concern/reports/47429970d");.#cited(131, 349, 442)] <gc-ref-zorn-1990>

#par[Benjamin Zorn. The measured cost of conservative garbage collection. #emph[Software: Practice and Experience], 23:733–756, 1993. doi: #link("https://doi.org/10.1002/spe.4380230704")[10.1002/spe.4380230704];.#cited(122,)] <gc-ref-zorn-1993>

#par[Benjamin G. Zorn. #emph[Comparative Performance Evaluation of Garbage Collection Algorithms];. PhD thesis, University of California, Berkeley, March 1989. #link("http://www.eecs.berkeley.edu/Pubs/TechRpts/1989/CSD-89-544.pdf");. Technical Report UCB/CSD 89/544.#cited(11, 119)] <gc-ref-zorn-1989>
