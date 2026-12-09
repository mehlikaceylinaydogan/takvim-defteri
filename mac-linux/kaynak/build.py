#!/usr/bin/env python3
"""Takvim Defteri'nin Mac/Linux surumu icin web/index.html uretir.

Kaynak: takvimin Claude/HTML surumu (claude-artifact/index.html). Ondan tek farki:
- Google Fonts yerine fontlar web/fonts icinden gelir (internetsiz de dogru gorunur),
- Claude'a ozel bildirim satiri kalkar,
- kopru.css ve kopru.js eklenir (yerel Swift / Python uygulamasina baglanir).

Kullanim:  python3 kaynak/build.py [kaynak-html]
"""
import pathlib, re, sys

KOK = pathlib.Path(__file__).resolve().parent.parent
kaynak = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else KOK.parent / 'claude-artifact' / 'index.html'
html = kaynak.read_text(encoding='utf-8')

html, n1 = re.subn(r'<link rel="preconnect"[^>]*>\s*', '', html)
html, n2 = re.subn(r'<link rel="stylesheet" href="https://fonts\.googleapis\.com[^>]*>\s*', '', html)
html, n3 = re.subn(r'<script type="application/json" id="claude-artifacts-manifest">.*?</script>\s*', '', html, flags=re.S)
assert n2 == 1 and n3 == 1, 'kaynak HTML beklenen bicimde degil'

css = (KOK / 'kaynak' / 'kopru.css').read_text(encoding='utf-8')
js = (KOK / 'kaynak' / 'kopru.js').read_text(encoding='utf-8')
ek = f'<style>\n{css}</style>\n<script>\n{js}</script>\n'
# kopru, takvimin kendi kodundan once calismali: ilk <style>'dan hemen once koy
i = html.index('<style>')
html = html[:i] + ek + html[i:]

cikti = KOK / 'web' / 'index.html'
cikti.parent.mkdir(parents=True, exist_ok=True)
cikti.write_text(html, encoding='utf-8')
print('yazildi:', cikti, f'({len(html)//1024} KB)')
