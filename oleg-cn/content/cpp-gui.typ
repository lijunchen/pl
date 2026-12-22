#import "../common.typ": *

= 为什么 C++ 不太适合 GUI 程序设计 <oleg-cpp-gui>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/CPP-GUI-mismatch.html")[Why C++ is not very fit for GUI programming]，作者最后更新于 1999 年 11 月 5 日。]

在 MacHack'95（The 10th Annual Conference for Leading Edge Developers）上发表的一篇论文和所作的一场报告 \
密歇根州 Southfield，1995 年 6 月 22–24 日

== 摘要

本文无意挑起圣战，只是列举作者在开发 GUI 类库时碰到的几处恼人的 C++ 胎记。C++ 对类、实例和层次结构的看法，与控件、窗口部件、窗口类和子窗口这些 GUI 概念看似近在咫尺，诱人得很；然而 C++ 的面向对象模型与窗口系统的面向对象模型并不相同。C++ 设计成一门“静态”语言：名字按词法定作用域，类型静态检查，层次结构在编译时定义。屏幕对象则生来就是动态的：它们的寿命通常远远超出创建它们的过程或块；窗口部件的层次结构在很大程度上由布局、可见性和事件流决定。许多 GUI 的基本要素，例如窗口和控件的动态层次结构与几何层次结构、事件的广播和逐级上传，C++ 的句法和执行语义都不直接支持（或者只作为“例外”来支持——此处一语双关）。因此，C++ 的 GUI 代码只好模拟这些特性。结果是重复实现图形工具箱或窗口管理器的功能，代码膨胀，采用不安全的做法，放弃 C++ 的许多长处（如作用域规则和编译时类型检查）。本文列举 C++ 与 GUI 之间的几大痛处，并用简单的例子加以说明。

#line(length: 100%)

下面是一份带评注的清单，从最轻微的开始，列出 C++ 的 GUI 程序设计中似乎固有的一些麻烦。我是在用一个 C++ 类库包装 XVT 的平台无关图形工具箱时遇到这些问题的。看起来，这些陷阱和绕过它们的权宜之计相当常见，许多基于事件和回调的系统都有。

- 构造期间别 `CREATE`（至少别显示出来）
- 转递事件没有句法糖
- 层次结构的冲突
- 毁还是不毁，这是个问题
- 出了作用域
- 结论

== 构造期间别 `CREATE`（至少别显示出来）

C++ 的派生类覆盖父类的虚方法时，得记住：基类的构造函数执行期间，覆盖并不生效。如果涉及的对象是响应 GUI 事件的窗口部件，这个特性就格外恼人。假设设计 `Basic_Window` 类是为了在屏幕上创建并表示一个普普通通的黑白窗口：

```cpp
class Basic_Window {
public:
   Basic_Window(Rect rect) { gt_create_window(rect,visible,this); }
   virtual void handle_create_event() { set_background(WHITE); }
};
```

这里的 `gt_create_window()` 代表对底层图形工具箱的低层调用（例如 `xvt_win_create()`）。这个函数分配工具箱的数据结构，通知窗口管理器，登记 `this` 对象以接收事件，在上例中还会开始在屏幕上绘制窗口。

假设我们要实例化一个 `Basic_Window`，但背景是红色的。修改一个类的行为，正规的办法是从它派生，覆盖相应的虚方法。我们忍不住会这么写：

```cpp
class RedWindow : public Basic_Window {
   virtual void handle_create_event() { set_background(RED); }
public:
   RedWindow(Rect rect) : Basic_Window(Rect rect)       {}
};
RedWindow red_window(default_rect);
```

可惜，`red_window` 显示出来是#emph[白色]的，不是红色！要创建 `RedWindow`，得先构造父对象。`Basic_Window::Basic_Window()` 完成之后，`RedWindow` 的虚表才生效，`handle_create_event()` 方法才被覆盖，然后才执行 `RedWindow()` 构造函数。而 `Basic_Window()` 构造函数向图形工具箱登记了对象，工具箱立即开始向对象发送事件（例如 `CREATE` 事件）。这时 `Basic_Window()` 构造函数不一定已经执行完毕，因而虚方法的覆盖还没有发生，`CREATE` 事件就由 `Basic_Window::handle_create_event()` 处理了。`RedWindow` 类的虚表要等基类完全构造好才起作用，那时窗口已经在屏幕上了。到这时再改窗口的颜色，屏幕就会恼人地闪一下。

