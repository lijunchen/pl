#import "../common.typ": *

= RSS 服务器端阅读器 <matklad-rssssr>

#note[原文：#link("https://matklad.github.io/2025/06/26/rssssr.html")[RSS Server Side Reader]，2025 年 6 月 26 日发布。]

我喜欢 RSS 的理念，但没有哪个 RSS 阅读器能让我坚持用下去，直到我用一种不太寻常的办法，自己实现了一个。如今，至少还有另一个人也在这样做，所以不妨把它写下来。

== 关于 RSS

先简短地介绍一下 RSS，因为这个主题可能有些令人困惑。我绝不是专家，这里只是业余爱好者的看法。

RSS 的目的是，让博客作者能够在发布新文章时告知读者。它首先是一种通知机制。具体的办法是，博客发布一份机器可读的列表，列出近期的文章。RSS 阅读器获取这份列表，保存在本地，并定期轮询原来的网站，看有没有变化。如果有新文章，阅读器就会在下一次轮询时发现，并通知用户。

要发现有意思的文章，除了 Twitter 和 HackerNews 之类，还可以用 RSS。你不再依靠口碑或算法推送，而是整理一份自己喜爱的作者的名单，用订阅阅读器来关注，不必强迫症似地去一个个查看个人网站有没有更新。

订阅的理念，有几种具体的标准来实现。最初的一种是 RSS。它是糟糕的、含糊的、过于复杂的标准。不要用它，应当用 #link("https://www.ietf.org/rfc/rfc4287.txt")[Atom]，这个标准清楚得多，也简单得多。人们谈论“RSS”时（包括本文），指的通常是 Atom。两者究竟有什么区别，见 #link("https://nullprogram.com/blog/2013/09/23/")[Atom vs. RSS]。

Atom 虽然更简单，但并不简单。它有一大块偶然复杂性，来自订阅文件本身是 XML 文档，却要嵌入 HTML。HTML 几乎就像 XML，所以很容易把转义弄错。真正好的、简单的标准是 #link("https://www.jsonfeed.org")[JSON Feed]。然而，截至 2025 年，它似乎完全无人维护。这非常可惜。希望有人能从原来的创建者那里接手。

== 关于订阅阅读器

如前所述，我虽然喜欢 RSS 的想法，现有的 RSS 阅读器却没有一个适合我。它们做得太多，我用不着。经典的 RSS 阅读器会获取文章的全部内容，保存下来供离线阅读，并用内嵌的网页浏览器来显示。我不需要这些。我更喜欢用自己平常的浏览器（偶尔用它的阅读模式），在作者的网站上阅读文章。我唯一需要的是通知。

== 行不通的：客户端阅读器

我第一次自己做 RSS 阅读器时，是创建一个网页，把状态存储在浏览器的本地存储中。这个想法败给了 CORS。一般说来，客户端的 JavaScript 作 `fetch` 时，只能获取页面自身所在域的资源。但订阅源都在其他域上。

== 行得通的：SSR

我有一个博客。你正在读它。现在，构建这个博客时，会顺便构建我的个人订阅列表。它在 #display[#link("https://matklad.github.io/blogroll.html")]

这个列表是无状态的：我关注的每个订阅源，都显示最新的三篇文章，较新的在上面。我不维护已读/未读状态。如果不记得自己有没有读过某篇文章，不妨重读一遍！不论用什么设备，都可以访问这个列表。

它主要是给我自己用的，但也是公开的，本博客的一些读者也许会感兴趣。希望它还能帮我所关注的博客提升一点 page rank！

数据的源头是 #link("https://github.com/matklad/matklad.github.io/blob/ea7bc5161d7b2bc12a7a004408caaefb509b9f92/content/blogroll.txt")[blogroll.txt]。它是简单的链接列表，每行一个链接。最初，我试过 OPML，但对这里的需要来说，它实在太复杂，而且手工修改很不方便。

下面是获取博客列表的全部代码，使用了#link("https://github.com/MikaelPorttila/rss")[这个库]：

```ts
// deno-lint-ignore-file no-explicit-any
import { parseFeed } from "@rss";

export interface FeedEntry {
  title: string;
  url: string;
  date: Date;
}

export async function blogroll(): Promise<FeedEntry[]> {
  const urls =
    (await Deno.readTextFile("content/blogroll.txt"))
    .split("\n").filter((line) => line.trim().length > 0);
  const all_entries =
    (await Promise.all(urls.map(blogroll_feed))).flat();
  all_entries.sort((a, b) =>
    b.date.getTime() - a.date.getTime());
  return all_entries;
}

async function blogroll_feed(
  url: string
): Promise<FeedEntry[]> {
  let feed;
  try {
    const response = await fetch(url);
    const xml = await response.text();
    feed = await parseFeed(xml);
  } catch (error) {
    console.error({ url, error });
    return [];
  }

  return feed.entries.map((entry: any) => {
    return {
      title: entry.title!.value!,
      url: (entry.links.find((it: any) => {
        it.type == "text/html" || it.href!.endsWith(".html");
      }) ?? entry.links[0])!.href!,
      date: (entry.published ?? entry.updated)!,
    };
  }).slice(0, 3);
}
```

构建时，数据这样转换为 HTML：

```ts
export function BlogRoll(
  { posts }: { posts: FeedEntry[] }
) {
  function domain(url: string): string {
    return new URL(url).host;
  }

  const list_items = posts.map((post) => (
    <li>
      <h2>
        <span class="meta">
          <Time date={post.date} />, {domain(post.url)}
        </span>
        <a href={post.url}>{post.title}</a>
      </h2>
    </li>
  ));

  return (
    <Base>
      <ul class="post-list">
        {list_items}
      </ul>
    </Base>
  );
}
```

GitHub Actions 每天午夜重新构建博客列表：

```yaml
name: CI
on:
  push:
    branches:
      - master

  schedule:
    - cron: "0 0 * * *" # 每天午夜。

jobs:
  CI:
    runs-on: ubuntu-latest
    permissions:
      pages: write
      id-token: write

    steps:
      - uses: actions/checkout@v4
      - uses: denoland/setup-deno@v2
        with:
          deno-version: v2.x

      - run: deno task build --blogroll

      - uses: actions/upload-pages-artifact@v3
        with:
          path: ./out/www
      - uses: actions/deploy-pages@v4
```

== 链接

还有一种多少有些关联的做法，是维护一份长期最爱的链接列表：

#display[#link("https://matklad.github.io/links.html")]
