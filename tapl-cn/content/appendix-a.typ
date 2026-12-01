= 附录 A　部分习题解答 <tapl-solutions>

*3.2.4　解*<tapl-sol-3-2-4>　$abs(S_(i+1))=abs(S_i)^3+abs(S_i) times 3+3$，且 $abs(S_0)=0$。所以 $abs(S_3)=59439$。

*3.2.5　解*<tapl-sol-3-2-5>　用归纳法即可证明。当 $i=0$ 时，结论自然成立。现在设 $i=j+1$，其中 $j>=0$，并假定 $S_j subset.eq S_i$。要证明 $S_i subset.eq S_(i+1)$，即对任意 $t in S_i$ 证明 $t in S_(i+1)$。于是，取 $t in S_i$。按定义，$S_i$ 是三个集合的并，故 $t$ 必有下列形式之一。

+ $t in {"true","false",0}$。由 $S_(i+1)$ 的定义，显然有 $t in S_(i+1)$。
+ $t$ 形如 $"succ" t_1$、$"pred" t_1$ 或 $"iszero" t_1$，其中 $t_1 in S_j$。由归纳假设 $S_j subset.eq S_i$ 得 $t_1 in S_i$。根据 $S_(i+1)$ 的定义，$t in S_(i+1)$。
+ $t$ 形如 $"if" t_1 "then" t_2 "else" t_3$，其中 $t_1,t_2,t_3 in S_j$。同样，由归纳假设 $S_j subset.eq S_i$ 和 $S_(i+1)$ 的定义，$t in S_(i+1)$。

*3.3.4　解*<tapl-sol-3-3-4>　这里只证明按深度归纳的原理，其他情形类似。已知对任意项 $s$，若每个深度严格小于 $s$ 的 $r$ 都满足 $P(r)$，则 $P(s)$ 成立。现在要证明每个 $s$ 都满足 $P(s)$。在自然数上定义一个新谓词

$ Q(n) = forall s. ("depth"(s)=n ==> P(s)). $

对自然数作完全归纳（2.4.2）即可证明所有 $n$ 都满足 $Q(n)$。

*3.5.5　解*<tapl-sol-3-5-5>　设 $P$ 是关于求值断言之推导的谓词。若对每个推导 $D$，由其每个直接子推导 $C$ 都满足 $P(C)$ 可以推出 $P(D)$，则 $P(D)$ 对一切推导 $D$ 成立。

*3.5.10　解*<tapl-sol-3-5-10>

$ frac(t --> t', t -->^* t') quad quad t -->^* t quad quad frac(t -->^* t' quad t' -->^* t'', t -->^* t'') $

*3.5.13　解*<tapl-sol-3-5-13>　（1）3.5.4 和 3.5.11 失效，3.5.7、3.5.8 和 3.5.12 仍然成立。（2）现在仅 3.5.4 失效，其余仍然成立。第二问有趣之处在于，加入这条规则后，虽然单步求值变得不确定，多步求值的最终结果仍是确定的，可谓条条大路通罗马。严格证明这一事实并不太难，但也不像原来那样显而易见。证明的主要依据是单步求值关系有所谓的菱形性质。

*引理 A.1（菱形性质）*　设 $r --> s$ 且 $r --> t$。若 $s != t$，则 $s --> t$，或 $t --> s$，或存在项 $u$ 使 $s --> u$ 且 $t --> u$。#footnote[原书只列出有共同单步后继的情形。E-IfFalse 与 E-Funny2 并用时，两条路径可以直接汇合。]□

*证明*　由求值规则可见，只有 $r$ 形如 $"if" r_1 "then" r_2 "else" r_3$ 时才可能出现这种情况。我们对 $r --> s$ 和 $r --> t$ 的一对推导作归纳，按两个推导的最后一条规则分类讨论。

*情形 i*　设 $r --> s$ 使用 E-IfTrue，$r --> t$ 使用 E-Funny2。由规则的形式可知 $s=r_2$，$t="if true then" r'_2 "else" r_3$，其中 $r_2 --> r'_2$。取 $u=r'_2$ 即可，因为已知 $s --> r'_2$，而由 E-IfTrue 又有 $t --> r'_2$。

*情形 ii*　设 $r --> s$ 和 $r --> t$ 的最后一步都是 E-If。由 E-If 的形式可知，$s="if" r'_1 "then" r_2 "else" r_3$，$t="if" r''_1 "then" r_2 "else" r_3$，且 $r_1 --> r'_1$，$r_1 --> r''_1$。若 $r'_1 --> r''_1$ 或 $r''_1 --> r'_1$，对这一步应用 E-If，即得 $s --> t$ 或 $t --> s$。否则由归纳假设，存在 $r'''_1$，使 $r'_1 --> r'''_1$ 且 $r''_1 --> r'''_1$。取 $u="if" r'''_1 "then" r_2 "else" r_3$，对两边分别应用 E-If，便得 $s --> u$ 和 $t --> u$。

*情形 iii*　若两条末规则分别是 E-IfFalse 和 E-Funny2，则 $s=r_3$，而 $t="if false then" r'_2 "else" r_3$。从 $t$ 用一次 E-IfFalse 就能到达 $s$。其余情形同理。□

接下来沿归约图即可证明结果的唯一性。允许图中的每条边表示零步或一步，这样，上述三种汇合方式都能画成菱形。设 $r -->^* s$ 且 $r -->^* t$。

#align(center, image("diamond-1.svg", width: 45%))

先用引理 A.1 让 $s_1$ 和 $t_1$ 汇合。

#align(center, image("diamond-2.svg", width: 45%))

再用同一引理让 $s_2$ 和 $u_2$ 汇合，再让 $u_2$ 和 $t_2$ 汇合。

#align(center, image("diamond-3.svg", width: 45%))

如此继续，直至 $s$ 和 $t$ 汇合，用这些小菱形拼出一个大菱形。于是，若 $r$ 既能求值为 $v$，也能求值为 $w$，则这两个值必定相同。菱形性质保证二者还能经零步或多步求值到达同一项，但值已经是正规形，都只能走零步，故 $v=w$。

*3.5.14　解*<tapl-sol-3-5-14>　对 $t$ 的结构作归纳。

*情形　$t$ 是值。* 每个值都是正规形，故此情形不可能发生。

*情形　$t="succ" t_1$。* 查看求值规则，只有 E-Succ 可能推出 $t --> t'$ 和 $t --> t''$。其余规则左侧的最外层构造子都不是 `succ`。因此必有两个子推导，其结论分别为 $t_1 --> t'_1$ 和 $t_1 --> t''_1$。因为 $t_1$ 是 $t$ 的子项，归纳假设给出 $t'_1=t''_1$，所以 $"succ" t'_1="succ" t''_1$，即所要证。

*情形　$t="pred" t_1$。* 有三条求值规则可能将 $t$ 归约到 $t'$ 和 $t''$，即 E-Pred、E-PredZero 和 E-PredSucc。但这三条规则互不重叠。如果 $t$ 匹配一条规则的左侧，就一定不匹配另两条。例如，若可以使用 E-Pred，则 $t_1$ 一定不是值，特别地，它不是 $0$ 或 $"succ" v$。于是，$t --> t'$ 和 $t --> t''$ 必定用的是同一条规则。若用 E-Pred，和上一种情形一样应用归纳假设即可。若用 E-PredZero 或 E-PredSucc，则结论立即成立。

其余情形类似。

*3.5.16　解*<tapl-sol-3-5-16>　用元变量 $t$ 遍历加入 `wrong` 后的项集（包括所有含有子短语 `wrong` 的项），用 $g$ 遍历原来不含 `wrong` 的“好”项集。以 $arrow.r^w$ 表示加入 `wrong` 转移的新求值关系，以 $arrow.r^o$ 表示原求值关系。两种处理方式彼此一致，现在可精确表述如下。任何原有的项如果在原语义中求值时卡住，它就会在新语义中求值到 `wrong`，反之亦然。

*命题 A.2*　对任一原有的项 $g$，存在卡住的 $g'$ 使 $g (arrow.r^o)^* g'$，当且仅当 $g (arrow.r^w)^* "wrong"$。□

分几步证明。首先，加入这些转移后，习题 3.5.14 的确定性结论仍然成立。

*引理 A.3*　扩充的求值关系具有确定性。□

这意味着，只要 $g$ 在原语义中能走一步到 $g'$，它在扩充语义中也能走到 $g'$，而且 $g'$ 是它在新语义中走一步所能到达的唯一的项。

其次证明：凡是在原语义中（已经）卡住的项，在扩充语义中总能求值到 `wrong`。

*引理 A.4*　若 $g$ 卡住，则 $g (arrow.r^w)^* "wrong"$。□

*证明*　对 $g$ 的结构作归纳。

*情形　$g$ 是 `true`、`false` 或 0。* 不可能，因为假设了 $g$ 已卡住。

*情形　$g="if" g_1 "then" g_2 "else" g_3$。* 由于 $g$ 已卡住，$g_1$ 必为正规形，否则可以应用 E-If。它显然也不可能是 `true` 或 `false`，否则可以应用 E-IfTrue 或 E-IfFalse，$g$ 就没有卡住。考虑其余情况。

- 若 $g_1="if" g_(11) "then" g_(12) "else" g_(13)$，则由于 $g_1$ 是正规形且显然不是值，它也已卡住。归纳假设给出 $g_1 (arrow.r^w)^* "wrong"$。借此可构造 $g (arrow.r^w)^* "if wrong then" g_2 "else" g_3$ 的推导。最后应用一次 E-If-Wrong，即得所需的 $g (arrow.r^w)^* "wrong"$。
- 若 $g_1="succ" g_(11)$ 且 $g_(11)$ 是数值，则 $g_1$ 属于 `badbool`，由 E-If-Wrong 立即得到 $g arrow.r^w "wrong"$。否则，按定义 $g_1$ 已卡住，归纳假设给出 $g_1 (arrow.r^w)^* "wrong"$。将这些步骤逐一提升到条件位置，可得 $g (arrow.r^w)^* "if wrong then" g_2 "else" g_3$。再用 E-If-Wrong 即得 $g (arrow.r^w)^* "wrong"$。#footnote[原书误将中间项写作 `succ wrong`，并在末步使用 E-Succ-Wrong。]
- 其余子情形类似。

*情形　$g="succ" g_1$。* 由于 $g$ 已卡住，根据值的定义，$g_1$ 必为正规形且不是数值。可能有两种情况：$g_1$ 是 `true` 或 `false`，或者 $g_1$ 自身不是值，因而也已卡住。第一种情况下，E-Succ-Wrong 立即给出 $g arrow.r^w "wrong"$。第二种情况下，由归纳假设得到 $g_1 (arrow.r^w)^* "wrong"$，其后论证同前。

其余情形类似。□

引理 A.3 与 A.4 合起来给出了命题 A.2 的“仅当”（$==>$）方向。另一方向需要证明，在扩充语义中“即将出错”的项在原语义中已经卡住。

*引理 A.5*　若在扩充语义中 $g arrow.r^w t$，且 $t$ 含有子项 `wrong`，则 $g$ 在原语义中卡住。□

*证明*　直接对（扩充的）求值推导作归纳。□

在一条到达 `wrong` 的求值路径中，考察首次引入 `wrong` 的那一步。此前的步骤都是原语义的步骤，而引理 A.5 表明，这一步的起点在原语义中已经卡住。命题 A.2 的反向蕴涵得证。

两种语义对正常结果也一致。对每个原有的项 $g$ 和值 $v$，$g (arrow.r^o)^* v$ 当且仅当 $g (arrow.r^w)^* v$。原来的每一步在扩充语义中仍然有效。反过来，一旦引入 `wrong`，该步起点在原语义中已经卡住，由引理 A.3、A.4 可知这条路径只能以 `wrong` 告终。因此到达普通值的路径完全由原来的步骤构成。

*3.5.17　解*<tapl-sol-3-5-17>　我们在命题 A.7 和 A.9 中分别证明“当且仅当”的两个方向。每次都先给出一个技术性引理，确立多步（小步）求值的一些有用性质。

*引理 A.6*　若 $t_1 -->^* t'_1$，则 $"if" t_1 "then" t_2 "else" t_3 -->^* "if" t'_1 "then" t_2 "else" t_3$（其他项构造子也有类似性质）。□

*证明*　简单的归纳。□

*命题 A.7*　若 $t arrow.b.double v$，则 $t -->^* v$。□

*证明*　对 $t arrow.b.double v$ 的推导作归纳，按最后所用的规则分类。

*情形 B-Value*　$t=v$。结论立即成立。

*情形 B-IfTrue*　$t="if" t_1 "then" t_2 "else" t_3$，$t_1 arrow.b.double "true"$，$t_2 arrow.b.double v$。归纳假设给出 $t_1 -->^* "true"$。由引理 A.6，
$ "if" t_1 "then" t_2 "else" t_3 -->^* "if true then" t_2 "else" t_3. $
再用 E-IfTrue，右边即可走一步到 $t_2$。又由归纳假设，$t_2 -->^* v$。由多步求值的传递性即得结论。

其余情形类似。□

*引理 A.8*　若 $"if" t_1 "then" t_2 "else" t_3 -->^* v$，则或者 $t_1 -->^* "true"$ 且 $t_2 -->^* v$，或者 $t_1 -->^* "false"$ 且 $t_3 -->^* v$。此外，$t_1$ 及所选分支 $t_2$ 或 $t_3$ 的求值序列都严格短于所给的求值序列。其他构造子也可作类似分解。须留意 `succ` 的例外：它的参数与整个项的求值步数相同。□

*证明*　对所给求值序列的长度作归纳。条件式不是值，因此至少走了一步。按这一步的推导所用的最后一条规则分类，它必是条件式的求值规则之一。

- E-If。条件式先因 $t_1 --> t'_1$ 而变为 $"if" t'_1 "then" t_2 "else" t_3$，再经多步求值到 $v$。由归纳假设，或者 $t'_1 -->^* "true"$ 且 $t_2 -->^* v$，或者 $t'_1 -->^* "false"$ 且 $t_3 -->^* v$。在 $t'_1$ 到 `true` 或 `false` 的推导前添上 $t_1 --> t'_1$，即得所需推导。不难验证所得序列都比原序列短。
- E-IfTrue。$"if true then" t_2 "else" t_3 --> t_2 -->^* v$。结论立即成立。
- E-IfFalse。$"if false then" t_2 "else" t_3 --> t_3 -->^* v$。结论立即成立。□

*命题 A.9*　若 $t -->^* v$，则 $t arrow.b.double v$。□

*证明*　设给定序列 $t -->^* v$ 长为 $n$。对 $(n,"size"(t))$ 作字典序归纳。若用了零步，则 $t=v$，由 B-Value 即得结论。否则按 $t$ 的形式分类。

*情形　$t="if" t_1 "then" t_2 "else" t_3$。* 由引理 A.8，或者（1）$t_1 -->^* "true"$ 且 $t_2 -->^* v$，或者（2）$t_1 -->^* "false"$ 且 $t_3 -->^* v$。两种情况类似，以下考虑（1）。引理 A.8 还告诉我们，从 $t_1$ 到 `true`、从 $t_2$ 到 $v$ 的求值序列都短于给定的 $t$ 的序列。因此归纳假设适用，得到 $t_1 arrow.b.double "true"$ 和 $t_2 arrow.b.double v$。由 B-IfTrue 推出 $t arrow.b.double v$。

*情形　$t="succ" t_1$。* 若整个项经 $n$ 步到达值，这 $n$ 步都发生在 $t_1$ 中。于是 $v="succ" italic("nv")_1$，且 $t_1$ 经 $n$ 步到达数值 $italic("nv")_1$。步数相同，但 $t_1$ 比 $t$ 小，仍可用归纳假设得 $t_1 arrow.b.double italic("nv")_1$。再用 B-Succ 即得结论。其余情形类似。#footnote[原书只对步数归纳，无法处理 `succ` 情形。]□

*4.2.1　解*<tapl-sol-4-2-1>　`eval` 每次调用自身，都会在调用栈上添一个 `try` 处理器。每一步求值都有一次递归调用，所以求值步数足够多时，栈就会溢出。把看似尾调用的 `eval` 递归调用包在 `try` 里面，实际上就使它失去了尾调用性质。下面的版本好一些，但也难读一些。

```ocaml
let rec eval t =
  let t'opt = try Some (eval1 t) with NoRuleApplies -> None in
  match t'opt with
    Some t' -> eval t'
  | None -> t
```

*5.2.1　解*<tapl-sol-5-2-1>

```
or  = λb. λc. b tru c;
not = λb. b fls tru;
```

*5.2.2　解*<tapl-sol-5-2-2>　`scc2 = λn. λs. λz. n s (s z);`

*5.2.3　解*<tapl-sol-5-2-3>　`times2 = λm. λn. λs. λz. m (n s) z;`

更紧凑的写法是 `times3 = λm. λn. λs. m (n s);`。

*5.2.4　解*<tapl-sol-5-2-4>　把底数记作 `m`、指数记作 `n`。第一种写法从 `c1` 出发乘 `n` 次 `m`，第二种直接利用 Church 数的迭代性质。

```
power1 = λm. λn. n (times m) c1;
power2 = λm. λn. n m;
```

*5.2.5　解*<tapl-sol-5-2-5>　`subtract1 = λm. λn. n prd m;`

*5.2.6　解*<tapl-sol-5-2-6>　求值 $mono("prd") c_n$ 需要 $O(n)$ 步。因为 `prd` 用 $n$ 构造一个由 $n$ 个数对组成的序列，然后取最后一个数对的第一个分量。

*5.2.7　解*<tapl-sol-5-2-7>　一种简单的写法如下。

```
equal = λm. λn. and (iszro (m prd n)) (iszro (n prd m));
```

*5.2.8　解*<tapl-sol-5-2-8>　我原来设想的解法是

```
nil = λc. λn. n;
cons = λh. λt. λc. λn. c h (t c n);
head = λl. l (λh.λt.h) fls;
tail = λl. fst (l (λx. λp. pair (snd p) (cons x (snd p)))
                  (pair nil nil));
isnil = λl. l (λh.λt.fls) tru;
```

还有一种相当不同的做法。

```
nil = pair tru tru;
cons = λh. λt. pair fls (pair h t);
head = λz. fst (snd z);
tail = λz. snd (snd z);
isnil = fst;
```

*5.2.9　解*<tapl-sol-5-2-9>　用 `if` 代替 `test` 是为了避免每次都对两个分支求值，否则 `factorial` 就会发散。若用 `test`，需要用一个虚设的 λ 抽象包住每个分支。抽象本身就是值，按值调用的求值策略会把它们原样传给 `test`。后者选中一个，原样返回。最后把整个 `test` 表达式应用于一个虚设实参（比如 `c0`），促使选中的分支求值。

```
ff = λf. λn. test (iszro n) (λx. c1) (λx. (times n (f (prd n)))) c0;
factorial = fix ff;
equal c6 (factorial c3);
▶ (λx. λy. x)
```

*5.2.10　解*<tapl-sol-5-2-10>　可用以下递归函数实现。

```
cn = λf. λm. if iszero m then c0 else scc (f (pred m));
churchnat = fix cn;
```

稍作测试即可验证其效果。

```
equal (churchnat 4) c4;
▶ (λx. λy. x)
```

*5.2.11　解*<tapl-sol-5-2-11>

```
ff = λf. λl.
       test (isnil l) (λx. c0) (λx. (plus (head l) (f (tail l)))) c0;
sumlist = fix ff;
l = cons c2 (cons c3 (cons c4 nil));
equal (sumlist l) c9;
▶ (λx. λy. x)
```

当然，求列表元素之和也可以不用 `fix`。

```
sumlist' = λl. l plus c0;
equal (sumlist' l) c9;
▶ (λx. λy. x)
```

*5.3.3　解*<tapl-sol-5-3-3>　对 $t$ 的大小作归纳。假定大小严格小于 $t$ 的项都具有所需性质，我们要对 $t$ 本身证明它。若能做到，便可断定此性质对所有项成立。分三种情况。

- $t=x$。立即有 $abs("FV"(t))=abs({x})=1="size"(t)$。
- $t=lambda x.t_1$。由归纳假设 $abs("FV"(t_1))<="size"(t_1)$。因此 $abs("FV"(t))=abs("FV"(t_1) without {x})<=abs("FV"(t_1))<="size"(t_1)<"size"(t)$。
- $t=t_1 thin t_2$。归纳假设给出 $abs("FV"(t_1))<="size"(t_1)$ 和 $abs("FV"(t_2))<="size"(t_2)$。于是 $abs("FV"(t))=abs("FV"(t_1) union "FV"(t_2))<=abs("FV"(t_1))+abs("FV"(t_2))<="size"(t_1)+"size"(t_2)<"size"(t)$。

*5.3.6　解*<tapl-sol-5-3-6>　完全（非确定性）β 归约的规则如下。

