#import "../common.typ": *

= 自修改代码 <matklad-self-modifying-code>

#note[原文：#link("https://matklad.github.io/2022/03/26/self-modifying-code.html")[Self Modifying Code]，2022 年 3 月 26 日发布。]

本文与类似 JIT 的、在运行中修补机器代码的技术毫无关系（虽然它们很酷！）。它描述的是一个可爱/可怕的技巧/hack：如果你不太喜欢宏，可以用它来生成#emph[源]代码。最终的技术与任何特定的程序设计语言无关，但铺垫部分是 Rust 特有的。这个模式可以应用于各种各样的任务，但我们会用一个模型问题来研究不同的解决办法。

== 问题

我有一个没有字段的枚举，表示各种错误情形：

```rust
#[derive(Debug, Clone, Copy)]
pub enum Error {
  InvalidSignature,
  AccountNotFound,
  InsufficientBalance,
}
```

我预期这个类型会相当频繁地变化，预测它会增长很多。即使是最初的版本，也已经有半打变体了！为简洁起见，这里只展示其中一部分。

为了序列化，我想把这个错误与错误码相互转换。一个方向很容易，Rust 对此有内建的机制：

```rust
impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }
}
```

另一个方向就比较烦人：语言还没有自动处理它（虽然有一个正在进行的 PR 恰好要加上这个！），所以得自己写一些代码：

```rust
impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }

  pub fn from_code(code: u32) -> Option<Error> {
    let res = match code {
      0 => Error::InvalidSignature,
      1 => Error::AccountNotFound,
      2 => Error::InsufficientBalance,
      _ => return None,
    };
    Some(res)
  }
}
```

既然我预期这个类型会频繁变化，这样做就是自找麻烦！`match` 与枚举的定义很容易失去同步！

应该怎么办？又#emph[能]怎么办？

== 极简方案

经验丰富的 Rust 开发者多半已经想到宏了（甚至可能想到了具体的宏 crate）。我们会讲到的！但首先，来看看当我不想加入宏时（这是我的默认态度），通常怎样解决这个问题。

想法是哄骗编译器告诉我们枚举中元素的个数，这样就能实现一些合理性检查。为此，可以在枚举的末尾加上一个假元素：

```rust
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Error {
  InvalidSignature,
  AccountNotFound,
  InsufficientBalance,
  __LAST,
}

impl Error {
  const ALL: [Error; Error::__LAST as usize] = [
    Error::InvalidSignature,
    Error::AccountNotFound,
    Error::InsufficientBalance,
  ];

  pub fn from_code(code: u32) -> Option<Error> {
    Error::ALL.get(code as usize).copied()
  }
  pub fn as_code(self) -> u32 {
    Error::ALL
      .into_iter()
      .position(|it| it == self)
      .unwrap_or_default() as u32
  }
}
```

现在，如果加入新的错误变体，却忘记更新 `ALL` 数组，代码就会编译失败，这正是我们需要的提醒。这里的主要缺点是，必须存在 `__LAST` 变体。对内部的东西来说这没问题，但对公开的、整洁的 API 来说就不太好了。

== 极简的宏

现在来谈宏，就从我能想到的最简单的宏开始！

```rust
define_error![
  InvalidSignature,
  AccountNotFound,
  InsufficientBalance,
];

impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }
}
```

相当简单，对吧？不过，来看看 `define_error!` 的定义：

```rust
macro_rules! define_error {
  ($($err:ident,)*) => {
    #[derive(Debug, Clone, Copy, PartialEq, Eq)]
    pub enum Error {
      $($err,)*
    }

    impl Error {
      pub fn from_code(code: u32) -> Option<Error> {
        #![allow(non_upper_case_globals)]
        $(const $err: u32 = Error::$err as u32;)*
        match code {
          $($err => Some(Error::$err),)*
          _ => None,
        }
      }
    }
  };
}
```

这……简直就是一道谜题！声明宏机制的表达能力相对较弱，所以需要发挥创意，才能得到想要的东西。在这里，理想情况下我会写

```rust
match code {
  0 => Error::InvalidSignature,
  1 => Error::AccountNotFound,
  2 => Error::InsufficientBalance,
}
```

可惜，在声明宏中计数虽然可能，却并不简单。这是谜中之谜！我没有去解它，而是使用下面的变通办法：

```rust
const InvalidSignature: u32 = Error::InvalidSignature as u32;
match {
  InvalidSignature => Error::InvalidSignature,
}
```

然后，还得加上 `#![allow(non_upper_case_globals)]`，以免编译器抱怨。

== 惯用的宏

宏的一大问题是，不只是内部实现繁复怪异！调用处也相当难以理解！假设我们刚接触一个代码库，遇到下面的代码片段：

