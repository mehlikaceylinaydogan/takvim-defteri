#!/usr/bin/env python3
"""Takvim Defteri, Linux masaustu widget'i (GTK 3 + WebKitGTK).

Cercevesiz, seffaf, masaustunde duran minik bir pencere. Simgeye tiklayinca
takvim paneli acilir. Takvimin kendisi ../web/index.html (Windows ve Claude
surumuyle ayni tasarim); bu dosya sadece pencereyi ve yerel isleri yapar.
"""
import json, os, pathlib, shutil, subprocess, sys, threading, urllib.request, webbrowser

import gi
gi.require_version('Gtk', '3.0')
gi.require_version('Gdk', '3.0')
try:
    gi.require_version('WebKit2', '4.1')
except ValueError:
    gi.require_version('WebKit2', '4.0')
from gi.repository import Gdk, GLib, Gtk, WebKit2

AD = 'takvim-defteri'
BURASI = pathlib.Path(__file__).resolve().parent
WEB = next(p for p in (BURASI / 'web', BURASI.parent / 'web') if (p / 'index.html').exists())
VERI = pathlib.Path(os.environ.get('XDG_DATA_HOME', pathlib.Path.home() / '.local/share')) / AD / 'veri'
ONBELLEK = pathlib.Path(os.environ.get('XDG_CACHE_HOME', pathlib.Path.home() / '.cache')) / AD
AYAR = pathlib.Path(os.environ.get('XDG_CONFIG_HOME', pathlib.Path.home() / '.config')) / AD / 'konum.json'
KUCUK = (80, 84)
GOOGLE = 'https://script.google.com/'


