# PL

## 字体

网页阅读器不打包字体，直接使用常见网站的系统字体栈（苹方、微软雅黑、Noto Sans CJK 等）。以下仅关乎 PDF。

正文汉字用 Noto Serif CJK SC 的 SemiBold（600），西文仍用常规字重；正文中的黑体强调用 Noto Sans CJK SC Medium（500），加粗与标题用 Bold。多数发行版只带 Regular 与 Bold，这两种字重需另行安装：

```sh
mkdir -p ~/.local/share/fonts/noto-cjk && cd ~/.local/share/fonts/noto-cjk
curl -fLO "https://github.com/notofonts/noto-cjk/raw/Sans2.004/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Medium.otf"
curl -fLO "https://github.com/notofonts/noto-cjk/raw/Serif2.002/Serif/OTF/SimplifiedChinese/NotoSerifCJKsc-SemiBold.otf"
fc-cache -f
```

未安装时 PDF 会就近改用其他字重。
