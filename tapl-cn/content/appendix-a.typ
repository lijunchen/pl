#import "figures/drawing.typ": fit
#import "figures/rules.typ": added, grammar, rule-figure, section
#import "figures/proofs.typ"
#import "figures/reductions.typ"

#let pareq = math.class("relation", box[⇚#h(-0.62em)⇛])

= 附录 A　部分习题解答 <tapl-solutions>

*3.2.4　解*<tapl-sol-3-2-4>　$abs(S_(i+1))=abs(S_i)^3+abs(S_i) times 3+3$，且 $abs(S_0)=0$。故 $abs(S_3)=59439$。

*3.2.5　解*<tapl-sol-3-2-5>　用归纳法即可直接证明。当 $i=0$ 时，结论自然成立。接下来设 $i=j+1$（其中 $j>=0$），并假定 $S_j subset.eq S_i$；须证 $S_i subset.eq S_(i+1)$，即对任意项 $t in S_i$ 证明 $t in S_(i+1)$。任取 $t in S_i$。按定义，$S_i$ 是三个集合的并，故 $t$ 必具下列三种形式之一：

+ $t in {"true","false",0}$。由 $S_(i+1)$ 的定义，显然有 $t in S_(i+1)$。
+ $t$ 形如 $"succ" t_1$、$"pred" t_1$ 或 $"iszero" t_1$，其中 $t_1 in S_j$。由归纳假设 $S_j subset.eq S_i$ 得 $t_1 in S_i$，再由 $S_(i+1)$ 的定义即得 $t in S_(i+1)$。
+ $t$ 形如 $"if" t_1 "then" t_2 "else" t_3$，其中 $t_1,t_2,t_3 in S_j$。同样，由归纳假设 $S_j subset.eq S_i$ 得 $t_1,t_2,t_3 in S_i$，再由 $S_(i+1)$ 的定义即得 $t in S_(i+1)$。

*3.3.4　解*<tapl-sol-3-3-4>　（这里仅给出对深度归纳原理的证明，其余情形类似。）已知对每个项 $s$，若深度严格小于 $s$ 的一切项 $r$ 都满足 $P(r)$，则 $P(s)$ 成立；现须证明 $P(s)$ 对一切 $s$ 成立。在自然数上定义新谓词

$ Q(n) = forall s. ("depth"(s)=n ==> P(s)). $

利用自然数上的完全归纳原理（2.4.2）即可证明 $Q(n)$ 对一切 $n$ 成立。

*3.5.5　解*<tapl-sol-3-5-5>　设 $P$ 是求值陈述推导上的谓词。若对每个推导 $D$，只要给定其所有直接子推导 $C$ 都满足 $P(C)$，就能证明 $P(D)$，则对一切推导 $D$ 都有 $P(D)$。

*3.5.10　解*<tapl-sol-3-5-10>

$ frac(t --> t', t scripts(-->)^* t') quad quad t scripts(-->)^* t quad quad frac(t scripts(-->)^* t' quad t' scripts(-->)^* t'', t scripts(-->)^* t'') $

*3.5.13　解*<tapl-sol-3-5-13>　（1）3.5.4 和 3.5.11 失效，3.5.7、3.5.8 和 3.5.12 仍然成立。（2）现在仅 3.5.4 失效，其余仍然成立。第二问有趣之处在于，加入这条规则后，虽然单步求值变得不确定，多步求值的最终结果仍是确定的，可谓条条大路通罗马。严格证明这一事实并不太难，但也不像原来那样显而易见。证明的主要依据是单步求值关系有所谓的*菱形性质*：

*引理 A.1（菱形性质）*　设 $r --> s$ 且 $r --> t$。若 $s != t$，则 $s --> t$，或 $t --> s$，或存在项 $u$ 使 $s --> u$ 且 $t --> u$。□

*证明*　由求值规则可见，只有 $r$ 形如 $"if" r_1 "then" r_2 "else" r_3$ 时才可能出现这种情况。我们对 $r --> s$ 与 $r --> t$ 这*一对*推导作归纳，按两个推导各自最后使用的规则分情形讨论。

*情形 i*　设 $r --> s$ 使用 E-IfTrue，$r --> t$ 使用 E-Funny2。由规则的形式可知 $s=r_2$，$t="if true then" r'_2 "else" r_3$，其中 $r_2 --> r'_2$。取 $u=r'_2$ 即可，因为已知 $s --> r'_2$，而由 E-IfTrue 又有 $t --> r'_2$。

*情形 ii*　设 $r --> s$ 和 $r --> t$ 的最后一步都是 E-If。由 E-If 的形式可知，$s="if" r'_1 "then" r_2 "else" r_3$，$t="if" r''_1 "then" r_2 "else" r_3$，其中 $r_1 --> r'_1$ 且 $r_1 --> r''_1$。因 $s != t$，故 $r'_1 != r''_1$。由归纳假设，必有 $r'_1 --> r''_1$，或 $r''_1 --> r'_1$，或存在 $r'''_1$ 使 $r'_1 --> r'''_1$ 且 $r''_1 --> r'''_1$。前两种情形下，对这一步应用 E-If 即得 $s --> t$ 或 $t --> s$；第三种情形下，取 $u="if" r'''_1 "then" r_2 "else" r_3$，两边分别应用 E-If 便得 $s --> u$ 且 $t --> u$。

*情形 iii*　若两条末规则分别是 E-IfFalse 和 E-Funny2，则 $s=r_3$，而 $t="if false then" r'_2 "else" r_3$。从 $t$ 用一次 E-IfFalse 就能到达 $s$。其余情形同理。□

接下来沿归约图即可证明结果的唯一性。允许图中的每条边表示零步或一步，这样，上述三种汇合方式都能画成菱形。设 $r scripts(-->)^* s$ 且 $r scripts(-->)^* t$。

#fit(45%, reductions.diamond(1))

先用引理 A.1 让 $s_1$ 和 $t_1$ 汇合。

#fit(45%, reductions.diamond(2))

再用同一引理让 $s_2$ 和 $u_2$ 汇合，再让 $u_2$ 和 $t_2$ 汇合。

#fit(45%, reductions.diamond(3))

如此继续，直至 $s$ 和 $t$ 汇合，用这些小菱形拼出一个大菱形。于是，若 $r$ 既能求值为 $v$，也能求值为 $w$，则这两个值必定相同：菱形性质保证二者还能经零步或多步求值到达同一项，但值已是正规形，只能走零步，故 $v=w$。

*3.5.14　解*<tapl-sol-3-5-14>　对 $t$ 的结构作归纳。

*情形　$t$ 是值。*每个值都是正规形，故此情形不可能发生。

*情形　$t="succ" t_1$。*查看求值规则，只有 E-Succ 可能推出 $t --> t'$ 和 $t --> t''$（其余规则左侧的最外层构造子都不是 `succ`）。因此必有两个子推导，其结论分别为 $t_1 --> t'_1$ 和 $t_1 --> t''_1$。因为 $t_1$ 是 $t$ 的子项，归纳假设给出 $t'_1=t''_1$，从而 $"succ" t'_1="succ" t''_1$，即得所证。

*情形　$t="pred" t_1$。*有三条求值规则可能将 $t$ 归约到 $t'$ 和 $t''$，即 E-Pred、E-PredZero 和 E-PredSucc。但这三条规则互不重叠：如果 $t$ 匹配一条规则的左侧，就一定*不*匹配另两条。（例如，若 E-Pred 适用，则 $t_1$ 一定不是值，特别地，它不是 $0$ 或 $"succ" italic("nv")$。）#footnote[译注：原书此处作 $"succ" v$。规则 E-PredSucc 左侧的参数形如 $"succ" italic("nv")_1$，故改为 $italic("nv")$。]于是，$t --> t'$ 和 $t --> t''$ 必定用的是*同一条*规则。若用 E-Pred，和上一种情形一样应用归纳假设即可；若用 E-PredZero 或 E-PredSucc，则结论立得。

其余情形类似。

*3.5.16　解*<tapl-sol-3-5-16>　用元变量 $t$ 遍历加入 `wrong` 后的项集（包括所有含有子短语 `wrong` 的项），用 $g$ 遍历原来不含 `wrong` 的“好”项集。以 $arrow.r^w$ 表示加入 `wrong` 转移的新求值关系，以 $arrow.r^o$ 表示原求值关系。现在可以把“两种处理方式彼此一致”这一断言精确表述如下：任何原有项若在原语义中求值时卡住，就会在新语义中求值到 `wrong`，反之亦然。形式上：

*命题 A.2*　对任一原有的项 $g$，存在卡住的 $g'$ 使 $g (arrow.r^o)^* g'$，当且仅当 $g (arrow.r^w)^* "wrong"$。□

分几步证明。首先，加入这些转移后，习题 3.5.14 的确定性结论仍然成立。

*引理 A.3*　扩充的求值关系具有确定性。□

这意味着，只要 $g$ 在原语义中能走一步到 $g'$，它在扩充语义中也能走到 $g'$，而且 $g'$ 是它在新语义中单步所能到达的*唯一*项。

其次证明：凡是在原语义中（已经）卡住的项，在扩充语义中总能求值到 `wrong`。

*引理 A.4*　若 $g$ 卡住，则 $g (arrow.r^w)^* "wrong"$。□

*证明*　对 $g$ 的结构作归纳。

*情形　$g$ 是 `true`、`false` 或 `0`。*不可能发生，因为已假定 $g$ 卡住。

*情形　$g="if" g_1 "then" g_2 "else" g_3$。*由于 $g$ 已卡住，$g_1$ 必为正规形，否则可以应用 E-If。它显然也不可能是 `true` 或 `false`，否则可以应用 E-IfTrue 或 E-IfFalse，$g$ 就没有卡住。考虑其余情形：

- 若 $g_1="if" g_(11) "then" g_(12) "else" g_(13)$，则由于 $g_1$ 是正规形且显然不是值，它也已卡住。归纳假设给出 $g_1 (arrow.r^w)^* "wrong"$。借此可构造 $g (arrow.r^w)^* "if wrong then" g_2 "else" g_3$ 的推导。最后应用一次 E-If-Wrong，即得所需的 $g (arrow.r^w)^* "wrong"$。
- 若 $g_1="succ" g_(11)$ 且 $g_(11)$ 是数值，则 $g_1$ 属于 `badbool`，由 E-If-Wrong 立即得到 $g arrow.r^w "wrong"$。否则，按定义 $g_1$ 已卡住，归纳假设给出 $g_1 (arrow.r^w)^* "wrong"$。将这些步骤逐一提升到条件位置，可得 $g (arrow.r^w)^* "if wrong then" g_2 "else" g_3$。再用 E-If-Wrong 即得 $g (arrow.r^w)^* "wrong"$。
- 其余子情形类似。

*情形　$g="succ" g_1$。*由于 $g$ 已卡住，根据值的定义，$g_1$ 必为正规形且不是数值。可能有两种情形：$g_1$ 是 `true` 或 `false`，或者 $g_1$ 自身不是值，因而也已卡住。第一种情形下，E-Succ-Wrong 立即给出 $g arrow.r^w "wrong"$；第二种情形下，由归纳假设得到 $g_1 (arrow.r^w)^* "wrong"$，其后论证同前。

其余情形类似。□

引理 A.3 与 A.4 合起来给出了命题 A.2 的“仅当”（$==>$）方向。另一方向需要证明，在扩充语义中“即将出错”的项在原语义中已经卡住。

*引理 A.5*　若在扩充语义中 $g arrow.r^w t$，且 $t$ 含有子项 `wrong`，则 $g$ 在原语义中卡住。□

*证明*　直接对（扩充的）求值推导作归纳。□

在一条到达 `wrong` 的求值路径中，考察首次引入 `wrong` 的那一步。此前的步骤均属原语义的步骤，而引理 A.5 表明，这一步的起点在原语义中已经卡住。命题 A.2 的反向（$<==$）蕴涵得证。#footnote[译注：原书这里只有一句：“将引理 A.5 与引理 A.3 结合，即得命题 A.2 的‘当’（$<==$）方向。”上面的论证为译者展开。]

两种语义对正常结果同样一致：对每个原有项 $g$ 和值 $v$，$g (arrow.r^o)^* v$ 当且仅当 $g (arrow.r^w)^* v$。原语义的每一步在扩充语义中仍然有效；反过来，一旦某步引入 `wrong`，该步起点在原语义中必已卡住，由引理 A.3 和 A.4 可知这条路径只能以 `wrong` 告终，不可能到达值 $v$。因此，到达普通值的路径完全由原语义的步骤构成。#footnote[译注：原书无此段。作者勘误指出，要完整表达“两种语义彼此一致”，命题 A.2 还应补上这条性质：对一切原有项 $g$，$g (arrow.r^o)^* v$ 当且仅当 $g (arrow.r^w)^* v$。此段据此补出，论证为译者所加。]

*3.5.17　解*<tapl-sol-3-5-17>　我们在命题 A.7 和 A.9 中分别证明“当且仅当”的两个方向。每次都先给出一个技术性引理，确立多步（小步）求值的一些有用性质。

*引理 A.6*　若 $t_1 scripts(-->)^* t'_1$，则 $"if" t_1 "then" t_2 "else" t_3 scripts(-->)^* "if" t'_1 "then" t_2 "else" t_3$（其他项构造子也有类似性质）。□

*证明*　简单的归纳。□

*命题 A.7*　若 $t arrow.b.double v$，则 $t scripts(-->)^* v$。□

*证明*　对 $t arrow.b.double v$ 的推导作归纳，按最后所用的规则分情形讨论。

*情形 B-Value*　$t=v$。结论立即成立。

*情形 B-IfTrue*　$t="if" t_1 "then" t_2 "else" t_3$，$t_1 arrow.b.double "true"$，$t_2 arrow.b.double v$。归纳假设给出 $t_1 scripts(-->)^* "true"$。由引理 A.6，
$ "if" t_1 "then" t_2 "else" t_3 scripts(-->)^* "if true then" t_2 "else" t_3. $
再用 E-IfTrue，右边即可走一步到 $t_2$。又由归纳假设，$t_2 scripts(-->)^* v$。由多步求值的传递性即得结论。

其余情形类似。□

*引理 A.8*　若 $"if" t_1 "then" t_2 "else" t_3 scripts(-->)^* v$，则或者 $t_1 scripts(-->)^* "true"$ 且 $t_2 scripts(-->)^* v$，或者 $t_1 scripts(-->)^* "false"$ 且 $t_3 scripts(-->)^* v$。此外，$t_1$ 及所选分支 $t_2$ 或 $t_3$ 的求值序列都严格短于所给的求值序列。其他构造子也可作类似分解。须留意 `succ` 的例外：它的参数与整个项的求值步数相同。□

*证明*　对所给求值序列的长度作归纳。由于条件式不是值，求值至少进行了一步。按这第一步推导所用的最后一条规则分情形讨论（它必是 `if` 的求值规则之一）：

- E-If。条件式先因 $t_1 --> t'_1$ 而变为 $"if" t'_1 "then" t_2 "else" t_3$，再经多步求值到 $v$。由归纳假设，或者 $t'_1 scripts(-->)^* "true"$ 且 $t_2 scripts(-->)^* v$，或者 $t'_1 scripts(-->)^* "false"$ 且 $t_3 scripts(-->)^* v$。在 $t'_1$ 到 `true` 或 `false` 的推导前添上 $t_1 --> t'_1$，即得所需推导。不难验证所得序列都比原序列短。
- E-IfTrue。$"if true then" t_2 "else" t_3 --> t_2 scripts(-->)^* v$。结论立即成立。
- E-IfFalse。$"if false then" t_2 "else" t_3 --> t_3 scripts(-->)^* v$。结论立即成立。□

*命题 A.9*　若 $t scripts(-->)^* v$，则 $t arrow.b.double v$。□

*证明*　设给定序列 $t scripts(-->)^* v$ 长为 $n$。对 $(n,italic("size")(t))$ 作字典序归纳。若用了零步，则 $t=v$，由 B-Value 即得结论。否则按 $t$ 的形式分情形讨论。

*情形　$t="if" t_1 "then" t_2 "else" t_3$。*由引理 A.8，或者（1）$t_1 scripts(-->)^* "true"$ 且 $t_2 scripts(-->)^* v$，或者（2）$t_1 scripts(-->)^* "false"$ 且 $t_3 scripts(-->)^* v$。两种情形类似，不妨考虑（1）。引理 A.8 还表明，从 $t_1$ 到 `true`、从 $t_2$ 到 $v$ 的求值序列都短于给定的 $t$ 的序列，因此归纳假设适用，得到 $t_1 arrow.b.double "true"$ 和 $t_2 arrow.b.double v$。由 B-IfTrue 即推出 $t arrow.b.double v$。

*情形　$t="succ" t_1$。*若整个项经 $n$ 步到达值，这 $n$ 步都发生在 $t_1$ 中。于是 $v="succ" italic("nv")_1$，且 $t_1$ 经 $n$ 步到达数值 $italic("nv")_1$。步数相同，但 $italic("size")(t_1) < italic("size")(t)$，仍可应用归纳假设得 $t_1 arrow.b.double italic("nv")_1$。再用 B-Succ 即得结论。其余情形类似。□

*4.2.1　解*<tapl-sol-4-2-1>　`eval` 每次调用自身，都会在调用栈上添一个 `try` 处理程序。每一步求值都有一次递归调用，因此求值步数足够多时，栈就会溢出。把看似尾调用的 `eval` 递归调用包在 `try` 里面，实质上就使它不再是尾调用。下面的版本更好一些，但可读性稍差：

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

*5.2.4　解*<tapl-sol-5-2-4>　同样，实现方法不止一种。若把底数记作 `m`、指数记作 `n`，第一种写法从 `c1` 出发连乘 `n` 次 `m`，第二种直接利用 Church 数的迭代性质：#footnote[译注：原书只有“同样，实现方法不止一种”一句，对参数和两种写法的说明为译者所加。代码中 `m`、`n` 的位置按作者勘误对调过。]

```
power1 = λm. λn. n (times m) c1;
power2 = λm. λn. n m;
```

*5.2.5　解*<tapl-sol-5-2-5>　`subtract1 = λm. λn. n prd m;`

*5.2.6　解*<tapl-sol-5-2-6>　求值 $"prd" thin c_n$ 需要 $O(n)$ 步，因为 `prd` 借助 $n$ 构造出一个由 $n$ 个数对组成的序列，再取出最后一个数对的第一分量。

*5.2.7　解*<tapl-sol-5-2-7>　一种简单的写法如下：

```
equal = λm. λn. and (iszro (m prd n)) (iszro (n prd m));
```

*5.2.8　解*<tapl-sol-5-2-8>　我原本设想的解法如下：

```
nil = λc. λn. n;
cons = λh. λt. λc. λn. c h (t c n);
head = λl. l (λh.λt.h) fls;
tail = λl. fst (l (λx. λp. pair (snd p) (cons x (snd p)))
                  (pair nil nil));
isnil = λl. l (λh.λt.fls) tru;
```

还有一种截然不同的做法：

```
nil = pair tru tru;
cons = λh. λt. pair fls (pair h t);
head = λz. fst (snd z);
tail = λz. snd (snd z);
isnil = fst;
```

*5.2.9　解*<tapl-sol-5-2-9>　用 `if` 代替 `test` 是为了避免每次都对两个分支求值，否则 `factorial` 就会发散。若用 `test`，须用虚设的 λ 抽象包住两个分支加以保护。由于抽象本身就是值，按值调用策略不会深入其内部求值，而是将它们原样传给 `test`，由后者选中其一并原样返回。随后把整个 `test` 表达式应用于一个虚设实参（比如 `c0`），迫使选中的分支求值。

```
ff = λf. λn. test (iszro n) (λx. c1) (λx. (times n (f (prd n)))) c0;
factorial = fix ff;
equal c6 (factorial c3);
▶ (λx. λy. x)
```

*5.2.10　解*<tapl-sol-5-2-10>　可用以下递归函数实现：

