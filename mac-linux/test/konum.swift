// Test yardimcisi: takvim simgesinin ve panel ogelerinin ekran koordinatini yazar (sol ust kokenli).
import Cocoa
let s = NSScreen.main!
let vf = s.visibleFrame, h = s.frame.height
let z = max(0.45, min(1.3, min(s.frame.width * 0.208 / 440, s.frame.height * 0.658 / 760)))
let sag = vf.maxX - 24, ust = h - vf.maxY + 24   // pencerenin sag ust kosesi
switch CommandLine.arguments.dropFirst().first ?? "mini" {
case "mini":   print("\(Int(sag - 48 * z)),\(Int(ust + 52 * z))")          // sag ustteki simge
case "kutu":   print("\(Int(sag - 220 * z)),\(Int(ust + 268 * z))")   // "Ne ekleyelim?" kutusu
case "ayarlar":print("\(Int(sag - 125 * z)),\(Int(ust + 123 * z))")
default: break
}
