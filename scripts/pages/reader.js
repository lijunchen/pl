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
  const width = Math.min(28 * 16, max - min);
  pop.style.width = `${width}px`;
  const left = Math.min(Math.max(min, r.left + r.width / 2 - width / 2), max - width);
  pop.style.left = `${left + scrollX}px`;
  const height = pop.offsetHeight;
  const above = r.bottom + 8 + height > innerHeight && r.top - 8 - height > 0;
  pop.style.top = `${(above ? r.top - 8 - height : r.bottom + 8) + scrollY}px`;
}

function show(ref, ...content) {
  pop.replaceChildren(...content);
  pop.hidden = false;
  ref.setAttribute("aria-expanded", "true");
  opened = ref;
  place(ref);
  return true;
}

// A glossary term carries its definition in the tooltip; show it in place, with a link to the entry.
function define(ref) {
  const name = document.createElement("b"), text = document.createElement("p"), more = document.createElement("a");
  name.textContent = ref.dataset.term;
  text.append(name, "　", ref.title);
  more.href = ref.href;
  more.textContent = "在术语表中查看";
  return show(ref, text, more);
}

// A citation shows its entry in place. The bibliography is one long page, so fetch it once, on first use;
// if that fails, follow the link as usual.
let bibliography = null;
async function cite(ref) {
  try {
    bibliography ??= fetch(ref.href.split("#")[0]).then((reply) => {
      if (!reply.ok) throw new Error(reply.status);
      return reply.text();
    }).then((text) => new DOMParser().parseFromString(text, "text/html"));
    const entry = (await bibliography).getElementById(decodeURIComponent(ref.hash.slice(1)));
    const text = document.importNode(entry.closest("p") ?? entry.querySelector("p") ?? entry, true);
    for (const el of [text, ...text.querySelectorAll("[id]")]) el.removeAttribute("id");
    const more = document.createElement("a");
    more.href = ref.href;
    more.textContent = "在参考文献中查看";
    close();
    show(ref, text, more);
  } catch {
    bibliography = null;
    location.href = ref.href;
  }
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
  const source = event.target.closest('main a[href^="references.html#gc-ref-"]');
  if (source && !event.ctrlKey && !event.metaKey && !event.shiftKey) {
    event.preventDefault();
    if (source === opened) close();
    else cite(source);
    return;
  }
  if (opened && !pop.contains(event.target)) close();
});
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && opened) {
    const ref = opened;
    close();
    ref.focus();
  }
});
addEventListener("resize", () => opened && place(opened));
