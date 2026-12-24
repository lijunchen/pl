"""Map okmij.org URLs to the Oleg essays that translate them.

Writes oleg-cn/okmij-targets.json, which oleg-cn/common.typ reads to send links
to a translated page to the translation instead. Run from the repository root
after adding or renaming an essay; scripts/pages/build.py runs it too.

A link to a section (url#fragment) goes to the translation only if that
section is on the translated page. The anchors of each translated page are
kept in oleg-cn/okmij-anchors.json; `--fetch` downloads the pages again to
refresh it (needed after adding an essay for a new page). Some anchors on
okmij.org index pages are entries pointing to another page
(<a name="HList" href="dependent-types.html#HList">); a link to such an
anchor follows the entry.
"""

import json
from pathlib import Path
import re
import sys
from urllib.parse import urljoin
from urllib.request import urlopen

SOURCE = Path("oleg-cn")
PREFIX = "https://okmij.org/ftp/"

# Pages served under two names on okmij.org.
ALIASES = {
    "Haskell/misc.html": "Haskell/",
    "Computation/generators.html": "continuations/generators.html",
    "Computation/Computation.html": "Computation/",
    "ML/ML.html": "ML/",
    "Perl/Perl.html": "Perl/",
    "Prolog/Prolog.html": "Prolog/",
    "meta-programming/Generative.html": "meta-programming/",
    "typed-formatting/": "typed-formatting/FPrintScan.html",
    "tagless-final/tagless-typed.html": "tagless-final/",
    "c++-digest/": "cpp-digest/",
    "c++-digest/Functional-Cpp.html": "cpp-digest/Functional-Cpp.html",
    "c++-digest/computable-include.txt": "cpp-digest/computable-include.txt",
    "c++-digest/tcp_relay.txt": "cpp-digest/tcp_relay.txt",
    "LinAlg.README.txt": "Algorithms/LinAlg/README.txt",
    "c++-digest/Lambda-CPP-more.html": "cpp-digest/Lambda-CPP-more.html",
}

# Sections of a page that were translated as an essay of their own, under
# another URL. The key is in normalize() form.
SECTION_ALIASES = {
    "Haskell/#perfect-shuffle": "Haskell/AlgorithmsH.html#perfect-shuffle",
}


def normalize(url):
    """Strip the site prefix and a trailing index.html; keep the fragment."""
    key = url.removeprefix(PREFIX)
    page, _, fragment = key.partition("#")
    page = page.removesuffix("index.html")
    page = ALIASES.get(page, page)
    return page + ("#" + fragment if fragment else "")


def essays(source=SOURCE):
    """Return ({key: stem}, {stem: label}) from the essays' source notes.

    Only the source note (#note[原文…]) identifies a translation: the links in
    its first sentence (and in a sentence "索引页条目见…" naming the index entry
    of a post kept outside the site's pages) are the essay's own page and the
    pages or sections merged into it. A key with a fragment names a single
    section translated as an essay of its own.
    """
    pages, merged, labels = {}, {}, {}
    # Essays not yet included in the book have no page to link to.
    included = re.findall(r'^#include "content/([^"]+)\.typ"$', (source / "oleg-cn.typ").read_text(), re.M)
    for path in sorted((source / "content").glob("*.typ")):
        if path.stem not in included:
            continue
        text = path.read_text()
        title = re.search(r"^= .*<(oleg-[^>]+)>\s*$", text, re.M)
        note = re.search(r"^#note\[原文.*$", text, re.M)
        if not title or not note:
            continue
        labels[path.stem] = title[1]
        sentences = note[0].split("。")
        first = sentences[0] + "".join(x for x in sentences[1:] if x.lstrip().startswith("索引页条目见"))
        urls = re.findall(r'#link\("(' + re.escape(PREFIX) + r'[^"]*)"\)', first)
        for i, url in enumerate(urls):
            (pages if i == 0 else merged).setdefault(normalize(url), path.stem)
    for key, stem in merged.items():
        pages.setdefault(key, stem)
    for key, alias in SECTION_ALIASES.items():
        if alias in pages:
            pages.setdefault(key, pages[alias])
    return pages, labels


def fetch_anchors(pages, old=None):
    """Download each translated page; return its anchors and forwarding entries.
    A page that cannot be downloaded keeps its entries from old."""
    old = old or {"anchors": {}, "forwards": {}}
    anchors, forwards = {}, {}
    for key in sorted({k for k in pages if "#" not in k}):
        url = PREFIX + key
        try:
            html = urlopen(url, timeout=60).read().decode("utf-8", "replace")
        except Exception as e:
            print(f"skip {url}: {e}", file=sys.stderr)
            if key in old["anchors"]:
                anchors[key] = old["anchors"][key]
            forwards.update((k, v) for k, v in old["forwards"].items() if k.startswith(key + "#"))
            continue
        names = set()
        for tag in re.findall(r"<a\b[^>]*>", html, re.I):
            name = re.search(r'\b(?:name|id)\s*=\s*"?([^"\s>]+)', tag, re.I)
            if not name:
                continue
            href = re.search(r'\bhref\s*=\s*"?([^"\s>]+)', tag, re.I)
            if href and not href[1].startswith("#"):
                target = urljoin(url, href[1])
                if target.startswith(PREFIX):
                    forwards[f"{key}#{name[1]}"] = target
                    continue
            names.add(name[1])
        names.update(re.findall(r'<(?!a\b)\w+\b[^>]*\bid\s*=\s*"?([^"\s>]+)', html, re.I))
        anchors[key] = sorted(names)
    return {"anchors": anchors, "forwards": dict(sorted(forwards.items()))}


def targets(source=SOURCE):
    """Everything common.typ needs; see okmij-target() there and resolve() here."""
    pages, labels = essays(source)
    path = source / "okmij-anchors.json"
    extra = json.loads(path.read_text()) if path.exists() else {"anchors": {}, "forwards": {}}
    return {"prefix": PREFIX, "aliases": ALIASES,
            "pages": dict(sorted(pages.items())), "labels": labels, **extra}


def resolve(url, data, depth=0):
    """Return the stem of the essay translating url, or None (keep the link)."""
    key = normalize(url)
    pages = data["pages"]
    if key in pages:
        return pages[key]
    if "#" not in key:
        return None
    if key in data["forwards"] and depth < 3:
        return resolve(data["forwards"][key], data, depth + 1)
    page, fragment = key.split("#", 1)
    if page not in pages:
        return None
    known = data["anchors"].get(page)
    return pages[page] if known is None or fragment in known else None


def write(source=SOURCE, fetch=False):
    if fetch:
        pages, _ = essays(source)
        path = source / "okmij-anchors.json"
        old = json.loads(path.read_text()) if path.exists() else None
        path.write_text(json.dumps(fetch_anchors(pages, old), indent=1) + "\n")
    path = source / "okmij-targets.json"
    path.write_text(json.dumps(targets(source), ensure_ascii=False, indent=1) + "\n")
    return path


if __name__ == "__main__":
    print(write(fetch="--fetch" in sys.argv))
