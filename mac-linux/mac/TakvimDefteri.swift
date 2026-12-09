// Takvim Defteri, macOS masaustu widget'i.
// Ek uygulama gerektirmez: cercevesiz, seffaf, masaustunde duran kucuk bir pencere.
// Simgeye tiklayinca takvim paneli acilir. Takvimin kendisi Resources/web/index.html
// (Windows ve Claude surumuyle ayni tasarim); bu dosya pencereyi ve yerel isleri yapar.
//
// Derleme (kur.sh bunu yapar):
//   swiftc -O -swift-version 5 TakvimDefteri.swift -framework Cocoa -framework WebKit -o TakvimDefteri

import Cocoa
import WebKit

final class WidgetWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

// Uygulama arka plandayken de ilk tiklama dogrudan takvime gitsin
final class WidgetWebView: WKWebView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class Takvim: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    let kucuk = NSSize(width: 60, height: 60)
    let google = "https://script.google.com/"
    let etiket = "io.github.mehlikaceylinaydogan.takvimdefteri"
    let ayar = UserDefaults.standard

    var window: WidgetWindow!
    var web: WidgetWebView!
    var durum: NSStatusItem!
    var girisItem: NSMenuItem!
    var sag: CGFloat = 0, ust: CGFloat = 0     // sag ust kose (ekran koordinati, y yukari)
    var boyut = NSSize(width: 60, height: 60)
    var surukBasi = NSPoint.zero
    var acik = false

    // MARK: acilis
    func applicationDidFinishLaunching(_ notification: Notification) {
        menuKur()
        konumOku()

        let ucc = WKUserContentController()
        ucc.add(self, name: "takvim")
        ucc.addUserScript(WKUserScript(source: "window.__takvimPlatform='darwin';" + olcekJS(olcek(), 100 * olcek()),
                                       injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let cfg = WKWebViewConfiguration()
        cfg.userContentController = ucc

        window = WidgetWindow(contentRect: cerceve(), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        seviye()

        web = WidgetWebView(frame: NSRect(origin: .zero, size: boyut), configuration: cfg)
        web.setValue(false, forKey: "drawsBackground")
        web.autoresizingMask = [.width, .height]
        web.navigationDelegate = self
        web.uiDelegate = self
        window.contentView = web

        let dir = Bundle.main.resourceURL!.appendingPathComponent("web", isDirectory: true)
        web.loadFileURL(dir.appendingPathComponent("index.html"), allowingReadAccessTo: dir)
        window.orderFrontRegardless()

        NotificationCenter.default.addObserver(self, selector: #selector(ekranDegisti),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    // MARK: konum
    func varsayilanKose() -> (CGFloat, CGFloat) {
        let vf = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        return (vf.maxX - 24, vf.maxY - 24)
    }

    func konumOku() {
        if ayar.object(forKey: "sag") != nil {
            sag = CGFloat(ayar.double(forKey: "sag")); ust = CGFloat(ayar.double(forKey: "ust"))
            let nokta = NSPoint(x: sag - 40, y: ust - 40)
            if NSScreen.screens.contains(where: { $0.visibleFrame.insetBy(dx: -10, dy: -10).contains(nokta) }) { return }
        }
        (sag, ust) = varsayilanKose()
    }

    func konumYaz() {
        let f = window.frame
        sag = f.maxX; ust = f.maxY
        ayar.set(Double(sag), forKey: "sag"); ayar.set(Double(ust), forKey: "ust")
    }

    // Mehlika'nin Windows masaustunde (1920x1080) takvim 400x711 px: genisligin %20.8'i, yuksekligin %65.8'i.
    // Ayni orani korumak icin tasarim (440x760) bu ekrana gore olceklenir.
    func olcek() -> CGFloat {
        let f = (window?.screen ?? NSScreen.main ?? NSScreen.screens[0]).frame
        return max(0.45, min(1.3, min(f.width * 0.208 / 440, f.height * 0.658 / 760)))
    }

    // Takvim 440x760'lik tasarimda cizilir, CSS ile bu olcege kucultulur (yazilar orantili kalir).
    func olcekJS(_ z: CGFloat, _ h: CGFloat) -> String {
        "try{document.documentElement.style.setProperty('--z','\(Double(z))');document.documentElement.style.setProperty('--hh','\(Double(h / z))px')}catch(e){}"
    }

    func olcegiGonder(_ z: CGFloat, _ h: CGFloat) {
        web.evaluateJavaScript(olcekJS(z, h), completionHandler: nil)
    }

    func cerceve() -> NSRect {
        NSRect(x: sag - boyut.width, y: ust - boyut.height, width: boyut.width, height: boyut.height)
    }

    @objc func ekranDegisti() { konumOku(); window.setFrame(cerceve(), display: true) }

    // Kapaliyken masaustunde, pencerelerin arkasinda durur; acilinca one gelir.
    func seviye() {
        if acik {
            window.level = .floating
        } else {
            window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        }
    }

    // MARK: menu cubugu ve Duzen menusu (Cmd+C / Cmd+V icin gerekli)
    func menuKur() {
        let ana = NSMenu()
        let uygItem = NSMenuItem(); ana.addItem(uygItem)
        let uyg = NSMenu(); uygItem.submenu = uyg
        uyg.addItem(withTitle: "Takvim Defteri'ni kapat", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let duzItem = NSMenuItem(); ana.addItem(duzItem)
        let duz = NSMenu(title: "Düzen"); duzItem.submenu = duz
        duz.addItem(withTitle: "Geri al", action: Selector(("undo:")), keyEquivalent: "z")
        duz.addItem(withTitle: "Kes", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        duz.addItem(withTitle: "Kopyala", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        duz.addItem(withTitle: "Yapıştır", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        duz.addItem(withTitle: "Tümünü seç", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        NSApp.mainMenu = ana

        durum = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        durum.button?.title = "📅"
        let m = NSMenu()
        m.addItem(withTitle: "Takvimi aç / kapat", action: #selector(acKapa), keyEquivalent: "").target = self
        m.addItem(withTitle: "Sağ üst köşeye al", action: #selector(koseyeAl), keyEquivalent: "").target = self
        girisItem = m.addItem(withTitle: "Bilgisayar açılınca başlasın", action: #selector(girisDegistir), keyEquivalent: "")
        girisItem.target = self
        girisItem.state = FileManager.default.fileExists(atPath: ajanYolu.path) ? .on : .off
        m.addItem(.separator())
        m.addItem(withTitle: "Kapat", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        durum.menu = m
    }

    @objc func acKapa() {
        web.evaluateJavaScript("(document.body.classList.contains('open')?document.getElementById('close'):document.getElementById('mini')).click()", completionHandler: nil)
    }

    @objc func koseyeAl() {
        (sag, ust) = varsayilanKose()
        window.setFrame(cerceve(), display: true)
        konumYaz()
    }

    // Girista baslatma: ~/Library/LaunchAgents icine kucuk bir plist
    var ajanYolu: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(etiket).plist")
    }

    @objc func girisDegistir() {
        let fm = FileManager.default
        if fm.fileExists(atPath: ajanYolu.path) {
            try? fm.removeItem(at: ajanYolu)
        } else {
            let plist: [String: Any] = [
                "Label": etiket,
                "ProgramArguments": ["/usr/bin/open", "-a", Bundle.main.bundlePath],
                "RunAtLoad": true,
            ]
            try? fm.createDirectory(at: ajanYolu.deletingLastPathComponent(), withIntermediateDirectories: true)
            if let d = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
                try? d.write(to: ajanYolu)
            }
        }
        girisItem.state = fm.fileExists(atPath: ajanYolu.path) ? .on : .off
    }

    // MARK: web tarafindan gelen istekler
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let s = message.body as? String, let d = s.data(using: .utf8),
              let o = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any] else { return }
        let id = (o["id"] as? NSNumber)?.intValue ?? 0
        let cmd = o["cmd"] as? String ?? ""
        let arg = o["arg"]

        switch cmd {
        case "http":
            guard let u = arg as? String, u.hasPrefix(google), let url = URL(string: u) else { cevap(id, false, "izin yok"); return }
            var r = URLRequest(url: url); r.timeoutInterval = 25
            URLSession.shared.dataTask(with: r) { data, _, err in
                let metin = data.map { String(decoding: $0, as: UTF8.self) }
                DispatchQueue.main.async {
                    if let metin = metin, err == nil { self.cevap(id, true, metin) } else { self.cevap(id, false, err?.localizedDescription ?? "ag") }
                }
            }.resume()
        case "open":
            if let u = arg as? String, let url = URL(string: u), ["http", "https"].contains(url.scheme ?? "") { NSWorkspace.shared.open(url) }
            cevap(id, true, "")
        case "copy":
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(arg as? String ?? "", forType: .string)
            cevap(id, true, "")
        case "notify":
            bildir(String((arg as? String ?? "").prefix(300)))
            cevap(id, true, "")
        case "place":
            let a = arg as? [String: Any] ?? [:]
            var w = CGFloat((a["width"] as? NSNumber)?.doubleValue ?? 150)
            var h = CGFloat((a["height"] as? NSNumber)?.doubleValue ?? 160)
            // Panel ekrana sigsin: Dock'un ve ekranin altina tasmasin
            let vf = (window.screen ?? NSScreen.main ?? NSScreen.screens[0]).visibleFrame
            if ust > vf.maxY { ust = vf.maxY }
            let bos = ust - vf.minY - 8
            // Windows'taki oranla: acik takvim ekran genisliginin %21'i, yuksekliginin %66'si kadar
            let z = olcek()
            if w > 200 { w = (440 * z).rounded(); h = (760 * z).rounded() }
            else { w = (96 * z).rounded(); h = (100 * z).rounded() }   // kapali: sadece simge
            if h > bos { h = max(bos, 300) }
            boyut = NSSize(width: w, height: h)
            olcegiGonder(z, h)
            acik = w > 200
            seviye()
            window.setFrame(cerceve(), display: true, animate: false)
            if acik { NSApp.activate(ignoringOtherApps: true); window.makeKeyAndOrderFront(nil) }
            cevap(id, true, "")
        case "drag":
            let a = arg as? [String: Any] ?? [:]
            switch a["phase"] as? String ?? "" {
            case "start": surukBasi = window.frame.origin
            case "move":
                let dx = CGFloat((a["dx"] as? NSNumber)?.doubleValue ?? 0)
                let dy = CGFloat((a["dy"] as? NSNumber)?.doubleValue ?? 0)
                window.setFrameOrigin(NSPoint(x: surukBasi.x + dx, y: surukBasi.y - dy))
            case "end": konumYaz()
            default: break
            }
        case "quit":
            NSApp.terminate(nil)
        default:
            cevap(id, false, "bilinmeyen")
        }
    }

    func cevap(_ id: Int, _ ok: Bool, _ deger: String) {
        guard id > 0, let d = try? JSONSerialization.data(withJSONObject: [deger]),
              let dizi = String(data: d, encoding: .utf8) else { return }
        web.evaluateJavaScript("window.__takvimCevap(\(id),\(ok),\(dizi)[0])", completionHandler: nil)
    }

    func bildir(_ govde: String) {
        // Imzasiz uygulamada da calisan en basit yol: AppleScript bildirimi
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        p.arguments = ["-e", "on run argv", "-e", "display notification (item 1 of argv) with title \"Takvim Defteri\"", "-e", "end run", govde]
        try? p.run()
    }

    // MARK: disari giden baglantilar varsayilan tarayicida
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let u = navigationAction.request.url else { decisionHandler(.cancel); return }
        if u.isFileURL || u.scheme == "about" { decisionHandler(.allow); return }
        if ["http", "https"].contains(u.scheme ?? "") { NSWorkspace.shared.open(u) }
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = navigationAction.request.url, ["http", "https"].contains(u.scheme ?? "") { NSWorkspace.shared.open(u) }
        return nil
    }
}

let uygulama = NSApplication.shared
let takvim = Takvim()
uygulama.delegate = takvim
uygulama.setActivationPolicy(.accessory)   // Dock'ta simge yok; menu cubugunda 📅
uygulama.run()
