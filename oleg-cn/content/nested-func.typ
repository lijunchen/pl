#import "../common.typ": *

= 在局部上下文中迭代的妙法：C++ 中的嵌套函数 <oleg-nested-func>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/nested_func.txt")[Cool way of iterating in a local context; nested functions in C++] 与 #link("https://okmij.org/ftp/cpp-digest/more_nested_func.txt")[local procedures and natural iterators in C++ \[absurd example\]]，分别于 1994 年 12 月 6 日发布在新闻组 comp.lang.c++ 上，1995 年 9 月 7 日发布在 comp.sys.mac.programmer.tools 和 comp.sys.mac.programmer.misc 上。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#nested-func")[Cool way of iterating in a local context]（已收入本文集的《C++ 帖子选集》）。]

== foreach() 式的迭代器

简而言之，本文谈的是写出十分一般的 `foreach()` 式迭代器的一种办法。迭代器在迭代函数自己的（局部）环境里调用它，#emph[用不着]强制转换成 `(void *)` 再转回来，不会引起名字冲突，也用不着暴露私有部分。我完全明白，下面#emph[长长的]引言将严重考验读者的耐心，对此深表歉意。不过我仍希望在最后能把要点讲清楚。顺便说一句，如果动作函数完全定义在另一个函数的#emph[内部]，迭代器用起来就格外干净利落。这其实是可能的，我会炫耀一个例子。

假定有一个（复杂的）对象，如矩阵、图像、树、容器等。还有一个函数，如

```cpp
void traverse(const Matrix& matrix, void (*action)(int & el));
```

它以某种（但愿非常优化的）方式遍历矩阵，对遍历到的每个元素（假定为 `int`）调用 `action`，作某种动作。顺便说一句，著名的 `qsort()` 函数就是这种迭代器的一个不那么起眼的例子。如果我们只需要（比如说）遍历矩阵，把每个元素平方，这就非常好用。元素的平方是相当上下文无关的操作，我是说，只需要元素本身，别无他求。打印每个元素其实要复杂一些，不过幸好 `stdout`（或 `cout`）是在一个非常全局的“上下文”中声明的（存在的），人人都能访问和使用。但假定需要把每个元素写入文件或流（它可以说是“局部的”，也就是说，创建、打开和关闭全都在某个函数内部进行），或者想求所有遍历到的元素之和。这时，`action` 函数明确地需要某种“局部”上下文，事情就有点纠缠不清了。看来常见的应对办法有两种：把它们变成全局的，或者随身携带一个指向局部环境的指针。下面是代码片段（例子平凡，请见谅）。

把局部环境变成全局的：

```cpp
static int sum;
void sum_action(int & el) { sum += el; }

int add_up(Matrix& matrix)
{
  sum = 0;
  traverse(matrix,sum_action);
  return sum;
}
```

注意，累加器 `sum` 在#emph[逻辑上]是 `add_up()` 的局部变量：`add_up()` 一结束，它就没有意义、没有用处了。把累加器变成全局的，实在看着别扭（而且可能造成名字冲突等等）。总之，这样不妙。

摆弄指针。这时需要修改 `traverse()`，让它再接受一个参数，这个参数常常叫作 `args`、`refcon` 等：

```cpp
void traverse(const Matrix& matrix, void (*action)(int & el), void * refcon)
{
  int el; for(....) { action(el,refcon); }
}

struct sum_env { int sum; }
void sum_action(int & el, void* env) { ((sum_env*)env)->sum += el; }
int add_up(Matrix& matrix)
{
        sum_env env; env.sum = 0;
        traverse(matrix,sum_action,(void*)&env);
        return env.sum;
}
```

这种技术常用于 GUI 编程：窗口、对话框等都有专门的槽，用来存放 `refcon` 即“用户数据”指针。Borland 的 `Container::forEach()` 也是一路货色。它看上去稍好一些，至少环境现在真正是 `add_up()` 的局部变量了。不过，作为结构的名字，`sum_env` 是“全局的”，可能与其他结构或类的名字冲突。而最大的麻烦，在于把 `(sum_env *)` 强制转换成 `(void *)` 再转回来。这里没有类型检查，`sum_action()` 无从确保它得到的 `(void *)` 指针真的指向 `sum_env` 类型的东西。

最近，我偶然发现一种办法，能使事情看上去更干净。没有名字冲突，局部的东西始终保持私有，没有初始化（或忘记初始化）的问题，等等。下面的片段取自一个实际的、#emph[能工作的]程序：

```cpp
                                // 这个类描述对遍历到的 OctTree 节点
                                // 要执行什么动作。
                                // 它充当“动作”的工作环境
class TraverseAction
{
public:
  TraverseAction(void) {}
  virtual ~TraverseAction(void) {}
                                // 接受 OctTree 节点的引用，
                                // 使用它或修改它
  virtual void handle_node(int & node) = 0;
};

void LaplOctPyrIO::traverse(const short * offsets, TraverseAction& action)
{
  for(...)
  { .... int * knode_ptr;
    action.handle_node(knode_ptr[offsets[0]]);
   ..... }
}

void LaplOctPyrIO::save_offset_nodes(const short * offsets)
{
  class HistogramBuildAction : public TraverseAction
  {
    int total_node_count;
    int zero_node_count;
  public:
    Histogram histogram;
    HistogramBuildAction(void) : histogram(-600,600), zero_node_count(0),
                                 total_node_count(0) {}
    ~HistogramBuildAction(void) {}
    void handle_node(int & node)
    {
      total_node_count++;
      if( node == 0 )                   // 先不把 0 节点放入直方图，
      {                                 // 等到出现非零节点
        zero_node_count++;              // 再说
        return;                         // 这样，末尾的零就不会
      }                                 // 进入直方图
      for(; zero_node_count > 0; zero_node_count--)
        histogram.put(0);               // 放入推迟了的零节点
      histogram.put(node);
    }
    int q_trailing_zeros(void) const    { return zero_node_count; }
    int q_total_nodes(void) const       { return total_node_count; }
  };

  HistogramBuildAction hist_built;
  traverse(offsets,hist_built);
  long no_nodes_written = hist_built.q_total_nodes() -
                          hist_built.q_trailing_zeros();
  .....
}
```

