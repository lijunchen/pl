#import "../common.typ": *

= 静动结合地保持平衡的多态二叉树 <oleg-stanamic-trees>

#note[原文：#link("https://okmij.org/ftp/Haskell/stanamically-balanced-trees.lhs")[A datatype of polymorphic stanamically balanced binary trees]，1.5 版，2003 年 4 月 26 日。标题中的 stanamically 是作者用 statically（静态地）和 dynamically（动态地）合成的词。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#stanamic-AVL")[Polymorphic stanamically balanced AVL trees]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

本文给出多态二叉树的数据类型。同一棵树的各个节点，可以带有任意类型的值。树的数据结构受平衡约束的制约：每个非叶节点的两个子节点，高度至多相差一。这里按照定义，节点的高度是子节点高度的最大值加 1，叶节点的高度是 0。

这种方法的主要特点，是融合了平衡约束的静态强制和动态强制。只要有可能，就由类型检查器来验证约束，把构造不平衡树的企图标记为类型错误。用户用构造子 `make_leaf` 和 `make_node` 组合不出不平衡的树。

静态地强制依赖类型约束，这固然好，但显然有局限。要验证类型约束，编译器就需要看到整个一连串的构造子应用。然而，这一连串应用也许要到运行时才能知道，而且可能取决于外部条件。怎样保证从用户输入的数据来构造二叉树的程序，不会返回不平衡的树？递归地构造树的函数，如果递归的深度要到运行时才知道，又怎样作类型检查？显然需要运行时检查。

下面的代码展示了静态检查与动态检查相结合的一种简单方法。默认执行静态检查。类型检查器不断抱怨无穷类型时，如果用户没法让它满意，就可以把类型检查分阶段，从而把检查推迟到运行时。我们把依赖类型装进存在类型的信封，以后再打开检查。对最终用户来说，这些手法差不多是透明的。构造节点时，用户调用的是同一个函数 `make_node`。它能静态检查就静态检查，否则就把检查推迟到运行时。

下面代码的另一个特点是未定义值的算术。未定义的值只要带有适当的类型，就可以加一，可以比较。事实上，我们这个树数据结构的高度就用底（bottom）来表示。下面这段取自 `uval` 求值函数的代码，演示了未定义类型的减法：

```haskell
instance (UNUM u) => UNUM (Succ u) where
    uval _ = 1 + (uval (undefined::u))
```

最后，代码还有一个特点，就是多态递归，它专门用来绕过单态限制。

应当提一提 GHCi 给我的一条特别贴切的错误消息：

```
langs/Haskell/statically-balanced-trees.hs:63:
My brain just exploded.
I can't handle pattern bindings for existentially-quantified constructors.
In the binding group
(BU (cv :: ct)) = check (uval au) (uval bu)
In the definition of `heightc':
let (BU (cv :: ct)) = check (uval au) (uval bu)
in BU $ (undefined :: Succ ct)
```

它的开头说：“我的脑子刚刚爆炸了。我处理不了存在量化的构造子的模式绑定。”当时大约是午夜，我已经筋疲力尽。我输入 `:r`，读到消息的第一行“我的脑子刚刚爆炸了”，便说：“可不是嘛，我也一样……”随即我从椅子上跳了起来，因为我意识到自己是在跟什么说话。我把 `let` 换成 `case`，错误就消失了。顺便说一句，这段代码又是未定义值算术的一个例子，它给存在类型的底的类型加一。

以下是文学式的 Haskell 代码。要运行它，请执行

```
ghci -fglasgow-exts -fallow-undecidable-instances /tmp/code-file.lhs
```

== 类型层面的自然数

要在编译时验证平衡条件，就需要适当的算术类型。我们选择了下面这种。应当强调，`Zero` 和 `Succ` 是类型构造子，并没有数据构造子。事实上，这些类型除底之外没有任何值。

```haskell
data Zero
data Succ a
type One = Succ Zero

class UNUM u where
   uval:: u -> Int
```

注意，`uval` 把类型转换成值。只要 `undefined` 带有适当的类型，就可以把 `uval` 应用于 `undefined`，得到正确的答案。

```haskell
instance UNUM Zero where
   uval _ = 0

instance (UNUM u) => UNUM (Succ u) where
   uval _ = 1 + (uval (undefined::u))
