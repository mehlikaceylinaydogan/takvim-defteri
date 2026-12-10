# Takvim Defteri: Apple (iCloud) Takvim baglantisi.
# Widget bu dosyayi gizli bir PowerShell penceresinde calistirir (Rainmeter RunCommand).
# iCloud'a CalDAV ile baglanir: Apple Kimligi + uygulamaya ozel parola.
# Parola yalnizca bu bilgisayarda, Windows'un kendi sifrelemesiyle (DPAPI) saklanir:
# baska bir bilgisayarda ya da baska bir Windows kullanicisinda acilamaz.
# Bu dosya yalnizca ASCII icerir; Turkce harfler onaltilik (hex) gelip gider.
#
#   -Is baglan -Id <hex> -Parola <hex>   ilk baglanti, takvimleri bulur, ayari kaydeder
#   -Is liste                            onumuzdeki 60 gunun etkinlikleri
#   -Is ekle -Baslik <hex> -Tarih 2026-12-31 [-Saat 1430] -Kat dogum -Uid 123
#   -Is sil -Href <hex>
#   -Is kaldir                           kayitli baglantiyi siler
# Cevaplar: TAMAM, LISTEH, SILINDI, PAROLA (Apple kabul etmedi), AG (internet yok),
#           BAGLI_DEGIL, HATA <aciklama>

param(
  [string]$Is = '',
  [string]$Dosya = '',
  [string]$Id = '',
  [string]$Parola = '',
  [string]$Baslik = '',
  [string]$Tarih = '',
  [string]$Saat = '',
  [string]$Kat = '',
  [string]$Uid = '',
  [string]$Href = ''
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

$KOK = 'https://caldav.icloud.com/'
# yalnizca otomatik test icin (GitHub'daki Windows denemesi yerel bir CalDAV sunucusu kullanir)
if ($env:TAKVIM_DAV_KOK) { $KOK = $env:TAKVIM_DAV_KOK }
$UTF8 = New-Object System.Text.UTF8Encoding($false)
$script:Yetki = ''

function Cevap([string]$s) {
  # yalnizca ASCII yaz: Rainmeter cevabi kod sayfasindan bagimsiz okusun
  $t = -join ($s.ToCharArray() | ForEach-Object { if ([int]$_ -lt 128) { $_ } else { '?' } })
  [Console]::Out.Write($t)
  exit 0
}

function HexYazi([string]$h) {
  if (-not $h) { return '' }
  $b = New-Object byte[] ($h.Length / 2)
  for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($h.Substring(2 * $i, 2), 16) }
  return $UTF8.GetString($b)
}

function YaziHex([string]$s) {
  return -join ($UTF8.GetBytes($s) | ForEach-Object { $_.ToString('x2') })
}

function Sakla([string]$s) {
  $b = $UTF8.GetBytes($s)
  if ($env:OS -eq 'Windows_NT') {
    Add-Type -AssemblyName System.Security
    $b = [Security.Cryptography.ProtectedData]::Protect($b, $null, [Security.Cryptography.DataProtectionScope]::CurrentUser)
  }
  return [Convert]::ToBase64String($b)
}

function ParolaAc([string]$s) {
  $b = [Convert]::FromBase64String($s)
  if ($env:OS -eq 'Windows_NT') {
    Add-Type -AssemblyName System.Security
    $b = [Security.Cryptography.ProtectedData]::Unprotect($b, $null, [Security.Cryptography.DataProtectionScope]::CurrentUser)
  }
  return $UTF8.GetString($b)
}

function YetkiAyarla([string]$id, [string]$pw) {
  $script:Yetki = 'Basic ' + [Convert]::ToBase64String($UTF8.GetBytes($id + ':' + $pw))
}

