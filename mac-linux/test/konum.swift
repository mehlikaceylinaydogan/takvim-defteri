// Test yardimcisi: takvim simgesinin ve panel ogelerinin ekran koordinatini yazar (sol ust kokenli).
import Cocoa
let s = NSScreen.main!
let vf = s.visibleFrame, h = s.frame.height
let sag = vf.maxX - 24, ust = h - vf.maxY + 24   // pencerenin sag ust kosesi
switch CommandLine.arguments.dropFirst().first ?? "mini" {
case "mini":   print("\(Int(sag - 48)),\(Int(ust + 52))")          // sag ustteki simge
case "kutu":   print("\(Int(sag - 440 + 220)),\(Int(ust + 268))")   // "Ne ekleyelim?" kutusu
case "ayarlar":print("\(Int(sag - 440 + 315)),\(Int(ust + 123))")
default: break
}
