#import "../common.typ": *

= 把归约当作解析：Haskell 中的正规序 lambda 演算器 <oleg-lambda-calculator-haskell>

#note[原文：#link("https://okmij.org/ftp/Haskell/Lambda_calc.lhs")[A normal order lambda calculator]，2.3 版，2005 年 5 月 5 日。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#lambda-calculator-haskell")[A practical lambda calculator in Haskell]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

本演算器实现了一个看来既高效又优雅的正规序归约算法。与传统的做法相比，这个算法“更函数式”。它似乎与 yacc 所用的算法一模一样，只有一个关键的差别。对于 β 代换的卫生性，演算器也采取了更“函数式”的做法，即只在绝对必要的地方给标识符着色。说它“更函数式”，是因为它不用“全局”计数器，也不必拎着颜料桶走完整个过程。演算器与 Haskell 融为一体，可以把项存放在变量中，并轻松而直观地组合它们。演算器还有一个单子版本，能给出归约步骤的踪迹。

== 预备

```haskell
module Lambda_calc
    ( eval
    , (^)                   -- 抽象： x ^ body
    , (#)                   -- 应用： a # b
    , a,b,c,x,y,z,f,g,h,p,q -- 变量
    , make_var              -- 创建更多变量
    , show_term             -- 把项打印到指定的深度
    , term_equal_p          -- 比较两个项，不计 alpha 改名
    , expectd               -- 用于回归测试的谓词
    ) where

import Prelude hiding ((^))

-- 带踪迹的 eval 需要下面的导入
import Control.Monad.Writer
```

== 项的语法：要解析的语言

这门语言的基本构造是变量（又名标识符）。在我们的语言中，为了 β 代换的卫生性，标识符是带颜色的（详见下文）。

```haskell
type VColor = Int  -- 变量的“颜色”，0 是“透明色”
data VarName = VC VColor String deriving (Eq)
```

标识符与复合项（抽象和应用）一起构成了我们的语言：

```haskell
data Term = Var VarName | A Term Term | L VarName Term
            deriving Eq -- (,Show)
```

== 把正规序归约当作解析

正规序归约的传统菜谱中，有一句令人不快的话：“煮到熟为止”。这句话使人不得不跟踪归约的尝试，也意味着一个丑陋的迭代算法。我们的办法看来既高效又优雅，可以用直观的重写规则来实现。像 yacc 一样，我们的演算器有一个栈，靠执行一连串的“移进”和“归约”步骤来工作。我们把应用 `(a b)` 看作#emph[推迟了的]正规化：在弄清怎样处理项 `a` 之前，先不去管 `b`，也不去管这个应用。于是，一串应用 `(A (A (A t1 t2) t3) t4)` 就是一张待办事项清单：项 `t2`、`t3` 和 `t4` 将依次应用于项 `t1`#footnote[译注　原文如此，意思是把 `t1` 依次应用于 `t2`、`t3` 和 `t4`。]。

演算器的栈中，是要施加到当前项上的所有的项。求值器在确信有可约式时，或者确信没有可约式时（例如 `(x (\y. y))`，其中 `x` 是自由的），就作“归约”步骤。如果对当前的项还没有把握，就“移进”。与 yacc 唯一的差别是，归约步骤成功之后，lambda 演算器要对结果“重新解析”。我们这个“解析器”（lambda 演算器）的源语言与目标语言相同，所以解析器的确可以应用于自身。

=== 主求值器：把项当作顶层的项来求值

```haskell
eval term = eval' term []
```

=== 函数 eval'，即“解析器”

所有的工作都由函数 `eval'` 来做，它就是我们这门项语言的解析器。给定项 `term` 和栈 `[t1 t2 ...]`，调用 `eval' term [t1 t2 ...]` 试图归约应用 `(A (A (A term t1) t2) t3 ...)`。

*在空栈上解析变量和抽象*

```haskell
eval' t@(Var v) [] = t -- 只是一个变量，没有东西可应用
```

如果在顶层看见光秃秃的 lambda，它就仍然是 lambda 形式，只是体归约过了。不过，η 归约可能消去抽象。因此，归约体之后，必须检查 η 归约是否适用。嗯，我很好奇，γ 到哪里去了……

```haskell
eval' (L v body) [] = check_eta $ L v (eval body)
```

*找到可约式*

如果当前的项是 lambda 形式，而栈非空，就有了（β）可约式！我们从栈中弹出一项，归约 `(A (L v body) t)`，再把结果作为新的当前项重新求值。

