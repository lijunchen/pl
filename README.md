# PL

## 字体

正文中的黑体（强调、加粗）比标题轻一档，用到 Noto Sans CJK SC 的 DemiLight（350）与 Medium（500）两种字重。多数发行版只带 Regular 与 Bold，需另行安装：

```sh
mkdir -p ~/.local/share/fonts/noto-cjk && cd ~/.local/share/fonts/noto-cjk
for w in DemiLight Medium; do
  curl -fLO "https://github.com/notofonts/noto-cjk/raw/Sans2.004/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-$w.otf"
done
fc-cache -f
```

未安装时 PDF 会就近改用 Regular；网页阅读器则由 `scripts/pages/webfonts.py` 从这两个文件生成子集字体。
