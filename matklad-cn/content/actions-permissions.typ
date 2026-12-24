#import "../common.typ": *

= GitHub Actions 的权限 <matklad-actions-permissions>

#note[原文：#link("https://matklad.github.io/2022/10/24/actions-permissions.html")[GitHub Actions Permissions]，2022 年 10 月 24 日发布。]

这篇短文记录 GitHub Actions 中一项重要而错误的默认设置，应当把它改掉，以大大改善贡献代码的体验。

在 #menu[Settings › Actions › General] 下有这样一项设置（图中是默认值）：

#pic(image("figures/actions-permissions-197515707-28b440ae-2053-425c-bf86-8dc3734cf9b4.png", alt: ""))

为了省去贡献者的许多烦恼，应当把它改成这样：

#pic(image("figures/actions-permissions-197516133-6f31195a-8487-45e3-b6c6-973f9ef66868.png", alt: ""))

显然，这里最好的解决办法是由 GitHub 自己来更改默认值。
