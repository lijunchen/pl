// Reader behaviour: keep the contents menu open on wide screens, and open
// footnotes in place instead of jumping to the end of the chapter.

const menu = document.querySelector(".book-sidebar details");
const desktop = matchMedia("(min-width: 60rem)");
function fitMenu() { if (menu) menu.open = desktop.matches; }
fitMenu();
desktop.addEventListener("change", fitMenu);

// In the long book's menu, mark the section being read and keep it in view.
const follow = document.querySelector(".book-sidebar.follow");
if (follow) {
  const items = [...follow.querySelectorAll('ul ul a[href^="#"]')]
    .map((link) => [link, document.getElementById(decodeURIComponent(link.hash.slice(1)))])
    .filter(([, target]) => target);
  let current = null, waiting = false;
  function reveal(link) {
    if (!desktop.matches || !link) return;
    const box = follow.getBoundingClientRect(), item = link.getBoundingClientRect();
    if (item.top < box.top + 40 || item.bottom > box.bottom - 40) {
      follow.scrollTop += item.top - box.top - box.height / 3;
    }
  }
  function track() {
    waiting = false;
    const line = innerHeight / 4;
    let next = null;
    for (const [link, target] of items) {
      if (target.getBoundingClientRect().top > line) break;
      next = link;
    }
    if (next === current) return;
    current?.removeAttribute("aria-current");
    next?.setAttribute("aria-current", "location");
    current = next;
    reveal(next);
  }
  reveal(follow.querySelector('[aria-current="page"]'));
  track();
  addEventListener("scroll", () => {
    if (!waiting) { waiting = true; requestAnimationFrame(track); }
  }, { passive: true });
}

const pop = document.createElement("aside");
pop.className = "note-pop";
pop.id = "note-pop";
pop.setAttribute("role", "note");
pop.hidden = true;
document.body.append(pop);
let opened = null;

for (const ref of document.querySelectorAll('[role="doc-noteref"] a, a.gc-term')) {
  ref.setAttribute("aria-controls", "note-pop");
  ref.setAttribute("aria-expanded", "false");
}

function close() {
  pop.hidden = true;
  opened?.setAttribute("aria-expanded", "false");
  opened = null;
}

function place(ref) {
  const r = ref.getBoundingClientRect();
  // Stay inside the reading column so the note never covers the contents menu.
  const column = (document.querySelector("main") ?? document.body).getBoundingClientRect();
  const min = Math.max(12, column.left), max = Math.min(innerWidth - 12, column.right);
  const width = Math.min((pop.classList.contains("wide") ? 48 : 28) * 16, max - min);
  pop.style.width = `${width}px`;
  const left = Math.min(Math.max(min, r.left + r.width / 2 - width / 2), max - width);
  pop.style.left = `${left + scrollX}px`;
  // A previewed algorithm or figure can be tall: give it the roomier side of the line and let it scroll.
  const wide = pop.classList.contains("wide"), under = innerHeight - r.bottom, over = r.top;
  pop.style.maxHeight = wide ? `${Math.max(under, over, 200) - 20}px` : "";
  const height = pop.offsetHeight;
  const above = under < height + 8 && (wide ? over > under : over - 8 - height > 0);
  pop.style.top = `${(above ? r.top - 8 - height : r.bottom + 8) + scrollY}px`;
}

function show(ref, ...content) {
  pop.classList.toggle("wide", content.some((part) => part.matches?.(".preview")));
  pop.replaceChildren(...content);
  pop.hidden = false;
  ref.setAttribute("aria-expanded", "true");
  opened = ref;
  place(ref);
  return true;
}

// A glossary term carries its definition in the tooltip; show it in place, with a link to the entry.
function define(ref) {
  const name = document.createElement("b"), text = document.createElement("p");
  name.textContent = ref.dataset.term;
  text.append(name, "　", ref.title);
  return show(ref, text, jump(ref, "在术语表中查看"));
}

