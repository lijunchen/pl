#import "../common.typ": *

= 从 Paxos 到 BFT <matklad-from-paxos-to-bft>

#note[原文：#link("https://matklad.github.io/2022/10/03/from-paxos-to-bft.html")[From Paxos to BFT]，2022 年 10 月 3 日发布。]

本文是 #link("https://matklad.github.io/2020/11/01/notes-on-paxos.html")[Paxos 笔记]的续篇。同样，这里的首要目标是让我自己详细地理解 BFT 共识算法为什么有效。它对别人也许有用，也许没用！那篇关于 Paxos 的文章是预备知识，最好现在就去读，明天再回到本文 :)

还请注意，关于 Paxos 的那篇大体上是对 Lamport 讲座的直接转述，而本文则是一锅大杂烩：Liskov 与 Castro 最初的 BFT 论文、我自己的思考，以及对#link("https://lamport.azurewebsites.net/tla/byzpaxos.html")[这份形式化]的匆匆一瞥。因此，这里没有错误的概率相当低。

== 什么是 BFT？

BFT 代表拜占庭容错（Byzantine Fault Tolerant）共识。与 Paxos 类似，我们设想一个由计算机组成的分布式系统，它们通过有故障的网络通信，网络可以任意地重排、延迟和丢弃消息。我们希望计算机从一组可能的值中，就某个具体的选择达成一致，使任意两台计算机都选取相同的值。但与 Paxos 不同，我们还假设计算机自身也可能有故障或怀有恶意。所以，我们在坏事的清单上加上一条新的。除了重排、重复、延迟和丢弃之外，还可以凭空捏造出假消息。

当然，如果可以伪造绝对任意的消息，就不可能达成共识：每台机器都生活在自己唯我论的世界中，与其他每台机器的世界可能毫无相似之处。所以有一条限制：消息由发送者以密码学方式签名，并假设有故障的节点不可能冒充无故障的节点。

我们还能达成共识吗？能，只要对每 `f` 个有故障的、恶意的节点，至少有 `2f + 1` 个诚实的节点。

与关于 Paxos 的那篇文章类似，我们会把这个直觉表达为关于状态机轨迹的精确数学陈述。

== 重温 Paxos

我们的计划是从普通的 Paxos 开始，然后给它打补丁，允许拜占庭行为。上一次我们得到的是：

