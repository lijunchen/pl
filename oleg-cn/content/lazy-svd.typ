#import "../common.typ": *

= 许诺给你一个矩阵的（惰性）SVD <oleg-lazy-svd>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/more_promises.txt")[(lazy) SVD promising a matrix in extended LinAlg.shar]，1996 年 2 月 27 日发布在新闻组 comp.sys.mac.programmer.tools、comp.sys.mac.scitech 和 sci.math.num-analysis 等处。索引页条目见 #link("https://okmij.org/ftp/NumMath.html#cpp.linalg")[LinAlg: Basic Linear Algebra and Optimization classlib]（已收入本文集的《数值数学与科学计算》）。]

#emph[惰性]矩阵与向量许诺（promise），是 C++ 中一个陈旧（但仍然鲜为人知）的概念；在扩展了的新版 LinAlg.shar 中，它焕然一新。新版本的内容肯定更广：现在包括 Hooke-Jeeves 多维优化，在均匀网格或任意网格上的 Aitken-Lagrange 插值，还有 SVD，即矩形矩阵的历史悠久的奇异值分解，并把它应用于最小二乘问题、矩阵的（伪）逆和线性方程组的正则化解。README 文件更详细地说明了这些变化，包括新获得的可移植性：LinAlg 代码无须改动，就能在 UNIX 上（用 gcc）和 Mac 上（用 CodeWarrior 7/8）编译。新版本有更多的“许诺”（双关是有意的）和迭代器，本文要谈的正是它们。

提醒一下，惰性矩阵根本不是矩阵，而只是怎样制作矩阵的“配方”（许诺）。与整个矩阵相比，许诺显然很小。所以，把惰性对象作为函数的结果返回，或者把它传来传去，都很#emph[快]，也很方便。只有在真正需要的时候和地方，才铺开整个矩阵。例如，

```cpp
Matrix haar = haar_matrix(9);
```

`haar_matrix` 是#emph[类]，而不是简单的函数。不管它看上去多么像返回一个（512x512 的）矩阵，其实大不一样。`haar_matrix()` 构造的是 `LazyMatrix`，一个只有几个字节长的对象。特殊的构造函数 `Matrix(const LazyMatrix& recipe)` 依照配方，就地制作出 Haar 矩阵。完全没有移动任何矩阵元素！

矩阵许诺的另一个例子是

```cpp
test_svd_expansion(const Matrix&);
REAL array[] = {0,-4,0,  1,0,0,  0,0,9 };
test_svd_expansion(MakeMatrix(3,3,array,sizeof(array)/sizeof(array[0])));
```

这里的 `MakeMatrix` 是 `LazyMatrix`，它许诺交付一个矩阵，用指定的数组来填充。函数 `test_svd_expansion()` 强制这个许诺：编译器创建临时矩阵，用 `LazyMatrix` 的配方来填充它，再把它传给 `test_svd_expansion()`。函数一返回，就丢弃临时矩阵。这一切都在幕后进行。当然，本来可以保存这个临时矩阵，但这个例子中实在不需要它，我们甚至懒得给它取名字。

许诺与迭代器配合得非常好：

```cpp
class square_add : public LazyMatrix, public ElementAction
{
  const Vector &v1; Vector &v2;
  void operation(REAL& element)
            { assert(j==1); element = v1(i)*v1(i) + v2(i)*v2(i); }
 void fill_in(Matrix& m) const { m.apply(*this); }
 public: square_add(const Vector& _v1, Vector& _v2) :
    LazyMatrix(_v1.q_row_lwb(),_v1.q_row_upb(),1,1),
    v1(_v1), v2(_v2) {}
};
Vector vres = square_add(v2,v3);
Vector vres1 = v2;
vres1 = square_add(v2,v3);
```

这里的 `square_add` 许诺交付一个向量，它的元素是另外两个向量的元素的平方和。强制这个许诺的，或者是 `Vector` 的构造函数，或者是对另一个向量的赋值（在后一种情形下，会检查许诺的维数是否与目标的维数相容）。不论哪种情形，新向量的元素都是“就地”计算的，从不分配或使用任何临时存储。迭代也在“幕后”进行，用户不必操心下标范围检查之类的事。

