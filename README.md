# PL

## 字体

正文宋体用 Noto Serif CJK SC 的 Medium（500）；正文中的黑体强调用 Noto Sans CJK SC Regular（400），加粗用 Medium（500），标题仍用 Bold。多数发行版只带 Regular 与 Bold，两种 Medium 需另行安装：

```sh
mkdir -p ~/.local/share/fonts/noto-cjk && cd ~/.local/share/fonts/noto-cjk
curl -fLO "https://github.com/notofonts/noto-cjk/raw/Sans2.004/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Medium.otf"
curl -fLO "https://github.com/notofonts/noto-cjk/raw/Serif2.002/Serif/OTF/SimplifiedChinese/NotoSerifCJKsc-Medium.otf"
fc-cache -f
```

未安装时 PDF 会就近改用 Regular；网页阅读器则由 `scripts/pages/webfonts.py` 从这两个文件生成子集字体。