```
cn = λf. λm. if iszero m then c0 else scc (f (pred m));
churchnat = fix cn;
```

稍作测试以验证其效果：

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

当然，求列表元素之和也可以不用 `fix`：

```
sumlist' = λl. l plus c0;
equal (sumlist' l) c9;
▶ (λx. λy. x)
```

*5.3.3　解*<tapl-sol-5-3-3>　对 $t$ 的大小作归纳。假定大小严格小于 $t$ 的项都具有所需性质，须对 $t$ 本身证明它；若能做到，便可断定此性质对所有项成立。分三种情形讨论：

- $t=x$。立即有 $abs("FV"(t))=abs({x})=1=italic("size")(t)$。
- $t=lambda x.t_1$。由归纳假设 $abs("FV"(t_1))<=italic("size")(t_1)$。于是 $abs("FV"(t))=abs("FV"(t_1) without {x})<=abs("FV"(t_1))<=italic("size")(t_1)<italic("size")(t)$。
- $t=t_1 thin t_2$。归纳假设给出 $abs("FV"(t_1))<=italic("size")(t_1)$ 和 $abs("FV"(t_2))<=italic("size")(t_2)$。于是 $abs("FV"(t))=abs("FV"(t_1) union italic("FV")(t_2))<=abs("FV"(t_1))+abs("FV"(t_2))<=italic("size")(t_1)+italic("size")(t_2)<italic("size")(t)$。

*5.3.6　解*<tapl-sol-5-3-6>　完全（非确定性）β 归约的规则如下：

$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad "(E-App1)" $
$ frac(t_2 --> t'_2, t_1 thin t_2 --> t_1 thin t'_2) quad "(E-App2)" $
$ frac(t_1 --> t'_1, lambda x.t_1 --> lambda x.t'_1) quad "(E-Abs)" $
$ (lambda x.t_(12)) thin t_2 --> [x |-> t_2]t_(12) quad "(E-AppAbs)" $

注意，这里没有用到值这一语法范畴。正规序策略的规则可以写成

$ frac(italic("na")_1 --> t'_1, italic("na")_1 thin t_2 --> t'_1 thin t_2) quad "(E-App1)" $
$ frac(t_2 --> t'_2, italic("nanf")_1 thin t_2 --> italic("nanf")_1 thin t'_2) quad "(E-App2)" $
$ frac(t_1 --> t'_1, lambda x.t_1 --> lambda x.t'_1) quad "(E-Abs)" $
$ (lambda x.t_(12)) thin t_2 --> [x |-> t_2]t_(12) quad "(E-AppAbs)" $

其中“正规形”“非抽象的正规形”和“非抽象项”三个语法范畴定义如下：

#grammar(
  ($italic("nf")$, $lambda x . italic("nf") | italic("nanf")$, [正规形]),
  ($italic("nanf")$, $x | italic("nanf") space italic("nf")$, [非抽象的正规形]),
  ($italic("na")$, $x | t_1 thin t_2$, [非抽象项]),
)

相较于其他策略，这个定义略显笨拙。通常只需说“与完全 β 归约一样，只是总优先选取最左最外的可约式”，就定义了正规序归约。

惰性策略与按值调用一样，把任意抽象都定义为值。求值规则如下：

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

*6.1.5　解*<tapl-sol-6-1-5>　这两个函数可定义如下：#footnote[译注：$op("restorenames")_Gamma (k)$ 一行，原书只写“$Gamma$ 中第 $k$ 个名字”；“从右数、从 0 开始”为译者按 de Bruijn 索引的约定补出。]

$ & op("removenames")_Gamma (x) && thick = thick && Gamma thin "中最靠右的" thin x thin "的索引" \
  & op("removenames")_Gamma (lambda x . t_1) && thick = thick && lambda . thin op("removenames")_(Gamma, x) (t_1) \
  & op("removenames")_Gamma (t_1 thin t_2) && thick = thick && op("removenames")_Gamma (t_1) space op("removenames")_Gamma (t_2) \
  & \
  & op("restorenames")_Gamma (k) && thick = thick && Gamma thin "中从右数、索引为" thin k thin "的名字（从 0 开始）" \
  & op("restorenames")_Gamma (lambda . t_1) && thick = thick && lambda x . thin op("restorenames")_(Gamma, x) (t_1) \
  & && && "其中" thin x thin "为第一个不属于" thin "dom"(Gamma) thin "的名字" \
  & op("restorenames")_Gamma (t_1 thin t_2) && thick = thick && op("restorenames")_Gamma (t_1) space op("restorenames")_Gamma (t_2) $

直接对项的结构作归纳，即可证明 `removenames` 和 `restorenames` 的所需性质。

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

对 $t$ 作归纳即可证明，途中须用到定义 5.3.5 与 6.2.4、一些直接计算，以及关于 `removenames` 和其他基本项操作的若干简单引理。在抽象情形中，约定 5.3.4 至关重要。

*6.3.1　解*<tapl-sol-6-3-1>　不会。向下移一位时，只有处于最外层、索引为 0 的变量才可能移成负索引（一般地，在 $d$ 层抽象之下指向刚撤去绑定子的变量索引为 $d$）。但前一步代换已经消去了该变量的所有自由出现，而代入的项事先向上移过一位，也不会重新引入它们；至于内层抽象自身绑定的变量，因索引小于截断值而不受此次移位影响。#footnote[译注：原书只说明索引为 0 的变量不会出现在被移位的项中。括注中 $d$ 层抽象之下的一般情形，以及末句对内层抽象所绑定变量的说明，均为译者所加。]

*6.3.2　解*<tapl-sol-6-3-2>　de Bruijn 索引与 de Bruijn 层级这两种表示法的等价性证明见 Lescanne 和 Rouyer-Degli（1995）。de Bruijn（1972）及 Filinski（1999，第 5.2 节）也讨论了 de Bruijn 层级。

*8.3.5　解*<tapl-sol-8-3-5>　不能，去掉这条规则就破坏了进展性。如果确实不想定义 `0` 的前驱，就得换一种处理方式——例如，程序试图这么做时抛出异常（第 14 章），或者细化 `pred` 的类型以表明它只能合法地作用于严格正数，或许可用交类型（§15.7）或依赖类型（§30.5）。

*8.3.6　解*<tapl-sol-8-3-6>　反例如下：项 `if false then true else 0` 并非良类型，却能求值到良类型项 `0`。

*8.3.7　解*<tapl-sol-8-3-7>　大步语义的类型保持性与先前给出的小步版本类似：如果良类型项求值到某个最终值，则这个值与原项具有相同类型；证明也类似。相比之下，进展性所作的断言却强得多：它声称每个良类型项都能求值到某个最终值——也就是说，对良类型项求值总是终止的。对于算术表达式，这一点恰好成立；但对于更有意思的语言（例如含有一般递归的语言，参见 §11.11），它往往并不成立。对于这类语言，我们干脆就*没有*进展性：实际上，此时根本无法区分陷入错误状态与永不终止。这正是语言理论研究者通常偏爱小步风格的原因之一。

另一种做法是在大步语义中加入显式的 `wrong` 转移，如习题 8.3.8 所示。例如 Abadi 和 Cardelli 就用这种风格给出其对象演算的操作语义（Abadi 和 Cardelli，1996，第 87 页）。

*8.3.8　解*<tapl-sol-8-3-8>　在扩充语义中根本不存在卡住的状态——每个非值项要么照常求值到另一个项，要么显式地归约到 `wrong`（当然，这一点需要*证明*）——因此进展性是平凡的。另一方面，主体归约定理如今能多告诉我们一点：`wrong` 没有类型，所以“良类型项只能求值到良类型项”这句话特别意味着，良类型项不能一步走到 `wrong`。实质上，原先对进展性定理的证明如今成了新保持性证明的一部分。

*9.2.1　解*<tapl-sol-9-2-1>　因为类型表达式的集合是空集（类型的语法没有基本情形）。

*9.2.3　解*<tapl-sol-9-2-3>　一个可用的上下文是
$ Gamma=f:"Bool" -> "Bool" -> "Bool", x:"Bool", y:"Bool". $
更一般地，形如 $Gamma=f:S -> T -> "Bool", x:S,y:T$ 的上下文都满足要求，其中 $S,T$ 可以是任意类型。这种推理正是第 22 章所研究的类型重建算法的核心。

*9.3.2　解*<tapl-sol-9-3-2>　反设存在上下文 $Gamma$ 和类型 $T$ 使项 `x x` 具有类型 $T$。由反演引理，左边子项 `x` 必有类型 $T_1 -> T_2$，右边子项（也是 `x`）必有类型 $T_1$。由反演引理关于变量的情形，$x:T_1 -> T_2$ 和 $x:T_1$ 都必来自 $Gamma$ 中的假设。由于 $Gamma$ 里对 $x$ 只能有*一个*绑定，这就意味着 $T_1 -> T_2=T_1$。但 $T_1$ 是 $T_1 -> T_2$ 的真子表达式，其大小严格小于整个箭头类型，矛盾。

注意，如果允许类型无限大，我们*就*能构造方程 $T_1 -> T_2=T_1$ 的解。第 20 章将详细讨论这一点。

*9.3.3　解*<tapl-sol-9-3-3>　设 $Gamma tack.r t:S$ 且 $Gamma tack.r t:T$。对 $Gamma tack.r t:T$ 的推导作归纳，证明 $S=T$。

- T-Var。$t=x$，且 $x:T in Gamma$。由反演引理（9.3.1）的情形（1），$Gamma tack.r t:S$ 的任一推导的最后一条规则也必是 T-Var，且 $S=T$。
- T-Abs。$t=lambda y:T_2.t_1$，$T=T_2 -> T_1$，且 $Gamma,y:T_2 tack.r t_1:T_1$。由反演引理的情形（2），$Gamma tack.r t:S$ 的任一推导的最后一条规则也必是 T-Abs，其中必有结论为 $Gamma,y:T_2 tack.r t_1:S_1$ 的子推导，且 $S=T_2 -> S_1$。对结论为 $Gamma,y:T_2 tack.r t_1:T_1$ 的子推导应用归纳假设，得 $S_1=T_1$，立即推出 $S=T$。
- T-App、T-True、T-False、T-If。类似。

*9.3.9　解*<tapl-sol-9-3-9>　对 $Gamma tack.r t:T$ 的推导作归纳。在归纳的每一步，假定所需性质对一切子推导成立（即若 $Gamma tack.r s:S$ 的证明是当前推导的子推导，且 $s --> s'$，则 $Gamma tack.r s':S$），再按推导中最后用到的规则分情形讨论：

- T-Var。$t=x$，$x:T in Gamma$。此情形不可能发生，因为没有以变量为左端的求值规则。
- T-Abs。$t=lambda x:T_1.t_2$。此情形不可能发生。
- T-App。$t=t_1 thin t_2$，$Gamma tack.r t_1:T_(11) -> T_(12)$，$Gamma tack.r t_2:T_(11)$，$T=T_(12)$。查看图 9-1 中左端为应用的求值规则，发现 $t --> t'$ 的推导可能基于 E-App1、E-App2 或 E-AppAbs。分别讨论：
  - E-App1。$t_1 --> t'_1$，$t'=t'_1 thin t_2$。由 T-App 情形的假设，原定型推导有一子推导以 $Gamma tack.r t_1:T_(11) -> T_(12)$ 为结论。对其应用归纳假设，得到 $Gamma tack.r t'_1:T_(11) -> T_(12)$。结合本情形的另一假设 $Gamma tack.r t_2:T_(11)$，应用规则 T-App 即得 $Gamma tack.r t':T$。
  - E-App2。$t_1=v_1$（即 $t_1$ 是值），$t_2 --> t'_2$，$t'=v_1 thin t'_2$。证明类似。
  - E-AppAbs。$t_1=lambda x:T_(11).t_(12)$，$t_2=v_2$，$t'=[x |-> v_2]t_(12)$。用反演引理分解 $lambda x:T_(11).t_(12)$ 的定型推导，得 $Gamma,x:T_(11) tack.r t_(12):T_(12)$。结合代换引理（9.3.8），可得 $Gamma tack.r t':T_(12)$。

布尔常量和条件式的情形与 8.3.3 相同。

*9.3.10　解*<tapl-sol-9-3-10>　例如，`(λx:Bool. λy:Bool. y) (λz:Bool. z)` 的实参是一个值，故由 E-AppAbs 一步归约到良类型项 `λy:Bool. y`。原项却没有类型，因为形参要求 `Bool`，实参的类型却是 `Bool→Bool`。

*9.4.1　解*<tapl-sol-9-4-1>　T-True 和 T-False 是引入规则，T-If 是消去规则。T-Zero 和 T-Succ 是引入规则，T-Pred 和 T-IsZero 是消去规则。要判定 `succ` 和 `pred` 各属哪类，得略作思考，因为两者都既可看作创建数，也可看作使用数。关键在于 `pred` 碰到 `succ` 就构成一个可约式。`iszero` 也类似。

*11.2.1　解*<tapl-sol-11-2-1>

$ t_1 = (lambda x:"Unit".x) thin "unit" $
$ t_(i+1) = (lambda f:"Unit" -> "Unit".f(f("unit"))) thin (lambda x:"Unit".t_i) $

*11.3.2　解*<tapl-sol-11-3-2>

$ frac(Gamma tack.r t_2:T_2, Gamma tack.r lambda \_:T_1.t_2 : T_1 -> T_2) quad "(T-Wildcard)" $
$ (lambda \_:T_(11).t_(12)) thin v_2 --> t_(12) quad "(E-Wildcard)" $

证明这些规则可从缩写导出的过程，与定理 11.3.1 的证明完全相同。

*11.4.1　解*<tapl-sol-11-4-1>　第一问很容易。若按 `t as T ≜ (λx:T. x) t` 对 type ascription 脱糖，不难验证，它的定型规则和求值规则都能直接从抽象与应用的规则导出。

若把 type ascription 的求值规则改为急切版本（即立即丢弃外层的 `as T`），就需要更精细的脱糖方式，将 $t$ 的求值推迟到去掉 `as T` 之后。例如可取

```
t as T ≜ (λx:Unit→T. x unit) (λy:Unit. t)    （y 是新鲜变量）
```

当然，这里选用 `Unit` 无关紧要，换作任意类型均可。微妙之处在于，这种脱糖方式尽管直觉上正确，却并不完全满足定理 11.3.1 的性质：脱糖后的 type ascription 需要*两步*求值才消失，而高层的 E-AscribeEager 只需一步。但这并不奇怪——可以把脱糖看成一种简单的编译，几乎所有高层构造编译后，源语言中的每个原子归约在目标语言中都需要多步求值。因此，应当放宽定理 11.3.1 的要求，只要求高层的每一步求值对应低层的某个求值*序列*，即若 $t scripts(-->)_E t'$，则 $e(t) scripts(-->)_I^* e(t')$。

最后还有一处微妙：反方向（脱糖后项的归约总能“映回”原项的归约）需要稍加小心才能准确表述。消去脱糖后的 type ascription 要走两步，第一步得到的低层项既不对应原本带有高层 `as T` 的项，也不对应已消去 `as T` 的项。不过，脱糖后项的首次归约总能得到“补全”，至多再走一步便能到达另一高层项的脱糖结果。形式上，若 $e(t) scripts(-->)_I s$，则存在 $t'$，使 $s scripts(-->)_I^* e(t')$ 且 $t scripts(-->)_E t'$。

*11.5.1　解*<tapl-sol-11-5-1>　需要添加如下分支：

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

*11.5.2　解*<tapl-sol-11-5-2>　这个定义不太合适。首先，它改变了求值次序：规则 E-LetV 和 E-Let 指定按值调用的次序，`let x=t₁ in t₂` 中的 $t_1$ 必须先归约到值，才能用来代换 $x$ 并开始处理 $t_2$。其次，虽然这一翻译保持了定型规则 T-Let 的有效性（这由代换引理 9.3.8 直接得出），却*没有*保持项的*非良类型性*。例如，非良类型项 `let x = unit(unit) in unit` 会被翻译为良类型项 `unit`：因为主体 `unit` 中没有出现 $x$，非良类型子项 `unit(unit)` 便凭空消失了。

*11.8.2　解*<tapl-sol-11-8-2>　为记录模式加入类型的一种方案汇总于图 A-1。一般化 `let` 构造的定型规则 T-Let 引用了一个独立的“模式定型”关系：从算法角度看，它接收一个模式和一个类型，成功时返回一个上下文，为模式中的变量给出适当的绑定。T-Let 在对主体 $t_2$ 作类型检查时，将这个上下文添加到当前上下文 $Gamma$ 中。（我们始终假定，同一记录模式的不同字段所绑定的变量集合两两不交。）

#rule-figure("A-1", [有类型的记录模式], [$-> {} "let" p$#added[（有类型）]], basis: [扩展图 11-8])[
#section[模式定型规则][$tack p : T => Delta$]
$ #added[$tack x : T => x : T$] quad ("P-Var") $
$ #added[$display(frac("对每个" i quad tack p_i : T_i => Delta_i, tack {l_i = p_i^(i in 1..n)} : {l_i : T_i^(i in 1..n)} => Delta_1 comma dots comma Delta_n))$] quad ("P-Rcd") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T_1 quad #added[$tack p : T_1 => Delta$] quad Gamma comma #added[$Delta$] tack t_2 : T_2, Gamma tack "let" #added[$p$] = t_1 "in" t_2 : T_2) quad ("T-Let") $
]

也可以稍加改进，允许模式只提到被匹配的值实际提供的一部分字段，即 ${l_1,…,l_n} subset.eq {k_1,…,k_m}$：#footnote[图 A-1 的 P-Rcd 须与图 11-8 的匹配规则一样，要求两边字段标签和顺序相同；原书结论误用了两套标签和下标。若采用按标签选取字段的 P-Rcd′，运行时的 M-Rcd 也须相应地按模式中的标签查找字段。]

$ frac(forall i in 1..n. space exists j in 1..m. space l_i = k_j and (tack.r p_i : T_j => Delta_i), tack.r {l_1 = p_1 comma dots comma l_n = p_n} : {k_1 : T_1 comma dots comma k_m : T_m} => Delta_1 comma dots comma Delta_n) quad "(P-Rcd′)" $

采用这条规则后，便不再需要将记录投影作为基本构造，因为如今可以把它当作语法糖：`t.l ≜ let {l=x}=t in x`。

扩充后系统的保持性证明与简单类型 λ 演算几乎相同，只需增添一条联系模式定型关系与运行时匹配操作的引理。若 $sigma$ 为代换，且上下文 $Delta$ 与其定义域相同，则 $Gamma tack.r sigma models Delta$ 表示对于每个 $x in "dom"(Delta)$，都有 $Gamma tack.r sigma(x):Delta(x)$。

*引理*　若 $v$ 是值，$Gamma tack.r v:T$ 且 $tack.r p:T => Delta$，则存在代换 $sigma$，使 $"match"(p,v)=sigma$ 且 $Gamma tack.r sigma models Delta$。

这些新记号要求我们稍加推广标准的代换引理（9.3.8）：

*引理*　若 $Gamma,Delta tack.r t:T$ 且 $Gamma tack.r sigma models Delta$，则 $Gamma tack.r sigma t:T$。

在保持性证明中，处理 T-Let 推导时，若求值步骤使用 E-LetV，先由匹配引理得到代换，再用推广的代换引理为结果定型。进展性也可照常证明：若被绑定的项能走一步，整个 `let` 可用 E-Let 走一步；若它已是值，匹配引理保证匹配成功，E-LetV 就一定适用。#footnote[译注：原书首条引理未限定被匹配项须为值；图 11-8 中使用匹配的规则是 E-LetV，其匹配对象已经是值。]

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

*11.12.1　解*<tapl-sol-11-12-1>　出人意料吧！进展性定理其实并*不*成立。例如，表达式 `head[T] nil[T]` 会卡住：没有任何求值规则适用，它本身却又不是值。在完整的程序设计语言中，处理办法是让 `head[T] nil[T]` 抛出异常，而不是卡住；异常留到第 14 章讨论。