// A citation shows its entry in place. The bibliography is one long page, so fetch it once, on first use;
// if that fails, follow the link as usual.
const pages = new Map();
function page(address) {
  if (!pages.has(address)) {
    pages.set(address, fetch(address).then((reply) => {
      if (!reply.ok) throw new Error(reply.status);
      return reply.text();
    }).then((text) => new DOMParser().parseFromString(text, "text/html")));
  }
  return pages.get(address);
}

function jump(ref, text) {
  const more = document.createElement("a");
  more.href = ref.href;
  more.textContent = text;
  return more;
}

async function cite(ref) {
  const address = ref.href.split("#")[0];
  try {
    const entry = (await page(address)).getElementById(decodeURIComponent(ref.hash.slice(1)));
    const text = document.importNode(entry.closest("p") ?? entry.querySelector("p") ?? entry, true);
    for (const el of [text, ...text.querySelectorAll("[id]")]) el.removeAttribute("id");
    close();
    show(ref, text, jump(ref, "在参考文献中查看"));
  } catch {
    pages.delete(address);
    location.href = ref.href;
  }
}

// A reference to an algorithm, figure or table out of view shows a copy in place. Drawings use the glyphs defined in
// their own page, so only algorithms are brought in from another chapter.
async function preview(ref) {
  const address = ref.href.split("#")[0], here = address === location.href.split("#")[0];
  try {
    const target = (here ? document : await page(address)).getElementById(decodeURIComponent(ref.hash.slice(1)));
    const copy = document.importNode(target, true), box = document.createElement("div");
    for (const el of [copy, ...copy.querySelectorAll("[id]")]) el.removeAttribute("id");
    if (!here) {
      const file = address.split("/").pop();
      for (const link of copy.querySelectorAll('a[href^="#"]')) link.setAttribute("href", file + link.getAttribute("href"));
    }
    box.className = "preview sl-markdown-content";
    box.append(copy);
    close();
    if (here) mark(target, ref);
    const lines = mark(copy, ref);
    show(ref, jump(ref, "转到原处"), box);
    if (lines.length) pop.scrollTop = lines[0].offsetTop - pop.clientHeight / 2;
  } catch {
    pages.delete(address);
    location.href = ref.href;
  }
}

// Mark the lines of an algorithm that a reference such as “第 16～17 行” names (data-lines="16-17").
function mark(algorithm, ref) {
  const named = ref.closest("[data-lines]")?.dataset.lines.split(",").map((part) => part.split("-").map(Number)) ?? [];
  const lines = [...algorithm.querySelectorAll(".algo-line")];
  for (const line of lines) {
    const number = Number(line.querySelector(".gc-ln")?.textContent);
    line.classList.toggle("named", named.some(([from, to = from]) => from <= number && number <= to));
  }
  return lines.filter((line) => line.classList.contains("named"));
}

function inView(id) {
  const box = document.getElementById(id)?.getBoundingClientRect();
  return box && Math.min(box.bottom, innerHeight) - Math.max(box.top, 0) > 0.6 * box.height;
}

function open(ref) {
  if (ref.matches(".gc-term")) return define(ref);
  const note = document.getElementById(decodeURIComponent(ref.hash.slice(1)));
  if (!note) return false;
  const body = note.cloneNode(true);
  body.querySelector('[role="doc-backlink"]')?.remove();
  for (const el of body.querySelectorAll("[id]")) el.removeAttribute("id");
  const number = document.createElement("span");
  number.className = "note-pop-number";
  number.textContent = ref.textContent;
  return show(ref, number, ...body.childNodes);
}

