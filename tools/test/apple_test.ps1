# Apple.ps1'in GitHub'daki Windows sunucusunda denemesi (Windows PowerShell 5.1).
# iCloud yerine yerel bir CalDAV sunucusu (Radicale) kullanilir; gercek hesap ya da parola yok.
# Klasor adinda Turkce harf var: c/g/s harfli kullanici adlarinda da calistigini dener.
$ErrorActionPreference = 'Stop'
$ps = (Resolve-Path (Join-Path $PSScriptRoot '..\Apple.ps1')).Path
$UTF8 = New-Object System.Text.UTF8Encoding($false)
function Hex([string]$s) { -join ($UTF8.GetBytes($s) | ForEach-Object { $_.ToString('x2') }) }
function UnHex([string]$h) { $b = New-Object byte[] ($h.Length / 2); for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($h.Substring(2 * $i, 2), 16) }; $UTF8.GetString($b) }
function Bekle($ad, $kosul) { if (-not $kosul) { throw "OLMADI: $ad" } ; Write-Host "  ok  $ad" }

# ---- yerel CalDAV sunucusu ----
$kok = Join-Path $env:RUNNER_TEMP 'dav'
New-Item -ItemType Directory -Force $kok | Out-Null
$kul = 'test@example.com'; $pw = 'abcd-efgh-ijkl-mnop'
[IO.File]::WriteAllText("$kok\users", "${kul}:$pw`n")
$cfg = "[server]`nhosts = localhost:5232`n[auth]`ntype = htpasswd`nhtpasswd_filename = $kok\users`nhtpasswd_encryption = plain`n[storage]`nfilesystem_folder = $kok\coll`n"
[IO.File]::WriteAllText("$kok\radicale.cfg", $cfg)
foreach ($t in @(@('home', 'Ev', 'VEVENT'), @('work', 'Is', 'VEVENT'), @('todo', 'Hatirlatmalar', 'VTODO'))) {
  $d = "$kok\coll\collection-root\$kul\$($t[0])"
  New-Item -ItemType Directory -Force $d | Out-Null
  [IO.File]::WriteAllText("$d\.Radicale.props", ('{"tag": "VCALENDAR", "D:displayname": "' + $t[1] + '", "C:supported-calendar-component-set": "' + $t[2] + '"}'))
}
$srv = Start-Process python -ArgumentList '-m', 'radicale', '--config', "$kok\radicale.cfg" -PassThru -NoNewWindow
for ($i = 0; $i -lt 30; $i++) { try { (New-Object Net.Sockets.TcpClient('localhost', 5232)).Close(); break } catch { Start-Sleep 1 } }
$env:TAKVIM_DAV_KOK = 'http://localhost:5232/'

# ---- widget'in yaptigi gibi cagir (RunCommand: powershell.exe -File ...) ----
$klasor = Join-Path $env:RUNNER_TEMP ("$([char]0xC7)a$([char]0x11F)la G$([char]0xFC)l$([char]0x15F)en")
New-Item -ItemType Directory -Force $klasor | Out-Null
$dosya = Join-Path $klasor 'TakvimDefteri-apple.json'
function Calistir([string[]]$ek) {
  $o = & powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $ps -Dosya $dosya @ek
  $o = ($o -join "`n")
  Write-Host ("  <- " + $(if ($o.Length -gt 300) { $o.Substring(0, 300) + '...' } else { $o }))
  return $o
}