#listing(cap: [Paxos])[
```
集合：
  𝔹       -- 带编号的轮次集合（例如 ℕ）
  𝕍       -- 任意的值集合
  𝔸       -- 接受者的有限集合
  ℚ ∈ 2^𝔸 -- 法定集合的集合

  -- 四个子阶段各自的消息集合
  Msgs1a ≡ {type: {"1a"}, bal: 𝔹}

  Msgs1b ≡ {type: {"1b"}, bal: 𝔹, acc: 𝔸,
            vote: {bal: 𝔹, val: 𝕍} ∪ {null}}

  Msgs2a ≡ {type: {"2a"}, bal: 𝔹, val: 𝕍}

  Msgs2b ≡ {type: {"2b"}, bal: 𝔹, val: 𝕍, acc: 𝔸}

假设：
  ∀ q1, q2 ∈ ℚ: q1 ∩ q2 ≠ {}

变量：
  -- 到目前为止所发送的全部消息的集合
  msgs ∈ 2^(Msgs1a ∪ Msgs1b ∪ Msgs2a ∪ Msgs2b)

  -- 把接受者映射到轮次编号或 -1 的函数
  -- maxBal :: 𝔸 -> 𝔹 ∪ {-1}
  maxBal ∈ (𝔹 ∪ {-1})^𝔸

  -- 把接受者映射到其最后一次投票的函数
  -- lastVote :: 𝔸 -> {bal: 𝔹, val: 𝕍} ∪ {null}
  lastVote ∈ ({bal: 𝔹, val: 𝕍} ∪ {null})^𝔸

Send(m) ≡ msgs' = msgs ∪ {m}

Safe(b, v) ≡
  ∃ q ∈ ℚ:
  let
    qmsgs  ≡ {m ∈ msgs: m.type = "1b" ∧ m.bal = b ∧ m.acc ∈ q}
    qvotes ≡ {m ∈ qmsgs: m.vote ≠ null}
  in
      ∀ a ∈ q: ∃ m ∈ qmsgs: m.acc = a
    ∧ (  qvotes = {}
       ∨ ∃ m ∈ qvotes:
             m.vote.val = v
           ∧ ∀ m1 ∈ qvotes: m1.vote.bal <= m.vote.bal)

Phase1a(b) ≡
    maxBal' = maxBal
  ∧ lastVote' = lastVote
  ∧ Send({type: "1a", bal: b})

Phase1b(a) ≡
  ∃ m ∈ msgs:
      m.type = "1a" ∧ maxBal(a) < m.bal
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1
                            then m.bal - 1
                            else maxBal(a1)
    ∧ lastVote' = lastVote
    ∧ Send({type: "1b", bal: m.bal, acc: a, vote: lastVote(a)})

Phase2a(b, v) ≡
   ¬∃ m ∈ msgs: m.type = "2a" ∧ m.bal = b
  ∧ Safe(b, v)
  ∧ maxBal' = maxBal
  ∧ lastVote' = lastVote
  ∧ Send({type: "2a", bal: b, val: v})

Phase2b(a) ≡
  ∃ m ∈ msgs:
      m.type = "2a" ∧ maxBal(a) < m.bal
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1 then m.bal else maxBal(a1)
    ∧ lastVote' = λ a1 ∈ 𝔸: if a = a1
                              then {bal: m.bal, val: m.val}
                              else lastVote(a1)
    ∧ Send({type: "2b", bal: m.bal, val: m.val, acc: a})

Init ≡
    msgs = {}
  ∧ maxBal   = λ a ∈ 𝔸: -1
  ∧ lastVote = λ a ∈ 𝔸: null

Next ≡
    ∃ b ∈ 𝔹:
        Phase1a(b) ∨ ∃ v ∈ 𝕍: Phase2a(b, v)
  ∨ ∃ a ∈ 𝔸:
        Phase1b(a) ∨ Phase2b(a)

chosen ≡
  {v ∈ V: ∃ q ∈ ℚ, b ∈ 𝔹: AllVotedFor(q, b, v)}

AllVotedFor(q, b, v) ≡
  ∀ a ∈ q: (a, b, v) ∈ votes

votes ≡
  let
    msgs2b ≡ {m ∈ msgs: m.type = "2b"}
  in
    {(m.acc, m.bal, m.val): m ∈ msgs2b}
```
]

总的想法是，加入一些“邪恶的”接受者 𝔼，允许它们发送任意的消息，同时确保“善良的”接受者子集继续运行 Paxos。使这件事复杂的是，我们不知道哪些接受者是好的，哪些是坏的。所以，我们的设定如下：

```
集合：
  𝔹       -- 带编号的轮次集合（例如 ℕ）
  𝕍       -- 任意的值集合
  𝔸       -- 善良接受者的有限集合
  𝔼       -- 邪恶接受者的有限集合
  𝔸𝔼 ≡ 𝔸 ∪ 𝔼 -- 所有的接受者
  ℚ ∈ 2^𝔸𝔼 -- 法定集合的集合

  Msgs1a ≡ {type: {"1a"}, bal: 𝔹}

  Msgs1b ≡ {type: {"1b"}, bal: 𝔹, acc: 𝔸𝔼,
            vote: {bal: 𝔹, val: 𝕍} ∪ {null}}

  Msgs2a ≡ {type: {"2a"}, bal: 𝔹, val: 𝕍}

  Msgs2b ≡ {type: {"2b"}, bal: 𝔹, val: 𝕍, acc: 𝔸𝔼}

假设：
  𝔼 ∩ 𝔸 = {}
  ∀ q1, q2 ∈ ℚ: q1 ∩ q2 ∩ 𝔸 ≠ {}
```