$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad "(E-App1)" $
$ frac(t_2 --> t'_2, t_1 thin t_2 --> t_1 thin t'_2) quad "(E-App2)" $
$ frac(t_1 --> t'_1, lambda x.t_1 --> lambda x.t'_1) quad "(E-Abs)" $
$ (lambda x.t_(12)) thin t_2 --> [x |-> t_2]t_(12) quad "(E-AppAbs)" $

注意，这里没有用到值这一语法范畴。normal order 策略的规则可以写成

$ frac("na"_1 --> t'_1, "na"_1 thin t_2 --> t'_1 thin t_2) quad "(E-App1)" $
$ frac(t_2 --> t'_2, "nanf"_1 thin t_2 --> "nanf"_1 thin t'_2) quad "(E-App2)" $
$ frac(t_1 --> t'_1, lambda x.t_1 --> lambda x.t'_1) quad "(E-Abs)" $
$ (lambda x.t_(12)) thin t_2 --> [x |-> t_2]t_(12) quad "(E-AppAbs)" $

其中“正规形”“非抽象的正规形”和“非抽象项”三个语法范畴定义如下。

```
nf   ::= λx.nf | nanf        （正规形）
nanf ::= x | nanf nf         （非抽象的正规形）
na   ::= x | t₁ t₂           （非抽象项）
```

相较于其他策略，这个定义略显笨拙。通常只需说“与完全 β 归约一样，只是总选取最左最外的 redex 优先归约”，就定义了 normal order 归约。

惰性策略与按值调用一样，把任意抽象都定义为值。求值规则是

$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad "(E-App1)" $
$ (lambda x.t_(12)) thin t_2 --> [x |-> t_2]t_(12) quad "(E-AppAbs)" $

*5.3.8　解*<tapl-sol-5-3-8>

$ lambda x.t arrow.b.double lambda x.t quad
frac(t_1 arrow.b.double lambda x.t_(12) quad t_2 arrow.b.double v_2 quad [x |-> v_2]t_(12) arrow.b.double v, t_1 thin t_2 arrow.b.double v) $

*6.1.1　解*<tapl-sol-6-1-1>

```
c0 = λ. λ. 0;
c2 = λ. λ. 1 (1 0);
plus = λ. λ. λ. λ. 3 1 (2 0 1);
fix = λ. (λ. 1 (λ. (1 1) 0)) (λ. 1 (λ. (1 1) 0));
foo = (λ. (λ. 0)) (λ. 0);
```

*6.1.5　解*<tapl-sol-6-1-5>　这两个函数可定义如下。

```
removenamesΓ(x)       = Γ 中最靠右的 x 的索引
removenamesΓ(λx.t₁)   = λ. removenamesΓ,x(t₁)
removenamesΓ(t₁ t₂)   = removenamesΓ(t₁) removenamesΓ(t₂)

restorenamesΓ(k)      = Γ 中从右数、索引为 k 的名字（从 0 开始）
restorenamesΓ(λ.t₁)    = λx. restorenamesΓ,x(t₁)
                        其中 x 为第一个不属于 dom(Γ) 的名字
restorenamesΓ(t₁ t₂)  = restorenamesΓ(t₁) restorenamesΓ(t₂)
```

#footnote[原书两处应用分支的递归调用都印作下标 Γ,x。应用没有引入绑定，此处按定义使用 Γ。]直接对项的结构作归纳，即可证明 `removenames` 和 `restorenames` 的所需性质。

*6.2.2　解*<tapl-sol-6-2-2>

+ `λ. λ. 1 (0 4)`
+ `λ. 0 3 (λ. 0 1 4)`

*6.2.5　解*<tapl-sol-6-2-5>

```
[0 ↦ 1] (0 (λ.λ.2)) = 1 (λ. λ. 3)
    即 a (λx. λy. a)
[0 ↦ 1 (λ.2)] (0 (λ.1)) = (1 (λ.2)) (λ.(2 (λ.3)))
    即 (a (λz.a)) (λx.(a (λz.a)))
[0 ↦ 1] (λ. 0 2) = λ. 0 2
    即 λb. b a
[0 ↦ 1] (λ. 1 0) = λ. 2 0
    即 λa′. a a′
```

*6.2.8　解*<tapl-sol-6-2-8>　对命名上下文 $Gamma$，记 $Gamma(x)$ 为 $x$ 在 $Gamma$ 中从右数的索引。要证的性质是

$ "removenames"_Gamma ([x |-> s]t) = [Gamma(x) |-> "removenames"_Gamma (s)]("removenames"_Gamma (t)). $

证明对 $t$ 作归纳，利用定义 5.3.5、6.2.4、一些简单的计算，以及关于 `removenames` 和其他基本项操作的几个初等引理。处理抽象时，约定 5.3.4 至关重要。

*6.3.1　解*<tapl-sol-6-3-1>　向下移一位时，只有指向刚撤去的那个绑定的变量才可能出问题。在 $d$ 层抽象之下，这样的变量索引为 $d$，在最外层则为 0。前一步替换已经消去了这样的变量的所有自由出现，而代入的项事先向上移过一位，也不会重新引入它们。内层抽象自己绑定的变量不受这次移位影响。

*6.3.2　解*<tapl-sol-6-3-2>　de Bruijn index 与 de Bruijn level 这两种表示法的等价性证明见 Lescanne 和 Rouyer-Degli（1995）。de Bruijn（1972）及 Filinski（1999，第 5.2 节）也讨论了 de Bruijn level。

*8.3.5　解*<tapl-sol-8-3-5>　不能，去掉这条规则就破坏了进展性。如果确实不想定义 0 的前驱，就得换一种处理方式。例如，程序试图这么做时抛出异常（第 14 章），或者细化 `pred` 的类型以表明它只能合法地作用于严格正数，或许可用交类型（§15.7）或依赖类型（§30.5）。

*8.3.6　解*<tapl-sol-8-3-6>　一个反例是 `if false then true else 0`。这个项类型有误，却能求值到良类型项 0。

*8.3.7　解*<tapl-sol-8-3-7>　大步语义的类型保持性和先前给出的小步版本类似。如果良类型项求值到某个最终值，则这个值与原项同型。证明也类似。进展性所声称的内容却强得多，每个良类型项都能求值到某个最终值，换句话说，对良类型项求值总是终止的。对于算术表达式，这件事恰好成立。对于更有意思的语言，它却往往不成立，例如含有一般递归的语言（参见 §11.11）。在这样的大步语义中，出错和发散都表现为推不出求值结果，因而无法用上述方式表述通常的进展性。这是语言理论研究者一般偏爱小步风格的一个原因。

另一种做法是在大步语义中加入显式的 `wrong` 转移，如习题 8.3.8 所示。例如 Abadi 和 Cardelli 就用这种风格给出其对象演算的操作语义（Abadi 和 Cardelli，1996，第 87 页）。

*8.3.8　解*<tapl-sol-8-3-8>　在扩充语义中根本没有卡住的状态，每个非值项要么照常求值到另一个项，要么显式地走到 `wrong`（当然，这一点需要证明）。因此进展性自然成立。另一方面，subject reduction 定理现在提供了更多信息。由于 `wrong` 没有类型，良类型项只能求值到另一个良类型项，特别意味着良类型项不能一步走到 `wrong`。原本对进展定理的证明，实际上成了新的保持性证明的一部分。

*9.2.1　解*<tapl-sol-9-2-1>　因为类型表达式的集合是空集。类型的语法没有基本情形。

*9.2.3　解*<tapl-sol-9-2-3>　一个可用的上下文是
$ Gamma=f:"Bool" -> "Bool" -> "Bool", x:"Bool", y:"Bool". $
更一般地，形如 $Gamma=f:S -> T -> "Bool", x:S,y:T$ 的上下文都满足要求，其中 $S,T$ 可以是任意类型。这种推理正是第 22 章所研究的 type reconstruction 算法的核心。

*9.3.2　解*<tapl-sol-9-3-2>　反设项 `x x` 有类型 $T$。由反演引理，左边子项 $x$ 必有类型 $T_1 -> T_2$，右边子项（也是 $x$）必有类型 $T_1$。由引理关于变量的情形，$x:T_1 -> T_2$ 和 $x:T_1$ 都必须是 $Gamma$ 中的假设。由于 $Gamma$ 里对 $x$ 只能有一个绑定，这就意味着 $T_1 -> T_2=T_1$。但 $T_1$ 是 $T_1 -> T_2$ 的真子表达式，大小严格小于整个箭头类型，矛盾。

注意，如果允许类型无限大，我们就能构造方程 $T_1 -> T_2=T_1$ 的解。第 20 章会详细讨论这一点。

*9.3.3　解*<tapl-sol-9-3-3>　设 $Gamma tack.r t:S$ 且 $Gamma tack.r t:T$。对 $Gamma tack.r t:T$ 的推导作归纳，证明 $S=T$。

- T-Var。$t=x$，且 $x:T in Gamma$。由反演引理（9.3.1）的情形（1），$Gamma tack.r t:S$ 的任何推导的最后一条规则也必是 T-Var，且 $S=T$。
- T-Abs。$t=lambda y:T_2.t_1$，$T=T_2 -> T_1$，且 $Gamma,y:T_2 tack.r t_1:T_1$。由反演引理的情形（2），$Gamma tack.r t:S$ 的任何推导的最后一条规则也必是 T-Abs，其中必有结论为 $Gamma,y:T_2 tack.r t_1:S_1$ 的子推导，且 $S=T_2 -> S_1$。对结论为 $Gamma,y:T_2 tack.r t_1:T_1$ 的子推导应用归纳假设，得 $S_1=T_1$，立即得到 $S=T$。
- T-App、T-True、T-False、T-If。类似。

*9.3.9　解*<tapl-sol-9-3-9>　对 $Gamma tack.r t:T$ 的推导作归纳。在归纳的每一步，假设所需性质对一切子推导成立。即若 $Gamma tack.r s:S$ 的证明是当前推导的子推导，且 $s --> s'$，则 $Gamma tack.r s':S$。然后按推导中最后用到的规则分类。

- T-Var。$t=x$，$x:T in Gamma$。此情形不可能发生，因为没有以变量为左端的求值规则。
- T-Abs。$t=lambda x:T_1.t_2$。此情形不可能发生。
- T-App。$t=t_1 thin t_2$，$Gamma tack.r t_1:T_(11) -> T_(12)$，$Gamma tack.r t_2:T_(11)$，$T=T_(12)$。查看图 9-1 中左端为应用的求值规则，发现 $t --> t'$ 的推导可能基于 E-App1、E-App2 或 E-AppAbs。分开讨论。
  - E-App1。$t_1 --> t'_1$，$t'=t'_1 thin t_2$。由 T-App 情形的假设，原类型推导中有一个子推导的结论为 $Gamma tack.r t_1:T_(11) -> T_(12)$。对它应用归纳假设，得到 $Gamma tack.r t'_1:T_(11) -> T_(12)$。又由本情形的假设知 $Gamma tack.r t_2:T_(11)$，合用 T-App 即得 $Gamma tack.r t':T$。
  - E-App2。$t_1=v_1$（即 $t_1$ 是值），$t_2 --> t'_2$，$t'=v_1 thin t'_2$。证明类似。
  - E-AppAbs。$t_1=lambda x:T_(11).t_(12)$，$t_2=v_2$，$t'=[x |-> v_2]t_(12)$。用反演引理分解 $lambda x:T_(11).t_(12)$ 的类型推导，得 $Gamma,x:T_(11) tack.r t_(12):T_(12)$。结合替换引理（9.3.8），可得 $Gamma tack.r t':T_(12)$。

布尔常量和条件表达式的情形与 8.3.3 相同。

*9.3.10　解*<tapl-sol-9-3-10>　例如，`(λx:Bool. λy:Bool. y) (λz:Bool. z)` 的实参是一个值，故由 E-AppAbs 一步归约到良类型项 `λy:Bool. y`。原项却没有类型，因为形参要求 Bool，实参的类型却是 Bool→Bool。#footnote[原书用 `true true` 作实参。按本章的按值调用规则，该实参会卡住，因而不能作此反例。]

*9.4.1　解*<tapl-sol-9-4-1>　T-True 和 T-False 是引入规则，T-If 是消去规则。T-Zero 和 T-Succ 是引入规则，T-Pred 和 T-IsZero 是消去规则。要判定 `succ` 和 `pred` 各属哪类，得略作思考，因为两者都既可看作创建数，也可看作使用数。关键在于 `pred` 碰到 `succ` 就构成一个 redex。`iszero` 也类似。

*11.2.1　解*<tapl-sol-11-2-1>

$ t_1 = (lambda x:"Unit".x) thin "unit" $
$ t_(i+1) = (lambda f:"Unit" -> "Unit".f(f("unit"))) thin (lambda x:"Unit".t_i) $

*11.3.2　解*<tapl-sol-11-3-2>

$ frac(Gamma tack.r t_2:T_2, Gamma tack.r lambda \_:T_1.t_2 : T_1 -> T_2) quad "(T-Wildcard)" $
$ (lambda \_:T_(11).t_(12)) v_2 --> t_(12) quad "(E-Wildcard)" $

#footnote[原书第一条规则的结论类型印作 $T_2$。由缩写展开并应用 T-Abs 得到的是 $T_1 -> T_2$。]证明这些规则可从缩写导出的过程，与定理 11.3.1 的证明完全相同。

*11.4.1　解*<tapl-sol-11-4-1>　第一问很容易。若按 `t as T ≜ (λx:T. x) t` 把 type ascription 展开，很容易验证，它的类型规则和求值规则都能直接从抽象和应用的规则导出。

若把 type ascription 的求值规则改为先去掉外层的 `as T`，展开方式也要随之调整，让 $t$ 在去掉 `as T` 之后才开始求值。例如可取

```
t as T ≜ (λx:Unit→T. x unit) (λy:Unit. t)    （y 是新鲜变量）
```

这里选择 Unit 无关紧要，换用任何类型都行。微妙之处在于，这个展开式直觉上正确，却不完全具备定理 11.3.1 的性质。展开后的 type ascription 需要两步求值才消失，高层的 E-Ascribe 只需一步。但这并不奇怪。可以把展开看成一种简单的编译，几乎所有高层构造编译之后，对于源语言的每个原子归约，都需要在目标语言中走多步。因此应当放宽 11.3.1 的要求，只要求高层的每一步求值都对应低层的某个求值序列。即若 $t -->_E t'$，则 $e(t) -->_I^* e(t')$。

另一个微妙之处是反方向，即展开后的项的归约总能“映回”原项的归约。这需要仔细表述。消去展开后的 type ascription 要走两步。第一步得到的低层项，既不对应原来的 `t as T`，也不对应去掉 `as T` 后的项。不过，展开后的项的首次归约总能得到“补全”，至多再走一步便能到达另一个高层项的展开。形式上，若 $e(t) -->_I s$，则存在 $t'$，使 $s -->_I^* e(t')$ 且 $t -->_E t'$。

*11.5.1　解*<tapl-sol-11-5-1>　需要添加如下分支。

```ocaml
let rec eval1 ctx t = match t with
  ...
  | TmLet(fi,x,v1,t2) when isval ctx v1 ->
      termSubstTop v1 t2
  | TmLet(fi,x,t1,t2) ->
      let t1' = eval1 ctx t1 in
      TmLet(fi, x, t1', t2)
  ...

let rec typeof ctx t = match t with
  ...
  | TmLet(fi,x,t1,t2) ->
      let tyT1 = typeof ctx t1 in
      let ctx' = addbinding ctx x (VarBind(tyT1)) in
      typeof ctx' t2
```

*11.5.2　解*<tapl-sol-11-5-2>　这个定义不太合适。首先，它改变了求值次序。规则 E-LetV 和 E-Let 指定按值调用的次序，`let x=t₁ in t₂` 中的 $t_1$ 必须先归约到值，才能代入 $x$ 并开始处理 $t_2$。其次，虽然翻译保留了类型规则 T-Let 的有效性（这由替换引理 9.3.8 直接得出），却没有保留项的类型错误。例如，类型有误的 `let x = unit(unit) in unit` 会被翻译为良类型项 `unit`。因为主体 `unit` 中没有出现 $x$，类型有误的子项 `unit(unit)` 就消失了。

*11.8.2　解*<tapl-sol-11-8-2>　为记录模式加入类型的一种方案见图 A-1。一般化的 `let` 构造的类型规则 T-Let 用到一个独立的 pattern typing 判断。从算法角度看，它输入一个模式和一个类型，成功时返回一个上下文，为模式中的变量给出适当的绑定。T-Let 检查主体 $t_2$ 时，把这个上下文添加到当前上下文 $Gamma$。我们始终假设，同一记录模式的不同字段绑定的变量集合两两不交。

#block(stroke: 0.5pt, inset: 8pt, width: 100%)[
*有类型的记录模式*（扩充图 11-8）

pattern typing 规则

$ tack.r x:T => x:T quad "(P-Var)" $
$ frac("对每个" i quad tack.r p_i:T_i => Delta_i,
tack.r {l_1=p_1,…,l_n=p_n}:{l_1:T_1,…,l_n:T_n} => (Delta_1,…,Delta_n)) quad "(P-Rcd)" $

新增类型规则　$Gamma tack.r t:T$

$ frac(Gamma tack.r t_1:T_1 quad tack.r p:T_1 => Delta quad (Gamma,Delta) tack.r t_2:T_2,
Gamma tack.r "let" p=t_1 "in" t_2:T_2) quad "(T-Let)" $
]
#align(center)[*图 A-1　有类型的记录模式*]

也可以稍加改进，允许模式只提到被匹配的值实际提供的一部分字段，即 ${l_1,…,l_n} subset.eq {k_1,…,k_m}$。

$ frac(forall i in 1..n. exists j in 1..m. l_i=k_j and (tack.r p_i:T_j => Delta_i), tack.r {l_1=p_1,…,l_n=p_n}:{k_1:T_1,…,k_m:T_m} => (Delta_1,…,Delta_n)) quad "(P-Rcd′)" $

#footnote[图 A-1 的 P-Rcd 须与图 11-8 的匹配规则一样，要求两边字段标签和顺序相同。原书结论误用了两套标签和下标。P-Rcd′ 则允许按标签选取字段，原书结论中的 $in$ 应为类型判断的冒号。若采用 P-Rcd′，运行时的 M-Rcd 也须相应地按模式中的标签查找字段。]

采用这条规则后，记录投影就可以去掉，因为能把它当作语法糖：`t.l ≜ let {l=x}=t in x`。

扩充后的系统与简单类型 λ 演算的保持性证明几乎相同。只需增加一个联系 pattern typing 与运行时匹配操作的引理。若 $sigma$ 为代换，且上下文 $Delta$ 与其定义域相同，则 $Gamma tack.r sigma models Delta$ 表示对于每个 $x in "dom"(Delta)$，都有 $Gamma tack.r sigma(x):Delta(x)$。

*引理*　若 $v$ 是值，$Gamma tack.r v:T$ 且 $tack.r p:T => Delta$，则存在代换 $sigma$，使 $"match"(p,v)=sigma$ 且 $Gamma tack.r sigma models Delta$。

这些新记号要求我们稍加推广标准的替换引理（9.3.8）。

*引理*　若 $Gamma,Delta tack.r t:T$ 且 $Gamma tack.r sigma models Delta$，则 $Gamma tack.r sigma t:T$。

在保持性证明中，处理 T-Let 的推导时，若求值步骤使用 E-LetV，先由匹配引理得到代换，再用推广的替换引理为结果定型。进展性也可照常证明。若被绑定的项能走一步，整个 `let` 可用 E-Let 走一步。若它已是值，匹配引理保证匹配成功，E-LetV 就一定适用。#footnote[原书将此情形记作 C-Let。图 11-8 中使用匹配的规则是 E-LetV，其匹配对象已经是值。]

*11.9.1　解*<tapl-sol-11-9-1>

```
Bool  ≜ Unit+Unit
true  ≜ inl unit
false ≜ inr unit
if t₀ then t₁ else t₂ ≜ case t₀ of inl x₁ ⇒ t₁ | inr x₂ ⇒ t₂
```

其中 $x_1,x_2$ 是新鲜变量。

*11.11.1　解*<tapl-sol-11-11-1>

```
equal = fix (λeq:Nat→Nat→Bool. λm:Nat. λn:Nat.
              if iszero m then iszero n
              else if iszero n then false
              else eq (pred m) (pred n));
▶ equal : Nat → Nat → Bool
plus = fix (λp:Nat→Nat→Nat. λm:Nat. λn:Nat.
              if iszero m then n else succ (p (pred m) n));
▶ plus : Nat → Nat → Nat
times = fix (λt:Nat→Nat→Nat. λm:Nat. λn:Nat.
               if iszero m then 0 else plus n (t (pred m) n));
▶ times : Nat → Nat → Nat
factorial = fix (λf:Nat→Nat. λm:Nat.
                   if iszero m then 1 else times m (f (pred m)));
▶ factorial : Nat → Nat
factorial 5;
▶ 120 : Nat
```