try {
  Write-Host 'baglan (yanlis parola)'
  $r = Calistir @('-Is', 'baglan', '-Id', (Hex $kul), '-Parola', (Hex 'yanlis-parola'))
  Bekle 'yanlis parola PAROLA der' ($r -eq 'PAROLA')
  Bekle 'yanlis parolada ayar dosyasi yazilmaz' (-not (Test-Path -LiteralPath $dosya))

  Write-Host 'liste (bagli degil)'
  Bekle 'bagli degilken BAGLI_DEGIL' ((Calistir @('-Is', 'liste')) -eq 'BAGLI_DEGIL')

  Write-Host 'baglan'
  $r = Calistir @('-Is', 'baglan', '-Id', (Hex $kul), '-Parola', (Hex " $pw "))
  Bekle 'TAMAM + takvim adi (Ev)' ($r -eq ('TAMAM ' + (Hex 'Ev')))
  $json = [IO.File]::ReadAllText($dosya)
  Bekle 'parola dosyada acik yazmiyor' (-not $json.Contains($pw))
  $a = $json | ConvertFrom-Json
  Bekle 'yazilacak takvim home' ($a.yaz -match '/home/$')
  Bekle 'iki etkinlik takvimi okunur, hatirlatmalar okunmaz' (@($a.oku).Count -eq 2)

  $yarin = (Get-Date).Date.AddDays(1)
  $dogum = "Ay$([char]0x15F)e'nin do$([char]0x11F)um g$([char]0xFC)n$([char]0xFC)"
  $cay = "$([char]0xC7)ay; Zeynep, kafe"
  Write-Host 'ekle'
  $r = Calistir @('-Is', 'ekle', '-Baslik', (Hex $dogum), '-Tarih', ('2000-' + $yarin.ToString('MM-dd')), '-Kat', 'dogum', '-Uid', '111')
  Bekle 'dogum gunu eklendi' ($r -eq 'TAMAM')
  $r = Calistir @('-Is', 'ekle', '-Baslik', (Hex $dogum), '-Tarih', ('2000-' + $yarin.ToString('MM-dd')), '-Kat', 'dogum', '-Uid', '111')
  Bekle 'ayni istek ikinci kez gelince yine TAMAM (iki kez eklenmez)' ($r -eq 'TAMAM')
  $r = Calistir @('-Is', 'ekle', '-Baslik', (Hex $cay), '-Tarih', $yarin.ToString('yyyy-MM-dd'), '-Saat', '1430', '-Kat', 'bulusma', '-Uid', '222')
  Bekle 'saatli bulusma eklendi' ($r -eq 'TAMAM')
  $r = Calistir @('-Is', 'ekle', '-Baslik', (Hex ('Uzun ' * 30)), '-Tarih', $yarin.AddDays(9).ToString('yyyy-MM-dd'), '-Kat', 'okul', '-Uid', '333')
  Bekle 'uzun baslik (satir katlama) eklendi' ($r -eq 'TAMAM')
  $r = Calistir @('-Is', 'ekle', '-Baslik', (Hex 'Eski'), '-Tarih', $yarin.AddDays(-30).ToString('yyyy-MM-dd'), '-Kat', 'diger', '-Uid', '444')
  Bekle 'gecmis etkinlik eklendi' ($r -eq 'TAMAM')

  Write-Host 'liste'
  $r = Calistir @('-Is', 'liste')
  $sat = $r.Split("`n")
  Bekle 'LISTEH ile baslar' ($sat[0] -eq 'LISTEH')
  $ev = @($sat | Select-Object -Skip 1 | ForEach-Object { $f = $_.Split('|'); [pscustomobject]@{ d = $f[0]; s = $f[1]; k = $f[2]; t = (UnHex $f[3]); id = (UnHex $f[4]) } })
  $ev | ForEach-Object { Write-Host ("     " + $_.d + ' ' + $_.s + ' ' + $_.k + ' ' + $_.t) }
  Bekle 'uc etkinlik (gecmis olan yok)' ($ev.Count -eq 3)
  $d = $ev | Where-Object { $_.k -eq 'dogum' }
  Bekle 'dogum gunu her yil tekrarlar: bu yil yarin gorunur' ($d -and $d.d -eq $yarin.ToString('yyyy-MM-dd') -and $d.s -eq '' -and $d.t -eq $dogum)
  $c = $ev | Where-Object { $_.k -eq 'bulusma' }
  Bekle 'bulusma: saat, Turkce harfler ve noktali virgul dogru' ($c -and $c.s -eq '14:30' -and $c.t -eq $cay)
  $o = $ev | Where-Object { $_.k -eq 'okul' }
  Bekle 'uzun baslik bozulmadan geri geldi' ($o -and $o.t -eq ('Uzun ' * 30).Trim())

  Write-Host 'sil'
  Bekle 'bulusma silindi' ((Calistir @('-Is', 'sil', '-Href', (Hex $c.id))) -eq 'SILINDI')
  Bekle 'zaten silinmis olani silmek de SILINDI' ((Calistir @('-Is', 'sil', '-Href', (Hex $c.id))) -eq 'SILINDI')
  Bekle 'baska siteye silme istegi gonderilmez' ((Calistir @('-Is', 'sil', '-Href', (Hex 'https://example.com/x.ics'))) -like 'HATA*')
  $r = Calistir @('-Is', 'liste')
  Bekle 'listede iki etkinlik kaldi' (($r.Split("`n").Count - 1) -eq 2)

  Write-Host 'kaldir'
  Bekle 'kaldir TAMAM' ((Calistir @('-Is', 'kaldir')) -eq 'TAMAM')
  Bekle 'ayar dosyasi silindi' (-not (Test-Path -LiteralPath $dosya))
  Bekle 'sonra liste BAGLI_DEGIL' ((Calistir @('-Is', 'liste')) -eq 'BAGLI_DEGIL')

  $env:TAKVIM_DAV_KOK = 'http://localhost:5999/'
  Bekle 'sunucuya ulasilamazsa AG' ((Calistir @('-Is', 'baglan', '-Id', (Hex $kul), '-Parola', (Hex $pw))) -eq 'AG')
  Write-Host 'HEPSI TAMAM'
} finally {
  Stop-Process -Id $srv.Id -Force -ErrorAction SilentlyContinue
}
