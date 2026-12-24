#import "../common.typ": *

= 先买后付：把带环的非确定性自动机确定化 <oleg-ccard-dfa>

#note[原文：#link("https://okmij.org/ftp/Haskell/CCard-transform-DFA.lhs")[Transformations of cyclic graphs and the Credit Card Transform]，1.3 版，2002 年 8 月 18 日；较早的版本于 2002 年 8 月 8 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#ccard-transform")[Pure-functional transformations of cyclic graphs and the Credit Card Transform]（已收入本文集的《用 Haskell 讲算法与数据结构》）。]

在纯的非严格语言中，环无疑会给图的变换带来困难。源图中有环，就需要设法给遍历过的节点作标记；可是我们不能修改节点，甚至不能用泛型的（即 derived 的）相等运算符来比较节点。目标图中有环，就需要跟踪已经构造好的节点，以便把环闭合。显而易见的办法是使用状态单子和 `IORef`。还有一种不用单子的办法，它不那么显而易见：看起来，节点建成之前，无法把它加进已建节点的字典；这意味着，构造节点的后代时，不能使用更新过的字典，而后代正需要更新过的字典才能链接回来。不过，这个难题可以用#emph[信用卡变换]（又名“先买后付”变换）来克服。为避免触底（撞上 `⊥`），只需在“到期日”之前“付款”。

为了说明，考虑这样的问题：打印非确定性有限自动机（NFA），并把它变换成确定性有限自动机（DFA）。NFA 和 DFA 都用带环的图来表示。Haskell 和 Haskell-Cafe 邮件列表上讨论过这个问题，所说的自动机用来识别二元字母表上的串。

```haskell
module CCardFA where

import Data.List
```

== 自动机的表示

二元字母表上的自动机，其状态是这样的数据结构：

```haskell
data FaState l =
      FaState {label :: l, acceptQ :: Bool,
               trans0:: [FaState l],
               trans1:: [FaState l]}
```

各个字段的含义显而易见。`label` 用于打印和比较状态；标志 `acceptQ` 表明状态是否为终结状态。`FaState` 一般可以表示非确定性自动机，因此转移是状态的#emph[列表]。

于是，自动机就是起始状态的列表。

```haskell
type FinAu l = [FaState l]
```

例如，与正则表达式 `0*(0(0+1)*)*` 等价的自动机，可以用从正则表达式到 NFA 的直截了当的翻译来定义：

```haskell
dom18 = [one]
   where one = FaState 1 True [one,two] []
         two = FaState 2 True [two,one] [one,two]
```

要能比较并打印自动机及其状态：

```haskell
instance (Ord l,Show l) => Eq (FaState l) where
    (FaState l1 _ _ _) == (FaState l2 _ _ _) = l1 == l2
```

不过，打印 `FaState` 有一点小麻烦。例如，自动机 `dom18` 中标签为 1 的状态引用了自己。如果盲目地“跟着链接走”，就会永远循环下去。因此，必须跟踪已经打印过的状态。这种出现检查需要一个数据结构，它具有下面这些含义明显的操作：

```haskell
class OCC occ where
    empty:: occ a
    seenp:: (Eq a) => a -> occ a -> Bool -- 出现检查谓词
    put::  a -> occ a -> occ a           -- 加入一项
```

本文用列表来实现这个数据结构。将来可以从 Edison 汇集库中引入更讲究的东西：

```haskell
instance OCC [] where
    empty = []
    seenp = elem
    put = (:)
```

现在可以打印自动机了。更准确地说，是按深度优先、先序的次序遍历相应的图，并跟踪已经打印过的状态。数据 `states_seen` 累积显示过的状态，因此可以确信每个状态只打印一次，从而避免循环。

```haskell
instance (Ord l,Show l) => Show (FaState l) where
    show state = "{@" ++ showstates [state] (empty::[FaState l]) "@}"
         where
           -- showstates worklist seen_states suffix
         showstates [] states_seen suffix = suffix
         showstates (st:rest) states_seen suffix
             | st `seenp` states_seen = showstates rest states_seen suffix
         showstates (st@(FaState l accept t0 t1):rest) states_seen suffix =
             showstate st
                   $ showstates (t0++t1++rest) (st `put` states_seen) suffix

         showstate (FaState l accept t0 t1) suffix
                   = "{State " ++ (show l) ++
                   " " ++ (show accept) ++ " " ++ (show $ map label t0) ++
                   " " ++ (show $ map label t1) ++ "}" ++ suffix
```

现在，

```haskell
CCardFA> print dom18 -- 打印出
CCardFA> [{@{State 1 True [1,2] []}{State 2 True [2,1] [1,2]}@}]
```

自动机的接受函数可以写作如下形式。函数接受起始状态的列表，以及布尔字母表上的串；如果接受这个串，就返回 `True`。

```haskell
finAuAcceptStringQ start_states str =
        foldr (\l seed -> acceptP l str || seed) False start_states
  where acceptP (FaState _ acceptQ _ _) [] = acceptQ
        acceptP (FaState _ _ t0 t1) (s:rest) =
                finAuAcceptStringQ (if s then t1 else t0) rest
```

要测试自动机，可以试试

```haskell
test1= finAuAcceptStringQ dom18 $ map (>0) [0,1,0,1]
test2= finAuAcceptStringQ dom18 $ map (>0) [1,1,0,1]
test3= finAuAcceptStringQ dom18 [True]
test4= finAuAcceptStringQ dom18 [False]
```

== 从 NFA 到 DFA