以前，法定集合的条件是“任意两个法定集合都有一个共同的接受者”，现在则是“任意两个法定集合都有一个共同的善良接受者”。另一种说法是“拜占庭法定集合是普通法定集合的超集”，这对应于如下直觉：我们在运行普通的 Paxos，只是另有一些邪恶的家伙，我们设法无视他们。对 Paxos，我们允许在总共 `2f + 1` 个节点中有 `f` 个故障，法定集合的大小为 `f+1`。对拜占庭 Paxos，会有 `3f + 1` 个节点，其中 `f` 个是拜占庭节点，法定集合的大小为 `2f+1`。如前所述，如果忘掉那些拜占庭的家伙，得到的恰好是普通 Paxos 中 `2f + 1` 个里取 `f + 1` 个的图景。

下一步是确定拜占庭节点的行为。它们可以发送任何消息，只要自己是作者：

```
Byzantine(a) ≡
      ∃ b ∈ 𝔹:             Send({type: "1a", bal: b})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2a", bal: b, val: v})
    ∨ ∃ b1, b2 ∈ 𝔹, v ∈ 𝕍: Send({type: "1b", bal: b1, acc: a,
                                  vote: {bal: b2, val: v}})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2b", bal: b, val: v, acc: a})
  ∧ maxBal' = maxBal
  ∧ lastVote' = lastVote
```

也就是说，拜占庭接受者可以随时发送任何 `1a` 或 `2a` 消息，而对 `1b` 和 `2b`，作者必须相符。

什么会出问题？最明显的是 `Phase2b`，即投票。在 Paxos 中，接受者一收到 `2a` 消息，就为它投票。Paxos 的正确性取决于我们在发送 `2a` 消息之前所作的 `Safe` 检查，但拜占庭节点可以发送任意的 `2a`。

这里的解决办法很自然：接受者不盲目信任 `2a` 消息，而是自己再检查一遍安全性条件，如果不成立，就拒绝这条消息：

#listing(highlight: "4")[
```
Phase2b(a) ≡
  ∃ m ∈ msgs:
      m.type = "2a" ∧ maxBal(a) < m.bal
    ∧ Safe(m.bal, m.val)
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1 then m.bal else maxBal(a1)
    ∧ lastVote' = λ a1 ∈ 𝔸: if a = a1
                              then {bal: m.bal, val: m.val}
                              else lastVote(a1)
    ∧ Send({type: "2b", bal: m.bal, val: m.val, acc: a})
```
]

在实现方面，这意味着当协调者发送 `2a` 时，还要附上能证明 `2a` 安全的 `1b` 消息。但在规格说明中，为简单起见，可以直接假设所有消息都是广播的。理想情况下，要正确地建模，还应当对每个接受者怎样得知新消息建模，以确保不会混入关于某条消息#emph[没有]发送的否定式推理，但我们在这里避开这一点。

然而，只是重新检查安全性，并不能完全解决问题。在某一轮中，可能有好几个值都是安全的（事实上，在第一轮中任何值都是安全的），而协调者 / `2a` 消息的职责，恰恰是选取一个值来打破平局。在我们的情形中，拜占庭协调者可以为不同的有效值发送两条 `2a`。

在这里，我们要对算法作唯一一处不平凡的修改。正如 `Safe` 条件是 Paxos 的核心，`Confirmed` 条件就是这里的核心。

基本上，我们预期好的协调者只发送一条 `2a` 消息，而坏的可以发送许多条。我们想以某种方式区分这两种情形。一种办法是在接受者之间广播对 `2a` 的确认（ACK）。如果我收到了一条 `2a` 消息，检查过其中的值是安全的，并且知道其他所有人都收到了同一条 `2a` 消息，那么就可以安全地为这个值投票。

所以，我们引入一种新的消息类型 `2ac`，用来确认有效的 `2a` 消息：

```
Msgs2ac ≡ {type: {"2ac"}, bal: 𝔹, val: 𝕍, acc: 𝔸}
```

自然，邪恶的接受者可以确认任何东西：

#listing(highlight: "6")[
```
Byzantine(a) ≡
      ∃ b ∈ 𝔹:             Send({type: "1a", bal: b})
    ∨ ∃ b1, b2 ∈ 𝔹, v ∈ 𝕍: Send({type: "1b", bal: b1, acc: a,
                                 vote: {bal: b2, val: v}})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2a", bal: b, val: v})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2ac", bal: b, val: v, acc: a})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2b", bal: b, val: v, acc: a})
  ∧ maxBal' = maxBal
  ∧ lastVote' = lastVote
```
]

