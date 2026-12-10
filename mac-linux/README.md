# 📅 Takvim Defteri: Mac ve Linux

Windows'taki Takvim Defteri'nin aynısı, Mac ve Linux için.

<img src="onizleme-mac.png" width="420" alt="Mac'te Takvim Defteri"> Ek bir widget programı (Rainmeter, Übersicht, Conky) gerekmez: takvim kendi küçük uygulaması olarak masaüstünde durur.

- Sağ üstte minik takvim simgesi, üstünde bugünün tarihi. Bugün etkinliğin varsa köşesinde sayı çıkar.
- Simgeye tıkla: aynı defter paneli açılır. Yaz, kategori ve günü seç, **Takvime ekle**.
- Google'a bağlama, 5 kategori, doğum günü tekrarı, yaklaşan etkinlikler, silme, 5 pastel renk: hepsi Windows sürümündeki gibi.
- Ekranda Windows'taki oranla aynı yeri kaplar (genişliğin ~%21'i, yüksekliğin ~üçte ikisi).
- Simgeyi ya da açık panelin başlığını tutup sürükleyerek taşırsın; yeri hatırlanır.
- Kapalıyken pencerelerin arkasında, masaüstünde durur. Açınca öne gelir.

## 🍎 Mac'e kurulum (2 dakika)

1. Bu depoyu indir: yeşil **Code** düğmesi › **Download ZIP**, sonra ZIP'e çift tıkla.
2. **Terminal**'i aç (Spotlight'ta ⌘ Boşluk, "Terminal" yaz).
3. `bash ` yaz (sonunda bir boşluk), Finder'dan **mac-linux/mac** klasöründeki **kur.sh** dosyasını Terminal penceresine sürükle bırak, **Enter**'a bas.
4. İlk seferde Mac "geliştirici araçları" kurmak isteyebilir: **Yükle**'ye bas, bitince 3. adımı tekrarla.

Takvim sağ üstte belirir. Menü çubuğunda bir 📅 simgesi de çıkar: oradan takvimi açıp kapatabilir, sağ üst köşeye geri alabilir, "Bilgisayar açılınca başlasın"ı açıp kapatabilirsin.

> Neden Terminal? Uygulama senin Mac'inde derlendiği için Apple'ın "tanınmayan geliştirici" uyarısı hiç çıkmaz. İndirilmiş hazır uygulama olsaydı her kullanıcının **Sistem Ayarları › Gizlilik ve Güvenlik › Yine de Aç** demesi gerekirdi.

Kaldırmak için: `bash mac-linux/mac/kaldir.sh`

## 🐧 Linux'a kurulum (1 dakika)

1. Depoyu indir ve aç (ya da `git clone`).
2. Klasörde terminal aç ve şunu yaz: `bash mac-linux/linux/kur.sh`

Gerekli paketleri (GTK, WebKitGTK, bildirimler, emoji fontu) kendisi kurar; şifreni isteyebilir. Ubuntu, Debian, Mint, Pop!_OS, Fedora, Arch ve openSUSE'de çalışır. Takvim sağ üstte belirir, bilgisayar açılınca kendiliğinden gelir, uygulamalar menüsünde **Takvim Defteri** olarak durur. Kapatmak için **Ayarlar › Takvimi kapat**.

Kaldırmak için: `bash mac-linux/linux/kaldir.sh`

**Bilmen iyi olur:** Saydam köşeler için masaüstünde "compositor" açık olmalı (GNOME, KDE, Cinnamon, XFCE'de varsayılan açık). Wayland oturumunda takvim, konumunu ayarlayabilmek için kendiliğinden XWayland ile açılır.

## 🔗 Google'a bağlama

Windows'takiyle aynı: **Ayarlar**'a bas ve oradaki 4 adımı izle. Mac'te kısayollar Ctrl yerine ⌘ ile (⌘C, ⌘V, ⌘S). Bağlantın ve anahtarın yalnızca senin bilgisayarında durur.

## 🛠️ Nasıl yapıldı?

```
web/            takvimin kendisi (Windows ve Claude sürümüyle aynı tasarım) + fontlar
mac/            TakvimDefteri.swift: çerçevesiz saydam pencere, menü çubuğu simgesi
linux/          takvim-defteri.py: GTK + WebKitGTK ile aynı pencere
kaynak/         build.py, kopru.js, kopru.css: web/index.html'i üretir
```

Takvimin arayüzü tek bir HTML dosyası; Mac ve Linux uygulamaları onu çerçevesiz bir pencerede gösterir. `kopru.js` takvimin istediği işleri (Google'a istek, pencereyi büyütüp küçültme, bildirim, panoya kopyalama, bağlantıyı tarayıcıda açma) yerel uygulamaya iletir. Google'a giden istekler yalnızca `script.google.com` adresine yapılabilir.

Takvimde bir şey değişince: `python3 kaynak/build.py` sonra kur betiğini yeniden çalıştır.