```

下面的数据类型 `BU` 是 `UNUM` 的运行时表示。所有的 `UNUM` 类型都有相同的值，就是底。因此，`BU` 值代表 `UNUM` 的类型，而不带它的值。不妨设想 `BU` 是相当紧凑的：它只需记录所包含的类型，而不必操心所包含的值。

```haskell
data BU = forall u. (UNUM u) => BU u
```

顺便说一句，下面的函数 `umake` 是 `uval` 的逆。函数 `uval` 把 `UNUM` 类型转换成 `Int` 值，函数 `umake` 则走相反的方向，从值到类型。这个函数以值的形式演示了类型算术。我们创建和解构的是类型，而值始终如一，都是 `undefined`。还应当指出，`umake` 用了多态递归，绕过了单态限制。

```haskell
umake 0 = BU (undefined::Zero)
umake n = case (umake (n-1)) of (BU (x::z)) -> BU $ (undefined::(Succ z))
--测试： case (umake 5) of (BU x) -> uval x
```

Tom Pledger 在后续的帖子中，建议把 `umake` 的结果记忆下来：

```haskell
umade = BU (undefined::Zero)
     : [BU (undefined::Succ z) | BU (x::z) <- umade]
umake n = umade!!n
```

== 平衡约束

下面的类 `HeightC` 表达平衡约束。这个类及其实例既作静态检查，也作动态检查。

```haskell
class HeightC lheight rheight pheight | lheight rheight -> pheight where
     heightc:: lheight -> rheight -> (Bool,pheight)
     heightc a b = (True,(undefined::pheight))

-- 约束的静态部分
instance HeightC Zero Zero (Succ Zero)
instance HeightC (Succ h) (Succ h) (Succ (Succ h))
instance HeightC h (Succ h) (Succ (Succ h))
instance HeightC (Succ h) h (Succ (Succ h))
```

下面的实例作动态检查。它打开装有推迟了的类型的存在信封，作检查，再把结果放回信封。可以说，我们把类型检查分了阶段。

```haskell
instance HeightC BU BU BU where
    heightc a@(BU au) b@(BU bu) =
         case  check (uval au) (uval bu) of
          (BU (cv::ct)) -> (True, BU $ (undefined::(Succ ct)))
      where
        check av bv | av == bv = a
        check av bv | av == (bv + 1) = a
        check av bv | bv == (av + 1) = b
```

== 多态的树

下面的声明引入多态的树数据类型。

```haskell
data Nil = Nil deriving Show
data Leaf v h l r = Leaf v h
data Node v h l r = Node v h l r

class BBTree ntype vtype ht lchildtype rchildtype where
    left::    ntype vtype ht lchildtype rchildtype -> lchildtype
    right::   ntype vtype ht lchildtype rchildtype -> rchildtype
    is_leaf:: ntype vtype ht lchildtype rchildtype -> Bool
    value::   ntype vtype ht lchildtype rchildtype -> vtype
    reheight::(UNUM ht) =>
              ntype vtype ht lchildtype rchildtype ->
              ntype vtype BU lchildtype rchildtype
    height:: ntype vtype ht lchildtype rchildtype -> ht
    height _ = (undefined::ht)

-- 静态定型的叶
instance BBTree Leaf vtype Zero Nil Nil where
    value (Leaf v h) = v
    is_leaf = const True
    reheight (Leaf v h) = (Leaf v (BU h))

-- 动态定型的叶
instance BBTree Leaf vtype BU Nil Nil where
    value (Leaf v h) = v
    is_leaf = const True
    height (Leaf v h) = h

-- 静动结合定型的节点
instance BBTree Node vtype height lchildtype rchildtype where
    is_leaf = const False
    value (Node v h a b) = v
    left (Node v h a b) = a
    right (Node v h a b) = b
    reheight (Node v h a b) = (Node v (BU h) a b)
    height (Node v h a b) = h
```

构造子：

```haskell
make_leaf:: vtype -> Leaf vtype Zero Nil Nil
make_leaf v = Leaf v (undefined::Zero)

make_node:: (BBTree lnt lvt lh cl cr, BBTree rnt rvt rh cl' cr',
             HeightC lh rh ph)
           => vtype -> (lnt lvt lh cl cr) -> (rnt rvt rh cl' cr') ->
           Node vtype ph (lnt lvt lh cl cr) (rnt rvt rh cl' cr')