这种重新求值，正是 `eval` 与 yacc 的区别所在。yacc 不会重新解析归约过的项。

```haskell
eval' (L v body) (t: rest) = eval' (subst body v t) rest
```

*移进*

如果当前的项是应用，就#emph[移进]。

```haskell
eval' (A t1 t2) stack = eval' t1 (t2:stack)
```

*展开栈*

当前的项是变量，而栈 `(t1:t2...)` 非空。也就是说，当前的上下文是 `(A (A (A x t1) t2) ...)`。其中的应用都不能归约，因此只需分别归约 `t1`、`t2` 等等。

```haskell
eval' t@(Var v) stack = unwind t stack
```

给定项 `t` 和栈 `[t1 t2 ...]`，展开栈，构造项 `(A (A (A t t1') t2') ...)`，其中 `t1'`、`t2'` 等是作为顶层的项归约之后的 `t1`、`t2` 等。

```haskell
unwind t [] = t
unwind t (t1:rest) = unwind (A t $ eval t1) rest
```

=== 与写成 Scheme 宏的 lambda 演算器比较

解析式正规化算法的第一个实现，是写成 Scheme 宏的（元）lambda 演算器：

#link("https://okmij.org/ftp/Computation/rewriting-rule-lambda.txt")（已收入本文集的《重写中的抽象，或 lambda：终极模式宏》）

那个重写式的 lambda 实现有几处不同，也有几分优雅。主要的差别是，所有的复合项都表示为 S 表达式。项 `a` 对项 `b` 的应用，是 S 表达式 `(a b)`；抽象也是 S 表达式，头部是一个特别的符号 `lambda`。这样把项统一地实现为 S 表达式，与原始的 lambda 演算非常接近。在 Church 的表述中，语言就实现为纸上的一串字符和分隔符，“lambda”不过是一种排印上的约定。

在重写式的 lambda 实现中，一连串的应用 `(A (A (A t t1) t2) ...)` 表示为列表 `(t t1 t2 ...)`，栈“卷”进了项本身。因此，重写式的 lambda 实现不需要单独的栈。

=== 不用显式的异质栈，把 lambda 归约当作解析

单中杰谈到过，他用上述算法在 Twelf 中为#emph[有类型的] lambda 项实现了 lambda 演算器。在那种情形下，显式的项的栈成了累赘。的确，栈必须是多态的异质列表，其类型是 `(forall t. [Term t])`。

单中杰改写了算法，省去了显式的栈。具体说来，他的算法把展开的过程织进了 `eval` 本身。他的算法可以简化为下面的求值规则：

```haskell
eval t@(Var v) = t
eval (L v body) = check_eta $ L v (eval body)
eval (A (L v body) t2) = eval $ subst body v t2
eval (A t1@(A _ _) t2) = case eval t1 of
r@(L _ _) -> eval (A r t2)
r         -> A r $ eval t2 -- 头部已正规化，但没有可约式
eval (A t1 t2) = A t1 $ eval t2
```

只要看 `r` 是不是抽象，就能判断是否正在展开。栈仍然在那里，只是隐含在 `eval` 的活动帧中。相比之下，带有显式栈的 `eval'` “更加尾递归”（至少在主要分支上）。幸好 Twelf 支持多态递归，要把多态列表有效地实现为多态函数的一串活动帧，就需要它。这又是一个实际需要多态递归的例子！

== β 代换

要完成演算器，还需要 β 代换器：`subst term v st` 把 `term` 中标识符 `v` 的自由出现替换为 `st`。

在 lambda 形式中作代换时：

```
(lambda x body)[y<-term]
```

一般需要给约束变量 `x` 重新着色，以免无意中捕获 `term` 中的自由变量。我们不是用生成的标识符来替换约束变量，而是给它重新着色。这样就能保留标识符原来的名字，结果看起来更悦目。

=== 平凡的情形

```haskell
subst term v (Var v') | v == v' = term -- 恒等代换
subst t@(Var x) v st | x == v    = st
                     | otherwise = t
subst (A t1 t2) v st = A (subst t1 v st) $ (subst t2 v st)
subst t@(L x _) v _ | v == x  = t  -- v 在 lambda 形式中受到遮蔽
```

=== 在 lambda 项中代换