*11.12.2　解*<tapl-sol-11-12-2>　不能全去掉。若擦除 `nil` 上的标注，就失去了类型唯一性定理。从操作上看，类型检查器见到 `nil` 时，知道应当为某个 $T$ 指派类型 `List T`，但若不作某种猜测，便无从选定 $T$。当然，像 OCaml 编译器所用的更精细的定型算法，所做的正是这种猜测。第 22 章将回到这一问题。

*12.1.1　解*<tapl-sol-12-1-1>　证明会在应用的情形受阻。设要证明 $t_1 thin t_2$ 可正规化。由归纳假设知 $t_1, t_2$ 均可正规化，记其正规形分别为 $v_1, v_2$。由定型关系的反演引理（9.3.1）知 $t_1$ 具有箭头类型，再由保持性知 $v_1$ 亦具有该类型，记作 $T_(11) -> T_(12)$。#footnote[译注：原书直接说由反演引理知 $v_1$ 具有类型 $T_(11) -> T_(12)$。反演引理给出的是 $t_1$ 的类型，“再由保持性”一步为译者补出。]于是由典范形式引理（9.3.4）知 $v_1$ 必形如 $lambda x:T_(11). t_(12)$。然而将 $t_1 thin t_2$ 归约到 $(lambda x:T_(11). t_(12)) thin v_2$ 尚未得到正规形，因为此时 E-AppAbs 规则适用，给出 $[x |-> v_2]t_(12)$；要完成证明，还须论证此项可正规化。但证明在此陷入困境：一般而言，这个项可能比原项 $t_1 thin t_2$ 更大（因为代换会在 $t_(12)$ 中每个自由出现的 $x$ 处复制一份 $v_2$），从而无法对其应用归纳假设。

*12.1.7　解*<tapl-sol-12-1-7>　在定义 12.1.2 中增补两条子句：

- $R_"Bool" (t)$ 当且仅当 $t$ 停机。
- $R_(T_1 times T_2)(t)$ 当且仅当 $t$ 停机，且 $R_(T_1)(t.1)$ 与 $R_(T_2)(t.2)$ 均成立。

在引理 12.1.4 的证明中增加一种情形：设 $T = T_1 times T_2$。对于“仅当”方向（$==>$），假设 $R_T (t)$ 且 $t --> t'$，须证 $R_T (t')$。按 $R_(T_1 times T_2)$ 的定义，有 $R_(T_1)(t.1)$ 和 $R_(T_2)(t.2)$。由投影的求值规则 E-Proj1 与 E-Proj2，得 $t.1 --> t'.1$ 且 $t.2 --> t'.2$。由归纳假设，知 $R_(T_1)(t'.1)$ 和 $R_(T_2)(t'.2)$ 成立。再由 $t$ 停机可知 $t'$ 亦停机，故 $R_(T_1 times T_2)(t')$ 成立。“当”方向同理。

最后，在引理 12.1.5 的证明中，需为每条新的定型规则各增补一种情形：

- T-If。$t = "if" t_1 "then" t_2 "else" t_3$，$Gamma tack.r t_1 : "Bool"$，$Gamma tack.r t_2 : T$，$Gamma tack.r t_3 : T$，其中 $Gamma = x_1:T_1, …, x_n:T_n$。令 $sigma = [x_1 |-> v_1] dots [x_n |-> v_n]$。由归纳假设知 $R_"Bool" (sigma t_1)$、$R_T (sigma t_2)$ 与 $R_T (sigma t_3)$ 均成立。由引理 12.1.3、保持性与典范形式引理，$sigma t_1$ 必求值到 `true` 或 `false`，因此 $sigma t$ 在有限步内归约到 $sigma t_2$ 或 $sigma t_3$。由于两支都满足 $R_T$，沿求值步骤逐步反用引理 12.1.4，即得 $R_T (sigma t)$。
- T-True。$t = "true"$，$T = "Bool"$。立即成立。
- T-False。$t = "false"$，$T = "Bool"$。立即成立。
- T-Pair。$t = {t_1, t_2}$，$Gamma tack.r t_1 : T_1$，$Gamma tack.r t_2 : T_2$，$T = T_1 times T_2$。由归纳假设，对 $i = 1, 2$ 有 $R_(T_i)(sigma t_i)$。由引理 12.1.3，各 $sigma t_i$ 均可正规化，记其正规形为 $w_i$；再由引理 12.1.4 得 $R_(T_i)(w_i)$。于是 ${sigma t_1, sigma t_2} scripts(-->)^* {w_1, w_2}$ 停机，且由第一、第二投影的求值规则有 ${sigma t_1, sigma t_2}.i scripts(-->)^* w_i$，反用引理 12.1.4 即得 $R_(T_i)({sigma t_1, sigma t_2}.i)$。由定义得 $R_(T_1 times T_2)({sigma t_1, sigma t_2})$，亦即 $R_(T_1 times T_2)(sigma {t_1, t_2})$。
- T-Proj1。$t = t_(0).1$，$Gamma tack.r t_0 : T_1 times T_2$，$T = T_1$。由归纳假设与 $R_(T_1 times T_2)$ 的定义立即得证。
- T-Proj2。与 T-Proj1 对称。

*13.1.1　解*<tapl-sol-13-1-1>

#fit(55%, proofs.store-pair)

*13.1.2　解*<tapl-sol-13-1-2>　不行——此后以传给 `update` 的索引以外的任何索引调用 `lookup` 都会发散。关键在于，必须*先*取出存在 `a` 中的值，再用新函数覆盖它；否则，等到真正执行查找时，读到的便是新函数，而非原来的函数。

*13.1.3　解*<tapl-sol-13-1-3>　设语言提供一个原语 `free`，接受引用单元作为实参并释放其存储空间，使得（比方说）紧接着下一次分配引用单元时会取得同一块内存。那么以下程序会求值到卡住的项 `succ false`：

```
let r = ref 0 in
let s = r in
free r;
let t = ref true in
t := false;
succ (!s)
```

注意，别名在此起到关键作用：正是因为存在别名，我们无法通过简单地规定“只要变量 `r` 在表达式其余部分自由出现，`free r` 便不合法”来检测出非法释放。这类例子在 C 这样手动管理内存的语言中很容易模仿（我们的 `ref` 构造子对应 C 的 `malloc`，`free` 对应简化版的 C `free`）。

*13.3.1　解*<tapl-sol-13-3-1>　可以这样简单刻画垃圾回收：

+ 为模拟有限内存，取有限的位置集 $cal(L)$，并在 E-RefV 中要求新位置 $l in cal(L) without "dom"(mu)$。位置不设上限时同样可以回收垃圾，有限性仅在下面讨论内存耗尽时用到。
+ 定义存储中位置的可达性。用 $"locations"(t)$ 表示 $t$ 中提及的位置集合。若 $l' in "locations"(mu(l))$，则称存储 $mu$ 中的位置 $l'$ 从 $l$ *一步可达*；若可从 $l$ 经零步或有限多个这样的一步到达 $l'$，则称 $l'$ 从 $l$ *可达*。最后，定义 $italic("reachable")(t, mu)$ 为在存储 $mu$ 中从 $"locations"(t)$ 中各位置可达的位置集合，即从项 $t$ 可达的位置集合。
+ 用如下关系模拟垃圾回收的动作：
  $ frac(mu' = mu "限制于" italic("reachable")(t, mu), t bar.v mu scripts(-->)_("gc") t bar.v mu') quad "(E-GC)" $
  也就是说，$mu'$ 的定义域正是 $italic("reachable")(t, mu)$，且在该定义域的每个位置上均与 $mu$ 取值相同。
+ 把求值序列定义为普通求值步骤与垃圾回收步骤的穿插，即 $(--> union scripts(-->)_("gc"))^*$。注意，不能简单地将 E-GC 添入普通单步求值关系：垃圾回收只能在“最外层”进行，此时整个待求值的项都可见。例如，若允许在应用左侧求值“内部”执行垃圾回收，就可能错误地重用实际上仍在右侧出现的位置，因为单看左侧时无法发现它们仍然可达。
+ 将上述有限内存、允许回收的语义与位置不限、从不回收的普通语义进行比较。两者从同一个良构格局 $t bar.v mu$ 出发。由于回收后可以重用位置，以下比较均允许一致地重命名位置。#footnote[译注：原书第 1 点只说“取有限的位置集 $cal(L)$ 来模拟内存的有限性”；第 5 点要求说明这些改动除可能耗尽内存外不影响最终结果，并以公式陈述两条：（a）带回收的求值到达 $t' bar.v mu''$ 时，普通求值到达某个 $t' bar.v mu'$，$mu'$ 的定义域比 $mu''$ 大，两者在共同定义处一致；（b）反之，普通求值能到达的，带回收的求值也能到达（存储关系相反），除非内存耗尽。作者勘误指出：有限内存并非必需；E-RefV 应要求新位置属于 $cal(L)$；第 5 点表述有误，本意是与位置不限、从不回收的语义比较，且可能须重命名位置；保持性证明中存储定型也须随之回收。第 1、5 点及其后关于存储定型的一句据勘误改写。]
  - （a）若允许回收的求值到达 $t' bar.v mu''$，普通求值也能到达相应的项和存储：把 $mu''$ 中的位置一一映入普通存储的定义域后，两边的项相同，存储在这些位置上的内容也相同，而普通存储中可以另有已经成为垃圾的位置。
  - （b）反过来，给定普通语义中的一段求值，有限内存的语义可以逐步模拟它，并按需回收。模拟要么到达相应的结果，要么在需要分配新位置时耗尽内存——在后一种情形中，当前项可达的位置已经占满 $cal(L)$，即使立即回收也无济于事。

  另外，证明带回收语义的保持性时，回收存储还须相应地将存储定型限制到保留下来的位置。

这个简单模型忽略了真实存储的若干方面，例如存放不同种类的值通常需要不同大小的空间；它也忽略了一些较高级的语言特性，如*终结器*（附在数据结构上的代码，在运行时系统即将回收该结构时执行）和*弱指针*（不算作对数据结构的“真正引用”，因此即使仍有弱指针指向它，该结构也可被回收）。关于垃圾回收更精细的操作语义处理，见 Morrisett 等（1995）。

*13.4.1　解*<tapl-sol-13-4-1>

```
let r₁ = ref (λx:Nat.0) in
let r₂ = ref (λx:Nat.(!r₁)x) in
(r₁ := (λx:Nat.(!r₂)x); r₂);
```

*13.5.2　解*<tapl-sol-13-5-2>　取只含位置 $l$ 的存储 $mu = (l |-> lambda x:"Unit". (!l)(x))$，令 $Gamma$ 为空上下文。则对于以下两个存储定型，$mu$ 都是良类型的：

$ Sigma_1 = l:"Unit" -> "Unit" quad Sigma_2 = l:"Unit" -> ("Unit" -> "Unit") $

*13.5.8　解*<tapl-sol-13-5-8>　这个系统中有些良类型项不是强正规化的。习题 13.1.2 已给出一例，这里再举一例：

```
t₁ = λr:Ref (Unit→Unit). (r := (λx:Unit. (!r)x); (!r) unit);
t₂ = ref (λx:Unit. x);
```

把 $t_1$ 应用于 $t_2$ 便得到一个（良类型的）发散项。更一般地说，可以按如下步骤用引用定义任意递归函数（有些函数式语言的实现实际上就采用这一技巧）：

+ 分配一个引用单元，先用类型合适的虚设函数初始化：
  ```
  factref = ref (λn:Nat.0);
  ▶ factref : Ref (Nat → Nat)
  ```
+ 定义所需函数的主体，借助引用单元的内容进行递归调用：
  ```
  factbody = λn:Nat.
    if iszero n then 1 else times n ((!factref)(pred n));
  ▶ factbody : Nat → Nat
  ```
+ 通过把真正的主体存入引用单元来完成“回填”（backpatch）：`factref := factbody;`
+ 取出引用单元的内容，即可按需使用：
  ```
  fact = !factref;
  fact 5;
  ▶ 120 : Nat
  ```

*14.1.1　解*<tapl-sol-14-1-1>　为 `error` 标注预期类型会破坏类型保持性。例如，以下良类型项（其中 `error as T` 是带类型标注的异常语法）

```
(λx:Nat.x) ((λy:Bool.5) (error as Bool));
```

只需一步就会求值到非良类型项 `(λx:Nat.x) (error as Bool)`。随着求值规则将错误从发生点逐级向上传播至程序顶层，可以把它看作具有不同的类型；T-Error 规则的灵活性正允许这样做。

*14.3.1　解*<tapl-sol-14-3-1>　《The Definition of Standard ML》（Milner、Tofte、Harper 和 MacQueen，1997；Milner 和 Tofte，1991b）给出了 `exn` 类型的形式定义。相关的处理见 Harper 和 Stone（2000）。

*14.3.2　解*<tapl-sol-14-3-2>　见 Leroy 和 Pessaux（2000）。

*14.3.3　解*<tapl-sol-14-3-3>　见 Harper 等（1993）。

*15.2.1　解*<tapl-sol-15-2-1>

#fit(85%, proofs.deriv-a)

*15.2.2　解*<tapl-sol-15-2-2>　还有很多结论相同的推导。例如：

#fit(92%, proofs.deriv-b)

又如：

#fit(92%, proofs.deriv-c)

事实上，正如第二个例子所暗示的，对本演算中每一个可推导的断言，都有无穷多个定型推导。

*15.2.3　解*<tapl-sol-15-2-3>

+ 我数出六个：`{a:Top,b:Top}`、`{b:Top,a:Top}`、`{a:Top}`、`{b:Top}`、`{}` 和 `Top`。
+ 例如，取 $S_0$ 为 `{}`，$S_1$ 为 `{a:Top}`，$S_2$ 为 `{a:Top,b:Top}`，$S_3$ 为 `{a:Top,b:Top,c:Top}`，依此类推。
+ 例如，取 $T_0 = S_0 -> "Top"$，$T_1 = S_1 -> "Top"$，$T_2 = S_2 -> "Top"$，依此类推。

*15.2.4　解*<tapl-sol-15-2-4>　（1）不存在。若存在，则它必定是箭头类型或记录类型（显然不可能是 `Top`）；但记录类型不可能是任何箭头类型的子类型，反之亦然。（2）同样不存在。若真存在这样的箭头类型 $T_1 -> T_2$，其定义域类型 $T_1$ 就必须是其他每个类型 $S_1$ 的子类型，而上一问已说明这不可能。

*15.2.5　解*<tapl-sol-15-2-5>　若想保留现有的求值语义，增加这条规则并不妥当。例如，它会允许推出 `Nat × Bool <: Nat`，从而使卡住的项 `succ (5,true)` 成为良类型项，破坏进展性定理。这条规则在“强制转换语义”（§15.6）中是安全的，不过即使在那里，它也会给子类型检查算法带来一些困难。

*15.3.1　解*<tapl-sol-15-3-1>　向子类型关系加入不合理的类型对，既可能破坏保持性，也可能破坏进展性。例如，加入公理 `{x:{}} <: {x:Top→Top}` 便可对项 `({x={}}.x){}`（记作 $t$）推出 $Gamma tack.r t : "Top"$；但 $t$ 一步归约到 `{}{}`，而 `{}{}` 不可定型，违背保持性。又如，若加入公理 `{} <: Top→Top`，则项 `{}{}` *可以*定型，但它已卡住且不是值，违背进展性。

反过来，从子类型关系中去掉一些类型对实际上无害。在进展性的表述中，定型关系只出现在前提里，因此缩小子类型关系（进而缩小定型关系）只会使进展性更容易成立。至于保持性，人们尤其可能担心删去传递规则 S-Trans 会出问题；直观地说，它之所以不会造成麻烦，是因为这条规则在系统中其实并非必不可少——通过 subsumption 规则 T-Sub 就能恢复传递性。例如，我们总可以把下面的推导

#fit(48%, proofs.deriv-d)

改写成

#fit(52%, proofs.deriv-e)

*15.3.2　解*<tapl-sol-15-3-2>

+ 对子类型推导作归纳。检查图 15-1 和图 15-3 的子类型规则可知，$S "<:" T_1 -> T_2$ 的推导末条必为 S-Refl、S-Trans 或 S-Arrow。若是 S-Refl，结论显然，因为此时 $S = T_1 -> T_2$，由自反性即可推出 $T_1 "<:" T_1$ 和 $T_2 "<:" T_2$。若是 S-Trans，则对某个类型 $U$，有两个子推导分别以 $S "<:" U$ 和 $U "<:" T_1 -> T_2$ 为结论。对第二个子推导应用归纳假设，得 $U = U_1 -> U_2$，其中 $T_1 "<:" U_1$ 且 $U_2 "<:" T_2$。既然 $U$ 是箭头类型，便能对第一个子推导应用归纳假设，得到 $S = S_1 -> S_2$，其中 $U_1 "<:" S_1$ 且 $S_2 "<:" U_2$。最后两次应用 S-Trans 将所得事实合并，分别由 $T_1 "<:" U_1$ 与 $U_1 "<:" S_1$ 得到 $T_1 "<:" S_1$，由 $S_2 "<:" U_2$ 与 $U_2 "<:" T_2$ 得到 $S_2 "<:" T_2$。若末条规则为 S-Arrow，则 $S$ 已具有所需形式，其直接子推导正是关于 $S$ 各分量所需的事实。
+ 对子类型推导作归纳。同样，检查子类型规则可知，$S "<:" {l_1:T_1, …, l_n:T_n}$ 的推导末条必为 S-Refl、S-Trans、S-RcdWidth、S-RcdDepth 或 S-RcdPerm。S-Refl 情形平凡，后三条记录规则的情形亦立即得证。若为 S-Trans，则对某个类型 $U$ 有两个子推导，结论分别为 $S "<:" U$ 和 $U "<:" {l_1:T_1, …, l_n:T_n}$。对第二个子推导应用归纳假设可知，$U$ 形如 ${u_1:U_1, …, u_o:U_o}$，满足 ${l_1, …, l_n} subset.eq {u_1, …, u_o}$，且每逢 $l_i = u_a$ 均有 $U_a "<:" T_i$。既然 $U$ 是记录类型，便能对第一个子推导应用归纳假设，得 $S = {k_1:S_1, …, k_m:S_m}$，满足 ${u_1, …, u_o} subset.eq {k_1, …, k_m}$，且每逢 $u_a = k_j$ 均有 $S_j "<:" U_a$。合并这些事实，由集合包含的传递性得 ${l_1, …, l_n} subset.eq {k_1, …, k_m}$；又对每一对 $l_i = k_j$，因 $l_i$ 必亦出现于 $U$ 中（即存在某个 $a$ 使 $l_i = u_a$），由 $S_j "<:" U_a$ 与 $U_a "<:" T_i$，应用 S-Trans 即得 $S_j "<:" T_i$。（这里元变量名起得实在有些别扭，只怪拉丁字母不够用。）

*15.3.6　解*<tapl-sol-15-3-6>　两部分均对定型推导作归纳，这里只给出第一部分的论证。检查定型规则可知，$tack.r v : T_1 -> T_2$ 的推导末条必为 T-Abs 或 T-Sub。若是 T-Abs，由规则的前提立即得证。现设末条规则为 T-Sub，由其前提有 $tack.r v : S$ 且 $S "<:" T_1 -> T_2$。由反演引理（15.3.2），$S$ 必形如 $S_1 -> S_2$；再由归纳假设即得结论。

*16.1.2　解*<tapl-sol-16-1-2>　（1）直接对 $S$ 的结构作归纳即可。

