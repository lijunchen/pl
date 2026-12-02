// Reader behaviour: keep the contents menu open on wide screens, and open
// footnotes in place instead of jumping to the end of the chapter.

const menu = document.querySelector(".book-sidebar details");
const desktop = matchMedia("(min-width: 60rem)");
function fitMenu() { if (menu) menu.open = desktop.matches; }
fitMenu();
desktop.addEventListener("change", fitMenu);

const pop = document.createElement("aside");
pop.className = "note-pop";
pop.id = "note-pop";
pop.setAttribute("role", "note");
pop.hidden = true;
document.body.append(pop);
let opened = null;

for (const ref of document.querySelectorAll('[role="doc-noteref"] a')) {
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

function open(ref) {
  const note = document.getElementById(decodeURIComponent(ref.hash.slice(1)));
  if (!note) return false;
  const body = note.cloneNode(true);
  body.querySelector('[role="doc-backlink"]')?.remove();
  for (const el of body.querySelectorAll("[id]")) el.removeAttribute("id");
  const number = document.createElement("span");
  number.className = "note-pop-number";
  number.textContent = ref.textContent;
  pop.replaceChildren(number, ...body.childNodes);
  pop.hidden = false;
  ref.setAttribute("aria-expanded", "true");
  opened = ref;
  place(ref);
  return true;
}

document.addEventListener("click", (event) => {
  const ref = event.target.closest('[role="doc-noteref"] a');
  if (ref) {
    const same = ref === opened;
    close();
    if (!same && open(ref)) event.preventDefault();
    else if (same) event.preventDefault();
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
