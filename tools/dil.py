# Widget'taki tum yazilar: (Turkce, English)
STR = {
    # ini
    'Title': ('Takvimim', 'My Calendar'),
    'Settings': ('Ayarlar', 'Settings'),
    'Minimize': ('Küçült', 'Hide'),
    'Q': ('Ne ekleyelim?', 'What shall we add?'),
    'Cat1': ('Doğum günü', 'Birthday'),
    'Cat2': ('Buluşma', 'Meetup'),
    'Cat3': ('Okul', 'School'),
    'Cat4': ('Randevu', 'Appointment'),
    'Cat5': ('Diğer', 'Other'),
    'TodayBtn': ('Bugün', 'Today'),
    'Time': ('Saat', 'Time'),
    'AllDay': ('Tüm gün', 'All day'),
    'Upcoming': ('Yaklaşan', 'Upcoming'),
    'Refresh': ('yenile', 'refresh'),
    'Back': ('‹ Takvime dön', '‹ Back to calendar'),
    'Connect': ("Google'a bağla", 'Connect to Google'),
    'ConnectInfo': ("Bir kez yapılır, 5 dakika sürer. Sonra eklediklerin kendiliğinden Google Takvim'ine gider.",
                    'You do this once, it takes 5 minutes. After that, everything you add goes straight to Google Calendar.'),
    'Step1': ('Kodu aç. Açılan yazıyı seçip kopyala: Ctrl+A, sonra Ctrl+C.', 'Open the code. Select it all and copy: Ctrl+A, then Ctrl+C.'),
    'Step2': ("Google'ı aç. İçindeki yazıyı sil, kodu yapıştır (Ctrl+V), kaydet (Ctrl+S).",
              'Open Google. Delete what is there, paste the code (Ctrl+V), save (Ctrl+S).'),
    'Step3': ('Sağ üstte Dağıt › Yeni dağıtım › çark › Web uygulaması. Erişim: Herkes › Dağıt › izin ver.',
              'Top right: Deploy › New deployment › gear › Web app. Access: Anyone › Deploy › allow.'),
    'Step4': ('Çıkan Web uygulaması bağlantısını kopyala, buraya yapıştır, Enter.', 'Copy the Web app link it gives you, paste it here, press Enter.'),
    'Btn1': ('Kodu aç', 'Open code'),
    'Btn2': ("Google'ı aç", 'Open Google'),
    'Btn4': ('Yapıştır', 'Paste'),
    'Test': ('Bağlantıyı dene', 'Test link'),
    'Unlink': ('Bağlantıyı kaldır', 'Remove link'),
    'Look': ('Görünüm', 'Look'),
    'Colour': ('Renk', 'Colour'),
    'Bob': ('Kenarda sallanma', 'Gentle bobbing'),
    'Language': ('Dil', 'Language'),
    'Tip': ('İpucu: takvimi tutup sürükleyerek istediğin yere taşıyabilirsin.', 'Tip: drag the calendar to move it anywhere.'),
    'Tooltip': ('Tıkla, ekle', 'Click to add'),
    # lua
    'ErrKey': ("anahtar tutmadı. Ayarlar'daki 1. adımdan kodu yeniden kur.", 'the key does not match. Set up the code again from step 1 in Settings.'),
    'ErrPerm': ('Google izin vermedi. Dağıtımda Erişim: Herkes seçili mi?', 'Google said no. Is Access set to Anyone in the deployment?'),
    'ErrGone': ("Google 'sayfa bulunamadı' dedi. Biraz sonra tekrar dene; olmazsa Google'da Dağıt › Yeni dağıtım yapıp yeni bağlantıyı yapıştır.",
                "Google said 'page not found'. Try again in a moment; if it keeps happening, make a New deployment and paste the new link."),
    'ConnGone': ("Google 'sayfa bulunamadı' diyor. Biraz sonra Bağlantıyı dene'ye bas; olmazsa Dağıt › Yeni dağıtım yapıp yeni bağlantıyı yapıştır.",
                 "Google says 'page not found'. Press Test link in a moment; if it keeps happening, make a New deployment and paste the new link."),
    'ErrOdd': ('Google beklenmedik bir cevap verdi.', 'Google gave an unexpected answer.'),
    'NoAnswer': ('Google cevap vermedi. Bir daha dene.', 'Google did not answer. Try again.'),
    'Today': ('Bugün', 'Today'),
    'Tomorrow': ('Yarın', 'Tomorrow'),
    'Placeholder': ("✎  Dokun, yaz, Enter'a bas (ör. Ayşe'nin doğum günü)", "✎  Tap, type, press Enter (e.g. Ayşe's birthday)"),
    'RepYear': ('her yıl tekrarlar', 'repeats every year'),
    'AddTime': ('saat ekle', 'add time'),
    'OneHour': ('1 saat sürer', 'lasts 1 hour'),
    'Adding': ('Ekleniyor…', 'Adding…'),
    'OpenGoogle': ("Google Takvim'de aç", 'Open in Google Calendar'),
    'AddBtn': ('Takvime ekle', 'Add to calendar'),
    'InfoNoURL': ("Google'a bağlanınca yaklaşanların burada görünür. Bağlamak için Ayarlar'a dokun.",
                  'Connect Google to see your upcoming events here. Tap Settings to connect.'),
    'InfoEmpty': ('Önümüzdeki 60 günde etkinlik yok. Bir şey ekle!', 'Nothing in the next 60 days. Add something!'),
    'InfoLoading': ('Takvimin okunuyor…', 'Reading your calendar…'),
    'InfoErr': ("Google'a ulaşılamadı. Ayarlar'a bak.", 'Could not reach Google. Check Settings.'),
    'ConnNone': ("Henüz bağlı değil. Şimdilik ekle'ye basınca tarayıcıda Google Takvim açılır, orada Kaydet demen yeter.",
                 'Not connected yet. For now, adding opens Google Calendar in your browser; just press Save there.'),
    'ConnOk': ("Bağlı ✓  Eklediklerin doğrudan Google Takvim'ine gider.", 'Connected ✓  What you add goes straight to Google Calendar.'),
    'ConnKey': ('Anahtar tutmadı. 1. adımdaki kodu yeniden yapıştır, sonra Dağıt › Dağıtımları yönet › yeni sürüm.',
                'Key does not match. Paste the code from step 1 again, then Deploy › Manage deployments › new version.'),
    'ConnErr': ('Google izin vermedi. Dağıtımda Erişim: Herkes olmalı ve bağlantı /exec ile bitmeli.',
                'Google said no. Access must be Anyone and the link must end with /exec.'),
    'ConnNet': ('İnternete ulaşılamadı. Bağlantını kontrol et.', 'No internet. Check your connection.'),
    'ConnTry': ('Bağlantı deneniyor…', 'Testing the link…'),
    'On': ('Açık', 'On'),
    'Off': ('Kapalı', 'Off'),
    'LangName': ('Türkçe', 'English'),
    'TimeFmt': ('Saati 14:30 gibi yaz.', 'Write the time like 14:30.'),
    'Opened': ("Tarayıcıda açıldı: orada Kaydet'e bas.", 'Opened in your browser: press Save there.'),
    'NeedTitle': ("Yazıp Enter'a bas, sonra Takvime ekle ✎", 'Type it and press Enter, then Add ✎'),
    'Added': ("Eklendi! Google Takvim'ine kondu ✓", 'Added to your Google Calendar ✓'),
    'AddFail': ('Eklenemedi: ', 'Could not add: '),
    'NoNet': ('İnternete ulaşamadım. Bir daha dene.', 'Could not reach the internet. Try again.'),
    'ConnTested': ('Bağlantı tamam ✓', 'Connection works ✓'),
    'NoCode': ('Kod dosyası bulunamadı.', 'Code file not found.'),
    'NoWrite': ('Kod dosyası yazılamadı.', 'Could not write the code file.'),
    'BadURL': ('Bu bağlantı olmadı. script.google.com ile başlayıp /exec ile biten bağlantıyı yapıştır.',
               'That link will not work. Paste the one that starts with script.google.com and ends with /exec.'),
    'NeedURL': ('Önce 4. adımdaki bağlantıyı yapıştır.', 'First paste the link from step 4.'),
    'Unlinked': ('Bağlantı kaldırıldı.', 'Link removed.'),
    'DateFmt': ('{d} {M} {W}', '{W}, {M} {d}'),
    'ShortFmt': ('{d} {m} {w}', '{w} {m} {d}'),
}
MONTHS = (['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'],
          ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'])
MON_ICON = (['OCA', 'ŞUB', 'MAR', 'NİS', 'MAY', 'HAZ', 'TEM', 'AĞU', 'EYL', 'EKİ', 'KAS', 'ARA'],
            ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'])
MON_SHORT = (['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'],
             ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'])
# Sunday first (Lua os.date wday)
DAYS = (['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'],
        ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'])
DAY_SHORT = (['Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt'], ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
# Monday first (grid header)
GRID = (['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'], ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])


def inc(lang):
    i = 0 if lang == 'tr' else 1
    out = ['[Variables]']
    out += [f'T_{k}={v[i]}' for k, v in STR.items()]
    for n, arr in [('M', MONTHS), ('MI', MON_ICON), ('MS', MON_SHORT), ('D', DAYS), ('DS', DAY_SHORT), ('G', GRID)]:
        out += [f'T_{n}{j}={x}' for j, x in enumerate(arr[i], 1)]
    return '\n'.join(out) + '\n'