（2）由（1）可先消去所有 S-Refl。再对所得推导作归纳，将每个直接子推导替换为既不用 S-Refl 也不用 S-Trans 的推导。若末条规则是 S-Top、S-Arrow 或 S-Rcd，保留末条规则即可。若末条规则是 S-Trans，则归纳假设给出了 $S "<:" U$ 和 $U "<:" T$ 的两棵推导，二者均不再使用这两条规则；现在只须将它们合成为同样不使用这两条规则的 $S "<:" T$ 的推导。#footnote[译注：原书的做法是：先由（1）取无自反的推导，再对其*大小*（而非结构）作归纳，因为箭头和记录情形要对新构造出来、并非原推导子推导的推导应用归纳假设；末条规则为 S-Trans 时，按两棵子推导的末条规则分情形。这里改为对推导作归纳，并把最后的合成单独写成对中间类型 $U$ 的大小的归纳，以说明每次递归所依据的量确实严格变小。]

对中间类型 $U$ 的大小作归纳，考察两棵推导的末条规则：

- 若右边以 S-Top 收尾，则 $T = "Top"$，用 S-Top 即得 $S "<:" "Top"$。若左边以 S-Top 收尾，则 $U = "Top"$，右边也只能以 S-Top 收尾（从而 $T = "Top"$，同样由 S-Top 即得结论）。
- 若两边均以 S-Arrow 收尾，则 $S = S_1 -> S_2$，$U = U_1 -> U_2$，$T = T_1 -> T_2$。在参数类型一侧，按 $T_1 "<:" U_1$、$U_1 "<:" S_1$ 的次序合成，得 $T_1 "<:" S_1$；在结果类型一侧，由 $S_2 "<:" U_2$、$U_2 "<:" T_2$ 合成得 $S_2 "<:" T_2$。两次合成的中间类型分别为 $U_1$ 和 $U_2$，均严格小于 $U$，故可应用归纳假设。最后用 S-Arrow 即得 $S "<:" T$。
- 若两边均以 S-Rcd 收尾，则 $T$ 的每个标签也都在 $U$ 和 $S$ 中出现。对每个这样的标签，以它在 $U$ 中的字段类型为中间类型，按归纳假设合成相应的字段推导，再用一次 S-Rcd 即可。
- S-Arrow 与 S-Rcd 一左一右的情形不可能发生，因为它们对 $U$ 的最外层形式提出了互不相容的要求。

*16.1.3　解*<tapl-sol-16-1-3>　加入 `Bool` 时，引理 16.1.2 的第一部分应略作修改：“对每个类型 $S$，均可在仅对类型 `Bool` 使用 S-Refl 的前提下推出 $S "<:" S$。”另一种做法是把 `Bool <: Bool` 作为规则加入子类型定义，再证明在扩充后的系统中可以去掉 S-Refl。

*16.2.5　解*<tapl-sol-16-2-5>　对声明式定型推导作归纳，按推导末条规则分类讨论：

- T-Var。$t = x$，$Gamma(x) = T$。由 TA-Var 立即成立。
- T-Abs。$t = lambda x:T_1. t_2$，$Gamma, x:T_1 tack.r t_2 : T_2$，$T = T_1 -> T_2$。由归纳假设，存在 $S_2 "<:" T_2$ 使 $Gamma, x:T_1 "⊢▶" t_2 : S_2$。由 TA-Abs 得 $Gamma "⊢▶" t : T_1 -> S_2$，再由 S-Arrow 得 $T_1 -> S_2 "<:" T_1 -> T_2$，证毕。
- T-App。$t = t_1 thin t_2$，$Gamma tack.r t_1 : T_(11) -> T_(12)$，$Gamma tack.r t_2 : T_(11)$，$T = T_(12)$。由归纳假设，存在 $S_1 "<:" T_(11) -> T_(12)$ 使 $Gamma "⊢▶" t_1 : S_1$，且存在 $S_2 "<:" T_(11)$ 使 $Gamma "⊢▶" t_2 : S_2$。由子类型反演引理（15.3.2），$S_1$ 必形如 $S_(11) -> S_(12)$，其中 $T_(11) "<:" S_(11)$ 且 $S_(12) "<:" T_(12)$。由传递性得 $S_2 "<:" S_(11)$，再由算法式子类型的完备性（命题 16.1.5）得 $"⊢▶" S_2 "<:" S_(11)$。于是由 TA-App 得 $Gamma "⊢▶" t_1 thin t_2 : S_(12)$，而已知 $S_(12) "<:" T_(12)$，证毕。
- T-Rcd。$t = {l_1 = t_1, …, l_n = t_n}$，对每个 $i$ 有 $Gamma tack.r t_i : T_i$，且 $T = {l_1:T_1, …, l_n:T_n}$。结论直接得出。
- T-Proj。$t = t_1.l_j$，$Gamma tack.r t_1 : {l_1:T_1, …, l_n:T_n}$，$T = T_j$。与 T-App 情形类似。
- T-Sub。$Gamma tack.r t : S$ 且 $S "<:" T$。由归纳假设与子类型的传递性即得。

*16.2.6　解*<tapl-sol-16-2-6>　在声明式规则下，项 `λx:{a:Nat}.x` 同时具有 `{a:Nat}→{a:Nat}` 和 `{a:Nat}→Top` 两种类型。但去掉 S-Arrow 后，这两个类型便不可比，且不存在同时位于二者之下的类型。

*16.3.2　解*<tapl-sol-16-3-2>　先给出两个相互递归的算法，下面将证明，它们分别计算类型 $S, T$ 的 join $J$ 与 meet $M$。第二个算法也可能报告失败，表明 $S$ 与 $T$ 没有 meet。

#block(inset: 7pt, stroke: .4pt)[
*计算 $S or T$*
+ 若 $S = T = "Bool"$，返回 `Bool`。
+ 若 $S = S_1 -> S_2$，$T = T_1 -> T_2$，且 $S_1 and T_1 = M_1$、$S_2 or T_2 = J_2$，返回 $M_1 -> J_2$。
+ 若 $S = {k_1:S_1, …, k_m:S_m}$，$T = {l_1:T_1, …, l_n:T_n}$，则取两者标签的交集，记为 $j_1, …, j_q$；对每个 $j_l = k_j = l_i$ 计算 $J_l = S_j or T_i$，返回 ${j_1:J_1, …, j_q:J_q}$。
+ 其他情况返回 `Top`。
]

#block(inset: 7pt, stroke: .4pt)[
*计算 $S and T$*
+ 若 $T = "Top"$，返回 $S$。
+ 若 $S = "Top"$，返回 $T$。
+ 若 $S = T = "Bool"$，返回 `Bool`。
+ 若 $S = S_1 -> S_2$，$T = T_1 -> T_2$，且 $S_1 or T_1 = J_1$、$S_2 and T_2 = M_2$，返回 $J_1 -> M_2$。
+ 若 $S = {k_1:S_1, …, k_m:S_m}$，$T = {l_1:T_1, …, l_n:T_n}$，则取两者标签的并集，记为 $m_1, …, m_q$：每逢 $m_l = k_j = l_i$，取 $M_l = S_j and T_i$；若 $m_l = k_j$ 仅出现于 $S$，取 $M_l = S_j$；若 $m_l = l_i$ 仅出现于 $T$，取 $M_l = T_i$。返回 ${m_1:M_1, …, m_q:M_q}$。
+ 其他情况失败。
]

在第一个算法的箭头分支中，对第二个算法的调用可能失败；此时落入最后一种情形，返回 `Top`。例如 `(Bool→Top) ∨ ({}→Top) = Top`。

由于每次递归调用中 $S$ 与 $T$ 的总大小都严格减小，容易验证 $or$ 与 $and$ 都是全函数（永不发散）。此外，当两个输入有共同下界时，计算 meet 的算法决不会失败：

*引理 A.10*　若 $L "<:" S$ 且 $L "<:" T$，则对某个 $M$ 有 $S and T = M$。□

*证明*　对 $S$（或等价地对 $T$）的大小作归纳，按 $S, T$ 的形状分类。若其中之一为 `Top`，则定义的前两种情形之一适用，结果分别为 $T$ 或 $S$。两者形状不同且均非 `Top` 的情形不可能发生，否则子类型反演引理（15.3.2）会对 $L$ 的形状提出自相矛盾的要求（例如 $S$ 是箭头则 $L$ 须为箭头，而 $T$ 是记录则 $L$ 又须为记录）。#footnote[严格地说，引理 15.3.2 未处理 `Bool`。对 `Bool` 补充的情形只需说明，它唯一的子类型是它自身。]因此只剩三种情形。

若 $S, T$ 均为 `Bool`，则适用定义的第三种情形，立即得证。

若 $S = S_1 -> S_2$ 且 $T = T_1 -> T_2$，由 join 算法的全函数性质知第一次递归调用返回某个类型 $J_1$。由反演引理，$L$ 必形如 $L_1 -> L_2$，其中 $L_2 "<:" S_2$ 且 $L_2 "<:" T_2$。于是 $L_2$ 是 $S_2, T_2$ 的公共下界，由归纳假设知计算 $S_2 and T_2$ 不会失败，而会返回某个类型 $M_2$。从而 $S and T = J_1 -> M_2$。

最后，若 $S, T$ 均为上述记录类型，反演引理表明 $L$ 必为记录类型，其标签集包含 $S, T$ 两个标签集的并集。对二者共有的每个标签，反演引理还表明 $L$ 中相应字段的类型是 $S, T$ 相应字段类型的公共子类型，从而对共有标签上的字段类型求 meet 时，每次递归调用都会成功。□

下面验证这两个定义确实计算 join 与 meet。命题 A.11 证明所得的 join 是 $S, T$ 的上界、所得的 meet 是它们的下界；命题 A.12 证明所得的 join 小于等于任一公共上界、所得的 meet 大于等于任一公共下界。

*命题 A.11*

+ 若 $S or T = J$，则 $S "<:" J$ 且 $T "<:" J$。
+ 若 $S and T = M$，则 $M "<:" S$ 且 $M "<:" T$。□

*证明*　对 $S and T = M$ 或 $S or T = J$ 的“推导”大小直接作归纳，即对计算 $M$ 或 $J$ 时调用两个递归定义的次数作归纳。□

*命题 A.12*

+ 若 $S or T = J$，且对某个 $U$ 有 $S "<:" U$ 且 $T "<:" U$，则 $J "<:" U$。
+ 若 $S and T = M$，且对某个 $L$ 有 $L "<:" S$ 且 $L "<:" T$，则 $L "<:" M$。□

*证明*　对 $S, T$ 的大小作归纳，一并证明两点（其实几乎任选什么量作归纳都可行）。给定 $S, T$，依次考察两个断言。

第（1）点按 $U$ 的形式分类讨论。若 $U = "Top"$，则无论 $J$ 为何均有 $J "<:" "Top"$，立即得证。若 $U = "Bool"$，则由反演引理（15.3.2）知 $S, T$ 亦均为 `Bool`，故 $J = "Bool"$，亦得证。其余情形较有意思。

若 $U = U_1 -> U_2$，则由反演引理，$S = S_1 -> S_2$、$T = T_1 -> T_2$，且 $U_1 "<:" S_1$、$U_1 "<:" T_1$、$S_2 "<:" U_2$、$T_2 "<:" U_2$。由归纳假设，$S_1, T_1$ 的 meet $M_1$ 位于 $U_1$ 之上，$S_2, T_2$ 的 join $J_2$ 位于 $U_2$ 之下。由 S-Arrow 即得 $M_1 -> J_2 "<:" U_1 -> U_2$。

若 $U$ 是记录类型，则由反演引理，$S, T$ 亦均为记录类型，其标签集均包含 $U$ 的标签集，且 $U$ 的每个字段类型都是 $S, T$ 中相应字段类型的超类型。因此 $S, T$ 的 join 至少包含 $U$ 的所有标签，且由归纳假设，join 中这些标签对应的字段类型均为 $U$ 中相应字段类型的子类型。由 S-Rcd 得 $J "<:" U$。

第（2）点再次按 $S, T$ 的形式分类讨论。若其中之一为 `Top`，则 meet 为另一者，立即得证。两者形状不同且均非 `Top` 的情形不可能发生，理由同引理 A.10。若二者均为 `Bool`，亦立即得证。剩下较有意思的是二者同为箭头类型或同为记录类型的情形。

若 $S = S_1 -> S_2$ 且 $T = T_1 -> T_2$，反演引理要求 $L = L_1 -> L_2$，其中 $S_1 "<:" L_1$、$T_1 "<:" L_1$、$L_2 "<:" S_2$、$L_2 "<:" T_2$。由归纳假设，$S_1, T_1$ 的 join $J_1$ 位于 $L_1$ 之下，$S_2, T_2$ 的 meet $M_2$ 位于 $L_2$ 之上。由 S-Arrow 得 $L_1 -> L_2 "<:" J_1 -> M_2$。

若 $S, T$ 均为记录类型，则由反演引理，$L$ 亦为记录类型，且至少包含 $S, T$ 的所有标签，对应字段处于子类型关系。对 $S, T$ 的 meet $M$ 中的每个标签 $m_l$，分三种情形讨论：若 $m_l$ 在 $S, T$ 中均有出现，则它在 $M$ 中的类型是两相应字段类型的 meet，由归纳假设知 $L$ 中相应字段的类型是该 meet 的子类型；若 $m_l$ 仅在 $S$ 中出现，则 $M$ 中相应类型与 $S$ 中相同，而已知 $L$ 中的相应类型更小；仅在 $T$ 中出现的情形同理。□

*16.3.3　解*<tapl-sol-16-3-3>　这个项的最小类型是 `Top`，即 `Bool` 和 `{}` 的 join。然而该项竟然可定型，恐怕应当视作语言的一个缺点。很难想象程序员真的打算写这种表达式——毕竟无法对 `Top` 型的值执行任何操作，最初又何必计算它呢！对此有两种应对方式：一是干脆去掉 `Top`，使 join 成为部分运算；二是保留 `Top`，但让类型检查器每当遇到最小类型为 `Top` 的项时便发出警告。

*16.3.4　解*<tapl-sol-16-3-4>　处理 `Ref` 类型很直接：只需给计算 meet 与 join 的算法各增补一条分支——若 $S = "Ref"(S_1)$、$T = "Ref"(T_1)$、$S_1 "<:" T_1$ 且 $T_1 "<:" S_1$，则 $S or T$ 与 $S and T$ 均取 $"Ref"(T_1)$。

然而，若用 `Source` 和 `Sink` 构造子细化 `Ref`，就会遇到大麻烦：子类型关系不再具有 join（或 meet）！例如，`Ref{a:Nat,b:Bool}` 与 `Ref{a:Nat}` 都是 `Source{a:Nat}` 和 `Sink{a:Nat,b:Bool}` 的子类型，但无法在这两个上界之下选出原先两个引用类型的最小公共上界。#footnote[译注：原书此句作“但这两个类型没有公共下界”（these types have no common lower bound），与例子对不上：两个 `Ref` 类型正是 `Source{a:Nat}` 与 `Sink{a:Nat,b:Bool}` 的公共下界。例子要说明的是两个 `Ref` 类型的公共上界中没有最小者，因而不存在 join，这里按此改写。]

应对这一困难有多种办法。最简单的也许是在系统中只加入 `Source` 或只加入 `Sink`，而非两者兼备。对许多应用领域而言，这已足够：例如 §18.12 中改进的类实现只需 `Source`；反过来，在带通道类型的并发语言（§15.5）中，我们也许更愿意只要 `Sink`，因为这样就能定义一个服务器进程，仅向外传递访问通道上的“发送能力”（接收能力只为服务器进程本身所需）。

仅有 `Source` 类型时，按如下方式细化 join 算法后，它仍是完备的（仍需保留上面的 `Ref` 分支并置于其前，同时对 meet 算法作相应的修改）。下列四种情形中，只要 $S_1 or T_1 = J_1$，均返回 $"Source"(J_1)$：

```
S = Ref(S₁)      T = Ref(T₁)
S = Source(S₁)   T = Source(T₁)
S = Ref(S₁)      T = Source(T₁)
S = Source(S₁)   T = Ref(T₁)
```

另一种方案由 Hennessy 和 Riely（1998）提出：细化 `Ref` 类型构造子，使其由一个参数变为两个。`Ref S T` 的元素是可以*写入* $S$ 型元素并*读出* $T$ 型元素的引用单元。新的 `Ref` 对第一个参数逆变，对第二个参数协变。此时便可将 `Sink S` 定义为 `Ref S Top` 的缩写，将 `Source T` 定义为 `Ref Bot T`。

*16.4.1　解*<tapl-sol-16-4-1>　需要，可增加以下规则：

$ frac(Gamma "⊢▶" t_1:T_1 quad T_1="Bot" quad Gamma "⊢▶" t_2:T_2 quad Gamma "⊢▶" t_3:T_3 quad T_2 or T_3=T,
Gamma "⊢▶" "if" t_1 "then" t_2 "else" t_3:T) quad "(TA-If)" $

下面这条备选规则很诱人，而且也是安全的（因为 `Bot` 是空类型，求值 $t_1$ 永远不会产生正常结果）：

$ frac(Gamma "⊢▶" t_1:T_1 quad T_1="Bot" quad Gamma "⊢▶" t_2:T_2 quad Gamma "⊢▶" t_3:T_3,
Gamma "⊢▶" "if" t_1 "then" t_2 "else" t_3:"Bot") quad "(TA-If)" $

但它会为某些项指派声明式定型规则无法指派的类型；选用它就会破坏定理 16.2.4。

*17.3.1　解*<tapl-sol-17-3-1>　将命题 16.3.2 解答中的算法转录为代码即可。

```ocaml
let rec join tyS tyT =
  match (tyS,tyT) with
    (TyArr(tyS1,tyS2),TyArr(tyT1,tyT2)) ->
      (try TyArr(meet tyS1 tyT1, join tyS2 tyT2)
        with Not_found -> TyTop)
  | (TyBool,TyBool) ->
      TyBool
  | (TyRecord(fS), TyRecord(fT)) ->
      let labelsS = List.map (fun (li,_) -> li) fS in
      let labelsT = List.map (fun (li,_) -> li) fT in
      let commonLabels =
        List.find_all (fun l -> List.mem l labelsT) labelsS in
      let commonFields =
        List.map (fun li ->
                    let tySi = List.assoc li fS in
                    let tyTi = List.assoc li fT in
                    (li, join tySi tyTi))
                 commonLabels in
      TyRecord(commonFields)
  | _ ->
      TyTop
and meet tyS tyT =
  match (tyS,tyT) with
    (_, TyTop) -> tyS
  | (TyTop, _) -> tyT
  | (TyArr(tyS1,tyS2),TyArr(tyT1,tyT2)) ->
      TyArr(join tyS1 tyT1, meet tyS2 tyT2)
  | (TyBool,TyBool) ->
      TyBool
  | (TyRecord(fS), TyRecord(fT)) ->
      let labelsS = List.map (fun (li,_) -> li) fS in
      let labelsT = List.map (fun (li,_) -> li) fT in
      let allLabels =
        List.append
          labelsS
          (List.find_all
            (fun l -> not (List.mem l labelsS)) labelsT) in
      let allFields =
        List.map (fun li ->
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
  | _ ->
      raise Not_found
let rec typeof ctx t =
  match t with
    ...
  | TmTrue(fi) ->
      TyBool
  | TmFalse(fi) ->
      TyBool
  | TmIf(fi,t1,t2,t3) ->
      if subtype (typeof ctx t1) TyBool then
        join (typeof ctx t2) (typeof ctx t3)
      else error fi "guard of conditional not a boolean"
```

*17.3.2　解*<tapl-sol-17-3-2>　见 `rcdsubbot` 实现。#footnote[译注：原书误印为 `rcssubbot`。]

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

*18.13.1　解*<tapl-sol-18-13-1>　检验对象同一性的一种方法是使用引用单元。扩充对象的内部表示，添加类型为 `Ref Nat` 的实例变量 `id`：

```
IdCounterRep = {x: Ref Nat, id: Ref (Ref Nat)};
```

再加一个直接返回 `id` 字段的 `id` 方法：

