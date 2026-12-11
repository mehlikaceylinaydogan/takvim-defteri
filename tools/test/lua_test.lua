-- Takvim.lua'nin Rainmeter disinda denemesi (Lua 5.1, Rainmeter'in surumu).
-- SKIN taklit edilir; Google ve Apple akislari adim adim denenir.
-- Kullanim: lua5.1 tools/test/lua_test.lua tools/Takvim.lua
local dir = os.tmpname(); os.remove(dir); os.execute('mkdir -p ' .. dir)
local vars = {['@'] = dir .. '/res/', SETTINGSPATH = dir .. '/', Sk = 'TakvimDefteri', Key = 'anahtar', Theme = 'pembe',
  Saglayici = 'google', ScriptURL = '', Bob = '1', Lang = 'tr', AppleID = '', AppleBagli = '', AppleAd = '',
  -- Tema.inc'den gelen renkler (pastel, acik)
  OnAcc = '255,255,255', Card = '255,255,255', PillF = '255,255,255,140', Style = 'pastel', Mode = 'acik',
  Cat1Col = '236,150,143', Cat2Col = '176,104,196', Cat3Col = '84,178,232', Cat4Col = '96,196,150', Cat5Col = '242,196,72'}
local bangs, outputs = {}, {}
SKIN = {
  -- language strings come back as their own names (T_ConnOkA -> ConnOkA)
  GetVariable = function(_, k) if vars[k] == nil and k:sub(1, 2) == 'T_' then return k:sub(3) end return vars[k] end,
  Bang = function(_, ...)
    local a = {...}
    bangs[#bangs + 1] = a
    if a[1] == '!SetVariable' then vars[a[2]] = a[3]
    elseif a[1] == '!WriteKeyValue' and a[2] == 'Variables' then vars[a[3]] = a[4] end
  end,
  GetMeasure = function(_, m) return {GetStringValue = function() return outputs[m] or '' end} end,
}
dofile(arg[1])

local n = 0
local function ok(name, c) n = n + 1; if not c then error('OLMADI: ' .. name, 2) end; print('  ok  ' .. name) end
local function hex(s) return (s:gsub('.', function(ch) return string.format('%02x', ch:byte()) end)) end
local function lastOpt(m, opt)
  for i = #bangs, 1, -1 do local b = bangs[i]; if b[1] == '!SetOption' and b[2] == m and b[3] == opt then return b[4] end end
end
local function sawBang(...)
  local want = {...}
  for i = #bangs, 1, -1 do
    local b, same = bangs[i], true
    for j, w in ipairs(want) do if b[j] ~= w then same = false end end
    if same then return true end
  end
  return false
end
local today = os.date('%Y-%m-%d')

Initialize()
ok('acilis: mini gorunum, Google secili', vars.AddLbl == 'OpenGoogle')

print('Apple secimi')
SetProvider('apple')
ok('Saglayici=apple yazildi', vars.Saglayici == 'apple')
ok('Google adimlari gizlendi', sawBang('!HideMeterGroup', 'SetG'))
ok('dugme renkleri: Apple secili', vars.PAT == '255,255,255')
ok('bagli degil yazisi', vars.ConnInfo == 'ConnNoneA')
Show('add')
ok('ekle dugmesi Apple\'a bagla der', vars.AddLbl == 'OpenGoogleA')
vars.NewTitle = 'Deneme'; SetTitle(); Add()
ok('bagli degilken ekle Ayarlar\'i acar', vars.Status == 'NeedApple' and sawBang('!ShowMeterGroup', 'Set'))

print('Apple Kimligi ve parola')
vars.NewAppleID = 'yanlis'; SaveAppleID()
ok('e-posta olmayan kabul edilmez', vars.Status == 'BadAppleID' and vars.AppleID == '')
vars.NewAppleID = ' mehlika@icloud.com '; SaveAppleID()
ok('Apple Kimligi kaydedildi', vars.AppleID == 'mehlika@icloud.com')
vars.NewApplePw = 'abcd-efgh-ijkl-mnop'; SaveApplePw()
local p = lastOpt('MeasureASend', 'Parameter')
ok('baglan PowerShell ile calisir', p and p:find('-File "' .. dir .. '/res/Apple.ps1"', 1, true) and p:find('-Is baglan', 1, true))
ok('kimlik ve parola hex gider', p:find('-Id ' .. hex('mehlika@icloud.com'), 1, true) and p:find('-Parola ' .. hex('abcd-efgh-ijkl-mnop'), 1, true))
ok('ayar dosyasi kullanicinin klasorunde', p:find('-Dosya "' .. dir .. '/TakvimDefteri-apple.json"', 1, true))
ok('parola degiskende kalmaz', vars.NewApplePw == '')
ok('RunCommand calistirildi', sawBang('!CommandMeasure', 'MeasureASend', 'Run'))
outputs.MeasureASend = 'PAROLA'; SendDone('MeasureASend')
ok('yanlis parola anlatilir', vars.Status == 'AppleFail' .. 'ErrApplePw' and vars.AppleBagli ~= '1')
vars.NewApplePw = 'abcd-efgh-ijkl-mnop'; SaveApplePw()
outputs.MeasureASend = 'TAMAM ' .. hex('Ev Takvimi'); SendDone('MeasureASend')
ok('baglandi, takvim adi kaydedildi', vars.AppleBagli == '1' and vars.AppleAd == 'Ev Takvimi')
ok('hemen liste istendi', lastOpt('MeasureAList', 'Parameter'):find('-Is liste', 1, true))

print('liste')
local href = 'https://p52-caldav.icloud.com/123/calendars/home/takvimdefteri-1.ics'
outputs.MeasureAList = 'LISTEH\r\n' .. today .. '||dogum|' .. hex("Ayşe'nin doğum günü") .. '|' .. hex(href) ..
  '\n' .. today .. '|23:30|bulusma|' .. hex('Çay | kafe') .. '|' .. hex(href .. '2') .. '\n'
ListDone('MeasureAList')
ok('Turkce baslik cozuldu', vars.L1T == "Ayşe'nin doğum günü")
ok('saat gorundu', vars.L2D:find('23:30', 1, true) ~= nil)
ok('silme isareti var', vars.L1X == '×')
ok('bugun rozeti 2', vars.Badge == '2')
ok('baglanti tamam yazisi + takvim adi', vars.ConnInfo == 'ConnOkA (Ev Takvimi)')
outputs.MeasureList = 'LISTE\n' .. today .. '||diger|Google etkinligi|x'
ListDone('MeasureList')
ok('Google cevabi Apple secikken yok sayilir', vars.L1T == "Ayşe'nin doğum günü")

print('ekle')
Show('add')
vars.NewTitle = 'Çay'; SetTitle(); SetCat(2); TogglePicker(); PickHour(9); PickMin(5)
Add()
p = lastOpt('MeasureASend', 'Parameter')
ok('ekle parametreleri', p:find('-Is ekle -Baslik ' .. hex('Çay') .. ' -Tarih ' .. today .. ' -Kat bulusma -Saat 0905 -Uid ', 1, true))
ok('ekleniyor yazisi', vars.AddLbl == 'Adding')
outputs.MeasureASend = 'TAMAM'; SendDone('MeasureASend')
ok('eklendi mesaji Apple', vars.Status == 'AddedA' and vars.AddLbl == 'AddedBtn')
SetCat(1); vars.NewTitle = 'Doğum'; SetTitle(); Add()
p = lastOpt('MeasureASend', 'Parameter')
ok('dogum gunu saatsiz gider', p:find('-Kat dogum -Uid', 1, true) and not p:find('-Saat', 1, true))
outputs.MeasureASend = 'HATA Apple kabul etmedi (403)'; SendDone('MeasureASend')
ok('hata anlatilir', vars.Status == 'AddFailApple kabul etmedi (403)')

print('sil')
ListDone('MeasureAList')
Del(1)
ok('ilk dokunus sorar', vars.L1X == 'DelArm')
Del(1)
p = lastOpt('MeasureASend', 'Parameter')
ok('sil href hex ile gider', p:find('-Is sil -Href ' .. hex(href), 1, true))
outputs.MeasureASend = 'SILINDI'; SendDone('MeasureASend')
ok('silindi', vars.Status == 'DeletedA')

print('hatalar')
outputs.MeasureAList = 'PAROLA'; Test(); ListDone('MeasureAList')
ok('parola gecersiz olunca Ayarlar soyler', vars.ConnInfo == 'ErrApplePw')
outputs.MeasureAList = 'AG'; ListDone('MeasureAList')
ok('internet yok', vars.ConnInfo == 'ConnNet')

print('baglantiyi kaldir')
Unlink()
ok('AppleBagli silindi', vars.AppleBagli == '' and lastOpt('MeasureASend', 'Parameter'):find('-Is kaldir', 1, true))
outputs.MeasureASend = 'TAMAM'; SendDone('MeasureASend')
ok('kaldirildi yazisi', vars.Status == 'Unlinked')

print('Google geri')
SetProvider('google')
ok('Apple adimlari gizlendi', sawBang('!HideMeterGroup', 'SetA'))
vars.NewURL = 'https://script.google.com/macros/s/abc/exec'; SaveURL()
ok('Google listesi WebParser ile', lastOpt('MeasureList', 'URL'):find('is=liste', 1, true))
outputs.MeasureList = 'LISTE\n' .. today .. '|10:00|okul|Ders|gid1'
ListDone('MeasureList')
ok('Google listesi okundu', (vars.L1T == 'Ders' or vars.L2T == 'Ders') and vars.ConnInfo == 'ConnOk')
Show('add'); vars.NewTitle = 'Sınav'; SetTitle(); Add()
ok('Google ekle WebParser ile', lastOpt('MeasureSend', 'URL'):find('is=ekle', 1, true))
outputs.MeasureSend = 'TAMAM'; SendDone()
ok('Google eklendi mesaji', vars.Status == 'Added')
print('HEPSI TAMAM (' .. n .. ' deneme)')