make_node v l r = let (c,h) = heightc (height l) (height r)
                  in if c then Node v h l r else error "balance error"
```

把这些树做成 `Show` 类的实例，以便有东西可看。

```haskell
instance (Show vtype, BBTree Leaf vtype height Nil Nil) =>
         Show (Leaf vtype height Nil Nil)
  where
    show = show . value

instance (Show vtype, BBTree Node vtype height lchildtype rchildtype,
          Show lchildtype, Show rchildtype)
          =>
        Show (Node vtype height lchildtype rchildtype)
  where
     show x = "[" ++ (show $ value x) ++ ": " ++ (show $ left x)
               ++ "," ++ (show $ right x) ++ "]\n"
```

== 例子

下面的例子，展现这些树真正的多态性质。

```haskell
leaf1 = make_leaf 'a'
leaf2 = make_leaf (1::Int)
tree1 = make_node "b" leaf1 leaf2
tree2 = make_node (Just 'a') tree1 leaf1
```

要打印出其中任何一棵树，可以对它调用 `show`，也可以在 GHCi 提示符下直接输入 `leaf1`、`tree1` 等等。

可是，如果尝试下面的定义，

```haskell
tree3 = make_node False tree2 leaf1
```

编译时就会得到类型错误：

```
No instance for (HeightC (Succ (Succ Zero)) Zero ph)
arising from use of `make_node' at stanamically-balanced-trees.lhs:222
In the definition of `tree3': make_node False tree2 leaf1
```

这条错误告诉我们，有人企图构造不平衡的节点，它的两个子节点高度分别为二和零。

前面说过，静态检查有时限制太严，不够用。例如，假设我们想写一个函数，构造满二叉树。第一次尝试可以是这样：

```haskell
make_bbtree1 n = makeit n 0
where
makeit 0 counter = make_leaf counter
makeit n counter = make_node counter (makeit n' c') (makeit n' (c'+1))
where
n' = n -1
c' = 2*counter
```

可惜，它通不过类型检查。首先会得到由单态限制引起的错误。即使设法绕过了它（下面就这样做），还是会得到关于无穷类型的错误消息。编译器无法静态地判断 `(makeit n' c')` 和 `(makeit n' (c'+1))` 构造的树高度相同。的确，树的高度是 `n` 的函数，而 `n` 是运行时的值。显然需要运行时检查。

要把静态检查推迟到运行时，就需要把类型装进信封：

```haskell
data BW = forall ntype vtype lchildtype rchildtype .
        (Show (ntype vtype BU lchildtype rchildtype),
           BBTree ntype vtype BU lchildtype rchildtype) =>
       BW (ntype vtype BU lchildtype rchildtype)
```

现在可以把函数写成这样：

```haskell
make_bbtree2 n = makeit n 0
  where
    makeit 0 counter = BW $ reheight $ make_leaf counter
    makeit n counter = case (wlk,wrk) of
                        (BW lk, BW rk) -> BW $ make_node counter lk rk
      where
       wlk = (makeit n' c')
       wrk = (makeit n' (c'+1))
       n' = n -1
       c' = 2*counter
```

现在它通过了类型检查，而且真的能工作：

```haskell
bwshow (BW t) = show t
bwh (BW t) = height t
```

可以试试 `bwshow $ make_bbtree2 1` 和 `bwshow $ make_bbtree2 5`。

应当指出，调用 `make_node counter lk rk` 与上面 `tree2` 中的 `make_node` 形式完全相同。然而，后者作静态检查，前者则动态地检查高度。

要看看动态检查是否真的有效，假设我们把 `make_bbtree` 写成了下面这样（带有一个小小的笔误）：

```haskell
make_bbtree3 n = makeit n 0
  where
    makeit 0 counter = BW $ reheight $ make_leaf counter
    makeit n counter = case (wlk,wrk) of
                        (BW lk, BW rk) -> BW $ make_node counter lk rk
       where
       wlk = (makeit n' c')
       wrk = (makeit 0 (c'+1))
       n' = n -1
       c' = 2*counter
```

如果试试 `bwshow$ make_bbtree3 3`，就会得到运行时异常，提醒我们违反了平衡条件。
