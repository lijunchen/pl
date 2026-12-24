#import "../common.typ": *

= Deno 简单服务器端渲染 <matklad-deno-sssr>

#note[原文：#link("https://matklad.github.io/2025/03/30/deno-sssr.html")[Deno Simple Server Side Rendering]，2025 年 3 月 30 日发布。]

我终于还清了这个博客在实现上欠的一点技术债。我不使用模板引擎，所有的模板都直接写在代码里。JavaScript 的#link("https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals")[模板字面量]（反引号字符串）让这样做还算舒服：

```ts
return html`
    <time ${cls ? `class="${cls}"` : ""} datetime="${machine}">
        ${human}
    </time>`;
```

不过，既然 Deno 自带 JSX，“开箱即用”，理论上应当可以有更好的做法：

```tsx
return <time class={className} datetime={machine}>{human}</time>;
```

但实际做起来，却有些不必要的麻烦，至少对像我这样没用过 JSX 的人来说是如此。据我所知，不论是 Deno 还是它的 std，都没有内建的东西能让我写出这样的代码：

```tsx
const html: string = render_to_string(<div>
    Hello, world!
</div>);
```

得到的建议是使用某个库，而这样一来，烦心事就成倍地增加了：用哪个库？从哪个 cdn/注册表拉取？怎样才能把它收进自己的仓库，而不带来上百个辅助文件？

总的来说，Deno 开箱即用得令人耳目一新，但“我想把 HTML 树渲染为字符串”这一部分绝对不是这样。

其实，JSX 库本身很容易写：不过是一些构造树的样板代码。微型的 JSX 库有十几个，挑一个就行。或者，让你手边的 LLM 写一个单文件、无依赖的版本，多半也能写得不错。我的版本在这里，不到 100 行代码：#link("https://github.com/matklad/matklad.github.io/blob/89b0c63855a359272a6746552b11ebd8cb0deec1/src/tsx.ts")[`tsx.ts`]。

要使用这个文件，我在存放模板的 `templates.tsx` 开头加上

```ts
/** @jsx h */
/** @jsxFrag Fragment */
import { escapeHtml, h, Raw, render, VNode } from "./tsx.ts";
```

不需要对 `deno.jsonc` 作任何改动。

这种临时凑成的实现有一样东西不会白送给你，那就是漂亮的 HTML 格式。我希望源代码多少有点可读性。幸好，命令行工具 `deno` 自带 html 格式化工具，可以用它来美化结果：

```ts
const t_fmt = performance.now();
const { success } = await new Deno.Command(Deno.execPath(), {
  args: ["fmt", "./out/www"],
}).output();
if (!success) throw "deno fmt failed";
ctx.fmt_ms = performance.now() - t_fmt;
```

对每个文件都运行一次，实在太慢；但在最后把所有东西一起重新格式化，就足够快了！
