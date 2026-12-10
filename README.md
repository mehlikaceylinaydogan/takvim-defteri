<div align="center">

# 📅 Takvim Defteri

**Google Takvim'e bağlı, estetik bir masaüstü takvim widget'ı**
*An aesthetic Windows desktop widget that adds events straight to Google Calendar*

<img src="docs/onizleme.png" width="300" alt="Takvim Defteri önizleme">

## ⬇️ [Tek tıkla indir: TakvimDefteri.rmskin](https://github.com/mehlikaceylinaydogan/takvim-defteri/raw/main/TakvimDefteri.rmskin)

</div>

---

## 💭 Neden yaptık?

Doğum günlerini, buluşmaları, randevuları Google Takvim'e yazmak aslında 30 saniyelik iş. Ama tarayıcıyı aç, takvime gir, güne tıkla, başlığı yaz, rengi seç, kaydet derken çoğu zaman üşeniyoruz ve unutuyoruz.

Takvim Defteri bu adımları tek yere topluyor: masaüstündeki minik takvime tıkla, ne olduğunu yaz, kategori ve günü seç, **Takvime ekle**. Etkinlik kendi renginde Google Takvim'ine düşer; telefonundaki takvimde de hemen görünür. Ders Defteri'nin kardeşi: ikisi yan yana masaüstünde bir set gibi durur.

## ✨ Neler yapıyor?

- 📅 **Minik takvim simgesi:** masaüstünde durur, üstünde bugünün tarihi yazar. Bugün etkinliğin varsa köşesinde küçük bir sayı çıkar.
- ✍️ **Hızlı ekleme:** yaz, kategori seç, ay takviminden günü seç, istersen saati açılan saat ve dakika listesinden seç (yazmak yok).
- 🎨 **Renkli noktalar:** eklediğin etkinlikler, ay takviminde o günün altında kategorisinin renginde küçük bir nokta olarak görünür.
- 🏷️ **5 kategori**, Google'da her biri kendi renginde: 🎂 Doğum günü · ☕ Buluşma · 📚 Okul · 🩺 Randevu · ⭐ Diğer
- 🔁 **Doğum günleri** her yıl kendiliğinden tekrarlar.
- 👀 **Yaklaşan 4 etkinlik** widget'ın altında listelenir.
- 🗑️ **Silme:** yaklaşan bir etkinliğin yanındaki **×**'e iki kez bas, Google Takvim'den de silinir.
- 🎨 **5 pastel renk:** pembe, mavi, yeşil, sarı, lila (Ayarlar › Renk)
- 🌍 **Dil:** Türkçe ya da English (Ayarlar › Dil)

## 🚀 Kurulum (2 adım)

