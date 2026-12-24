#import "../common.typ": *

= 函数式编程与面向超标量 CPU 的汇编编程 <oleg-fp-arrays-assembly>

#note[原文：#link("https://okmij.org/ftp/Haskell/fp-arrays-assembly.txt")[FP vs assembly programming for super-scalar CPUs]，2001 年 8 月 16 日发布在新闻组 comp.lang.functional 上。作者后来补充了对 Andrew Appel 关于静态单赋值的论文的引用：该文提出，对命令式数组代码作依赖分析，与从命令式程序中提取函数式程序有关联；本文为此提供了几个例证。索引页条目见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#fp-arrays-assembly")[Similarity between instruction scheduling and imperative functional programming]（已收入本文集的《用 Haskell 讲算法与数据结构》）。]

把典型的命令式代码变换成函数式代码，似乎有点像现代 CPU 的编译器所做的数据依赖和控制依赖分析。这里所说的典型命令式代码，指“典型的数值”代码，其中有嵌套循环和可更新的数组。我们来看三个这样变换的例子。

第一个例子就是本讨论串里已经讨论过的那个，稍作修改，好让内层循环做点有用的事。命令式的写法是：

```c
for(int i=1; i<=zx; i++)
 for(int j=1, a=i+1, b=i*i; j<=zx; j+=1, a+=1, b+=1)
    for(z=j; z<=zu; z+=2)
       array[z] = a, array[z+1] = b;
```

这个例子其实相当简单。我们注意到，`array` 只写不读，控制流也没有分叉。唯一要操心的依赖，是对数组的更新必须依次进行。于是解法就很明显了：先生成一个“更新列表”，说明数组的哪个元素应当置为哪个值；列表生成之后，再执行这些更新。更新列表用函数式的方法生成；更新本身则以命令式的方式，也就是在单子中执行。由于 Haskell 是惰性的，更新列表的元素可以一边生成一边执行。

相应的 Haskell 代码如下。

```haskell
import ST

-- 生成对 _某个_ 数组的更新列表
ex1_update_list zx zu = concat $
  [ [(z,a), (z+1,b)] |
        i <- [1..zx],
        (j,a,b) <- takeWhile (\(j,_,_) -> j<=zx) $
                        iterate (\(j,a,b) -> (j+1,a+1,b+1)) (1,i+1,i*i),
        z <- [j,j+2..zu]
  ]

-- 依次执行更新列表中的更新。
-- 执行器是 "mapM_ updater"
do_loops = do { array <- newSTArray (1,4) 0;
               mapM_ (\(idx,new_value) -> writeSTArray array idx new_value) $
                     ex1_update_list 4 3;
               return array }

-- 试着运行上面的代码，看看得到什么

array_to_list array = sequence
 [ readSTArray array i |
     let (lwb,upb) = boundsSTArray array, i<-[lwb..upb] ]

compute = runST( do_loops >>= array_to_list )
```

要装入上面的代码，需要使用 Hugs 的 `-98` 选项。然后在提示符下键入 `compute`，就能看到结果。注意，在函数式版本的代码中，嵌套循环仿佛“里外翻了个个儿”：原来在循环最里面的东西，即对数组的赋值，现在出现在外面，成了 `do_loops` 中的一条语句。

第二个例子简单得多：给定整数数组 `array[lwb..upb]`，求其中大于等于 7 的元素之和。同样，先看命令式代码：

```c
int sum = 0;
for(int i=lwb; i<upb; i++)
   if( array[i] >= 7 )
     sum += array[i];
```

分析这个循环可知，它对数组没有数据依赖，也没有控制依赖。数组只读不写，而且所有元素都要取出来。这意味着循环很容易并行化，数组的所有元素都可以预取。

```haskell
-- “不安全的”、推测式的数组元素预取
-- 假定没有数据依赖
import IOExts(unsafePerformIO)

prefetch_array array = map (unsafePerformIO . stToIO)
  [ readSTArray array i |
     let (lwb,upb) = boundsSTArray array, i<-[lwb..upb] ]

-- 用前面定义的函数 do_loops
-- 提供要处理的数组
ex3 = sum $ filter (>=7) $ prefetch_array $ unsafePerformIO $
            stToIO do_loops
```

