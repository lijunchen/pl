"""Map okmij.org URLs to the Oleg essays that translate them.

Writes oleg-cn/okmij-targets.json, which oleg-cn/common.typ reads to send links
to a translated page to the translation instead. Run from the repository root
after adding or renaming an essay; scripts/pages/build.py runs it too.
"""

import json
from pathlib import Path
import re

SOURCE = Path("oleg-cn")
PREFIX = "https://okmij.org/ftp/"

# Pages served under two names on okmij.org.
ALIASES = {
    "Haskell/misc.html": "Haskell/",
    "Computation/generators.html": "continuations/generators.html",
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


def targets(source=SOURCE):
    """Return the URL keys of each essay ("pages", key -> file stem), the
    essays' title labels ("labels", stem -> label) and what normalize() needs.

    Only the source note (#note[原文：…]) identifies a translation: the first
    link there is the essay's own page, later links in the same note are pages
    or sections merged into it. A key with a fragment names a single section
    translated as an essay of its own.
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
        # Only the first sentence names sources (plus the okmij.org index entry,
        # "索引页条目见…", for a post kept outside the site's pages); later
        # sentences mention related pages.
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
    return {"prefix": PREFIX, "aliases": ALIASES,
            "pages": dict(sorted(pages.items())), "labels": labels}


def write(source=SOURCE):
    path = source / "okmij-targets.json"
    path.write_text(json.dumps(targets(source), ensure_ascii=False, indent=1) + "\n")
    return path


if __name__ == "__main__":
    print(write())