*11.11.2　解*<tapl-sol-11-11-2>

```
letrec plus : Nat→Nat→Nat = λm:Nat. λn:Nat.
  if iszero m then n else succ (plus (pred m) n) in
letrec times : Nat→Nat→Nat = λm:Nat. λn:Nat.
  if iszero m then 0 else plus n (times (pred m) n) in
letrec factorial : Nat→Nat = λm:Nat.
  if iszero m then 1 else times m (factorial (pred m)) in
factorial 5;
▶ 120 : Nat
```

*11.12.1　解*<tapl-sol-11-12-1>　出人意料，进展定理其实并不成立！例如 `head[T] nil[T]` 会卡住。没有适用的求值规则，它自身又不是值。在一门完整的程序设计语言中，可以让 `head[T] nil[T]` 抛出异常，以免卡住。第 14 章讨论异常。

*11.12.2　解*<tapl-sol-11-12-2>　不能全去掉。若擦除 `nil` 上的标注，就失去了类型唯一性定理。具体来说，类型检查器见到 `nil` 时，知道应当为某个 $T$ 指派类型 `List T`，却得做某种猜测才能选出 $T$。当然，像 OCaml 编译器所用的更精细的类型算法所做的正是这种猜测。第 22 章会回到这个问题。

*12.1.1　解*<tapl-sol-12-1-1>　证明在应用的情形遇到困难。设要证明 $t_1 thin t_2$ 可以正规化。由归纳假设知 $t_1,t_2$ 都可正规化，设其正规形为 $v_1,v_2$。由 typing relation 的反演引理（9.3.1）知 $t_1$ 具有箭头类型，再由保持性知 $v_1$ 同样具有这个类型。把它记作 $T_(11) -> T_(12)$，再由典范形式引理（9.3.4）知 $v_1$ 必形如 $lambda x:T_(11).t_(12)$。然而将 $t_1 thin t_2$ 归约到 $(lambda x:T_(11).t_(12)) thin v_2$ 还未得到正规形，因为 E-AppAbs 此时适用，给出 $[x |-> v_2]t_(12)$。要完成证明，还须证明这个项可正规化。这里无法再用归纳假设。替换会在 $t_(12)$ 中每个自由出现的 $x$ 处放入一份 $v_2$，所得项可能比原项 $t_1 thin t_2$ 还大。

*12.1.7　解*<tapl-sol-12-1-7>　在定义 12.1.2 中补上两条。

- $R_"Bool" (t)$ 当且仅当 $t$ 停机。
- $R_(T_1 times T_2)(t)$ 当且仅当 $t$ 停机且 $R_(T_1)(t.1)$、$R_(T_2)(t.2)$ 成立。

在引理 12.1.4 的证明中增加一种情况。设 $T=T_1 times T_2$。对于“仅当”方向，假设 $R_T (t)$ 和 $t --> t'$，须证 $R_T (t')$。按定义有 $R_(T_1)(t.1)$ 和 $R_(T_2)(t.2)$。由投影的求值规则 E-Proj1、E-Proj2，有 $t.1 --> t'.1$ 且 $t.2 --> t'.2$。由归纳假设，$R_(T_1)(t'.1)$ 和 $R_(T_2)(t'.2)$ 成立。再由 $t$ 停机可知 $t'$ 也停机，故 $R_(T_1 times T_2)(t')$ 成立。“当”方向类似。

最后，在引理 12.1.5 的证明中，要为每条新的类型规则增加一个情形。

- T-If。$t="if" t_1 "then" t_2 "else" t_3$，$Gamma tack.r t_1:"Bool"$，$Gamma tack.r t_2:T$，$Gamma tack.r t_3:T$，其中 $Gamma=x_1:T_1,…,x_n:T_n$。令 $sigma=[x_1 |-> v_1] dots [x_n |-> v_n]$。由归纳假设知 $R_"Bool" (sigma t_1), R_T (sigma t_2), R_T (sigma t_3)$ 都成立。由引理 12.1.3、保持性和典范形式引理，$sigma t_1$ 必求值到 `true` 或 `false`。因此 $sigma t$ 在有限步内归约到 $sigma t_2$ 或 $sigma t_3$。两支都满足 $R_T$，逐步反用引理 12.1.4，即得 $R_T (sigma t)$。
- T-True。$t="true"$，$T="Bool"$。立即成立。
- T-False。$t="false"$，$T="Bool"$。立即成立。
- T-Pair。$t={t_1,t_2}$，$Gamma tack.r t_1:T_1$，$Gamma tack.r t_2:T_2$，$T=T_1 times T_2$。由归纳假设，对 $i=1,2$ 有 $R_(T_i)(sigma t_i)$。设 $w_i$ 是各 $sigma t_i$ 的正规形。引理 12.1.4 给出 $R_(T_i)(w_i)$。第一、第二投影的求值规则给出 ${sigma t_1,sigma t_2}.i -->^* w_i$，用引理 12.1.4 得 $R_(T_i)({sigma t_1,sigma t_2}.i)$。由定义得 $R_(T_1 times T_2)({sigma t_1,sigma t_2})$，也就是 $R_(T_1 times T_2)(sigma {t_1,t_2})$。
- T-Proj1。$t=t_0.1$，$Gamma tack.r t_0:T_1 times T_2$，$T=T_1$。由 $R_(T_1 times T_2)$ 的定义立即得证。
- T-Proj2。与 T-Proj1 对称。

*13.1.1　解*<tapl-sol-13-1-1>

#align(center, image("store-pair.svg", width: 55%))

*13.1.2　解*<tapl-sol-13-1-2>　不行。此后以传给 `update` 的索引以外的任何索引调用 `lookup` 都会发散。必须先取出存在 $a$ 中的值，再用新函数覆盖它。否则，到我们真正执行查找时，读到的就已经是新函数了。

*13.1.3　解*<tapl-sol-13-1-3>　设语言有一个原语 `free`，接受一个引用单元并释放其存储空间。假设接下来分配引用单元时立即取得同一块内存，则以下程序会求值到卡住的项 `succ false`。

```
let r = ref 0 in
let s = r in
free r;
let t = ref true in
t := false;
succ (!s)
```

这里，别名对于制造问题至关重要。即便规定只要 $r$ 在表达式的其余部分自由出现，`free r` 就不合法，也无法借此检测出非法释放。这类例子很容易在 C 这样手动管理内存的语言里模仿，我们的 `ref` 对应 C 的 `malloc`，我们的 `free` 对应简化的 C 的 `free`。

*13.3.1　解*<tapl-sol-13-3-1>　可以这样简单描述垃圾回收。

+ 为模拟有限内存，取有限的位置集 $cal(L)$，并在 E-RefV 中要求新位置 $l in cal(L) without "dom"(mu)$。位置不设上限时也可以回收垃圾。有限性在下面讨论内存耗尽时才用到。
+ 定义存储中位置的可达性。用 $"locations"(t)$ 表示 $t$ 中提及的位置集合。若 $l' in "locations"(mu(l))$，则称存储 $mu$ 中的位置 $l'$ 从 $l$ 一步可达。若可从 $l$ 经零步或有限多个这样的一步到达 $l'$，则称 $l'$ 从 $l$ 可达。最后，定义 $"reachable"(t,mu)$ 为在存储 $mu$ 中，从 $"locations"(t)$ 中各位置可达的位置集合，这就是从项 $t$ 可达的位置。
+ 用如下关系模拟垃圾回收的动作。
  $ frac(mu' = mu bar.v "reachable"(t,mu), t bar.v mu -->_("gc") t bar.v mu') quad "(E-GC)" $
  也就是说，$mu'$ 的定义域正是 $"reachable"(t,mu)$，在这个域中的每个位置上，它和 $mu$ 取值相同。
+ 把求值序列定义为普通求值步骤与垃圾回收步骤的穿插，即 $(--> union -->_("gc"))^*$。不能简单地把 E-GC 当成一条普通的单步求值规则。垃圾回收只能在“最外层”进行，此时整个待求值的项都可见。例如，若允许在应用左侧求值“内部”执行垃圾回收，就可能错误地重用实际上还在右侧出现的位置，因为只看左侧时无法发现它们仍然可达。
+ 将上述有限内存、允许回收的语义与位置不限、从不回收的普通语义比较。两者从同一个良构配置 $t bar.v mu$ 出发。由于回收后可以重用位置，以下比较均允许一致地重命名位置。
  - （a）若允许回收的求值到达 $t' bar.v mu''$，普通求值也能到达相应的项和存储。把 $mu''$ 中的位置一一映入普通存储的定义域后，两边的项相同，存储在这些位置上的内容也相同。普通存储中可以另有已经成为垃圾的位置。
  - （b）反过来，给定普通语义中的一段求值，有限内存的语义可以逐步模拟它，并按需回收。模拟要么到达相应的结果，要么在需要分配新位置时耗尽内存。后一种情形中，当前项可达的位置已经占满 $cal(L)$，即使立即回收也无济于事。

#footnote[原书第（5）点漏写了普通语义可使用无限多个位置的条件。这里按勘误补明比较的对象。证明带回收语义的保持性时，回收存储还须相应地将 store typing 限制到保留下来的位置。]

这个简单模型忽略了真实存储的若干方面，例如存放不同种类的值通常需要不同大小的空间。它也忽略了一些较高级的语言特性，如终结器（附在数据结构上的代码，在运行时系统即将回收该结构时执行）和弱指针（不算作对数据结构的“真正引用”，因此即使仍有弱指针指向它，该结构也可被回收）。关于垃圾回收更精细的操作语义处理，见 Morrisett 等（1995）。

*13.4.1　解*<tapl-sol-13-4-1>

```
let r₁ = ref (λx:Nat.0) in
let r₂ = ref (λx:Nat.(!r₁)x) in
(r₁ := (λx:Nat.(!r₂)x); r₂);
```

*13.5.2　解*<tapl-sol-13-5-2>　取只含位置 $l$ 的存储 $mu=(l |-> lambda x:"Unit".(!l)(x))$，令 $Gamma$ 为空上下文。则对于以下两个 store typing，$mu$ 都是良类型的。

$ Sigma_1 = l:"Unit" -> "Unit" quad Sigma_2 = l:"Unit" -> ("Unit" -> "Unit"). $

*13.5.8　解*<tapl-sol-13-5-8>　这个系统中有些良类型项无法正规化。习题 13.1.2 给了一例，这里再举一例。

```
t₁ = λr:Ref (Unit→Unit). (r := (λx:Unit. (!r)x); (!r) unit);
t₂ = ref (λx:Unit. x);
```

把 $t_1$ 应用于 $t_2$ 就得到一个（良类型的）发散项。更一般地说，可以按如下步骤用引用定义任意递归函数。有些函数式语言的实现实际上就使用这一技巧。

+ 分配一个引用单元，先用类型合适的虚设函数初始化：
  ```
  factref = ref (λn:Nat.0);
  ▶ factref : Ref (Nat → Nat)
  ```
+ 定义所需函数的主体，用引用单元的内容进行递归调用：
  ```
  factbody = λn:Nat.
    if iszero n then 1 else times n ((!factref)(pred n));
  ▶ factbody : Nat → Nat
  ```
+ 把真正的主体存进引用单元，完成“回填”：`factref := factbody;`
+ 取出引用单元的内容，即可使用：
  ```
  fact = !factref;
  fact 5;
  ▶ 120 : Nat
  ```

*14.1.1　解*<tapl-sol-14-1-1>　给 `error` 标上它应具有的类型会破坏类型保持性。例如下列良类型项中，`error as T` 是带类型标注的异常语法。

```
(λx:Nat.x) ((λy:Bool.5) (error as Bool));
```

它只需一步就求值到类型有误的项 `(λx:Nat.x) (error as Bool)`。当求值规则把错误从出错点逐级向上传播到程序顶层时，我们可以将它看作具有不同类型。T-Error 规则的灵活性正好允许这样做。

*14.3.1　解*<tapl-sol-14-3-1>　《The Definition of Standard ML》（Milner、Tofte、Harper 和 MacQueen，1997；Milner 和 Tofte，1991b）给出了 `exn` 类型的形式定义。相关的处理见 Harper 和 Stone（2000）。

*14.3.2　解*<tapl-sol-14-3-2>　见 Leroy 和 Pessaux（2000）。

*14.3.3　解*<tapl-sol-14-3-3>　见 Harper 等（1993）。

*15.2.1　解*<tapl-sol-15-2-1>

#align(center, image("deriv15a.svg", width: 85%))

*15.2.2　解*<tapl-sol-15-2-2>　还有很多结论相同的推导。例如：

#align(center, image("deriv15b.svg", width: 92%))

又如：

#align(center, image("deriv15c.svg", width: 92%))

事实上，正如第二个例子所暗示的，对本演算中每一个可推导的断言，都有无穷多棵类型推导树。

*15.2.3　解*<tapl-sol-15-2-3>

+ 我数出六个：`{a:Top,b:Top}`、`{b:Top,a:Top}`、`{a:Top}`、`{b:Top}`、`{}` 和 `Top`。
+ 例如，取 $S_0$ 为 `{}`，$S_1$ 为 `{a:Top}`，$S_2$ 为 `{a:Top,b:Top}`，$S_3$ 为 `{a:Top,b:Top,c:Top}`，依此类推。
+ 例如，取 $T_0=S_0 -> "Top"$，$T_1=S_1 -> "Top"$，$T_2=S_2 -> "Top"$，依此类推。

*15.2.4　解*<tapl-sol-15-2-4>　（1）没有。若有，则它必定是箭头类型或记录类型（显然不能是 Top）。但记录不可能是任何箭头类型的子类型，反过来也一样。（2）也没有。若存在这样的箭头类型 $T_1 -> T_2$，它的定义域 $T_1$ 必须是其他每个类型 $S_1$ 的子类型。上一问已说明这不可能。

*15.2.5　解*<tapl-sol-15-2-5>　若想保留现有的求值语义，增加这条规则并不妥当。例如它允许推出 `Nat×Bool <: Nat`，使卡住的项 `succ (5,true)` 成为良类型项，破坏进展定理。在“coercion 语义”（§15.6）中这条规则是安全的，不过即使在那里，它也会给子类型检查算法带来困难。

*15.3.1　解*<tapl-sol-15-3-1>　向子类型关系加入不合理的类型对，既能破坏保持性，也能破坏进展性。例如，加入公理 `{x:{}} <: {x:Top→Top}` 便可对项 `t = ({x={}}.x){}` 推出 $Gamma tack.r t:"Top"$。但它一步就走到不可定型的 `{}{}`，违背保持性。又如加入公理 `{} <: Top→Top`，则 `{}{}` 可以定型，但它卡住了又不是值，违背进展性。

反过来，漏掉本演算的一条子类型规则，并不会破坏进展性。进展性只要求良类型项能继续求值或已是值，而删去规则只会缩小可定型项的范围。对于保持性，最值得细看的是传递规则 S-Trans。即使删去它，仍可连续两次使用 subsumption 规则 T-Sub，得到相同的定型判断。例如，我们总可以把下面的推导

#align(center, image("deriv15d.svg", width: 48%))

改写成

#align(center, image("deriv15e.svg", width: 52%))

*15.3.2　解*<tapl-sol-15-3-2>

+ 对子类型推导作归纳。由图 15-1、15-3 可知，`S <: T₁→T₂` 的最后一条规则只能是 S-Refl、S-Trans 或 S-Arrow。若是 S-Refl，结论显然，因为 $S=T_1 -> T_2$，由自反性即可推出 `T₁ <: T₁` 和 `T₂ <: T₂`。若是 S-Trans，则对某个 $U$，有两个子推导分别以 `S <: U` 和 `U <: T₁→T₂` 为结论。对第二个子推导应用归纳假设，得 $U=U_1 -> U_2$，其中 `T₁ <: U₁`，`U₂ <: T₂`。既然 $U$ 是箭头类型，就能对第一个子推导应用归纳假设，得到 $S=S_1 -> S_2$，其中 `U₁ <: S₁`，`S₂ <: U₂`。最后两次应用 S-Trans，把这几个事实合起来，分别从 `T₁ <: U₁ <: S₁` 和 `S₂ <: U₂ <: T₂` 得到 `T₁ <: S₁` 和 `S₂ <: T₂`。若最后一条是 S-Arrow，$S$ 已具有所需形式，其直接子推导正是关于 $S$ 各分量所需的事实。
+ 对子类型推导作归纳。查看规则可知，$S "<:" {l_1:T_1,…,l_n:T_n}$ 的最后一条规则只能是 S-Refl、S-Trans、S-RcdWidth、S-RcdDepth 或 S-RcdPerm。S-Refl 情形平凡，后三条记录规则也都立即得到结论。若为 S-Trans，则对某个 $U$ 有两个子推导，结论分别为 $S "<:" U$ 和 $U "<:" {l_1:T_1,…,l_n:T_n}$。对第二个子推导应用归纳假设可知，$U$ 形如 ${u_1:U_1,…,u_o:U_o}$，其标签集合包含所有 $l_i$，且每逢 $l_i=u_a$ 都有 $U_a "<:" T_i$。既然 $U$ 是记录类型，就能对第一个子推导应用归纳假设，得 $S={k_1:S_1,…,k_m:S_m}$，其标签集合包含所有 $u_a$，且每逢 $u_a=k_j$ 都有 $S_j "<:" U_a$。由集合包含的传递性，$S$ 含有 $T$ 的所有标签。又对每一对 $l_i=k_j$，总有某个 $a$ 使 $u_a=l_i$，由 $S_j "<:" U_a$ 和 $U_a "<:" T_i$，用 S-Trans 得 $S_j "<:" T_i$。（这里元变量名起得有点别扭，实在是拉丁字母不够用了。）

*15.3.6　解*<tapl-sol-15-3-6>　两部分都对类型推导作归纳，这里只给出第一部分的论证。查看规则，$tack.r v:T_1 -> T_2$ 的推导最后必是 T-Abs 或 T-Sub。若是 T-Abs，从规则的前提立即得到结论。现设最后用的是 T-Sub。从其前提有 $tack.r v:S$ 和 $S "<:" T_1 -> T_2$。由反演引理（15.3.2），$S$ 必形如 $S_1 -> S_2$。由归纳假设即得结论。

*16.1.2　解*<tapl-sol-16-1-2>　（1）直接对 $S$ 的结构作归纳。

（2）由（1）可先消去所有 S-Refl。再对所得推导作归纳，把每个直接子推导改成既不用 S-Refl 也不用 S-Trans 的推导。如果末条规则是 S-Top、S-Arrow 或 S-Rcd，保留末条规则即可。如果末条规则是 S-Trans，归纳假设给出了 $S "<:" U$ 和 $U "<:" T$ 的两棵推导，二者都已不用这两条规则。现在只须把它们合成为同样不使用这两条规则的 $S "<:" T$ 的推导。#footnote[译注：这里把最后的合成单独写成对中间类型的归纳，以说明每次递归所依据的量确实变小。]

对中间类型 $U$ 的大小作归纳，考察两棵推导的末条规则。

- 若右边以 S-Top 收尾，则 $T="Top"$，用 S-Top 即得 $S "<:" "Top"$。若左边以 S-Top 收尾，则 $U="Top"$，右边也只能用 S-Top。
- 若两边都以 S-Arrow 收尾，则 $S=S_1 -> S_2$，$U=U_1 -> U_2$，$T=T_1 -> T_2$。在参数类型一侧，按 $T_1 "<:" U_1$、$U_1 "<:" S_1$ 的次序合成，得 $T_1 "<:" S_1$。在结果类型一侧，由 $S_2 "<:" U_2$、$U_2 "<:" T_2$ 合成得 $S_2 "<:" T_2$。两次合成的中间类型分别是 $U_1$ 和 $U_2$，都小于 $U$，故可用归纳假设。最后用 S-Arrow 即得 $S "<:" T$。
- 若两边都以 S-Rcd 收尾，则 $T$ 的每个标签也在 $U$ 和 $S$ 中出现。对每个这样的标签，以它在 $U$ 中的字段类型为中间类型，按归纳假设合成相应的字段推导，再用一次 S-Rcd。
- S-Arrow 和 S-Rcd 一左一右的情形不可能发生，因为它们对 $U$ 的最外层构造要求不同。

*16.1.3　解*<tapl-sol-16-1-3>　加入 Bool 时，引理 16.1.2 的第一部分应略加修改：“对于每个类型 $S$，都能推出 $S "<:" S$，且只在类型 Bool 上才需要使用 S-Refl。”另一种做法是把 `Bool <: Bool` 作为规则加入子类型定义，再证明在扩充后的系统中可以去掉 S-Refl。

*16.2.5　解*<tapl-sol-16-2-5>　对声明式类型推导作归纳，按最后所用的规则分类。