但是，如果得到一个法定集合的确认，就可以确信在给定的轮次中不会确认其他值（每个善良的接受者在一轮中至多确认一条消息（为此我们也需要一点状态））。

```
Confirmed(b, v) ≡
  ∃ q ∈ ℚ: ∀ a ∈ q: {type: "2ac", bal: b, val: v, acc: a} ∈ msgs
```

把到目前为止的一切合在一起，就得到

#listing(cap: [还不是 BFT 的 Paxos], highlight: "5-7,15,20-21,35-38,42-43,57-65,76-86,90")[
```
集合：
  𝔹          -- 带编号的轮次集合（例如 ℕ）
  𝕍          -- 任意的值集合
  𝔸          -- 接受者的有限集合
  𝔼          -- 邪恶接受者的有限集合
  𝔸𝔼 ≡ 𝔸 ∪ 𝔼 -- 所有接受者的集合
  ℚ ∈ 2^𝔸𝔼   -- 法定集合的集合

  Msgs1a ≡ {type: {"1a"}, bal: 𝔹}

  Msgs1b  ≡ {type: {"1b"}, bal: 𝔹, acc: 𝔸,
             vote: {bal: 𝔹, val: 𝕍} ∪ {null}}

  Msgs2a  ≡ {type: {"2a"}, bal: 𝔹, val: 𝕍}
  Msgs2ac ≡ {type: {"2ac"}, bal: 𝔹, val: 𝕍, acc: 𝔸}

  Msgs2b  ≡ {type: {"2b"}, bal: 𝔹, val: 𝕍, acc: 𝔸}

假设：
  𝔼 ∩ 𝔸 = {}
  ∀ q1, q2 ∈ ℚ: q1 ∩ q2 ∩ 𝔸 ≠ {}

变量：
  -- 到目前为止所发送的全部消息的集合
  msgs ∈ 2^(Msgs1a ∪ Msgs1b ∪ Msgs2a ∪ Msgs2ac ∪ Msgs2b)

  -- 把接受者映射到轮次编号或 -1 的函数
  -- maxBal :: 𝔸 -> 𝔹 ∪ {-1}
  maxBal ∈ (𝔹 ∪ {-1})^𝔸

  -- 把接受者映射到其最后一次投票的函数
  -- lastVote :: 𝔸 -> {bal: 𝔹, val: 𝕍} ∪ {null}
  lastVote ∈ ({bal: 𝔹, val: 𝕍} ∪ {null})^𝔸

  -- 把接受者映射到它们确认为安全的值的函数
  -- confirm :: (𝔸, 𝔹) -> 𝕍 ∪ {null}
  confirm ∈ (𝕍 ∪ {null})^(𝔸 × 𝔹)

Send(m) ≡ msgs' = msgs ∪ {m}

Confirmed(b, v) ≡
  ∃ q ∈ ℚ: ∀ a ∈ q: {type: "2ac", bal: b, val: v, acc: a} ∈ msgs

Safe(b, v) ≡
  ∃ q ∈ ℚ:
  let
    qmsgs  ≡ {m ∈ msgs: m.type = "1b" ∧ m.bal = b ∧ m.acc ∈ q}
    qvotes ≡ {m ∈ qmsgs: m.vote ≠ null}
  in
      ∀ a ∈ q: ∃ m ∈ qmsgs: m.acc = a
    ∧ (  qvotes = {}
       ∨ ∃ m ∈ qvotes:
             m.vote.val = v
           ∧ ∀ m1 ∈ qvotes: m1.vote.bal <= m.vote.bal)

Byzantine(a) ≡
      ∃ b ∈ 𝔹:             Send({type: "1a", bal: b})
    ∨ ∃ b1, b2 ∈ 𝔹, v ∈ 𝕍: Send({type: "1b", bal: b1, acc: a,
                                 vote: {bal: b2, val: v}})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2a", bal: b, val: v})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2ac", bal: b, val: v, acc: a})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2b", bal: b, val: v, acc: a})
  ∧ maxBal' = maxBal
  ∧ lastVote' = lastVote
  ∧ confirm' = confirm

Phase1b(a) ≡
  ∃ m ∈ msgs:
      m.type = "1a" ∧ maxBal(a) < m.bal
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1
                            then m.bal - 1
                            else maxBal(a1)
    ∧ lastVote' = lastVote
    ∧ confirm' = confirm
    ∧ Send({type: "1b", bal: m.bal, acc: a, vote: lastVote(a)})

Phase2ac(a) ≡
  ∃ m ∈ msgs:
      m.type = "2a"
    ∧ confirm(a, m.bal) = null
    ∧ Safe(m.bal, m.val)
    ∧ maxBal' = maxBal
    ∧ lastVote' = lastVote
    ∧ confirm' = λ a1 ∈ 𝔸, b1 \in 𝔹:
                 if a = a1 ∧ b1 = m.bal then m.val else confirm(a1, b1)
    ∧ Send({type: "2ac", bal: m.bal, val: m.val, acc: a})

Phase2b(a) ≡
  ∃ b ∈ 𝔹, v ∈ 𝕍:
      Confirmed(b, v)
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1 then m.bal else maxBal(a1)
    ∧ lastVote' = λ a1 ∈ 𝔸: if a = a1
                              then {bal: m.bal, val: m.val}
                              else lastVote(a1)
    ∧ confirm' = confirm
    ∧ Send({type: "2b", bal: m.bal, val: m.val, acc: a})

Init ≡
    msgs = {}
  ∧ maxBal   = λ a ∈ 𝔸: -1
  ∧ lastVote = λ a ∈ 𝔸: null
  ∧ confirm = λ a ∈ 𝔸, b ∈ 𝔹: null

Next ≡
    ∃ a ∈ 𝔸:
        Phase1b(a) ∨ Phase2ac(a) ∨ Phase2b(a)
  ∨ ∃ a ∈ 𝔼:
        Byzantine(a)

chosen ≡
  {v ∈ V: ∃ q ∈ ℚ, b ∈ 𝔹: AllVotedFor(q, b, v)}

AllVotedFor(q, b, v) ≡
  ∀ a ∈ q: (a, b, v) ∈ votes

votes ≡
  let
    msgs2b ≡ {m ∈ msgs: m.type = "2b"}
  in
    {(m.acc, m.bal, m.val): m ∈ msgs2b}
```
]

