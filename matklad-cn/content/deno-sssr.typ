#import "../common.typ": *

= Deno 简单服务器端渲染 <matklad-deno-sssr>

#note[原文：#link("https://matklad.github.io/2025/03/30/deno-sssr.html")[Deno Simple Server Side Rendering]，2025 年 3 月 30 日发布。]

我终于清理了这个博客的实现中的一点技术债。我不使用模板引擎，而是在代码中定义所有的模板。JavaScript 的#link("https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals")[模板字面量]（反引号字符串）使这样做比较舒服：

```ts
return html`
    <time ${cls ? `class="${cls}"` : ""} datetime="${machine}">
        ${human}
    </time>`;
```

不过，既然 Deno “开箱即用”地带有 JSX，理论上应当可以有更好的做法：

```tsx
return <time class={className} datetime={machine}>{human}</time>;
```

在实践中，这不必要地繁琐，至少对像我这样以前没有用过 JSX 的人来说是如此。据我所知，Deno 或 Deno 的 std 中没有内建任何东西，能让我写出这样的代码：

```tsx
const html: string = render_to_string(<div>
    Hello, world!
</div>);
```

得到的建议是使用某个库，而这使恼人的程度成倍增加：用哪个库？应当从哪个 cdn/注册表拉取它？怎样才能把它内嵌到仓库中，而不增加上百个辅助文件？

虽然总的来说，Deno 开箱即用得令人耳目一新，但“我想把 HTML 树渲染为字符串”这一部分绝对不是这样。

从根本上说，JSX 库很容易：它只是一些构造树的样板代码。外面有十几个微型 JSX 库，可以挑一个。或者，可以让本地的 LLM 给你写一个单文件、无依赖的东西，它多半能做得不错。我的版本在这里，不到 100 行代码：#link("https://github.com/matklad/matklad.github.io/blob/89b0c63855a359272a6746552b11ebd8cb0deec1/src/tsx.ts")[`tsx.ts`]。

要使用这个文件，我在存放模板的 `templates.tsx` 文件的开头加上

```ts
/** @jsx h */
/** @jsxFrag Fragment */
import { escapeHtml, h, Raw, render, VNode } from "./tsx.ts";
```

不需要对 `deno.jsonc` 作任何改动。

这种临时凑成的实现有一样东西不会免费给你，那就是漂亮的 HTML 格式。我希望源代码至少有几分可读性。幸好，命令行工具 `deno` 开箱即带有 html 格式化工具，所以可以用它来美化结果：

```ts
const t_fmt = performance.now();
const { success } = await new Deno.Command(Deno.execPath(), {
  args: ["fmt", "./out/www"],
}).output();
if (!success) throw "deno fmt failed";
ctx.fmt_ms = performance.now() - t_fmt;
```

对每个文件都运行一次，实在太慢，但在最后一次性地重新格式化所有东西，就足够快了！
