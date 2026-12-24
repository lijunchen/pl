#import "../common.typ": *

= 类中的不透明基类与变量：权宜之计、建议和梦想 <oleg-opaque-classes>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/opaque.txt")[Opaque bases/variables in a class: kludges, suggestions, and dreams]，1994 年 6 月 14 日发布在新闻组 comp.lang.c++ 上。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#opaque-variables")[Opaque bases/variables in a class]（已收入本文集的《C++ 帖子选集》）。]

最近有人讨论私有变量的访问问题。这里谈一个相关的题目（抱歉，不是#emph[那么]相关）。

来看下面的玩具类 `foo`，它在文件 `foo.h` 中声明，内部构造在文件 `foo.cc` 中，并用在文件 `main.cc` 中：

```cpp
// 定义文件 foo.h：
class foo
{
  private:
        FILE *fp;
        int item;

  public:
        foo(const char * file_name);
        ~foo(void) {}
        void write(void) const;
};

// 实现文件 foo.cc：
#include <stdio.h>
#include "foo.h"

foo::foo(const char * file_name) : item(0)
{ assert( fp = fopen(file_name,"w") ); }

void foo::write(void) const
{ assert(fwrite((void *)&item,sizeof(item),1,fp) == 1); }

// 使用它的文件 main.cc：
#include "foo.h"
#include <stdio.h>

main(void)
{
  foo a_foo("foo_file");
  a_foo.write();
}
```

可以看到，`fp` 是类 `foo` 的私有变量，这个类的所有 I/O 都在内部进行，`main.cc` 自己并不使用文件。然而，`main.cc` 必须 `#include <stdio.h>`，仅仅是为了定义 `foo` 的私有声明中用到的 `FILE`。注意，`stdio.h` 里的东西相当多，处理起来要花些时间，而且对 `main.cc` 毫无用处，因为它一样也没有用到。

好在 `struct FILE` 只通过指针来引用，所以可以玩下面的花招：

```cpp
// 文件 foo.h，第 2 版：
class foo
{
  private:
#ifdef _stdio_h
        FILE *fp;
#else
        void * fp;
#endif
        int item;

  public:
        foo(const char * file_name);
        void write(void) const;
};
```

文件 `foo.cc` 保持不变，但不再需要在 `main.cc` 中 `#include <stdio.h>`。所以，如果 `main.cc` 不使用 stdio，就连 `stdio.h` 都不必包含。这样编译更快，看上去也更酷：不包含不使用、不需要的东西。

在下面的例子中，情况就复杂了：

```cpp
// 文件 foo.h，第 3 版：
class foo: private ofstream
{
        int item;
  public:
        foo(const char * name);
        void write(void);
};

// 文件 foo.cc，第 3 版：
#include <fstream.h>
#include "foo.h"

foo::foo(const char * name) : ofstream(name), item(0) {}
void foo::write(void) { *this << item; }
```

这里，类 `foo` 的所有 I/O 同样在内部进行，也就是通过显式定义的方法 `write()`；（任何使用 `foo` 的函数）都不可能访问类 `foo` 的 `ofstream`。可是，`main.cc` 仍然#emph[必须]包含 `fstream.h`（要处理的东西可#emph[不少]），因为要构造类 `foo` 的对象，编译器需要知道 `ofstream` 对象的大小，哪怕代码中没有用到该对象本身。而且，后果远不止是包含不必要的东西所造成的开销和一般意义上的不够酷：如果有一天有人摆弄类 `ofstream` 的行为，比如给它加上新的方法，我们就应当重新编译 `main.cc`（因为从形式上说，它依赖于 `fstream.h`）。但实际上，我们反正不能使用 `ofstream` 的这个新方法，所以并没有真正的（“行为上的”）依赖。当然，如果（因为有人摆弄流库而）改变了 `ofstream` 的大小，仍然需要重新编译 `main.cc`。

好吧，可以费九牛二虎之力，写成下面这样：

```cpp
// 文件 foo.h，第 4 版：
class foo
{
#ifdef _fstream_h
  ofstream& my_fstream;
#else
  char& my_fstream;
#endif

  int item;
  public:
        foo(const char * name);
        ~foo(void);
        void write(void) const;
};

// 文件 foo.cc，第 4 版：
#include <fstream.h>
#include "foo.h"

foo::foo(const char * name) : my_fstream(*(new ofstream(name))), item(0) {}
void foo::write(void) const { my_fstream << item; }
foo::~foo(void) { delete &my_fstream; }
```

这里仍然只通过引用来提到 `ofstream`，而引用总是只占 4 字节（在 UNIX 上）。所以，即使有人改变了 `ofstream` 的定义，也仍然不需要重新编译 `main.cc`，因为 `main.cc` 中没有直接使用 `ofstream`。可喜的是，引用的大小不依赖于它所引用的对象的大小。我们甚至不再需要在 `main.cc` 中 `#include <fstream.h>`。当然，上面的代码（第 4 版）显然是权宜之计（人人都会对它发出嘘声）。不过它是管用的权宜之计，我曾经写过类似的东西，工作得很好，尽管不酷。#footnote[译注　这种把实现藏在指针或引用后面的手法，后来以“pimpl 惯用法”（又称“编译防火墙”）闻名。]

我的愿望是：设想不必用 cpp 来玩这些把戏，因为编译器会替我做类似的权宜之计。设想 C++ 中有一个关键字 `opaque`。

那么，如果写

```cpp
class foo {
        opaque XYZ * bar;
}
```

而 `XYZ` 没有定义，编译器就不会对我发脾气，只要在该编译单元中没有引用 `bar`。既然反正不用这个指针，编译器又何必在乎它的确切类型呢？把这个建议再推进一步，为什么不希望编译器把

```cpp
class foo: opaque private Bar
{
};
```

解释为

```cpp
class foo {
        opaque Bar& bar;
};
```

呢？当然，其实还需要再摆弄一番，但这全都可行：事实上，虚基类有时就是以类似的方式实现的。我们会损失一点效率，不能有使用 `Bar`（或 `bar`）的内联方法；但是减少了依赖，也省去了对“不必要的” `#include` 的处理（在我遇到这种情况的一个真实例子中，`#include` 真的要花不少时间，有时还会产生冲突，编译器就噎住了）。

再说一个异想天开的愿望：我梦想有朝一日，C++ 会摆脱 .h 文件，而来谈论标准上下文（甚至是标准上下文或环境的各个层次），类似于 Algol 68 的做法。我指的是一个高效的数据库，存放类（以及各种函数）。编译器需要特定的类或对象的声明或描述时，就去查询，不必把整个数据库载入。与普通的预编译头文件不同，一个声明改变时，不必重建数据库；数据库可以允许重复（用某种机制来消除歧义，不论是 PATH 还是项目标签）；数据库还可以区分两种改变：一种影响对象的大小，另一种（如增加或改动成员函数）本质上不“改变”对象本身，而只改变它的行为。［免责声明：这只是个梦，不必合乎逻辑，也不必可行。］