有两个简单的权宜之计。一是禁止任何构造函数向图形工具箱登记对象，这样事件处理就会推迟到派生类初始化完毕之后。如果构造函数非要登记事件监听者不可，至少也应当阻止绘制窗口，这样派生类在窗口展示给用户之前，还有机会改变窗口的外观。这些权宜之计管用，却总让人觉得不对劲。GUI 类库的作者要是违反了上面这些戒律，实际上就让库的使用者没法通过子类化修改类的行为。要设计一个（可重）#emph[用]的 GUI 类库，需要非凡的洞察力和远见。程序员还得记住，实例化一个窗口部件对象并不足以把它画到屏幕上，还要调用一个专门的方法才能真正显示它。

人们很容易把屏幕上的窗口部件看成内存中 GUI 应用程序对象的“脸面”。上面的讨论表明，屏幕对象和 C++ 对象之间的关系并没有这么直截了当：首先，它们出生时就是分开的。

== 转递事件没有句法糖

假设某个 GUI 类库有一个在窗口中显示图片的 `PictWindow` 类：

```cpp
class PictWindow {
   Picture picture;
public:
   virtual void repaint() { gt_draw_pict(picture);  }
   ...
};
```

我们想在上面叠加一个小矩形，框出图片的某个区域。为此，我们可以试着给 `PictWindow` 派生子类：

```cpp
class OvWindow : public PictWindow {
   Rect rect;
   virtual void repaint() { gt_draw_rect(rect); }
};
```

可惜，实例化 `OvWindow` 以后，我们只会在空白窗口里看到一个矩形，图片却没有了。由于 `OvWindow::repaint()` 覆盖了 `PictWindow::repaint()`，绘制窗口时后者永远不会被调用。`OvWindow` 应当这样实现：

```cpp
class OvWindow : public PictWindow {
   Rect rect;
   virtual void repaint() { PictWindow::repaint(); gt_draw_rect(rect); }
public:
   OvWindow(void) : PictWindow() {}
};
```

这里特意写出了 `OvWindow` 的构造函数，为的是强调 `OvWindow::repaint()` 方法应当像构造函数那样，先交给超类处理。的确，派生对象的构造函数先调用父对象相应的构造函数。`repaint()` 也应当这样先让给它的“叔叔”，也就是它所覆盖的基类方法。事实上，每个处理 GUI 事件的虚函数都应当“孝敬它的叔叔”。对象的构造可以看作向一个类发送“create”事件：C++ 编译器先把这个事件“递送”给基类，随后沿层次结构向下传播，依次执行相应的构造函数。GUI 事件的处理有类似的语义，却必须显式地写出来；C++ 在这种情形下不提供任何句法糖。

== 层次结构的冲突

在表示和实现 #emph[is-a] 层次结构方面，C++ 帮了大忙，提供了许多捷径。然而典型的可视对象——比如一个带有按钮、滑块、标签、文本区以及其他控件和子窗口的窗口——呈现的是容器式的 #emph[has-a] 层次结构。即便一个窗口部件#emph[看起来]像另一个的特化，用 C++ 的类派生层次结构来模拟，也可能太啰嗦、太低效。这是因为 GUI 的事件流更多地取决于可视对象的布局、可见性、附着和遮挡，而不是它们在 #emph[is-a] 层次结构中的尊卑次序。

以前面的例子为例：一个图片窗口，上面叠着一个小矩形。可以用两个各自独立的窗口部件来实现：一个图片部件，一个矩形部件。顾名思义，前者画图片，后者画矩形。我们把矩形部件配置成背景透明，叠放在图片部件上面。矩形部件起着 #emph[mixin] 的作用。两个部件各有自己的 `DRAW`、`MOUSE_DOWN` 等事件的处理程序。整个窗口需要重画时，窗口管理器先向图片部件、再向矩形部件发送 `DRAW` 事件。只有窗口的一部分需要重画时，窗口管理器只向受影响的部件发送 `DRAW` 事件。根据这个复合可视对象的哪一部分露了出来，可能两个部件都得处理 `DRAW` 事件，也可能只有其中一个要处理。

人们也许会忍不住用更有 C++ 味道的办法来实现上面的例子。的确，“带外框的图片”部件可以看作图片部件的特化。表面看来，这就提示我们应当从 `PictWindow` 窗口部件类派生，并覆盖 `repaint()` 方法：