现在要在形式 `(L x body)` 的体中作代换。如果 `x` 在插入的项 `st` 中是自由的，就可能发生捕获。因此，必须先检查 `x` 在 `st` 中是否真的自由。如果是，就必须在体中给 `x` 重新着色。我们使用辅助函数 `occurs term v`，它返回 `(Bool,VarName)`。如果 `v` 在 `term` 中没有自由出现，结果就是 `(False,_)`；否则，结果是 `(True, v')`，其中 `v'` 与 `v` 同名，但颜色可能不同。`v'` 的颜色，是 `term` 中自由出现的所有名为 `v` 的变量中，最大的那个颜色。要使重新着色的 `x` 真正独一无二，就必须给它涂上既不在插入的项中出现、也不在体中出现的颜色。重新着色的 `x` 还应当不同于 `v`，即所要代换的变量。

给变量重新着色（α 转换）本身就是代换，因此可以使用同一个函数 `subst`。

```haskell
subst (L x body) v st = (L x' (subst body' v st))
    where
       (f,x_occur_st) = occurs st x
       (x',body') =
            if f then
                   let x_uniq_st_v = bump_color' (bump_color x x_occur_st) v
                       (bf,x_occur_body) = occurs body x_uniq_st_v
                       x_unique = if bf
                                    then bump_color x_uniq_st_v x_occur_body
                                    else x_uniq_st_v
                   in (x_unique,subst body x (Var x'))
           else (x,body)
       bump_color (VC color name) (VC color' _) =
                                     (VC ((max color color')+1) name)
       bump_color' v1@(VC _ name) v2@(VC _ name') =
                   if name==name' then bump_color v1 v2 else v1
```

注意 `if` 表达式的体怎样引用它自己的结果 `x'`。惰性语言自有其优雅之处。

```haskell
occurs (Var v'@(VC c' name')) v@(VC c name)
    | not (name == name')  = (False, v)
    | c == c'              = (True, v)
    | otherwise            = (False,v')
occurs (A t1 t2) v = let (f1,v1@(VC c1 _)) = occurs t1 v
                         (f2,v2@(VC c2 _)) = occurs t2 v
                     in (f1 || f2, if c1 > c2 then v1 else v2)
occurs (L x body) v | x == v    = (False,v)
                    | otherwise = occurs body v
```

== η 归约

检查 η 归约是否适用，也就是说，要归约的是不是 `(L v (A t v))`，其中 `v` 在 `t` 中不自由。

```haskell
check_eta (L v (A t (Var v')))
      | v == v' && (let (flag,_) = occurs t v in not flag) = t
check_eta term = term
```

== 带踪迹的（单子式）eval

对基本的 `eval` 作如下修改，就能看到全部归约的清单。首先，用单子记法改写求值器。

```haskell
note_reduction label redex = tell [(label,redex)]

meval' t@(Var v) [] = return t -- 只是一个变量，没有东西可应用
meval' (L v body) [] = do { body' <- meval' body []; mcheck_eta $ L v body' }
meval' a@(L v body) (t: rest) = do
                                note_reduction "beta" (A a t)
                                meval' (subst body v t) rest
meval' (A t1 t2) stack = meval' t1 (t2:stack)
meval' t@(Var v) stack = munwind t stack
munwind t [] = return t
munwind t (t1:rest) = do { t1' <- meval' t1 []; munwind (A t t1') rest }

mcheck_eta red@(L v (A t (Var v')))
      | v == v' && (let (flag,_) = occurs t v in not flag)
        = do { note_reduction "eta" red; return t }
mcheck_eta term = return term
```

它有两种实现。一种使用纯的 Writer 单子：

```haskell
mweval term = runWriter (meval' term [])
```

现在可以用 `mweval` 代替 `eval`，既看到结果，也看到踪迹。

另一种使用 IO 单子，用 `print` 来打印归约。唉，为此需要让 IO 成为 `MonadWriter` 的实例（这样 `tell` 就会打印出结果），而 `MonadWriter` 是双参数的类，因此不是 Haskell98。我们希望这份代码保持为 Haskell98。

== 一些便利的设施

=== 预先定义的标识符

现在定义几个标识符。

```haskell
make_var = Var . VC 0  -- 便利函数

[a,b,c,x,y,z,f,g,h,p,q] =
   map make_var ["a","b","c","x","y","z","f","g","h","p","q"]
```

=== 用来构造应用和抽象的运算符

```haskell
infixl 8 #
(#) = A
infixr 6 ^            -- lambda 抽象的一种更好的记法
(Var v) ^ body = L v body
```

注意，`x # y # z` 的意思是 `(x y) z`，而 `x ^ y ^ x # y # z` 的意思是 `(\x. (\y. x y z))`。

