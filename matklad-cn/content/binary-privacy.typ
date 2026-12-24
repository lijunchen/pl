#import "../common.typ": *

= 二元私有性 <matklad-binary-privacy>

#note[原文：#link("https://matklad.github.io/2022/05/29/binary-privacy.html")[Binary Privacy]，2022 年 5 月 29 日发布。]

本文记录一条我在编码时觉得有用的经验法则：

#boxed[
类型的字段要么全部公开，要么一个也不公开
]

既然是经验法则，自然会有例外，但相对较少。这里的情境主要是应用程序的开发。API 受 semver 约束的库有别的准则：#link("https://www.tedinski.com/2018/02/06/system-boundaries.html")[在边界上，规则不同]。

这条私有性法则体现了一个事实，即程序中最常见的两#emph[种]实体是：

- 抽象数据类型：具有不透明实现的复杂对象，它们守护内部的不变式，向外部世界公开有意加以限制的 API
- 数据：相对简单的对象，把一批相关的属性组合在一起

如果类型的某些字段是私有的，它就不可能是数据。如果类型的某些字段是公开的，它#emph[仍]可以是抽象数据类型，但抽象边界会有点别扭。最好直接为可以公开的（通常不多的）字段加上取值方法，使人立刻就能看出这个类型扮演什么角色。

抽象数据类型的一个例子，是 rust-analyzer 的虚拟文件系统实现中的 #link("https://github.com/rust-lang/rust-analyzer/blob/f94fa62d69faf5bd63b3772d3ec4f0c76cf2db57/crates/vfs/src/file_set.rs#L14")[`FileSet`]。

```rust
#[derive(Default)]
pub struct FileSet {
  files: HashMap<VfsPath, FileId>,
  paths: HashMap<FileId, VfsPath>,
}

impl FileSet {
  pub fn insert(&mut self, file_id: FileId, path: VfsPath) {
    self.files.insert(path.clone(), file_id);
    self.paths.insert(file_id, path);
  }

  pub fn len(&self) -> usize {
    self.files.len()
  }

  pub fn file_for_path(
    &self,
    path: &VfsPath,
  ) -> Option<FileId> {
    self.files.get(path).copied()
  }

  pub fn path_for_file(
    &self,
    file: &FileId,
  ) -> Option<&VfsPath> {
    self.paths.get(file)
  }

  pub fn iter(&self) -> impl Iterator<Item = FileId> + '_ {
    self.paths.keys().copied()
  }
}
```

这个类型维护字符串路径与整数文件 id 之间的双向映射。映射究竟是怎样维护的（散列映射、搜索树、字典树？）无关紧要，这个实现细节已抽象掉了。此外，还有一条不变式：`files` 和 `paths` 字段是一致的、互补的映射。所以，在这种情形下，所有字段都是私有的，另有一批访问函数。

数据的一个例子是 #link("https://github.com/rust-lang/rust-analyzer/blob/f94fa62d69faf5bd63b3772d3ec4f0c76cf2db57/crates/vfs/src/loader.rs#L26")[`Directories`] 结构体：

```rust
#[derive(Debug, Clone, Default)]
pub struct Directories {
    pub extensions: Vec<String>,
    pub include: Vec<AbsPathBuf>,
    pub exclude: Vec<AbsPathBuf>,
}
```

这个类型指定要包含在 VFS 中的一组路径，有点像简化的 gitignore。这是一份惰性的数据：一批扩展名、要包含的路径和要排除的路径。三者的任何组合都是有效的，所以这里不需要私有性。

== 联系

这条法则非常机械，但它反映了各种类型之间更深的区别。关于底层现象的更透彻的论述，见 Alexandrescu 的《C++ Coding Standards》中“弄清楚你在编写哪一种类”一章，以及总是发人深省的 Kaminski 的 #link("https://www.tedinski.com/2018/02/27/the-expression-problem.html")[“The Expression Problem”]。