```cpp
class OvWindow : public PictWindow {
   Rect rect;
   virtual void repaint()
      { PictWindow::repaint();
        if( rect_needs_repainting() ) gt_draw_rect(rect); }
   ...
};
```

`OvWindow::repaint()` 方法应当先调用基类 `PictWindow` 中相应的方法，然后画矩形。发给这个“带外框的图片”窗口的每个 `DRAW` 事件，都要调用 `OvWindow::repaint()` 来处理，不管窗口实际上是哪一部分需要重画。`OvWindow::repaint()` 可以不论如何都画出矩形；如果没有必要，窗口管理器会把矩形裁掉。更讲究的实现里，`repaint()` 方法也许想先查一查，绘图中的哪一部分受了 `DRAW` 事件的影响、因而需要重画。上面那个两部件的解法利用了窗口管理器所做的可见性和裁剪计算；单部件的 `OvWindow` 解法却得自己（重新）实现这一功能。在这里，套用 C++ 类特化的正规模式，结果是代码重复。

在 C++ 中实现 GUI 容器的 #emph[has-a] 层次结构，也比表面上看起来棘手。举个例子，一个典型的 GUI 窗口，带一个文本字段、一个 OK 按钮和一个滚动条。有了这些控件的类，在 C++ 中表示这个 GUI 窗口，最直截了当的写法是：

```cpp
class Window {    // 顶层窗口部件
public:
   ...
   int get_height(void) const;      // 取得窗口的高度
   int set_height(const int new_height);
};

class TextField {
   Window& parent; VertScrollBar& sbar;
public:
   TextField(Window& _parent, VertScrollBar& _sbar)
      : parent(_parent), sbar(_sbar)
           // 根据父窗口的高度设定这个控件的大小
      { set_size(parent.get_height()); ... }
};

class MyWindow : public Window {
   Button OK;
   TextField text_field;
   VertScrollBar up_down;
   ...
public:
   MyWindow() : Window(), OK(*this,"OK"),
       text_field(*this, up_down), up_down(*this,text_field)
        { ... set_height(250); ... }
};
```

然而这个解法问题重重。例如，`text_field` 需要引用一个滚动条对象，而滚动条又需要引用它所控制的文本部件。可是构造其中一个的时候，另一个还没有初始化！还有一个更隐蔽的问题：`TextField` 控件要查询容器的窗口高度，好相应地确定自己的大小；`MyWindow` 对象在构造函数里设定尺寸，然而 `TextField` 的构造函数却在 `MyWindow` 的构造函数之前执行。典型的解法是在一个专门的 `init()` 方法里完成窗口部件真正的初始化，并且得记住，等所有信息都知道了再调用这个方法：

```cpp
class TextField {
   Window * parent; VertScrollBar * sbar;
public:
   TextField(void) : parent(0), sbar(0) {}
                       // init() 才是真正的“构造函数”
   void init(Window * _parent, VertScrollBar * _sbar)
   {  parent = _parent; sbar = _sbar;
      set_size(parent->get_height()); }
};

class MyWindow : public Window {
   Button * OK;
   TextField * text_field;
   VertScrollBar * up_down;
   ...
public:
   MyWindow() : Window(), OK(0), text_field(0), up_down(0)
   {
     ...
     OK = new Button(*this,"OK");
     text_field = new TextField();
     up_down = new VertScrollBar();
     set_height(250);
     text_field->init(this,up_down);
     up_down->init(this,text_field);
   }
};
```

`TextField` 的构造函数除了把对象的各个字段设成虚设的值，其实什么也不做。初始化对象的实际工作由 `init()` 方法完成。请注意这个解法变得多么啰嗦。它还把对象的创建和对象的初始化分开了，从而背离了 C++ 设计构造函数的初衷。容器及其组件的析构次序，也有类似的问题。

== 毁还是不毁，这是个问题

这就是有名的先毁鸡还是先毁蛋的问题。`DESTROY` 事件的处理程序该不该 `delete this;`？C++ 窗口部件对象的析构函数该不该把那个部件从屏幕上抹掉？大概两者都需要：

```cpp
class SimpleWindow {
public:
   void handle_destroy_event(void)  { delete this; }
   ~SimpleWindow(void)      { gt_destroy_window(win_id); }
};
SimpleWindow * a_window_ptr = new SimpleWindow(...);
```

