#import "../common.typ": *

= Perl 中的 Scheme，或把 Perl 当作 Scheme <oleg-scheme-in-perl>

#note[原文：#link("https://okmij.org/ftp/Perl/Scheme-in-Perl.txt")[Scheme in Perl, or Perl as Scheme]，2000 年 4 月 3 日发布在新闻组 comp.lang.scheme 和 comp.lang.perl.misc 上，后来依据讨论（特别是 Ilmari Karonen 的意见）作了更正。索引页条目见 #link("https://okmij.org/ftp/Perl/#Scheme-Perl")[Scheme in Perl, or Perl as Scheme]（已收入本文集的《Perl 杂篇》）。]

标题并不自相矛盾：Perl 与 Scheme 的确有几分相近，不管这多么出人意料。本文将演示嵌套表、非正规表和循环表，共享的数据结构，不动点组合子和其他组合子，高阶函数和闭包，而且全都用 Perl 写成。有时就连括号的位置都与 Scheme 记法相似。

如果想在 Perl 中试验函数式编程和平坦的#emph[正规]表，最容易、最高效的入门方式，是用 Perl 原生的数组来模拟表：

```perl
sub cons { @_ }         # cons Atom List -> List
sub list { @_ }         # list Atoms -> List
sub car { $_[0] }       # car List -> Atom  -- 表头
sub cdr { shift; @_ }   # cdr List -> List -- 表尾
sub nullp { not @_ }
```

现在可以定义著名的不动点组合子

```perl
# fixpoint Function Args ... ->
#   fixpoint  Function(Function, ... Function(Function,
#                        Function(Function, Args)))

sub fixpoint { &{$_[0]}(@_) }   # 没错，它看上去就像 @#&$!
```

以及它的一个更驯顺的近亲

```perl
# （左）折叠组合子
# foldl kons knil List  ->
#       kons(List[n-1], kons(List[n-2], ... kons(List[0], knil)))
# 其中 n 是 List 的长度。kons 是带两个参数的函数，
# knil 是值

sub foldl {
 my ($kons, $knil, @list) = @_;
 (nullp @list) ? $knil :
    foldl($kons, &$kons((car @list),$knil), (cdr @list))
}
```

下面是一个简单的应用，简直就是从 SRFI-1 照搬过来的。注意传给 `foldl` 的匿名 sub。这个 sub 其实是闭包：它把外层作用域的 `$pred` 包了进去：

```perl
# count Pred List -> integer
# 数出表中满足 Pred 的元素个数。
sub count {
  my ($pred, @args) = @_;
  foldl(sub { my ($elem, $accum) = @_;
              &$pred($elem) ? $accum + 1 : $accum},
       0, @args)
}
```

下面的语句打印“3”，即样例表中偶数的个数：

```perl
print "Count: ",count( sub { $_[0] % 2 == 0 }, list(3,1,4,1,5,9,2,5,6)),"\n";
```

用 Perl 的数组来模拟表，有明显的缺点。非正规表很难实现；把几个表作为不同的参数传给函数，做法很古怪；由表组成的表和树也很难构造。最重要的是，两个有公共尾部的表不可能共享这个尾部。Perl 的数组就像 Scheme 的向量，不能共享主体的一部分。下面是用 Perl 写成的、忠于 R5RS 作者的表的定义。cons 单元是对二元数组的引用，两个元素的含义显而易见。

```perl
sub cons { my @x = @_; \@x }    # cons Val1 Val2 -> Pair
sub car { ${$_[0]}[0] } # car Pair -> Val1
sub cdr { ${$_[0]}[1] } # cdr Pair -> Val2
sub empty { \0 }        # 也就是 nil；\() 本来是更好的选择，
                        # 但它引起无数的问题，试试 "print \()"
                        # Ilmari Karonen 在讨论中提出的
                        # 另一种写法：
                        # sub empty { [] }

                        # nullp Arg -> 当且仅当 Arg 是 nil 时为真
sub nullp { ref $_[0] eq "SCALAR" and not $$_[0]}
sub pairp { ref $_[0] eq "ARRAY" } # pairp Arg -> 当且仅当 Arg 是序对时为真

sub setcar { ${$_[0]}[0] = $_[1] }      # setcar Pair Val，变更
sub setcdr { ${$_[0]}[1] = $_[1] }      # setcdr Pair Val，变更

sub list {                      # list Array -> List
  @_ or return (empty);
  my $head = shift;
  cons($head, list(@_))
}
```

下面的函数打印正规表、非正规表以及嵌套表（树）。代码既展示了嵌套函数，也展示了不动点组合子。