不足为奇，懒惰得到了回报：返回惰性对象，比吐出对象本身的传统方法快一倍（SunSparc20，66MHz）；见简单的基准 `sample_adv.{cc,dat}`。

在#emph[许多]方面，C++ 的惰性矩阵都起着 Scheme、ML 等语言中“闭包”的作用。的确，惰性对象含有过程（配方）和调用过程时所处的“环境”。简单地说，环境就是配方的参数。与 Scheme 的闭包一样，环境是在作出许诺的那一刻，即在运行时“捕获”的。我必须承认，这种“捕获环境”比看上去要棘手一些。例如，`haar_matrix()` 需要的环境很简单，就是要制作的 Haar 矩阵的大小（其实是阶数）；捕获一个整数值当然不难。而 `square_add()` 则需要两个向量（加数）作为环境。可以按值捕获，也可以按引用捕获。可想而知，后者效率最高，但照例是有代价的……如果创建惰性对象是为了从文件中读取某些东西，那么整个文件就是环境，按值捕获它可是件大事。如果取引用，就必须担起责任，在许诺兑现之前不去弄乱文件。

顺便说一句，如果按引用捕获某个“环境”变量，就有机会修改所引用的变量。也就是说，这个数据项的作用，就像允许真正嵌套函数的语言中“外层作用域”的普通变量。要防止任性的配方修改“外层作用域”的数据也很容易：只需按 `const` 引用来捕获。所以，C++ 闭包额外拥有访问控制。另一方面，Scheme 的 promise 具有记忆化（即“缓存”算出的值）。很容易把这个特性加到 C++ 的许诺上，不过我至今还没有遇到需要它的情形。

向量许诺对许多数值算法来说是一大福音，特别是那些计算出全新的向量或矩阵并#emph[返回]它们的算法。例子之一是求解超定的线性方程组（在最小二乘的意义上）：

```cpp
SVD svd(A);
cout << "condition number of matrix A " << svd.q_cond_number();
Vector x = SVD_inv_mult(svd,b);         // Ax=b 的解
```

最后一个函数用（可能非方的）矩阵 A “左除”向量 b。因为这个函数（其实是构造函数）只返回对这个除法的许诺，实际的计算在需要时才进行（在主函数中构造新向量的时候）。注意，b 不必只是向量，也可以是有好几列的矩阵。

我很想把 `Matrix` 类“模板化”。这对矩阵迭代器特别有意义（这里说的不是 STL 的迭代器，而是自己迭代自己的迭代器）。目前，`apply()` 等矩阵和向量的迭代器用抽象类实现，效率相当低。有了模板，就能“内联”地完成整个迭代。不过，最优雅的解法需要成员函数模板，而 gcc 2.7.2 和 CodeWarrior 8 都不支持。再说，gcc 对模板至今还不太热心……

无论如何，我确信这种“许诺”的东西非常妙：它使计算与使用引用计数、“写时复制”赋值等的计算同样高效，却没有它们的开销，而且所用的手段#emph[简单得多]。此外，与 STL 迭代器不同，“自然”迭代器不必携带和检查状态信息（而且它们在“可信”的环境中工作）。如果有人问起，我可以（而且很可能会 ;)）更详细地高谈阔论一番。

LinAlg 软件包本身可从 netlib（例如 #link("ftp://netlib.att.com/netlib/c++/lin_alg.shar.Z") 或其镜像）取得。为方便起见，我准备了 Mac 档案 `/info-mac/dev/lib/lin-alg-cpp.hqx`；它的源代码完全相同，测试运行的输出略有不同（由于 SunSparc 与 PowerPC 的浮点编译和计算有差别），另有 CodeWarrior 工程和编译好的 PowerMac 库。两个档案都是自足的！

新的 README 文件（带有变更日志）可以单独取得：#link("https://okmij.org/ftp/LinAlg.README.txt")（后来的 4.4 版已收入本文集的《LinAlg：数值数学类库使用说明》）