就是这样。可以看到，没有强制转换。（表面上）甚至没有函数指针，一切都通过虚函数来做。抽象类 `TraverseAction` 只提供接口，即最起码的“局部”上下文（以及一个隐藏的虚函数指针）。派生类可以在上下文中加入任何东西。类 `HistogramBuildAction` 是函数的“局部”类。看一眼（比如说）析构函数经过改编的名字

```
__$_Q312LaplOctPyrIO17save_offset_nodes20HistogramBuildAction
```

就全明白了：函数名是它的一部分！所以，别的函数可以用完全相同的名字 `HistogramBuildAction` 声明一个（不同的）类，这丝毫没有问题，不会有名字冲突！

最后，请看 `HistogramBuildAction::handle_node()`：这个函数完全写在另一个函数#emph[内部]！诀窍就在这里：“局部”类中的内联函数，其实就是嵌套函数。嵌套函数是 C 与 Pascal 最明显的区别之一，正是这一点使 C 在某种意义上比 Pascal “简单得多”。而 C++ 正在迎头赶上。而且这一切#emph[真的]管用，我是说，能编译（gcc 2.5.8），也能运行。顺便说一句，由于可以声明嵌套类（虽然 gcc 2.5.8 对它们不太热心），也就有可能在函数中的函数中再定义函数，等等。

== 局部过程与自然迭代器：一个荒唐的例子

我在这个新闻组的上一篇帖子中，用了整整一段来高喊 `grayimage_classlib` 中的自然迭代器和 C++ 中的“嵌套”函数有什么优点，却没有拿出一丁点代码来支持这些说法。这显然是疏忽，现在我来补救。可惜，代码补丁的分量看来超过了原来的消息 :-(。帖子很长，请见谅。

我所说的“嵌套”函数，是指局部过程，即“可以嵌在另一个过程内部的小型专用过程。它们干净利落，不会把接口弄得乱七八糟”。这段话是我从 MacTech 上抄来的，说话的人声称，关于 ObjectPascal，他唯一怀念的就是局部函数。原来，在 C++ 中也可以作类似的嵌套。“自然”迭代器，是迭代器对你迭代，而不是你对它迭代。有点像传给 `qsort()` 的函数：你只需处理#emph[给]你的#emph[当前]元素，其余的（迭代、重排、终止条件等）都交给 `qsort()`。`PixelAction` 也是如此，只不过在受到迭代的同时，你还能保持某种局部环境，而不必使用（滥用）静态变量。当然，这些 iteratee 还不是 Scheme 或 Dylan 中那种成熟的局部过程或闭包，不过已经#emph[相当]接近了。

下面的代码片段取自能工作的代码，即 `grayimage_classlib` 的 Mac 版。它是一个 `IMAGE` 方法的实现，在窗口中显示灰度图像（使用屏幕外缓冲区来绘图）。也许很难相信，但我真的#emph[不是]有意把代码写得这么怪；有些事就是这样发生的。不过它能工作，而且在某种意义上#emph[真的]炫耀了 C++ 方法的“嵌套”，有人大概会说，到了荒唐的地步。总之，可以开始数嵌套的层数，匹配花括号了……

```cpp
void IMAGE::display(const char * title) const
{
  struct ImageWindow : public OffScreenWindow
  {
    ImageWindow(IMAGE& image, const char * title)
       : OffScreenWindow((ScreenRect)image,title,40)    // 40 是灰度 CLUT 的标识
    {
                        // 把像素从 IMAGE 移到屏幕外的 pixmap
                        // 注意，pixmap 的各行可能有填充，
                        // 多达 off_to_next_row 字节。所以
                        // 逐行移动像素时，需要跳过填充
        class ImageToPixMap : public PixelPrimAction
        {
          PixMapHandle pixmap;
          char * pixp;
          const card height, width, off_to_next_row;
          card  curr_row, curr_col;
          void operation(GRAY& pixel)   // 把像素放入 pixmap[row,col]
          {
            *pixp++ = pixel;
            if( ++curr_col >= width )
              curr_col = 0, curr_row++, pixp += off_to_next_row;
          }
          public:
            ImageToPixMap(OffScreenWindow& window)
            : pixmap(window.get_pixmap()),
              height(window.height()),
              width(window.width()),
              off_to_next_row(window.bytes_per_row()-window.width()),
              curr_row(0), curr_col(0)
            {
              assert( LockPixels(pixmap) );
              pixp = GetPixBaseAddr(pixmap);
            }
            ~ImageToPixMap(void)
            {
              assert( curr_row == height && curr_col == 0 );
              UnlockPixels(pixmap); pixmap = 0;
            }
        };
        image.apply(ImageToPixMap(*this));
      }
  };

  ImageWindow image_window(*this,title);
  image_window.handle();
}
```

顺便说一句，这只是一个函数。这个片段所出自的完整代码已提交给 info-mac。