```
IdCounter = {get:Unit→Nat, inc:Unit→Unit, id:Unit→(Ref Nat)};
idCounterClass =
  λr:IdCounterRep.
    {get = λ_:Unit. !(r.x),
     inc = λ_:Unit. r.x:=succ(!(r.x)),
     id = λ_:Unit. !(r.id)};
```

现在，`sameObject` 函数接受两个带有 `id` 方法的对象，检查这两个方法返回的引用是否相同：

```
sameObject =
  λa:{id:Unit→(Ref Nat)}. λb:{id:Unit→(Ref Nat)}.
    ((b.id unit) := 1;
     (a.id unit) := 0;
     iszero (!(b.id unit)));
```

这里的诀窍是利用别名来检验两个引用单元是否相同：先确保第二个单元非零，再向第一个写入零，最后检查第二个是否也变成了零。

*19.4.1　解*<tapl-sol-19-4-1>　每个类声明都必须包含 `extends` 子句，而这些子句不允许成环，因此从任一类出发，`extends` 链最终必定以 `Object` 结束。

*19.4.2　解*<tapl-sol-19-4-2>　一个明显的改进是将类型转换的三条定型规则合并为一条：
$ frac(Gamma tack.r t_0:D, Gamma tack.r (C)t_0:C) quad "(T-Cast)" $
并舍去 stupid cast 这一概念。另一项改进是省去构造器，反正它们本来也不做任何事。

*19.4.6　解*<tapl-sol-19-4-6>

+ 为 FJ 形式化定义接口是例行工作。
+ 假设声明如下接口：
  ```java
  interface A {}
  interface B {}
  interface C extends A,B {}
  interface D extends A,B {}
  ```
  那么 `C` 和 `D` 同时以 `A` 和 `B` 为公共上界，却不存在最小上界（即没有 join）。
+ Java 没有采用条件表达式的标准算法式规则
  $ frac(Gamma tack.r t_1:"boolean" quad Gamma tack.r t_2:E_2 quad Gamma tack.r t_3:E_3, Gamma tack.r t_1 thin ? thin t_2 : t_3 : E_2 or E_3) $
  而是使用以下受限规则：#footnote[译注：原书这两条规则的子类型前提写作 $Gamma tack.r E_2 "<:" E_3$ 与 $Gamma tack.r E_3 "<:" E_2$，不过图 19-1 中 FJ 的子类型判断本身不带上下文（写作 $C "<:" D$）。]
  $ frac(Gamma tack.r t_1:"boolean" quad Gamma tack.r t_2:E_2 quad Gamma tack.r t_3:E_3 quad Gamma tack.r E_2 "<:" E_3, Gamma tack.r t_1 thin ? thin t_2 : t_3 : E_3) $
  $ frac(Gamma tack.r t_1:"boolean" quad Gamma tack.r t_2:E_2 quad Gamma tack.r t_3:E_3 quad Gamma tack.r E_3 "<:" E_2, Gamma tack.r t_1 thin ? thin t_2 : t_3 : E_2) $
  从直觉上看，这些规则是可靠的，但它们与 FJ 所采用的小步操作语义配合不佳——类型保持性实际上并不成立！（不难构造出展示这一点的反例。）

*19.4.7　解*<tapl-sol-19-4-7>　出人意料的是，处理 `super` 比处理 `self` 更难，因为必须有办法记住“当前正在执行的方法体”来自哪个类。至少有以下两种做法：

+ 给项添加标注，指明 `super` 引用应当到何处查找。
+ 增加一个预处理步骤来改写整个类表，把对 `super` 的引用转换为对 `this` 的引用，并采用“改编”后的方法名以标明它们来自哪个类。

*19.5.1　解*<tapl-sol-19-5-1>　在给出主要证明之前，先建立几个必要的引理。和以往一样，关键引理（A.14）联系起定型与代换。

*引理 A.13*　若 $"mtype"(m, D) = overline(C) -> C_0$，则对一切 $C "<:" D$，均有 $"mtype"(m, C) = overline(C) -> C_0$。□

*证明*　直接对 $C "<:" D$ 的推导作归纳。注意，无论 $m$ 是否定义在 $"CT"(C)$ 中，若 $"CT"(C) = "class" C "extends" E {…}$ 且超类 $E$ 已有方法 $m$，则继承规则与方法覆盖检查保证 $"mtype"(m, C)$ 与 $"mtype"(m, E)$ 相同。#footnote[译注：原书只说 $"mtype"(m, C)$ 应与 $"mtype"(m, E)$ 相同；“超类 $E$ 已有方法 $m$”这一条件及所依据的理由为译者所加。]□

*引理 A.14（项代换保持定型）*　若 $Gamma, overline(x):overline(B) tack.r t : D$，且 $Gamma tack.r overline(s) : overline(A)$，其中 $overline(A) "<:" overline(B)$，则存在 $C "<:" D$ 使 $Gamma tack.r [overline(x) |-> overline(s)]t : C$。□

*证明*　对 $Gamma, overline(x):overline(B) tack.r t : D$ 的推导作归纳。其直觉与带子类型的 λ 演算完全相同，细节自然略有出入；最有意思的是最后两种情形。以下用 $sigma$ 简记同时代换 $[overline(x) |-> overline(s)]$。

- T-Var。$t = x$，上下文中有 $x:D$。若 $x in.not overline(x)$，则 $sigma x = x$，结论显然。若 $x = x_i$ 且 $D = B_i$，则 $sigma x = s_i$，取 $C = A_i$ 即可。
- T-Field。$t = t_0.f_i$，在扩充上下文中 $t_0 : D_0$，$"fields"(D_0) = overline(C) thin overline(f)$，$D = C_i$。由归纳假设，存在 $C_0 "<:" D_0$ 使 $Gamma tack.r sigma t_0 : C_0$。容易验证，对某些字段 $overline(D) thin overline(g)$ 有 $"fields"(C_0) = ("fields"(D_0), overline(D) thin overline(g))$。由 T-Field 得 $Gamma tack.r (sigma t_0).f_i : C_i$。
- T-Invk。$t = t_0.m(overline(t))$，在扩充上下文中 $t_0 : D_0$、$overline(t) : overline(D)$，且 $"mtype"(m, D_0) = overline(E) -> D$，$overline(D) "<:" overline(E)$。由归纳假设，存在 $C_0, overline(C)$ 使 $Gamma tack.r sigma t_0 : C_0$、$C_0 "<:" D_0$，以及 $Gamma tack.r sigma overline(t) : overline(C)$、$overline(C) "<:" overline(D)$。由引理 A.13 得 $"mtype"(m, C_0) = overline(E) -> D$，再由传递性得 $overline(C) "<:" overline(E)$。故由 T-Invk 得 $Gamma tack.r (sigma t_0).m(sigma overline(t)) : D$。
- T-New。$t = "new" D(overline(t))$，$"fields"(D) = overline(D) thin overline(f)$，在扩充上下文中 $overline(t) : overline(C)$，且 $overline(C) "<:" overline(D)$。由归纳假设，存在 $overline(E) "<:" overline(C)$ 使 $Gamma tack.r sigma overline(t) : overline(E)$。由传递性得 $overline(E) "<:" overline(D)$，故由 T-New 得 $Gamma tack.r "new" D(sigma overline(t)) : D$。
- T-UCast。$t = (D)t_0$，在扩充上下文中 $t_0 : C$，$C "<:" D$。由归纳假设，存在 $E "<:" C$ 使 $Gamma tack.r sigma t_0 : E$。由传递性得 $E "<:" D$，应用 T-UCast 得 $Gamma tack.r (D)(sigma t_0) : D$。
- T-DCast。$t = (D)t_0$，在扩充上下文中 $t_0 : C$，$D "<:" C$ 且 $D != C$。同前，存在 $E "<:" C$ 使 $Gamma tack.r sigma t_0 : E$。若 $E "<:" D$ 或 $D "<:" E$，则分别由 T-UCast 或 T-DCast 得 $Gamma tack.r (D)(sigma t_0) : D$；若 $D, E$ 不可比，则由 T-SCast 得出相同结论，附带一个 `stupid warning`。
- T-SCast。$t = (D)t_0$，在扩充上下文中 $t_0 : C$，$D$ 与 $C$ 不可比。由归纳假设，存在 $E "<:" C$ 使 $Gamma tack.r sigma t_0 : E$。这意味着 $D$ 与 $E$ 同样不可比：若 $E "<:" D$，因 FJ 中每个类至多只有一个直接超类，结合 $E "<:" C$ 必推出 $C$ 与 $D$ 可比；若 $D "<:" E$，由传递性又得 $D "<:" C$，均与前提矛盾。#footnote[译注：原书只论证了 $E "<:" D$ 不成立（理由是 FJ 中每个类只有一个超类，若 $E "<:" C$ 且 $E "<:" D$，则 $C$、$D$ 可比）；$D "<:" E$ 不成立的一半为译者补出。]因此由 T-SCast 得 $Gamma tack.r (D)(sigma t_0) : D$，附带一个 `stupid warning`。□

*引理 A.15（弱化）*　若 $Gamma tack.r t : C$ 且 $x in.not "dom"(Gamma)$，则 $Gamma, x:D tack.r t : C$。#footnote[译注：原书没有前提 $x in.not "dom"(Gamma)$，为译者所加。]□

*证明*　直接归纳。□

*引理 A.16*　若 $"mtype"(m, C_0) = overline(D) -> D$ 且 $"mbody"(m, C_0) = (overline(x), t)$，则存在 $D_0$ 与 $C "<:" D$，使 $C_0 "<:" D_0$ 且 $overline(x):overline(D), "this":D_0 tack.r t : C$。□

*证明*　对 $"mbody"(m, C_0)$ 的推导作归纳。基本情形（$m$ 定义在 $C_0$ 中）很容易，因为 $m$ 定义在 $"CT"(C_0)$ 中，由类表良构可知必已通过图 19-4 的方法定型规则（T-Method）推导出 $overline(x):overline(D), "this":C_0 tack.r t : C$。归纳步亦很直接。□

现在可以证明类型安全定理了。

*定理 19.5.1 的证明*　对 $t --> t'$ 的推导作归纳，按末条规则分类讨论。请留意倒数第二个子情形 T-DCast 如何产生 `stupid warning`。

- E-ProjNew。$t = ("new" C_0(overline(v))).f_i$，$t' = v_i$，$"fields"(C_0) = overline(D) thin overline(f)$。由 $t$ 的形状可见，$Gamma tack.r t : C$ 的推导末条必为 T-Field，前提是对某个 $D_0$ 有 $Gamma tack.r "new" C_0(overline(v)) : D_0$，且 $C = D_i$。类似地，后一推导必以 T-New 收尾，前提是 $Gamma tack.r overline(v) : overline(C)$ 且 $overline(C) "<:" overline(D)$，并有 $D_0 = C_0$。特别地，$Gamma tack.r v_i : C_i$ 且 $C_i "<:" D_i$，即得结论。
- E-InvkNew。$t = ("new" C_0(overline(v))).m(overline(u))$，$t' = [overline(x) |-> overline(u), "this" |-> "new" C_0(overline(v))]t_0$，$"mbody"(m, C_0) = (overline(x), t_0)$。$Gamma tack.r t : C$ 的推导末两条规则必为 T-Invk 与 T-New，其前提给出 $Gamma tack.r "new" C_0(overline(v)) : C_0$、$Gamma tack.r overline(u) : overline(C)$、$overline(C) "<:" overline(D)$ 与 $"mtype"(m, C_0) = overline(D) -> C$。由引理 A.16，存在 $D_0, B$ 使 $overline(x):overline(D), "this":D_0 tack.r t_0 : B$，其中 $C_0 "<:" D_0$ 且 $B "<:" C$。由引理 A.15，可向上下文加入 $Gamma$ 而不改变类型。再由引理 A.14，存在 $E "<:" B$ 使 $Gamma tack.r t' : E$。传递性给出 $E "<:" C$，取 $C' = E$ 即得证。
- E-CastNew。$t = (D)("new" C_0(overline(v)))$，$C_0 "<:" D$，$t' = "new" C_0(overline(v))$。$Gamma tack.r t : C$ 的推导必以 T-UCast 收尾，否则 T-SCast 或 T-DCast 的前提均与 $C_0 "<:" D$ 矛盾。T-UCast 的前提给出 $Gamma tack.r "new" C_0(overline(v)) : C_0$ 以及 $D = C$，而已知 $C_0 "<:" D$，结论成立。

同余规则的情形都很容易，只展示一种：

- E-Cast。$t = (D)t_0$，$t' = (D)t'_0$，$t_0 --> t'_0$。按最后使用的定型规则分三种情形：
  - T-UCast。$Gamma tack.r t_0 : C_0$，$C_0 "<:" D$，$D = C$。由归纳假设，存在 $C'_0 "<:" C_0$ 使 $Gamma tack.r t'_0 : C'_0$。传递性给出 $C'_0 "<:" C$，由 T-UCast 得 $Gamma tack.r (C)t'_0 : C$，不增加 `stupid warning`。
  - T-DCast。$Gamma tack.r t_0 : C_0$，$D "<:" C_0$，$D != C_0$，$D = C$。由归纳假设，可给 $t'_0$ 指派类型 $C'_0 "<:" C_0$。若 $C'_0 "<:" C$ 或 $C "<:" C'_0$，则分别由 T-UCast 或 T-DCast 得 $Gamma tack.r (C)t'_0 : C$，不增加 `stupid warning`；若二者不可比，则由 T-SCast 得出同一结论，同时产生一个 `stupid warning`。
  - T-SCast。$Gamma tack.r t_0 : C_0$，$D$ 与 $C_0$ 不可比，且 $D = C$。由归纳假设，可给 $t'_0$ 指派类型 $C'_0 "<:" C_0$。于是 $C'_0$ 与 $C$ 同样不可比，故由 T-SCast 得 $Gamma tack.r (C)t'_0 : C$，附带一个 `stupid warning`。□

*20.1.1　解*<tapl-sol-20-1-1>

```
Tree = μX. <leaf:Unit, node:{Nat,X,X}>;
leaf = <leaf=unit> as Tree;
▶ leaf : Tree
node = λn:Nat. λt1:Tree. λt2:Tree. <node={n,t1,t2}> as Tree;
▶ node : Nat → Tree → Tree → Tree
isleaf = λl:Tree. case l of <leaf=u> ⇒ true | <node=p> ⇒ false;
▶ isleaf : Tree → Bool
label = λl:Tree. case l of <leaf=u> ⇒ 0 | <node=p> ⇒ p.1;
▶ label : Tree → Nat
left = λl:Tree. case l of <leaf=u> ⇒ leaf | <node=p> ⇒ p.2;
▶ left : Tree → Tree
right = λl:Tree. case l of <leaf=u> ⇒ leaf | <node=p> ⇒ p.3;
▶ right : Tree → Tree
append = fix (λf:NatList→NatList→NatList.
                λl1:NatList. λl2:NatList.
                if isnil l1 then l2 else
                cons (hd l1) (f (tl l1) l2));
▶ append : NatList → NatList → NatList
preorder = fix (λf:Tree→NatList. λt:Tree.
                  if isleaf t then nil else
                  cons (label t)
                       (append (f (left t)) (f (right t))));
▶ preorder : Tree → NatList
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
              {get    = s.x,
               inc    = λ_:Unit. cr {x=succ(s.x),b=s.b},
               dec    = λ_:Unit. cr {x=pred(s.x),b=s.b},
               backup = λ_:Unit. cr {x=s.x,b=s.x},
               reset  = λ_:Unit. cr {x=s.b,b=s.b} })
    in create {x=0,b=0};
▶ c : Counter
```

*20.1.4　解*<tapl-sol-20-1-4>

```
D = μX. <nat:Nat, bool:Bool, fn:X→X>;
lam = λf:D→D. <fn=f> as D;
ap = λf:D. λa:D.
       case f of
         <nat=n> ⇒ divergeD unit
       | <bool=b> ⇒ divergeD unit
       | <fn=f> ⇒ f a;
ifd = λb:D. λt:D. λe:D.
        case b of
          <nat=n> ⇒ divergeD unit
        | <bool=b> ⇒ (if b then t else e)
        | <fn=f> ⇒ divergeD unit;
tru = <bool=true> as D;
fls = <bool=false> as D;
ifd fls one zro;
▶ <nat=0> as D : D
ifd fls one fls;
▶ <bool=false> as D : D
```

读者或许会疑惑：这个系统何以竟能编码非良类型的项？请注意，我们所做的其实是以带递归类型的简单类型 λ 演算作元语言，构造一种*数据结构*，用以表示由无类型项组成的对象语言。这与在 ML 中用数据结构表示各种有类型或无类型 λ 演算的项一样，并无奇特之处——全书各实现章一直都在采用这种做法。

*20.1.5　解*<tapl-sol-20-1-5>

```
lam = λf:D→D. <fn=f> as D;
ap = λf:D. λa:D. case f of
                    <nat=n> ⇒ divergeD unit
                  | <fn=f> ⇒ f a
                  | <rcd=r> ⇒ divergeD unit;
rcd = λfields:Nat→D. <rcd=fields> as D;
prj = λf:D. λn:Nat. case f of
                    <nat=n> ⇒ divergeD unit
                  | <fn=f> ⇒ divergeD unit
                  | <rcd=r> ⇒ r n;
myrcd = rcd (λn:Nat. if iszero n then zro
                      else if iszero (pred n) then one
                      else divergeD unit);
```

*20.2.1　解*<tapl-sol-20-2-1>　以下是几个较有意思的例子的同构递归写法。

