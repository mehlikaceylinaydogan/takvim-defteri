// Test yardimcisi: takvim simgesinin ve panel ogelerinin ekran koordinatini yazar (sol ust kokenli).
import Cocoa
let s = NSScreen.main!
let vf = s.visibleFrame, h = s.frame.height
let sag = vf.maxX - 24, ust = h - vf.maxY + 24   // pencerenin sag ust kosesi
switch CommandLine.arguments.dropFirst().first ?? "mini" {
case "mini":   print("\(Int(sag - 75)),\(Int(ust + 80))")          // 150x160 pencerenin ortasi
case "kutu":   print("\(Int(sag - 470 + 250)),\(Int(ust + 240))")   // "Ne ekleyelim?" kutusu
case "ayarlar":print("\(Int(sag - 470 + 327)),\(Int(ust + 48))")
default: break
}