第一个例子：

```haskell
LC> eval $ (x ^ x) # y
```

=== 项的定制打印器

为了使输出更好看，我们加上定制的打印器。美化打印变量时，要记住 0 是“透明色”。

```haskell
instance Show VarName where
   show (VC color name) = if color == 0 then name
                                         else name ++ "~" ++ (show color)
```

Jón Fairbairn 建议限制打印的深度，对嵌套很深的表达式显示“...”：“对嵌套很深的表达式打印‘...’，这个习惯我是从 SKIM（S K I Machine）那里学来的。我觉得它效果很好。”这种打印约定的确是个好主意，在 Haskell 这样的非严格语言中尤其如此。假设 `t` 是尾部发散的项，也就是说，归约时项的深度不断增加，而正规可约式离根越来越远。例如，Y 组合子以及它对变量的应用，都是尾部发散的项（相反，Y 组合子对自身的应用就不是尾部发散的项）。打印 `eval t` 时，Haskell 一边打印一边对项求值。因此，由于深度限制而不会显示的分支，也就不会求值。所以，我们能够打印发散的项！

```haskell
-- 项的美化打印器
--    show_term term max_depth
-- 把项打印到指定的深度，超出的部分打印 ...

show_term (Var v) _ = show v       -- 不管深度，都显示变量
show_term _ depth | depth <= 0 = "..."
show_term term depth = showt term
 where
   showt (L v body) = "(\\" ++ (show v) ++ ". " ++ (showt' body) ++ ")"
   showt (A t1 t2@(A _ _)) = (showt' t1) ++ " " ++ "(" ++ (showt' t2) ++ ")"
   showt (A t1 t2) = (showt' t1) ++ " " ++ (showt' t2)
   showt' term = show_term term (depth - 1)

instance Show Term where
   show term = show_term term 10
```

=== 确定项的自由变量列表

返回的列表可能含有重复的元素（它们不改变列表的语义）。真正的工作由函数 `free_vars'` 来做，它维护两个列表，分别是迄今见过的约束变量和自由变量。前者就是自由变量的黑名单。

```haskell
free_vars:: Term -> [VarName]
free_vars term = free_vars' term [] []
   where
     -- free_vars' term list-of-bound-vars list-of-free-vars-so-far
     free_vars' (Var v) bound free = if v `elem` bound then free else v:free
     free_vars' (A t1 t2) bound free =
              free_vars' t1 bound $ free_vars' t2 bound free
     free_vars' (L v body) bound free = free_vars' body (v:bound) free
```

=== 比较项，不计约束变量的改名

比较项而不计约束变量的改名，类似于对相应的树作合一，约束标识符在各自的分支内起合一变量的作用。每当遇到两个抽象 `(L v body)` 和 `(L v' body')`，就把变量 `v` 和 `v'` “绑定”到同一个独一无二的值，然后照常规的树匹配算法进行。匹配项的真正工作由谓词 `term_equal_p'` 来做，它接受要比较的两个项和环境。环境是三元组：第一个项的绑定字典，第二个项的绑定字典，以及用来保持绑定值独一无二的计数器。

```haskell
term_equal_p term1 term2 = term_equal_p' term1 term2 ([],[],0)
  where
  -- 两个项都是变量
  term_equal_p' (Var v1) (Var v2) (bdic1,bdic2,_) =
    case (lookup v1 bdic1,lookup v2 bdic2) of
    (Just bv1,Just bv2) -> bv1 == bv2 -- v1 和 v2 绑定到同一个值
    (Nothing,Nothing)   -> v1 == v2   -- v1 和 v2 都是自由的
    _                   -> False

  -- 两个项都是抽象
  term_equal_p' (L v1 b1) (L v2 b2) (bdic1,bdic2,counter) =
              -- 把 v1 和 v2 都绑定到共同的值，
              -- 再在扩充后的环境中
              -- 比较两个抽象的体
     term_equal_p' b1 b2
                ((v1,counter):bdic1,(v2,counter):bdic2,counter+1)

  -- 两个项都是应用
  term_equal_p' (A t1 t1') (A t2 t2') env =
     term_equal_p' t1  t2  env &&
     term_equal_p' t1' t2' env

  -- 否则，两个项不相等
  term_equal_p' _ _ _ = False
```

== 例子

长记法：

```haskell
LC>-- eval (A (L x (A (Var x) (Var x))) (L y (A (Var y) (Var z))))
LC>-- -- A (Var (VC 0 "z")) (Var (VC 0 "z"))
```