- T-Var。$t=x$，$Gamma(x)=T$。由 TA-Var 立即成立。
- T-Abs。$t=lambda x:T_1.t_2$，$Gamma,x:T_1 tack.r t_2:T_2$，$T=T_1 -> T_2$。由归纳假设，对某个 $S_2 "<:" T_2$，有 $Gamma,x:T_1 "⊢▶" t_2:S_2$。由 TA-Abs 得 $Gamma "⊢▶" t:T_1 -> S_2$。再由 S-Arrow 得 $T_1 -> S_2 "<:" T_1 -> T_2$。
- T-App。$t=t_1 thin t_2$，$Gamma tack.r t_1:T_(11) -> T_(12)$，$Gamma tack.r t_2:T_(11)$，$T=T_(12)$。由归纳假设，对某个 $S_1 "<:" T_(11) -> T_(12)$ 有 $Gamma "⊢▶" t_1:S_1$，对某个 $S_2 "<:" T_(11)$ 有 $Gamma "⊢▶" t_2:S_2$。由子类型反演引理（15.3.2），$S_1=S_(11) -> S_(12)$，其中 $T_(11) "<:" S_(11)$，$S_(12) "<:" T_(12)$。由传递性 $S_2 "<:" S_(11)$，再由算法式子类型的完备性知算法也能导出这个判断。于是由 TA-App 得 $Gamma "⊢▶" t_1 thin t_2:S_(12)$，而已知 $S_(12) "<:" T_(12)$。
- T-Rcd。$t={l_1=t_1,…,l_n=t_n}$，对每个 $i$ 有 $Gamma tack.r t_i:T_i$，且 $T={l_1:T_1,…,l_n:T_n}$。结论直接得出。
- T-Proj。$t=t_1.l_j$，$Gamma tack.r t_1:{l_1:T_1,…,l_n:T_n}$，$T=T_j$。类似应用的情形。
- T-Sub。已知 $t:S$ 和 $S "<:" T$。利用归纳假设与子类型的传递性即得。

*16.2.6　解*<tapl-sol-16-2-6>　声明式规则可为 `λx:{a:Nat}.x` 指派 `{a:Nat}→{a:Nat}` 和 `{a:Nat}→Top` 两种类型。但没有 S-Arrow，它们就不可比，而且不存在同时位于二者之下的类型。

*16.3.2　解*<tapl-sol-16-3-2>　先给出两个相互递归的算法，下面将证明，它们分别算出类型 $S,T$ 的 join $J$ 和 meet $M$。第二个算法也可能报告失败，表示这两个类型没有 meet。

#block(inset: 7pt, stroke: .4pt)[
*计算 $S or T$*
+ 若 $S=T="Bool"$，返回 Bool。
+ 若 $S=S_1 -> S_2$，$T=T_1 -> T_2$，且 $S_1 and T_1=M_1$、$S_2 or T_2=J_2$，返回 $M_1 -> J_2$。
+ 若 $S={k_1:S_1,…,k_m:S_m}$，$T={l_1:T_1,…,l_n:T_n}$，则取两者标签的交集，记为 $j_1,…,j_q$。对每个 $j_l=k_j=l_i$ 计算 $J_l=S_j or T_i$，返回 ${j_1:J_1,…,j_q:J_q}$。
+ 其他情况返回 Top。
]

#block(inset: 7pt, stroke: .4pt)[
*计算 $S and T$*
+ 若 $T="Top"$，返回 $S$。
+ 若 $S="Top"$，返回 $T$。
+ 若 $S=T="Bool"$，返回 Bool。
+ 若 $S=S_1 -> S_2$，$T=T_1 -> T_2$，且 $S_1 or T_1=J_1$、$S_2 and T_2=M_2$，返回 $J_1 -> M_2$。
+ 若 $S={k_1:S_1,…,k_m:S_m}$，$T={l_1:T_1,…,l_n:T_n}$，则取两者标签的并集，记为 $m_1,…,m_q$。每逢 $m_l=k_j=l_i$，取 $M_l=S_j and T_i$；若 $m_l=k_j$ 仅出现于 $S$，取 $M_l=S_j$；若 $m_l=l_i$ 仅出现于 $T$，取 $M_l=T_i$。返回 ${m_1:M_1,…,m_q:M_q}$。
+ 其他情况失败。
]

在第一个算法的箭头分支中，对第二个算法的调用可能失败。这时落入最后一个情形，返回 Top。例如 `(Bool→Top) ∨ ({}→Top) = Top`。

因为每次递归调用中 $S,T$ 的总大小都变小，容易验证两个算法都是全函数（都不会发散）。此外，有共同下界时，计算 meet 的算法决不会报告失败。

*引理 A.10*　若 $L "<:" S$ 且 $L "<:" T$，则对某个 $M$ 有 $S and T=M$。□

*证明*　对 $S$（或等价地对 $T$）的大小作归纳，按 $S,T$ 的形状分类。若有一个是 Top，按定义的前两种情形，meet 就是另一个类型。两者形状不同且都不是 Top 的情形不可能发生，否则子类型反演引理（15.3.2）对 $L$ 的形状会提出矛盾的要求。例如 $S$ 是箭头则 $L$ 须为箭头，可若 $T$ 是记录，$L$ 又须为记录。#footnote[严格地说，引理 15.3.2 未处理 Bool。对 Bool 补充的情形只需说，它唯一的子类型是它自身。]只剩三种情形。

若 $S,T$ 都是 Bool，适用定义的第三种情形，立即得证。

若 $S=S_1 -> S_2$，$T=T_1 -> T_2$，计算 join 的算法是全函数，故第一次递归调用返回某个 $J_1$。由反演引理，$L$ 形如 $L_1 -> L_2$，其中 $L_2 "<:" S_2$ 且 $L_2 "<:" T_2$。因此 $L_2$ 是 $S_2,T_2$ 的公共下界，归纳假设说明求 $S_2 and T_2$ 不会失败，而会返回某个 $M_2$。于是 $S and T=J_1 -> M_2$。

最后，若 $S,T$ 是上述记录类型，反演引理说明 $L$ 必为记录类型，标签集包含 $S,T$ 两个标签集的并集。对二者共有的标签，该引理还说明 $L$ 中的字段是 $S,T$ 相应字段的共同子类型，从而这些求共有标签上字段类型的 meet 时，每次递归调用都会成功。□

下面验证这两个定义确实计算 join 和 meet。命题 A.11 证明所得的 join 是 $S,T$ 的上界，所得的 meet 是它们的下界。命题 A.12 证明这个 join 小于等于任一公共上界，这个 meet 大于等于任一公共下界。

*命题 A.11*

+ 若 $S or T=J$，则 $S "<:" J$ 且 $T "<:" J$。
+ 若 $S and T=M$，则 $M "<:" S$ 且 $M "<:" T$。□

*证明*　对 $S and T=M$ 或 $S or T=J$ 的“推导”大小直接作归纳，即对计算 $M$ 或 $J$ 时调用两个递归定义的次数作归纳。□

*命题 A.12*

+ 若 $S or T=J$，且对某个 $U$ 有 $S "<:" U$ 且 $T "<:" U$，则 $J "<:" U$。
+ 若 $S and T=M$，且对某个 $L$ 有 $L "<:" S$ 且 $L "<:" T$，则 $L "<:" M$。□

*证明*　对 $S,T$ 的大小归纳，一并证明两点（其实几乎选什么作归纳都可以）。给定 $S,T$，依次考察两个断言。

第（1）点按 $U$ 的形式分类。若 $U="Top"$，则任意 $J$ 都有 $J "<:" "Top"$。若 $U="Bool"$，则反演引理（15.3.2）说明 $S,T$ 也都是 Bool，故 $J="Bool"$。其余情形较有意思。若 $U=U_1 -> U_2$，则由反演引理，$S=S_1 -> S_2$、$T=T_1 -> T_2$，且 $U_1 "<:" S_1$、$U_1 "<:" T_1$、$S_2 "<:" U_2$、$T_2 "<:" U_2$。由归纳假设，$S_1,T_1$ 的 meet $M_1$ 在 $U_1$ 之上，$S_2,T_2$ 的 join $J_2$ 在 $U_2$ 之下。由 S-Arrow 即得 $M_1 -> J_2 "<:" U_1 -> U_2$。

若 $U$ 是记录类型，则由反演引理，$S,T$ 也都是记录类型，标签都包含 $U$ 的标签，且 $U$ 的每个字段类型都是 $S,T$ 中相应字段的超类型。因此 $S,T$ 的 join 至少包含 $U$ 中的标签。由归纳假设，join 中这些标签对应的字段类型都是 $U$ 中相应字段类型的子类型。由 S-Rcd 得 $J "<:" U$。

对（2）再按 $S,T$ 的形式分类。若其中之一是 Top，则 meet 是另一个，立即得证。两者形状不同且都不是 Top 的情况不可能发生，理由同 A.10。若二者都是 Bool，也立即得证。剩下值得讨论的是二者同为箭头或同为记录的情况。

若 $S=S_1 -> S_2$ 且 $T=T_1 -> T_2$，反演引理要求 $L=L_1 -> L_2$，其中 $S_1 "<:" L_1$，$T_1 "<:" L_1$，$L_2 "<:" S_2$，$L_2 "<:" T_2$。由归纳假设，$S_1,T_1$ 的 join $J_1$ 在 $L_1$ 之下，$S_2,T_2$ 的 meet $M_2$ 在 $L_2$ 之上。由 S-Arrow 得 $L_1 -> L_2 "<:" J_1 -> M_2$。

若 $S,T$ 是记录类型，则由反演引理，$L$ 也是，且它至少有 $S,T$ 的所有标签，对应字段处于子类型关系。对 $S,T$ 的 meet $M$ 中的每个标签 $m_l$ 分三种情况。若它在 $S,T$ 中都有，则它在 $M$ 中的类型就是两个相应字段类型的 meet。由归纳假设，$L$ 中相应字段的类型是这个 meet 的子类型。若它仅在 $S$ 中有，则 $M$ 中相应类型和 $S$ 中一样，而我们已知 $L$ 中的类型较小。仅在 $T$ 中有时也类似。□

*16.3.3　解*<tapl-sol-16-3-3>　这个项的最小类型是 Top，即 Bool 和 `{}` 的 join。但这个项竟然能定型，恐怕应看作语言的一个缺点。很难想象程序员真的打算写这种表达式：毕竟无法对 Top 型的值执行任何操作，算它出来又有什么意思呢！对此有两种处理方式。一种是直接去掉 Top，使 join 成为部分运算。另一种是保留 Top，但类型检查器一旦遇到最小类型为 Top 的项就发出警告。

*16.3.4　解*<tapl-sol-16-3-4>　处理 Ref 很直接。给计算 meet 和 join 的算法各加一个分支。若 $S="Ref"(S_1)$、$T="Ref"(T_1)$、$S_1 "<:" T_1$ 且 $T_1 "<:" S_1$，则 $S or T$ 和 $S and T$ 都取 $"Ref"(T_1)$。

但若通过 Source、Sink 构造子细化 Ref，就有大麻烦了：子类型关系未必有 join 或 meet！例如，`Ref{a:Nat,b:Bool}` 与 `Ref{a:Nat}` 都是 `Source{a:Nat}` 和 `Sink{a:Nat,b:Bool}` 的子类型，但无法在这两个上界之下选出原先两个引用类型的最小公共上界。

处理这一困难有多种办法。最简单的也许是在系统中只加 Source 或只加 Sink。对许多应用而言这已足够。例如 §18.12 中改进的类实现只用 Source。反过来，在带通道类型的并发语言（§15.5）中，我们也许更愿意只要 Sink，因为这样就能定义一个服务器进程，只向外传递访问通道上的“发送能力”，接收能力则只需留给服务器进程本身。

只有 Source 时，按下面的方式修改 join 算法后，它仍是完备的。还要保留上面的 Ref 分支，并对 meet 算法作相应的修改。下列四种情形中只要 $S_1 or T_1=J_1$，都返回 $"Source"(J_1)$：

```
S = Ref(S₁)      T = Ref(T₁)
S = Source(S₁)   T = Source(T₁)
S = Ref(S₁)      T = Source(T₁)
S = Source(S₁)   T = Ref(T₁)
```

另一种方法由 Hennessy 和 Riely（1998）提出。细化 Ref 类型构造子，使它从一个参数变为两个。`Ref S T` 的元素是可以写入 $S$ 型元素并读出 $T$ 型元素的引用单元。新的 Ref 对第一个参数逆变，对第二个参数协变。现在可把 `Sink S` 定义为 `Ref S Top` 的缩写，把 `Source T` 定义为 `Ref Bot T`。

*16.4.1　解*<tapl-sol-16-4-1>　需要增加以下规则。

$ frac(Gamma "⊢▶" t_1:T_1 quad T_1="Bot" quad Gamma "⊢▶" t_2:T_2 quad Gamma "⊢▶" t_3:T_3 quad T_2 or T_3=T,
Gamma "⊢▶" "if" t_1 "then" t_2 "else" t_3:T) quad "(TA-If)" $

以下备选规则很诱人，也安全，因为 Bot 是空的，求值 $t_1$ 永远不会产生正常结果。

$ frac(Gamma "⊢▶" t_1:T_1 quad T_1="Bot" quad Gamma "⊢▶" t_2:T_2 quad Gamma "⊢▶" t_3:T_3,
Gamma "⊢▶" "if" t_1 "then" t_2 "else" t_3:"Bot") quad "(TA-If)" $

但它会为某些项指派声明式规则无法指派的类型，选它就会破坏定理 16.2.4。

*17.3.1　解*<tapl-sol-17-3-1>　把命题 16.3.2 所附习题中的算法写成代码即可。

```ocaml
let rec join tyS tyT =
  match (tyS,tyT) with
    (TyArr(tyS1,tyS2),TyArr(tyT1,tyT2))  -> 
      (try TyArr(meet tyS1 tyT1, join tyS2 tyT2)
        with Not_found  -> TyTop)
  | (TyBool,TyBool)  -> 
      TyBool
  | (TyRecord(fS), TyRecord(fT))  -> 
      let labelsS = List.map (fun (li,_)  -> li) fS in
      let labelsT = List.map (fun (li,_)  -> li) fT in
      let commonLabels =
        List.find_all (fun l  -> List.mem l labelsT) labelsS in
      let commonFields =
        List.map (fun li  -> 
                    let tySi = List.assoc li fS in
                    let tyTi = List.assoc li fT in
                    (li, join tySi tyTi))
                 commonLabels in
      TyRecord(commonFields)
  | _  -> 
      TyTop
and meet tyS tyT =
  match (tyS,tyT) with
    (_, TyTop) -> tyS
  | (TyTop, _) -> tyT
  | (TyArr(tyS1,tyS2),TyArr(tyT1,tyT2)) ->
      TyArr(join tyS1 tyT1, meet tyS2 tyT2)
  | (TyBool,TyBool)  -> 
      TyBool
  | (TyRecord(fS), TyRecord(fT))  -> 
      let labelsS = List.map (fun (li,_)  -> li) fS in
      let labelsT = List.map (fun (li,_)  -> li) fT in
      let allLabels =
        List.append
          labelsS
          (List.find_all
            (fun l  -> not (List.mem l labelsS)) labelsT) in
      let allFields =
        List.map (fun li  -> 
                    if List.mem li labelsS && List.mem li labelsT then
                      let tySi = List.assoc li fS in
                      let tyTi = List.assoc li fT in
                      (li, meet tySi tyTi)
                    else if List.mem li labelsS then
                      (li, List.assoc li fS)
                    else
                      (li, List.assoc li fT))
                 allLabels in
      TyRecord(allFields)
  | _  -> 
      raise Not_found
let rec typeof ctx t =
  match t with
    ...
  | TmTrue(fi)  -> 
      TyBool
  | TmFalse(fi)  -> 
      TyBool
  | TmIf(fi,t1,t2,t3)  -> 
      if subtype (typeof ctx t1) TyBool then
        join (typeof ctx t2) (typeof ctx t3)
      else error fi "条件式的判断条件不是布尔值"
```

#footnote[原书的 meet 分支在正在遍历的 allLabels 中查找当前标签，条件总为真。此处检查标签是否同时属于两个输入记录，并补上其中一方为 Top 时计算 meet 的两个分支。]

*17.3.2　解*<tapl-sol-17-3-2>　见 rcssubbot 实现。

*18.6.1　解*<tapl-sol-18-6-1>

```
DecCounter = {get:Unit→Nat, inc:Unit→Unit, reset:Unit→Unit,
              dec:Unit→Unit};
decCounterClass =
  λr:CounterRep.
    let super = resetCounterClass r in
      {get = super.get,
       inc = super.inc,
       reset = super.reset,
       dec = λ_:Unit. r.x:=pred(!(r.x))};
```

*18.7.1　解*<tapl-sol-18-7-1>

```
BackupCounter2 = {get:Unit→Nat, inc:Unit→Unit,
                  reset:Unit→Unit, backup: Unit→Unit,
                  reset2:Unit→Unit, backup2: Unit→Unit};
BackupCounterRep2 = {x: Ref Nat, b: Ref Nat, b2: Ref Nat};
backupCounterClass2 =
  λr:BackupCounterRep2.
    let super = backupCounterClass r in
       {get = super.get, inc = super.inc,
        reset = super.reset, backup = super.backup,
        reset2 = λ_:Unit. r.x:=!(r.b2),
        backup2 = λ_:Unit. r.b2:=!(r.x)};
```

*18.11.1　解*<tapl-sol-18-11-1>

```
instrCounterClass =
  λr:InstrCounterRep.
     λself: Unit→InstrCounter.
       λ_:Unit.
         let super = setCounterClass r self unit in
            {get = λ_:Unit. (r.a:=succ(!(r.a)); super.get unit),
             set = λi:Nat. (r.a:=succ(!(r.a)); super.set i),
             inc = super.inc,
             accesses = λ_:Unit. !(r.a)};
ResetInstrCounter = {get:Unit→Nat, set:Nat→Unit,
                     inc:Unit→Unit, accesses:Unit→Nat,
                     reset:Unit→Unit};
resetInstrCounterClass =
  λr:InstrCounterRep.
     λself: Unit→ResetInstrCounter.
       λ_:Unit.
         let super = instrCounterClass r self unit in
            {get = super.get,
             set = super.set,
             inc = super.inc,
             accesses = super.accesses,
             reset = λ_:Unit. r.x:=0};
BackupInstrCounter = {get:Unit→Nat, set:Nat→Unit,
                      inc:Unit→Unit, accesses:Unit→Nat,
                      backup:Unit→Unit, reset:Unit→Unit};
BackupInstrCounterRep = {x: Ref Nat, a: Ref Nat, b: Ref Nat};
backupInstrCounterClass =
  λr:BackupInstrCounterRep.
     λself: Unit→BackupInstrCounter.
       λ_:Unit.
         let super = resetInstrCounterClass r self unit in
            {get = super.get,
             set = super.set,
             inc = super.inc,
             accesses = super.accesses,
             reset = λ_:Unit. r.x:=!(r.b),
             backup = λ_:Unit. r.b:=!(r.x)};
newBackupInstrCounter =
  λ_:Unit. let r = {x=ref 1, a=ref 0, b=ref 0} in
              fix (backupInstrCounterClass r) unit;
```

*18.13.1　解*<tapl-sol-18-13-1>　可以用引用单元测试对象的同一性。扩充对象的内部表示，添加 Ref Nat 型的实例变量 id。

```
IdCounterRep = {x: Ref Nat, id: Ref (Ref Nat)};
```

再加一个直接返回 id 字段的 id 方法。

```
IdCounter = {get:Unit→Nat, inc:Unit→Unit, id:Unit→(Ref Nat)};
idCounterClass =
  λr:IdCounterRep.
    {get = λ_:Unit. !(r.x),
     inc = λ_:Unit. r.x:=succ(!(r.x)),
     id = λ_:Unit. !(r.id)};
```

现在，sameObject 函数接受两个带有 id 方法的对象，检查这两个方法返回的引用是否相同。

```
sameObject =
  λa:{id:Unit→(Ref Nat)}. λb:{id:Unit→(Ref Nat)}.
    ((b.id unit) := 1;
     (a.id unit) := 0;
     iszero (!(b.id unit)));
```

诀窍是用别名检查两个引用单元是否相同：先确保第二个单元的值非零，再向第一个写入零，最后检查第二个是否也变成了零。

*19.4.1　解*<tapl-sol-19-4-1>　每个类声明都必须包含 extends 子句，而这些子句不允许成环，所以从任一类出发，extends 链最终一定以 Object 结束。

*19.4.2　解*<tapl-sol-19-4-2>　一个明显的简化是把 cast 的三条类型规则合成一条，
$ frac(Gamma tack.r t_0:D, Gamma tack.r (C)t_0:C) quad "(T-Cast)" $
并去掉 stupid cast 这一概念。另一个简化是省去构造器，反正它们什么也不做。

*19.4.6　解*<tapl-sol-19-4-6>

+ 为 FJ 定义接口是例行工作。
+ 假设声明如下接口。
  ```java
  interface A {}
  interface B {}
  interface C extends A,B {}
  interface D extends A,B {}
  ```
  A 和 B 都是 C 和 D 的公共上界。没有哪个公共上界同时是 A 和 B 的子类型，因此 C 和 D 没有 join。