# Bir CalDAV istegi. Yonlendirmeleri kendisi izler (yetki bilgisi yolda dusmesin diye).
function Istek([string]$yontem, [string]$adres, [string]$govde = '', [string]$derinlik = '', [hashtable]$ek = @{}) {
  for ($n = 0; $n -lt 6; $n++) {
    $r = [Net.HttpWebRequest]::Create($adres)
    $r.Method = $yontem
    $r.AllowAutoRedirect = $false
    $r.Timeout = 20000
    $r.ReadWriteTimeout = 20000
    $r.UserAgent = 'TakvimDefteri/1.1 (Windows)'
    $r.Headers['Authorization'] = $script:Yetki
    if ($derinlik) { $r.Headers['Depth'] = $derinlik }
    foreach ($k in $ek.Keys) { $r.Headers[$k] = $ek[$k] }
    $cvp = $null
    try {
      if ($govde) {
        $b = $UTF8.GetBytes($govde)
        $r.ContentType = $(if ($govde.StartsWith('BEGIN:VCALENDAR')) { 'text/calendar; charset=utf-8' } else { 'application/xml; charset=utf-8' })
        $r.ContentLength = $b.Length
        $st = $r.GetRequestStream(); $st.Write($b, 0, $b.Length); $st.Close()
      }
      $cvp = $r.GetResponse()
    }
    catch {
      $ex = $_.Exception
      while ($ex -and -not ($ex -is [Net.WebException])) { $ex = $ex.InnerException }
      if (-not $ex -or -not $ex.Response) { Cevap 'AG' }
      $cvp = $ex.Response
    }
    $kod = [int]$cvp.StatusCode
    $yer = $cvp.Headers['Location']
    $okuyucu = New-Object IO.StreamReader($cvp.GetResponseStream(), $UTF8)
    $metin = $okuyucu.ReadToEnd()
    $okuyucu.Close(); $cvp.Close()
    if ($kod -ge 300 -and $kod -lt 400 -and $yer) {
      $adres = (New-Object Uri((New-Object Uri($adres)), $yer)).AbsoluteUri
      continue
    }
    if ($kod -eq 401) { Cevap 'PAROLA' }
    return @{ Kod = $kod; Metin = $metin; Adres = $adres }
  }
  Cevap 'HATA Apple cok fazla yonlendirdi'
}

function Xml([string]$metin) {
  $x = New-Object Xml.XmlDocument
  $x.XmlResolver = $null
  $x.LoadXml($metin)
  return $x
}

function TekHref($x, [string]$ozellik) {
  $n = $x.SelectSingleNode("//*[local-name()='$ozellik']/*[local-name()='href']")
  if ($n) { return $n.InnerText.Trim() }
  return ''
}

function Mutlak([string]$taban, [string]$yol) {
  return (New-Object Uri((New-Object Uri($taban)), $yol)).AbsoluteUri
}

function AyarOku {
  if (-not $Dosya -or -not (Test-Path -LiteralPath $Dosya)) { Cevap 'BAGLI_DEGIL' }
  $a = [IO.File]::ReadAllText($Dosya, $UTF8) | ConvertFrom-Json
  try { $pw = ParolaAc $a.parola } catch { Cevap ('BAGLI_DEGIL' + $(if ($env:TAKVIM_DAV_KOK) { ' ' + $_.Exception.Message } else { '' })) }
  YetkiAyarla $a.kimlik $pw
  return $a
}