短记法：

```haskell
LC> eval $ (x ^ x # x) # (y ^ y # z)
LC> -- z z
```

下面的例子检查代换的卫生性：

```haskell
LC> -- eval (L a (A (L x (L a (A (Var x) (Var a)))) (Var a)))
LC> --- - L (VC 0 "a") (L (VC 1 "a") (A (Var (VC 0 "a")) (Var (VC 1 "a"))))

LC> eval $ a ^ (x ^ a ^ a # x) # (a # x)
LC> --- (\a. (\a~1. a~1 (a x)))

LC> subst (c^c)  (VC 1 "c") c
LC> -- (\c~2. c~2)

LC> -- 在 (\c~1. c (c~1 (c~2 c~3))) 中用 (c~1 c~2) 替换 c
LC> subst (L (VC 1 "c") (A (Var (VC 0 "c")) (A (Var (VC 1 "c")) (A (Var (VC 2 "c"))
      (Var (VC 3 "c") ))))) (VC 0 "c") (A (Var (VC 1 "c")) (Var (VC 2 "c")))
LC> -- (\c~4. c~1 c~2 (c~4 (c~2 c~3)))
```

现在检查 η 归约：

```haskell
LC> eval $ a ^ (x ^ a ^ x # a) # a
LC> --- (\a. a)

LC> eval $ a ^ (x ^ b ^ x # a) # a
LC> --- (\a. (\b. a a))

LC>-- 计算 a*(a+b)
LC> eval $ (a ^ b ^ f ^ a # (x ^ ((b # f) # (a # f # x))))
LC>  # (f ^ x ^ f # (f # x))    -- 数 2
LC>  # (f ^ x ^ f # x)          -- 数 1

LC> --- (\f. (\x. f (f (f (f (f (f x)))))))
```

检查怎样确定项的自由变量列表：

```haskell
LC> free_vars $ (x^x^y)#(x#y#z)         -- [y,x,y,z]
LC> free_vars $ eval $ (x^x^y)#(x#y#z)  -- [y]
```

可以比较两个项，不计约束标识符的 α 改名：

```haskell
LC> term_equal_p (x^x^x#y) $ x^z^z#y  -- True
LC> term_equal_p (x^x^x#y) $ z^x^z#y  -- False
```

求值并打印“无穷”的项：

```haskell
LC> let y_comb = f^((p^p#p) # (c ^ f#(c#c))) in eval $ y_comb#c
LC> -- c (c (c (c (c (c (c (c (c (c (...))))))))))
```

== 更广泛的测试用例