```rust
define_error![
  InvalidSignature,
  AccountNotFound,
  InsufficientBalance,
];

impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }
}
```

我在这里会问的问题是：“那个 `Error` 是什么东西？”幸好，我们生活在强大的 IDE 的时代，所以只要“转到定义”就能得到答案，对吧？

#pic(image("figures/gotodef-macro-1.gif", alt: ""))

嗯，其实不然。IDE 说，`Error` 这个词法单元是由那个宏调用内部的#emph[某种东西]产生的。这是正确的答案，虽然不是最有用的答案！所以，我得阅读 `define_error` 宏的定义，弄懂它内部是怎样工作的，才能了解外部可用的公开 API（例如，`Error` 指的是一个公开的枚举）。在这里，声明宏的谜题性质更是雪上加霜。用宏的受限语言来表达自己想要的想法，已经够难了。当你无法窥探宏#emph[作者]的大脑，只能看到宏的实现时，要理解作者的想法就加倍困难。

一种补救办法是，使宏的输入看起来更像我们想产生的代码。大概是这样：

```rust
define_error![
  #[derive(Debug, Clone, Copy, PartialEq, Eq)]
  pub enum Error {
    InvalidSignature,
    AccountNotFound,
    InsufficientBalance,
  }
];

impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }
}
```

对 IDE 和人来说，这确实稍微容易理解一些：

#pic(image("figures/gotodef-macro-2.gif", alt: ""))

代价是宏的实现更复杂。总的说来，宏需要做两件事：分析任意的词法单元流输入，并产生有效的 Rust 代码作为输出。语法分析通常是更复杂的任务。这就是为什么在极简的尝试中，我们使用了最简单的语法，即单单一列标识符。但是，如果想让宏的输入看起来更像 Rust，就得分析 Rust 的一个子集，而这更费事：

```rust
macro_rules! define_error {
  (
    $(#[$meta:meta])*
    $vis:vis enum $Error:ident {
      $($err:ident,)*
    }
  ) => {
    $(#[$meta])*
    $vis enum $Error {
      $($err,)*
    }

    impl Error {
      pub fn from_code(code: u32) -> Option<Error> {
        #![allow(non_upper_case_globals)]
        $(const $err: u32 = $Error::$err as u32;)*
        match code {
          $($err => Some($Error::$err),)*
          _ => None,
        }
      }
    }
  };
}

define_error![
  #[derive(Debug, Clone, Copy, PartialEq, Eq)]
  pub enum Error {
    InvalidSignature,
    AccountNotFound,
    InsufficientBalance,
  }
];
```

我们得小心地处理所有那些可见性和属性。即使这样做了，类似 Rust 的输入语法与输出的 Rust 之间的联系也只是表面的。这大半是障眼法，与在这里使用（例如）Haskell 语法没有多大差别：

```rust
macro_rules! define_error {
  (
    data $Error:ident = $err0:ident $(| $err:ident)*
      $(deriving ($($derive:ident),*))?
  ) => {
    $(#[derive($($derive),*)])?
    enum $Error {
      $err0,
      $($err,)*
    }

    impl Error {
      pub fn from_code(code: u32) -> Option<Error> {
        #![allow(non_upper_case_globals)]
        const $err0: u32 = $Error::$err0 as u32;
        $(const $err: u32 = $Error::$err as u32;)*
        match code {
          $err0 => Some($Error::$err0),
          $($err => Some($Error::$err),)*
          _ => None,
        }
      }
    }
  };
}

define_error![
  data Error = InvalidSignature | AccountNotFound | InsufficientBalance
    deriving (Debug, Clone, Copy, PartialEq, Eq)

];

impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }
}
```

== 属性宏

改用 derive 宏，可以实实在在地提高宏输入与宏输出之间的保真度。与函数式宏不同，derive 要求其输入在语法上，甚至在语义上都是有效的 Rust。

所以，结果是这样的：

```rust
use macros::FromCode;

#[derive(FromCode, Debug, Clone, Copy, PartialEq, Eq)]
enum Error {
  InvalidSignature,
  AccountNotFound,
  InsufficientBalance,
}

impl Error {
  pub fn as_code(self) -> u32 {
    self as u32
  }
}
```

同样，这里的 `enum Error` 是一个实实在在的、简单的枚举！它不是披着枚举外皮的异形怪物。

而宏的实现看起来也不太糟，这要归功于 \@dtolnay 有品味的 API 设计：