```
Hungry = μA. Nat → A;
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

#table(columns: (1fr, 1fr), stroke: none,
  [$E_2(emptyset) = {a}$], [$E_2({a,b}) = {a,c}$],
  [$E_2({a}) = {a}$], [$E_2({a,c}) = {a,b}$],
  [$E_2({b}) = {a}$], [$E_2({b,c}) = {a,b}$],
  [$E_2({c}) = {a,b}$], [$E_2({a,b,c}) = {a,b,c}$])

$E_2$-closed 集合为 ${a}$ 和 ${a,b,c}$。$E_2$-consistent 集合为 $emptyset$、${a}$ 和 ${a,b,c}$。$E_2$ 的最小不动点是 ${a}$，最大不动点是 ${a,b,c}$。

*21.1.9　解*<tapl-sol-21-1-9>　证明自然数上的普通归纳原理如下。定义生成函数 $F in cal(P)(NN) -> cal(P)(NN)$ 为
$ F(X) = {0} union {i + 1 bar.v i in X}. $
设谓词（即自然数集合）$P$ 满足 $P(0)$，且 $P(i)$ 蕴含 $P(i+1)$。由 $F$ 的定义易见 $F(P) subset.eq P$，即 $P$ 是 $F$-closed 集合。由归纳原理得 $mu F subset.eq P$。但 $mu F$ 正是全体自然数构成的集合（事实上，这可以作为自然数集合的*定义*），故对一切 $n in NN$ 都有 $P(n)$ 成立。

对字典序归纳，定义 $F in cal(P)(NN times NN) -> cal(P)(NN times NN)$ 为
$ F(X) = {(m,n) bar.v forall (m',n') < (m,n), (m',n') in X}. $
设谓词（即数对集合）$P$ 满足：每当一切 $(m',n') < (m,n)$ 均满足 $P(m',n')$ 时，就有 $P(m,n)$。同理，由 $F$ 的定义易见 $F(P) subset.eq P$，即 $P$ 是 $F$-closed 集合。由归纳原理得 $mu F subset.eq P$。最后还须检验 $mu F$ 确为全体数对的集合（这是论证中唯一的微妙之处），分两步说明。首先，$NN times NN$ 是 $F$-closed 集合，这由 $F$ 的定义立即可得。其次，证明其任意真子集都不是 $F$-closed 集合，从而 $NN times NN$ 是最小的 $F$-closed 集合：反设存在更小的 $F$-closed 集合 $Y$，取*不*属于 $Y$ 的最小数对 $(m,n)$，由 $F$ 的定义可见 $F(Y) subset.eq.not Y$，即 $Y$ 并非 $F$-closed，矛盾。

*21.2.2　解*<tapl-sol-21-2-2>　将*树*定义为满足如下约束的偏函数 $T in {1,2}^* ⇀ {arrow.r, times, "Top"}$：

- $T(bullet)$ 有定义；
- 若 $T(pi,sigma)$ 有定义，则 $T(pi)$ 有定义。

注意，树节点中符号 $arrow.r, times, "Top"$ 的出现完全不受限制，例如标记为 `Top` 的节点也可以有非平凡的子节点。与 §21.2 一样，我们也重载 $arrow.r$、$times$ 和 `Top`，将它们同时用作树上的算子。

取全体树的集合为全集 $cal(U)$，仿照熟悉的类型文法定义生成函数
$ F(X) = {"Top"} union {T_1 times T_2 bar.v T_1, T_2 in X} union {T_1 -> T_2 bar.v T_1, T_2 in X}. $
由 $cal(T)$ 和 $cal(U)$ 的定义可见 $cal(T) subset.eq cal(U)$，因此比较所关注的等式 $cal(T) = nu F$ 和 $cal(T)_f = mu F$ 两侧的集合是有意义的。下面验证两式确实成立。

由于 $cal(T)$ 是 $F$-consistent 集合，余归纳原理给出 $cal(T) subset.eq nu F$。为证反向包含 $nu F subset.eq cal(T)$，只须对任一 $T in nu F$ 检验定义 21.2.1 的后两个条件，这可以对 $pi$ 的长度作归纳完成。

由于 $cal(T)_f$ 是 $F$-closed 集合，归纳原理给出 $mu F subset.eq cal(T)_f$。为证 $cal(T)_f subset.eq mu F$，可对 $T$ 的大小作归纳，证明 $T in cal(T)_f$ 蕴含 $T in mu F$。（$T in cal(T)_f$ 的大小可定义为使 $T(pi)$ 有定义的最长序列 $pi in {1,2}^*$ 的长度。）

*21.3.3　解*<tapl-sol-21-3-3>　有序对 $("Top", "Top" times "Top")$ 不在 $nu cal(S)$ 中。由 $cal(S)$ 的定义可知，对任何 $X$，这一对都不属于 $cal(S)(X)$。因此不存在包含它的 $cal(S)$-consistent 集合；特别地，作为 $cal(S)$-consistent 集合的 $nu cal(S)$ 也不包含它。

*21.3.4　解*<tapl-sol-21-3-4>　要找一对由 $nu cal(S)$ 关联、却不由 $mu cal(S)$ 关联的树类型，可任取无穷类型 $T$，考察 $(T,T)$。对每个使 $T(pi)$ 有定义的路径 $pi$，以 $T_pi = lambda rho . T(pi,rho)$ 表示该处的子树，令 $R = {(T_pi, T_pi) bar.v pi in "dom"(T)}$。检视 $cal(S)$ 的定义易见 $R subset.eq cal(S)(R)$；由余归纳原理得 $R subset.eq nu cal(S)$，而 $(T,T) in R$，故 $(T,T) in nu cal(S)$。反过来，为证 $(T,T) in.not mu cal(S)$，取 $R' = {(S,U) bar.v S != U "或" U "有限"}$。这个集合是 $cal(S)$-closed 的：若结论是两个相同的积类型或箭头类型，则两对相应分量也分别相同，由前提可知它们都是有限的，故结论中的类型也有限；右端为 `Top` 的情形同样保持封闭性，因为 `Top` 本身有限。由归纳原理得 $mu cal(S) subset.eq R'$，而 $T$ 为无穷树，故 $(T,T) in.not R'$。#footnote[译注：原书取有限树类型对的集合作为 $R'$，但生成规则允许任意无穷类型作 `Top` 的子类型，故该集合并非 $cal(S)$-closed。作者勘误也承认这一点，但没有给出新的论证；这里的 $R'$ 及其封闭性论证为译者所补。]

对于有限类型，不存在由 $nu cal(S)_f$ 关联、却不由 $mu cal(S)_f$ 关联的类型对 $(S,T)$，因为这两个不动点重合。事实上，对任意 $S, T in cal(T)_f$，$(S,T) in nu cal(S)_f$ 蕴含 $(S,T) in mu cal(S)_f$。由于两棵树均有限，可以对 $S$ 与 $T$ 的大小之和作归纳：分别考虑 `Top`、积和箭头三种情形，检视 $cal(S)_f$ 的定义，并利用等式 $cal(S)_f (nu cal(S)_f) = nu cal(S)_f$ 与 $cal(S)_f (mu cal(S)_f) = mu cal(S)_f$ 即可证得。

*21.3.8　解*<tapl-sol-21-3-8>　先定义树类型上的恒等关系 $I = {(T,T) bar.v T in cal(T)}$。只要证明 $I$ 是 $cal(S)$-consistent 集合，余归纳原理便给出 $I subset.eq nu cal(S)$，即 $nu cal(S)$ 具有自反性。为此，任取 $(T,T) in I$，按 $T$ 的形式分情况讨论。若 $T = "Top"$，则 $(T,T) = ("Top","Top")$ 按定义属于 $cal(S)(I)$。若 $T = T_1 times T_2$，因 $(T_1,T_1), (T_2,T_2) in I$，由 $cal(S)$ 的定义得 $(T_1 times T_2, T_1 times T_2) in cal(S)(I)$。若 $T = T_1 -> T_2$，同理。

*21.4.2　解*<tapl-sol-21-4-2>　由余归纳原理，只须证明 $cal(U) times cal(U)$ 是 $F^("TR")$-consistent 集合，即 $cal(U) times cal(U) subset.eq F^("TR")(cal(U) times cal(U))$。设 $(x,y) in cal(U) times cal(U)$，任取 $z in cal(U)$，则 $(x,z), (z,y) in cal(U) times cal(U)$，由 $F^("TR")$ 的定义即得 $(x,y) in F^("TR")(cal(U) times cal(U))$。

*21.5.2　解*<tapl-sol-21-5-2>　检视定义 21.3.1 与 21.3.2 可知，在这两个生成函数中，每个能生成的类型对都恰有一个最小生成集，其余生成集均包含它，故两者均可逆。由定义也可直接读出各自的支撑函数 $italic("support")_(cal(S)_f)$ 与 $italic("support")_cal(S)$：两者公式相同，只是 $cal(S)_f$ 的输入限于有限树类型。#footnote[译注：原书没有写出支撑函数，只说照定义写出并不难，并请读者对照定义 21.8.4 中 $cal(S)_m$ 的支撑函数。下面的公式为译者补出。]

$ italic("support")(S,T) = cases(
  emptyset quad & "若" T = "Top",
  {(S_1,T_1), (S_2,T_2)} quad & "若" S = S_1 times S_2 comma T = T_1 times T_2,
  {(T_1,S_1), (S_2,T_2)} quad & "若" S = S_1 -> S_2 comma T = T_1 -> T_2,
  arrow.t quad & "其余情形"). $

最后一行表示没有生成集，支撑无定义。（可与定义 21.8.4 后给出的 $cal(S)_m$ 支撑函数对照。）

*21.5.4　解*<tapl-sol-21-5-4>

#fit(76%, proofs.support-rules)

*21.5.6　解*<tapl-sol-21-5-6>　不一定，$x in nu F without mu F$ 在支撑图中未必通向某个环，也可能导出一条无穷链。例如，定义 $F in cal(P)(NN) -> cal(P)(NN)$ 为 $F(X) = {0} union {n bar.v n + 1 in X}$。则 $mu F = {0}$，$nu F = NN$；对任意 $n in nu F without mu F$（即 $n > 0$），都有 $italic("support")(n) = {n + 1}$，从而生成一条无穷链。

*21.5.13　解*<tapl-sol-21-5-13>　先考虑部分正确性。以下两点的证明均对算法一次运行的递归结构作归纳。

+ 由 $italic("lfp")$ 的定义易见，返回 `true` 有两种情形。若因 $X = emptyset$ 而返回 `true`，则 $X subset.eq mu F$ 平凡成立。若因 $italic("lfp")("support"(X)) = "true"$ 而返回 `true`，则由归纳假设得 $italic("support")(X) subset.eq mu F$，再由引理 21.5.8 得 $X subset.eq mu F$。
+ 若因 $italic("support")(X) arrow.t$ 而返回 `false`，则由引理 21.5.8 得 $X subset.eq.not mu F$。否则必是因 $italic("lfp")("support"(X)) = "false"$，由归纳假设得 $italic("support")(X) subset.eq.not mu F$，再由引理 21.5.8 即得 $X subset.eq.not mu F$。

接下来刻画能保证 $italic("lfp")$ 对一切有限输入都终止的生成函数 $F$。为此先引入若干术语。给定有限状态生成函数 $F in cal(P)(cal(U)) -> cal(P)(cal(U))$，偏函数 $italic("height")_F in cal(U) ⇀ NN$（简称 $italic("height")$）定义为满足如下条件的最小偏函数：#footnote[不难把这一定义改述为某个单调函数的最小不动点，该函数作用在表示偏函数的关系上。]

$ italic("height")(x) = cases(
  0 quad & "若" italic("support")(x) = emptyset,
  0 quad & "若" italic("support")(x) arrow.t,
  1 + max {italic("height")(y) bar.v y in italic("support")(x)} quad & "若" italic("support")(x) != emptyset). $

（注意，若 $x$ 本身位于某个可达环中，或依赖环中的元素，则 $italic("height")(x)$ 无定义。）若 $italic("height")_F$ 是全函数，则称 $F$ 为*有限高度*的。不难检验，若 $y in italic("support")(x)$ 且 $italic("height")(x)$ 与 $italic("height")(y)$ 均有定义，则 $italic("height")(y) < italic("height")(x)$。

现在，若 $F$ 既是有限状态的又是有限高度的，则对任意有限输入集 $X subset.eq cal(U)$，$italic("lfp")(X)$ 必定终止。因为 $F$ 有限状态，从初始调用 $italic("lfp")(X)$ 派生的每个递归调用 $italic("lfp")(Y)$ 中，$Y$ 均有限。空集输入立即返回；因为 $F$ 有限高度，对每个非空 $Y$，非负量 $h(Y) = max {italic("height")(y) bar.v y in Y}$ 都有定义，且只要递归调用的输入仍非空，该量便严格减小，因而可作为 $italic("lfp")$ 的终止度量。

*21.8.5　解*<tapl-sol-21-8-5>　$cal(S)_d$ 的定义与 $cal(S)_m$ 相同，只是最后一个分句不含 $T != mu Y. T_1$ 和 $T != "Top"$ 两个条件。$cal(S)_d$ 不可逆，因为 $cal(G)_((mu X. "Top", mu Y. "Top"))$ 中有两个互不包含的极小生成集，分别为 ${("Top", mu Y. "Top")}$ 和 ${(mu X. "Top", "Top")}$（可与 $cal(S)_m$ 对应集合的内容对照）。

由于除最后一个分句外各分句完全相同，而 $cal(S)_m$ 的末分句是 $cal(S)_d$ 末分句的限制，显然有 $nu cal(S)_m subset.eq nu cal(S)_d$。反向包含 $nu cal(S)_d subset.eq nu cal(S)_m$ 可结合余归纳原理与下述引理证得，该引理表明 $nu cal(S)_d$ 是 $cal(S)_m$-consistent 集合。

*引理 A.17*　对任意两个 μ 类型 $S, T$，若 $(S,T) in nu cal(S)_d$，则 $(S,T) in cal(S)_m (nu cal(S)_d)$。□

*证明概要*　对 $S$ 开头的 μ 绑定子数（即 $op("μ-height")(S)$）作归纳。由于 $nu cal(S)_d$ 是 $cal(S)_d$ 的不动点，可按生成 $(S,T)$ 的分句分类。若 $T = "Top"$，直接用 `Top` 规则即可。若 $T$ 既非 `Top`，最外层也不是 μ 绑定子，则生成该有序对的规则在 $cal(S)_m$ 中同样适用。

剩下 $T = mu Y. T_1$ 的情形，记 $T' = [Y |-> T]T_1$。只须证 $(S,T') in nu cal(S)_d$，便可用右 μ 折叠规则得出结论。若原推导使用右折叠，这正是其前提。若原推导使用左折叠，则 $S = mu X. S_1$，且 $(S',T) in nu cal(S)_d$，其中 $S' = [X |-> S]S_1$。由于 $S$ 是收缩的，$S'$ 开头的 μ 绑定子数严格少于 $S$，故由归纳假设得 $(S',T) in cal(S)_m (nu cal(S)_d)$。因右端以 μ 开头，该有序对在 $cal(S)_m$ 中只能由右折叠生成，从而 $(S',T') in nu cal(S)_d$。再应用 $cal(S)_d$ 不受限制的左折叠规则，即得 $(S,T') in nu cal(S)_d$。#footnote[译注：原书的证明概要是：对 $(n,k)$ 作字典序归纳，其中 $k = op("μ-height")(S)$，$n = op("μ-height")(T)$（作者勘误改为只对 $k$ 归纳），并只交代思路——任何 $(S,T) in nu cal(S)_d$ 的推导都可以改造成同时也是 $nu cal(S)_m$ 推导的推导；左 μ 折叠规则的限制使改造后的推导中，每串 μ 折叠都先是一串左折叠，再接一串右折叠。上面按勘误的归纳量写出的具体论证为译者所加。]□

*21.9.2　解*<tapl-sol-21-9-2>

$ frac(#none, T ⊑ T) quad frac(S ⊑ T_1, S ⊑ T_1 times T_2) quad frac(S ⊑ T_2, S ⊑ T_1 times T_2) $
$ frac(S ⊑ T_1, S ⊑ T_1 -> T_2) quad frac(S ⊑ T_2, S ⊑ T_1 -> T_2) quad frac(S ⊑ [X |-> mu X. T]T, S ⊑ mu X. T) $

（值得注意的是，生成函数 $op("TD")$ 与本章此前考察的生成函数不同，它不可逆。例如，$B ⊑ A times B -> B times C$ 可由两个集合 ${B ⊑ A times B}$ 和 ${B ⊑ B times C}$ 支撑，两者互不包含。）

*21.9.7　解*<tapl-sol-21-9-7>　$op("BU")$ 的各条规则均与习题 21.9.2 解答中的 $op("TD")$ 规则相同（将 $⊑$ 换作 $⪯$），唯有以 μ 绑定子开头的类型所对应的规则不同：

$ frac(S ⪯ T, [X |-> mu X. T]S ⪯ mu X. T). $

*21.11.1　解*<tapl-sol-21-11-1>　例子很多。一个平凡的例子是，对几乎任意 $T$ 取 $mu X. T$ 与 $[X |-> mu X. T]T$。更有趣的一例是 $mu X. "Nat" times ("Nat" times X)$ 与 $mu X. "Nat" times X$。

*22.3.9　解*<tapl-sol-22-3-9>　主要的算法式约束生成规则如下：

$ frac(Gamma(x) = T, Gamma scripts(tack.r)_F x : T bar.v_F {}) quad "(CT-Var)" $
$ frac(Gamma comma x : T_1 scripts(tack.r)_F t_2 : T_2 bar.v_(F') C quad x in.not "dom"(Gamma),
    Gamma scripts(tack.r)_F lambda x : T_1 . t_2 : T_1 -> T_2 bar.v_(F') C) quad "(CT-Abs)" $
$ frac(Gamma scripts(tack.r)_F t_1 : T_1 bar.v_(F') C_1 quad Gamma scripts(tack.r)_(F') t_2 : T_2 bar.v_(F'') C_2 quad F'' = (X, F'''),
    Gamma scripts(tack.r)_F t_1 thin t_2 : X bar.v_(F''') C_1 union C_2 union {T_1 = T_2 -> X}) quad "(CT-App)" $

其余规则类似。原规则与算法式表述的等价性可陈述如下。

+ *可靠性。*若 $Gamma scripts(tack.r)_F t : T bar.v_(F') C$，且 $Gamma, t$ 中提及的变量不在 $F$ 中出现，则 $Gamma tack.r t : T bar.v_(F without F') C$。
+ *完备性。*若 $Gamma tack.r t : T bar.v_cal(X) C$，则存在 $cal(X)$ 中各名字的一个置换 $F$，使 $Gamma scripts(tack.r)_F t : T bar.v_emptyset C$。

两点均可直接对推导作归纳。证明（1）的应用情形可用下述引理：若 $Gamma, t$ 中提及的类型变量不在 $F$ 中出现，且 $Gamma scripts(tack.r)_F t : T bar.v_(F') C$，则 $T$ 与 $C$ 中的每个类型变量都来自 $Gamma, t$ 或 $F without F'$，特别地，剩余名字 $F'$ 均未用到。证明（2）的相应情形则用到另一引理：若 $Gamma scripts(tack.r)_F t : T bar.v_(F') C$，则 $Gamma scripts(tack.r)_(F,G) t : T bar.v_(F',G) C$，其中 $G$ 是任意新鲜变量名序列。

*22.3.10　解*<tapl-sol-22-3-10>　将约束集表示为类型对组成的列表，约束生成算法便可直接由习题 22.3.9 解答中的推理规则转写而成。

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

*22.3.11　解*<tapl-sol-22-3-11>　由图 11-12 的定型规则 T-Fix 可直接导出 `fix` 表达式的约束生成规则：

$ frac(Gamma tack.r t_1 : T_1 bar.v_(cal(X)_1) C_1 quad X " 未在 " cal(X)_1 comma Gamma comma t_1 " 中出现", Gamma tack.r "fix" thin t_1 : X bar.v_(cal(X)_1 union {X}) C_1 union {T_1 = X -> X}) quad "(CT-Fix)" $

这条规则先重构出 $t_1$ 的类型（记作 $T_1$），确保它对某个新鲜变量 $X$ 具有 $X -> X$ 的形式，并将 $X$ 作为 $"fix" thin t_1$ 的类型返回。结合 `letrec` 作为派生形式的定义，又可从这条规则进一步导出 `letrec` 表达式的约束生成规则。

*22.4.3　解*<tapl-sol-22-4-3>

#table(columns: (1fr,1fr), stroke: (bottom: .3pt),
table.header([*约束集*],[*合一结果*]),
[`{X=Nat, Y=X→X}`],[`[X↦Nat, Y↦Nat→Nat]`],
[`{Nat→Nat=X→Y}`],[`[X↦Nat, Y↦Nat]`],
[`{X→Y=Y→Z, Z=U→W}`],[`[X↦U→W, Y↦U→W, Z↦U→W]`],
[`{Nat=Nat→Y}`],[不可合一],[`{Y=Nat→Y}`],[不可合一],[`{}`],[`[]`])

*22.4.6　解*<tapl-sol-22-4-6>　本题所需的主要数据结构是代换的表示。可选方案很多，一种简便做法是复用习题 22.3.10 中的 `constr` 数据类型：把代换看作左端全为合一变量的约束集。先定义 `substinty`，用给定类型代换单个类型变量：

```ocaml
let substinty tyX tyT tyS =
  let rec f tyS = match tyS with
      TyArr(tyS1,tyS2)  -> TyArr(f tyS1, f tyS2)
    | TyNat  -> TyNat
    | TyBool  -> TyBool
    | TyId(s)  -> if s=tyX then tyT else TyId(s)
  in f tyS
```

于是，将整个代换作用于某个类型的操作可定义如下：

```ocaml
let applysubst constr tyT =
  List.fold_left
    (fun tyS (TyId(tyX),tyC2)  -> substinty tyX tyC2 tyS)
    tyT (List.rev constr)
```

合一函数还需将代换作用于约束集中的所有类型：

```ocaml
let substinconstr tyX tyT constr =
  List.map
    (fun (tyS1,tyS2)  -> 
       (substinty tyX tyT tyS1, substinty tyX tyT tyS2))
    constr
```

检测循环依赖的“出现检查”同样至关重要：

```ocaml
let occursin tyX tyT =
  let rec o tyT = match tyT with
      TyArr(tyT1,tyT2)  -> o tyT1 || o tyT2
    | TyNat  -> false
    | TyBool  -> false
    | TyId(s)  -> (s=tyX)
  in o tyT