在上面，我还去掉了 `1a` 和 `2a` 阶段，因为拜占庭接受者反正可以发送任意的消息（为了活跃性，我们会需要显式的 `1a`/`2a`，但这里不讨论）。

概念上最重要的补充是 `Phase2ac`：如果接受者收到某一轮的一条新的、带有安全值的 `2a` 消息，只要之前没有发送过确认，就发出确认。于是在 `Phase2b` 中，就可以为已确认的值投票：法定集合的确认既保证这个值在这一轮是安全的，又保证它是这一轮中唯一可以为之投票的值（同一轮中不可能确认两个不同的值，因为任意两个法定集合都有一个共同的诚实接受者）。这#emph[差一点]就行了，但仍有一个问题。你能看出来吗？

问题出在 `Safe` 条件中。回想一下，`Safe` 条件的目标是为轮次 `b` 选取一个值 `v`，使得如果任何较早的轮次 `b1` 得出结论，那么在 `b1` 中选定的值必然是 `v`。在普通的 Paxos 中，对轮次 `b`，`Safe` 是这样工作的：协调者要求某个法定集合不再在早于 `b` 的轮次中投票，收集现有的投票，并用这些投票来选取安全的值。具体说来，它查看这些投票中编号最高的轮次的那一票，宣布其中的值是安全的（它#emph[确实]是安全的：它在#emph[那一]轮是安全的，而对之后的所有轮次，都有一个法定集合弃权）。

这个过程对那张最高的选票寄予了很大的信任，因而容易受到攻击。邪恶的接受者只要声称自己在某个很高的轮次投过票，就能强行选取任意的值。所以，我们需要某种独立的确认，表明这一票投给了安全的值。为此可以重用 `2ac` 消息：

