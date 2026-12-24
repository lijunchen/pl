#import "../common.typ": *

= RSS 服务器端阅读器 <matklad-rssssr>

#note[原文：#link("https://matklad.github.io/2025/06/26/rssssr.html")[RSS Server Side Reader]，2025 年 6 月 26 日发布。]

我喜欢 RSS 的理念，但没有一个 RSS 阅读器让我坚持用下去，直到我用有些不寻常的技巧实现了自己的阅读器。如今，至少还有另一个人在使用这种做法，所以让我们把它写下来。

== 关于 RSS

让我先简短地介绍 RSS，因为这个主题可能有些令人困惑。我绝不是专家，我的视角是业余的。

RSS 的目的是，让博客作者能够在新文章发布时告知读者。它首先是一种通知机制。其工作方式是，博客发布一份机器可读的近期博客条目列表。RSS 阅读器获取这份列表，把它持久化到本地状态中，并定期轮询原来的网站，看有没有改动。如果发布了新文章，阅读器就会在下一次轮询时注意到，并通知用户。

在发现有意思的文章方面，RSS 是 Twitter 和 HackerNews 之类的替代品。你不依赖口碑或算法推送，而是整理自己最喜爱的作者的列表，并使用订阅阅读器，不必强迫症似地直接去查看个人网站有没有更新。

有几种具体的标准实现了一般的订阅理念。最初的一种是 RSS。它是糟糕的、含糊的、过于复杂的标准。不要使用它，而应当使用 #link("https://www.ietf.org/rfc/rfc4287.txt")[Atom]，这是清楚得多、简单得多的标准。每当讨论“RSS”时（如本文），通常指的是 Atom。关于两者区别的更具体的讨论，见 #link("https://nullprogram.com/blog/2013/09/23/")[Atom vs. RSS]。

虽然更简单，但 Atom 并不简单。偶然复杂性的一大来源是，Atom 订阅是需要嵌入 HTML 的 XML 文档。由于 HTML 几乎就像 XML，很容易把转义弄错。真正好的、简单的标准是 #link("https://www.jsonfeed.org")[JSON Feed]。然而，截至 2025 年，它似乎完全无人维护。这非常不幸。希望有人从原来的创建者那里接手维护。

== 关于订阅阅读器

如前所述，虽然我喜欢 RSS 背后的想法，但现有的 RSS 阅读器没有一个适合我。它们试图做的比我所需要的多。经典的 RSS 阅读器会获取文章的全部内容，保存下来供离线阅读，并用嵌入的网页浏览器来渲染内容。我不需要这些。我更喜欢用自己平常的浏览器（偶尔用它的阅读模式），在作者的网站上阅读文章。我唯一需要的是通知。

== 行不通的：客户端阅读器

我第一次尝试做自己的 RSS 阅读器，是创建一个把状态存储在浏览器本地存储中的网页。这个想法败给了 CORS。一般说来，如果客户端 JavaScript 作 `fetch`，它只能从托管页面本身的域获取资源。但订阅源托管在其他域上。

== 行得通的：SSR

我有一个博客。你正在读它。现在，我把个性化的订阅列表作为这个博客构建过程的一部分来构建。它托管在 #display[#link("https://matklad.github.io/blogroll.html")]

这个列表是无状态的：对关注的每个订阅源，我显示最新的三篇文章，较新的在上面。我不维护已读/未读状态。如果不记得自己有没有读过某篇文章，不妨重读一遍！我可以从任何设备访问这个列表。

虽然它主要是给我自己用的，但列表是公开可用的，本博客的一些读者也许会感兴趣。希望它也有助于提升我所关注的博客的 page rank！

事实来源是 #link("https://github.com/matklad/matklad.github.io/blob/ea7bc5161d7b2bc12a7a004408caaefb509b9f92/content/blogroll.txt")[blogroll.txt]。它是简单的链接列表，每行一个链接。最初，我试过使用 OPML，但对我在这里的需要来说，它实在太复杂，而且手工修改很不方便。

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

而数据是这样在构建过程中转换为 HTML 的：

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

略有关联的是，另一种模式是维护一份永久收藏的链接列表：

#display[#link("https://matklad.github.io/links.html")]
