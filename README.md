<div align="center">

# 📅 Takvim Defteri

**Google ya da Apple Takvim'e bağlı, estetik bir masaüstü takvim widget'ı**
*Windows, Mac ve Linux için · 🌍 Uygulamada dil seçeneği var: Türkçe ya da İngilizce (Ayarlar › Dil)*<br>
*📚 [Masaüstü Defterleri](#-masaüstü-defterleri-ailesi) ailesinden*

</div>

| 🪟 Windows | 🍎 Mac | 🐧 Linux |
|:-:|:-:|:-:|
| <img src="docs/onizleme.png" width="250" alt="Windows"> | <img src="mac-linux/onizleme-mac.png" width="250" alt="Mac"> | <img src="mac-linux/onizleme-linux.png" width="250" alt="Linux"> |
| **[⬇️ TakvimDefteri.rmskin](https://github.com/mehlikaceylinaydogan/takvim-defteri/releases/latest/download/TakvimDefteri.rmskin)** | **[Kurulum ↓](#-mace-kurulum)** | **[Kurulum ↓](#-linuxa-kurulum)** |

## 🎨 Görünüm: Pastel ya da Sade, Açık ya da Koyu

<img src="docs/gorunumler.png" alt="Pastel açık, Pastel koyu, Sade açık, Sade koyu">

- **Pastel:** el yazısı başlık, yumuşak pastel renkler, süslü simgeler.
- **Sade (Grafit):** antrasit başlık, düz çizgiler, tek bir canlı vurgu rengi (limon, turkuaz, nane, kehribar ya da mor).
- İkisinin de **Açık** ve **Koyu** modu var: **Ayarlar** sayfasındaki **Tasarım** ve **Mod** satırlarından değiştirirsin; Windows'ta da Mac/Linux'ta da aynı.
- Etkinliklerin ve diğer ayarların değişmez, yalnızca görünüm değişir.

---

## 💭 Neden yaptık?

Doğum günlerini, buluşmaları, randevuları Google Takvim'e yazmak aslında 30 saniyelik iş. Ama tarayıcıyı aç, takvime gir, güne tıkla, başlığı yaz, rengi seç, kaydet derken çoğu zaman üşeniyoruz ve unutuyoruz.

Takvim Defteri bu adımları tek yere topluyor: masaüstündeki minik takvime tıkla, ne olduğunu yaz, kategori ve günü seç, **Takvime ekle**. Etkinlik kendi renginde Google Takvim'ine düşer; telefonundaki takvimde de hemen görünür. Masaüstü Defterleri ailesinden: Ders Defteri, Alışkanlık Defteri ve Not Kâğıdı ile yan yana bir set gibi durur.

## ✨ Neler yapıyor?

- 📅 **Minik takvim simgesi:** masaüstünde durur, üstünde bugünün tarihi yazar. Bugün etkinliğin varsa köşesinde küçük bir sayı çıkar.
- ✍️ **Hızlı ekleme:** yaz, kategori seç, ay takviminden günü seç, istersen saati açılan saat ve dakika listesinden seç (yazmak yok).
- 🎨 **Renkli noktalar:** eklediğin etkinlikler, ay takviminde o günün altında kategorisinin renginde küçük bir nokta olarak görünür.
- 🏷️ **5 kategori**, Google'da her biri kendi renginde: 🎂 Doğum günü · ☕ Buluşma · 📚 Okul · 🩺 Randevu · ⭐ Diğer
- 🔁 **Doğum günleri** her yıl kendiliğinden tekrarlar.
- 👀 **Yaklaşan 4 etkinlik** widget'ın altında listelenir.
- 🗑️ **Silme:** yaklaşan bir etkinliğin yanındaki **×**'e iki kez bas, Google (ya da Apple) Takvim'den de silinir.
- 🍎 **Apple Takvim (iCloud):** bilgisayarın Windows ama takvimin iPhone'da mı? Ayarlar'da **Apple**'ı seç; eklediklerin iPhone'undaki Takvim'e gider, oradaki etkinlikler de widget'ta görünür.
- 🎨 **5 pastel renk:** pembe, mavi, yeşil, sarı, lila (Ayarlar › Renk)
- 🌍 **Dil:** Türkçe ya da İngilizce (Ayarlar › Dil)

## 🪟 Windows'a kurulum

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

### 🍎 Ya da Apple Takvim'e bağla (bir kez, 3 dakika)

Takvimini iPhone'da, Mac'te, yani Apple Takvim'de (iCloud) tutuyorsan, Windows bilgisayardaki widget doğrudan oraya da ekleyebilir. Yaklaşan etkinliklerin de iCloud'dan okunur. Widget'ta **Ayarlar**'a bas, sağ üstte **Apple**'ı seç ve 3 adımı izle:

1. **Apple'ı aç**'a bas, Apple hesabınla giriş yap (açılan sayfa: [account.apple.com](https://account.apple.com)). **Giriş ve Güvenlik › Uygulamaya Özel Parolalar**'a gir, **+**'ya bas, adına `Takvim` yaz. Apple sana `abcd-efgh-ijkl-mnop` gibi bir parola gösterir: kopyala.
   Bu seçeneği görmüyorsan Apple hesabında iki adımlı doğrulama kapalıdır; iPhone'da **Ayarlar › adın › Giriş ve Güvenlik**'ten aç.
2. Widget'ta **Yaz**'a bas, Apple Kimliğini (iCloud e-postanı) yaz, **Enter**.
3. **Yapıştır**'a bas, **Ctrl+V** ile parolayı yapıştır, **Enter**. Birkaç saniye sonra "Bağlı ✓" yazar.

- Buraya asıl Apple şifreni **yazma**; yalnızca uygulamaya özel parolayı kullan. İstediğin zaman Apple hesabından silebilirsin, silince widget'ın erişimi de biter.
- Yeni etkinlikler Apple Takvim'deki varsayılan takvime (genelde **Ev / Home**) eklenir. Widget'ta Apple'ın tüm takvimlerindeki yaklaşanlar görünür.
- Apple Takvim'de etkinliklere renk verilemiyor; kategori, başlığın başındaki işaretten (🎂 ☕ 📚 🩺 ⭐) anlaşılır.
- Google'a geri dönmek için Ayarlar'da **Google**'ı seçmen yeter; iki bağlantı da kayıtlı kalır.

## 🍎 Mac'e kurulum

Ek bir widget programı gerekmez; Takvim Defteri kendi küçük uygulamasıyla masaüstünde durur, Windows'taki gibi görünür ve ekranda aynı oranda yer kaplar.

1. **[⬇️ TakvimDefteri-Mac-Linux.zip](https://github.com/mehlikaceylinaydogan/takvim-defteri/releases/latest/download/TakvimDefteri-Mac-Linux.zip)** dosyasını indir ve çift tıkla. Açılan klasörde **mac-linux** klasörü var.
2. **Terminal**'i aç (Spotlight'ta ⌘ Boşluk, "Terminal" yaz).
3. `bash ` yaz (sonunda bir boşluk), Finder'dan **mac-linux/mac/kur.sh** dosyasını Terminal penceresine sürükle bırak, **Enter**'a bas.
4. İlk seferde Mac "geliştirici araçları" kurmak isteyebilir: **Yükle**'ye bas, bitince 3. adımı tekrarla.

Menü çubuğunda 📅 simgesi çıkar: oradan açıp küçültebilir, "Bilgisayar açılınca başlasın"ı açıp kapatabilirsin. Uygulama senin Mac'inde derlendiği için "tanınmayan geliştirici" uyarısı çıkmaz. Kaldırmak için: `bash mac-linux/mac/kaldir.sh`

## 🐧 Linux'a kurulum

1. **[⬇️ TakvimDefteri-Mac-Linux.zip](https://github.com/mehlikaceylinaydogan/takvim-defteri/releases/latest/download/TakvimDefteri-Mac-Linux.zip)** dosyasını indir ve aç (ya da depoyu `git clone` ile al).
2. Klasörde terminal aç: `bash mac-linux/linux/kur.sh`

Gerekli paketleri kendisi kurar (Ubuntu, Debian, Mint, Pop!_OS, Fedora, Arch, openSUSE). Bilgisayar açılınca kendiliğinden gelir, uygulamalar menüsünde **Takvim Defteri** olarak durur. Kaldırmak için: `bash mac-linux/linux/kaldir.sh`

Google bağlantısı Windows'takiyle aynı: widget'ta **Ayarlar**'a bas ve oradaki 4 adımı izle (Mac'te kısayollar ⌘ ile). Apple Takvim seçeneği şimdilik yalnızca Windows sürümünde var.

Ayrıntılar: [mac-linux/README.md](mac-linux/README.md)

## 🔒 Gizlilik: nasıl çalışıyor?

- Hiçbir aracı şirketin sunucusundan geçmez: widget doğrudan Google'la ya da Apple'la konuşur.
- **Google:** şifre istemez. Bağlantı adımında Google'ına küçük bir **Apps Script** kodu koyarsın. Bu kod yalnızca senin hesabında çalışır ve sadece etkinlik ekler / yaklaşanları okur.
- Widget ilk açılışta senin için rastgele bir **anahtar** üretir; kod yalnızca bu anahtarla gelen istekleri kabul eder.
- Bağlantın ve anahtarın sadece senin bilgisayarında (`@Resources/Variables.inc`) durur. Bu depoda kimsenin kişisel bilgisi yok. **Bağlantını kimseyle paylaşma.**
- **Apple:** asıl şifren değil, yalnızca Apple'ın verdiği *uygulamaya özel parola* kullanılır. Bu parola Windows'un kendi şifrelemesiyle (DPAPI) `%APPDATA%\Rainmeter\TakvimDefteri-apple.json` dosyasında durur; başka bir bilgisayarda ya da başka bir Windows kullanıcısında açılamaz. Widget iCloud'a (`caldav.icloud.com`) yalnızca takvim için bağlanır (CalDAV), işi `@Resources/Apple.ps1` adlı küçük bir PowerShell betiği yapar; içini açıp okuyabilirsin.

## 🛠️ Sorun çıkarsa / kaldırma

- **Bilgisayarı yeniden başlatınca takvim gelmiyorsa:** Rainmeter Windows'la birlikte açılmıyordur. Windows Ayarlar → Uygulamalar → Başlangıç'ta **Rainmeter**'ı **Açık** yap. Hemen geri getirmek için Başlat menüsünden **Rainmeter**'ı aç; takvim ve bilgilerin olduğu gibi geri gelir.
- **Widget bulanık görünüyorsa (ekran ölçeği %125, %150 gibiyse):** Windows Rainmeter'ı resim gibi büyütüyordur. `C:\Program Files\Rainmeter\Rainmeter.exe` dosyasına sağ tıkla → **Özellikler** → **Uyumluluk** → **Yüksek DPI ayarlarını değiştir** → **Yüksek DPI ölçekleme davranışını geçersiz kıl**'ı işaretle ve **Uygulama**'yı seç. Rainmeter'ı kapatıp yeniden aç: widget keskinleşir, biraz da küçülür. Eski boyutuna getirmek için Ayarlar › Boyut'tan %125'i seç; widget o boyutta baştan çizilir, bulanıklaşmaz.
- **Kurulum penceresi kapanmıyorsa:** Ctrl + Shift + Esc ile Görev Yöneticisi'ni aç, *Rainmeter Skin Installer*'ı seçip **Görevi sonlandır**'a bas. Sonra sağ alttaki Rainmeter damla simgesine sağ tıklayıp **Refresh all** de.
- **"Google izin vermedi" yazıyorsa:** dağıtımda Erişim **Herkes** olmalı ve bağlantı `/exec` ile bitmeli.
- **"Bu Google bağlantısı artık yok" yazıyorsa:** dağıtım silinmiş ya da değişmiş. Apps Script'te **Dağıt › Yeni dağıtım** yap, yeni bağlantıyı widget'ta **Ayarlar › Yapıştır** ile değiştir.
- **× (sil) işareti görünmüyorsa:** Google'daki kodun eski. **Ayarlar › Kodu aç** ile yeni kodu kopyala, Apps Script'e yapıştır, **Dağıt › Dağıtımları yönet › Düzenle › Yeni sürüm**.
- **Apple "parolayı kabul etmedi" diyorsa:** Apple Kimliğini doğru yazdığından emin ol ve [account.apple.com](https://account.apple.com)'dan yeni bir uygulamaya özel parola oluşturup 3. adımı yeniden yap. Asıl Apple şifren burada çalışmaz.
- **Apple seçiliyken hiçbir şey olmuyorsa:** widget PowerShell kullanır; şirket bilgisayarlarında kapatılmış olabilir. Ev bilgisayarlarında açıktır.
- **Kodu değiştirdiysen:** Apps Script'te **Dağıt › Dağıtımları yönet › Düzenle › Yeni sürüm** demen gerekir.
- **Sadece takvimi kaldırmak:** takvime sağ tıkla → **Unload skin**.

## 📚 Masaüstü Defterleri ailesi

Bu uygulama **Masaüstü Defterleri** ailesinden. Dördü aynı Pastel ve Sade tasarımı paylaşır, Windows, Mac ve Linux'ta çalışır ve masaüstünde yan yana bir set gibi durur.

| | Uygulama | Ne işe yarar? |
|:-:|---|---|
| 🎀 | [Ders Defteri](https://github.com/mehlikaceylinaydogan/ders-defteri) | Moodle ödevleri, teslim tarihleri ve ders notları |
| 📅 | **Takvim Defteri** (bu sayfa) | Google ya da Apple Takvim'e tek tıkla etkinlik ekleme |
| ✅ | [Alışkanlık Defteri](https://github.com/mehlikaceylinaydogan/aliskanlik-defteri) | Alışkanlık takibi, seri ve 21 gün hedefi |
| 📝 | [Not Kâğıdı](https://github.com/mehlikaceylinaydogan/yapiskan-not) | Masaüstünde duran pastel renkli yapışkan not kâğıdı |

## 📁 İçindekiler

- `TakvimDefteri.rmskin`: kurulum dosyası
- 🪟 `rainmeter/TakvimDefteri/`: skin'in kendisi
- `tools/`: skin'i üreten betik (`build.py`), Lua kodu, dil dosyası, Google Apps Script kodu ve Apple (iCloud) bağlantısı (`Apple.ps1`)
- `tools/test/`, `docs/windows-test/`: GitHub'ın Windows sunucusundaki otomatik deneme (sahte bir takvim sunucusuyla, gerçek hesap yok) ve ekran görüntüleri
- `mac-linux/`: Mac ve Linux sürümü
  - `mac/`: Mac uygulaması (Swift) ve kurulum betiği
  - `linux/`: Linux uygulaması (GTK) ve kurulum betiği
  - `web/`: widget'ın arayüzü (iki platformda ortak)
  - `test/`, `docs/mac-test/`: GitHub'ın Mac sunucusundaki otomatik deneme ve ekran görüntüleri

## Fontlar

Nunito ve Cormorant Garamond, SIL Open Font License 1.1 ile dağıtılır.