+ 条件表达式通常使用的算法式规则是
  $ frac(Gamma tack.r t_1:"boolean" quad Gamma tack.r t_2:E_2 quad Gamma tack.r t_3:E_3, Gamma tack.r t_1 ? t_2 : t_3 : E_2 or E_3). $
  Java 使用以下受限规则：
  $ frac(Gamma tack.r t_1:"boolean" quad Gamma tack.r t_2:E_2 quad Gamma tack.r t_3:E_3 quad Gamma tack.r E_2 "<:" E_3, Gamma tack.r t_1 ? t_2 : t_3 : E_3) $
  $ frac(Gamma tack.r t_1:"boolean" quad Gamma tack.r t_2:E_2 quad Gamma tack.r t_3:E_3 quad Gamma tack.r E_3 "<:" E_2, Gamma tack.r t_1 ? t_2 : t_3 : E_2). $
  凭直觉，这些规则似乎满足 soundness。用 FJ 的小步操作语义来检验，却很容易构造出违反类型保持性的例子。

*19.4.7　解*<tapl-sol-19-4-7>　出人意料的是，处理 super 比处理 self 更难，因为得有办法记住“当前正在执行的方法体”来自哪个类。至少有以下两种做法。

+ 给项加标注，指明 super 引用应该到何处查找。
+ 增加预处理步骤，改写整个类表，把对 super 的引用改为对 this 的引用，通过改编方法名来指明它们来自哪个类。

*19.5.1　解*<tapl-sol-19-5-1>　在给出主要证明前，先建立几个必要的引理。和以往一样，关键的引理（A.14）说明替换如何保持定型。

*引理 A.13*　若 $"mtype"(m,D)=overline(C) -> C_0$，则对一切 $C "<:" D$，都有 $"mtype"(m,C)=overline(C) -> C_0$。□

*证明*　直接对 $C "<:" D$ 的推导作归纳。注意，无论 $m$ 是否定义在 $"CT"(C)$ 中，若 $"CT"(C)="class" C "extends" E {…}$，且超类 $E$ 已有方法 $m$，则继承规则和对 method overriding 的检查保证 $"mtype"(m,C)$ 与 $"mtype"(m,E)$ 相同。□

*引理 A.14（项替换保持定型）*　若 $Gamma,overline(x):overline(B) tack.r t:D$，且 $Gamma tack.r overline(s):overline(A)$，其中 $overline(A) "<:" overline(B)$，则对某个 $C "<:" D$ 有 $Gamma tack.r [overline(x) |-> overline(s)]t:C$。□

*证明*　对 $Gamma,overline(x):overline(B) tack.r t:D$ 的推导作归纳。直觉与带子类型的 λ 演算完全相同，细节自然略有出入。最后两种情形最有意思。以下用 $sigma$ 表示同时替换 $[overline(x) |-> overline(s)]$。

- T-Var。$t=x$，上下文中有 $x:D$。若 $x$ 不在 $overline(x)$ 中，则 $sigma x=x$，结论显然。若 $x=x_i$ 且 $D=B_i$，则 $sigma x=s_i$，取 $C=A_i$ 即可。
- T-Field。$t=t_0.f_i$，在扩充上下文中 $t_0:D_0$，$"fields"(D_0)=overline(C) thin overline(f)$，$D=C_i$。由归纳假设，存在 $C_0 "<:" D_0$ 使 $Gamma tack.r sigma t_0:C_0$。容易验证，对某些字段 $overline(D) thin overline(g)$ 有 $"fields"(C_0)=("fields"(D_0),overline(D) thin overline(g))$。由 T-Field，$Gamma tack.r (sigma t_0).f_i:C_i$。
- T-Invk。$t=t_0.m(overline(t))$，在扩充上下文中 $t_0:D_0$、$overline(t):overline(D)$，且 $"mtype"(m,D_0)=overline(E) -> D$，$overline(D) "<:" overline(E)$。由归纳假设有 $Gamma tack.r sigma t_0:C_0$、$C_0 "<:" D_0$，以及 $Gamma tack.r sigma overline(t):overline(C)$、$overline(C) "<:" overline(D)$。由引理 A.13 得 $"mtype"(m,C_0)=overline(E) -> D$。又由传递性 $overline(C) "<:" overline(E)$。故由 T-Invk，$Gamma tack.r (sigma t_0).m(sigma overline(t)):D$。
- T-New。$t="new" D(overline(t))$，$"fields"(D)=overline(D) thin overline(f)$，在扩充上下文中 $overline(t):overline(C)$，且 $overline(C) "<:" overline(D)$。归纳假设给出 $Gamma tack.r sigma overline(t):overline(E)$，其中 $overline(E) "<:" overline(C)$。由传递性 $overline(E) "<:" overline(D)$。故由 T-New 得 $Gamma tack.r "new" D(sigma overline(t)):D$。
- T-UCast。$t=(D)t_0$，扩充上下文中 $t_0:C$，$C "<:" D$。由归纳假设，存在 $E "<:" C$ 使 $Gamma tack.r sigma t_0:E$。由传递性 $E "<:" D$，应用 T-UCast 得 $Gamma tack.r (D)(sigma t_0):D$。
- T-DCast。$t=(D)t_0$，扩充上下文中 $t_0:C$，$D "<:" C$ 且 $D != C$。同前存在 $E "<:" C$ 使 $Gamma tack.r sigma t_0:E$。若 $E "<:" D$ 或 $D "<:" E$，分别用 T-UCast 或 T-DCast 得 $Gamma tack.r (D)(sigma t_0):D$。若 $D,E$ 不可比，则用 T-SCast 得出相同结论，附带一个 `stupid warning`。
- T-SCast。$t=(D)t_0$，扩充上下文中 $t_0:C$，$D,C$ 不可比。由归纳假设，存在 $E "<:" C$ 使 $Gamma tack.r sigma t_0:E$。这意味着 $E$ 也不可能是 $D$ 的子类型。因为 FJ 的每个类只有一个直接超类，如果 $E "<:" C$ 且 $E "<:" D$，那么 $C,D$ 必定可比。因此用 T-SCast 得 $Gamma tack.r (D)(sigma t_0):D$，附带一个 `stupid warning`。□

*引理 A.15（弱化）*　若 $Gamma tack.r t:C$ 且 $x in.not "dom"(Gamma)$，则 $Gamma,x:D tack.r t:C$。□

*证明*　直接归纳。□

*引理 A.16*　若 $"mtype"(m,C_0)=overline(D) -> D$ 且 $"mbody"(m,C_0)=(overline(x),t)$，则存在 $D_0$ 和 $C "<:" D$，使 $C_0 "<:" D_0$ 且 $overline(x):overline(D),"this":D_0 tack.r t:C$。□

*证明*　对 $"mbody"(m,C_0)$ 的推导作归纳。基本情形（$m$ 定义在 $C_0$ 中）很容易，因为 $m$ 定义在 $"CT"(C_0)$ 中，且类表良构，必已通过 T-Method 推导出 $overline(x):overline(D),"this":C_0 tack.r t:C$。归纳步也很直接。□

现在可以证明类型安全定理了。

*定理 19.5.1 的证明*　对 $t --> t'$ 的推导作归纳，按末条规则分类。请留意倒数第二个子情形 T-DCast 如何产生 `stupid warning`。

- E-ProjNew。$t=("new" C_0(overline(v))).f_i$，$t'=v_i$，$"fields"(C_0)=overline(D) thin overline(f)$。由 $t$ 的形状可见，$Gamma tack.r t:C$ 的推导末条必为 T-Field，前提是对某个 $D_0$ 有 $Gamma tack.r "new" C_0(overline(v)):D_0$，且 $C=D_i$。类似地，后一推导必以 T-New 结束，前提是 $Gamma tack.r overline(v):overline(C)$ 且 $overline(C) "<:" overline(D)$，还有 $D_0=C_0$。特别地，$Gamma tack.r v_i:C_i$ 且 $C_i "<:" D_i$，即得结论。
- E-InvkNew。$t=("new" C_0(overline(v))).m(overline(u))$，$t'=[overline(x) |-> overline(u),"this" |-> "new" C_0(overline(v))]t_0$，$"mbody"(m,C_0)=(overline(x),t_0)$。$Gamma tack.r t:C$ 的推导最后两条规则必为 T-Invk 与 T-New，其前提给出 $Gamma tack.r "new" C_0(overline(v)):C_0$、$Gamma tack.r overline(u):overline(C)$、$overline(C) "<:" overline(D)$ 和 $"mtype"(m,C_0)=overline(D) -> C$。由引理 A.16，可取 $D_0,B$，使 $overline(x):overline(D),"this":D_0 tack.r t_0:B$，其中 $C_0 "<:" D_0$、$B "<:" C$。由引理 A.15，可向上下文中加入 $Gamma$ 而仍能指派同一类型。再由引理 A.14，存在 $E "<:" B$，使 $Gamma tack.r t':E$。传递性给出 $E "<:" C$，取 $C'=E$ 即成。
- E-CastNew。$t=(D)("new" C_0(overline(v)))$，$C_0 "<:" D$，$t'="new" C_0(overline(v))$。$Gamma tack.r t:C$ 的证明必以 T-UCast 结束，否则 T-SCast 或 T-DCast 的前提与 $C_0 "<:" D$ 矛盾。T-UCast 的前提给出 $Gamma tack.r "new" C_0(overline(v)):C_0$ 以及 $D=C$，结论成立。

同余规则的情形很容易，只展示一种。

- RC-Cast。$t=(D)t_0$，$t'=(D)t'_0$，$t_0 --> t'_0$。按最后使用的类型规则分三种情况。
  - T-UCast。$Gamma tack.r t_0:C_0$，$C_0 "<:" D$，$D=C$。由归纳假设，对某个 $C'_0 "<:" C_0$ 有 $Gamma tack.r t'_0:C'_0$。传递性给出 $C'_0 "<:" C$。由 T-UCast，$Gamma tack.r (C)t'_0:C$，不增加 `stupid warning`。
  - T-DCast。$Gamma tack.r t_0:C_0$，$D "<:" C_0$，$D=C$。由归纳假设，可给 $t'_0$ 指派类型 $C'_0 "<:" C_0$。若 $C'_0 "<:" C$ 或 $C "<:" C'_0$，则用 T-UCast 或 T-DCast 得 $Gamma tack.r (C)t'_0:C$，不增加 `stupid warning`。若二者不可比，则 T-SCast 给出同一结论，同时产生一个 `stupid warning`。
  - T-SCast。$Gamma tack.r t_0:C_0$，$D$ 与 $C_0$ 不可比，且 $D=C$。由归纳假设，可给 $t'_0$ 指派类型 $C'_0 "<:" C_0$。$C'_0$ 与 $C$ 也不可比，故有 $Gamma tack.r (C)t'_0:C$，附带一个 `stupid warning`。□

*20.1.1　解*<tapl-sol-20-1-1>

```
Tree = μX. <leaf:Unit, node:{Nat,X,X}>;
leaf = <leaf=unit> as Tree;
▶ leaf : Tree
node = λn:Nat. λt1:Tree. λt2:Tree. <node={n,t1,t2}> as Tree;
▶ node : Nat →Tree →Tree →Tree
isleaf = λl:Tree. case l of <leaf=u> ⇒true | <node=p> ⇒false;
▶ isleaf : Tree →Bool
label = λl:Tree. case l of <leaf=u> ⇒0 | <node=p> ⇒p.1;
▶ label : Tree →Nat
left = λl:Tree. case l of <leaf=u> ⇒leaf | <node=p> ⇒p.2;
▶ left : Tree →Tree
right = λl:Tree. case l of <leaf=u> ⇒leaf | <node=p> ⇒p.3;
▶ right : Tree →Tree
append = fix (λf:NatList→NatList→NatList.
                λl1:NatList. λl2:NatList.
                if isnil l1 then l2 else
                cons (hd l1) (f (tl l1) l2));
▶ append : NatList →NatList →NatList
preorder = fix (λf:Tree→NatList. λt:Tree.
                  if isleaf t then nil else
                  cons (label t)
                       (append (f (left t)) (f (right t))));
▶ preorder : Tree →NatList
t1 = node 1 leaf leaf;
t2 = node 2 leaf leaf;
t3 = node 3 t1 t2;
t4 = node 4 t3 t3;
l = preorder t4;
hd l;
▶ 4 : Nat
hd (tl l);
▶ 3 : Nat
hd (tl (tl l));
▶ 1 : Nat
```

*20.1.2　解*<tapl-sol-20-1-2>

```
fib = fix (λf: Nat→Nat→Stream. λm:Nat. λn:Nat. λ_:Unit.
         {n, f n (plus m n)}) 0 1;
▶ fib : Stream
```

*20.1.3　解*<tapl-sol-20-1-3>

```
Counter = μC. {get:Nat, inc:Unit→C, dec:Unit→C,
               reset:Unit→C, backup:Unit→C};
c = let create =
       fix (λcr: {x:Nat,b:Nat}→Counter. λs: {x:Nat,b:Nat}.
              {get = s.x,
               inc = λ_:Unit. cr {x=succ(s.x),b=s.b},
               dec = λ_:Unit. cr {x=pred(s.x),b=s.b},
               backup = λ_:Unit. cr {x=s.x,b=s.x},
               reset = λ_:Unit. cr {x=s.b,b=s.b} })
    in create {x=0,b=0};
▶ c : Counter
```

*20.1.4　解*<tapl-sol-20-1-4>

```
D = μX. <nat:Nat, bool:Bool, fn:X→X>;
lam = λf:D→D. <fn=f> as D;
ap = λf:D. λa:D.
       case f of
         <nat=n> ⇒divergeD unit
       | <bool=b> ⇒divergeD unit
       | <fn=f> ⇒f a;
ifd = λb:D. λt:D. λe:D.
        case b of
          <nat=n> ⇒divergeD unit
        | <bool=b> ⇒(if b then t else e)
        | <fn=f> ⇒divergeD unit;
tru = <bool=true> as D;
fls = <bool=false> as D;
ifd fls one zro;
▶ <nat=0> as D : D
ifd fls one fls;
▶ <bool=false> as D : D
```

读者也许会担心，为什么这个系统竟能编码类型有误的项？请注意，我们所做的是用带递归类型的简单类型 λ 演算作元语言，构造一种数据结构来表示由无类型项组成的对象语言。这和用 ML 的数据结构来表示各类有类型或无类型 λ 演算的项一样，并不奇怪。全书讨论实现的各章一直都在用后一种方法。

*20.1.5　解*<tapl-sol-20-1-5>

```
lam = λf:D→D. <fn=f> as D;
ap = λf:D. λa:D. case f of
                    <nat=n> ⇒divergeD unit
                  | <fn=f> ⇒f a
                  | <rcd=r> ⇒divergeD unit;
rcd = λfields:Nat→D. <rcd=fields> as D;
prj = λf:D. λn:Nat. case f of
                    <nat=n> ⇒divergeD unit
                  | <fn=f> ⇒divergeD unit
                  | <rcd=r> ⇒r n;
myrcd = rcd (λn:Nat. if iszero 0 then zro
                      else if iszero (pred n) then one
                      else divergeD unit);
```

*20.2.1　解*<tapl-sol-20-2-1>　以下是一些较有意思的例子的 iso-recursive 写法。

```
Hungry = μA. Nat →A;
f = fix (λf: Nat→Hungry. λn:Nat. fold [Hungry] f);
ff = fold [Hungry] f;
ff1 = (unfold [Hungry] ff) 0;
ff2 = (unfold [Hungry] ff1) 2;
fixT =
  λf:T→T.
    (λx:(μA.A→T). f ((unfold [μA.A→T] x) x))
    (fold [μA.A→T] (λx:(μA.A→T). f ((unfold [μA.A→T] x) x)));
D = μX. X→X;
lam = λf:D→D. fold [D] f;
ap = λf:D. λa:D. (unfold [D] f) a;
Counter = μC. {get:Nat, inc:Unit→C};
c = let create = fix (λcr: {x:Nat}→Counter. λs: {x:Nat}.
                         fold [Counter]
                           {get = s.x,
                            inc = λ_:Unit. cr {x=succ(s.x)}})
    in create {x=0};
c1 = (unfold [Counter] c).inc unit;
(unfold [Counter] c1).get;
```

*21.1.7　解*<tapl-sol-21-1-7>

```
E₂(∅)   = {a}      E₂({a,b})   = {a,c}
E₂({a}) = {a}      E₂({a,c})   = {a,b}
E₂({b}) = {a}      E₂({b,c})   = {a,b}
E₂({c}) = {a,b}    E₂({a,b,c}) = {a,b,c}
```

$E_2$-closed 集合为 ${a}$ 和 ${a,b,c}$。$E_2$-consistent 集合为 $emptyset$、${a}$ 和 ${a,b,c}$。最小不动点是 ${a}$，最大不动点是 ${a,b,c}$。

*21.1.9　解*<tapl-sol-21-1-9>　为了证明自然数的普通归纳原理，定义生成函数 $F in cal(P)(NN) -> cal(P)(NN)$ 为
$ F(X)={0} union {i+1 bar.v i in X}. $
设谓词（即数的集合）$P$ 满足 $P(0)$，且 $P(i)$ 蕴含 $P(i+1)$。这正说明 $F(P) subset.eq P$，即 $P$ 是 $F$-closed 集合。由归纳原理，$mu F subset.eq P$。但 $mu F$ 就是所有自然数组成的集合（事实上这可以作为自然数集合的定义），因此一切 $n in NN$ 都满足 $P(n)$。

对字典序归纳，定义 $F in cal(P)(NN times NN) -> cal(P)(NN times NN)$ 为
$ F(X)={(m,n) bar.v forall (m',n')<(m,n), (m',n') in X}. $
现在设谓词（即数对集合）$P$ 满足：每当所有 $(m',n')<(m,n)$ 都满足 $P(m',n')$，就有 $P(m,n)$。同样，由定义有 $F(P) subset.eq P$，即 $P$ 是 $F$-closed 集合。由归纳原理 $mu F subset.eq P$。最后，要检验 $mu F$ 的确是全体数对的集合（这是论证中唯一的微妙之处）。分两步。首先，$NN times NN$ 是 $F$-closed 集合，这是定义的直接结果。其次，证明其任意真子集都不是 $F$-closed 集合，从而 $NN times NN$ 是最小的 $F$-closed 集合。反设有更小的 $F$-closed 集合 $Y$，取不属于 $Y$ 的最小数对 $(m,n)$。由 $F$ 的定义可见 $F(Y) subset.eq.not Y$，即 $Y$ 不封闭，矛盾。

*21.2.2　解*<tapl-sol-21-2-2>　把树定义成满足如下条件的偏函数 $T in {1,2}^* ⇀ {arrow.r,times,"Top"}$：

- $T(bullet)$ 有定义。
- 若 $T(pi,sigma)$ 有定义，则 $T(pi)$ 有定义。

注意，树节点中符号 $arrow.r,times,"Top"$ 的出现完全不受限制。例如 Top 节点也可以有非平凡的孩子。与 §21.2 一样，我们还重载这三个符号，将它们也用作树上的算子。

取所有树的集合为全集 $cal(U)$，利用熟悉的类型文法构造生成函数
$ F(X)={"Top"} union {T_1 times T_2 bar.v T_1,T_2 in X} union {T_1 -> T_2 bar.v T_1,T_2 in X}. $
由定义可见 $cal(T) subset.eq cal(U)$，故可以比较等式 $cal(T)=nu F$ 和 $cal(T)_f=mu F$ 两侧的集合。下面验证它们确实成立。$cal(T)$ 是 $F$-consistent 集合，余归纳原理给出 $cal(T) subset.eq nu F$。对反向包含，只须对任一 $T in nu F$ 检验定义 21.2.1 的最后两个条件，可以对 $pi$ 的长度作归纳。因 $cal(T)_f$ 是 $F$-closed 集合，归纳原理给出 $mu F subset.eq cal(T)_f$。为证 $cal(T)_f subset.eq mu F$，可对 $T$ 的大小作归纳，证明 $T in cal(T)_f$ 蕴含 $T in mu F$。有限树 $T$ 的大小可定义为使 $T(pi)$ 有定义的各个 $pi in {1,2}^*$ 的最大长度。

*21.3.3　解*<tapl-sol-21-3-3>　$("Top","Top" times "Top")$ 不在 $nu cal(S)$ 中。由 $cal(S)$ 的定义可知，对任何 $X$，这一对都不在 $cal(S)(X)$ 中。因此没有包含它的 $cal(S)$-consistent 集合，特别地，$nu cal(S)$ 作为 $cal(S)$-consistent 集合也不包含它。