class Takvim:
    def __init__(self):
        self.acik = False
        self.w, self.h = KUCUK
        self.sag, self.ust = self.konum_oku()
        self.kayit = None

        self.win = Gtk.Window(title='Takvim Defteri')
        self.win.set_wmclass(AD, 'Takvim Defteri')
        self.win.set_decorated(False)
        self.win.set_skip_taskbar_hint(True)
        self.win.set_skip_pager_hint(True)
        self.win.set_keep_below(True)
        self.win.stick()  # tum calisma alanlarinda gorunsun
        self.win.set_app_paintable(True)
        vis = self.win.get_screen().get_rgba_visual()
        if vis is not None:
            self.win.set_visual(vis)
        self.win.connect('destroy', Gtk.main_quit)
        self.win.connect('configure-event', self.tasindi)

        VERI.mkdir(parents=True, exist_ok=True); ONBELLEK.mkdir(parents=True, exist_ok=True)
        dm = WebKit2.WebsiteDataManager(base_data_directory=str(VERI), base_cache_directory=str(ONBELLEK))
        ctx = WebKit2.WebContext.new_with_website_data_manager(dm)
        ucm = WebKit2.UserContentManager()
        ucm.add_script(WebKit2.UserScript("window.__takvimPlatform='linux';" + self.olcek_js(self.olcek(), 100 * self.olcek()),
                                          WebKit2.UserContentInjectedFrames.TOP_FRAME,
                                          WebKit2.UserScriptInjectionTime.START, None, None))
        ucm.connect('script-message-received::takvim', self.mesaj)
        ucm.register_script_message_handler('takvim')
        self.web = WebKit2.WebView(web_context=ctx, user_content_manager=ucm)
        s = self.web.get_settings()
        s.set_property('enable-developer-extras', bool(os.environ.get('TAKVIM_DEBUG')))
        s.set_property('allow-file-access-from-file-urls', True)
        self.web.set_background_color(Gdk.RGBA(0, 0, 0, 0))
        self.web.connect('decide-policy', self.gezinme)
        self.web.connect('context-menu', lambda *a: not os.environ.get('TAKVIM_DEBUG'))
        self.win.add(self.web)
        self.web.load_uri((WEB / 'index.html').as_uri())
        self.yerlestir()
        self.win.show_all()

    # ---------- konum ----------
    def calisma_alani(self):
        d = Gdk.Display.get_default()
        m = d.get_primary_monitor() or d.get_monitor(0)
        return m.get_workarea()

    def olcek(self):
        # Mehlika'nin Windows masaustunde (1920x1080) takvim 400x711 px: genisligin %20.8'i, yuksekligin %65.8'i.
        d = Gdk.Display.get_default()
        g = (d.get_primary_monitor() or d.get_monitor(0)).get_geometry()
        return max(0.45, min(1.3, min(g.width * 0.208 / 440, g.height * 0.658 / 760)))

    def olcek_js(self, z, h):
        # Takvim 440x760'lik tasarimda cizilir, CSS ile bu olcege kucultulur (yazilar orantili kalir)
        return ("try{document.documentElement.style.setProperty('--z','%.4f');"
                "document.documentElement.style.setProperty('--hh','%.1fpx')}catch(e){}" % (z, h / z))

    def js(self, kod):
        if hasattr(self.web, 'evaluate_javascript'):
            self.web.evaluate_javascript(kod, -1, None, None, None, None, None)
        else:
            self.web.run_javascript(kod, None, None, None)

    def konum_oku(self):
        try:
            k = json.loads(AYAR.read_text())
            wa = self.calisma_alani()
            if wa.x + 60 <= k['sag'] <= wa.x + wa.width + 10 and wa.y - 10 <= k['ust'] <= wa.y + wa.height - 60:
                return k['sag'], k['ust']
        except Exception:
            pass
        wa = self.calisma_alani()
        return wa.x + wa.width - 24, wa.y + 24

    def konum_yaz(self):
        self.kayit = None
        try:
            AYAR.parent.mkdir(parents=True, exist_ok=True)
            AYAR.write_text(json.dumps({'sag': self.sag, 'ust': self.ust}))
        except OSError:
            pass
        return False

    def tasindi(self, win, ev):
        # kullanici surukleyince sag ust koseyi hatirla (panel o koseden acilir)
        if (ev.width, ev.height) == (self.w, self.h):
            self.sag, self.ust = ev.x + ev.width, ev.y
            if self.kayit:
                GLib.source_remove(self.kayit)
            self.kayit = GLib.timeout_add(800, self.konum_yaz)
        return False

    def yerlestir(self):
        self.win.set_size_request(self.w, self.h)
        self.win.resize(self.w, self.h)
        self.win.move(int(self.sag - self.w), int(self.ust))

    # ---------- web tarafi ----------
    def gezinme(self, web, karar, tur):
        if tur == WebKit2.PolicyDecisionType.NAVIGATION_ACTION or tur == WebKit2.PolicyDecisionType.NEW_WINDOW_ACTION:
            uri = karar.get_navigation_action().get_request().get_uri()
            if not uri.startswith('file:') and not uri.startswith('about:'):
                karar.ignore()
                if uri.startswith(('https://', 'http://')):
                    webbrowser.open(uri)
                return True
        return False

    def cevap(self, id_, ok, deger):
        if not id_:
            return False
        self.js('window.__takvimCevap(%d,%s,%s[0])' % (id_, 'true' if ok else 'false', json.dumps([deger])))
        return False

    def mesaj(self, ucm, sonuc):
        try:
            v = sonuc.get_js_value() if hasattr(sonuc, 'get_js_value') else sonuc
            m = json.loads(v.to_string())
        except Exception:
            return
        id_, cmd, arg = m.get('id', 0), m.get('cmd'), m.get('arg')
        if cmd == 'http':
            if not isinstance(arg, str) or not arg.startswith(GOOGLE):
                return self.cevap(id_, False, 'izin yok')
            threading.Thread(target=self.http, args=(id_, arg), daemon=True).start()
        elif cmd == 'open':
            if isinstance(arg, str) and arg.startswith(('https://', 'http://')):
                webbrowser.open(arg)
            self.cevap(id_, True, '')
        elif cmd == 'copy':
            Gtk.Clipboard.get(Gdk.SELECTION_CLIPBOARD).set_text(str(arg), -1)
            self.cevap(id_, True, '')
        elif cmd == 'notify':
            self.bildir(str(arg)[:300])
            self.cevap(id_, True, '')
        elif cmd == 'place':
            w, h = int(arg.get('width', 150)), int(arg.get('height', 160))
            self.acik = w > 200
            # Panel ekrana sigsin: alt paneli/gorev cubugunu tasmasin
            wa = self.calisma_alani()
            self.ust = min(self.ust, wa.y + wa.height - KUCUK[1])
            # Windows'taki oranla: acik takvim ekran genisliginin %21'i, yuksekliginin %66'si kadar
            z = self.olcek()
            w, h = (round(440 * z), round(760 * z)) if self.acik else (round(96 * z), round(100 * z))
            h = min(h, max(300, wa.y + wa.height - int(self.ust) - 8))
            self.w, self.h = w, h
            self.js(self.olcek_js(z, h))
            self.win.set_keep_below(not self.acik)  # acikken diger pencerelerin ustune ciksin
            self.yerlestir()
            if self.acik:
                self.win.present()
            self.cevap(id_, True, '')
        elif cmd == 'drag' and (arg or {}).get('phase') == 'start':
            seat = Gdk.Display.get_default().get_default_seat()
            _, x, y = seat.get_pointer().get_position()
            self.win.begin_move_drag(1, x, y, Gdk.CURRENT_TIME)
        elif cmd == 'quit':
            Gtk.main_quit()

    def http(self, id_, url):
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'TakvimDefteri'})
            with urllib.request.urlopen(req, timeout=25) as r:
                metin = r.read().decode('utf-8', 'replace')
            GLib.idle_add(self.cevap, id_, True, metin)
        except Exception as e:
            GLib.idle_add(self.cevap, id_, False, str(e))

    def bildir(self, govde):
        if shutil.which('notify-send'):
            subprocess.Popen(['notify-send', '-a', 'Takvim Defteri', '-i', 'x-office-calendar', 'Takvim Defteri', govde])


def main():
    if os.environ.get('XDG_SESSION_TYPE') == 'wayland' and 'GDK_BACKEND' not in os.environ:
        # Wayland'da uygulamalar kendi konumunu secemiyor; XWayland ile konum ve "altta dur" calisir.
        os.environ['GDK_BACKEND'] = 'x11'
        os.execv(sys.executable, [sys.executable] + sys.argv)
    Takvim()
    Gtk.main()


if __name__ == '__main__':
    main()
