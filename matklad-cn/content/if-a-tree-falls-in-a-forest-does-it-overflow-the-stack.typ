#import "../common.typ": *

= 如果林中有一棵树倒下，它会使栈溢出吗？ <matklad-if-a-tree-falls-in-a-forest-does-it-overflow-the-stack>

#note[原文：#link("https://matklad.github.io/2022/11/18/if-a-tree-falls-in-a-forest-does-it-overflow-the-stack.html")[If a Tree Falls in a Forest, Does It Overflow the Stack?]，2022 年 11 月 18 日发布。]

在 Rust 中实现链表时，有一个众所周知的陷阱：默认的递归 `drop` 实现会在链表很长时导致栈溢出。树形数据结构也有类似的问题。本文描述针对树的几种可能的解决办法。这是一个相当冷僻的问题，所以本文比教程应有的样子更紧凑。

让我们从心爱的链表开始：

```rust
struct Node<T> {
  value: T,
  next: Option<Box<Node<T>>>,
}

impl<T> Node<T> {
  fn new(value: T) -> Node<T> {
    Node { value, next: None }
  }
  fn with_next(mut self, next: Node<T>) -> Node<T> {
    self.next = Some(Box::new(next));
    self
  }
}
```

很容易使这段代码崩溃：

```rust
#[test]
fn stack_overflow() {
  let mut node = Node::new(0);
  for _ in 0..100_000 {
    node = Node::new(0).with_next(node);
  }
  drop(node) // 砰
}
```

崩溃发生在自动生成的递归 `drop` 函数中。修正办法是手工以非递归的方式编写 `drop`：

```rust
impl<T> Drop for Node<T> {
  fn drop(&mut self) {
    while let Some(next) = self.next.take() {
      *self = *next;
    }
  }
}
```

树又怎么样呢？

```rust
struct Node<T> {
  value: T,
  left: Option<Box<Node<T>>>,
  right: Option<Box<Node<T>>>,
}
```

如果树保证是平衡的，自动生成的 drop 其实没有问题，因为树的高度是对数级的。但如果树不平衡，就可能发生同样的栈溢出。

让我们写一个迭代式的 `Drop` 来修正它。但问题是，我们用于链表的“与 `self` 交换”的技巧在这里不奏效，因为有两个子节点需要递归进入。标准的解决办法是用显式的、由工作项组成的向量来代替栈：

```rust
impl<T> Drop for Node<T> {
  fn drop(&mut self) {
    let mut work = Vec::new();
    work.extend(self.left.take());
    work.extend(self.right.take());
    while let Some(node) = work.pop() {
      work.extend(node.left.take());
      work.extend(node.right.take());
    }
  }
}
```

这可行，但也让我内心的 C 程序员尖叫：我们竟然为了释放内存而分配向量！能做得更好吗？

一种办法是利用关于平衡树的那个观察。如果递归进入较短的分支，并迭代地 drop 较长的分支，就应当没有问题：

```rust
impl<T> Drop for Node<T> {
  fn drop(&mut self) {
    loop {
      match (self.left.take(), self.right.take()) {
        (None, None) => break,
        (None, Some(it)) | (Some(it), None) => *self = *it,
        (Some(left), Some(right)) => {
          *self =
            *if left.depth > right.depth { left } else { right }
        }
      }
    }
  }
}
```

不过，这需要维护深度。能不能不用深度？我的 C 本能（倒不是说我写过多少 C）会是沿着树往下走，并把指向父节点的链接藏在节点自身之中。而我们其实可以做类似的事：

- 如果当前节点只有一个子节点，就可以下降到这个节点
- 如果有两个子节点，就可以旋转这棵树。如果总是朝同一个方向旋转，最终就会到达只有一个子节点的情形。

单次旋转是这样的：

#pic(image("figures/if-a-tree-falls-in-a-forest-does-it-overflow-the-stack-202797128-87e40cf0-be55-44b3-9bdf-5dc15b33812b.png", alt: ""))

或者用代码表示，

```rust
impl<T> Drop for Node<T> {
  fn drop(&mut self) {
    loop {
      match (self.left.take(), self.right.take()) {
        (None, None) => break,
        (None, Some(it)) | (Some(it), None) => *self = *it,
        (Some(mut left), Some(right)) => {
          mem::swap(self, &mut *left);
          left.left = self.right.take();
          left.right = Some(right);
          self.right = Some(left);
        }
      }
    }
  }
}
```

好，如果是 n 叉树呢？

```rust
struct Node<T> {
  value: T,
  children: Vec<Node<T>>,
}
```

我#emph[认为]同样的办法也行：可以把第一个子节点当作 `left`，把最后一个子节点当作 `right`，作本质上相同的旋转。不过，我们会朝另一个方向旋转（因为移除右边的子节点代价更低），还会检查至少有两个孙节点（以避免在向空向量压入元素时分配内存）。

这就得到大概这样的代码：

```rust
impl<T> Drop for Node<T> {
  fn drop(&mut self) {
    loop {
      let Some(mut right) = self.children.pop() else {
        break;
      };
      if self.children.is_empty() {
        *self = right;
        continue;
      }
      if right.children.len() < 2 {
        self.children.extend(right.children.drain(..));
        continue;
      }
      // 不平凡的情形：
      //   >= 2 个子节点，
      //   >= 2 个孙节点。
      let mut me = mem::replace(self, right);
      mem::swap(&mut self.children[0], &mut me);
      // 不会分配内存，这就是我们在循环开头
      // 弹出元素的那个位置。
      self.children[0].children.push(me);
    }
  }
}
```

我不确定它是否正确，也不确定它是否在线性时间内完成，但我相当肯定，如果有需要，类似这样的东西是可以做成的。

不过，从实际出发，如果你担心这类问题，多半应该重新设计树结构，改成大概这样：

```rust
struct Node<T> {
  value: T,
  children: Range<usize>,
}

struct Tree<T> {
   nodes: Vec<Node<T>>,
}
```

#strong[更新（2023-11-03）：]看来，在 2022 年 12 月，迭代地 drop 树是一种潮流！Ismail 在这篇极好的文章中描述了同样的想法：

https:\//ismailmaj.github.io/destructing-trees-safely-and-cheaply