*21.3.4　解*<tapl-sol-21-3-4>　要找一对由 $nu cal(S)$ 关联而不由 $mu cal(S)$ 关联的树类型，可以取任意无限类型 $T$，考察 $(T,T)$。对每个使 $T(pi)$ 有定义的路径 $pi$，以 $T_pi=lambda rho . T(pi,rho)$ 表示该处的子树，令 $R={(T_pi,T_pi) bar.v pi in "dom"(T)}$。查看 $cal(S)$ 的定义很容易得到 $R subset.eq cal(S)(R)$。由余归纳原理 $R subset.eq nu cal(S)$，而 $(T,T) in R$，所以 $(T,T) in nu cal(S)$。反过来，要证明 $(T,T) in.not mu cal(S)$，取 $R'={(S,U) bar.v S != U "或" U "有限"}$。这个集合对生成规则封闭：若结论是两个相同的积类型或箭头类型，则两对相应的分量也分别相同，根据前提它们都是有限的，所以结论中的类型也是有限的。右端为 Top 的规则同样保持封闭性，因为 Top 本身有限。由归纳原理，$mu cal(S) subset.eq R'$，而 $T$ 无限，故 $(T,T) in.not R'$。#footnote[原书取有限树类型对的集合作为 $R'$，但生成规则允许任意无限类型作 Top 的子类型，故那个集合不封闭。]

对于有限类型，不存在由 $nu cal(S)_f$ 关联却不由 $mu cal(S)_f$ 关联的 $(S,T)$，因为这两个不动点相同。事实上，对任意 $S,T in cal(T)_f$，$(S,T) in nu cal(S)_f$ 蕴含 $(S,T) in mu cal(S)_f$。因为两树均有限，可以对 $S,T$ 的大小之和作归纳，分别考虑 Top、积和箭头，查看 $cal(S)_f$ 的定义，并利用 $cal(S)_f (nu cal(S)_f)=nu cal(S)_f$、$cal(S)_f (mu cal(S)_f)=mu cal(S)_f$。

*21.3.8　解*<tapl-sol-21-3-8>　先定义树类型上的恒等关系 $I={(T,T) bar.v T in cal(T)}$。只要证明 $I$ 是 $cal(S)$-consistent 集合，余归纳原理就说明 $I subset.eq nu cal(S)$，即 $nu cal(S)$ 是自反的。为此，取 $(T,T) in I$，按 $T$ 的形式分类。若 $T="Top"$，则 $(T,T)=("Top","Top")$ 按定义属于 $cal(S)(I)$。若 $T=T_1 times T_2$，由于 $(T_1,T_1),(T_2,T_2) in I$，由定义得 $(T_1 times T_2,T_1 times T_2) in cal(S)(I)$。箭头情形类似。

*21.4.2　解*<tapl-sol-21-4-2>　由余归纳原理，只须证明 $cal(U) times cal(U)$ 是 $F^("TR")$-consistent 集合，即 $cal(U) times cal(U) subset.eq F^("TR")(cal(U) times cal(U))$。设 $(x,y) in cal(U) times cal(U)$。任取 $z in cal(U)$，则 $(x,z),(z,y) in cal(U) times cal(U)$，由 $F^("TR")$ 的定义即得所需结论。

*21.5.2　解*<tapl-sol-21-5-2>　两个生成函数中，每个能生成的类型对都有一个最小生成集，其余生成集均包含它。由定义 21.3.1、21.3.2 可直接读出各自的支撑函数。两者公式相同，只是 $cal(S)_f$ 的输入限于有限树类型。

$ "support"(S,T) = cases(
  emptyset &"若" T="Top",
  {(S_1,T_1),(S_2,T_2)} &"若" S=S_1 times S_2 "," T=T_1 times T_2,
  {(T_1,S_1),(S_2,T_2)} &"若" S=S_1 -> S_2 "," T=T_1 -> T_2,
  arrow.t &"其余情形"). $

最后一行表示没有生成集，支撑无定义。可与定义 21.8.4 中 $cal(S)_m$ 的支撑函数对照。

*21.5.4　解*<tapl-sol-21-5-4>

#align(center, image("support-tree.svg", width: 76%))

*21.5.6　解*<tapl-sol-21-5-6>　不一定。$x in nu F without mu F$ 在支撑图中也可能导出一条无穷链。例如定义 $F in cal(P)(NN) -> cal(P)(NN)$ 为 $F(X)={0} union {n bar.v n+1 in X}$。则 $mu F={0}$，$nu F=NN$。对每个 $n in nu F without mu F$（即 $n>0$），有 $"support"(n)={n+1}$，从而生成无穷链。

*21.5.13　解*<tapl-sol-21-5-13>　先考虑部分正确性。以下两点都对算法运行的递归结构作归纳。

+ 由 lfp 的定义，返回 true 有两种情况。若因为 $X=emptyset$ 而返回 true，则 $X subset.eq mu F$ 显然成立。若因为 $"lfp"("support"(X))="true"$ 而返回 true，则由归纳假设 $"support"(X) subset.eq mu F$，再由引理 21.5.8 得 $X subset.eq mu F$。
+ 若因为 $"support"(X)$ 无定义而返回 false，则由引理 21.5.8，$X subset.eq.not mu F$。否则是因为 $"lfp"("support"(X))="false"$。由归纳假设 $"support"(X) subset.eq.not mu F$，再由引理 21.5.8 得 $X subset.eq.not mu F$。

现在想刻画哪些生成函数 $F$ 能保证 lfp 对所有有限输入都终止。先引入一些术语。给定有限状态生成函数 $F in cal(P)(cal(U)) -> cal(P)(cal(U))$，偏函数 $"height"_F in cal(U) ⇀ NN$（简记 height）是满足以下条件的最小偏函数。#footnote[也很容易把这个定义改述为某个单调函数的最小不动点，该函数作用在表示偏函数的关系上。]

$ "height"(x)=cases(
0 quad & "若支撑集为空",
0 quad & "若支撑集无定义",
1+max {"height"(y) bar.v y in "support"(x)} quad & "若支撑集非空"). $

若 $x$ 本身位于某个可达环中，或依赖环中的元素，则 $"height"(x)$ 无定义。若 $"height"_F$ 为全函数，则称 $F$ 是有限高度的。不难检验，当 $y in "support"(x)$ 且两者高度都有定义时，$"height"(y)<"height"(x)$。

现在，若 $F$ 既是有限状态的又是有限高度的，则对每个有限输入集 $X subset.eq cal(U)$，lfp 都终止。因为 $F$ 有限状态，从原调用 $"lfp"(X)$ 发出的每个递归调用 $"lfp"(Y)$ 中，$Y$ 都有限。空集输入直接返回。因为 $F$ 有限高度，对每个非空 $Y$，$h(Y)=max {"height"(y) bar.v y in Y}$ 都有定义。只要递归调用的输入仍非空，这个非负量就严格减小，因此 lfp 必终止。

*21.8.5　解*<tapl-sol-21-8-5>　$cal(S)_d$ 和 $cal(S)_m$ 的定义相同，唯有 $cal(S)_d$ 的最后一个子句不含 $T != mu X.T_1$ 和 $T != "Top"$ 两个条件。$cal(S)_d$ 不可逆，因为 $cal(G)_((mu X."Top",mu Y."Top"))$ 中有两个互不包含的极小生成集，分别为 ${("Top",mu Y."Top")}$ 和 ${(mu X."Top","Top")}$（可对照 $cal(S)_m$ 对应集合的内容）。

因为除最后一条以外各子句完全相同，而 $cal(S)_m$ 的末条又是 $cal(S)_d$ 末条的限制，显然 $nu cal(S)_m subset.eq nu cal(S)_d$。反向包含可由余归纳原理及下述引理证明。该引理说明 $nu cal(S)_d$ 是 $cal(S)_m$-consistent 集合。

*引理 A.17*　对任意两个 μ 类型 $S,T$，若 $(S,T) in nu cal(S)_d$，则 $(S,T) in cal(S)_m (nu cal(S)_d)$。□

*证明概要*　对 $S$ 开头的 μ 绑定子数作归纳。由于 $nu cal(S)_d$ 是不动点，可按生成 $(S,T)$ 的规则分类。若 $T="Top"$，直接用 Top 规则。若 $T$ 既非 Top，最外层也不是 μ 绑定子，生成这对类型的规则在 $cal(S)_m$ 中同样适用。

剩下 $T=mu Y.T_1$ 的情形，记 $T'=[Y |-> T]T_1$。只须证 $(S,T') in nu cal(S)_d$，便可用右 μ 折叠规则得出结论。原推导若用右折叠，这正是其前提。若用左折叠，则 $S=mu X.S_1$，且 $(S',T) in nu cal(S)_d$，其中 $S'=[X |-> S]S_1$。由于类型是收缩的，$S'$ 开头的 μ 绑定子比 $S$ 少。归纳假设给出 $(S',T) in cal(S)_m (nu cal(S)_d)$。右端以 μ 开头，该对只能由右折叠生成，因而 $(S',T') in nu cal(S)_d$。现在用 $cal(S)_d$ 不受限制的左折叠规则，即得 $(S,T') in nu cal(S)_d$。□

*21.9.2　解*<tapl-sol-21-9-2>

$ T ⊑ T quad frac(S ⊑ T_1,S ⊑ T_1 times T_2) quad frac(S ⊑ T_2,S ⊑ T_1 times T_2) $
$ frac(S ⊑ T_1,S ⊑ T_1 -> T_2) quad frac(S ⊑ T_2,S ⊑ T_1 -> T_2) quad frac(S ⊑ [X |-> mu X.T]T,S ⊑ mu X.T) $

值得注意的是，生成函数 TD 与本章此前考察的生成函数不同，它不可逆。例如，$B ⊑ A times B -> B times C$ 的支撑有两个：${B ⊑ A times B}$ 和 ${B ⊑ B times C}$，两者都不包含另一个。

*21.9.7　解*<tapl-sol-21-9-7>　BU 的各条规则均与 21.9.2 解答中的 TD 规则相同，只有以 μ 绑定子开头的类型所对应的规则不同：

$ frac(S ≼ T,[X |-> mu X.T]S ≼ mu X.T). $

*21.11.1　解*<tapl-sol-21-11-1>　例子很多。一个平凡的例子是，对几乎任何 $T$ 取 $mu X.T$ 和 $[X |-> mu X.T]T$。一个更有意思的例子是 $mu X."Nat" times ("Nat" times X)$ 和 $mu X."Nat" times X$。

*22.3.9　解*<tapl-sol-22-3-9>　主要的算法式约束生成规则如下：

$ frac(Gamma(x)=T, Gamma tack.r_F x:T bar.v_F emptyset) quad "(CT-Var)" $
$ frac(Gamma "," x:T_1 tack.r_F t_2:T_2 bar.v_(F') C quad x in.not "dom"(Gamma),
    Gamma tack.r_F lambda x:T_1.t_2:T_1 -> T_2 bar.v_(F') C) quad "(CT-Abs)" $
$ frac(Gamma tack.r_F t_1:T_1 bar.v_(F') C_1 quad Gamma tack.r_(F') t_2:T_2 bar.v_(F'') C_2 quad F''=(X,F'''),
    Gamma tack.r_F t_1 thin t_2:X bar.v_(F''') C_1 union C_2 union {T_1=T_2 -> X}) quad "(CT-App)" $

其余规则类似。原规则和算法式表述的等价性可以表述如下。

+ *soundness。* 若 $Gamma tack.r_F t:T bar.v_(F') C$，且 $Gamma,t$ 中提到的变量不在 $F$ 中出现，则 $Gamma tack.r t:T bar.v_(F without F') C$。
+ *完备性。* 若 $Gamma tack.r t:T bar.v_cal(X) C$，则存在 $cal(X)$ 中各名字的一个排列 $F$，使 $Gamma tack.r_F t:T bar.v_emptyset C$。

两点都可直接对推导作归纳。证明（1）的应用情形可用下述引理：若 $Gamma,t$ 中提到的类型变量不在 $F$ 中出现，且 $Gamma tack.r_F t:T bar.v_(F') C$，则 $T$ 或 $C$ 中的每个类型变量都来自 $Gamma,t$ 或 $F without F'$。特别地，剩余名字 $F'$ 均未用到。#footnote[原书误称 $T,C$ 中的变量不在 $F without F'$ 中出现。这个差集恰好包含计算已取用的名字。例如，CT-App 新取的名字 $X$ 会出现在结果类型和约束中。]证明（2）的相应情形要用另一引理：若 $Gamma tack.r_F t:T bar.v_(F') C$，则 $Gamma tack.r_(F,G) t:T bar.v_(F',G) C$，其中 $G$ 是任意新鲜变量名序列。

*22.3.10　解*<tapl-sol-22-3-10>　把约束集表示为由类型对组成的列表，约束生成算法就可以直接照着 22.3.9 解答中的推理规则写出。

```ocaml
let rec recon ctx nextuvar t = match t with
      TmVar(fi,i,_)  -> 
        let tyT = getTypeFromContext fi ctx i in
        (tyT, nextuvar, [])
    | TmAbs(fi, x, tyT1, t2)  -> 
        let ctx' = addbinding ctx x (VarBind(tyT1)) in
        let (tyT2,nextuvar2,constr2) = recon ctx' nextuvar t2 in
        (TyArr(tyT1, tyT2), nextuvar2, constr2)
    | TmApp(fi,t1,t2)  -> 
        let (tyT1,nextuvar1,constr1) = recon ctx nextuvar t1 in
        let (tyT2,nextuvar2,constr2) = recon ctx nextuvar1 t2 in
        let NextUVar(tyX,nextuvar') = nextuvar2() in
        let newconstr = [(tyT1,TyArr(tyT2,TyId(tyX)))] in
        ((TyId(tyX)), nextuvar',
         List.concat [newconstr; constr1; constr2])
    | TmZero(fi)  -> (TyNat, nextuvar, [])
    | TmSucc(fi,t1)  -> 
        let (tyT1,nextuvar1,constr1) = recon ctx nextuvar t1 in
        (TyNat, nextuvar1, (tyT1,TyNat)::constr1)
    | TmPred(fi,t1)  -> 
        let (tyT1,nextuvar1,constr1) = recon ctx nextuvar t1 in
        (TyNat, nextuvar1, (tyT1,TyNat)::constr1)
    | TmIsZero(fi,t1)  -> 
        let (tyT1,nextuvar1,constr1) = recon ctx nextuvar t1 in
        (TyBool, nextuvar1, (tyT1,TyNat)::constr1)
    | TmTrue(fi)  -> (TyBool, nextuvar, [])
    | TmFalse(fi)  -> (TyBool, nextuvar, [])
    | TmIf(fi,t1,t2,t3)  -> 
        let (tyT1,nextuvar1,constr1) = recon ctx nextuvar t1 in
        let (tyT2,nextuvar2,constr2) = recon ctx nextuvar1 t2 in
        let (tyT3,nextuvar3,constr3) = recon ctx nextuvar2 t3 in
        let newconstr = [(tyT1,TyBool); (tyT2,tyT3)] in
        (tyT3, nextuvar3,
         List.concat [newconstr; constr1; constr2; constr3])
```

*22.3.11　解*<tapl-sol-22-3-11>　从图 11-12 的 T-Fix 规则可直接导出 fix 表达式的约束生成规则：

$ frac(Gamma tack.r t_1:T_1 bar.v_(cal(X)_1) C_1 quad X "不在" (cal(X)_1,Gamma,t_1) "中出现", Gamma tack.r "fix" t_1:X bar.v_(cal(X)_1 union {X}) C_1 union {T_1=X -> X}) quad "(CT-Fix)" $

它先推得 $t_1$ 的类型（记为 $T_1$），确保它对某个新鲜 $X$ 具有 $X -> X$ 的形式，并给出 $X$ 作为 $"fix" t_1$ 的类型。再利用 letrec 作为派生形式的定义，就可以从这条规则导出 letrec 的约束生成规则。

*22.4.3　解*<tapl-sol-22-4-3>

#table(columns: (1fr,1fr), stroke: (bottom: .3pt),
table.header([*约束集*],[*合一结果*]),
[`{X=Nat, Y=X→X}`],[`[X↦Nat, Y↦Nat→Nat]`],
[`{Nat→Nat=X→Y}`],[`[X↦Nat, Y↦Nat]`],
[`{X→Y=Y→Z, Z=U→W}`],[`[X↦U→W, Y↦U→W, Z↦U→W]`],
[`{Nat=Nat→Y}`],[不可合一],[`{Y=Nat→Y}`],[不可合一],[`{}`],[`[]`])

*22.4.6　解*<tapl-sol-22-4-6>　本题所需的主要数据结构是代换的表示。选择很多，一种简单做法是复用习题 22.3.10 的 constr 数据类型，把代换看作左端全是合一变量的约束集。先定义 `substinty`，用给定的类型替换单个类型变量。

```ocaml
let substinty tyX tyT tyS =
  let rec f tyS = match tyS with
      TyArr(tyS1,tyS2)  -> TyArr(f tyS1, f tyS2)
    | TyNat  -> TyNat
    | TyBool  -> TyBool
    | TyId(s)  -> if s=tyX then tyT else TyId(s)
  in f tyS
```

于是，在一个类型上应用整个代换可以定义如下。

```ocaml
let applysubst constr tyT =
  List.fold_left
    (fun tyS (TyId(tyX),tyC2)  -> substinty tyX tyC2 tyS)
    tyT (List.rev constr)
```

合一函数还需要能对约束集中所有类型应用一次代换。

```ocaml
let substinconstr tyX tyT constr =
  List.map
    (fun (tyS1,tyS2)  -> 
       (substinty tyX tyT tyS1, substinty tyX tyT tyS2))
    constr
```

另一个关键步骤是检测循环依赖的“出现检查”。

```ocaml
let occursin tyX tyT =
  let rec o tyT = match tyT with
      TyArr(tyT1,tyT2)  -> o tyT1 || o tyT2
    | TyNat  -> false
    | TyBool  -> false
    | TyId(s)  -> (s=tyX)
  in o tyT
```

现在可直接将图 22-2 的伪代码转写成合一函数。像平常一样，它还接受文件位置和字符串参数，以便在合一失败时打印错误消息。

```ocaml
let unify fi ctx msg constr =
  let rec u constr = match constr with
      []  -> []
    | (tyS,TyId(tyX)) :: rest  -> 
        if tyS = TyId(tyX) then u rest
        else if occursin tyX tyS then
          error fi (msg ^ ": circular constraints")
        else
          List.append (u (substinconstr tyX tyS rest))
                      [(TyId(tyX),tyS)]
    | (TyId(tyX),tyT) :: rest  -> 
        if tyT = TyId(tyX) then u rest
        else if occursin tyX tyT then
          error fi (msg ^ ": circular constraints")
        else
          List.append (u (substinconstr tyX tyT rest))
                      [(TyId(tyX),tyT)]
    | (TyNat,TyNat) :: rest  -> u rest
    | (TyBool,TyBool) :: rest  -> u rest
    | (TyArr(tyS1,tyS2),TyArr(tyT1,tyT2)) :: rest  -> 
        u ((tyS1,tyT1) :: (tyS2,tyT2) :: rest)
    | (tyS,tyT)::rest  -> 
        error fi "Unsolvable constraints"
  in
    u constr
```

教学用的这个合一器没有在错误消息上费太多工夫。在实践中，为带有 type reconstruction 的语言开发生产用编译器时，“解释”类型错误可能是最困难的任务之一。见 Wand（1986）。

*22.5.6　解*<tapl-sol-22-5-6>　将 type reconstruction 算法扩展到记录并不简单，但做得到。主要困难是不清楚记录投影应当生成什么约束。最初也许会想到
$ frac(Gamma tack.r t:T bar.v_cal(X) C,Gamma tack.r t.l_i:X bar.v_(cal(X) union {X}) C union {T={l_i:X}}). $
这条规则实质上只允许从恰有 $l_i$ 一个字段的记录中投影 $l_i$，令人不满意。

Wand（1987）提出了一种优雅的解法，Wand（1988、1989b）、Rémy（1989、1990）等人又作了进一步发展。引入一种叫作行变量的新变量，它遍历由字段标签及相关类型组成的“行”。有了行变量，字段投影的约束生成规则可写成
$ frac(Gamma tack.r t:T bar.v_cal(X) C,
Gamma tack.r t.l_i:X bar.v_(cal(X) union {X,sigma,rho}) C union {T={rho},rho=l_i:X ⊕ sigma}) quad "(CT-Proj)" $
其中 $sigma,rho$ 为行变量，$⊕$ 将两行合在一起，假定它们的字段不相交。也就是说，如果 $t$ 的类型是字段为 $rho$ 的记录，而 $rho$ 包含字段 $l_i:X$ 及其他字段 $sigma$，那么 $t.l_i$ 就具有类型 $X$。

改进后的算法所生成的约束，比原先带合一变量的简单类型方程组更复杂。新的约束集还涉及满足结合律与交换律的算子 $⊕$。必须使用一种简单的等式合一才能求解。

*23.4.3　解*<tapl-sol-23-4-3>　标准解法使用辅助函数 append。

```
append = λX. (fix (λapp:(List X) →(List X) →(List X).
                 λl1:List X. λl2:List X.
                   if isnil [X] l1 then l2
                   else cons [X] (head [X] l1)
                                 (app (tail [X] l1) l2)));
▶ append : ∀X. List X →List X →List X
reverse =
  λX.
   (fix (λrev:(List X) →(List X).
          λl: (List X).
           if isnil [X] l
           then nil [X]
           else append [X] (rev (tail [X] l))
                           (cons [X] (head [X] l) (nil [X]))));
▶ reverse : ∀X. List X →List X
```

*23.4.5　解*<tapl-sol-23-4-5>

```
and = λb:CBool. λc:CBool.
        λX. λt:X. λf:X. b [X] (c [X] t f) f;
```

*23.4.6　解*<tapl-sol-23-4-6>

```
iszro = λn:CNat. n [CBool] (λb:CBool. fls) tru;
```

#footnote[原书的 `n [Bool] (λb:Bool. false) true` 返回内置布尔值。题目要求返回 Church 编码的布尔值，故在 CBool 上作迭代。]

*23.4.8　解*<tapl-sol-23-4-8>

```
pairNat = λn1:CNat. λn2:CNat.
            λX. λf:CNat→CNat→X. f n1 n2;
fstNat = λp:PairNat. p [CNat] (λn1:CNat. λn2:CNat. n1);
sndNat = λp:PairNat. p [CNat] (λn1:CNat. λn2:CNat. n2);
```

*23.4.9　解*<tapl-sol-23-4-9>　这里把前驱放在第一分量、当前数放在第二分量，与题目提示的排列次序相反。

```
zz = pairNat c0 c0;
f = λp:PairNat. pairNat (sndNat p) (cplus c1 (sndNat p));
prd = λm:CNat. fstNat (m [PairNat] f zz);
```

*23.4.10　解*<tapl-sol-23-4-10>

```
vpred = λn:CNat. λX. λs:X→X.
              λz:X.
                (n [(X→X)→X]
                   (λp:(X→X)→X. λq:(X→X). q (p s))
                   (λx:X→X. z))
                  (λx:X. x);
▶ vpred : CNat →CNat
```

感谢 Michael Levin 让我知道这个例子。

*23.4.11　解*<tapl-sol-23-4-11>

```
head = λX. λdefault:X. λl:List X.
          l [X] (λhd:X. λtl:X. hd) default;
```

*23.4.12　解*<tapl-sol-23-4-12>　插入函数是这道题最棘手的部分。把给出的列表 l 应用于一个函数，它构造两个新列表，一个与原列表完全相同，另一个还包括 e。对 l 的每个元素 hd 从右至左处理。传给函数的参数是 hd 和已经为其右侧元素构造好的一对列表。新的一对列表如何构造取决于 e 与 hd 的比较。若 e 小于或等于 hd，它就在第二个结果列表开头。于是取传进来的第一个列表（里面尚无 e），先加上 hd，再把 e 加在它前面，构成第二个结果列表。若 e 大于 hd，它就属于第二个列表中间，此时只需把 hd 添在传进来的第二个列表前即可。

```
insert =
  λX. λleq:X→X→Bool. λl:List X. λe:X.
    let res =
      l [Pair (List X) (List X)]
        (λhd:X. λacc: Pair (List X) (List X).
           let rest = fst [List X] [List X] acc in
           let newrest = cons [X] hd rest in
           let restwithe = snd [List X] [List X] acc in
           let newrestwithe =
              if leq e hd
                then cons [X] e (cons [X] hd rest)
                else cons [X] hd restwithe in
           pair [List X] [List X] newrest newrestwithe)
        (pair [List X] [List X] (nil [X]) (cons [X] e (nil [X])))
    in snd [List X] [List X] res;
▶ insert : ∀X. (X→X→Bool) →List X →X →List X
```

接下来需要一个数的比较函数。因为用的是原生自然数，所以需要用 fix 来写。若将 Nat 换成 CNat，则完全可以不用 fix。

```
leqnat =
  fix (λf:Nat→Nat→Bool. λm:Nat. λn:Nat.
         if iszero m then true
         else if iszero n then false
         else f (pred m) (pred n));
▶ leqnat : Nat →Nat →Bool
```

最后，把列表各个元素依次插入一个新列表，从而构造排序函数。

```
sort = λX. λleq:X→X→Bool. λl:List X.
          l [List X]
            (λhd:X. λrest:List X. insert [X] leq rest hd)
            (nil [X]);
▶ sort : ∀X. (X→X→Bool) →List X →List X
```

为检验 sort 是否正确，先构造一个乱序列表，

```
l = cons [Nat] 9
      (cons [Nat] 2 (cons [Nat] 6 (cons [Nat] 4 (nil [Nat]))));
```

将它排序，

```
l = sort [Nat] leqnat l;
```

再读出内容。

```
nth =
  λX. λdefault:X.
    fix (λf:(List X)→Nat→X. λl:List X. λn:Nat.
           if iszero n
             then head [X] default l
             else f (tail [X] l) (pred n));
▶ nth : ∀X. X →List X →Nat →X
nth [Nat] 0 l 0;
▶ 2 : Nat
nth [Nat] 0 l 1;
▶ 4 : Nat
nth [Nat] 0 l 2;
▶ 6 : Nat
nth [Nat] 0 l 3;
▶ 9 : Nat
nth [Nat] 0 l 4;
▶ 0 : Nat
```

Reynolds（1985）漂亮地展示了可以在系统 F 中实现良类型的排序算法。他的算法和这里给出的略有不同。

*23.5.1　解*<tapl-sol-23-5-1>　证明结构与 9.3.9 几乎完全相同（见原书第 107 页）。对类型应用规则 E-TappTabs，需要再用一个与引理 9.3.8（原书第 106 页）平行的替换引理：

若类型 $S$ 在 $Gamma$ 下良构，且 $Gamma,X,Delta tack.r t:T$，则 $Gamma,[X |-> S]Delta tack.r [X |-> S]t:[X |-> S]T$。

这里加上上下文 $Delta$，是为了得到足够强的归纳假设。省略它，T-Abs 的情形便无法证明。

*23.5.2　解*<tapl-sol-23-5-2>　同样，证明的结构与 $lambda_arrow.r$ 的进展性证明（定理 9.3.5）很相似。在典范形式引理（9.3.4）中增加一条：若 $v$ 是类型为 $forall X.T_(12)$ 的值，则 $v=lambda X.t_(12)$。主证明中处理类型应用时用到这一情形。

*23.6.3　解*<tapl-sol-23-6-3>　除了最后一问，各部分都是比较直接的归纳或计算。最后一问需要一点洞察力，才能看出怎样把各部分连起来推出矛盾。下面的论证结构是 Paweł Urzyczyn 建议的。

+ 利用类型反演引理，直接对 $t$ 作归纳。
+ 对 $r$ 最外层连续出现的类型抽象和类型应用的总数作归纳，证明如下结论。若对某些 $overline(Y),overline(B),r$，有 $t=lambda overline(Y).(r [overline(B)])$，其中 $r$ 未必是显露项，且 $"erase"(t)=m$、$Gamma tack.r t:T$，则有项 $s=lambda overline(X).(u[overline(A)])$，满足 $"erase"(s)=m$ 和 $Gamma tack.r s:T$，且 $u$ 是显露项。
  
  基本情形没有外层类型抽象或应用，即 $r$ 本身就是显露项，结论成立。归纳情形中 $r$ 的最外构造子要么是类型抽象，要么是类型应用。若 $r=r_1[R]$，把 $R$ 加入序列 $overline(B)$，应用归纳假设即可。若 $r=lambda Z.r_1$，又分两种情况。（a）若应用序列 $overline(B)$ 为空，把 $Z$ 加入抽象序列 $overline(Y)$，应用归纳假设。（b）否则令 $overline(B)=B_0 overline(B)'$，则 $t=lambda overline(Y).((lambda Z.r_1)[B_0][overline(B)'])$。收缩其中的类型 redex（E-TappTabs），得到 $t'=lambda overline(Y).(([Z |-> B_0]r_1)[overline(B)'])$，其中 $[Z |-> B_0]r_1$ 的外层类型抽象和应用严格少于 $r$。由 subject reduction，这次收缩保持内层类型应用的类型，外层的类型规则仍然适用，所以 $t'$ 与 $t$ 同型。被消去的构造在擦除时本来就会消失，故擦除所得的项也不变。再用归纳假设即得结论。