1. Önce ücretsiz [Rainmeter](https://www.rainmeter.net/)'ı kur. Kurulumda **Launch Rainmeter on startup** kutusu işaretli kalsın, böylece takvim bilgisayar her açıldığında kendiliğinden gelir.
2. Yukarıdaki dosyayı indir, çift tıkla ve **Install**'a bas. Takvim sağ üstte belirir; tutup sürükleyerek istediğin yere taşıyabilirsin.

Hemen kullanabilirsin: **Google Takvim'de aç**'a basınca tarayıcıda etkinlik hazır açılır, sen sadece **Kaydet** dersin.

### 🔗 Tam otomatik için Google'a bağla (bir kez, 5 dakika)

Bunu yapınca tarayıcı hiç açılmaz, eklediğin şey doğrudan Google Takvim'ine gider. Widget'ta **Ayarlar**'a bas ve oradaki 4 adımı izle:

1. **Kodu aç**, açılan yazının hepsini kopyala (Ctrl+A, Ctrl+C).
2. **Google'ı aç**, içindeki yazıyı sil, kodu yapıştır (Ctrl+V), kaydet (Ctrl+S).
3. Sağ üstte **Dağıt › Yeni dağıtım › çark › Web uygulaması**, Erişim: **Herkes** › **Dağıt**.
   Google "bu uygulamayı doğrulamadı" derse korkma, kod senin hesabında çalışıyor: **Gelişmiş › projeye git › İzin ver**.
4. Çıkan **Web uygulaması** bağlantısını kopyala, widget'ta **Yapıştır**'a bas, Enter. "Bağlı ✓" yazısını görürsen tamam.

## 🍎🐧 Mac ve Linux

Takvim Defteri Mac'te ve Linux'ta da çalışır, ek bir widget programı gerekmez. Görünüşü ve özellikleri Windows'takiyle aynı, ekranda da aynı oranda yer kaplar.

<img src="mac-linux/onizleme-mac.png" width="420" alt="Mac'te Takvim Defteri">

**Mac:** Bu depoyu indir (yeşil **Code** › **Download ZIP**), ZIP'i aç. **Terminal**'de `bash ` yaz, **mac-linux/mac/kur.sh** dosyasını Terminal'e sürükle bırak, **Enter**'a bas. Takvim sağ üstte belirir, menü çubuğunda 📅 simgesi çıkar.

**Linux:** Depoyu indir, klasörde terminal aç: `bash mac-linux/linux/kur.sh`. Gereken paketleri kendisi kurar (Ubuntu, Debian, Mint, Fedora, Arch, openSUSE).

Ayrıntılar ve kaldırma: [mac-linux/README.md](mac-linux/README.md)

## 🔒 Gizlilik: nasıl çalışıyor?

- Şifre istemez, hiçbir şirketin sunucusundan geçmez.
- Bağlantı adımında Google'ına küçük bir **Apps Script** kodu koyarsın. Bu kod yalnızca senin hesabında çalışır ve sadece etkinlik ekler / yaklaşanları okur.
- Widget ilk açılışta senin için rastgele bir **anahtar** üretir; kod yalnızca bu anahtarla gelen istekleri kabul eder.
- Bağlantın ve anahtarın sadece senin bilgisayarında (`@Resources/Variables.inc`) durur. Bu depoda kimsenin kişisel bilgisi yok. **Bağlantını kimseyle paylaşma.**

## 🌍 English

A cute Rainmeter widget for Windows. Click the little calendar, type an event, pick a category and a day, and it lands in your Google Calendar in a matching colour. Switch the language in **Ayarlar › Dil** (Settings › Language). It works instantly through your browser; for one-click adding, follow the 4 steps in Settings to deploy a tiny Google Apps Script in your own account. No passwords, no third-party servers.

## 🛠️ Sorun çıkarsa / kaldırma

- **Bilgisayarı yeniden başlatınca takvim gelmiyorsa:** Rainmeter Windows'la birlikte açılmıyordur. Windows Ayarlar → Uygulamalar → Başlangıç'ta **Rainmeter**'ı **Açık** yap. Hemen geri getirmek için Başlat menüsünden **Rainmeter**'ı aç; takvim ve bilgilerin olduğu gibi geri gelir.
- **Kurulum penceresi kapanmıyorsa:** Ctrl + Shift + Esc ile Görev Yöneticisi'ni aç, *Rainmeter Skin Installer*'ı seçip **Görevi sonlandır**'a bas. Sonra sağ alttaki Rainmeter damla simgesine sağ tıklayıp **Refresh all** de.
- **"Google izin vermedi" yazıyorsa:** dağıtımda Erişim **Herkes** olmalı ve bağlantı `/exec` ile bitmeli.
- **"Bu Google bağlantısı artık yok" yazıyorsa:** dağıtım silinmiş ya da değişmiş. Apps Script'te **Dağıt › Yeni dağıtım** yap, yeni bağlantıyı widget'ta **Ayarlar › Yapıştır** ile değiştir.
- **× (sil) işareti görünmüyorsa:** Google'daki kodun eski. **Ayarlar › Kodu aç** ile yeni kodu kopyala, Apps Script'e yapıştır, **Dağıt › Dağıtımları yönet › Düzenle › Yeni sürüm**.
- **Kodu değiştirdiysen:** Apps Script'te **Dağıt › Dağıtımları yönet › Düzenle › Yeni sürüm** demen gerekir.
- **Sadece takvimi kaldırmak:** takvime sağ tıkla → **Unload skin**.

## 📁 İçindekiler

- `TakvimDefteri.rmskin`: kurulum dosyası
- `rainmeter/TakvimDefteri/`: skin'in kendisi
- `tools/`: skin'i üreten betik (`build.py`), Lua kodu, dil dosyası ve Google Apps Script kodu

## Fontlar

Nunito ve Cormorant Garamond, SIL Open Font License 1.1 ile dağıtılır.
