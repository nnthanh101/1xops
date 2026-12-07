#!/usr/bin/env python3
"""Build a plugin's overview pages from their source: one layout and one data file per page.

    pages.py build   <plugin folder>                      write every page that has a data file in <folder>/pages/
    pages.py check   <plugin folder>                      exit 1 when a page differs from its build, with the first line
    pages.py layout  <page.html> <layout.html>            start a layout from a page: the page with its slots emptied
    pages.py extract <page.html> <layout.html> <data.json>  read a page's slots into a data file

A layout is the page's HTML with every `data-slot` element left empty. A data file names its layout and its page and
holds what goes into each slot. The page is output, never edited by hand: change the data or the layout, then build.
`extract` only writes a data file whose build gives the page back byte for byte, so nothing on a page is lost.

Business purpose: a reviewer can read, change and improve the pages as code and data, and a hand edit is caught.
Standard library only.

Copyright 2026 Nhat-Thanh Nguyen (nnthanh101@gmail.com), OceanSoft.io. Apache-2.0.
"""
import json
import os
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr"}
ROOT = {"html", "body"}  # a slot on these carries attributes only (brand colours, page class); its content is the page
ATTR = re.compile(r'([^\s=<>"\'/]+)="([^"]*)"')


class Fail(Exception):
    pass


class Slot:
    def __init__(self, name, tag, start, tag_end, inner_end):
        self.name, self.tag, self.start, self.tag_end, self.inner_end = name, tag, start, tag_end, inner_end
        self.key = name


class _Scan(HTMLParser):
    """Finds every element that carries data-slot, with the offsets of its start tag and of its content."""

    def __init__(self, text):
        super().__init__(convert_charrefs=False)
        self.line_start = [0] + [m.end() for m in re.finditer("\n", text)]
        self.open, self.found = [], []
        self.feed(text)
        self.close()

    def _offset(self):
        line, col = self.getpos()
        return self.line_start[line - 1] + col

    def handle_starttag(self, tag, attrs):
        if tag in VOID:
            return
        start = self._offset()
        self.open.append((tag, dict(attrs).get("data-slot"), start, start + len(self.get_starttag_text())))

    def handle_startendtag(self, tag, attrs):  # <use .../>: no content, never a slot
        pass

    def handle_endtag(self, tag):
        for i in range(len(self.open) - 1, -1, -1):
            if self.open[i][0] == tag:
                _, name, start, tag_end = self.open[i]
                del self.open[i:]  # an element left open inside this one ends with it
                if name:
                    self.found.append(Slot(name, tag, start, tag_end, self._offset()))
                return


def slots(text):
    """The slots a build fills, in page order: root slots, and every other slot that is not inside another slot."""
    out, covered_to, seen = [], -1, {}
    for s in sorted(_Scan(text).found, key=lambda s: s.start):
        if s.tag not in ROOT:
            if s.start < covered_to:
                continue  # inside another slot: part of that slot's content
            covered_to = s.inner_end
        seen[s.name] = seen.get(s.name, 0) + 1
        if seen[s.name] > 1:
            s.key = f"{s.name}#{seen[s.name]}"  # the same fact shown twice on a page
        out.append(s)
    return out


def _attrs(tag_text):
    return dict(ATTR.findall(tag_text))


def _with_attrs(tag_text, changes, key):
    for name, value in changes.items():
        pattern = rf'(\s{re.escape(name)}=")[^"]*(")'
        tag_text, n = re.subn(pattern, lambda m, v=value: m.group(1) + v + m.group(2), tag_text, count=1)
        if n != 1:
            raise Fail(f"slot {key}: the layout's tag has no {name} attribute to set")
    return tag_text


def _text(value):
    return "\n".join(value) if isinstance(value, list) else value


def _lines(html):
    return html.split("\n") if "\n" in html else html  # one list item per line keeps a change readable in a diff


def render(layout, data):
    """The page: the layout with each slot filled from the data."""
    found = slots(layout)
    keys = [s.key for s in found]
    missing = [k for k in keys if k not in data]
    unknown = [k for k in data if k not in keys]
    if missing or unknown:
        raise Fail("data and layout disagree"
                   + (f"; no value for: {', '.join(missing)}" if missing else "")
                   + (f"; not in the layout: {', '.join(unknown)}" if unknown else ""))
    out, at = [], 0
    for s in found:
        value = data[s.key]
        changes = value.get("attrs", {}) if isinstance(value, dict) else {}
        out.append(layout[at:s.start])
        out.append(_with_attrs(layout[s.start:s.tag_end], changes, s.key))
        if s.tag in ROOT:
            at = s.tag_end
            continue
        out.append(_text(value["html"] if isinstance(value, dict) else value))
        at = s.inner_end
    out.append(layout[at:])
    return "".join(out)