+ 由反演引理立即得到。
+ 先用（2）显露外层的应用，再用（3）分解应用，最后对两个子项各用一次（2），比较所得类型即可。
+ 由（2）和反演引理立即得出。
+ 对 $T_1$ 的大小作归纳。基本情形是 $T_1$ 为变量。这个变量必定来自 $overline(X)_1 overline(X)_2$，否则就有
  $ [overline(X)_1 overline(X)_2 |-> overline(A)](forall overline(Y).T_1)=forall overline(Y).W
  =forall overline(Z).(forall overline(Y).W) -> ([overline(X)_1 |-> overline(B)]T_2), $
  而左边没有箭头，右边至少有一个，不可能相等。其余情形直接来自归纳假设。
+ 反设 omega 有类型。由（1）和（3），存在显露项 $o=s thin u$，其中
  $ "erase"(s)=lambda x.x thin x quad "erase"(u)=lambda y.y thin y $
  $ Gamma tack.r s:U -> V quad Gamma tack.r u:U. $
  由（2），存在 $s'=lambda overline(R).(s_0[overline(E)])$ 和 $u'=lambda overline(V).(u_0[overline(F)])$，其中 $s_0,u_0$ 都是显露项，且
  $ "erase"(s_0)=lambda x.x thin x quad "erase"(u_0)=lambda y.y thin y $
  $ Gamma tack.r s':U -> V quad Gamma tack.r u':U. $
  因为 $s'$ 具有箭头类型，$overline(R)$ 必为空。同样，因为 $s_0,u_0$ 都是显露项，且都以项抽象开头，$overline(E),overline(F)$ 也为空。因此
  $ o'=s' thin u'=s_0 (lambda overline(V).u_0)
  =(lambda x:T_x.w)(lambda overline(V).lambda y:T_y.v), $
  其中 $"erase"(w)=x thin x$ 且 $"erase"(v)=y thin y$。由反演引理 $U=T_x$，且 $Gamma,x:T_x tack.r w:W$、$Gamma,overline(V),y:T_y tack.r v:P$。对前一个判断应用（4），得以下两种情况：
  
  （a）$T_x=forall overline(X).X_i$，或（b）$T_x=forall overline(X)_1 overline(X)_2.T_1 -> T_2$，且对某些 $overline(A),overline(B)$ 有
  $ [overline(X)_1 overline(X)_2 |-> overline(A)]T_1
  = [overline(X)_1 |-> overline(B)](forall overline(Z).T_1 -> T_2). $
  由（5），$T_x$ 必为第二种形式。由（6），$T_1$ 的最左叶为 $X_i in overline(X)_1 overline(X)_2$。

  现在对判断 $Gamma,overline(V),y:T_y tack.r v:P$ 应用（4）。或者（a）$T_y=forall overline(Y).Y_i$，或者（b）$T_y=forall overline(Y)_1 overline(Y)_2.S_1 -> S_2$，且对某些 $overline(C),overline(D)$ 有
  $ [overline(Y)_1 overline(Y)_2 |-> overline(C)]S_1
  = [overline(Y)_1 |-> overline(D)](forall overline(Z)'.S_1 -> S_2). $
  在前一情形，$T_y$ 的最左叶显然是 $Y_i in overline(Y)$，在后一情形，同样由（6）知其最左叶是 $Y_i in overline(Y)_1 overline(Y)_2$。

  然而根据 $o'$ 的形状和反演引理，
  $ forall overline(V).T_y -> P = T_x = forall overline(X)_1 overline(X)_2.T_1 -> T_2, $
  其中 $P$ 是前面得到的 $v$ 的类型（原书此处印作 $V$）。特别地 $T_y=T_1$，二者的最左叶相同。总之，$T_x=forall overline(X)_1 overline(X)_2.(forall overline(Y).S) -> T_2$，而 $S$ 的最左叶既是 $X_i in overline(X)_1 overline(X)_2$，又是 $Y_i in overline(Y)$。由于这些变量绑定在不同的位置，我们得到了矛盾。因此最初关于 omega 可以定型的假设必为假。

*23.7.1　解*<tapl-sol-23-7-1>

```
let r = λX. ref (λx:X. x) in
(r[Nat] := (λx:Nat. succ x);
 (!(r[Bool])) true);
```

*24.1.1　解*<tapl-sol-24-1-1>　包 p6 给出常量 a 和函数 f，但分量的类型只允许把 f 在 a 上反复应用若干次，最后丢弃结果。包 p7 允许用 f 创建 X 型值，但拿这些值什么也做不了。在 p8 中两个分量都能使用，可是这时没有隐藏任何东西，大可直接省去存在包。

*24.2.1　解*<tapl-sol-24-2-1>

```
stackADT =
   {*List Nat,
    {new = nil [Nat],
     push = λn:Nat. λs:List Nat. cons [Nat] n s,
     top = λs:List Nat. head [Nat] s,
     pop = λs:List Nat. tail [Nat] s,
     isempty = isnil [Nat]}}
 as {∃Stack, {new: Stack, push: Nat→Stack→Stack, top: Stack→Nat,
               pop: Stack→Stack, isempty: Stack→Bool}};
▶ stackADT : {∃Stack,
             {new:Stack,push:Nat→Stack→Stack,top:Stack→Nat,
              pop:Stack→Stack,isempty:Stack→Bool}}
let {Stack,stack} = stackADT in
stack.top (stack.push 5 (stack.push 3 stack.new));
▶ 5 : Nat
```

*24.2.2　解*<tapl-sol-24-2-2>

```
counterADT =
   {*Ref Nat,
    {new = λ_:Unit. ref 1,
     get = λr:Ref Nat. !r,
     inc = λr:Ref Nat. r := succ(!r)}}
   as {∃Counter,
       {new: Unit→Counter, get: Counter→Nat, inc: Counter→Unit}};
▶ counterADT : {∃Counter,
               {new:Unit→Counter,get:Counter→Nat,
                inc:Counter→Unit}}
```

*24.2.3　解*<tapl-sol-24-2-3>

```
FlipFlop = {∃X, {state:X, methods: {read: X→Bool, toggle: X→X,
                                    reset: X→X}}};
f = {*Counter,
     {state = zeroCounter,
      methods = {read = λs:Counter. iseven (sendget s),
                 toggle = λs:Counter. sendinc s,
                 reset = λs:Counter. zeroCounter}}}
    as FlipFlop;
▶ f : FlipFlop
```

*24.2.4　解*<tapl-sol-24-2-4>

```
c = {*Ref Nat,
     {state = ref 5,
      methods = {get = λx:Ref Nat. !x,
                 inc = λx:Ref Nat. (x := succ(!x); x)}}}
    as Counter;
```

*24.2.5　解*<tapl-sol-24-2-5>　用这个类型可以实现带 union 方法的集合对象，却无法按预期使用它们。调用对象的 union 方法需要传给它两个表示类型完全相同的值。然而这两个值无法分别取自两个集合对象。要取得两个状态，得依次打开两个对象，这会绑定两个不同的类型变量，第二个集合的状态便不能传给第一个集合的 union 操作。这并非类型检查器固执。两个集合若采用不同的内部表示，允许将一个集合的数据传给另一个集合的并集运算就会破坏类型安全。所以这个版本的 NatSet 只允许我们求一个集合与它自身的并集！

*24.3.2　解*<tapl-sol-24-3-2>　至少应证明翻译保持存在类型的类型规则和计算规则。记执行全部翻译的函数为 ⟦—⟧，则 $Gamma tack.r t:T$ 应蕴含 $⟦Gamma⟧ tack.r ⟦t⟧:⟦T⟧$，且 $t -->^* t'$ 应蕴含 $⟦t⟧ -->^* ⟦t'⟧$。这些性质很容易检验。或许还希望逆命题也成立，即带存在类型的语言中类型有误的项总是被映到类型有误的项，卡住的项总是被映到卡住的项。遗憾的是这些性质并不成立，例如类型有误且卡住的项 `({*Nat, 0} as {∃X.X}) [Bool]` 会被翻译为良类型且未卡住的项。

*24.3.3　解*<tapl-sol-24-3-3>　我不知道哪里写出过这样的变换。看起来应该可行，但它不会是局部语法糖，而需要一次作用于整个程序。

*25.2.1　解*<tapl-sol-25-2-1>　对类型 $T$ 中的索引，以 $c$ 为 cutoff，将大于等于 $c$ 的索引移位 $d$ 个位置，记作 $scripts(arrow.t)_c^d (T)$，定义如下。

$ scripts(arrow.t)_c^d (k) = cases(k "　若" k<c,k+d "　若" k>=c) $
$ scripts(arrow.t)_c^d (T_1 -> T_2)=scripts(arrow.t)_c^d (T_1) -> scripts(arrow.t)_c^d (T_2) $
$ scripts(arrow.t)_c^d (forall "." T_1)=forall "." scripts(arrow.t)_(c+1)^d (T_1) $
$ scripts(arrow.t)_c^d ({exists,T_1})={exists,scripts(arrow.t)_(c+1)^d (T_1)} $

$scripts(arrow.t)^d (T)$ 是 $scripts(arrow.t)_0^d (T)$ 的简写，即把 $T$ 中所有自由类型变量的索引移位 $d$ 个位置。用负移位撤去绑定时，每个需要移动的索引 $k$ 都必须满足 $k+d >= c$，否则该变量仍指向一个将被撤去的绑定。

*25.4.1　解*<tapl-sol-25-4-1>　这是为了给类型变量 $X$ 腾出位置。把 $v_(12)$ 代入 $t_2$ 的结果应当在形如 $Gamma,X$ 的上下文中具有正确的作用域，而原来的 $v_(12)$ 只相对于 $Gamma$ 定义。

*26.2.3　解*<tapl-sol-26-2-3>　Abadi、Cardelli 和 Viswanathan（1996）的对象编码就需要 full $F_(<:)$ 的规则。Abadi 和 Cardelli（1996）也介绍了这种编码。

*26.3.4　解*<tapl-sol-26-3-4>

```
spluszz = λn:SZero. λm:SZero.
             λX. λS<:X. λZ<:X. λs:X→S. λz:Z.
               n [X] [S] [Z] s (m [X] [S] [Z] s z);
spluspn = λn:SPos. λm:SNat.
             λX. λS<:X. λZ<:X. λs:X→S. λz:Z.
               n [X] [S] [X] s (m [X] [S] [Z] s z);
▶ spluspn : SPos →SNat →SPos
```

*26.3.5　解*<tapl-sol-26-3-5>

```
SBool = ∀X. ∀T<:X. ∀F<:X. T→F→X;
STrue = ∀X. ∀T<:X. ∀F<:X. T→F→T;
SFalse = ∀X. ∀T<:X. ∀F<:X. T→F→F;
tru = λX. λT<:X. λF<:X. λt:T. λf:F. t;
▶ tru : STrue
fls = λX. λT<:X. λF<:X. λt:T. λf:F. f;
▶ fls : SFalse
notft = λb:SFalse. λX. λT<:X. λF<:X. λt:T. λf:F. b[X][F][T] f t;
▶ notft : SFalse →STrue
nottf = λb:STrue. λX. λT<:X. λF<:X. λt:T. λf:F. b[X][F][T] f t;
▶ nottf : STrue →SFalse
```

*26.4.3　解*<tapl-sol-26-4-3>　在（1）和（2）的项抽象、类型抽象情形，以及（3）和（4）的量词情形。

*26.4.5　解*<tapl-sol-26-4-5>　（1）对子类型推导作归纳。除 S-TVar 外，其余情形或立即成立（S-Refl、S-Top），或直接应用归纳假设（S-Trans、S-Arrow、S-All）。设 $Gamma,X "<:" Q,Delta tack.r S "<:" T$ 的最后一条规则是 S-TVar，即 $S$ 是某个变量 $Y$，$T$ 是上下文中 $Y$ 的上界。分两种情况。若 $X,Y$ 不同，假设 $Y "<:" T$ 也出现在上下文 $Gamma,X "<:" P,Delta$ 中，立即得证。若 $X=Y$，则 $T=Q$，须证 $Gamma,X "<:" P,Delta tack.r X "<:" Q$。由 S-TVar，$Gamma,X "<:" P,Delta tack.r X "<:" P$。又由假设 $Gamma tack.r P "<:" Q$，用弱化引理（26.4.2）得到 $Gamma,X "<:" P,Delta tack.r P "<:" Q$。用 S-Trans 拼接两个推导即得所需结论。

（2）照常对类型推导作归纳，在类型应用情形的子类型前提上使用（1）。

*26.4.11　解*<tapl-sol-26-4-11>　所有证明都直接对子类型推导作归纳。这里只给出第一问，按最后使用的规则分类。S-Refl 和 S-Top 的情形立即成立。S-TVar 不可能，因为它的结论左端只能是变量，不可能是箭头。类似地，S-All 也不可能。若末条规则是 S-Arrow，其子推导正是所需结论。最后，设末条是 S-Trans，即对某个 $U$，有 $Gamma tack.r S_1 -> S_2 "<:" U$ 和 $Gamma tack.r U "<:" T$。由归纳假设，或者 $U="Top"$（此时由题目（4），$T$ 也必为 Top，证毕），或者 $U=U_1 -> U_2$，且 $Gamma tack.r U_1 "<:" S_1$，$Gamma tack.r S_2 "<:" U_2$。在后一情形，对原 S-Trans 的第二个子推导再用归纳假设，则或者 $T="Top"$，证毕，或者 $T=T_1 -> T_2$，且 $Gamma tack.r T_1 "<:" U_1$、$Gamma tack.r U_2 "<:" T_2$。两次使用传递性得 $Gamma tack.r T_1 "<:" S_1$ 和 $Gamma tack.r S_2 "<:" T_2$，再用 S-Arrow 即得结论。

*26.5.1　解*<tapl-sol-26-5-1>

$ frac(Gamma tack.r S_1 "<:" T_1 quad (Gamma,X "<:" S_1) tack.r S_2 "<:" T_2,
Gamma tack.r {exists X "<:" S_1,S_2} "<:" {exists X "<:" T_1,T_2}) quad "(S-Some)" $

*26.5.2　解*<tapl-sol-26-5-2>　没有子类型时只有四种。

```
{*Nat, {a=5,b=7}} as {∃X, {a:Nat,b:Nat}};
{*Nat, {a=5,b=7}} as {∃X, {a:X,b:Nat}};
{*Nat, {a=5,b=7}} as {∃X, {a:Nat,b:X}};
{*Nat, {a=5,b=7}} as {∃X, {a:X,b:X}};
```

有了子类型和有界量化，还可以有不少其他写法。例如：

```
{*Nat, {a=5,b=7}} as {∃X, {a:Nat}};
{*Nat, {a=5,b=7}} as {∃X, {b:X}};
{*Nat, {a=5,b=7}} as {∃X, {a:Top,b:X}};
{*Nat, {a=5,b=7}} as {∃X, Top};
{*Nat, {a=5,b=7}} as {∃X<:Nat, {a:X,b:X}};
{*Nat, {a=5,b=7}} as {∃X<:Nat, {a:Top,b:X}};
```

*26.5.3　解*<tapl-sol-26-5-3>　一种办法是把可重置计数器 ADT 嵌套在计数器 ADT 内部。

```
counterADT =
   {*Nat,
    {new = 1, get = λi:Nat. i, inc = λi:Nat. succ(i),
     rcADT =
       {*Nat,
        {new = 1, get = λi:Nat. i, inc = λi:Nat. succ(i),
         reset = λi:Nat. 1}}
       as {∃ResetCounter<:Nat,
           {new: ResetCounter, get: ResetCounter→Nat,
            inc: ResetCounter→ResetCounter,
            reset: ResetCounter→ResetCounter}} }}
   as {∃Counter,
       {new: Counter, get: Counter→Nat, inc: Counter→Counter,
        rcADT:
          {∃ResetCounter<:Counter,
           {new: ResetCounter, get: ResetCounter→Nat,
            inc: ResetCounter→ResetCounter,
            reset: ResetCounter→ResetCounter}}}};
▶ counterADT : {∃Counter,
               {new:Counter,get:Counter→Nat,inc:Counter→Counter,
                rcADT:{∃ResetCounter<:Counter,
                        {new:ResetCounter,get:ResetCounter→Nat,
                         inc:ResetCounter→ResetCounter,
                         reset:ResetCounter→ResetCounter}}}}
```

依次打开两个包之后，检查程序其余部分的上下文中会含有形如 `Counter<:Top, counter:{...}, ResetCounter<:Counter, resetCounter:{...}` 的绑定。

```
let {Counter,counter} = counterADT in
let {ResetCounter,resetCounter} = counter.rcADT in
counter.get
  (counter.inc
     (resetCounter.reset (resetCounter.inc resetCounter.new)));
▶ 2 : Nat
```

*26.5.4　解*<tapl-sol-26-5-4>　只须在 §24.3 编码的相应位置加上界限。在类型层得到 $ {exists X "<:" S,T} ≜ forall Y.(forall X "<:" S.T -> Y) -> Y. $ 项层的修改直接由此得出。

*27.1　解*<tapl-sol-27-1>　以下是一种写法。

```
setCounterClass =
  λM<:SetCounter. λR<:CounterRep.
  λself: Ref(R→M).
    λr: R.
       {get = λ_:Unit. !(r.x),
        set = λi:Nat. r.x:=i,
        inc = λ_:Unit. (!self r).set (succ((!self r).get unit))};
▶ setCounterClass : ∀M<:SetCounter.
                    ∀R<:CounterRep.
                      (Ref (R→M)) →R →SetCounter
instrCounterClass =
  λM<:InstrCounter.
  λR<:InstrCounterRep.
  λself: Ref(R→M).
    λr: R.
      let super = setCounterClass [M] [R] self in
         {get = (super r).get,
          set = λi:Nat. (r.a:=succ(!(r.a)); (super r).set i),
          inc = (super r).inc,
          accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : ∀M<:InstrCounter.
                      ∀R<:InstrCounterRep.
                        (Ref (R→M)) →R →InstrCounter
newInstrCounter =
  let m = ref (λr:InstrCounterRep. error as InstrCounter) in
  let m' =
    instrCounterClass [InstrCounter] [InstrCounterRep] m in
  (m := m';
   λ_:Unit. let r = {x=ref 1, a=ref 0} in m' r);
▶ newInstrCounter : Unit →InstrCounter
```

*28.2.3　解*<tapl-sol-28-2-3>　在 T-TAbs 情形中，增加一次平凡的 S-Refl，为 S-All 提供额外的前提。在 T-TApp 情形中，full $F_("<:")$ 的子类型反演引理说明 $N_1=forall X "<:" N_(11).N_(12)$，且 $Gamma tack.r T_(11) "<:" N_(11)$，$Gamma,X "<:" T_(11) tack.r N_(12) "<:" T_(12)$。结合原推导的前提 $Gamma tack.r T_2 "<:" T_(11)$，由传递性可知 $Gamma tack.r T_2 "<:" N_(11)$，从而可以应用 TA-TApp 得到 $Gamma "⊢▶" t_1[T_2]:[X |-> T_2]N_(12)$。最后和先前一样，利用 type substitution 保持子类型关系这一性质（引理 26.4.8）得到 $Gamma tack.r [X |-> T_2]N_(12) "<:" [X |-> T_2]T_(12)=T$。

*28.5.1　解*<tapl-sol-28-5-1>　定理 28.3.5 的度量在 full $F_("<:")$ 的 S-All 情形失效。

*28.5.6　解*<tapl-sol-28-5-6>　首先，有界量词与无界量词不应混用。应该以一条子类型规则比较两个有界量词，另一条比较两个无界量词，而不能有比较有界量词和无界量词的规则。否则我们就又回到了原点！

第（1）（2）问的细节见 Katiyar 和 Sankar（1992）。第（3）问的答案是否定的：给受限系统加入具有宽度子类型的记录类型，系统又变得不可判定。问题在于空记录类型在记录类型中相当于一个最大类型，利用它可修改 Ghelli 的例子使子类型检查器发散。令 `T = ∀X<:{}.¬{a:∀Y<:X.¬Y}`，则输入 `X₀<:{a:T} ⊢ X₀ <: {a:∀X₁<:X₀.¬X₁}` 会使检查器发散。

Martin Hofmann 帮助我推导出了这个例子。Katiyar 和 Sankar（1992）也有同样的发现。

*28.6.3　解*<tapl-sol-28-6-3>

+ 我数出九个公共子类型：
  ```
  ∀X<:Y′→Z. Y→Z′      ∀X<:Y′→Z. Top→Z′      ∀X<:Y′→Z. X
  ∀X<:Y′→Top. Y→Z′    ∀X<:Y′→Top. Top→Z′    ∀X<:Y′→Top. X
  ∀X<:Top. Y→Z′       ∀X<:Top. Top→Z′       ∀X<:Top. X
  ```
+ `∀X<:Y′→Z. Y→Z′` 和 `∀X<:Y′→Z. X` 都是 $S,T$ 的下界，但这两个类型没有一个公共超类型同时又是 $S,T$ 的子类型。
+ 考察 `S→Top` 与 `T→Top`，或者考察 `∀X<:Y′→Z. Y→Z′` 与 `∀X<:Y′→Z. X`。

*28.7.1　解*<tapl-sol-28-7-1>　函数 $R_(X,Gamma)$ 和 $L_(X,Gamma)$ 分别将类型映到不含 $X$ 的最小超类型和最大子类型，定义见图 A-2。为简洁起见略去下标 $X,Gamma$。两者定义中的附加条件不同：每次出现 $L$ 都要检验有无定义（记为 $L(T) != "fail"$），而由于存在 Top 类型，$R$ 总有定义。正确性证明见 Ghelli 和 Pierce（1998）。

#block(inset: 7pt, stroke: .4pt)[
#set par(justify: false)
#table(columns: (auto,1fr,1fr), stroke: (bottom: 0.25pt),
table.header([*输入*], [*$R$ 的结果*], [*$L$ 的结果*]),
[$forall Y "<:" S.T$], [若 $X in.not "FV"(S)$，返回 $forall Y "<:" S.R(T)$，否则返回 Top。], [若 $L(T)$ 成功且 $X in.not "FV"(S)$，返回 $forall Y "<:" S.L(T)$，否则失败。],
[${exists Y "<:" S,T}$], [若 $X in.not "FV"(S)$，返回 ${exists Y "<:" S,R(T)}$，否则返回 Top。], [若 $L(T)$ 成功且 $X in.not "FV"(S)$，返回 ${exists Y "<:" S,L(T)}$，否则失败。],
[$S -> T$], [若 $L(S)$ 成功，返回 $L(S) -> R(T)$，否则返回 Top。], [若 $L(T)$ 成功，返回 $R(S) -> L(T)$，否则失败。],
[$X$], [返回 $T$，其中 $(X "<:" T) in Gamma$。], [失败。],
[$Y != X$], [返回 $Y$。], [返回 $Y$。],
[Top], [返回 Top。], [返回 Top。])
]
#align(center)[*图 A-2　给定类型的不含 $X$ 的最小超类型和最大子类型*]

