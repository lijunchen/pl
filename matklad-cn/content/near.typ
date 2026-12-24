#import "../common.typ": *

= matklad 加入 NEAR <matklad-near>

#note[原文：#link("https://matklad.github.io/2021/02/15/NEAR.html")[matklad \@ NEAR]，2021 年 2 月 15 日发布。]

嗨，我有一则简短的消息要宣布：我要加入 #link("https://near.org")[NEAR]（一个采用分片和权益证明的公有区块链）了！太长不看版：我会把 60% 的时间花在智能合约的 WASM 运行时上，40% 的时间花在 rust-analyzer 上。

为什么是 NEAR？我觉得，目前流行的区块链技术，问题之一是没法扩展。每个节点都需要处理网络中的每一笔交易。对一个有 `N` 个节点的网络来说，这大约是 `O(N^2)` 的总工作量。NEAR 的目标，正是用经典的大数据技巧来解决这个问题：把数据分片到几个分区中。

NEAR 另一个让我特别兴奋的方面，是在战略上重视智能合约的开发者体验。这就是 NEAR 特别有兴趣支持 rust-analyzer 的原因。Rust 有顶尖的 WASM 生态系统，又注重正确性，是编写合约的自然选择。同时，它并不是最平易近人的语言。好的工具对克服这门语言固有的复杂性大有帮助，让用 Rust 编写智能合约变得容易。

这对 rust-analyzer 意味着什么？且看吧：我仍会在它上面投入大量时间，虽然比以前略少。我也会帮助管理 rust-analyzer 的 #link("https://opencollective.com/rust-analyzer")[Open Collective]。自然，我关于构建 IDE 的经验也不会消失 :) 同时，我很高兴能降低巴士系数，把 rust-analyzer 的维护工作分散开来。发起这项工作的功劳，我确实想归于自己，但有计划地轮换领导职责，早就该做了。令人兴奋的是，来自 #link("https://ferrous-systems.com")[Ferrous System] 的 #link("https://github.com/jonas-schievink")[\@jonas-schievink] 正在承担更多的团队领导工作。（内部项有了支持，我兴奋不已，向 Jonas 致敬！）我也为围绕 rust-analyzer 形成的开源社区感到高兴。#link("https://github.com/edwin0cheng")[\@edwin0cheng]、#link("https://github.com/flodiebold")[\@flodiebold]、#link("https://github.com/kjeremy")[\@kjeremy]、#link("https://github.com/lnicola")[\@lnicola]、#link("https://github.com/SomeoneToIgnore")[\@SomeoneToIgnore]、#link("https://github.com/Veetaha")[\@Veetaha]、#link("https://github.com/Veykril")[\@Veykril]，你们太棒了，没有你们就不会有 rust-analyzer ❤️

最后，我忍不住要提一句，我在前一阵完全离开的 IntelliJ Rust，现在比以往任何时候都好。总的说来，我得说我#emph[的确]对 Rust IDE 工具的现状相当满意。基础已经牢牢地打好了。让我们把剩下的 90% 也完成吧！