```

现在便可直接将图 22-2 的伪代码转写成合一函数。一如既往，它还额外接收文件位置和字符串参数，以便在合一失败时打印错误信息。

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

这个教学版合一器并未在打印有用的错误信息上费太多工夫。在实践中，为支持类型重建的语言打造生产级编译器时，“解释”类型错误可能是最棘手的工程难题之一。参见 Wand（1986）。

*22.5.6　解*<tapl-sol-22-5-6>　将类型重建算法扩展到记录并不直接，但可以做到。主要困难在于不清楚记录投影应当生成什么约束。朴素的初步尝试会写成
$ frac(Gamma tack.r t : T bar.v_cal(X) C, Gamma tack.r t.l_i : X bar.v_(cal(X) union {X}) C union {T = {l_i : X}}), $
但这并不令人满意：这条规则实质上规定，字段 $l_i$ 只能从*仅*含 $l_i$ 而不含其他字段的记录中投影。

Wand（1987）提出了一种优雅的解法，Wand（1988、1989b）、Rémy（1989、1990）等人又作了进一步发展。我们引入一种新变量，称为*行变量*，其取值并非类型，而是由字段标签及其关联类型组成的“行”。借助行变量，字段投影的约束生成规则可写作
$ frac(Gamma tack.r t : T bar.v_cal(X) C,
Gamma tack.r t.l_i : X bar.v_(cal(X) union {X, sigma, rho}) C union {T = {rho}, rho = l_i : X ⊕ sigma}) quad "(CT-Proj)" $
其中 $sigma, rho$ 为行变量，算子 $⊕$ 将两行合并（假定二者的字段不相交）。也就是说，若 $t$ 具有字段为 $rho$ 的记录类型，而 $rho$ 包含字段 $l_i : X$ 以及其他若干字段 $sigma$，则项 $t.l_i$ 具有类型 $X$。

改进后的算法所生成的约束，比原重构算法中仅含合一变量的简单类型方程组更为复杂，因为新约束集还涉及满足结合律与交换律的算子 $⊕$。求解这类约束集需要借助一种简单形式的*等式合一*。

*23.4.3　解*<tapl-sol-23-4-3>　标准解法使用辅助函数 `append`。

```
append = λX. (fix (λapp:(List X) → (List X) → (List X).
                 λl1:List X. λl2:List X.
                   if isnil [X] l1 then l2
                   else cons [X] (head [X] l1)
                                 (app (tail [X] l1) l2)));
▶ append : ∀X. List X → List X → List X

reverse =
  λX.
   (fix (λrev:(List X) → (List X).
          λl: (List X).
           if isnil [X] l
           then nil [X]
           else append [X] (rev (tail [X] l))
                           (cons [X] (head [X] l) (nil [X]))));
▶ reverse : ∀X. List X → List X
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

*23.4.8　解*<tapl-sol-23-4-8>

```
pairNat = λn1:CNat. λn2:CNat.
            λX. λf:CNat→CNat→X. f n1 n2;
fstNat = λp:PairNat. p [CNat] (λn1:CNat. λn2:CNat. n1);
sndNat = λp:PairNat. p [CNat] (λn1:CNat. λn2:CNat. n2);
```

*23.4.9　解*<tapl-sol-23-4-9>

```
zz = pairNat c0 c0;
f = λp:PairNat. pairNat (cplus c1 (fstNat p)) (fstNat p);
prd = λm:CNat. sndNat (m [PairNat] f zz);
```

*23.4.10　解*<tapl-sol-23-4-10>

```
vpred = λn:CNat. λX. λs:X→X.
              λz:X.
                (n [(X→X)→X]
                   (λp:(X→X)→X. λq:(X→X). q (p s))
                   (λx:X→X. z))
                  (λx:X. x);
▶ vpred : CNat → CNat
```

感谢 Michael Levin 向我介绍了这个例子。

*23.4.11　解*<tapl-sol-23-4-11>

```
head = λX. λdefault:X. λl:List X.
          l [X] (λhd:X. λtl:X. hd) default;
```

*23.4.12　解*<tapl-sol-23-4-12>　插入函数是本题最棘手的部分。本解法的思路是将给定列表 `l` 应用于一个函数，由它构造*两个*新列表：一个与原列表相同，另一个则包含 `e`。对 `l` 的每个元素 `hd`（从右至左处理），传给该函数的参数是 `hd` 以及已为 `hd` 右侧各元素构造好的一对列表。新一对列表的构造取决于 `e` 与 `hd` 的比较：若 `e` 小于或等于 `hd`，它便应位于第二个结果列表之首，因此先在传进来的*第一个*列表（其中尚不含 `e`）前端添上 `hd`，再把 `e` 置于其前，构成第二个结果列表；若 `e` 大于 `hd`，则它应位于第二个列表中间某处，只需将 `hd` 添在传进来的第二个列表前端即可。#footnote[译注：原书只说把 `e` 添在传进来的第一个列表前端；按代码，应先添上 `hd`，再添 `e`，这里据此补出。]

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
▶ insert : ∀X. (X→X→Bool) → List X → X → List X
```

接下来需要一个自然数比较函数。由于使用的是原生自然数，必须借助 `fix` 编写。（若改用 `CNat` 代替 `Nat`，则完全不必使用 `fix`。）

```
leqnat =
  fix (λf:Nat→Nat→Bool. λm:Nat. λn:Nat.
         if iszero m then true
         else if iszero n then false
         else f (pred m) (pred n));
▶ leqnat : Nat → Nat → Bool
```

最后，将列表各元素依次插入一个新列表，即构成排序函数：

```
sort = λX. λleq:X→X→Bool. λl:List X.
          l [List X]
            (λhd:X. λrest:List X. insert [X] leq rest hd)
            (nil [X]);
▶ sort : ∀X. (X→X→Bool) → List X → List X
```

为检验 `sort` 是否正确，先构造一个乱序列表，

```
l = cons [Nat] 9
      (cons [Nat] 2 (cons [Nat] 6 (cons [Nat] 4 (nil [Nat]))));
```

将它排序，

```
l = sort [Nat] leqnat l;
```

再读出内容：

```
nth =
  λX. λdefault:X.
    fix (λf:(List X)→Nat→X. λl:List X. λn:Nat.
           if iszero n
             then head [X] default l
             else f (tail [X] l) (pred n));
▶ nth : ∀X. X → List X → Nat → X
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

Reynolds（1985）以精湛的技巧展示了 System F 中可以实现良类型的排序算法；他的算法与这里给出的略有不同。

*23.5.1　解*<tapl-sol-23-5-1>　证明结构与定理 9.3.9 几乎完全相同（见 §9.3）。对于类型应用规则 E-TappTabs，还需一条与引理 9.3.8 平行的类型代换引理：

若类型 $S$ 在 $Gamma$ 下良构，且 $Gamma, X, Delta tack.r t : T$，则 $Gamma, [X |-> S]Delta tack.r [X |-> S]t : [X |-> S]T$。#footnote[译注：原书引理中没有“$S$ 在 $Gamma$ 下良构”这一前提，为译者所加。]

这里引入额外上下文 $Delta$，是为了得到足够强的归纳假设；若将其省略，T-Abs 情形便无法证通。

*23.5.2　解*<tapl-sol-23-5-2>　同样，这一证明的结构与 $lambda_arrow.r$ 的进展性证明（定理 9.3.5）十分相似。只需在典范形式引理（9.3.4）中增加一条：若 $v$ 是类型为 $forall X. T_(12)$ 的值，则 $v = lambda X. t_(12)$；主证明处理类型应用情形时会用到这一条。

*23.6.3　解*<tapl-sol-23-6-3>　除最后一问外，其余各部分都是较为直接的归纳或计算论证；最后一问则需要多一点洞察力，才能看出如何将前面各部分串联起来推出矛盾。以下论证结构由 Paweł Urzyczyn 提出。

+ 利用定型反演引理，直接对 $t$ 作归纳。
+ 对 $r$ 最外层连续出现的类型抽象和类型应用的总数作归纳，证明如下结论：若对某些 $overline(Y), overline(B), r$，有 $t = lambda overline(Y).(r [overline(B)])$（其中 $r$ 未必是显露项），且 $"erase"(t) = m$、$Gamma tack.r t : T$，则存在项 $s = lambda overline(X).(u[overline(A)])$，满足 $"erase"(s) = m$、$Gamma tack.r s : T$，且 $u$ 是显露项。

  基本情形没有外层类型抽象或类型应用，即 $r$ 本身就是显露项，结论成立。归纳情形中，$r$ 的最外构造子要么是类型抽象，要么是类型应用。若 $r = r_1[R]$，将 $R$ 加入序列 $overline(B)$ 并应用归纳假设即可。若 $r = lambda Z. r_1$，则分两种子情形：（a）若应用序列 $overline(B)$ 为空，将 $Z$ 加入抽象序列 $overline(Y)$ 并应用归纳假设。（b）若 $overline(B)$ 非空，令 $overline(B) = B_0 overline(B)'$，则 $t = lambda overline(Y).((lambda Z. r_1)[B_0][overline(B)'])$。收缩其中的类型可约式（E-TappTabs），得到 $t' = lambda overline(Y).(([Z |-> B_0]r_1)[overline(B)'])$，其中 $[Z |-> B_0]r_1$ 的外层类型抽象和类型应用严格少于 $r$。由主体归约，这次收缩保持内层类型应用的类型，外层的定型规则仍然适用，故 $t'$ 与 $t$ 同型；被消去的构造在擦除时本就会消失，故擦除结果也不变。再应用归纳假设即得所需结论。#footnote[译注：原书将这一代换写作 $[B_0 |-> Z]r_1$，与本书的记法方向相反，这里改为 $[Z |-> B_0]r_1$。原书只说由主体归约定理知 $t'$ 与 $t$ 同型；外层定型规则仍然适用、擦除结果不变两点为译者所加。]
+ 由反演引理立即得出。
+ 先用（2）显露外层的应用，再用（3）分解该应用，最后对两个子项各用一次（2）并比较所得类型即可。
+ 由（2）和反演引理立即得出。
+ 对 $T_1$ 的大小作归纳。基本情形是 $T_1$ 为变量 $W$。这个变量必来自 $overline(X)_1 overline(X)_2$，否则就有
  $ [overline(X)_1 overline(X)_2 |-> overline(A)](forall overline(Y). T_1) = forall overline(Y). W
  = forall overline(Z). (forall overline(Y). W) -> ([overline(X)_1 |-> overline(B)]T_2), $
  而左端没有箭头，右端至少有一个箭头，不可能相等。其余情形直接由归纳假设得出。