*28.7.2　解*<tapl-sol-28-7-2>　证明 full 版本的有界存在类型不可判定的一种简单方法（Ghelli 和 Pierce，1998）是给出翻译 ⟦—⟧，把 full $F_("<:")$ 的子类型问题映到只含存在类型的系统，使得 $Gamma tack.r S "<:" T$ 在 $F_("<:")$ 中可证，当且仅当 $⟦Gamma tack.r S "<:" T⟧$ 在存在类型系统中可证。其类型编码如下。

```
⟦X⟧ = X                              ⟦Top⟧ = Top
⟦∀X<:T₁.T₂⟧ = ¬{∃X<:⟦T₁⟧,¬⟦T₂⟧}        ⟦T₁→T₂⟧ = ⟦T₁⟧→⟦T₂⟧
```

这里可取 `¬S = {∃Z<:Top,S→Top}`，其中 Z 是新鲜变量。比较两个这样的类型时，界相同，比较其主体就归结为按相反方向比较原来的两个类型。全称类型经翻译得到存在类型，箭头类型经翻译仍为箭头类型。#footnote[原书的 `¬S = ∀X<:S.X` 使用了目标语言所排除的全称量词。这里给出只用存在类型和箭头的写法，并补上界 $T_1$ 的翻译括号。]将它扩展到上下文，令 `⟦X₁<:T₁,…,Xₙ<:Tₙ⟧ = X₁<:⟦T₁⟧,…,Xₙ<:⟦Tₙ⟧`，再扩展到子类型断言，令 `⟦Γ ⊢ S <: T⟧ = ⟦Γ⟧ ⊢ ⟦S⟧ <: ⟦T⟧`。

*29.1.1　解*<tapl-sol-29-1-1>　$forall X.X -> X$ 是一个 proper type，包含 $lambda X.lambda x:X.x$ 这样的元素。这些项都是多态函数，拿类型 $T$ 将它们实例化就得到从 $T$ 到 $T$ 的函数。$lambda X.X -> X$ 则是一个类型算子，这个函数应用于类型 $T$ 就给出 proper type $T -> T$，即从 $T$ 到 $T$ 的函数的类型。

换句话说，$forall X.X -> X$ 是一个类型，其中的元素是项层从类型到项的函数。把这样一个元素实例化（即应用于类型，记为 $t[T]$）就得到箭头类型 $T -> T$ 的一个元素。另一方面，$lambda X.X -> X$ 自身是从类型到类型的函数，以 $T$ 将它实例化（记为 $(lambda X.X -> X) T$）得到的就是类型 $T -> T$ 本身。例如，若 fn 的类型是 $forall X.X -> X$，且 $"Op"=lambda X.X -> X$，则 $"fn"[T]:T -> T="Op" thin T$。

*29.1.2　解*<tapl-sol-29-1-2>　$"Nat" -> "Nat"$ 是一个 proper type。它给项层的函数分类，自身的 kind 是 `*`。

*30.3.3　解*<tapl-sol-30-3-3>　引理 30.3.3 的证明中，T-Abs、T-TApp 和 T-Eq 情形用到引理 30.3.1。T-Var 情形用到引理 30.3.2。

*30.3.8　解*<tapl-sol-30-3-8>　对两个给定推导的总大小归纳，按两者的末条规则分类。若有一个以 QR-Refl 结束，另一个就是所需的推导。若有一个以 QR-Abs、QR-Arrow 或 QR-All 结束，则由规则的形式，两者必以同一条规则结束，直接用归纳假设即可。如果两者都以 QR-App 结束，也直接用归纳假设。其余情形较有意思。

若两个推导都以 QR-AppAbs 结束，则有
$ S=(lambda X::K_(11).S_(12))S_2 quad T=[X |-> T_2]T_(12) quad U=[X |-> U_2]U_(12), $
且 $S_(12) ⇛ T_(12)$、$S_2 ⇛ T_2$、$S_(12) ⇛ U_(12)$、$S_2 ⇛ U_2$。由归纳假设，存在 $V_(12)$ 和 $V_2$，使 $T_(12) ⇛ V_(12)$、$T_2 ⇛ V_2$、$U_(12) ⇛ V_(12)$、$U_2 ⇛ V_2$。两次应用引理 30.3.7 即得 $[X |-> T_2]T_(12) ⇛ [X |-> V_2]V_(12)$ 和 $[X |-> U_2]U_(12) ⇛ [X |-> V_2]V_(12)$，令 $V=[X |-> V_2]V_(12)$，便有 $T ⇛ V$ 且 $U ⇛ V$。

最后，设一个推导（比如第一个）以 QR-App 结束，另一个以 QR-AppAbs 结束。这时
$ S=(lambda X::K_(11).S_(12))S_2 quad T=(lambda X::K_(11).T_(12))T_2 quad U=[X |-> U_2]U_(12), $
同样有 $S_(12) ⇛ T_(12)$、$S_2 ⇛ T_2$、$S_(12) ⇛ U_(12)$、$S_2 ⇛ U_2$。仍由归纳假设找到 $V_(12),V_2$，使 $T_(12),U_(12)$ 各自并行归约到 $V_(12)$，$T_2,U_2$ 各自并行归约到 $V_2$。对前两项 $T_(12) ⇛ V_(12)$、$T_2 ⇛ V_2$ 使用 QR-AppAbs，对另外两项使用引理 30.3.7，得 $T ⇛ V$ 且 $U ⇛ V$。

*30.3.10　解*<tapl-sol-30-3-10>　任何 $S ⇚⇛^* T$ 的推导都能重新整理，使对称规则实例的子推导中既不使用对称性，也不使用传递性。也就是说，从 $S$ 到 $T$ 可以用 QR-Trans 拼接一连串步骤，每一步为一次单步归约，后面可以再用一次对称性。可将这串步骤画成如下图形。

#align(center, image("parallel-zigzag.svg", width: 58%))

从右指向左的箭头是最后使用了对称性的归约，从左指向右的则未使用对称性。现在反复应用引理 30.3.8，在图的下方不断补上小菱形，直至 $S$ 和 $T$ 到达一个公共归约结果。

#align(center, image("parallel-diamonds.svg", width: 58%))

同一论证也可以用标准的归纳形式来写，不必诉诸图形，但恐怕只会使它更难懂，无助于提高说服力。

*30.3.17　解*<tapl-sol-30-3-17>　若加入第一条古怪规则，进展性就失效，保持性仍然成立。若加入第二条规则，进展性与保持性都失效。

*30.3.20　解*<tapl-sol-30-3-20>　和 fomega 类型检查器的源代码作比较。

*30.5.1　解*<tapl-sol-30-5-1>　用参数化类型族 `List T n` 代替 `FloatList n`，其操作为

```
nil  : ∀X. List X 0
cons : ∀X. Πn:Nat. X → List X n → List X (succ n)
hd   : ∀X. Πn:Nat. List X (succ n) → X
tl   : ∀X. Πn:Nat. List X (succ n) → List X n
```

#footnote[原书前两行留有 FloatList 的旧名称，且 cons 少了列表参数。这里按正文所述的参数化列表族给出签名。]

*31.2.1　解*<tapl-sol-31-2-1>

```
Γ ⊢ A <: Id B                                               是
Γ ⊢ Id A <: B                                               是
Γ ⊢ λX.X <: λX.Top                                          是
Γ ⊢ λX.∀Y<:X. Y <: λX.∀Y<:Top. Y                            否
Γ ⊢ λX.∀Y<:X. Y <: λX.∀Y<:X. X                              是
Γ ⊢ F B <: B                                                是
Γ ⊢ B <: F B                                                否
Γ ⊢ F B <: F B                                              是
Γ ⊢ ∀F<:(λY.Top→Y). F A <: ∀F<:(λY.Top→Y). Top→B              是
Γ ⊢ ∀F<:(λY.Top→Y). F A <: ∀F<:(λY.Top→Y). F B                否
Γ ⊢ Top[*⇒*] <: Top[*⇒*⇒*]                                   否
```

*32.5.1　解*<tapl-sol-32-5-1>　要注意 Object M 是存在类型。Object 是算子 `λM::*⇒*. {∃X, {state:X, methods:M X}}` 的缩写，应用于 M 就得到一个 redex，可归约到存在类型 `{∃X, {state:X, methods:M X}}`。这项变换没有用到 subsumption，因此没有损失信息。

*32.5.2　解*<tapl-sol-32-5-2>

```
sendget =
  λM<:CounterM. λo:Object M.
    let {X, b} = o in b.methods.get(b.state);
sendreset =
  λM<:ResetCounterM. λo:Object M.
    let {X, b} = o in
      {*X,
       {state = b.methods.reset(b.state),
        methods = b.methods}} as Object M;
```

*32.7.2　解*<tapl-sol-32-7-2>　按目前的定义，演算不满足 minimal typing。例如项 `{#x={a=5,b=7}}` 既可给类型 `{#x:{a:Nat}}`，也可给类型 `{#x:{a:Nat,b:Nat}}`，但两者不可比。一个合理的修补办法是让程序员给记录项中的每个不变字段显式标出预期的类型，从而把在上述两个类型间选择的责任交给程序员。

*32.9.1　解*<tapl-sol-32-9-1>

```
MyCounterM =
  λR. {get: R→Nat, set:R→Nat→R, inc:R→R, accesses:R→Nat,
             backup:R→R, reset:R→R};
MyCounterR = {#x:Nat,#count:Nat,#old:Nat};
myCounterClass =
   λR<:MyCounterR.
   λself: Unit→MyCounterM R.
   λ_:Unit.
      let super = instrCounterClass [R] self unit in
      {get = super.get,
       set = super.set,
       inc = super.inc,
       accesses = super.accesses,
       reset = λs:R. s←x=s.old,
       backup = λs:R. s←old=s.x}
   as MyCounterM R;
mc = {*MyCounterR,
       {state = {#x=0,#count=0,#old=0},
        methods = fix (myCounterClass [MyCounterR]) unit}}
      as Object MyCounterM;
sendget [MyCounterM]
  (sendreset [MyCounterM] (sendinc [MyCounterM] mc));
```

#quote(block: true, attribution: [A. Conan Doyle，《四签名》（1890）])[“亲爱的华生，你也自己试着分析一下吧，”他略有些不耐烦地说，“你知道我的方法。用用看，然后把结果放在一起比一比，会有启发的。”]

#quote(block: true, attribution: [W. v. O. Quine（1987）])[怎样把话说得无懈可击，可以留给读者作为练习。我在这里借用的是数学家们最喜欢的一招，让自己省去了那些棘手的解说。]
