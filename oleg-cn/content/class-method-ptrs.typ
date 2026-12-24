#import "../common.typ": *

= 指向类方法的指针：取得、保存与使用 <oleg-class-method-ptrs>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/class_method_ptrs.txt")[Pointers to class methods: taking, storing, using \[Hack\]]，1994 年 8 月 9 日发布在新闻组 comp.lang.c++ 上。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#class-method-ptrs")[Pointers to class methods]（已收入本文集的《C++ 帖子选集》）。]

看来，怎样取得类方法的指针，这个问题不时有人提出。有一种“标准”的做法，使用 `void (ClassFoo::*fooptr)(void)` 之类的记法。不过，这样做要用到有点古怪的语法。我偶然发现一种更合乎传统的方式，可以取得类方法的指针，把它们存放在用于调用分派的表中，并使用它们。#footnote[译注　这种做法依赖于当时编译器的实现。按照标准 C++，不能把成员函数指针强制转换成普通函数指针来调用，今天的代码不宜仿效。]下面是一个片段（它是一个真实的、#emph[能工作的]程序的残缺版本）。抱歉，即使是删减过的版本，看来还是过长。我只是想多给出一点上下文，并说明它对没有参数的方法和有参数的方法都能正确工作。

```cpp
class PGPShell : public XVTDialog
{
  PGPOptions options;

  BOOLEAN handle_ctl(const short id, const CONTROL_INFO& ctl);

public:
  PGPShell(const short resource_id);
  ~PGPShell(void) {}

protected:
                                // 执行函数
  typedef BOOLEAN (*Executor)(PGPShell * _this);
  BOOLEAN do_save_config(void);
  BOOLEAN do_reload_config(void);
  BOOLEAN do_help(void);
        //... etc....
                                        // 某些对话框字段的
                                        // 专用编辑函数
  typedef BOOLEAN (*Editor)(PGPShell * _this, const short item_id,
                            const int misc_arg);
  void change_option_bool(const short item_id, const int key);
  void change_option_str(const short item_id, const int key);
};


                                // 处理一些控件事件
BOOLEAN PGPShell::handle_ctl(const short id, const CONTROL_INFO& ctl)
{
                                        // 首先检查动作按钮
  static struct ExecutorDesc {
    short item_id;
    Executor executor;
  }
  Executors [] =
  { { IDP_HELP, (Executor)&do_help},            // 在这里取得指针
    { IDP_SAVOPT, (Executor)&do_save_config},
    { IDP_REVOPT, (Executor)&do_reload_config} };

  register int i;
  for(i=0; i<sizeof(Executors)/sizeof(ExecutorDesc); i++)
    if( Executors[i].item_id == id )            // 使用指针
      return (*(Executors[i].executor))(this);


                                        // 检查可编辑字段是否改变
  static struct EditorDesc {
    short item_id;
    BOOLEAN is_string;
    int   misc_arg;
    Editor editor;
  }
  Editors [] =
  { { IDP_EPGPDIR, TRUE, (int)PGPOptions::PGP_dir,
      (Editor)&change_option_str},

    { IDP_PUBKEY, FALSE, (int)PGPOptions::Use_pubkey,
      (Editor)&change_option_bool} };

  for(i=0; i<sizeof(Editors)/sizeof(EditorDesc); i++)
    if( Editors[i].item_id == id )
    {
      const EditorDesc& ed_desc = Editors[i];
                                        // 如果只改变了字段的焦点（而不是
      if( ed_desc.is_string && ctl.v.edit.focus_change )
      return TRUE;                      // 字段的内容），
                                        // 就没有什么要处理

                                        // 只有字段仍有焦点，
                                        // 而且以某种方式改变了，
                                        // 才会到这里
      (*ed_desc.editor)(this,id,ed_desc.misc_arg);
      break;
    }

        // 如有必要，禁用或启用某些对话框项目

  return TRUE;                                  // 继续对话框
}
```

没错，这是 GUI 程序。它要做的是，在非模态对话框中某个按钮受到点击（或以其他方式引起系统的注意）时，弄清应该做什么。

以这种方式使用方法的指针，与使用“非方法”函数的指针非常相似，就像在 C 中一样。当然，必须记住每个方法都有隐式的第一个参数：指向要处理的对象的指针（这个指针在方法中就成为 `this`）。唯一古怪的语法，看来出现在取得指针时：注意，在方法的名字之前#emph[必须]使用 `&`（在 C 中，`&` 不是必需的，甚至让人侧目）。在 C++ 中取得和使用指针（特别是方法的指针），最大的困难在于，取得指针或给指针赋值时，编译器会抱怨类型不匹配。就连强制转换（C 中常用的花招）也无济于事。不过，显式地写出方法的隐式参数，看来能让编译器满意（而且代码也能工作 -:）。

如前所说，这个片段的原型程序用 gcc 2.5.8 顺利地编译并运行。稍加修改的片段，甚至在 Mac 上用 Symantec C++ v7.0.3 也能正确地编译和运行（主要的修改是给所有的“编辑函数”加上省略号，以确保采用 C 的调用约定，而不是 Pascal 的）。Symantec C++ 以行为古怪著称（而且比 gcc 更严格），但这次它让我如愿以偿。