现在可以写 NFA 到 DFA 的转换，即 NFA 的确定化。这里实现教科书上的算法，追踪 NFA 状态的集合。所得 DFA 的一个状态，对应于 NFA 状态的一个列表。DFA 一般是带环的图，环的长度常常是 1（引用自身的节点）。要能够在构造 DFA 状态时“链接回来”，就必须记住已经构造好的状态。这需要一个数据结构，即状态的字典：

```haskell
class StateDict sd where
    emptyd :: sd (l,FaState l)
    locate :: (Eq l) => l -> sd (l,FaState l) -> Maybe (FaState l)
    putd   :: (l,FaState l) -> sd (l,FaState l) -> sd (l,FaState l)
```

眼下用关联列表来实现这个字典。如果性能要紧，可以用 Edison 中更讲究的字典。

```haskell
instance StateDict [] where
    emptyd = []
    locate = lookup
    putd   = (:)
```

NFA 到 DFA 转换的工作，由下面的函数 `determinize_cc` 来做。它接受 NFA 状态的列表，以及已建状态的字典，返回序对 `([dfa_state],updated_dictionary)`，其中 `[dfa_state]` 是单元素列表。

```haskell
-- [nfa_state] -> dictionary_of_seen_states ->
--                ([dfa_state],updated_dictionary)
-- [dfa_state] 是单元素列表
determinize_cc states converted_states =
      -- 首先查缓存，看状态是否已经建好
      case  dfa_label `locate` converted_states of
      Nothing -> build_state
      Just dfa_state -> ([dfa_state],converted_states)
  where
      -- [NFA_labels] -> DFA_labels
      det_labels = sort . nub . (map label)
      dfa_label  = det_labels states

      -- 求出 [nfa_state] 读入 0 和 1 之后的 NFA 后继
      (t0_followers,t1_followers) =
              foldr (\st (f0,f1) -> (trans0 st ++ f0, trans1 st ++ f1))
                    ([],[]) states
      acceptQ'    = or (map acceptQ states)

      -- 真正构造 dfa 状态，返回 ([dfa_state],updated_cache)
      build_state = let
         -- 注意，dfa_state 在“下面”才计算
         converted_states1 = (dfa_label,dfa_state) `putd` converted_states
         (t0', converted_states2) =
                 (determinize_cc t0_followers converted_states1)
         (t1', converted_states3) =
                 (determinize_cc t1_followers converted_states2)
         dfa_state =
              (FaState dfa_label acceptQ' t0' t1')
         in ([dfa_state],converted_states3)
```

NFA 到 DFA 变换器的前端：

```haskell
finAuDeterminize states = fst $ determinize_cc states []
```

== 信用卡变换的核心

信用卡变换的核心，是上面代码中的这一句：

```haskell
converted_states1 = (dfa_label,dfa_state) `putd` converted_states
```

这一句把尚未建成的 `dfa_state` 加进字典 `converted_states`，而 `dfa_state` 的计算就写在它下面几行处。由于 `(,)` 对参数是非严格的，`locate` 对结果也是非严格的，只凭一句“以后付款”的许诺就能蒙混过关。注意，`dfa_state` 的计算需要 `t0'` 和 `t1'`，而它们又依赖 `converted_states1`。可见这个结能够打好：先许诺计算一个状态，把这个许诺加进已建状态的字典，再用更新过的字典来构造后代。Haskell 是非严格语言，因此不需要为许诺做任何特别的事：在 Haskell 中，每个计算默认都是许诺。

可以打印 `dom18` 的 DFA，看看得到了什么：

```haskell
CCardFA> finAuDeterminize dom18
CCardFA>-- 显示出
CCardFA> [{@{State [1]   True  [[1,2]] [[]]   }
CCardFA>    {State [1,2] True  [[1,2]] [[1,2]]}
CCardFA>    {State []    False [[]]    [[]]   }@}]
```

它的确是 DFA（而且恰好是最小的），识别 `(0+1)* - 1(0+1)*`。

可以用同一个函数 `finAuAcceptStringQ` 来运行确定化之后的自动机：

```haskell
test1' = finAuAcceptStringQ (finAuDeterminize dom18) $ map (>0) [0,1,0,1]
test2' = finAuAcceptStringQ (finAuDeterminize dom18) $ map (>0) [1,1,0,1]
```

再看一个例子：

```haskell
dom19 = [one,two]
    where one = FaState 1 True [two] []
          two = FaState 2 True [one] [one]
```

```haskell
CCardFA> finAuDeterminize dom19
CCardFA> -- 显示出
CCardFA> [{@{State [1,2] True  [[1,2]] [[1]] }
CCardFA>    {State [1]   True  [[2]]   [[]]  }
CCardFA>    {State [2]   True  [[1]]   [[1]] }
CCardFA>    {State []    False [[]]    [[]]  }@}]
```

它识别 `(0+1)* - (0+1)*11(0+1)*`。

最后是一个带“菱形”环的例子：

```haskell
dom20 = [zero]
  where zero = FaState 0 False [one]   [two]
        one  = FaState 1 False [three] [four]
        two  = FaState 2 False [four,five] [four]
        three= FaState 3 True  []  []
        four = FaState 4 True  [two]  [two]
        five = FaState 5 True  [] []
```

```haskell
CCardFA> print dom20
CCardFA> print $ finAuDeterminize dom20
```

关于用不动点组合子给#emph[向前的链接]打结的另一个例子，见

#link("http://www.mail-archive.com/haskell@haskell.org/msg10687.html")