```perl
sub printl {                    # printl List -> ?
  my ($list) = @_;
  (nullp $list) and return print "()";
  (pairp $list) or return print $list;  # 它不是序对
  sub printval {
    my ($prefix, $val) = @_;
    print $prefix; printl($val);
  }
  printval( "(",(car $list) );
        # 以下等价于 letrec 或具名 let
  fixpoint(
     sub { my ($self, $list) = @_;
           (nullp $list) and return print ")";
           (not (pairp $list)) ?
              ( printval(" . ",$list), print ")" ) :
              ( printval(" ", (car $list)),
                &$self($self,(cdr $list))) },
     (cdr $list))
}
```

例如，

```perl
printl list();  ==打印==> ()
printl (cons 4,(cons 3,(cons 2,1))); ==打印==> (4 3 2 . 1)
printl (cons 4, list(1,2,3)); ==打印==> (4 1 2 3)
printl (cons list(1,2,3),4);  ==打印==> ((1 2 3) . 4)
```

开头定义的函数 `fixpoint`、`foldl` 和 `count` 不作任何改动，照样能用。下面的代码给出更高级的操作，即展平表：

```perl
sub append {            # append List1 ... -> List
  @_ or return (empty);         # 没有参数
  @_ == 1 and return $_[0];     # 只有一个参数
  my $list = shift;
  (nullp $list) and return append(@_);  # 忽略空表
  cons((car $list), append((cdr $list),@_))
}


sub flatten {           # flatten List -> List
  (pairp $_[0]) or return $_[0];
  my $flattened_car = flatten(car $_[0]);
  my $flattened_cdr = flatten(cdr $_[0]);
  (pairp $flattened_car) ?
    append($flattened_car, $flattened_cdr) :
  (nullp $flattened_car) ? $flattened_cdr :
    cons($flattened_car, $flattened_cdr)
}

{ my $tree = list(list(1,2), 3, list(4,5,list(6)), list(7,list()), list(8));
  print "Original list: "; printl $tree; print"\n";
  print "Flattened list: "; printl flatten($tree); print"\n"; }
```

代码打印：

```
Original list: ((1 2) 3 (4 5 (6)) (7 ()) (8))
Flattened list: (1 2 3 4 5 6 7 8)
```

真正的表可以共享公共的尾部，下面的片段就是证明：

```perl
{ my $x = list(1,2,3);
  my $y = cons(10,$x);
  print "Original lists "; printl $x; print " "; printl $y; print "\n";
  setcar(cdr($x),11);
  print "After mutation: "; printl $x; print " "; printl $y; print "\n"; }
```

再来看表的变更函数的一个更有趣的应用：

```perl
# take N List -> 元素不超过 N 个的 List
sub take {
  my ($n,$list) = @_;
  $n > 0 or return (empty);
  (pairp $list) or return (empty);
  cons( (car $list), take($n-1,(cdr $list)));
}

# last_pair List -> Pair
# 这是最近在 comp.lang.scheme 上讨论过的练习

sub last_pair_ss {
  (not (pairp $_[0])) ? $_[0] :
  (nullp (cdr $_[0])) ? $_[0] : last_pair(cdr $_[0])
}
```

下面的实现更具 Perl 风格，但同样 functional，而且更 logical（两处双关都是有意的）：#footnote[译注　functional 兼有“函数式的”和“好用的”两层意思，logical 兼有“逻辑的”和“合乎情理的”两层意思；代码中正好用 `or` 和 `and` 来作控制。]

```perl
sub last_pair {
  pairp($_[0]) or return $_[0];
  my $tail = (cdr $_[0]);
  nullp($tail) and return $_[0];
  last_pair($tail)
}

{ print "\nMaking a cicular list!\n";
  my $x = list(1,2,3,4,5);
  setcdr(last_pair($x),$x);
  print "The first 13 elements of the list are: ";
  printl take(13,$x); }
```

可惜，循环表 `$x` 将永远是垃圾……#footnote[译注　Perl 用引用计数管理内存，不能回收循环结构。]

Guy L. Steele Jr. 有一句常被引用的话：“给某人 Fortran，他就有了 Fortran。给某人 Lisp，他就有了他想要的任何语言。”看来对某些语言来说，反过来也成立：给某人这种语言，他就有了 Lisp。以递归的、函数式的风格来思考，的确有好处；例如，它与问题分解即分而治之的方法配合得很好。这个练习的另一个结果，是使我更加欣赏 Scheme 的语法，或者说，欣赏它没有语法。
