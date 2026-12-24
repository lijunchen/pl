#import "../common.typ": *

= 在 C++ 中把 `(char *)` 神奇地转换成 Pascal 字符串 <oleg-type-conv-magic>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/type_conv_magic.txt")["Magical" conversion from (char \*) to Pascal string in C++]，1994 年 5 月 31 日发布在新闻组 comp.sys.mac.programmer 上。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#type_conv_magic")[Transparent incorporation of MacOS data structures into C++]（已收入本文集的《C++ 帖子选集》）。]

最近有人讨论怎样把 C 字符串转换成 Pascal 字符串，并对结果作正确的强制转换。我想也来凑个热闹。

首先，定义下面的类：

```cpp
class Pstr              // Pascal 字符串，这只是类型转换
{
  Str255 pas_string;
public:
  Pstr(const char * c_str);
 ~Pstr(void) {}
  operator unsigned char const * () { return pas_string; }
};

                                // 用来从 C 字符串“隐式地”转换成
Pstr::Pstr(const char * c_str)  // Pascal 字符串
{
  strncpy((char *)pas_string,c_str,sizeof(*this)-2);
  CtoPstr((char *)pas_string);
}
```

此后就可以这样写：

```cpp
char * title = "some title";
this_window = NewWindow(nil,rect += window_offset,(Pstr)title,....etc)
```

就是#emph[这么]简单：只要在 C 字符串前面加上 `(Pstr)`，它就神奇地转换成 Pascal 字符串，并且“作了”正确的强制转换，同时原来的 C 字符串完好无损。

依我的理解，`(Pstr)title` 应当应用构造函数 `Pstr::Pstr(const char * c_str)`，从 `title` 创建一个 `Pstr` 类型的对象。由于 `NewWindow()` 要求第三个参数是 Pascal 字符串，就会应用运算符 `unsigned char const *`，它给出的恰好就是 `NewWindow()` 所要的东西。它实际上是这样工作的（这是偷看 Symantec C++ 编译器生成的目标代码得知的）：编译器在栈上分配 256 字节，把 C 字符串复制到那里，调用 `CtoPstr()`，然后把这个临时的 Pascal 字符串的地址压入栈中，供 `NewWindow()` 使用。`NewWindow()` 返回之后，就丢弃为 Pascal 字符串分配的临时空间（请注意，只要增大 A7 就行）。在我看来，这正是我想要的：把 C 字符串转换成 Pascal 字符串，而不弄乱 C 字符串。

同一个想法还可以再用：

```cpp
class ScreenRect : public Rect
{
public:
  ScreenRect(const Rect& rect)   { *this = *(ScreenRect *)&rect; }
  ScreenRect(const rowcol& heightwidth);
  ~ScreenRect(void) {}
  ScreenRect& operator += (const int offset);
  operator Rect * (void) { return this; }
  void print(const char * title = "") const;
};
                                // 创建给定高度和宽度的矩形，
                                // 放在原点
ScreenRect::ScreenRect(const rowcol& heightwidth)
{
  left = top = 0;
  bottom = heightwidth.row();
  right  = heightwidth.col();
}

                                // 把矩形沿 X 和 Y 方向
                                // 移动同样的距离
ScreenRect& ScreenRect::operator += (const int offset)
{
  top += offset; bottom += offset; left += offset; right += offset;
  return *this;
}
```

于是可以写

```cpp
ScreenRect sub_horizon(q_bounds());
sub_horizon.print("sub horizon");
EraseRect(sub_horizon);
```

或者更疯狂一点：

```cpp
ScreenWindow::ScreenWindow(ScreenRect rect, const char * title)
{
        const int window_offset = 100;          // 不能为 0，也不能太小！
        this_window = NewWindow(nil,rect += window_offset,(Pstr)title,...
}
```

所以，所有的 QuickDraw 函数都#emph[自动]接受 `ScreenRect`，就像它是 `Rect *` 一样。这样，就可以围绕 QuickDraw（及其他操作系统）的所有数据类型构建 C++ 类，同时仍然能对这些新的“对象”使用原来的 QuickDraw 函数。我已对几种操作系统数据类型这样做了，如果有人感兴趣，我可以发布出来。

顺便说一句，这一切都是完全合法的 C++，到处都能工作。本文中的代码片段都取自实际能工作的程序。它能用 Symantec C++ 6.0、6.0.1 和 7.0 版编译。
