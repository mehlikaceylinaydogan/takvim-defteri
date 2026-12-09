// Test yardimcisi: takvim simgesinin ve panel ogelerinin ekran koordinatini yazar (sol ust kokenli).
import Cocoa
let s = NSScreen.main!
let vf = s.visibleFrame, h = s.frame.height
let sag = vf.maxX - 24, ust = h - vf.maxY + 24   // pencerenin sag ust kosesi
switch CommandLine.arguments.dropFirst().first ?? "mini" {
case "mini":   print("\(Int(sag - 39)),\(Int(ust + 43))")          // sag ustteki simge
case "kutu":   print("\(Int(sag - 362 + 180)),\(Int(ust + 220))")   // "Ne ekleyelim?" kutusu
case "ayarlar":print("\(Int(sag - 362 + 258)),\(Int(ust + 101))")
default: break
}
