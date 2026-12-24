#import "../common.typ": *

= LLDB 中的动态类型 <matklad-lldb-dynamic-type>

#note[原文：#link("https://matklad.github.io/2017/10/21/lldb-dynamic-type.html")[Dynamic types in LLDB]，2017 年 10 月 21 日发布。]

如果你想知道调试器是怎样工作的，我建议读一读 Eli Bendersky 的#link("https://eli.thegreenplace.net/tag/debuggers")[调试器系列文章]。不过我自己读完之后，还有一个问题没有得到解答：如果一个类的类型只有在运行时才知道，调试器怎么能显示它的字段呢？

== 例子

考虑这样的情形：有一个 `A*` 类型的指针，它在运行时指向 `A` 的某个子类型的值。调试器能显示实际类型的字段吗？原来，像下面这样的情形，它完全应付得来！

```cpp
struct Base { ... };

struct Derived: Base { ... };

void foo(Base& x) {
    // 这里的 `x` 可能是 `Derived`，也可能是 `Base`。
    // 那么调试器怎样显示 `Derived` 的字段呢？
}
```

== DWARF

会不会是 DWARF 中含有动态类型的信息？看一看 DWARF 就会发现，里面有 `Base` 和 `Derive` 两个类型的布局信息，还有参数 `x` 的条目，说它的类型是 `Base`。这很合理：不到运行时，我们并不知道 `x` 是 `Derived`！所以，调试器必须设法动态地弄清变量的类型。

== 没有魔法

和往常一样，这里没有魔法。以 LLDB 为例，它内置了关于 C++ 语言的知识，所以能在运行时检查类型。具体说来，负责此事的是 `LanguageRuntime` 这个 LLDB #emph[插件]，其中有一个有意思的函数 #link("https://github.com/llvm-mirror/lldb/blob/bc19e289f759c26e4840aab450443d4a85071139/include/lldb/Target/LanguageRuntime.h#L82")[`GetDynamicTypeAndAddress`]，它的任务是查看值的表示，得到其真实类型，并在必要时调整指针（别忘了，有多重继承时，类型转换可能会改变指针的值）。

这个函数针对 C++ 语言的实现，在 #link("https://github.com/llvm-mirror/lldb/blob/bc19e289f759c26e4840aab450443d4a85071139/source/Plugins/LanguageRuntime/CPlusPlus/ItaniumABI/ItaniumABILanguageRuntime.cpp#L185")[ItaniumABILanguageRuntime.cpp] 中。虽然 C++ 不像 C 那样有标准化的 ABI，但在所有非 Windows 平台上，几乎所有编译器都使用一种#link("http://refspecs.linuxbase.org/cxxabi-1.83.html")[特定的 ABI]，它有个让人摸不着头脑的名字：Itanium（得名于一种如今实际上已经消亡的 64 位 CPU 架构）。