+ 反设 `omega` 可定型。由（1）和（3），存在显露项 $o = s thin u$，满足
  $ "erase"(s) = lambda x. x thin x quad "erase"(u) = lambda y. y thin y $
  $ Gamma tack.r s : U -> V quad Gamma tack.r u : U. $
  由（2），存在 $s' = lambda overline(R).(s_0[overline(E)])$ 和 $u' = lambda overline(V).(u_0[overline(F)])$，其中 $s_0, u_0$ 均为显露项，且
  $ "erase"(s_0) = lambda x. x thin x quad "erase"(u_0) = lambda y. y thin y $
  $ Gamma tack.r s' : U -> V quad Gamma tack.r u' : U. $
  因 $s'$ 具有箭头类型，$overline(R)$ 必为空。同理，因 $s_0, u_0$ 都是显露项，它们必都以项抽象开头，故 $overline(E), overline(F)$ 也为空。因此
  $ o' = s' thin u' = s_0 (lambda overline(V). u_0)
  = (lambda x : T_x . w)(lambda overline(V). lambda y : T_y . v), $
  其中 $"erase"(w) = x thin x$ 且 $"erase"(v) = y thin y$。由反演引理得 $U = T_x$，且 $Gamma, x : T_x tack.r w : W$、$Gamma, overline(V), y : T_y tack.r v : P$。对前一个判断应用（4），得以下两种情形之一：

  （a）$T_x = forall overline(X). X_i$，或（b）$T_x = forall overline(X)_1 overline(X)_2. T_1 -> T_2$，且对某些 $overline(A), overline(B)$ 有
  $ [overline(X)_1 overline(X)_2 |-> overline(A)]T_1
  = [overline(X)_1 |-> overline(B)](forall overline(Z). T_1 -> T_2). $
  由（5），$T_x$ 必取第二种形式；于是再由（6），$T_1$ 的最左叶子为 $X_i in overline(X)_1 overline(X)_2$。

  现在对判断 $Gamma, overline(V), y : T_y tack.r v : P$ 应用（4），得或者（a）$T_y = forall overline(Y). Y_i$，或者（b）$T_y = forall overline(Y)_1 overline(Y)_2. S_1 -> S_2$，且对某些 $overline(C), overline(D)$ 有
  $ [overline(Y)_1 overline(Y)_2 |-> overline(C)]S_1
  = [overline(Y)_1 |-> overline(D)](forall overline(Z)'. S_1 -> S_2). $
  在前一情形，$T_y$ 的最左叶子显然是 $Y_i in overline(Y)$；在后一情形，同样由（6）知其最左叶子是 $Y_i in overline(Y)_1 overline(Y)_2$。

  然而，由 $o'$ 的形状与反演引理可得
  $ forall overline(V). T_y -> P = T_x = forall overline(X)_1 overline(X)_2. T_1 -> T_2, $
  其中 $P$ 是前面得到的 $v$ 的类型。特别地，$T_y = T_1$，故二者的最左叶子相同。总之，我们有 $T_x = forall overline(X)_1 overline(X)_2. (forall overline(Y). S) -> T_2$，而 $S$ 的最左叶子既是 $X_i in overline(X)_1 overline(X)_2$，又是 $Y_i in overline(Y)$。由于变量 $overline(X)_1 overline(X)_2$ 与 $overline(Y)$ 绑定在不同的位置，这就导出了矛盾。因此，最初关于 `omega` 可定型的假设必为假。

*23.7.1　解*<tapl-sol-23-7-1>

```
let r = λX. ref (λx:X. x) in
(r[Nat] := (λx:Nat. succ x);
 (!(r[Bool])) true);
```

*24.1.1　解*<tapl-sol-24-1-1>　包 `p6` 提供了常量 `a` 和函数 `f`，但这些分量的类型所允许的唯一操作，只是将 `f` 反复作用于 `a` 若干次，再将结果丢弃。包 `p7` 允许用 `f` 构造类型为 $X$ 的值，却拿这些值做不了任何事。在 `p8` 中两个分量都能使用，但此时已未隐藏任何信息，大可直接省去存在包。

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

*24.2.5　解*<tapl-sol-24-2-5>　这一类型固然允许我们*实现*带 `union` 方法的集合对象，却让我们无法*使用*它们。要调用这类对象的 `union` 方法，必须传入两个具有完全相同表示类型 $X$ 的值。然而，这两个值无法取自两个不同的集合对象：要取得两者的状态，就必须分别打开两个对象，这会绑定两个不同的类型变量，导致第二个集合的状态无法传给第一个集合的 `union` 操作。（这并非类型检查器固执己见：不难看出，将一个集合的具体表示传给另一个集合的 `union` 操作并不安全，因为一般而言，第二个集合的表示可能与第一个大相径庭。）因此，这一版本的 `NatSet` 类型只允许求一个集合与它自身的并集！

*24.3.2　解*<tapl-sol-24-3-2>　至少应证明，该翻译保持存在类型的定型规则与计算规则——亦即，若记执行上述全部翻译的函数为 $⟦"—"⟧$，则 $Gamma tack.r t : T$ 蕴含 $⟦Gamma⟧ tack.r ⟦t⟧ : ⟦T⟧$，且 $t scripts(-->)^* t'$ 蕴含 $⟦t⟧ scripts(-->)^* ⟦t'⟧$。这些性质很容易验证。我们或许还希望逆命题同样成立，即带存在类型的语言中的*非*良类型项经翻译后总是非良类型项，卡住的项经翻译后总是卡住的项；遗憾的是，这些性质并不成立——例如，该翻译会把非良类型（且已卡住）的项 `({*Nat, 0} as {∃X,X}) [Bool]` 映为一个良类型（且未卡住）的项。

*24.3.3　解*<tapl-sol-24-3-3>　据我所知，还没有哪处文献把这一变换明确写出来。它看起来应当可行，但不会是局部的语法糖，而必须一次性作用于整个程序。

*25.2.1　解*<tapl-sol-25-2-1>　类型 $T$ 在截断值 $c$ 以上的 $d$ 位移位，记作 $scripts(class("normal", arrow.t))_c^d (T)$，定义如下：

$ scripts(class("normal", arrow.t))_c^d (k) = cases(k & quad "若" space k < c, k + d & quad "若" space k >= c) $
$ scripts(class("normal", arrow.t))_c^d (T_1 -> T_2) = scripts(class("normal", arrow.t))_c^d (T_1) -> scripts(class("normal", arrow.t))_c^d (T_2) $
$ scripts(class("normal", arrow.t))_c^d (forall . T_1) = forall . thin scripts(class("normal", arrow.t))_(c+1)^d (T_1) $
$ scripts(class("normal", arrow.t))_c^d ({exists, T_1}) = {exists, scripts(class("normal", arrow.t))_(c+1)^d (T_1)} $

用 $scripts(class("normal", arrow.t))^d (T)$ 简记 $scripts(class("normal", arrow.t))_0^d (T)$，表示将类型 $T$ 中所有自由类型变量的索引移位 $d$ 个位置。#footnote[译注：用负移位撤去绑定时，每个需要移动的索引 $k$ 都须满足 $k + d >= c$，否则该变量仍指向将被撤去的绑定。]

*25.4.1　解*<tapl-sol-25-4-1>　这是为了给类型变量 $X$ 腾出位置。将 $v_(12)$ 代换进 $t_2$ 所得的结果应当在形如 $Gamma, X$ 的上下文中具有正确的作用域，而原来的 $v_(12)$ 仅相对于 $Gamma$ 定义。

*26.2.3　解*<tapl-sol-26-2-3>　需要用到 full $F_(<:)$ 规则的一处例子，是 Abadi、Cardelli 和 Viswanathan（1996）的对象编码；Abadi 和 Cardelli（1996）也介绍了这种编码。

*26.3.4　解*<tapl-sol-26-3-4>

```
spluszz = λn:SZero. λm:SZero.
             λX. λS<:X. λZ<:X. λs:X→S. λz:Z.
               n [X] [S] [Z] s (m [X] [S] [Z] s z);
spluspn = λn:SPos. λm:SNat.
             λX. λS<:X. λZ<:X. λs:X→S. λz:Z.
               n [X] [S] [X] s (m [X] [S] [Z] s z);
▶ spluspn : SPos → SNat → SPos
```

*26.3.5　解*<tapl-sol-26-3-5>

```
SBool  = ∀X. ∀T<:X. ∀F<:X. T→F→X;
STrue  = ∀X. ∀T<:X. ∀F<:X. T→F→T;
SFalse = ∀X. ∀T<:X. ∀F<:X. T→F→F;
tru = λX. λT<:X. λF<:X. λt:T. λf:F. t;
▶ tru : STrue
fls = λX. λT<:X. λF<:X. λt:T. λf:F. f;
▶ fls : SFalse
notft = λb:SFalse. λX. λT<:X. λF<:X. λt:T. λf:F. b[X][F][T] f t;
▶ notft : SFalse → STrue
nottf = λb:STrue. λX. λT<:X. λF<:X. λt:T. λf:F. b[X][F][T] f t;
▶ nottf : STrue → SFalse
```

*26.4.3　解*<tapl-sol-26-4-3>　在（1）与（2）的项抽象和类型抽象情形，以及（3）与（4）的量词情形。

*26.4.5　解*<tapl-sol-26-4-5>　（1）对子类型推导作归纳。除较有意思的 S-TVar 情形外，其余情形或立即成立（S-Refl、S-Top），或直接应用归纳假设即可（S-Trans、S-Arrow、S-All）。设 $Gamma, X "<:" Q, Delta tack.r S "<:" T$ 的推导所用的最后一条规则是 S-TVar，即 $S$ 是某个变量 $Y$，而 $T$ 是上下文中 $Y$ 的上界。这有两种可能：若 $X$ 与 $Y$ 是不同变量，则假设 $Y "<:" T$ 同样出现在上下文 $Gamma, X "<:" P, Delta$ 中，结论立得；反之，若 $X = Y$，则 $T = Q$，为此须证 $Gamma, X "<:" P, Delta tack.r X "<:" Q$。由 S-TVar 可得 $Gamma, X "<:" P, Delta tack.r X "<:" P$；又由假设 $Gamma tack.r P "<:" Q$，经弱化（引理 26.4.2）可得 $Gamma, X "<:" P, Delta tack.r P "<:" Q$。用 S-Trans 将这两个新推导拼接起来，即得所求结论。

（2）对定型推导作例行归纳，在类型应用情形的子类型前提中使用（1）。

*26.4.11　解*<tapl-sol-26-4-11>　各条证明都直接对子类型推导作归纳。这里只给出第（1）条，按推导的末条规则分情况讨论。S-Refl 与 S-Top 情形立即成立。S-TVar 不可能发生（其结论左端只能是变量，而不可能是箭头）；同理，S-All 也不可能发生。若末条规则是 S-Arrow，其两个子推导正是所需结论。最后，设末条规则是 S-Trans，即对某个 $U$，有 $Gamma tack.r S_1 -> S_2 "<:" U$ 和 $Gamma tack.r U "<:" T$。由归纳假设，要么 $U = "Top"$（此时由本习题第（4）条，$T$ 也必为 `Top`，证毕），要么 $U$ 形如 $U_1 -> U_2$ 且 $Gamma tack.r U_1 "<:" S_1$、$Gamma tack.r S_2 "<:" U_2$。在后一情形中，对原 S-Trans 的第二个子推导再次应用归纳假设，可知要么 $T = "Top"$（证毕），要么 $T$ 形如 $T_1 -> T_2$ 且 $Gamma tack.r T_1 "<:" U_1$、$Gamma tack.r U_2 "<:" T_2$。两次使用传递性可得 $Gamma tack.r T_1 "<:" S_1$ 与 $Gamma tack.r S_2 "<:" T_2$，再由 S-Arrow 即得结论。

*26.5.1　解*<tapl-sol-26-5-1>

$ frac(Gamma tack.r S_1 "<:" T_1 quad Gamma"," X "<:" S_1 tack.r S_2 "<:" T_2,
Gamma tack.r {exists X "<:" S_1, S_2} "<:" {exists X "<:" T_1, T_2}) quad "(S-Some)" $

*26.5.2　解*<tapl-sol-26-5-2>　没有子类型时只有四种：

```
{*Nat, {a=5,b=7}} as {∃X, {a:Nat,b:Nat}};
{*Nat, {a=5,b=7}} as {∃X, {a:X,b:Nat}};
{*Nat, {a=5,b=7}} as {∃X, {a:Nat,b:X}};
{*Nat, {a=5,b=7}} as {∃X, {a:X,b:X}};
```

有了子类型和有界量化，选择就多得多，例如：

```
{*Nat, {a=5,b=7}} as {∃X, {a:Nat}};
{*Nat, {a=5,b=7}} as {∃X, {b:X}};
{*Nat, {a=5,b=7}} as {∃X, {a:Top,b:X}};
{*Nat, {a=5,b=7}} as {∃X, Top};
{*Nat, {a=5,b=7}} as {∃X<:Nat, {a:X,b:X}};
{*Nat, {a=5,b=7}} as {∃X<:Nat, {a:Top,b:X}};
```

*26.5.3　解*<tapl-sol-26-5-3>　一种实现方式是将可重置计数器 ADT 嵌套在计数器 ADT *内部*：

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

依次打开这两个包后，用于检查程序其余部分的上下文中便会含有形如 `Counter<:Top, counter:{...}, ResetCounter<:Counter, resetCounter:{...}` 的绑定：

```
let {Counter,counter} = counterADT in
let {ResetCounter,resetCounter} = counter.rcADT in
counter.get
  (counter.inc
     (resetCounter.reset (resetCounter.inc resetCounter.new)));
▶ 2 : Nat
```

*26.5.4　解*<tapl-sol-26-5-4>　只需在 §24.3 编码的相应位置添上界即可。在类型层次，我们得到：

$ {exists X "<:" S, T} ≜ forall Y. (forall X "<:" S. T -> Y) -> Y $

项层次的修改直接由此得出。

*27.1　解*<tapl-sol-27-1>　以下是一种写法：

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
                      (Ref (R→M)) → R → SetCounter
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
                        (Ref (R→M)) → R → InstrCounter
newInstrCounter =
  let m = ref (λr:InstrCounterRep. error as InstrCounter) in
  let m' =
    instrCounterClass [InstrCounter] [InstrCounterRep] m in
  (m := m';
   λ_:Unit. let r = {x=ref 1, a=ref 0} in m' r);
▶ newInstrCounter : Unit → InstrCounter
```

*28.2.3　解*<tapl-sol-28-2-3>　在 T-TAbs 情形中，补入一次平凡的 S-Refl，为 S-All 提供额外的前提。在 T-TApp 情形中，（full $F_(<:)$ 的）子类型反演引理给出 $N_1 = forall X "<:" N_(11) . N_(12)$，且 $Gamma tack.r T_(11) "<:" N_(11)$、$Gamma, X "<:" T_(11) tack.r N_(12) "<:" T_(12)$。结合原推导的前提 $Gamma tack.r T_2 "<:" T_(11)$，由传递性可得 $Gamma tack.r T_2 "<:" N_(11)$，从而可以应用 TA-TApp 得到 $Gamma "⊢▶" t_1 [T_2] : [X |-> T_2] N_(12)$。最后照前文一样，利用类型代换保持子类型（引理 26.4.8），得到 $Gamma tack.r [X |-> T_2] N_(12) "<:" [X |-> T_2] T_(12) = T$。

*28.5.1　解*<tapl-sol-28-5-1>　定理 28.3.5（尤其是其中 SA-All 规则的情形）对 full $F_(<:)$ 失效。

*28.5.6　解*<tapl-sol-28-5-6>　首先要注意，不能允许有界量词与无界量词混用：应当用一条子类型规则比较两个有界量词，用另一条规则比较两个无界量词，而绝不能有比较有界量词与无界量词的规则。否则就又回到原点了！

第（1）（2）问的细节见 Katiyar 和 Sankar（1992）。第（3）问的答案是否定的：给这一受限系统加入带宽度子类型的记录类型，系统又会变得不可判定。问题在于，空记录类型（在记录类型中）相当于某种最大类型，利用它改造 Ghelli 的例子，即可使子类型检查器发散。令 $T = ∀ X "<:" \{ \} . ¬ \{ a : ∀ Y "<:" X . ¬ Y \}$，则输入 $X_0 "<:" \{ a : T \} ⊢ X_0 "<:" \{ a : ∀ X_1 "<:" X_0 . ¬ X_1 \}$ 会导致子类型检查器发散。

Martin Hofmann 帮我推导出了这个例子。Katiyar 和 Sankar（1992）也有同样的发现。

*28.6.3　解*<tapl-sol-28-6-3>

+ 我数出 9 个公共子类型：
  ```
  ∀X<:Y′→Z. Y→Z′      ∀X<:Y′→Z. Top→Z′      ∀X<:Y′→Z. X
  ∀X<:Y′→Top. Y→Z′    ∀X<:Y′→Top. Top→Z′    ∀X<:Y′→Top. X
  ∀X<:Top. Y→Z′       ∀X<:Top. Top→Z′       ∀X<:Top. X
  ```
+ $∀ X "<:" Y' → Z . Y → Z'$ 和 $∀ X "<:" Y' → Z . X$ 都是 $S$ 与 $T$ 的下界，但两者没有任何公共超类型同时也是 $S$ 与 $T$ 的子类型。
+ 考察 $S → "Top"$ 与 $T → "Top"$（或者 $∀ X "<:" Y' → Z . Y → Z'$ 与 $∀ X "<:" Y' → Z . X$）。

*28.7.1　解*<tapl-sol-28-7-1>　函数 $R_(X, Gamma)$ 和 $L_(X, Gamma)$ 分别将类型映到其不含 $X$ 的最小超类型和最大子类型，定义见图 A-2。（为避免繁杂，图中略去下标 $X$ 与 $Gamma$。）两者定义中的附加条件不同：每逢 $L$ 出现，都须检验它是否有定义（记为 $L(T) != italic("fail")$）；而得益于 `Top` 类型的存在，$R$ 总是有定义的。这些定义的正确性证明见 Ghelli 和 Pierce（1998）。

#rule-figure("A-2", [给定类型的不含 $X$ 的最小超类型和最大子类型], [])[
#set par(justify: false)
#table(columns: (auto,1fr,1fr), stroke: (bottom: 0.25pt),
table.header([*输入*], [*$R$ 的结果*], [*$L$ 的结果*]),
[$forall Y "<:" S. T$], [若 $X in.not italic("FV")(S)$，返回 $forall Y "<:" S. R(T)$；否则返回 `Top`。], [若 $L(T) != italic("fail")$ 且 $X in.not italic("FV")(S)$，返回 $forall Y "<:" S. L(T)$；否则返回 $italic("fail")$。],
[${exists Y "<:" S, T}$], [若 $X in.not italic("FV")(S)$，返回 ${exists Y "<:" S, R(T)}$；否则返回 `Top`。], [若 $L(T) != italic("fail")$ 且 $X in.not italic("FV")(S)$，返回 ${exists Y "<:" S, L(T)}$；否则返回 $italic("fail")$。],
[$S -> T$], [若 $L(S) != italic("fail")$，返回 $L(S) -> R(T)$；否则返回 `Top`。], [若 $L(T) != italic("fail")$，返回 $R(S) -> L(T)$；否则返回 $italic("fail")$。],
[$X$], [返回 $T$，其中 $(X "<:" T) in Gamma$。], [返回 $italic("fail")$。],
[$Y != X$], [返回 $Y$。], [返回 $Y$。],
[$"Top"$], [返回 `Top`。], [返回 `Top`。])
]

*28.7.2　解*<tapl-sol-28-7-2>　证明 full 版本的有界存在类型不可判定的一种简便方法（出自 Ghelli 和 Pierce，1998），是给出翻译 $⟦"—"⟧$，把 full $F_(<:)$ 的子类型问题映到只含存在类型的系统，使得 $Gamma tack.r S "<:" T$ 在 $F_(<:)$ 中可证，当且仅当 $⟦Gamma tack.r S "<:" T⟧$ 在存在类型系统中可证。该编码在类型上定义如下：

```
⟦X⟧ = X                              ⟦Top⟧ = Top
⟦∀X<:T₁.T₂⟧ = ¬{∃X<:⟦T₁⟧,¬⟦T₂⟧}      ⟦T₁→T₂⟧ = ⟦T₁⟧→⟦T₂⟧
```

这里可取 $¬ S = \{ ∃ Z "<:" "Top" , S → "Top" \}$，其中 $Z$ 是新鲜变量：比较两个这样的类型时，二者的界相同，比较其主体就归结为按相反方向比较原来的两个类型；同时，全称类型经翻译得到存在类型，箭头类型经翻译仍为箭头类型。#footnote[译注：原书编码右侧漏掉了界 $T_1$ 的翻译括号，此处补上。]将此编码扩展到上下文，令 $⟦ X_1 "<:" T_1 , … , X_n "<:" T_n ⟧ = X_1 "<:" ⟦ T_1 ⟧ , … , X_n "<:" ⟦ T_n ⟧$；再扩展到子类型陈述，令 $⟦ Γ ⊢ S "<:" T ⟧ = ⟦ Γ ⟧ ⊢ ⟦ S ⟧ "<:" ⟦ T ⟧$。

*29.1.1　解*<tapl-sol-29-1-1>　$forall X. X -> X$ 是一个 proper type，包含 $lambda X. lambda x:X. x$ 这样的元素。这些项都是多态函数，以类型 $T$ 将它们实例化，就会得到从 $T$ 到 $T$ 的函数。相比之下，$lambda X. X -> X$ 是一个类型算子——它本身是个函数，应用于类型 $T$ 后给出 proper type $T -> T$，即从 $T$ 到 $T$ 的函数类型。

换句话说，$forall X. X -> X$ 是一个类型，它的*元素*是项层次上从类型到项的函数；将其中一个元素实例化（即应用于类型，写作 $t [T]$），得到的是箭头类型 $T -> T$ 的一个*元素*。另一方面，$lambda X. X -> X$ *自身*就是一个函数（从类型到类型）；以类型 $T$ 将它实例化（写作 $(lambda X. X -> X) thin T$），得到的是类型 $T -> T$ *本身*，而非它的某个元素。

例如，若 `fn` 的类型为 $forall X. X -> X$，且 `Op` 定义为 $lambda X. X -> X$，则 $"fn" [T] : T -> T = "Op" thin T$。

*29.1.2　解*<tapl-sol-29-1-2>　`Nat→Nat` 是函数的类型（即 proper type），而不是类型层次上的函数。

*30.3.3　解*<tapl-sol-30-3-3>　引理 30.3.1 用在 T-Abs、T-TApp 和 T-Eq 情形；引理 30.3.2 用在 T-Var 情形。

*30.3.8　解*<tapl-sol-30-3-8>　对两个给定推导的总大小作归纳，并按两者的末条规则分情况讨论。若任一推导以 QR-Refl 结束，则另一推导就是所需结果。若任一推导以 QR-Abs、QR-Arrow 或 QR-All 结束，则由规则的形式可知，两者必以同一条规则结束，直接应用归纳假设即得。若两推导均以 QR-App 结束，同样直接应用归纳假设即得。其余情形较有意思。

若两推导均以 QR-AppAbs 结束，则有
$ S = (lambda X "::" K_(11) . S_(12)) thin S_2 quad T = [X |-> T_2] T_(12) quad U = [X |-> U_2] U_(12), $
且 $S_(12) ⇛ T_(12)$、$S_2 ⇛ T_2$、$S_(12) ⇛ U_(12)$、$S_2 ⇛ U_2$。由归纳假设，存在 $V_(12)$ 与 $V_2$，使 $T_(12) ⇛ V_(12)$、$T_2 ⇛ V_2$、$U_(12) ⇛ V_(12)$、$U_2 ⇛ V_2$。两次应用引理 30.3.7 即得 $[X |-> T_2] T_(12) ⇛ [X |-> V_2] V_(12)$ 与 $[X |-> U_2] U_(12) ⇛ [X |-> V_2] V_(12)$；令 $V = [X |-> V_2] V_(12)$，即有 $T ⇛ V$ 且 $U ⇛ V$。

最后，设其中一个推导（不妨设是第一个）以 QR-App 结束，另一个以 QR-AppAbs 结束。此时有
$ S = (lambda X "::" K_(11) . S_(12)) thin S_2 quad T = (lambda X "::" K_(11) . T_(12)) thin T_2 quad U = [X |-> U_2] U_(12), $
同样有 $S_(12) ⇛ T_(12)$、$S_2 ⇛ T_2$、$S_(12) ⇛ U_(12)$、$S_2 ⇛ U_2$。仍由归纳假设可得 $V_(12)$ 与 $V_2$，使 $T_(12) ⇛ V_(12)$、$T_2 ⇛ V_2$、$U_(12) ⇛ V_(12)$、$U_2 ⇛ V_2$。对前两项应用规则 QR-AppAbs，对后两项应用引理 30.3.7，并令 $V = [X |-> V_2] V_(12)$，即得 $T ⇛ V$ 且 $U ⇛ V$。

*30.3.10　解*<tapl-sol-30-3-10>　首先注意到，任何 $S scripts(pareq)^* T$ 的推导都可以重新整理，使得对称规则实例的子推导中既不用对称性，也不用传递性——也就是说，从 $S$ 到 $T$ 可以经由 QR-Trans#footnote[译注：图 30-3 中的并行归约刻意省去了传递性规则，其传递、对称闭包也未另行命名“QR-Trans”规则；原书此处沿用了与图 30-1 中 Q-Trans 类似的简称，指代该闭包的传递性步骤。]拼接一连串步骤，每一步都是一次单步归约，其后可选地接上一次对称性规则。这串步骤可以图示如下：

#fit(58%, reductions.zigzag())

（从右指向左的箭头表示以对称性结尾的归约，从左指向右的箭头表示未取对称的归约。）现在反复应用引理 30.3.8，在图的下方不断补上小菱形，直至抵达 $S$ 与 $T$ 的一个公共归约结果。

#fit(58%, reductions.zigzag(filled: true))

同一论证也可以写成标准的归纳形式，而不必诉诸图示，但那样恐怕只会让它更难理解，却无助于增强说服力。

*30.3.17　解*<tapl-sol-30-3-17>　若加入第一条奇特规则，进展性会失效，但保持性仍然成立。若加入第二条规则，进展性与保持性都会失效。

*30.3.20　解*<tapl-sol-30-3-20>　请将你的实现与 `fomega` 类型检查器的源代码作比较。

*30.5.1　解*<tapl-sol-30-5-1>　用*参数化*类型族 `List T n` 取代先前的 `FloatList n`，其各项操作如下：

```
nil  : ∀X. List X 0
cons : ∀X. Πn:Nat. X → List X n → List X (succ n)
hd   : ∀X. Πn:Nat. List X (succ n) → X
tl   : ∀X. Πn:Nat. List X (succ n) → List X n
```

*31.2.1　解*<tapl-sol-31-2-1>

```
Γ ⊢ A <: Id B                                         是
Γ ⊢ Id A <: B                                         是
Γ ⊢ λX.X <: λX.Top                                    是
Γ ⊢ λX. ∀Y<:X. Y <: λX. ∀Y<:Top. Y                    否
Γ ⊢ λX. ∀Y<:X. Y <: λX. ∀Y<:X. X                      是
Γ ⊢ F B <: B                                          是
Γ ⊢ B <: F B                                          否
Γ ⊢ F B <: F B                                        是
Γ ⊢ ∀G<:(λY.Top→Y). G A <: ∀G<:(λY.Top→Y). Top→B      是
Γ ⊢ ∀G<:(λY.Top→Y). G A <: ∀G<:(λY.Top→Y). G B        否
Γ ⊢ Top[*⇒*] <: Top[*⇒*⇒*]                            否
```

*32.5.1　解*<tapl-sol-32-5-1>　关键观察在于，`Object M` *就是*一个存在类型：`Object` 是算子 `λM::*⇒*. {∃X, {state:X, methods:M X}}` 的缩写，将它应用于 $M$ 便得到一个可约式，该可约式归约为存在类型 `{∃X, {state:X, methods:M X}}`。注意，这一变换没有用到 subsumption，因而没有损失任何信息。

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

*32.7.2　解*<tapl-sol-32-7-2>　按我们目前的定义，该演算不满足最小定型性质。考察项 `{#x={a=5,b=7}}`：它既可获得类型 `{#x:{a:Nat}}`，也可获得类型 `{#x:{a:Nat,b:Nat}}`，但这两个类型互不可比。一种合理的修补办法，是在记录项中为每个不变字段显式标注其预期类型；这就实质上把在上述两个类型之间作出选择的责任交给了程序员。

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

#quote(block: true, attribution: [A. Conan Doyle，《四签名》（1890）])[“亲爱的华生，你自己也试着分析一下吧，”他带着一丝不耐烦说，“你知道我的方法。试着用一用，再把结果对照一番，必会颇有启发。”]

#quote(block: true, attribution: [W. v. O. Quine（1987）])[如何表述才能无懈可击，不妨留给读者作为习题。我在此借用的，正是数学家们最钟爱的一招——他们向来凭此省去阐释中那些棘手之处。]
