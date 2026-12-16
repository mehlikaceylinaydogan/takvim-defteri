-- Masaustu takvim: masaustunden Google ya da Apple (iCloud) Takvim'e hizli etkinlik ekleme
local view = 'mini'
local zSet = false
local cat = 1
local vy, vm
local sy, sm, sd
local timeStr = ''
local title = ''
local busy = false
local busyAt = 0
local sendTries = 0
local retryAt = nil
local listTries = 0
local lastList = 0
local testing = false
local conn = nil
local items = {}
local sendKind = 'ekle'
local armed = nil
local armedAt = 0
local armedId = nil  -- the event the first tap was on (the list can refresh between the two taps)
local lastDay = -1
local status = ''
local dayCats = {}
local rows = {}
local pickOpen = false
local delItem = nil
local lastAdd = {}
local lastSetTitle = 0
local pendingAdd = false  -- "Add" was pressed before anything was typed: add as soon as Enter comes
local addedAt = nil

CATS = {
  {k = 'dogum',   isaret = '🎂'},
  {k = 'bulusma', isaret = '☕'},
  {k = 'okul',    isaret = '📚'},
  {k = 'randevu', isaret = '🩺'},
  {k = 'diger',   isaret = '⭐'},
}

THEMES = {'pembe','mavi','yesil','sari','lila'}
-- Tasarim (pastel / sade) x mod (acik / koyu) x renk: build.py bu tabloyu tools/tema.py'den doldurur
-- @PALETTES@

local function V(name) return SKIN:GetVariable(name) or '' end