```haskell
-- 通用的测试器
expectg (==) exp expected_result =
       exp == expected_result ||
       error ("Test case failure: Expected " ++ (show expected_result)
                ++ ", received: " ++ (show exp))
expect:: (Eq a,Show a) => a -> a -> Bool
expect = expectg (==)
expectd = expectg term_equal_p -- 测试时的比较不计 alpha 改名
notexpectd = expectg (\x y -> not $ term_equal_p x y)

free_var_tests = and [
   expect (map Var (free_vars $ x))  [x],
   expect (map Var (free_vars $ x^x)) [],
   expect (map Var (free_vars $ p#y#z)) [p,y,z],
   expect (map Var (free_vars $ x^x#y)) [y],
   expect (map Var (free_vars $ (x^x#y)#(x#y#z))) [y,x,y,z],
   expect (map Var (free_vars $ (x^x^x#y)#(x^y^x#y))) [y]
   ]

alpha_comparison_tests = and [
   expectd    x x,
   notexpectd x y,
   expectd    (x) x,
   expectd    x  ((x)),
   expectd    (x) ((x)),
   expectd    (a#b#(c)) ((a#b)#c),
   expectd    (((a#(b#c))#(q))#(p#f)) (a#(b#c)#q#(p#f)),
   notexpectd (a#(b#c)#q#(p#f)) (a#b#c#q#(p#f)),
   notexpectd (x^x) (x^y),
   expectd    (x^x) (y^y),
   expectd    (x^x^x) (y^y^y),
   notexpectd (x^(x#x)) $ y^(y#x),
   notexpectd (y^(y#x)) $ x^(x#x),
   expectd    (y^(y#x)) $ z^(z#x),
   notexpectd (x^y^(x#y)) $ f^f^(f#f),
   expectd    (x^x^(x#x)) $ f^f^(f#f),
   expectd    (x^y^(y#y)) $ f^f^(f#f),
   expectd    (f^x^f#x) $ f^x^f#x,
   notexpectd (f^x^f#x) $ f^x^x,
   expectd    (f^x^f#x) $ g^x^(g#x),
   expectd    (f^x^f#x) $ g^y^g#y,
   expectd    (g^y^g#y) $ f^x^f#x,
   notexpectd (g^y^g#x) $ f^x^f#x,
   notexpectd (f^x^f#x) (g^y^g#x)
   ]

subst_tests = and [
  expectd (subst (c^c)  (VC 1 "c") c) (z^z),
  expectd (subst (L (VC 1 "c") (A (Var (VC 0 "c")) (A (Var (VC 1 "c"))
                 (A (Var (VC 2 "c")) (Var (VC 3 "c") )))))
                 (VC 0 "c") (A (Var (VC 1 "c")) (Var (VC 2 "c"))))
        (a^(Var $ VC 1 "c")#(Var $ VC 2 "c")#
           (a#((Var $ VC 2 "c")#(Var $ VC 3 "c"))))
  ]

eval_tests = and [
   expectd (eval $ ((x^(a#b#x))#(a^a#b))) $
         (a#b#(p^p#b)),
   expectd (eval $ (((f^x^(f#x))#g)#z))
         (g#z),
   expectd (eval $ ((c^f^x^f#(c#f#x))#(f^x^x)))
         (f^f),
   expectd (((x^x#x)#(x^x#x)))
         ((p^p#p)#(q^q#q)),
   expectd (eval $ ((x^y)#((x^x#x)#(x^x#x))))
         y,
   expectd (eval $ ((x^y^(f#x#y#y))#(g#y)))
         (z^(f#(g#y)#z#z)),
   expectd (eval $ ((c^f^x^f#(c#f#x))#(f^x^(f#x))))
         (g^x^(g#(g#x))),
   expectd (eval $ a ^ (x ^ a ^ a # x) # (a # x))
         (a^b^(b#(a#x))),
   expectd (eval $ a ^ (x ^ a ^ x # a) # a)
         (z^z),
   expectd (eval $ a ^ (x ^ b ^ x # a) # a)
         (a^b^a#a)
   ]
mweval_tests = and [
   expectd (fst $ mweval $ ((x^(a#b#x))#(a^a#b))) $
         (a#b#(p^p#b)),
   expectd (fst $ mweval $ (((f^x^(f#x))#g)#z))
         (g#z),
   expectd (fst $ mweval $ ((c^f^x^f#(c#f#x))#(f^x^x)))
         (f^f),
   expectd (fst $ mweval $ ((x^y)#((x^x#x)#(x^x#x))))
         y,
   expectd (fst $ mweval $ ((x^y^(f#x#y#y))#(g#y)))
         (z^(f#(g#y)#z#z)),
   expectd (fst $ mweval $ ((c^f^x^f#(c#f#x))#(f^x^(f#x))))
         (g^x^(g#(g#x))),
   expectd (fst $ mweval $ a ^ (x ^ a ^ a # x) # (a # x))
         (a^b^(b#(a#x))),
   expectd (fst $ mweval $ a ^ (x ^ a ^ x # a) # a)
         (z^z),
   expectd (fst $ mweval $ a ^ (x ^ b ^ x # a) # a)
         (a^b^a#a),
   expect (show $ mweval $ a ^ (x ^ a ^ x # a) # a)
          "((\\a. a),[(\"beta\",(\\x. (\\a. x a)) a),(\"eta\",(\\a~1. a a~1))])"
   ]

all_tests = and [ free_var_tests, alpha_comparison_tests,
                  subst_tests, eval_tests, mweval_tests ]
```

== 另见

下面两个文件给出本 lambda 演算器的一些越来越不平凡的应用：

- `LC_basic.lhs`（已收入本文集的《基本的 lambda 演算算术》）：基本的 lambda 项，包括布尔值、条件、序对，以及 Church 数及其加法、乘法和乘幂。这个文件还给出了更多由 lambda 演算器作“代数推导”的例子。
- `LC_neg.lhs`（已收入本文集的《整数的四则运算：用 Haskell 演算器推导负数、减法与除法》）：前驱函数的几种推导；比较 Church 数的大小；负数及其加法、减法、乘法和除法。#footnote[译注　原文说“负数及其加减乘除不久将会加入”，它们后来已经加入。]

另见 #link("https://okmij.org/ftp/Computation/lambda-calc.html")（已收入本文集的《Lambda 演算与 lambda 演算器》）。