document.addEventListener("click", (event) => {
  const ref = event.target.closest('[role="doc-noteref"] a, a.gc-term');
  if (ref) {
    if (event.ctrlKey || event.metaKey || event.shiftKey) return;
    const same = ref === opened;
    close();
    if (!same && open(ref)) event.preventDefault();
    else if (same) event.preventDefault();
    return;
  }
  const plain = !event.ctrlKey && !event.metaKey && !event.shiftKey;
  const source = plain && event.target.closest('main a[href^="references.html#gc-ref-"]');
  const exhibit = plain && event.target.closest('main a:is([href*="#gc-alg-"], [href^="#gc-fig-"], [href^="#gc-tab-"])');
  const id = exhibit && decodeURIComponent(exhibit.hash.slice(1));
  const local = exhibit && document.getElementById(id);
  const lines = local && exhibit.closest("[data-lines]") ? mark(local, exhibit) : [];
  const seen = (line) => line.getBoundingClientRect().top >= 0 && line.getBoundingClientRect().bottom <= innerHeight;
  if (lines.length && lines.every(seen)) {
    event.preventDefault();
    close();
    return;
  }
  if (source || (exhibit && (lines.length || !inView(id)))) {
    event.preventDefault();
    if ((source || exhibit) === opened) close();
    else if (source) cite(source);
    else preview(exhibit);
    return;
  }
  if (opened && (!pop.contains(event.target) || event.target.closest('a[href^="#"], a[href*=".html"]'))) close();
});
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && opened) {
    const ref = opened;
    close();
    ref.focus();
  }
});
addEventListener("resize", () => opened && place(opened));