-- ---------- files on any Windows user name ----------
-- Lua's io.open gets the path as UTF-8, but Windows reads it in the old ANSI code page,
-- so with a user name like "Çağla" or "Gülşen" nothing could be saved and the colour
-- never changed. Try the path in the Turkish and Western code pages too, and if that
-- still fails keep the small data files in Variables.inc with Rainmeter's own writer,
-- which handles every path.
local rawOpen = io.open
local TR = {[0x11E] = 0xD0, [0x11F] = 0xF0, [0x130] = 0xDD, [0x131] = 0xFD, [0x15E] = 0xDE, [0x15F] = 0xFE}
local function toCp(s, turkish)
  local out, i = {}, 1
  while i <= #s do
    local c = s:byte(i)
    local cp, n
    if c < 0x80 then cp, n = c, 1
    elseif c >= 0xC2 and c < 0xE0 and i < #s then cp, n = (c - 0xC0) * 64 + (s:byte(i + 1) - 0x80), 2
    else return nil end
    if cp < 0x80 or (cp >= 0xA0 and cp <= 0xFF and not (turkish and (cp == 0xD0 or cp == 0xDD or cp == 0xDE or cp == 0xF0 or cp == 0xFD or cp == 0xFE))) then
      out[#out + 1] = string.char(cp)
    elseif turkish and TR[cp] then
      out[#out + 1] = string.char(TR[cp])
    else
      return nil
    end
    i = i + n
  end
  return table.concat(out)
end
-- only these small files may fall back into Variables.inc (never logs)
local KV_FILES = {'%-etkinlikler%.txt$', '%-tema%.txt$'}
local function kvKey(path) return 'KV_' .. ((path:match('[^\\/]+$') or path):gsub('[^%w]', '_')) end
local function kvEnc(t) return (t:gsub('[%%#%[%]"\r\n]', function(ch) return string.format('%%%02X', ch:byte()) end)) end
local function kvDec(t) return (t:gsub('%%(%x%x)', function(h) return string.char(tonumber(h, 16)) end)) end
function io.open(path, mode)
  mode = mode or 'r'
  local f = rawOpen(path, mode)
  if f then return f end
  if path:find('[\128-\255]') then
    for _, turkish in ipairs({true, false}) do
      local p = toCp(path, turkish)
      if p then
        f = rawOpen(p, mode)
        if f then return f end
      end
    end
  end
  local keep = false
  for _, pat in ipairs(KV_FILES) do if path:find(pat) then keep = true end end
  if not keep then return nil end
  local key = kvKey(path)
  local m = mode:sub(1, 1)
  if m == 'w' then
    local buf = {}
    return {
      write = function(self, ...) for _, x in ipairs({...}) do buf[#buf + 1] = tostring(x) end end,
      close = function()
        local v = kvEnc((table.concat(buf):gsub('^\239\187\191', '')))
        SKIN:Bang('!SetVariable', key, v)
        SKIN:Bang('!WriteKeyValue', 'Variables', key, v, SKIN:GetVariable('@') .. 'Variables.inc')
      end,
    }
  end
  if m ~= 'r' then return nil end
  local v = SKIN:GetVariable(key) or ''
  if v == '' then return nil end
  local text = kvDec(v)
  local it = (text:sub(-1) == '\n' and text or (text .. '\n')):gmatch('(.-)\n')
  return {
    lines = function() return it end,
    read = function(self, how) if how == '*a' then return text end return it() end,
    close = function() end,
  }
end
local function set(k, v) SKIN:Bang('!SetVariable', k, v) end
local function L(k) return SKIN:GetVariable('T_' .. k) or k end
-- which calendar: 'google' (Apps Script link) or 'apple' (iCloud through Apple.ps1)
local function apple() return V('Saglayici') == 'apple' end
local function linked() if apple() then return V('AppleBagli') == '1' end return V('ScriptURL') ~= '' end
-- the Apple wording of a text when there is one (T_xxxA)
local function LP(k)
  if apple() then
    local v = SKIN:GetVariable('T_' .. k .. 'A')
    if v and v ~= '' then return v end
  end
  return L(k)
end
local function fmt(f, t) return (L(f):gsub('{(%a)}', function(c) return t[c] or '' end)) end
local function trim(s) return ((s or ''):gsub('^%s+', ''):gsub('%s+$', '')) end
local function enc(s)
  return (s:gsub('[^%w%-%._~]', function(c) return string.format('%%%02X', c:byte()) end))
end
local function noon(y, m, d) return os.time{year = y, month = m, day = d, hour = 12} end
local function catOf(k)
  for i, c in ipairs(CATS) do if c.k == k then return i end end
  return nil
end

-- ---------- events remembered on this computer (for the coloured dots on the month) ----------
-- one line per event: YYYY-MM-DD|category|title
local saved = nil
local function savedPath() return V('SETTINGSPATH') .. V('Sk') .. '-etkinlikler.txt' end
local function loadSaved()
  if saved then return saved end
  saved = {}
  local f = io.open(savedPath(), 'rb')
  if f then
    for line in f:lines() do
      local d, k, t = line:gsub('\r', ''):match('^(%d+%-%d+%-%d+)|([^|]*)|(.*)$')
      if d then
        local t2, tm = t:match('^(.*)|(%d%d:%d%d)$')
        saved[#saved + 1] = {d = d, k = k, t = t2 or t, tm = tm or ''}
      end
    end
    f:close()
  end
  return saved
end
local function writeSaved()
  local f = io.open(savedPath(), 'wb')
  if not f then return end
  local cut = os.date('%Y-%m-%d', os.time() - 400 * 86400)
  for _, e in ipairs(saved) do
    if e.d >= cut then
      f:write(e.d .. '|' .. e.k .. '|' .. (e.t:gsub('[\r\n|]', ' ')) .. ((e.tm or '') ~= '' and ('|' .. e.tm) or '') .. '\n')
    end
  end
  f:close()
end
local function remember(d, k, t, tm)
  loadSaved()
  for _, e in ipairs(saved) do if e.d == d and e.t == t then e.k = k; e.tm = tm or ''; writeSaved(); return end end
  saved[#saved + 1] = {d = d, k = k, t = t, tm = tm or ''}
  writeSaved()
end
local function forget(d, t)
  loadSaved()
  for i = #saved, 1, -1 do
    if saved[i].d == d and saved[i].t == t then table.remove(saved, i) end
  end
  writeSaved()
end

-- ---------- web ----------
local lastUrl = {}
-- keeps the last answer from Google on this computer, to help find problems (key and link are hidden)
local function logReply(kind, m, r)
  local f = io.open(V('SETTINGSPATH') .. V('Sk') .. '-son-cevap.txt', 'wb')
  if not f then return end
  local u = (lastUrl[m] or ''):gsub('/macros/s/[^/]+', '/macros/s/GIZLI'):gsub('k=[^&]*', 'k=GIZLI')
  f:write(os.date('%Y-%m-%d %H:%M:%S') .. ' ' .. kind .. '\n' .. u .. '\n\n' .. (r or ''):sub(1, 6000))
  f:close()
  -- short diary of the last answers
  local g = io.open(V('SETTINGSPATH') .. V('Sk') .. '-gunluk.txt', 'a')
  if g then
    local short = (r or ''):match('<title>([^<]*)') or (r or ''):sub(1, 40):gsub('[\r\n]', ' ')
    g:write(os.date('%Y-%m-%d %H:%M:%S') .. ' ' .. kind .. ': ' .. short .. '\n')
    g:close()
  end
end

local function hexOf(x) return (x:gsub('.', function(ch) return string.format('%02x', ch:byte()) end)) end
local function unhex(h) return ((h or ''):gsub('%x%x', function(c) return string.char(tonumber(c, 16)) end)) end

-- Apple: Apple.ps1 runs hidden through the RunCommand plugin and answers like the Google code
-- (TAMAM, LISTEH, SILINDI ...). Text goes both ways as hex, so Turkish letters never break.
local function runApple(m, is, args)
  local p = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' .. V('@') .. 'Apple.ps1" -Dosya "' ..
    V('SETTINGSPATH') .. V('Sk') .. '-apple.json" -Is ' .. is .. (args or '')
  lastUrl[m] = 'apple ' .. is  -- never the password
  SKIN:Bang('!SetOption', m, 'Parameter', p)
  SKIN:Bang('!UpdateMeasure', m)
  SKIN:Bang('!CommandMeasure', m, 'Run')
end

local function fetch(m, url)
  lastUrl[m] = url
  SKIN:Bang('!SetOption', m, 'URL', url)
  SKIN:Bang('!EnableMeasure', m)
  SKIN:Bang('!UpdateMeasure', m)
  SKIN:Bang('!CommandMeasure', m, 'Update')
end

function RefreshList()
  if not linked() then return end
  lastList = os.time()
  if apple() then runApple('MeasureAList', 'liste'); return end
  local url = V('ScriptURL')
  fetch('MeasureList', url .. '?k=' .. enc(V('Key')) .. '&is=liste&u=' .. os.time())
end

local function explain(r)
  if r:find('^PAROLA') then return L('ErrApplePw') end
  if r:find('^AG') then return L('NoNet') end
  if r:find('^BAGLI_DEGIL') then return L('NeedApple') end
  if r:find('^ANAHTAR') then return L('ErrKey') end
  if r:find('^HATA') then return trim(r:sub(5)) end
  if r:find('Bulunamad') or r:find('Not Found') or r:find('not found') then return L('ErrGone') end
  if r:find('<') then return L('ErrPerm') end
  return LP('ErrOdd')
end

-- ---------- start ----------
function themePath() return V('SETTINGSPATH') .. V('Sk') .. '-tema.txt' end
-- tema dosyasi: "renk|tasarim|mod" (eski kurulumlarda yalnizca "renk")
local function cur()
  local st = V('Style'); if st ~= 'sade' then st = 'pastel' end
  local md = V('Mode'); if md ~= 'koyu' then md = 'acik' end
  local th = V('Theme'); if th == '' then th = 'pembe' end
  return th, st, md
end
function writeTheme(th, st, md)
  local p = PALETTES[st .. '/' .. md .. '/' .. th]
  if not p then return false end
  -- Rainmeter's own bang, not io.open: it writes on every Windows user name
  local inc = V('@') .. 'Tema.inc'
  for k, v in pairs(p) do SKIN:Bang('!WriteKeyValue', 'Variables', k, v, inc) end
  return true
end
local function applyTheme(th, st, md)
  local f = io.open(themePath(), 'w')
  if f then f:write(th .. '|' .. st .. '|' .. md .. '\n'); f:close() end
  -- renk/mod ana ekrandan degistiyse yenilemeden sonra yine ana ekran acilsin
  SKIN:Bang('!WriteKeyValue', 'Variables', 'StartView', view == 'set' and 'set' or 'add', V('@') .. 'Variables.inc')
  if writeTheme(th, st, md) then SKIN:Bang('!Refresh') end
end

function ToggleMode()
  local th, st, md = cur()
  applyTheme(th, st, md == 'koyu' and 'acik' or 'koyu')
end

function SetTheme(i)
  local th, st, md = cur()
  if not THEMES[i] or THEMES[i] == th then return end
  applyTheme(THEMES[i], st, md)
end

function SetStyle(v)
  local th, st, md = cur()
  if v ~= st then applyTheme(th, v, md) end
end

function SetMode(v)
  local th, st, md = cur()
  if v ~= md then applyTheme(th, st, v) end
end

function Initialize()
  -- after a reinstall the skin comes back pink: put the saved colour back
  local f = io.open(themePath(), 'r')
  if f then
    local want = (f:read('*l') or ''):gsub('^\239\187\191', ''):gsub('%s', '')
    f:close()
    local th, st, md = want:match('^(%a+)|?(%a*)|?(%a*)$')
    local cth, cst, cmd = cur()
    th = th or cth
    st = (st == 'sade') and 'sade' or 'pastel'
    md = (md == 'koyu') and 'koyu' or 'acik'
    if PALETTES[st .. '/' .. md .. '/' .. th] and (th ~= cth or st ~= cst or md ~= cmd) and writeTheme(th, st, md) then
      SKIN:Bang('!Refresh')
      return
    end
  end
  math.randomseed(os.time() + math.floor(os.clock() * 100000))
  if V('Key') == '' then
    local cs = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    local k = ''
    for _ = 1, 24 do
      local n = math.random(1, #cs)
      k = k .. cs:sub(n, n)
    end
    SKIN:Bang('!WriteKeyValue', 'Variables', 'Key', k, V('@') .. 'Variables.inc')
    set('Key', k)
  end
  local t = os.date('*t')
  sy, sm, sd = t.year, t.month, t.day
  vy, vm = t.year, t.month
  local sv = V('StartView')
  if sv == 'set' or sv == 'add' then
    SKIN:Bang('!WriteKeyValue', 'Variables', 'StartView', '', V('@') .. 'Variables.inc')
    Show(sv)
  else
    Show('mini')
  end
end

local sizeChecked = false
function Update()
  if not sizeChecked then
    sizeChecked = true
    if SizeCheck() then return 0 end
  end
  local now = os.time()
  local t = os.date('*t', now)
  if t.day ~= lastDay then
    lastDay = t.day
    set('MiniDay', tostring(t.day))
    set('MiniMon', L('MI' .. t.month))
    Draw()
  end
  if addedAt and now - addedAt > 6 then
    addedAt = nil
    Draw()
  end
  if armed and now - armedAt > 6 then
    armed = nil
    if status == L('DelHint') then status = '' end
    Draw()
  end
  if busy and retryAt and now >= retryAt then
    retryAt = nil
    busyAt = now
    fetch('MeasureSend', lastUrl.MeasureSend)
  end
  if busy and now - busyAt > (apple() and 50 or 30) then
    busy = false
    if not apple() then SKIN:Bang('!DisableMeasure', 'MeasureSend') end
    status = LP('NoAnswer')
    Draw()
  end
  if not busy and linked() and now - lastList > 600 then RefreshList() end
  return 0
end

-- ---------- views ----------
function Show(v)
  -- acik pencere diger widget simgelerinin ustunde dursun (kapatma dugmesi altta kalmasin), kapaninca normale donsun
  if (v == 'mini') ~= (view == 'mini') or not zSet then
    SKIN:Bang('!ZPos', v == 'mini' and '0' or '1')
    zSet = true
  end
  view = v
  pickOpen = false
  local vis = {mini = {}, add = {Panel = 1, Add = 1}, set = {Panel = 1, Set = 1}}
  for _, g in ipairs({'Panel', 'Add', 'Set'}) do
    SKIN:Bang(vis[v][g] and '!ShowMeterGroup' or '!HideMeterGroup', g)
  end
  set('PanelH', v == 'set' and '754' or '670')
  if V('IconHide') == '1' then SKIN:Bang('!HideMeter', 'MeterHeadIcon') end
  if v == 'set' then
    status = ''
    SKIN:Bang('!HideMeterGroup', apple() and 'SetG' or 'SetA')
  end
  Draw()
end

function Toggle()
  if view == 'mini' then Show('add') else Show('mini') end
end

local function dayLabel(y, m, d)
  local t = os.date('*t')
  local diff = math.floor((noon(y, m, d) - noon(t.year, t.month, t.day)) / 86400 + 0.5)
  if diff == 0 then return L('Today') end
  if diff == 1 then return L('Tomorrow') end
  local w = os.date('*t', noon(y, m, d)).wday
  return fmt('ShortFmt', {d = d, m = L('MS' .. m), w = L('DS' .. w)})
end

function Draw()
  if not sy then return end
  local t = os.date('*t')
  local on = linked()
  -- title
  if title ~= '' then set('TitleShow', title); set('TitleCol', V('Ink'))
  else set('TitleShow', L('Placeholder')); set('TitleCol', V('Mute')) end
  set('Title', title)
  -- categories
  for i, c in ipairs(CATS) do
    if i == cat then
      set('Ch' .. i .. 'F', V('Cat' .. i .. 'Col')); set('Ch' .. i .. 'T', V('OnAcc')); set('Ch' .. i .. 'D', V('OnAcc'))
    else
      set('Ch' .. i .. 'F', V('Card')); set('Ch' .. i .. 'T', V('Ink')); set('Ch' .. i .. 'D', V('Cat' .. i .. 'Col'))
    end
  end
  -- which categories fall on which day: events remembered here plus the upcoming list from Google
  dayCats = {}
  local function addCat(dd, k)
    local ci = catOf(k) or 5
    if k == 'dogum' then dd = '*' .. dd:sub(5) end  -- birthdays come back every year
    dayCats[dd] = dayCats[dd] or {}
    table.insert(dayCats[dd], ci)
  end
  local fromList = {}
  for _, it in ipairs(items) do addCat(it.d, it.k); fromList[it.d .. '|' .. it.t] = true end
  for _, e in ipairs(loadSaved()) do
    if not fromList[e.d .. '|' .. e.t] then addCat(e.d, e.k) end
  end
  -- month grid (Monday first)
  set('MonLbl', L('M' .. vm) .. ' ' .. vy)
  local first = os.date('*t', noon(vy, vm, 1)).wday
  local off = (first + 5) % 7
  local dim = os.date('*t', os.time{year = vy, month = vm + 1, day = 0, hour = 12}).day
  local today = noon(t.year, t.month, t.day)
  for i = 1, 42 do
    local d = i - off
    if d >= 1 and d <= dim then
      local isSel = (vy == sy and vm == sm and d == sd)
      local isToday = (vy == t.year and vm == t.month and d == t.day)
      set('D' .. i .. 'T', tostring(d))
      set('D' .. i .. 'A', isSel and '255' or '1')
      set('D' .. i .. 'R', (isToday and not isSel) and '255' or '0')
      if isSel then set('D' .. i .. 'C', V('OnAcc'))
      elseif isToday then set('D' .. i .. 'C', V('Red'))
      elseif noon(vy, vm, d) < today then set('D' .. i .. 'C', V('Mute'))
      else set('D' .. i .. 'C', V('Ink')) end
    else
      set('D' .. i .. 'T', ''); set('D' .. i .. 'A', '1'); set('D' .. i .. 'R', '0'); set('D' .. i .. 'C', V('Ink'))
    end
    -- dots: the colours of the categories of that day's events (at most 3)
    local cols = {}
    if d >= 1 and d <= dim then
      local key = string.format('%04d-%02d-%02d', vy, vm, d)
      local seen = {}
      for _, lst in ipairs({dayCats['*' .. key:sub(5)] or {}, dayCats[key] or {}}) do
        for _, e in ipairs(lst) do
          if not seen[e] and #cols < 3 then seen[e] = true; cols[#cols + 1] = e end
        end
      end
    end
    for k = 1, 3 do
      local ci = cols[k]
      set('D' .. i .. 'P' .. k, ci and (V('Cat' .. ci .. 'Col') .. ',255') or '0,0,0,0')
      set('D' .. i .. 'S' .. k, ci and '255' or '0')
      set('D' .. i .. 'X' .. k, tostring(12 + (k - (#cols + 1) / 2) * 6))
    end
  end
  -- time
  local c = CATS[cat]
  if c.k == 'dogum' then
    set('TimeShow', L('AllDay')); set('AllF', V('Pink')); set('RepInfo', L('RepYear'))
  elseif timeStr ~= '' then
    set('TimeShow', timeStr); set('AllF', V('Card')); set('RepInfo', L('OneHour'))
  else
    set('TimeShow', L('AddTime')); set('AllF', V('Pink')); set('RepInfo', '')
  end
  -- time picker
  if c.k == 'dogum' then pickOpen = false end
  local ph, pm = timeStr:match('^(%d+):(%d+)$')
  ph, pm = tonumber(ph), tonumber(pm)
  for h = 0, 23 do
    local on = (h == ph)
    set('PH' .. h .. 'B', on and V('Pink2') or '0,0,0,1'); set('PH' .. h .. 'C', on and V('OnAcc') or V('Ink'))
  end
  for j = 0, 11 do
    local on = (pm == 5 * j)
    set('PM' .. j .. 'B', on and V('Pink2') or '0,0,0,1'); set('PM' .. j .. 'C', on and V('OnAcc') or V('Ink'))
  end
  SKIN:Bang((pickOpen and view == 'add') and '!ShowMeterGroup' or '!HideMeterGroup', 'Pick')
  local w = os.date('*t', noon(sy, sm, sd)).wday
  local when = fmt('DateFmt', {d = sd, M = L('M' .. sm), W = L('D' .. w)})
  if c.k ~= 'dogum' and timeStr ~= '' then when = when .. ' · ' .. timeStr end
  set('Summary', when .. ' · ' .. L('Cat' .. cat))
  local lbl = on and L('AddBtn') or LP('OpenGoogle')
  if busy and sendKind == 'ekle' then lbl = L('Adding') elseif addedAt then lbl = L('AddedBtn') end
  set('AddLbl', lbl)
  set('Status', status)
  set('StatusCol', status:find('✓', 1, true) and V('Berry') or V('Red'))
  -- upcoming: Google's list plus what was added here for today or later
  -- (Google only lists events that have not started yet, so today's earlier events would vanish)
  local badge = 0
  local todayS = os.date('%Y-%m-%d')
  rows = {}
  local have = {}
  for _, it in ipairs(items) do rows[#rows + 1] = it; have[it.d .. '|' .. it.t] = true end
  for _, e in ipairs(loadSaved()) do
    if e.d >= todayS and not have[e.d .. '|' .. e.t] then
      rows[#rows + 1] = {d = e.d, tm = e.tm or '', k = e.k, t = e.t, id = ''}
    end
  end
  table.sort(rows, function(a, b)
    if a.d ~= b.d then return a.d < b.d end
    return (a.tm == '' and '' or a.tm) < (b.tm == '' and '' or b.tm)
  end)
  -- the list moved under an armed row: disarm, so 'Delete?' never sits on another event
  if armed and (not rows[armed] or rows[armed].id ~= armedId) then armed = nil end
  for i = 1, 4 do
    local it = rows[i]
    if it then
      local y, m, d = it.d:match('(%d+)-(%d+)-(%d+)')
      local lbl = dayLabel(tonumber(y), tonumber(m), tonumber(d))
      if it.tm ~= '' then lbl = lbl .. ' ' .. it.tm end
      set('L' .. i .. 'D', lbl)
      set('L' .. i .. 'T', it.t)
      local ci = catOf(it.k)
      set('L' .. i .. 'C', ci and V('Cat' .. ci .. 'Col') or V('Pink2'))
      set('L' .. i .. 'A', '255')
      if it.id ~= '' then set('L' .. i .. 'X', armed == i and L('DelArm') or '×') else set('L' .. i .. 'X', '') end
    else
      set('L' .. i .. 'D', ''); set('L' .. i .. 'T', ''); set('L' .. i .. 'A', '0'); set('L' .. i .. 'C', V('Pink2')); set('L' .. i .. 'X', '')
    end
  end
  for _, it in ipairs(rows) do if it.d == todayS then badge = badge + 1 end end
  local info = ''
  if not on then
    info = LP('InfoNoURL')
  elseif conn == 'ok' and #rows == 0 then
    info = L('InfoEmpty')
  elseif conn == nil then
    info = L('InfoLoading')
  elseif conn ~= 'ok' then
    info = LP('InfoErr')
  end
  set('ListInfo', info)
  set('Badge', badge > 0 and tostring(badge) or '')
  set('BadgeA', badge > 0 and '255' or '0')
  -- settings
  local ci, cc = '', V('Mute')
  if not on then
    ci = LP('ConnNone')
    if apple() and V('AppleID') ~= '' then ci = fmt('ConnIdA', {t = V('AppleID')}) end
  elseif conn == 'ok' then
    ci = LP('ConnOk'); cc = V('Berry')
    if apple() and V('AppleAd') ~= '' then ci = ci .. ' (' .. V('AppleAd') .. ')' end
  elseif conn == 'pw' then ci = L('ErrApplePw'); cc = V('Red')
  elseif conn == 'key' then ci = L('ConnKey'); cc = V('Red')
  elseif conn == 'gone' then ci = L('ConnGone'); cc = V('Red')
  elseif conn == 'err' then ci = LP('ConnErr'); cc = V('Red')
  elseif conn == 'net' then ci = L('ConnNet'); cc = V('Red')
  else ci = L('ConnTry') end
  set('ConnInfo', ci); set('ConnCol', cc)
  for i, th in ipairs(THEMES) do set('Sw' .. i .. 'A', th == V('Theme') and '255' or '0') end
  SizeLabels()
  set('ModeIco', V('Mode') == 'koyu' and '\226\152\128' or '\226\152\190')
  set('BobTxt', V('Bob') == '1' and L('On') or L('Off'))
  -- Google / Apple switch
  local a = apple()
  set('PGF', a and V('PillF') or V('Pink2')); set('PGT', a and V('HeadInk') or V('OnAcc'))
  set('PAF', a and V('Pink2') or V('PillF')); set('PAT', a and V('OnAcc') or V('HeadInk'))
  local sade, koyu = V('Style') == 'sade', V('Mode') == 'koyu'
  set('StPF', sade and V('Soft') or V('Pink2')); set('StPT', sade and V('Berry') or V('OnAcc'))
  set('StSF', sade and V('Pink2') or V('Soft')); set('StST', sade and V('OnAcc') or V('Berry'))
  set('MdAF', koyu and V('Soft') or V('Pink2')); set('MdAT', koyu and V('Berry') or V('OnAcc'))
  set('MdKF', koyu and V('Pink2') or V('Soft')); set('MdKT', koyu and V('OnAcc') or V('Berry'))
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end

-- ---------- form ----------
-- the typing box closed without Enter: what was typed is not kept, say so
function TitleGone()
  if os.time() - lastSetTitle <= 1 then return end
  status = L('NoEnter')
  Draw()
end

function SetTitle()
  lastSetTitle = os.time()
  title = (trim(V('NewTitle')):gsub('[\r\n]', ' '))
  status = ''
  addedAt = nil
  if pendingAdd and title ~= '' then
    pendingAdd = false
    Add()
    return
  end
  Draw()
end

function SetCat(i)
  if CATS[i] then cat = i end
  Draw()
end

function Pick(i)
  local off = (os.date('*t', noon(vy, vm, 1)).wday + 5) % 7
  local dim = os.date('*t', os.time{year = vy, month = vm + 1, day = 0, hour = 12}).day
  local d = i - off
  if d >= 1 and d <= dim then sy, sm, sd = vy, vm, d end
  Draw()
end

function Month(dir)
  vm = vm + dir
  if vm < 1 then vm = 12; vy = vy - 1 elseif vm > 12 then vm = 1; vy = vy + 1 end
  Draw()
end

function Today()
  local t = os.date('*t')
  sy, sm, sd = t.year, t.month, t.day
  vy, vm = t.year, t.month
  Draw()
end

-- the time is picked from an hour list and a minute list
function TogglePicker()
  pickOpen = not pickOpen
  status = ''
  if pickOpen then
    if CATS[cat].k == 'dogum' then cat = 2 end
    if timeStr == '' then timeStr = '12:00' end
  end
  Draw()
end

function PickHour(h)
  local m = timeStr:match(':(%d+)$') or '00'
  timeStr = string.format('%02d:%s', h, m)
  Draw()
end

function PickMin(m)
  local h = timeStr:match('^(%d+):') or '12'
  timeStr = string.format('%s:%02d', h, m)
  pickOpen = false
  Draw()
end

function AllDay()
  pickOpen = false
  timeStr = ''
  Draw()
end

local function openTemplate(c, t)
  local dates
  if t == '' then
    local n = os.date('*t', noon(sy, sm, sd) + 86400)
    dates = string.format('%04d%02d%02d/%04d%02d%02d', sy, sm, sd, n.year, n.month, n.day)
  else
    local h, m = t:match('(%d+):(%d+)')
    local st = os.time{year = sy, month = sm, day = sd, hour = tonumber(h), min = tonumber(m)}
    dates = os.date('%Y%m%dT%H%M00', st) .. '/' .. os.date('%Y%m%dT%H%M00', st + 3600)
  end
  local u = 'https://calendar.google.com/calendar/render?action=TEMPLATE&text=' .. enc(c.isaret .. ' ' .. title) .. '&dates=' .. dates
  if c.k == 'dogum' then u = u .. '&recur=' .. enc('RRULE:FREQ=YEARLY') end
  SKIN:Bang('["' .. u .. '"]')
  status = L('Opened')
  remember(string.format('%04d-%02d-%02d', sy, sm, sd), c.k, title, t)
  title = ''
  Draw()
end

function Add()
  if busy then return end
  if title == '' then
    pendingAdd = true
    status = L('NeedTitle')
    Draw()
    return
  end
  pendingAdd = false
  local c = CATS[cat]
  local t = (c.k == 'dogum') and '' or timeStr
  if apple() and not linked() then
    Show('set')
    status = L('NeedApple')
    Draw()
    return
  end
  local url = V('ScriptURL')
  if url == '' and not apple() then openTemplate(c, t); return end
  local nonce = tostring(os.time()) .. tostring(math.random(100000, 999999))
  -- title goes plain (older Google code) and as hex; 'kat' because Google reserves the parameter name 'c'
  local hex = hexOf(title)
  local full = url .. '?k=' .. enc(V('Key')) .. '&is=ekle&t=' .. enc(title) .. '&th=' .. hex .. '&kat=' .. c.k ..
    '&d=' .. string.format('%04d-%02d-%02d', sy, sm, sd) .. '&s=' .. t:gsub(':', '') .. '&u=' .. nonce
  lastAdd = {d = string.format('%04d-%02d-%02d', sy, sm, sd), k = c.k, t = title, tm = t}
  sendKind = 'ekle'
  busy = true
  busyAt = os.time()
  sendTries = 0
  retryAt = nil
  status = ''
  Draw()
  if apple() then
    runApple('MeasureASend', 'ekle', ' -Baslik ' .. hex .. ' -Tarih ' .. lastAdd.d .. ' -Kat ' .. c.k ..
      (t ~= '' and (' -Saat ' .. t:gsub(':', '')) or '') .. ' -Uid ' .. nonce)
    return
  end
  fetch('MeasureSend', full)
end

function SendDone(m)
  if not busy then return end
  m = m or 'MeasureSend'
  if (m == 'MeasureASend') ~= (sendKind == 'baglan' or sendKind == 'kaldir' or apple()) then return end
  local r = trim(SKIN:GetMeasure(m):GetStringValue())
  logReply(sendKind, m, r)
  local ok = r:find('^TAMAM') or r:find('^SILINDI')
  if not ok then
    -- Google sometimes answers with a passing error page: ask again (the script adds an event only once)
    if retryAt then return end
    if r:find('<') and sendTries < 3 then
      sendTries = sendTries + 1
      retryAt = os.time() + 2
      return
    end
  end
  busy = false
  retryAt = nil
  if m == 'MeasureSend' then SKIN:Bang('!DisableMeasure', 'MeasureSend') end
  if sendKind == 'baglan' then
    if r:find('^TAMAM') then
      local ad = unhex(trim(r:sub(6)))
      local inc = V('@') .. 'Variables.inc'
      SKIN:Bang('!WriteKeyValue', 'Variables', 'AppleBagli', '1', inc)
      SKIN:Bang('!WriteKeyValue', 'Variables', 'AppleAd', ad, inc)
      set('AppleBagli', '1'); set('AppleAd', ad)
      status = L('ConnTested')
      conn = nil
      testing = true
      listTries = 0
      RefreshList()
    else
      status = L('AppleFail') .. explain(r)
      conn = r:find('^PAROLA') and 'pw' or nil
    end
    Draw()
    return
  end
  if sendKind == 'kaldir' then
    status = L('Unlinked')
    Draw()
    return
  end
  if sendKind == 'sil' then
    if r:find('^SILINDI') then
      status = LP('Deleted')
      if delItem then forget(delItem.d, delItem.t) end
      RefreshList()
    elseif r:find('^LISTE') then
      status = L('DelOld')
    else
      status = L('DelFail') .. explain(r)
    end
  elseif r:find('^TAMAM') then
    local short, n = '', 0
    for ch in title:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
      n = n + 1
      if n > 26 then short = short .. '…'; break end
      short = short .. ch
    end
    status = fmt(apple() and 'AddedA' or 'Added', {t = short})
    remember(lastAdd.d, lastAdd.k, lastAdd.t, lastAdd.tm)
    addedAt = os.time()
    title = ''
    RefreshList()
  else
    status = L('AddFail') .. explain(r)
  end
  Draw()
end

-- delete from the Upcoming list: first tap arms, second tap deletes
function Del(i)
  local it = rows[i]
  if busy or not it or not it.id or it.id == '' then return end
  if armed ~= i or armedId ~= it.id or os.time() - armedAt > 6 then
    armed = i
    armedId = it.id
    armedAt = os.time()
    status = L('DelHint')
    Draw()
    return
  end
  armed = nil
  delItem = it
  sendKind = 'sil'
  busy = true
  busyAt = os.time()
  sendTries = 0
  retryAt = nil
  status = L('Deleting')
  Draw()
  if apple() then runApple('MeasureASend', 'sil', ' -Href ' .. hexOf(it.id)); return end
  fetch('MeasureSend', V('ScriptURL') .. '?k=' .. enc(V('Key')) .. '&is=sil&ih=' .. hexOf(it.id) ..
    '&u=' .. os.time() .. math.random(100000, 999999))
end

function SendFail()
  if not busy then return end
  busy = false
  SKIN:Bang('!DisableMeasure', 'MeasureSend')
  logReply('ekle: baglanti hatasi', 'MeasureSend', '')
  status = L('NoNet')
  Draw()
end

function ListDone(m)
  m = m or 'MeasureList'
  if (m == 'MeasureAList') ~= apple() then return end  -- an answer from the calendar that is no longer chosen
  local r = trim(SKIN:GetMeasure(m):GetStringValue():gsub('\r', ''))
  if r:sub(1, 5) == 'LISTE' then
    local hx = r:sub(1, 6) == 'LISTEH'
    items = {}
    for line in r:gmatch('[^\n]+') do
      local f = {}
      for x in (line .. '|'):gmatch('([^|]*)|') do f[#f + 1] = x end
      if f[1] and f[1]:match('^%d+%-%d+%-%d+$') and f[4] then
        if hx then f[4] = unhex(f[4]); f[5] = unhex(f[5]) end
        items[#items + 1] = {d = f[1], tm = f[2], k = f[3], t = f[4], id = f[5] or ''}
      end
    end
    conn = 'ok'
    listTries = 0
    local g = io.open(V('SETTINGSPATH') .. V('Sk') .. '-gunluk.txt', 'a')
    if g then g:write(os.date('%Y-%m-%d %H:%M:%S') .. ' liste: ' .. #items .. ' etkinlik\n'); g:close() end
    if testing then status = L('ConnTested') end
  elseif r:find('^ANAHTAR') then conn = 'key'
  elseif r:find('^PAROLA') then conn = 'pw'
  elseif r:find('^AG') then conn = 'net'
  elseif r:find('^BAGLI_DEGIL') then conn = 'err'
  elseif r:find('<') and listTries < 2 then
    listTries = listTries + 1
    lastList = os.time() - 595
    logReply('liste', 'MeasureList', r)
    return
  elseif r:find('Bulunamad') or r:find('Not Found') or r:find('not found') then conn = 'gone'
  else conn = 'err' end
  if conn ~= 'ok' then logReply('liste', m, r) end
  testing = false
  Draw()
end

function ListFail()
  if V('ScriptURL') == '' then return end
  conn = 'net'
  testing = false
  Draw()
end

-- ---------- settings ----------
-- when Lua cannot reach the files (a user name Windows' code page has no letters for),
-- open the code as it is and put the key on the clipboard to paste over ANAHTAR_BURAYA
local function openCodeByHand()
  SKIN:Bang('!SetClip', V('Key'))
  SKIN:Bang('["notepad.exe" "' .. V('@') .. 'GoogleKodu.txt"]')
  status = L('CodeKey')
  Draw()
end
function OpenCode()
  local f = io.open(V('@') .. 'GoogleKodu.txt', 'rb')
  if not f then openCodeByHand(); return end
  local s = f:read('*a')
  f:close()
  s = s:gsub('ANAHTAR_BURAYA', V('Key'))
  local p = V('SETTINGSPATH') .. V('Sk') .. '-GoogleKodu.txt'
  local o = io.open(p, 'wb')
  if not o then openCodeByHand(); return end
  o:write(s)
  o:close()
  SKIN:Bang('["notepad.exe" "' .. p .. '"]')
end

function OpenScript()
  SKIN:Bang('["https://script.google.com/create"]')
end

function SaveURL()
  local u = trim(V('NewURL'))
  if u ~= '' and not u:match('^https://script%.google%.com/.+/exec$') then
    status = L('BadURL')
    Draw()
    return
  end
  SKIN:Bang('!WriteKeyValue', 'Variables', 'ScriptURL', u, V('@') .. 'Variables.inc')
  set('ScriptURL', u)
  conn = nil
  listTries = 0
  items = {}
  status = ''
  if u ~= '' then testing = true; RefreshList() end
  Draw()
end

function Test()
  if not linked() then status = LP('NeedURL'); Draw(); return end
  conn = nil
  testing = true
  listTries = 0
  RefreshList()
  Draw()
end

function Unlink()
  if apple() then
    if busy then return end
    local inc = V('@') .. 'Variables.inc'
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AppleBagli', '', inc)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AppleAd', '', inc)
    set('AppleBagli', ''); set('AppleAd', '')
    conn = nil; items = {}
    sendKind = 'kaldir'; busy = true; busyAt = os.time()
    status = L('Unlinked')
    Draw()
    runApple('MeasureASend', 'kaldir')
    return
  end
  set('NewURL', '')
  SaveURL()
  status = L('Unlinked')
  Draw()
end

function ToggleLang()
  local l = V('Lang') == 'en' and 'tr' or 'en'
  SKIN:Bang('!WriteKeyValue', 'Variables', 'Lang', l, V('@') .. 'Variables.inc')
  SKIN:Bang('!WriteKeyValue', 'Variables', 'StartView', 'set', V('@') .. 'Variables.inc')
  SKIN:Bang('!Refresh')
end

function ToggleBob()
  local b = V('Bob') == '1' and '0' or '1'
  SKIN:Bang('!WriteKeyValue', 'Variables', 'Bob', b, V('@') .. 'Variables.inc')
  set('Bob', b)
  Draw()
end

-- ---------- Apple (iCloud) ----------
function SetProvider(p)
  if busy or (p ~= 'google' and p ~= 'apple') or V('Saglayici') == p then return end
  SKIN:Bang('!WriteKeyValue', 'Variables', 'Saglayici', p, V('@') .. 'Variables.inc')
  set('Saglayici', p)
  conn = nil
  items = {}
  listTries = 0
  Show('set')
  RefreshList()
end

function OpenApple()
  SKIN:Bang('["https://account.apple.com/account/manage"]')
end

function SaveAppleID()
  local id = trim(V('NewAppleID'))
  if id ~= '' and not id:find('^[^%s@]+@[^%s@]+%.[^%s@]+$') then
    status = L('BadAppleID')
    Draw()
    return
  end
  SKIN:Bang('!WriteKeyValue', 'Variables', 'AppleID', id, V('@') .. 'Variables.inc')
  set('AppleID', id)
  status = id ~= '' and L('AppleIDOk') or ''
  Draw()
end

function SaveApplePw()
  local pw = (V('NewApplePw'):gsub('%s', ''))
  set('NewApplePw', '')
  if pw == '' or busy then return end
  if V('AppleID') == '' then status = L('NeedAppleID'); Draw(); return end
  sendKind = 'baglan'
  busy = true
  busyAt = os.time()
  status = L('AppleTrying')
  conn = nil
  Draw()
  runApple('MeasureASend', 'baglan', ' -Id ' .. hexOf(V('AppleID')) .. ' -Parola ' .. hexOf(pw))
end

-- ---------- boyut (%100 / %125 / %150) ----------
-- Her boyut ayri bir .ini dosyasi (Ad.ini, Ad-125.ini, Ad-150.ini): her sey o boyutta cizildigi icin bulanmaz.
local function sizeKey()
  local s = SKIN:GetVariable('Size') or ''
  if s ~= '125' and s ~= '150' then s = '100' end
  return s
end
local function sizeFile(s)
  local base = (SKIN:GetVariable('CURRENTFILE') or ''):gsub('%-1[25][05]%.ini$', ''):gsub('%.ini$', '')
  return base .. (s == '100' and '' or '-' .. s) .. '.ini'
end
function SetSize(s, back)
  if s ~= '100' and s ~= '125' and s ~= '150' then return end
  SKIN:Bang('!WriteKeyValue', 'Variables', 'Size', s, SKIN:GetVariable('@') .. 'Variables.inc')
  if s == (SKIN:GetVariable('MySize') or '100') then return end
  if back then SKIN:Bang('!WriteKeyValue', 'Variables', 'StartView', back, SKIN:GetVariable('@') .. 'Variables.inc') end
  SKIN:Bang('!ActivateConfig', SKIN:GetVariable('CURRENTCONFIG'), sizeFile(s))
end
-- guncellemeden sonra Rainmeter %100 dosyasini acar: kayitli boyuta geri don
-- ilk kurulumda boyutu Windows ekran olcegine gore sec (sonra Ayarlar > Boyut'tan degisir)
local function autoSize()
  local d = SKIN:GetMeasure('MeasureSzDpi')
  local a = SKIN:GetMeasure('MeasureSzAware')
  if not d or not a then return '100' end
  SKIN:Bang('!UpdateMeasure', 'MeasureSzDpi')
  SKIN:Bang('!UpdateMeasure', 'MeasureSzAware')
  -- Rainmeter keskin modda degilse Windows zaten buyutuyor: %100 kalsin
  if not (a:GetStringValue() or ''):upper():find('HIGHDPIAWARE', 1, true) then return '100' end
  local dpi = tonumber(d:GetStringValue()) or d:GetValue() or 96
  if dpi >= 138 then return '150' elseif dpi >= 114 then return '125' end
  return '100'
end
function SizeCheck()
  if (SKIN:GetVariable('Size') or '') == '' then
    local s = autoSize()
    SKIN:Bang('!SetVariable', 'Size', s)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'Size', s, SKIN:GetVariable('@') .. 'Variables.inc')
  end
  if sizeKey() ~= (SKIN:GetVariable('MySize') or '100') then
    SKIN:Bang('!ActivateConfig', SKIN:GetVariable('CURRENTCONFIG'), sizeFile(sizeKey()))
    return true
  end
  FixInputs()
  return false
end
-- keskin modda (yuksek DPI) Windows yazi kutusunun harflerini bir kez daha buyutuyor; boyut tam sayi olmali, kesirliyse yazi hic gorunmuyor
function FixInputs()
  local list = SKIN:GetVariable('InFonts') or ''
  if list == '' then return end
  local a = SKIN:GetMeasure('MeasureSzAware')
  local d = SKIN:GetMeasure('MeasureSzDpi')
  if not a or not d then return end
  SKIN:Bang('!UpdateMeasure', 'MeasureSzDpi')
  SKIN:Bang('!UpdateMeasure', 'MeasureSzAware')
  if not (a:GetStringValue() or ''):upper():find('HIGHDPIAWARE', 1, true) then return end
  local f = (tonumber(d:GetStringValue()) or d:GetValue() or 96) / 96
  if f <= 1.01 then return end
  for name, fs in list:gmatch('([^:|]+):([0-9.]+)') do
    SKIN:Bang('!SetOption', name, 'FontSize', tostring(math.max(6, math.floor(tonumber(fs) / f + 0.5))))
    SKIN:Bang('!UpdateMeasure', name)
  end
end
function SizeLabels()
  local k = sizeKey()
  for _, s in ipairs({'100', '125', '150'}) do
    SKIN:Bang('!SetVariable', 'Sz' .. s, (k == s and '\226\156\147 ' or '') .. '%' .. s)
  end
end
-- Lua'nin dogrudan piksel verdigi yerler icin olcek
function ZZ() return tonumber(SKIN:GetVariable('Z')) or 1 end
