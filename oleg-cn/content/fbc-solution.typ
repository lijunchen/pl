#import "../common.typ": *

= 脆弱基类问题的一种解法 <oleg-fbc-solution>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/FBCSolution.txt")[A solution to a Fragile-Base Class Problem]。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#FBCSolution")[A solution to a Fragile-Base Class Problem]（已收入本文集的《C++ 帖子选集》）。]

即使在基类中加入虚函数，也有可能让类派生树中至少相当大的一块安然无恙。这种技术要求我们在构造层次结构时遵守一定的规矩；作为回报，它保证了，要让对基类的修改生效，只需重新编译最顶层的那个类。层次结构的其余部分（也许已经编译成一组各自独立的库）可以照旧使用。

下面的情景说明这种技术。

== 第一幕：最初的布局

供应商 A 发行 C++ 流库，其中实现了 `Filebuf` 和 `Strstream` 等类。库的接口是 `iostream_v1.h`，编译好的代码在 `iostream_v1.o` 中。

供应商 B 使用 C++ 流库（供应商 A 发行的 iostream_v1），构建了事务服务，即类 `transaction_fofstream`。这个类给普通的 C++ 文件流加上了提交和撤回功能。

`transaction_fofstream` 把所有传入的信息重定向到内存缓冲区；只有在用户调用 `commit()` 时，才把积累的所有数据写入目标文件。

供应商 B 把软件包作为“库”（目标文件）“`transstream_v1.o`”发行，接口是“`transstream_v1.h`”。

用户取得这两个库，用在自己的代码即模块 `root_v1.cc` 中。他从 `transaction_fofstream` 派生类 `MyTransaction`，把 `MyTransaction` 实例化，用作可提交的输出流。这样，类层次结构如下：

```
MyTransaction （用户创建并最终使用的类）

transaction_fofstream （供应商 B 在 transstream_v1
                软件包中发行）
  - 实现 commit() 和 backoff()

Strstream （供应商 A 在 iostream_v1 软件包中发行）
  - 提供方法 str()、pcount()、freeze()，以及
   标准的 iostream 应用器，即一套运算符 <<
```

要演出第一幕，请输入

```bash
make v1
```

它构建供应商 A 的“库”、供应商 B 的“库”和用户的可执行代码。

== 第二幕：升级

现在假定供应商 A 决定增强他的库，使它是线程安全的。为此，他给 `Strstream` 类加了一个互斥锁，使线程能够独占地访问流的缓冲区。为了使设计更灵活，供应商还加了一个虚函数来操作这个互斥锁，这样派生类就能知道控制已经进入或即将进入临界区。供应商不应当修改已有的 `Strstream` 类，而应当创建它的一个新的、扩展了的版本（见“`strstream_v2.h`”）。这就是必须遵守的规矩。

供应商把这个补丁作为编译好的代码“`strstream_v2.o`”发行，接口在“`strstream_v2.h`”中描述。由于补丁与旧代码没有任何名字冲突或其他冲突，供应商也完全可以把补丁随 iostream 库的新版本一起发行。

由于原有的功能丝毫没有改变，用户原来的代码 `root_v1.cc` 照旧可以编译和运行，不必作任何修正。

不过，假定用户想利用 iostream_v2 库新的多线程能力。他只需做一件事，就是修改自己最顶层的类 `MyTransaction`（见 `root_v2.cc`）。这样，类层次结构就变成

```
MyTransaction （用户创建并最终使用的类）

transaction_fofstream （来自原来的 transstream_v1 软件包）
  - 实现 commit() 和 backoff()

strstream_v2 （供应商 A 的更新）
  - 加入互斥锁，作为私有数据成员
  - 重新实现 Strstream 的方法 str() 和 freeze()，
    在流“冻结”时锁住流的缓冲区
  - 加入虚方法 lock()，用来操作互斥锁

Strstream （来自原来的 iostream_v1 软件包）
  - 提供方法 str()、pcount()、freeze()，以及
   标准的 iostream 应用器，即一套运算符 <<
```

注意，`strstream_v2` 实际上取代了旧的基类 `Strstream`。类 `transaction_fofstream` 提交事务时，流在此期间就锁住了。注意！虽然 `transaction_fofstream` 的功能增强了，这个类本身却#emph[不]需要任何修改，也#emph[不]需要重新编译。用户继续使用供应商 B 原来的软件包的二进制形式。其实，用户手里连任何一个库的源代码都没有。

== 结论

类层次结构中的基类扩展了新的数据成员，覆盖了虚方法，甚至加入了新的虚函数，这时仍然有可能不必重新构建整个层次结构。类派生树上相当长的一枝，都可以免去重新编译。

要亲眼看到这一切，请输入

```bash
make v2
```

它构建供应商 A 的补丁库，再运行利用该补丁的用户代码。供应商 B 的库可以照旧使用，不需要重新编译。