// The search page: look for every word of the query in the plain text of each section.
const results = document.querySelector(".search-results");
if (results) {
  const query = new URLSearchParams(location.search).get("q")?.trim() ?? "";
  const status = document.querySelector(".search-status");
  for (const box of document.querySelectorAll('.book-search input')) box.value = query;
  if (query) search(query);
  else document.querySelector("main .book-search input").focus();

  async function search(query) {
    status.textContent = "正在搜索……";
    let corpus;
    try {
      const reply = await fetch("search.json");
      if (!reply.ok) throw new Error(reply.status);
      corpus = await reply.json();
    } catch {
      status.textContent = "无法读取搜索索引。";
      return;
    }
    const words = [...new Set(query.toLowerCase().split(/\s+/))].map(pattern);
    const hits = [];
    for (const [page, title, sections] of corpus) {
      for (const [anchor, heading, text] of sections) {
        if (!words.every((word) => text.search(word) >= 0 || heading.search(word) >= 0)) continue;
        const count = words.reduce((sum, word) => sum + (text.match(word)?.length ?? 0), 0);
        const inHead = words.filter((word) => heading.search(word) >= 0).length;
        hits.push({ page, title, anchor, heading, text, count, score: page === "references" ? 0 : inHead * 20 + Math.min(count, 19) });
      }
    }
    hits.sort((a, b) => b.score - a.score);
    const shown = hits.slice(0, 60);
    status.textContent = !hits.length ? `没有找到“${query}”。`
      : `找到 ${hits.length} 处小节或条目` + (hits.length > shown.length ? `，列出最相关的 ${shown.length} 处。` : "。");
    results.replaceChildren(...shown.map((hit) => item(hit, words)));
    translate(query.toLowerCase(), corpus);
  }

  // “标记清扫” also finds “标记-清扫”, and “G1回收器” finds “G1 回收器”.
  function pattern(word) {
    const han = (c) => /\p{Script=Han}/u.test(c), chars = [...word];
    return new RegExp(chars.map((c, i) => {
      const next = chars[i + 1], self = c === "-" && i && next ? "[- ]?" : c.replace(/[\\^$.*+?()[\]{}|/]/g, "\\$&");
      if (!next || c === "-" || next === "-") return self;
      return self + (han(c) && han(next) ? "-?" : han(c) !== han(next) ? " ?" : "");
    }).join(""), "giu");
  }

  // The book is in Chinese: for an English term, offer to search for its translation.
  function translate(query, corpus) {
    const plain = (term) => term.toLowerCase().replaceAll("-", " ").replace(/s$/, "");
    if (!/^[a-z][a-z0-9 -]{2,}$/.test(query)) return;
    const found = [];
    for (const [, name, text] of corpus.find(([page]) => page === "glossary")?.[2] ?? []) {
      const english = text.match(/^（([^）]+)）/)?.[1];
      if (!english || !/[\u4e00-\u9fff]/.test(name)) continue;
      const term = plain(english), wanted = plain(query);
      const rank = term === wanted ? 0 : term.startsWith(wanted + " ") ? 1 : ` ${term} `.includes(` ${wanted} `) ? 2 : 3;
      if (rank < 3) found.push([rank, name, english]);
    }
    if (!found.length) return;
    found.sort((a, b) => a[0] - b[0]);
    status.append(document.createElement("br"), "本书译名：");
    found.slice(0, 6).forEach(([, name, english], i) => {
      const link = document.createElement("a");
      link.href = "?q=" + encodeURIComponent(name.replace(/（.*?）/g, "").split("；")[0]);
      link.textContent = name;
      status.append(i ? "、" : "", link, `（${english}）`);
    });
  }

  function item({ page, title, anchor, heading, text, count }, words) {
    const li = document.createElement("li"), link = document.createElement("a"), where = document.createElement("span");
    link.href = `${page}.html${anchor && "#" + anchor}`;
    link.textContent = heading;
    where.className = "search-where";
    where.textContent = (heading === title ? "" : title) + (count > 1 ? `　${count} 次` : "");
    li.append(link, where);
    // Quote the lines that hold the most words of the query.
    const lines = text.split("\n").map((line) => [words.filter((w) => line.search(w) >= 0).length, line])
      .filter(([n]) => n).sort((a, b) => b[0] - a[0]).slice(0, 2);
    if (!lines.length && text) lines.push([0, text.split("\n")[0]]);  // found by its heading alone
    for (const [n, line] of lines) {
      const p = document.createElement("p"), to = document.createElement("a");
      to.href = link.getAttribute("href") + (n ? textFragment(line, words, anchor) : "");
      to.append(...quote(line, words));
      p.append(to);
      li.append(p);
    }
    return li;
  }

  // Scroll to the clause that holds the first match; a browser that cannot find it goes to the section.
  function textFragment(line, words, anchor) {
    const at = Math.min(...words.map((w) => line.search(w)).filter((i) => i >= 0));
    const stop = /[，。；：！？、（）“”]/;
    let from = at, to = at;
    const widen = () => {
      while (from > 0 && !stop.test(line[from - 1])) from--;
      while (to < line.length && !stop.test(line[to])) to++;
    };
    widen();
    // A clause of a word or two could be found anywhere on the page: take in its neighbours.
    while (to - from < 10 && (from > 0 || to < line.length)) {
      from = Math.max(0, from - 1);
      to = Math.min(line.length, to + 1);
      widen();
    }
    const clause = line.slice(from, to).trim();
    return clause ? `${anchor ? "" : "#"}:~:text=${encodeURIComponent(clause).replaceAll("-", "%2D")}` : "";
  }

  function quote(line, words) {
    const p = document.createDocumentFragment();
    const found = words.flatMap((w) => [...line.matchAll(w)]).sort((a, b) => a.index - b.index || b[0].length - a[0].length);
    // Math letters take two code units: do not cut one in half.
    const whole = (at) => /[\uDC00-\uDFFF]/.test(line[at] ?? "") ? at - 1 : at;
    const start = found.length && found[0].index > 45 ? whole(found[0].index - 35) : 0;
    const end = whole(Math.min(line.length, start + 130));
    if (start) p.append("……");
    let i = start;
    for (const match of found) {
      if (match.index < i || match.index >= end) continue;
      const mark = document.createElement("mark");
      mark.textContent = match[0];
      p.append(line.slice(i, match.index), mark);
      i = match.index + match[0].length;
    }
    p.append(line.slice(i, end));
    if (end < line.length) p.append("……");
    return [p];
  }
}

// "/" goes to the search box.
document.addEventListener("keydown", (event) => {
  const box = document.querySelector(".book-search input");
  if (event.key !== "/" || !box || event.ctrlKey || event.metaKey || event.altKey
      || event.target.closest?.("input, textarea, select, [contenteditable]")) return;
  event.preventDefault();
  box.focus();
  box.select();
});
