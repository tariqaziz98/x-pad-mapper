#!/usr/bin/env python3
"""Puts docs/style.css and docs/controller.js inside the web pages. Run it after changing either file: python3 site.py
Browsers save files for a while. With everything in one page, they can never show a new page with an old style file, or the other way round."""
import pathlib, re
docs = pathlib.Path(__file__).parent / "docs"
css, js = (docs / "style.css").read_text(), (docs / "controller.js").read_text()
assert "</style" not in css and "</script" not in js
for name in ("index.html", "manual.html"):
    page = (docs / name).read_text()
    page, n = re.subn(r'<link rel="stylesheet"[^>]*>|<style id="site">.*?</style>', lambda _: f'<style id="site">\n{css}</style>', page, flags=re.S)
    assert n == 1, name
    if name == "index.html":
        page, n = re.subn(r'<script src="controller\.js[^>]*></script>|<script id="controller">.*?</script>', lambda _: f'<script id="controller">\n{js}</script>', page, flags=re.S)
        assert n == 1, name
    (docs / name).write_text(page)