正如分析所示，求和循环的确是纯函数式的。函数 `prefetch_array` “推测式地”预取数组的元素；用数据库的术语来说，它做的是“脏读”。注意其中用到了函数 `map`，它把一个函数应用于列表的各个元素，次序是不确定的。由于没有数据依赖，这种不确定性无关紧要。同样，这个循环是纯函数式的。

第三个例子是一个傻乎乎的排序问题：把数组 `[0..(n-1)]` 按升序排序。

```c
for(i=1; i<n; i++)
{
  bool done_already = true;
  for(j=0; j<n-i; j++)
    if( array[j] > array[j+1] )
    {
      int temp = array[j];
      array[j] = array[j+1];
      array[j+1] = temp;
      done_already = false;
    }
  if( done_already )
    break;
}
```

这个算法用于小数组应当效果不错，尤其是元素已经（几乎）排好序的时候。

超标量 CPU 要高效地执行这段命令式代码，其实相当复杂。这里有跨迭代的数据依赖，对数组有读有写，条件分支既取决于数组的元素又取决于迭代的历史，两个循环之间还有控制依赖。

我们给出两种 Haskell 解法。两者都使用快速的、命令式的 `STArray`，都力图把命令式部分与函数式部分分开。命令式部分“在单子中”执行，函数式部分则用普通的 Haskell 写成。这两种解法关系密切，写法上也有意突出它们的相似之处。

先看最怪异的解法：

```haskell
data Predicate = P1 -- 谓词寄存器 1
               | P2 -- 谓词寄存器 2
               | Ptrue -- 总为真
               | Pfalse -- 总为假
                deriving Show

-- 所有指令都引用一个谓词。
-- 只有谓词为真，指令才执行
data Instruction = LDA Predicate Integer -- 从位置装入累加器 A
                 | LDB Predicate Integer -- 从位置装入累加器 B
                 | SET_gt Predicate Predicate -- 若 A>B 则设置谓词
                 | CLR Predicate Predicate -- 清除谓词
                 | SET Predicate Predicate -- 设置谓词
                 | STA Predicate Integer -- 把累加器 A 存入位置
                 | STB Predicate Integer -- 把累加器 B 存入位置
                 | HALT Predicate
                deriving Show


ex2_instr_stream n = concat
 [[SET Ptrue P2] ++
  concat [[LDA Ptrue j, LDB Ptrue (j+1), SET_gt Ptrue P1,
           STA P1 (j+1), STB P1 j, CLR P1 P2] | j<-[0..(n-i-1)]] ++
  [HALT P2] | i<-[1..(n-1)]]
```

这个解法展示了谓词执行——既见于最现代的 CPU（如 Itanium），也见于 Konrad Zuse 的 Z-3。在 Hugs 提示符下键入 `ex2_instr_stream n` 看看结果，会很有启发。指令流的运行先放一放，来看第二种解法：

```haskell
ex2_hi_stream n = concat
 [ [\array done_already -> return $ Just True] ++
   [\array done_already -> do {
        a <- readSTArray array j;
        b <- readSTArray array (j+1);
        if a > b then
           writeSTArray array j b >>
           ( writeSTArray array (j+1) a >>
             ( return $ Just False ))
        else return $ Just done_already } | j<-[0..(n-i-1)] ] ++
   [\array done_already -> return $
                     if done_already then Nothing else Just done_already]
      | i<-[1..(n-1)]]
```

这是 `ex2_instr_stream` 的较高层版本。`ex2_instr_stream` 和 `ex2_hi_stream` 都产生待执行的指令流，都把嵌套循环化为指令流。这就是解法的“函数式”部分。“命令式”部分则是执行指令流。

