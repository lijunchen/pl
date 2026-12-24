#import "../common.typ": *

= 再谈 JJ LSP <matklad-jj-lsp-followup>

#note[原文：#link("https://matklad.github.io/2026/03/05/jj-lsp-followup.html")[JJ LSP Follow Up]，2026 年 3 月 5 日发布。]

在 #link("https://matklad.github.io/2024/12/13/majjit-lsp.html")[#emph[Majjit LSP]] 中，我描述了一种想法：利用 LSP 协议，一劳永逸地为 #link("https://www.jj-vcs.dev")[jj] 实现 #link("https://magit.vc")[Magit] 风格的用户体验。今天我得知，即将到来的 LSP 3.18 版有一项特性，可以让这种做法规矩得多，不必再耍那么多花招：#display[#link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.18/specification/#workspace_textDocumentContent")[《Text Document Content Request》]]

LSP 现在可以提供虚拟文档，它们不会真的物化到磁盘上。所以，这个：

#pic(image("figures/jj-lsp-followup-f65cedf9-5fa8-4506-b8bb-2e55e1ee1913.png", alt: ""))

现在就可以是这样的虚拟文档：高亮由语义词法单元来提供，“签出这个提交”之类的操作是 code action，而“转到定义”会从虚拟文件中的 diff 跳转到工作树中的真实文件。

太令人兴奋了！