应用程序或用户可能请求窗口管理器或图形工具箱撤掉某个窗口部件。比如，用户可能点了窗口标题栏上的“关闭”按钮。窗口管理器于是把窗口从屏幕上撤下，释放所有相关的数据结构，并向相应的应用程序对象发送 `DESTROY` 事件。这是 C++ 窗口对象收到的最后一个事件。`DESTROY` 事件的处理程序应当释放与该窗口有关的一切应用数据，例如窗口对象本身。按理说，`handle_destroy_event()` 方法应当执行‘`delete this`’来析构对象。

可是想一想在应用代码里执行

```cpp
delete a_window_ptr;
```

会有什么后果。C++ 窗口对象被删除或超出作用域时，屏幕上相应的窗口也应当销毁：一个窗口不能没人接收、处理它的事件而活着。因此，`SimpleWindow` 的析构函数应当调用相应的函数（如 `xvt_vobj_destroy()` 或 `XDestroyWindow()` 等），请图形工具箱撤掉这个窗口。如上所述，图形工具箱在处置屏幕窗口的过程中，会向 C++ 对象发送 `DESTROY` 事件。于是 `handle_destroy_event()` 处理程序又会‘`delete this;`’，试图第二次删除这个对象。大麻烦就来了。

为了避免这种死亡螺旋，C++ 对象必须维持一个“引用计数器”，以便在进入析构函数时能判断是否已经收到过 `DESTROY` 事件。“内存中的应用程序窗口对象 \<-\> 屏幕上的窗口”这个比喻又一次被打破了。

== 出了作用域

C++ 按词法确定名字的作用域，这和 GUI 对象的动态本性不大相容。C++ 窗口部件对象的实例一旦超出其静态作用域，对象就被销毁。这往往不是我们想要的。例如在下面的上下文中

```cpp
void on_show_button_hit(void)
{
   Picture picture("file.pic");
   PictureWindow window(picture);
}
```

通常希望函数结束以后图片还留在屏幕上。要让对象活过创建它的作用域，唯一的办法是在堆上分配它#footnote[译注　下面代码中的 `*picture` 应为 `*picturep`。]：

```cpp
void on_show_button_hit(void)
{
   Picture * picturep = new Picture("file.gif");
   PictureWindow * windowp = new PictureWindow(*picture);
}
```

函数退出时，`Picture` 和 `PictureWindow` 对象仍然活着，但指向它们的指针 `picturep` 和 `windowp` 却被丢弃了。对象的引用一旦消失，等到不再需要它时就很难销毁它。因此，我们必须保证窗口管理器一发话，`PictureWindow` 就自行销毁，并且把 `Picture` 一起带走。上一节讲过，`PictureWindow` 实例必须维持一个“引用计数器”，以免把自己析构两次。C++ 不提供垃圾收集设施，程序员只好自己一遍遍地（重新）实现。

== 结论：C++ 与 GUI 的主要不相容之处

- C++ 设计成一门“静态”语言：
  - 名字按词法定作用域
  - 类型静态检查
  - 类层次结构是静态的
  - 没有垃圾收集
  - 消息在编译时就已固定的层次结构内分派
- GUI 对象则：
  - 生来就是动态的，而且往往独一无二
  - 寿命通常远远超出创建它们的作用域
  - 层次结构在很大程度上由事件流和布局决定，而不是由类继承决定
  - 层次结构在运行时建立和拆除，往往是响应无法预料的用户动作
  - 消息分派依据几何位置和焦点，布局一变，分派也可能跟着变
- C++ 的设计不支持消息的动态逐级上传和广播（异常除外）
- C++ 没能兑现这样一个比喻： \
  #h(2em)内存中窗口类的实例 \<-\> 屏幕上的窗口 \
  （尽管只差那么一点，诱人得很）

总之，这导致重复实现图形工具箱或窗口管理器的功能，代码膨胀，采用不安全的做法，放弃 C++ 的许多长处（如作用域规则和编译时类型检查）。

当然，这些麻烦都不是致命的。C++ 是一门通用而强大的语言：它是图灵完备的，因而能表达一切可能的计算算法。所以，假如应用程序需要 Tcl/Tk、Scheme/Tk、Postscript 等语言中那样的动态特性，C++ 总能模拟出来。可话说回来，为什么不干脆用一门在设计上就具备所有这些特性的语言呢？