#listing(highlight: "12")[
```
Safe(b, v) ≡
  ∃ q ∈ Q:
  let
    qmsgs  ≡ {m ∈ msgs: m.type = "1b" ∧ m.bal = b ∧ m.acc ∈ q}
    qvotes ≡ {m ∈ qmsgs: m.vote ≠ null}
  in
      ∀ a ∈ q: ∃ m ∈ qmsgs: m.acc = a
   ∧ (  qvotes = {}
       ∨ ∃ m ∈ qvotes:
             m.vote.val = v
           ∧ ∀ m1 ∈ qvotes: m1.vote.bal <= m.vote.bal
           ∧ Confirmed(m.vote.bal, v))
```
]

而……其实就是这些了。现在可以概略地证明，这个东西确实达成了 BFT 共识，因为它实际上在非拜占庭的接受者之间模拟了普通的 Paxos。

Paxos 的 Phase1a 消息由 BFT Paxos 的 Phase1a 消息来模拟，因为它们没有任何前提条件；Phase1b 也是如此。当某个值在 BFT Paxos 中得到确认时，就发出 Paxos 的 Phase2a 消息。这种模拟是正确的，因为 BFT 的 Safe 条件模拟了普通 Paxos 的 Safe 条件（我想，这……有点不精确，要使它精确，在原来的 Paxos 中也应当把“这个值是安全的”与“我们正在为这个值投票”分开）。最后，Phase2b 也显示出直接的对应。

最后来一道突击小测验：我断言，上面 `Safe` 中的 `Confirmed(m.vote.bal, v)` 条件可以放宽。按照现在的表述，`Confirmed` 需要一个拜占庭法定集合的确认，这既保证了值是安全的，又保证了它是唯一得到确认的值，这比我们在这里所需要的略多一些。你看得出怎样就足够了吗？

最终的规格说明包含了这处放宽：