# ---------- iCalendar ----------
function IcsKac([string]$s) {
  return $s.Replace('\', '\\').Replace(';', '\;').Replace(',', '\,') -replace "[\r\n]+", ' '
}
function IcsCoz([string]$s) {
  return $s.Replace('\n', ' ').Replace('\N', ' ').Replace('\,', ',').Replace('\;', ';').Replace('\\', '\')
}
# 75 bayttan uzun satirlari harf bolmeden katla
function Katla([string]$satir) {
  $parca = New-Object Text.StringBuilder
  $out = @(); $bayt = 0; $sinir = 75
  $e = [Globalization.StringInfo]::GetTextElementEnumerator($satir)
  while ($e.MoveNext()) {
    $h = $e.GetTextElement(); $u = $UTF8.GetByteCount($h)
    if ($bayt + $u -gt $sinir) { $out += $parca.ToString(); $parca = New-Object Text.StringBuilder; $bayt = 1; $sinir = 75 }
    [void]$parca.Append($h); $bayt += $u
  }
  $out += $parca.ToString()
  return ($out -join "`r`n ")
}

$ISARET = [ordered]@{
  dogum   = [char]::ConvertFromUtf32(0x1F382)
  bulusma = [char]::ConvertFromUtf32(0x2615)
  okul    = [char]::ConvertFromUtf32(0x1F4DA)
  randevu = [char]::ConvertFromUtf32(0x1FA7A)
  diger   = [char]::ConvertFromUtf32(0x2B50)
}

# DTSTART / DTEND / UNTIL: @{ T = [datetime] yerel saat; Gun = tum gun mu }
function Zaman([string]$param, [string]$deger) {
  $deger = $deger.Trim()
  if ($deger -match '^(\d{4})(\d{2})(\d{2})$' -or $param -match 'VALUE=DATE(;|$)') {
    $d = [datetime]::ParseExact($deger.Substring(0, 8), 'yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)
    return @{ T = $d; Gun = $true }
  }
  $d = [datetime]::ParseExact($deger.Substring(0, 15), 'yyyyMMddTHHmmss', [Globalization.CultureInfo]::InvariantCulture)
  if ($deger.EndsWith('Z')) {
    return @{ T = [DateTime]::SpecifyKind($d, [DateTimeKind]::Utc).ToLocalTime(); Gun = $false }
  }
  if ($param -match 'TZID=([^;:]+)') {
    $tz = $Matches[1].Trim('"')
    try {
      $z = [TimeZoneInfo]::FindSystemTimeZoneById($tz)
      return @{ T = [TimeZoneInfo]::ConvertTime($d, $z, [TimeZoneInfo]::Local); Gun = $false }
    } catch {}
  }
  return @{ T = $d; Gun = $false }
}

function Ekle-Tekrar($t, [string]$frek, [int]$aralik) {
  switch ($frek) {
    'YEARLY' { return $t.AddYears($aralik) }
    'MONTHLY' { return $t.AddMonths($aralik) }
    'WEEKLY' { return $t.AddDays(7 * $aralik) }
    'DAILY' { return $t.AddDays($aralik) }
  }
  return $null
}

# bir .ics metnindeki etkinliklerin bas..son arasindaki gorunumleri
function Gorunumler([string]$ics, [datetime]$bas, [datetime]$son, [datetime]$simdi) {
  $satirlar = ($ics -replace "`r`n[ `t]", '' -replace "`n[ `t]", '') -split "`r?`n"
  $sonuc = @()
  $ev = $null; $ic = 0
  foreach ($s in $satirlar) {
    if ($s -eq 'BEGIN:VEVENT') { $ev = @{}; $ic = 0; continue }
    if (-not $ev) { continue }
    if ($s -match '^BEGIN:') { $ic++; continue }
    if ($s -match '^END:' -and $s -ne 'END:VEVENT') { $ic--; continue }
    if ($ic -gt 0) { continue }
    if ($s -eq 'END:VEVENT') {
      if ($ev.DTSTART -and -not $ev.RID -and $ev.STATUS -ne 'CANCELLED') {
        $b = $ev.DTSTART
        $sure = [TimeSpan]::FromHours(1)
        if ($ev.DTEND) { $sure = $ev.DTEND.T - $b.T }
        if ($b.Gun -and -not $ev.DTEND) { $sure = [TimeSpan]::FromDays(1) }
        $frek = ''; $aralik = 1; $sayi = 0; $bitis = $null
        if ($ev.RRULE) {
          foreach ($p in $ev.RRULE.Split(';')) {
            $kv = $p.Split('=')
            switch ($kv[0]) {
              'FREQ' { $frek = $kv[1] }
              'INTERVAL' { $aralik = [Math]::Max(1, [int]$kv[1]) }
              'COUNT' { $sayi = [int]$kv[1] }
              'UNTIL' { $bitis = (Zaman '' $kv[1]).T }
            }
          }
        }
        $t = $b.T; $k = 0
        while ($k -lt 5000) {
          $k++
          if ($t -gt $son -or ($bitis -and $t -gt $bitis.AddDays(1)) -or ($sayi -gt 0 -and $k -gt $sayi)) { break }
          $gorunur = $(if ($b.Gun) { $t.Date.Add($sure) -gt $bas } else { $t.Add($sure) -gt $simdi })
          if ($gorunur -and $t -lt $son) {
            $sonuc += @{ T = $t; Gun = $b.Gun; Ad = $ev.SUMMARY }
          }
          if (-not $frek) { break }
          $t = Ekle-Tekrar $t $frek $aralik
          if (-not $t) { break }
        }
      }
      $ev = $null; continue
    }
    $i = $s.IndexOf(':'); if ($i -lt 0) { continue }
    $sol = $s.Substring(0, $i); $deger = $s.Substring($i + 1)
    $ad = $sol.Split(';')[0].ToUpperInvariant(); $param = $(if ($sol.Contains(';')) { $sol.Substring($sol.IndexOf(';') + 1) } else { '' })
    try {
      switch ($ad) {
        'SUMMARY' { $ev.SUMMARY = IcsCoz $deger }
        'DTSTART' { $ev.DTSTART = Zaman $param $deger }
        'DTEND' { $ev.DTEND = Zaman $param $deger }
        'RRULE' { $ev.RRULE = $deger }
        'RECURRENCE-ID' { $ev.RID = $true }
        'STATUS' { $ev.STATUS = $deger.Trim() }
      }
    } catch {}
  }
  return $sonuc
}

# ---------- isler ----------
function Baglan {
  $kimlik = (HexYazi $Id).Trim()
  $pw = (HexYazi $Parola) -replace '\s', ''
  if (-not $kimlik -or -not $pw) { Cevap 'HATA Apple Kimligi ya da parola bos' }
  YetkiAyarla $kimlik $pw
  $p = Istek 'PROPFIND' $KOK '<?xml version="1.0" encoding="utf-8"?><d:propfind xmlns:d="DAV:"><d:prop><d:current-user-principal/></d:prop></d:propfind>' '0'
  $h = TekHref (Xml $p.Metin) 'current-user-principal'
  if (-not $h) { Cevap ('HATA Apple hesabi bulunamadi (' + $p.Kod + ')') }
  $ana = Mutlak $p.Adres $h
  $p = Istek 'PROPFIND' $ana '<?xml version="1.0" encoding="utf-8"?><d:propfind xmlns:d="DAV:" xmlns:c="urn:ietf:params:xml:ns:caldav"><d:prop><c:calendar-home-set/></d:prop></d:propfind>' '0'
  $h = TekHref (Xml $p.Metin) 'calendar-home-set'
  if (-not $h) { Cevap ('HATA Takvim klasoru bulunamadi (' + $p.Kod + ')') }
  $ev = Mutlak $p.Adres $h
  $p = Istek 'PROPFIND' $ev '<?xml version="1.0" encoding="utf-8"?><d:propfind xmlns:d="DAV:" xmlns:c="urn:ietf:params:xml:ns:caldav"><d:prop><d:resourcetype/><d:displayname/><c:supported-calendar-component-set/></d:prop></d:propfind>' '1'
  $x = Xml $p.Metin
  $takvimler = @()
  foreach ($r in $x.SelectNodes("//*[local-name()='response']")) {
    $hr = $r.SelectSingleNode("*[local-name()='href']")
    if (-not $hr) { continue }
    if (-not $r.SelectSingleNode(".//*[local-name()='resourcetype']/*[local-name()='calendar']")) { continue }
    $bil = $r.SelectNodes(".//*[local-name()='supported-calendar-component-set']/*[local-name()='comp']")
    if ($bil.Count -gt 0 -and -not ($bil | Where-Object { $_.GetAttribute('name') -eq 'VEVENT' })) { continue }
    $ad = $r.SelectSingleNode(".//*[local-name()='displayname']")
    $takvimler += [pscustomobject]@{ adres = (Mutlak $p.Adres $hr.InnerText.Trim()); ad = $(if ($ad) { $ad.InnerText } else { '' }) }
  }
  if ($takvimler.Count -eq 0) { Cevap 'HATA iCloud hesabinda takvim bulunamadi' }
  # yeni etkinlikler varsayilan "Ev / Home" takvimine gider
  $yaz = $takvimler | Where-Object { $_.adres -match '/home/?$' } | Select-Object -First 1
  if (-not $yaz) { $yaz = $takvimler[0] }
  $ayar = [ordered]@{
    kimlik = $kimlik
    parola = (Sakla $pw)
    yaz = $yaz.adres
    ad = $yaz.ad
    oku = @($takvimler | Select-Object -First 12 | ForEach-Object { $_.adres })
  }
  [IO.File]::WriteAllText($Dosya, ($ayar | ConvertTo-Json), $UTF8)
  Cevap ('TAMAM ' + (YaziHex $yaz.ad))
}

function Liste {
  $a = AyarOku
  $simdi = Get-Date
  $bas = $simdi.Date
  $son = $bas.AddDays(60)
  $f = 'yyyyMMdd\THHmmss\Z'
  $sorgu = '<?xml version="1.0" encoding="utf-8"?><c:calendar-query xmlns:d="DAV:" xmlns:c="urn:ietf:params:xml:ns:caldav"><d:prop><d:getetag/><c:calendar-data/></d:prop><c:filter><c:comp-filter name="VCALENDAR"><c:comp-filter name="VEVENT"><c:time-range start="' +
    $bas.ToUniversalTime().ToString($f) + '" end="' + $son.ToUniversalTime().ToString($f) + '"/></c:comp-filter></c:comp-filter></c:filter></c:calendar-query>'
  $hepsi = @()
  foreach ($adres in $a.oku) {
    $p = Istek 'REPORT' $adres $sorgu '1'
    if ($p.Kod -ge 400) { continue }
    $x = Xml $p.Metin
    foreach ($r in $x.SelectNodes("//*[local-name()='response']")) {
      $hr = $r.SelectSingleNode("*[local-name()='href']")
      $cd = $r.SelectSingleNode(".//*[local-name()='calendar-data']")
      if (-not $hr -or -not $cd) { continue }
      $tam = Mutlak $p.Adres $hr.InnerText.Trim()
      foreach ($g in (Gorunumler $cd.InnerText $bas $son $simdi)) {
        $g.Href = $tam
        $hepsi += $g
      }
    }
  }
  $satirlar = @()
  foreach ($g in ($hepsi | Sort-Object { $_.T })) {
    if ($satirlar.Count -ge 40) { break }
    $ad = [string]$g.Ad; $k = ''
    foreach ($key in $ISARET.Keys) {
      $isr = $ISARET[$key]
      if ($ad.StartsWith($isr)) { $ad = $ad.Substring($isr.Length).TrimStart([char]0xFE0F).TrimStart(); $k = $key; break }
    }
    $satirlar += @(
      $g.T.ToString('yyyy-MM-dd'),
      $(if ($g.Gun) { '' } else { $g.T.ToString('HH:mm') }),
      $k,
      (YaziHex $ad),
      (YaziHex $g.Href)
    ) -join '|'
  }
  Cevap ("LISTEH`n" + ($satirlar -join "`n"))
}

function Ekle {
  $a = AyarOku
  $ad = (HexYazi $Baslik).Trim()
  if (-not $ad) { Cevap 'HATA Baslik bos' }
  if ($Tarih -notmatch '^\d{4}-\d{2}-\d{2}$') { Cevap 'HATA Tarih anlasilmadi' }
  $k = $(if ($ISARET.Contains($Kat)) { $Kat } else { 'diger' })
  $gun = [datetime]::ParseExact($Tarih, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
  $kimlik = 'takvimdefteri-' + ($Uid -replace '[^0-9A-Za-z]', '') + '-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
  if ($Uid) { $kimlik = 'takvimdefteri-' + ($Uid -replace '[^0-9A-Za-z]', '') }
  $f = 'yyyyMMdd\THHmmss\Z'
  $s = @('BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//Takvim Defteri//TR', 'CALSCALE:GREGORIAN', 'BEGIN:VEVENT',
    ('UID:' + $kimlik), ('DTSTAMP:' + (Get-Date).ToUniversalTime().ToString($f)),
    (Katla ('SUMMARY:' + (IcsKac ($ISARET[$k] + ' ' + $ad)))))
  if ($k -ne 'dogum' -and $Saat -match '^(\d{2}):?(\d{2})$') {
    $b = $gun.AddHours([int]$Matches[1]).AddMinutes([int]$Matches[2])
    $s += 'DTSTART:' + $b.ToUniversalTime().ToString($f)
    $s += 'DTEND:' + $b.AddHours(1).ToUniversalTime().ToString($f)
  } else {
    $s += 'DTSTART;VALUE=DATE:' + $gun.ToString('yyyyMMdd')
    $s += 'DTEND;VALUE=DATE:' + $gun.AddDays(1).ToString('yyyyMMdd')
    $s += 'TRANSP:TRANSPARENT'
    if ($k -eq 'dogum') { $s += 'RRULE:FREQ=YEARLY' }
  }
  $s += 'END:VEVENT'; $s += 'END:VCALENDAR'
  $adres = $a.yaz.TrimEnd('/') + '/' + $kimlik + '.ics'
  # ayni istek iki kez gelirse ikinci kez eklenmez (If-None-Match)
  $p = Istek 'PUT' $adres (($s -join "`r`n") + "`r`n") '' @{ 'If-None-Match' = '*' }
  if ($p.Kod -lt 300 -or $p.Kod -eq 412) { Cevap 'TAMAM' }
  Cevap ('HATA Apple kabul etmedi (' + $p.Kod + ')')
}

function Sil {
  $null = AyarOku
  $adres = HexYazi $Href
  if ($adres -notmatch '^https://[^/]*icloud\.com/' -and -not ($env:TAKVIM_DAV_KOK -and $adres.StartsWith($KOK))) { Cevap 'HATA Etkinlik bulunamadi' }
  $p = Istek 'DELETE' $adres
  if ($p.Kod -lt 300 -or $p.Kod -eq 404 -or $p.Kod -eq 410) { Cevap 'SILINDI' }
  Cevap ('HATA Apple silmedi (' + $p.Kod + ')')
}

try {
  switch ($Is) {
    'baglan' { Baglan }
    'liste' { Liste }
    'ekle' { Ekle }
    'sil' { Sil }
    'kaldir' { if ($Dosya -and (Test-Path -LiteralPath $Dosya)) { Remove-Item -LiteralPath $Dosya -Force }; Cevap 'TAMAM' }
    default { Cevap 'HATA Bilinmeyen is' }
  }
} catch {
  Cevap ('HATA ' + $_.Exception.Message)
}