def empty(page):
    """A layout made from a page: every slot's content removed, everything else kept."""
    out, at = [], 0
    for s in slots(page):
        if s.tag in ROOT:
            continue
        out.append(page[at:s.tag_end])
        at = s.inner_end
    out.append(page[at:])
    return "".join(out)


def read(page, layout):
    """The data that makes the layout render as the page, or Fail when the page holds something no slot carries."""
    in_page, in_layout = slots(page), slots(layout)
    if [s.key for s in in_page] != [s.key for s in in_layout]:
        a, b = [s.key for s in in_page], [s.key for s in in_layout]
        raise Fail("the page and the layout have different slots"
                   + f"; only on the page: {', '.join(k for k in a if k not in b) or 'none'}"
                   + f"; only in the layout: {', '.join(k for k in b if k not in a) or 'none'}")
    data = {}
    for p, l in zip(in_page, in_layout):
        mine, theirs = _attrs(page[p.start:p.tag_end]), _attrs(layout[l.start:l.tag_end])
        if mine.keys() != theirs.keys():
            raise Fail(f"slot {p.key}: the page's tag has attributes {sorted(mine)} and the layout's has {sorted(theirs)}")
        changes = {k: v for k, v in mine.items() if v != theirs[k]}
        html = None if p.tag in ROOT else _lines(page[p.tag_end:p.inner_end])
        if p.tag in ROOT:
            data[p.key] = {"attrs": changes}
        else:
            data[p.key] = {"attrs": changes, "html": html} if changes else html
    built = render(layout, data)
    if built != page:
        raise Fail("the page holds content outside its slots: " + first_difference(built, page))
    return data


def first_difference(built, page):
    a, b = built.split("\n"), page.split("\n")
    for n, (x, y) in enumerate(zip(a, b), 1):
        if x != y:
            return f"line {n}\n  build: {x.strip()[:160]}\n  page:  {y.strip()[:160]}"
    return f"the build has {len(a)} lines and the page has {len(b)}"


def sources(folder):
    files = sorted((Path(folder) / "pages").glob("*.json"))
    if not files:
        raise Fail(f"no data file in {Path(folder) / 'pages'}")
    for f in files:
        source = json.loads(f.read_text(encoding="utf-8"))
        layout = (f.parent / source["layout"]).read_text(encoding="utf-8")
        yield f, (f.parent / source["page"]).resolve(), render(layout, source["slots"])


def main(argv):
    try:
        if len(argv) == 3 and argv[1] in ("build", "check"):
            differ = 0
            built = list(sources(argv[2]))
            for _, page, html in built:
                if argv[1] == "build":
                    page.write_text(html, encoding="utf-8")
                    print(f"pages: wrote {page.name}")
                elif not page.exists() or page.read_text(encoding="utf-8") != html:
                    differ += 1
                    print(f"pages: {page.name} differs from its build: "
                          + (first_difference(html, page.read_text(encoding='utf-8')) if page.exists() else "no such file"))
            if argv[1] == "check":
                print(f"pages: {differ} of {len(built)} differ; change the data or the layout, then build" if differ
                      else f"pages: ok ({len(built)} of {len(built)} match their build)")
            return 1 if differ else 0
        if len(argv) == 4 and argv[1] == "layout":
            Path(argv[3]).write_text(empty(Path(argv[2]).read_text(encoding="utf-8")), encoding="utf-8")
            print(f"pages: wrote {argv[3]}")
            return 0
        if len(argv) == 5 and argv[1] == "extract":
            page, layout, out = Path(argv[2]), Path(argv[3]), Path(argv[4])
            data = read(page.read_text(encoding="utf-8"), layout.read_text(encoding="utf-8"))
            source = {"layout": os.path.relpath(layout, out.parent), "page": os.path.relpath(page, out.parent), "slots": data}
            out.write_text(json.dumps(source, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
            print(f"pages: wrote {out} ({len(data)} slots)")
            return 0
    except Fail as e:
        print(f"pages: {e}")
        return 2
    print(__doc__.strip())
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