#listing(cap: [BFT Paxos])[
```
集合：
  𝔹          -- 带编号的轮次集合（例如 ℕ）
  𝕍          -- 任意的值集合
  𝔸          -- 接受者的有限集合
  𝔼          -- 邪恶接受者的有限集合
  𝔸𝔼 ≡ 𝔸 ∪ 𝔼 -- 所有接受者的集合
  ℚ ∈ 2^𝔸𝔼   -- 法定集合的集合
  𝕎ℚ ∈ 2^𝔸𝔼  -- 弱法定集合的集合

  Msgs1a ≡ {type: {"1a"}, bal: 𝔹}

  Msgs1b  ≡ {type: {"1b"}, bal: 𝔹, acc: 𝔸𝔼,
             vote: {bal: 𝔹, val: 𝕍} ∪ {null}}

  Msgs2a  ≡ {type: {"2a"}, bal: 𝔹, val: 𝕍}
  Msgs2ac ≡ {type: {"2ac"}, bal: 𝔹, val: 𝕍, acc: 𝔸𝔸𝔼}

  Msgs2b  ≡ {type: {"2b"}, bal: 𝔹, val: 𝕍, acc: 𝔸𝔸𝔼}

假设：
  𝔼 ∩ 𝔸 = {}
  ∀ q1, q2 ∈ ℚ: q1 ∩ q2 ∩ 𝔸 ≠ {}
  ∀ q ∈ 𝕎ℚ: q ∩ 𝔸 ≠ {}

变量：
  -- 到目前为止所发送的全部消息的集合
  msgs ∈ 2^(Msgs1a ∪ Msgs1b ∪ Msgs2a ∪ Msgs2ac ∪ Msgs2b)

  -- 把接受者映射到轮次编号或 -1 的函数
  -- maxBal :: 𝔸 -> 𝔹 ∪ {-1}
  maxBal ∈ (𝔹 ∪ {-1})^𝔸

  -- 把接受者映射到其最后一次投票的函数
  -- lastVote :: 𝔸 -> {bal: 𝔹, val: 𝕍} ∪ {null}
  lastVote ∈ ({bal: 𝔹, val: 𝕍} ∪ {null})^𝔸

  -- 把接受者映射到它们确认为安全的值的函数
  -- confirm :: (𝔸, 𝔹) -> 𝕍 ∪ {null}
  confirm ∈ (𝕍 ∪ {null})^(𝔸 × 𝔹)

Send(m) ≡ msgs' = msgs ∪ {m}

Safe(b, v) ≡
  ∃ q ∈ ℚ:
  let
    qmsgs  ≡ {m ∈ msgs: m.type = "1b" ∧ m.bal = b ∧ m.acc ∈ q}
    qvotes ≡ {m ∈ qmsgs: m.vote ≠ null}
  in
      ∀ a ∈ q: ∃ m ∈ qmsgs: m.acc = a
    ∧ (  qvotes = {}
       ∨ ∃ m ∈ qvotes:
             m.vote.val = v
           ∧ ∀ m1 ∈ qvotes: m1.vote.bal <= m.vote.bal
           ∧ confirmedWeak(m.vote.val, v))

Confirmed(b, v) ≡
  ∃ q ∈ ℚ: ∀ a ∈ q: {type: "2ac", bal: b, val: v, acc: a} ∈ msgs

ConfirmedWeak(b, v) ≡
  ∃ q ∈ 𝕎ℚ: ∀ a ∈ q: {type: "2ac", bal: b, val: v, acc: a} ∈ msgs

Byzantine(a) ≡
      ∃ b ∈ 𝔹:             Send({type: "1a", bal: b})
    ∨ ∃ b1, b2 ∈ 𝔹, v ∈ 𝕍: Send({type: "1b", bal: b1, acc: a,
                                 vote: {bal: b2, val: v}})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2a", bal: b, val: v})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2ac", bal: b, val: v, acc: a})
    ∨ ∃ b ∈ 𝔹, v ∈ 𝕍:      Send({type: "2b", bal: b, val: v, acc: a})
  ∧ maxBal' = maxBal
  ∧ lastVote' = lastVote
  ∧ confirm' = confirm

Phase1b(a) ≡
  ∃ m ∈ msgs:
      m.type = "1a" ∧ maxBal(a) < m.bal
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1
                            then m.bal - 1
                            else maxBal(a1)
    ∧ lastVote' = lastVote
    ∧ confirm' = confirm
    ∧ Send({type: "1b", bal: m.bal, acc: a, vote: lastVote(a)})

Phase2ac(a) ≡
  ∃ m ∈ msgs:
      m.type = "2a"
    ∧ confirm(a, m.bal) = null
    ∧ Safe(m.bal, m.val)
    ∧ maxBal' = maxBal
    ∧ lastVote' = lastVote
    ∧ confirm' = λ a1 ∈ 𝔸, b1 \in 𝔹:
                 if a = a1 ∧ b1 = m.bal then m.val else confirm(a1, b1)
    ∧ Send({type: "2ac", bal: m.bal, val: m.val, acc: a})

Phase2b(a) ≡
  ∃ b ∈ 𝔹, v ∈ 𝕍:
      confirmed(b, v)
    ∧ maxBal' = λ a1 ∈ 𝔸: if a = a1 then m.bal else maxBal(a1)
    ∧ lastVote' = λ a1 ∈ 𝔸: if a = a1
                              then {bal: m.bal, val: m.val}
                              else lastVote(a1)
    ∧ confirm' = confirm
    ∧ Send({type: "2b", bal: m.bal, val: m.val, acc: a})

Init ≡
    msgs = {}
  ∧ maxBal   = λ a ∈ 𝔸: -1
  ∧ lastVote = λ a ∈ 𝔸: null
  ∧ confirm = λ a ∈ 𝔸, b ∈ 𝔹: null

Next ≡
    ∃ b ∈ 𝔹:
        Phase1a(b) ∨ ∃ v ∈ 𝕍: Phase2a(b, v)
  ∨ ∃ a ∈ 𝔸:
        Phase1b(a) ∨ Phase2ac(a) ∨ Phase2b(a)
  ∨ ∃ a ∈ 𝔼:
        Byzantine(a)

chosen ≡
  {v ∈ V: ∃ q ∈ ℚ, b ∈ 𝔹: AllVotedFor(q, b, v)}

AllVotedFor(q, b, v) ≡
  ∀ a ∈ q: (a, b, v) ∈ votes

votes ≡
  let
    msgs2b ≡ {m ∈ msgs: m.type = "2b"}
  in
    {(m.acc, m.bal, m.val): m ∈ msgs2b}
```
]

本文的 TLA+ 规格说明见：#link("https://github.com/matklad/paxosnotes")。
