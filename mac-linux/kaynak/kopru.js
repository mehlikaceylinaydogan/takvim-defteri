/* Takvim Defteri masaustu koprusu (Mac ve Linux).
   Takvimin HTML'i Claude masaustu uygulamasinin "desktop" arayuzunu bekliyor.
   Bu dosya ayni arayuzu, kucuk yerel uygulamaya (Swift / Python) baglanarak saglar.
   Boylece takvimin kendisi Windows'takiyle ve Claude'daki surumle ayni kalir. */
(() => {
  const plat = window.__takvimPlatform || 'linux';
  document.documentElement.classList.add('host', 'host-' + plat);
  // Yerel tarafa mesaj: { id, cmd, arg }. Cevap window.__takvimCevap(id, ok, deger) ile gelir.
  const post = m => window.webkit.messageHandlers.takvim.postMessage(JSON.stringify(m));
  let n = 0; const bekleyen = new Map();
  window.__takvimCevap = (id, ok, val) => {
    const w = bekleyen.get(id); if (!w) return; bekleyen.delete(id);
    ok ? w.res(val) : w.rej(new Error(String(val)));
  };
  const ask = (cmd, arg) => new Promise((res, rej) => { const id = ++n; bekleyen.set(id, { res, rej }); post({ id, cmd, arg }); });
  const emitter = () => { const h = {}; return { on(e, f) { (h[e] || (h[e] = [])).push(f); return this; }, emit(e, ...a) { (h[e] || []).forEach(f => f(...a)); } }; };

  // Takvim her zaman "kucuk simge <-> acik panel" modunda calisir; pencereyi yerel taraf boyutlandirir.
  try { localStorage.setItem('td-mode', 'window'); } catch (e) {}

  const desk = {
    os: { platform: async () => plat },
    // Takvim Google'a curl ile gider; burada istegi yerel uygulama yapar (yalnizca script.google.com).
    childProcess: {
      spawn(cmd, args) {
        const p = emitter(); p.stdout = emitter();
        const url = args[args.length - 1];
        ask('http', url).then(t => { p.stdout.emit('data', t); p.emit('close', 0); }, () => p.emit('close', 1));
        return p;
      }
    },
    permissions: {
      state: async k => k ? (k === 'overlay' ? 'denied' : 'granted') : { overlay: 'denied', notifications: 'granted', 'full-access': 'granted' },
      request: async list => Object.fromEntries(list.map(k => [k, k === 'overlay' ? 'denied' : 'granted'])),
      manage: async () => {}
    },
    window: {
      place: o => ask('place', { width: o.width, height: o.height }),
      setOptions: async () => ({ applied: 'now' }),
      getOptions: async () => ({ applied: {} }),
      setIgnoreMouseEvents: async () => {}
    },
    notification: { show: o => ask('notify', String(o.body || '')) }
  };
  window.claude = { use: async name => name === 'desktop' ? desk : null };

  // Panoya kopyalama
  try { Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText: t => ask('copy', String(t)) } }); } catch (e) {}

  // Baglantilar varsayilan tarayicida acilsin
  document.addEventListener('click', e => {
    const a = e.target.closest && e.target.closest('a[href]');
    if (!a || !/^https?:/i.test(a.href)) return;
    e.preventDefault(); ask('open', a.href);
  }, true);

  // Surukleme: simgeyi ya da acik panelin basligini tutup tasi
  let dr = null, moved = false;
  document.addEventListener('mousedown', e => {
    moved = false;
    if (e.button !== 0) return;
    const t = e.target, mini = t.closest('#mini'), head = t.closest('.ph') && !t.closest('button,input,a');
    if (!mini && !head) return;
    dr = { x: e.screenX, y: e.screenY };
    if (head) e.preventDefault();
  }, true);
  document.addEventListener('mousemove', e => {
    if (!dr) return;
    const dx = e.screenX - dr.x, dy = e.screenY - dr.y;
    if (!moved && Math.hypot(dx, dy) < 4) return;
    if (!moved) { moved = true; post({ cmd: 'drag', arg: { phase: 'start' } }); if (plat === 'linux') { dr = null; return; } }
    post({ cmd: 'drag', arg: { phase: 'move', dx, dy } });
  }, true);
  document.addEventListener('mouseup', () => { if (dr && moved) post({ cmd: 'drag', arg: { phase: 'end' } }); dr = null; }, true);
  document.addEventListener('click', e => {
    if (moved && e.target.closest && e.target.closest('#mini')) { e.preventDefault(); e.stopImmediatePropagation(); moved = false; }
  }, true);

  // Ayarlar'a "Kapat" dugmesi, Mac'te Ctrl yerine Cmd
  const duzenle = () => {
    const pb = document.getElementById('pb'); if (!pb) return;
    if (plat === 'darwin') {
      const w = document.createTreeWalker(pb, NodeFilter.SHOW_TEXT);
      for (let x; (x = w.nextNode());) if (x.nodeValue.includes('Ctrl+')) x.nodeValue = x.nodeValue.replace(/Ctrl\+/g, '⌘');
    }
    if (document.getElementById('back') && !document.getElementById('hostQuit')) {
      const set = pb.querySelector('.set');
      if (set) set.insertAdjacentHTML('beforeend', '<hr><div class="row"><button class="sm" id="hostQuit">Takvimi kapat</button><span class="st">' +
        (plat === 'darwin' ? 'Menü çubuğundaki 📅 simgesinden de açıp kapatabilirsin.' : 'Uygulamalar menüsünden “Takvim Defteri” ile yeniden açarsın.') + '</span></div>');
    }
  };
  document.addEventListener('click', e => { if (e.target.closest && e.target.closest('#hostQuit')) ask('quit'); });
  // Panel acikken simgeye tiklamak paneli kapatsin (Windows'taki gibi)
  document.addEventListener('click', e => {
    if (e.target.closest && e.target.closest('#mini') && document.body.classList.contains('open')) {
      e.preventDefault(); e.stopImmediatePropagation(); document.getElementById('close').click();
    }
  }, true);
  document.addEventListener('DOMContentLoaded', () => {
    new MutationObserver(duzenle).observe(document.body, { childList: true, subtree: true });
  });
})();