```rust
use proc_macro::TokenStream;
use quote::quote;
use syn::{parse_macro_input, DeriveInput};

#[proc_macro_derive(FromCode)]
pub fn from_code(input: TokenStream) -> TokenStream {
  let input = parse_macro_input!(input as DeriveInput);
  let error_name = input.ident;
  let enum_ = match input.data {
    syn::Data::Enum(it) => it,
    _ => panic!("expected an enum"),
  };

  let arms =
    enum_.variants.iter().enumerate().map(|(i, var)| {
      let i = i as u32;
      let var_name = &var.ident;
      quote! {
        #i => Some(#error_name::#var_name),
      }
    });

  quote! {
    impl #error_name {
      pub fn from_code(code: u32) -> Option<#error_name> {
        match code {
          #(#arms)*
          _ => None,
        }
      }
    }
  }
  .into()
}
```

与声明宏不同，在这里，我们直接表达想要产生的语法：对连续自然数的 match。

最大的缺点是，在调用处，我们现在#emph[完全]不知道宏生成了哪些额外的 API。使用声明宏时，你可以在同一个文件中注意到 `pub fn from_code`，并猜出它是 API 的一部分；而使用过程宏时，这个字符串在一个完全不同的 crate 中！虽然过程宏能大大改善使用和实现宏的体验（膨胀的编译时间除外），但对读者来说，它们可以说比声明宏更不透明。

== 自修改代码

最后，来看看先前承诺的 hack 式解决办法 :) 你可能已经注意到，我不太喜欢宏，但我喜欢普普通通的代码生成：文本进，文本出。与高级的宏系统相比，文本操作要“更糟即更好”得多。

所以，我们要做的是：

- 把含有枚举定义的文件作为字符串读入（`file!()` 宏在这里会有用）。
- 用不复杂的字符串拆分来“分析”枚举定义（`str::split_once`，也就是 `cut`，会是我们的语法分析器）。
- 通过拼接字符串来生成想要的代码。
- 把得到的代码粘贴到特别标记的位置。
- 如果有变化，就地覆盖文件。
- 而且，我们要用 `#[test]` 来驱动这个过程！

```rust
#[derive(Debug, Clone, Copy)]
pub enum Error {
  InsufficientBalance,
  InvalidSignature,
  AccountNotFound,
}

impl Error {
  fn as_code(self) -> u32 {
    self as u32
  }

  fn from_code(code: u32) -> Option<Error> {
    let res = match code {
      // region:sourcegen
      0 => Error::InsufficientBalance,
      1 => Error::InvalidSignature,
      2 => Error::AccountNotFound,
      // endregion:sourcegen
      _ => return None,
    };
    Some(res)
  }
}

#[test]
fn sourcegen_from_code() {
  let original_text = std::fs::read_to_string(file!()).unwrap();
  let (_, variants, _) =
    split_twice(&original_text, "pub enum Error {\n", "}")
      .unwrap();

  let arms = variants
    .lines()
    .map(|line| line.trim().trim_end_matches(','))
    .enumerate()
    .map(|(i, var)| format!("      {i} => Error::{var},\n"))
    .collect::<String>();

  let new_text = {
    let start_marker = "      // region:sourcegen\n";
    let end_marker = "      // endregion:sourcegen\n";
    let (prefix, _, suffix) =
      split_twice(&original_text, start_marker, end_marker)
        .unwrap();
    format!("{prefix}{start_marker}{arms}{end_marker}{suffix}")
  };

  if new_text != original_text {
    std::fs::write(file!(), new_text).unwrap();
    panic!("source was not up-to-date")
  }
}

fn split_twice<'a>(
  text: &'a str,
  start_marker: &str,
  end_marker: &str,
) -> Option<(&'a str, &'a str, &'a str)> {
  let (prefix, rest) = text.split_once(start_marker)?;
  let (mid, suffix) = rest.split_once(end_marker)?;
  Some((prefix, mid, suffix))
}
```

这就是整个模式！注意，与其他所有解决办法不同，生成的代码是怎样工作的，在这里一清二楚。它就是代码，可以转到定义，也可以在调试时单步进入。你完全可以不知道那套鬼鬼祟祟的 `#[test]` 机制，这丝毫不会妨碍理解。

“宏”的代码也很容易理解，它就是字符串操作。而且，只要运行这个测试，就能轻松地看到它是怎样工作的！

“读取并更新自己的源代码”这部分有点令人费解！但实现非常小，而且只使用标准库，所以应当容易理解。

与宏不同，它不试图在编译时强制保证生成的代码是最新的。如果更新了 `Error` 的定义，就需要重新运行测试，才能使生成的代码也得到更新。但测试#emph[会]捕获到这一点。注意一个重要的细节：只有确实有变化时，测试才会尝试更新源代码。也就是说，只有在开发期间才需要 `src/` 可写。

就是这些，希望这番综述有用！讨论见 #link("https://old.reddit.com/r/rust/comments/tp8tmn/blog_post_self_modifying_code/")[/r/rust]。