```haskell
-- 考虑了提前终止的 fold 变体

executor init_state commands array = run init_state commands
  where
       run Nothing _ = return array
       run _ []      = return array
       run (Just state) (cmd:cmds) = (cmd array state) >>=
                                \new_state -> run new_state cmds


-- 待排序的示例数组
sample_array = do {
                array <- newSTArray (0,4) 0;
                writeSTArray array 0 5;
                writeSTArray array 1 7;
                writeSTArray array 2 1;
                writeSTArray array 3 8;
                writeSTArray array 4 9;
                return array }


ex2_hi = runST( sample_array >>=
                executor (Just True) (ex2_hi_stream 5)
                >>= array_to_list )
```

这真的管用：在 Hugs 提示符下键入 `ex2_hi`，就能看到结果。

前面说过，`ex2_hi_stream` 生成的高层指令流与 `ex2_instr_stream` 的低层指令流有关联。的确如此，只差映射一个 `alu` 函数：

```haskell
ex2_lo = runST( sample_array >>=
             executor (Just (0,0,True,True)) (map alu $ ex2_instr_stream 5)
                >>= array_to_list )
```

其中函数 `alu` 是我们这台虚拟机的算术逻辑单元，见附录；函数 `executor` 则是虚拟 CPU 的控制单元。

分析循环各次迭代之间的数据依赖和控制依赖，调度指令，联锁指令的结果，预取数据，这些都是高级编译器或 CPU 的工作。另一方面，要把一个计算的函数式部分与命令式部分分开，我们也得做同样的分析。

看来，函数式编程比人们想象的更贴近“裸机”。

对数值算法（高斯消元、卷积滤波）作数据依赖与控制依赖分析，以便用函数式语言改写它们，这样的例子我们还可以举出更多。但本文已经太长、太乏味了。

附言：Andrew W. Appel 在文章“SSA is Functional Programming”（ACM SIGPLAN Notices v. 33, no. 4, pp. 17-20, April 1998，#link("http://www.cs.princeton.edu/~appel/papers/ssafun.ps")）中写道：

#quote(block: true)[SSA（静态单赋值）算法……自动地把 FORTRAN 或 C 过程转换成结构良好的、带嵌套作用域的函数式程序。其实，我只说明了怎样处理标量变量。在高性能的（并行化）编译器中，数组用精巧的依赖分析技术［15］来处理，这是从命令式程序中提取函数式程序的又一条途径。]

这段引文的最后一句，恰恰就是本文的主旨。我们对几个就地更新数组的代码片段，手工作了依赖分析，由此提取出命令式程序中的纯函数式部分。余下的部分必须依次进行，可以交给 ST 单子处理。

== 附录：ALU 函数

```haskell
--   ALU 状态        AccA AccB  P1   P2
type ALUState elem = (elem,elem,Bool,Bool)
type Storage a elem = STArray a Integer elem

alu:: (Ord elem) => Instruction -> Storage a elem -> ALUState elem ->
ST a (Maybe (ALUState elem))
alu instr array state@(a,b,p1,p2) = case instr of
       LDA p loc -> provided p $
                     readSTArray array loc >>= \a->return $ Just (a,b,p1,p2)
       LDB p loc -> provided p $
                     readSTArray array loc >>= \b->return $ Just (a,b,p1,p2)
       STA p loc -> provided p $
                     writeSTArray array loc a >> (return $ Just state)
       STB p loc -> provided p $
                     writeSTArray array loc b >> (return $ Just state)
       SET p P1 -> provided p $ return $ Just (a,b,True,p2)
       SET p P2 -> provided p $ return $ Just (a,b,p1,True)
       CLR p P1 -> provided p $ return $ Just (a,b,False,p2)
       CLR p P2 -> provided p $ return $ Just (a,b,p1,False)
       SET_gt p P1 -> provided p $ return $ Just (a,b,a>b,p2)
       SET_gt p P2 -> provided p $ return $ Just (a,b,p1,a>b)
       HALT p ->  provided p $ return Nothing
  where
       provided P1 = if p1 then id else \_ -> return $ Just state
       provided P2 = if p2 then id else \_ -> return $ Just state
       provided Ptrue = id
       provided Pfalse = \_ -> return $ Just state
```
