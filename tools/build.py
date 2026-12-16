# Google Takvim'e bagli masaustu takvim widget'ini (Rainmeter skin) uretir.
# Paket hicbir kisisel bilgi icermez: Google baglantisi ve anahtar,
# kurulumdan sonra yalnizca kullanicinin bilgisayarinda (Variables.inc) durur.
import os, shutil, zipfile, struct, io
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = os.environ.get('FONTS', '/mnt/project-files/masaustu-ortak/web/fonts')
out = '/tmp/tk/out'
shutil.rmtree(out, ignore_errors=True)
NAME = os.environ.get('NAME', 'Takvim Defteri')
import sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dil import inc, STR
import tema
from rozet import rozet
from PIL import ImageFont
SK = NAME.replace(' ', '')
base = f'{out}/{SK}'
R = '@Resources'
os.makedirs(f'{base}/{R}/Images'); os.makedirs(f'{base}/{R}/Fonts')
for f in os.listdir(FONTS):
    shutil.copy(f'{FONTS}/{f}', f'{base}/{R}/Fonts/{f}')

def w16(path, text):
    open(path, 'w', encoding='utf-16', newline='').write(text.replace('\r\n', '\n').replace('\n', '\r\n'))

w16(f'{base}/{R}/Variables.inc',
    "[Variables]\n; Google bağlantın ve anahtarın burada durur (kimseyle paylaşma)\nScriptURL=\nKey=\nBob=1\nLang=tr\nStartView=\n; boyut: 100, 125 ya da 150\nSize=\n"
    # Apple (iCloud): hangi takvim, Apple Kimliği ve bağlı mı. Parola burada değil, Windows'un şifrelediği ayrı bir dosyada durur
    "Saglayici=google\nAppleID=\nAppleBagli=\nAppleAd=\n"
    # ç/ğ/ş gibi harfli Windows kullanıcı adlarında Lua dosya açamazsa kayıtlar burada durur, güncellemede korunur
    + ''.join(f'KV_{SK}_{k}_txt=\n' for k in ('etkinlikler', 'tema')))
lua = open(f'{HERE}/Takvim.lua', encoding='utf-8').read()
assert '-- @PALETTES@' in lua
w16(f'{base}/{R}/Takvim.lua', lua.replace('-- @PALETTES@', tema.lua_table()))
shutil.copy(f'{HERE}/GoogleKodu.txt', f'{base}/{R}/GoogleKodu.txt')
ps = open(f'{HERE}/Apple.ps1', encoding='utf-8').read()
assert ps.isascii(), 'Apple.ps1 yalnizca ASCII olmali (Windows PowerShell 5.1 BOMsuz dosyayi ANSI okur)'
open(f'{base}/{R}/Apple.ps1', 'w', encoding='ascii', newline='').write(ps.replace('\r\n', '\n').replace('\n', '\r\n'))
# language files, with chip sizes that fit each language
_fp = f'{FONTS}/Nunito-ExtraBold.ttf'
for lang, li in (('tr', 0), ('en', 1)):
    names = [STR[f'Cat{i}'][li] for i in range(1, 6)]
    size = 8.5
    while True:
        f = ImageFont.truetype(_fp, round(size * 1.333))
        ws = [int(f.getlength(n)) + 30 for n in names]
        if sum(ws) + 16 <= 372 or size <= 7: break
        size -= 0.5
    extra = (372 - 16 - sum(ws)) // 5
    ws = [w + extra for w in ws]
    xs, x = [], 14
    for w in ws: xs.append(x); x += w + 4
    chips = f'T_ChFont={size}\n' + ''.join(f'T_ChW{i}={w}\nT_ChX{i}={xx}\n' for i, (w, xx) in enumerate(zip(ws, xs), 1))
    w16(f'{base}/{R}/Dil-{lang}.inc', inc(lang) + chips)

THEMES = tema.TONES
w16(f'{base}/{R}/Tema.inc', '[Variables]\n' + ''.join(f'{k}={v}\n' for k, v in tema.tema_vars('pastel', 'acik', 'pembe').items()))

# ---------- cute calendar icon ----------
def rgb(s): return tuple(int(x) for x in s.split(','))
def icon(style, mode, theme, size=(56, 60)):
    p = tema.pal(style, mode, theme)
    sade = style == 'sade'
    card = rgb(p['Card'])
    rr = 11  # her tasarimda ayni yuvarlaklik
    S = 8
    W, H = 56 * S, 60 * S
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    sh = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle((5 * S, 12 * S, 53 * S, 59 * S), rr * S, fill=(rgb(p['Berry']) if mode == 'acik' else (0, 0, 0)) + (70 if mode == 'acik' else 130,))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(2.2 * S)))
    d = ImageDraw.Draw(im)
    body = (4 * S, 9 * S, 52 * S, 57 * S)
    d.rounded_rectangle(body, rr * S, fill=card + (255,), outline=rgb(p['Pink2']), width=int(2 * S))
    # header band
    band = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(band)
    bd.rounded_rectangle(body, rr * S, fill=rgb(p['Pink2']) + (255,))
    mask = Image.new('L', (W, H), 0)
    ImageDraw.Draw(mask).rectangle((0, 0, W, 24 * S), fill=255)
    im.paste(band, (0, 0), Image.composite(band, Image.new('RGBA', (W, H)), mask).split()[3])
    d = ImageDraw.Draw(im)
    # rings
    for cx in (17, 39):
        d.rounded_rectangle(((cx - 3) * S, 3 * S, (cx + 3) * S, 15 * S), 3 * S, fill=rgb(p['Berry']))
        d.rounded_rectangle(((cx - 1.6) * S, 4.5 * S, (cx - 0.2) * S, 11 * S), 1 * S, fill=card + (150,))
    if sade:
        return im.resize(size, Image.LANCZOS)
    # blush cheeks
    for cx in (12, 44):
        d.ellipse(((cx - 4) * S, 45 * S, (cx + 4) * S, 50 * S), fill=rgb(p['Pink']) + (255,))
    # tiny heart, bottom centre
    hx, hy, r = 28 * S, 51.5 * S, 1.6 * S
    d.ellipse((hx - 2 * r, hy - r, hx, hy + r), fill=rgb(p['Pink2']))
    d.ellipse((hx, hy - r, hx + 2 * r, hy + r), fill=rgb(p['Pink2']))
    d.polygon([(hx - 2 * r + 0.3 * S, hy + 0.3 * r), (hx + 2 * r - 0.3 * S, hy + 0.3 * r), (hx, hy + 2.6 * r)], fill=rgb(p['Pink2']))
    # sparkle top right
    sx, sy = 50 * S, 6 * S
    d.polygon([(sx, sy - 4 * S), (sx + 1 * S, sy - 1 * S), (sx + 4 * S, sy), (sx + 1 * S, sy + 1 * S), (sx, sy + 4 * S),
               (sx - 1 * S, sy + 1 * S), (sx - 4 * S, sy), (sx - 1 * S, sy - 1 * S)], fill=(255, 214, 102, 255))
    return im.resize(size, Image.LANCZOS)

# her boyut (%100 / %125 / %150) icin resimler kendi klasorunde, tam o boyutta cizilir (bkz. boyut.py)
import boyut
for key, z in boyut.SIZES:
    d = f'{base}/{R}/Images' + ('' if key == '100' else key)
    os.makedirs(d, exist_ok=True)
    px = lambda n: boyut.rpx(n, z)
    for st in tema.STYLES:
        for md in tema.MODES:
            for th in THEMES:
                icon(st, md, th, (px(56), px(60))).save(f'{d}/takvim{tema.img_sfx(st, md, th)}.png')
                # baslik simgesi tam 28x30: Rainmeter buyuk resmi kucultunce bulaniklasir
                icon(st, md, th, (px(28), px(30))).save(f'{d}/takvim-k{tema.img_sfx(st, md, th)}.png')
                if st == 'sade':  # baslik rozeti (Grafit)
                    bas = Image.new('RGBA', (px(28), px(30)), (0, 0, 0, 0))
                    bas.alpha_composite(rozet('takvim', tema.TONE['sade', md][th][0], px(28)), (0, px(1)))
                    bas.save(f'{d}/bas{tema.img_sfx(st, md, th)}.png')

# ---------- ini ----------
S = []
def sec(name, **kv):
    S.append(f'[{name}]\n' + '\n'.join(f'{k}={v}' for k, v in kv.items()) + '\n')

OY = 70  # panel starts below the mini calendar

def pill(name, group, x, y, w, text, action, fill='#PillF#', hover='#PillH#', color='#HeadInk#', h=28, size=9, stroke='#BodyS#'):
    sec(name + 'Bg', Meter='Shape', X=x, Y=y + OY, Shape=f'Rectangle 0.5,0.5,{w},{h},(Min(#PillR#,{h // 2})) | Fill Color {fill} | Stroke Color {stroke} | StrokeWidth 1',
        MouseOverAction=f'[!SetOption {name}Bg Shape "Rectangle 0.5,0.5,{w},{h},(Min(#PillR#,{h // 2})) | Fill Color {hover} | Stroke Color {stroke} | StrokeWidth 1"][!UpdateMeter {name}Bg][!Redraw]',
        # #*Var*# keeps a changing fill (the Google / Apple switch) as a variable after the mouse leaves
        MouseLeaveAction=f'[!SetOption {name}Bg Shape "Rectangle 0.5,0.5,{w},{h},(Min(#PillR#,{h // 2})) | Fill Color {fill} | Stroke Color {stroke} | StrokeWidth 1"][!UpdateMeter {name}Bg][!Redraw]'.replace('#PGF#', '#*PGF*#').replace('#PAF#', '#*PAF*#'),
        LeftMouseUpAction=action, DynamicVariables=1, Group=group, Hidden=1)
    sec(name, Meter='String', MeterStyle='StyTxt', X=x + w // 2, Y=y + OY + h // 2, StringAlign='CenterCenter', FontWeight='#W8#', FontSize=size,
        FontColor=color, Text=text, Group=group)

def txt(name, group, x, y, text, **kv):
    sec(name, Meter='String', MeterStyle='StyTxt', X=x, Y=y + OY, Text=text, Group=group, **kv)

def script(label, x, y, text, group, size=15, color='#HeadCol#'):
    sec(label, Meter='String', MeterStyle='StyScript', X=x, Y=y + OY, FontSize=f'({size}*#HScale#)', FontColor=color, Text=text, Group=group)

def act(f): return f'[!CommandMeasure MeasureScript "{f}"]'

CATS = [('Doğum günü', 92, '236,150,143'), ('Buluşma', 76, '176,104,196'), ('Okul', 56, '84,178,232'),
        ('Randevu', 74, '96,196,150'), ('Diğer', 58, '242,196,72')]

head = f"""[Rainmeter]
Update=100
AccurateText=1
DynamicWindowSize=1

[Metadata]
Name={NAME}
Information=Masaüstünde minik bir takvim. Tıkla, yaz, kategori seç: etkinlik Google ya da Apple Takvim'ine eklenir.
Version=1.0

[Variables]
Sk={SK}
Lang=tr
@Include=#@#Variables.inc
@Include2=#@#Tema.inc
@Include3=#@#Dil-#Lang#.inc
MiniDay=
MiniMon=
Badge=
BadgeA=0
PanelH=640
Title=
TitleShow=
TitleCol=160,113,134
NewTitle=
StatusCol=194,24,91
NewURL=
NewAppleID=
NewApplePw=
PGF=229,143,177
PGT=255,255,255
PAF=255,255,255,140
PAT=58,16,39
MonLbl=
TimeShow=saat seç
AllF=247,198,217
RepInfo=
Summary=
AddLbl=Takvime ekle
Status=
PH0C=90,42,62
PH0B=0,0,0,1
PH1C=90,42,62
PH1B=0,0,0,1
PH2C=90,42,62
PH2B=0,0,0,1
PH3C=90,42,62
PH3B=0,0,0,1
PH4C=90,42,62
PH4B=0,0,0,1
PH5C=90,42,62
PH5B=0,0,0,1
PH6C=90,42,62
PH6B=0,0,0,1
PH7C=90,42,62
PH7B=0,0,0,1
PH8C=90,42,62
PH8B=0,0,0,1
PH9C=90,42,62
PH9B=0,0,0,1
PH10C=90,42,62
PH10B=0,0,0,1
PH11C=90,42,62
PH11B=0,0,0,1
PH12C=90,42,62
PH12B=0,0,0,1
PH13C=90,42,62
PH13B=0,0,0,1
PH14C=90,42,62
PH14B=0,0,0,1
PH15C=90,42,62
PH15B=0,0,0,1
PH16C=90,42,62
PH16B=0,0,0,1
PH17C=90,42,62
PH17B=0,0,0,1
PH18C=90,42,62
PH18B=0,0,0,1
PH19C=90,42,62
PH19B=0,0,0,1
PH20C=90,42,62
PH20B=0,0,0,1
PH21C=90,42,62
PH21B=0,0,0,1
PH22C=90,42,62
PH22B=0,0,0,1
PH23C=90,42,62
PH23B=0,0,0,1
PM0C=90,42,62
PM0B=0,0,0,1
PM1C=90,42,62
PM1B=0,0,0,1
PM2C=90,42,62
PM2B=0,0,0,1
PM3C=90,42,62
PM3B=0,0,0,1
PM4C=90,42,62
PM4B=0,0,0,1
PM5C=90,42,62
PM5B=0,0,0,1
PM6C=90,42,62
PM6B=0,0,0,1
PM7C=90,42,62
PM7B=0,0,0,1
PM8C=90,42,62
PM8B=0,0,0,1
PM9C=90,42,62
PM9B=0,0,0,1
PM10C=90,42,62
PM10B=0,0,0,1
PM11C=90,42,62
PM11B=0,0,0,1
D1X1=12
D1P1=0,0,0,0
D1S1=0
D1X2=12
D1P2=0,0,0,0
D1S2=0
D1X3=12
D1P3=0,0,0,0
D1S3=0
D2X1=12
D2P1=0,0,0,0
D2S1=0
D2X2=12
D2P2=0,0,0,0
D2S2=0
D2X3=12
D2P3=0,0,0,0
D2S3=0
D3X1=12
D3P1=0,0,0,0
D3S1=0
D3X2=12
D3P2=0,0,0,0
D3S2=0
D3X3=12
D3P3=0,0,0,0
D3S3=0
D4X1=12
D4P1=0,0,0,0
D4S1=0
D4X2=12
D4P2=0,0,0,0
D4S2=0
D4X3=12
D4P3=0,0,0,0
D4S3=0
D5X1=12
D5P1=0,0,0,0
D5S1=0
D5X2=12
D5P2=0,0,0,0
D5S2=0
D5X3=12
D5P3=0,0,0,0
D5S3=0
D6X1=12
D6P1=0,0,0,0
D6S1=0
D6X2=12
D6P2=0,0,0,0
D6S2=0
D6X3=12
D6P3=0,0,0,0
D6S3=0
D7X1=12
D7P1=0,0,0,0
D7S1=0
D7X2=12
D7P2=0,0,0,0
D7S2=0
D7X3=12
D7P3=0,0,0,0
D7S3=0
D8X1=12
D8P1=0,0,0,0
D8S1=0
D8X2=12
D8P2=0,0,0,0
D8S2=0
D8X3=12
D8P3=0,0,0,0
D8S3=0
D9X1=12
D9P1=0,0,0,0
D9S1=0
D9X2=12
D9P2=0,0,0,0
D9S2=0
D9X3=12
D9P3=0,0,0,0
D9S3=0
D10X1=12
D10P1=0,0,0,0
D10S1=0
D10X2=12
D10P2=0,0,0,0
D10S2=0
D10X3=12
D10P3=0,0,0,0
D10S3=0
D11X1=12
D11P1=0,0,0,0
D11S1=0
D11X2=12
D11P2=0,0,0,0
D11S2=0
D11X3=12
D11P3=0,0,0,0
D11S3=0
D12X1=12
D12P1=0,0,0,0
D12S1=0
D12X2=12
D12P2=0,0,0,0
D12S2=0
D12X3=12
D12P3=0,0,0,0
D12S3=0
D13X1=12
D13P1=0,0,0,0
D13S1=0
D13X2=12
D13P2=0,0,0,0
D13S2=0
D13X3=12
D13P3=0,0,0,0
D13S3=0
D14X1=12
D14P1=0,0,0,0
D14S1=0
D14X2=12
D14P2=0,0,0,0
D14S2=0
D14X3=12
D14P3=0,0,0,0
D14S3=0
D15X1=12
D15P1=0,0,0,0
D15S1=0
D15X2=12
D15P2=0,0,0,0
D15S2=0
D15X3=12
D15P3=0,0,0,0
D15S3=0
D16X1=12
D16P1=0,0,0,0
D16S1=0
D16X2=12
D16P2=0,0,0,0
D16S2=0
D16X3=12
D16P3=0,0,0,0
D16S3=0
D17X1=12
D17P1=0,0,0,0
D17S1=0
D17X2=12
D17P2=0,0,0,0
D17S2=0
D17X3=12
D17P3=0,0,0,0
D17S3=0
D18X1=12
D18P1=0,0,0,0
D18S1=0
D18X2=12
D18P2=0,0,0,0
D18S2=0
D18X3=12
D18P3=0,0,0,0
D18S3=0
D19X1=12
D19P1=0,0,0,0
D19S1=0
D19X2=12
D19P2=0,0,0,0
D19S2=0
D19X3=12
D19P3=0,0,0,0
D19S3=0
D20X1=12
D20P1=0,0,0,0
D20S1=0
D20X2=12
D20P2=0,0,0,0
D20S2=0
D20X3=12
D20P3=0,0,0,0
D20S3=0
D21X1=12
D21P1=0,0,0,0
D21S1=0
D21X2=12
D21P2=0,0,0,0
D21S2=0
D21X3=12
D21P3=0,0,0,0
D21S3=0
D22X1=12
D22P1=0,0,0,0
D22S1=0
D22X2=12
D22P2=0,0,0,0
D22S2=0
D22X3=12
D22P3=0,0,0,0
D22S3=0
D23X1=12
D23P1=0,0,0,0
D23S1=0
D23X2=12
D23P2=0,0,0,0
D23S2=0
D23X3=12
D23P3=0,0,0,0
D23S3=0
D24X1=12
D24P1=0,0,0,0
D24S1=0
D24X2=12
D24P2=0,0,0,0
D24S2=0
D24X3=12
D24P3=0,0,0,0
D24S3=0
D25X1=12
D25P1=0,0,0,0
D25S1=0
D25X2=12
D25P2=0,0,0,0
D25S2=0
D25X3=12
D25P3=0,0,0,0
D25S3=0
D26X1=12
D26P1=0,0,0,0
D26S1=0
D26X2=12
D26P2=0,0,0,0
D26S2=0
D26X3=12
D26P3=0,0,0,0
D26S3=0
D27X1=12
D27P1=0,0,0,0
D27S1=0
D27X2=12
D27P2=0,0,0,0
D27S2=0
D27X3=12
D27P3=0,0,0,0
D27S3=0
D28X1=12
D28P1=0,0,0,0
D28S1=0
D28X2=12
D28P2=0,0,0,0
D28S2=0
D28X3=12
D28P3=0,0,0,0
D28S3=0
D29X1=12
D29P1=0,0,0,0
D29S1=0
D29X2=12
D29P2=0,0,0,0
D29S2=0
D29X3=12
D29P3=0,0,0,0
D29S3=0
D30X1=12
D30P1=0,0,0,0
D30S1=0
D30X2=12
D30P2=0,0,0,0
D30S2=0
D30X3=12
D30P3=0,0,0,0
D30S3=0
D31X1=12
D31P1=0,0,0,0
D31S1=0
D31X2=12
D31P2=0,0,0,0
D31S2=0
D31X3=12
D31P3=0,0,0,0
D31S3=0
D32X1=12
D32P1=0,0,0,0
D32S1=0
D32X2=12
D32P2=0,0,0,0
D32S2=0
D32X3=12
D32P3=0,0,0,0
D32S3=0
D33X1=12
D33P1=0,0,0,0
D33S1=0
D33X2=12
D33P2=0,0,0,0
D33S2=0
D33X3=12
D33P3=0,0,0,0
D33S3=0
D34X1=12
D34P1=0,0,0,0
D34S1=0
D34X2=12
D34P2=0,0,0,0
D34S2=0
D34X3=12
D34P3=0,0,0,0
D34S3=0
D35X1=12
D35P1=0,0,0,0
D35S1=0
D35X2=12
D35P2=0,0,0,0
D35S2=0
D35X3=12
D35P3=0,0,0,0
D35S3=0
D36X1=12
D36P1=0,0,0,0
D36S1=0
D36X2=12
D36P2=0,0,0,0
D36S2=0
D36X3=12
D36P3=0,0,0,0
D36S3=0
D37X1=12
D37P1=0,0,0,0
D37S1=0
D37X2=12
D37P2=0,0,0,0
D37S2=0
D37X3=12
D37P3=0,0,0,0
D37S3=0
D38X1=12
D38P1=0,0,0,0
D38S1=0
D38X2=12
D38P2=0,0,0,0
D38S2=0
D38X3=12
D38P3=0,0,0,0
D38S3=0
D39X1=12
D39P1=0,0,0,0
D39S1=0
D39X2=12
D39P2=0,0,0,0
D39S2=0
D39X3=12
D39P3=0,0,0,0
D39S3=0
D40X1=12
D40P1=0,0,0,0
D40S1=0
D40X2=12
D40P2=0,0,0,0
D40S2=0
D40X3=12
D40P3=0,0,0,0
D40S3=0
D41X1=12
D41P1=0,0,0,0
D41S1=0
D41X2=12
D41P2=0,0,0,0
D41S2=0
D41X3=12
D41P3=0,0,0,0
D41S3=0
D42X1=12
D42P1=0,0,0,0
D42S1=0
D42X2=12
D42P2=0,0,0,0
D42S2=0
D42X3=12
D42P3=0,0,0,0
D42S3=0
ListInfo=
ConnInfo=
ConnCol=160,113,134
BobTxt=Açık
"""
for i, (n, w, col) in enumerate(CATS, 1):
    head += f'Ch{i}F=255,255,255\nCh{i}T=90,42,62\nCh{i}D={col}\n'
for i in range(1, 43):
    head += f'D{i}T=\nD{i}C=90,42,62\nD{i}A=1\nD{i}R=0\n'
for i in range(1, 5):
    head += f'L{i}D=\nL{i}T=\nL{i}C=229,143,177\nL{i}A=0\nL{i}X=\n'
for i in range(1, 6):
    head += f'Sw{i}A=0\n'
head += 'ModeIco=☾\n'
S.append(head)

sec('MeasureScript', Measure='Script', ScriptFile='#@#Takvim.lua', UpdateDivider=10)
sec('MeasureBob', Measure='Calc', Formula='(MeasureBob+1)%40')
web = dict(Measure='WebParser', URL='', RegExp='(?s)^(.*)$', StringIndex=1, CodePage=65001, ForceReload=1, Disabled=1)
sec('MeasureSend', UpdateRate=36000, FinishAction=act('SendDone()'), OnConnectErrorAction=act('SendFail()'),
    OnRegExpErrorAction=act('SendFail()'), **web)
sec('MeasureList', UpdateRate=36000, FinishAction=act('ListDone()'), OnConnectErrorAction=act('ListFail()'),
    OnRegExpErrorAction=act('ListFail()'), **web)
# Apple (iCloud): Apple.ps1 runs hidden in PowerShell, which every Windows has
ps = dict(Measure='Plugin', Plugin='RunCommand', Program='powershell.exe', Parameter='', State='Hide', OutputType='ANSI',
          Timeout=45000, DynamicVariables=1)
sec('MeasureASend', FinishAction=act("SendDone('MeasureASend')"), **ps)
sec('MeasureAList', FinishAction=act("ListDone('MeasureAList')"), **ps)
inp = dict(Measure='Plugin', Plugin='InputText', FontFace='#FontBody#', FontSize=10, FontColor='#Ink#', SolidColor='#Card#',
           FocusDismiss=1, DynamicVariables=1)
# note: FocusDismiss must stay 1. While an InputText box is open the whole skin stops reacting, so a box that
# stays open would freeze every other button of the widget
sec('MeasureTitle', X=30, Y=OY + 104, W=340, H=24, DefaultValue='#Title#', SolidColor='#Soft#',
    Command1='[!SetVariable NewTitle """$UserInput$"""]' + act('SetTitle()'), OnDismissAction=act('TitleGone()'), **{k: v for k, v in inp.items() if k != 'SolidColor'})
sec('MeasureURL', X=20, Y=OY + 362, W=360, H=24, DefaultValue='',
    Command1='[!SetVariable NewURL """$UserInput$"""]' + act('SaveURL()'), **{**inp, 'FontSize': 9})
sec('MeasureAppleID', X=20, Y=OY + 362, W=360, H=24, DefaultValue='#AppleID#',
    Command1='[!SetVariable NewAppleID """$UserInput$"""]' + act('SaveAppleID()'), **{**inp, 'FontSize': 9})
sec('MeasureApplePw', X=20, Y=OY + 362, W=360, H=24, DefaultValue='', Password=1,
    Command1='[!SetVariable NewApplePw """$UserInput$"""]' + act('SaveApplePw()'), **{**inp, 'FontSize': 9})

sec('StyTxt', FontFace='#FontBody#', FontWeight='#W7#', FontSize=10, FontColor='#Ink#', AntiAlias=1, DynamicVariables=1, Hidden=1)
sec('StyScript', FontFace='#FontHead#', FontWeight=600, StringStyle='#HeadStyle#', FontSize=15, FontColor='#Berry#', AntiAlias=1,
    DynamicVariables=1, Hidden=1)

# ---------- mini calendar ----------
# tam piksele yuvarla: yarim piksellik kayma resmi bulaniklastirir
bob = '(Round(3*#Bob#*Sin([MeasureBob]*PI/20)))'
sec('MeterMini', Meter='Image', ImageName='#@#Images\\takvim#ImgSfx#.png', X=338, Y=f'(2+{bob})', W=56, H=60, AntiAlias=1,
    DynamicVariables=1, Group='Mini', ToolTipText=f'{NAME}: #T_Tooltip#', LeftMouseUpAction=act('Toggle()'))
sec('MeterMiniMon', Meter='String', MeterStyle='StyTxt', X=366, Y=f'(10+{bob})', StringAlign='Center', FontWeight='#W9#', FontSize=6.5,
    FontColor='#OnAcc#', Text='#MiniMon#', Hidden=0, Group='Mini', ToolTipText=f'{NAME}: #T_Tooltip#', LeftMouseUpAction=act('Toggle()'))
sec('MeterMiniDay', Meter='String', MeterStyle='StyTxt', X=366, Y=f'(39+{bob})', StringAlign='CenterCenter', FontWeight='#W9#', FontSize=15,
    FontColor='#HeadInk#', Text='#MiniDay#', Hidden=0, Group='Mini', ToolTipText=f'{NAME}: #T_Tooltip#', LeftMouseUpAction=act('Toggle()'))
sec('MeterBadgeBg', Meter='Shape', X=380, Y=0, Shape='Ellipse 10,10,9 | Fill Color #Red#,#BadgeA# | Stroke Color #Card#,#BadgeA# | StrokeWidth 2',
    DynamicVariables=1, Group='Mini', ToolTipText=f'{NAME}: #T_Tooltip#', LeftMouseUpAction=act('Toggle()'))
sec('MeterBadge', Meter='String', MeterStyle='StyTxt', X=390, Y=2, StringAlign='Center', FontWeight='#W9#', FontSize=8, FontColor='255,255,255',
    Text='#Badge#', Hidden=0, Group='Mini', ToolTipText=f'{NAME}: #T_Tooltip#', LeftMouseUpAction=act('Toggle()'))

# ---------- panel frame ----------
shp = {'Shape': f'Rectangle 1.5,{OY + 1.5},397,(#PanelH#-3),#PanelR# | Fill Color #Paper# | Stroke Color #Frame# | StrokeWidth #FrameW#',
       'Shape2': f'Rectangle 2,{OY + 2},396,58,#HeadR# | Fill Color #HeadBg# | StrokeWidth 0',
       'Shape3': f'Rectangle 2,{OY + 30},396,30 | Fill Color #HeadBg# | StrokeWidth 0',
       # sade: dalgali kenar yerine ince cizgi
       'Shape4': f'Line 2,{OY + 60},398,{OY + 60} | Stroke Color #HeadLine#,(255-#ScA#) | StrokeWidth 1'}
for n in range(29):
    shp[f'Shape{n + 5}'] = f'Ellipse {7 + n * 14},{OY + 60},7,6 | Fill Color #Pink#,#ScA# | StrokeWidth 0'
sec('MeterBg', Meter='Shape', X=0, Y=0, DynamicVariables=1, Group='Panel', Hidden=1, **shp)
sec('MeterHeadIcon', Meter='Image', ImageName='#@#Images\\#HeadImg#.png', X=14, Y=OY + 13, W=28, H=30, AntiAlias=1,
    DynamicVariables=1, Group='Panel', Hidden=1)
sec('MeterTitle', Meter='String', MeterStyle='StyScript', X='#TitleX#', Y=OY + 31, StringAlign='LeftCenter', FontSize='(19*#HScale#)', FontColor='#HeadFg#', Text='#T_Title#', Group='Panel')
# baslik dugmeleri: yazi yerine yuvarlak simgeler (koyu/acik mod, ayarlar, kucult)
def icobtn(nm, x, text, action, tip, size=11):
    sh = 'Ellipse 14,14,13.5 | Fill Color {f} | Stroke Color #PillS# | StrokeWidth 1'
    sec(nm + 'Bg', Meter='Shape', X=x, Y=OY + 16, Shape=sh.format(f='#PillF#'),
        MouseOverAction=f'[!SetOption {nm}Bg Shape "{sh.format(f="#PillH#")}"][!UpdateMeter {nm}Bg][!Redraw]',
        MouseLeaveAction=f'[!SetOption {nm}Bg Shape "{sh.format(f="#PillF#")}"][!UpdateMeter {nm}Bg][!Redraw]',
        LeftMouseUpAction=action, ToolTipText=tip, DynamicVariables=1, Group='Panel', Hidden=1)
    sec(nm, Meter='String', MeterStyle='StyTxt', X=x + 14, Y=OY + 30, StringAlign='CenterCenter', FontFace='Segoe UI Symbol', FontWeight=400,
        FontSize=size, FontColor='#HeadFg#', Text=text, ToolTipText=tip, LeftMouseUpAction=action, Group='Panel')
icobtn('BtnMode', 288, '#ModeIco#', act('ToggleMode()'), '#T_ModeTip#')
icobtn('BtnSet', 322, '\u2699', act("Show('set')"), '#T_Settings#', size=12)
icobtn('BtnClose', 356, '\u2013', act("Show('mini')"), '#T_Minimize#')

# ---------- ADD ----------
G = 'Add'
script('MeterQ', 16, 72, '#T_Q#', G)
sec('MeterTitleBg', Meter='Shape', X=14, Y=OY + 100, Shape='Rectangle 0,0,372,32,#BoxR# | Fill Color #Soft# | Stroke Color #Frame# | StrokeWidth 1.5',
    DynamicVariables=1, Group=G, Hidden=1, LeftMouseUpAction='[!CommandMeasure MeasureTitle "ExecuteBatch 1"]')
txt('MeterTitleTxt', G, 30, 116, '#TitleShow#', W=340, ClipString=1, StringAlign='LeftCenter', FontSize=9.5, FontColor='#TitleCol#')
for i, (n, w, col) in enumerate(CATS, 1):
    sec(f'MeterCh{i}', Meter='Shape', X=f'#T_ChX{i}#', Y=OY + 142,
        Shape=f'Rectangle 0,0,#T_ChW{i}#,28,#PillR# | Fill Color #Ch{i}F# | Stroke Color #Cat{i}Col# | StrokeWidth 1.5',
        Shape2=f'Ellipse 12,14,4 | Fill Color #Ch{i}D# | StrokeWidth 0',
        DynamicVariables=1, Group=G, Hidden=1, LeftMouseUpAction=act(f'SetCat({i})'))
    txt(f'MeterCh{i}T', G, f'(#T_ChX{i}#+21)', 156, f'#T_Cat{i}#', StringAlign='LeftCenter', FontSize='#T_ChFont#', FontWeight='#W8#', FontColor=f'#Ch{i}T#')
# month grid
sec('MeterCalBg', Meter='Shape', X=14, Y=OY + 180, Shape='Rectangle 0,0,372,212,#CardR# | Fill Color #Soft# | StrokeWidth 0',
    DynamicVariables=1, Group=G, Hidden=1)
script('MeterMon', 28, 184, '#MonLbl#', G, size=15)
pill('BtnToday', G, 246, 186, 58, '#T_TodayBtn#', act('Today()'), fill='#Card#', hover='#Pink#', color='#Berry#', h=24, size=8)
for nm, xx, dd, tt in [('MeterMPrev', 322, -1, '‹'), ('MeterMNext', 354, 1, '›')]:
    sec(nm, Meter='String', MeterStyle='StyTxt', X=xx, Y=OY + 182, W=24, StringAlign='Left', FontSize=16, FontWeight='#W9#', FontColor='#Berry#',
        Text=tt, SolidColor='0,0,0,1', LeftMouseUpAction=act(f'Month({dd})'), Group=G)
for i in range(7):
    txt(f'MeterWd{i}', G, 44 + 52 * i, 218, f'#T_G{i + 1}#', StringAlign='Center', FontSize=8, FontWeight='#W8#', FontColor='#Mute#')
for i in range(1, 43):
    r, c = divmod(i - 1, 7)
    cx, cy = 44 + 52 * c, 248 + 24 * r
    sec(f'MeterD{i}Bg', Meter='Shape', X=cx - 13, Y=OY + cy - 12,
        Shape=f'Rectangle 2,1,22,22,(Min(#TickR#,11)) | Fill Color #Pink2#,#D{i}A# | Stroke Color #Red#,#D{i}R# | StrokeWidth 1.5',
        DynamicVariables=1, Group=G, Hidden=1, LeftMouseUpAction=act(f'Pick({i})'))
    txt(f'MeterD{i}', G, cx, cy, f'#D{i}T#', StringAlign='CenterCenter', FontSize=9, FontWeight='#W8#', FontColor=f'#D{i}C#')
    # coloured dots under the day number: one per category of the events on that day
    sec(f'MeterD{i}Dot', Meter='Shape', X=cx - 12, Y=OY + cy + 6,
        **{(f'Shape{k}' if k > 1 else 'Shape'): f'Ellipse (#D{i}X{k}#),3,2.6 | Fill Color #D{i}P{k}# | Stroke Color #Card#,#D{i}S{k}# | StrokeWidth 1' for k in (1, 2, 3)},
        DynamicVariables=1, Group=G, Hidden=1)
# time
txt('MeterSaat', G, 20, 416, '#T_Time#', StringAlign='LeftCenter', FontSize=9.5, FontWeight='#W8#', FontColor='#Berry#')
sec('MeterTimeBg', Meter='Shape', X=64, Y=OY + 402, Shape='Rectangle 0,0,112,28,#PillR# | Fill Color #Soft# | Stroke Color #Frame# | StrokeWidth 1.5',
    DynamicVariables=1, Group=G, Hidden=1, LeftMouseUpAction=act('TogglePicker()'))
txt('MeterTimeTxt', G, 106, 416, '#TimeShow#', StringAlign='CenterCenter', FontSize=9, FontWeight='#W8#', FontColor='#Ink#')
# little clock at the right of the time box
sec('MeterClock', Meter='Shape', X=150, Y=OY + 409,
    Shape='Ellipse 7,7,6 | Fill Color 0,0,0,0 | Stroke Color #Berry# | StrokeWidth 1.5',
    Shape2='Line 7,7,7,3.5 | Stroke Color #Berry# | StrokeWidth 1.5',
    Shape3='Line 7,7,9.5,8.5 | Stroke Color #Berry# | StrokeWidth 1.5',
    DynamicVariables=1, Group=G, Hidden=1)
sec('MeterAllBg', Meter='Shape', X=184, Y=OY + 402, Shape='Rectangle 0,0,70,28,#PillR# | Fill Color #AllF# | Stroke Color #Frame# | StrokeWidth 1.5',
    DynamicVariables=1, Group=G, Hidden=1, LeftMouseUpAction=act('AllDay()'))
txt('MeterAllTxt', G, 219, 416, '#T_AllDay#', StringAlign='CenterCenter', FontSize=8.5, FontWeight='#W8#', FontColor='#Berry#')
txt('MeterRep', G, 264, 416, '#RepInfo#', StringAlign='LeftCenter', FontSize=8.5, FontColor='#Mute#')
txt('MeterSummary', G, 200, 446, '#Summary#', W=372, ClipString=1, StringAlign='CenterCenter', FontSize=9, FontWeight='#W8#', FontColor='#Berry#')
pill('BtnAdd', G, 14, 464, 372, '#AddLbl#', act('Add()'), fill='#Pink2#', hover='#Berry#', color='#OnAcc#', h=38, size=11)
# ---- time picker: an hour list and a minute list that drop up from the time box ----
PG = 'Pick'
sec('MeterPickBg', Meter='Shape', X=64, Y=OY + 176, Shape='Rectangle 0,0,180,222,#CardR# | Fill Color #Paper# | Stroke Color #Pink2# | StrokeWidth 1.5',
    Shape2='Line 122,8,122,214 | Stroke Color #Pink# | StrokeWidth 1', DynamicVariables=1, Group=PG, Hidden=1,
    LeftMouseUpAction='[]')
for h in range(24):
    col, row = divmod(h, 12)
    sec(f'MeterPH{h}', Meter='String', MeterStyle='StyTxt', X=70 + 52 * col + 24, Y=OY + 182 + 17.5 * row, W=48, H=17, StringAlign='Center',
        FontSize=9, FontWeight='#W8#', FontColor=f'#PH{h}C#', SolidColor=f'#PH{h}B#', Text=f'{h:02d}', Group=PG, Hidden=1,
        LeftMouseUpAction=act(f'PickHour({h})'))
for j in range(12):
    sec(f'MeterPM{j}', Meter='String', MeterStyle='StyTxt', X=190 + 24, Y=OY + 182 + 17.5 * j, W=48, H=17, StringAlign='Center',
        FontSize=9, FontWeight='#W8#', FontColor=f'#PM{j}C#', SolidColor=f'#PM{j}B#', Text=f'{5 * j:02d}', Group=PG, Hidden=1,
        LeftMouseUpAction=act(f'PickMin({5 * j})'))
txt('MeterStatus', G, 200, 516, '#Status#', W=372, ClipString=1, StringAlign='CenterCenter', FontSize=9.5, FontWeight='#W9#', FontColor='#StatusCol#')
# upcoming
script('MeterUpLbl', 16, 528, '#T_Upcoming#', G)
sec('MeterUpRef', Meter='String', MeterStyle='StyTxt', X=380, Y=OY + 538, StringAlign='Right', FontSize=8.5, FontWeight='#W8#',
    FontColor='#Berry#', Text='#T_Refresh#', SolidColor='0,0,0,1', LeftMouseUpAction=act('RefreshList()'), Group=G)
for i in range(1, 5):
    y = 568 + 18 * (i - 1)
    sec(f'MeterL{i}Dot', Meter='Shape', X=18, Y=OY + y - 5, Shape=f'Ellipse 5,5,4 | Fill Color #L{i}C#,#L{i}A# | StrokeWidth 0',
        DynamicVariables=1, Group=G, Hidden=1)
    txt(f'MeterL{i}D', G, 30, y, f'#L{i}D#', W=104, ClipString=1, StringAlign='LeftCenter', FontSize=8.5, FontWeight='#W8#', FontColor='#Mute#')
    txt(f'MeterL{i}T', G, 136, y, f'#L{i}T#', W=212, ClipString=1, StringAlign='LeftCenter', FontSize=9)
    sec(f'MeterL{i}X', Meter='String', MeterStyle='StyTxt', X=382, Y=OY + y, W=34, H=18, StringAlign='RightCenter', FontSize=9, FontWeight='#W9#',
        FontColor='#Red#', Text=f'#L{i}X#', SolidColor='0,0,0,1', ToolTipText='#T_DelTip#', LeftMouseUpAction=act(f'Del({i})'), Group=G)
txt('MeterListInfo', G, 20, 560, '#ListInfo#', W=360, H=40, ClipString=2, FontSize=8.5, FontColor='#Mute#')

# renk noktalari ana ekranin altinda: ayarlara girmeden renk degisir
for i in range(1, 6):
    sec(f'MeterHSw{i}', Meter='Shape', X=14 + (i - 1) * 24, Y=OY + 634, DynamicVariables=1, Group='Add', Hidden=1, ToolTipText=f'#DotN{i}#',
        Shape=f'Ellipse 10,10,9 | Fill Color 0,0,0,0 | Stroke Color #Ink#,#Sw{i}A# | StrokeWidth 1.5',
        Shape2=f'Ellipse 10,10,6.5 | Fill Color #Dot{i}# | StrokeWidth 0',
        LeftMouseUpAction=act(f'SetTheme({i})'))
# ---------- SETTINGS ----------
G = 'Set'
sec('MeterSBack', Meter='String', MeterStyle='StyTxt', X=20, Y=OY + 72, FontSize=9, FontWeight='#W8#', FontColor='#Berry#', Text='#T_Back#',
    SolidColor='0,0,0,1', LeftMouseUpAction=act("Show('add')"), Group=G)
# Google or Apple: the two pills switch which steps are shown (groups SetG / SetA)
pill('BtnPG', G, 232, 94, 74, 'Google', act("SetProvider('google')"), fill='#PGF#', hover='#Pink#', color='#PGT#', h=26, size=8.5)
pill('BtnPA', G, 312, 94, 74, 'Apple', act("SetProvider('apple')"), fill='#PAF#', hover='#Pink#', color='#PAT#', h=26, size=8.5)
for sfx, grp in (('', 'Set | SetG'), ('A', 'Set | SetA')):
    script(f'MeterSL1{sfx}', 20, 94, f'#T_Connect{sfx}#', grp)
    txt(f'MeterSInfo{sfx}', grp, 20, 122, f'#T_ConnectInfo{sfx}#',
        W=360, H=30, ClipString=2, FontSize=8.5, FontColor='#Mute#')
steps = [
    ('', '#T_Step1#', '#T_Btn1#', act('OpenCode()')),
    ('', '#T_Step2#', '#T_Btn2#', act('OpenScript()')),
    ('', '#T_Step3#', None, None),
    ('', '#T_Step4#', '#T_Btn4#', '[!CommandMeasure MeasureURL "ExecuteBatch 1"]'),
    ('A', '#T_Step1A#', '#T_Btn1A#', act('OpenApple()')),
    ('A', '#T_Step2A#', '#T_Btn2A#', '[!CommandMeasure MeasureAppleID "ExecuteBatch 1"]'),
    ('A', '#T_Step3A#', '#T_Btn3A#', '[!CommandMeasure MeasureApplePw "ExecuteBatch 1"]'),
]
num = {'': 0, 'A': 0}
for sfx, t, b, a in steps:
    num[sfx] += 1
    i = num[sfx]
    grp = 'Set | SetA' if sfx else 'Set | SetG'
    y = 160 + 48 * (i - 1)
    sec(f'MeterStep{i}{sfx}N', Meter='Shape', X=20, Y=OY + y, Shape='Rectangle 1,1,20,20,(#TickR#*10/13) | Fill Color #Soft# | Stroke Color #Frame# | StrokeWidth 1',
        DynamicVariables=1, Group=grp, Hidden=1)
    txt(f'MeterStep{i}{sfx}NT', grp, 31, y + 11, str(i), StringAlign='CenterCenter', FontSize=8.5, FontWeight='#W9#', FontColor='#HeadInk#')
    txt(f'MeterStep{i}{sfx}', grp, 48, y + 1, t, W=230 if b else 336, H=40, ClipString=2, FontSize=8.5)
    if b:
        pill(f'BtnStep{i}{sfx}', grp, 286, y - 2, 100, b, a, fill='#Pink2#', hover='#Berry#', color='#OnAcc#')
# Apple: a note in place of a 4th step
txt('MeterStep4ANote', 'Set | SetA', 20, 306, '#T_Step4A#', W=360, H=40, ClipString=2, FontSize=8.5, FontColor='#Mute#')
txt('MeterConn', G, 20, 356, '#ConnInfo#', W=360, H=34, ClipString=2, FontSize=8.5, FontWeight='#W8#', FontColor='#ConnCol#')
pill('BtnTest', G, 20, 396, 120, '#T_Test#', act('Test()'), fill='#Soft#', hover='#Pink#', color='#Berry#')
pill('BtnUnlink', G, 148, 396, 120, '#T_Unlink#', act('Unlink()'), fill='#Soft#', hover='#Pink#', color='#Berry#')
txt('MeterSStatus', G, 20, 432, '#Status#', W=360, H=32, ClipString=2, FontSize=8.5, FontWeight='#W8#', FontColor='#Red#')
script('MeterSL2', 20, 466, '#T_Look#', G)


def seg(name, y, label, opts):
    txt(name + 'L', G, 20, y + 14, label, StringAlign='LeftCenter', FontSize=9.5)
    x = 150
    for key, text, w, act_, f, t in opts:
        pill(name + key, G, x, y, w, text, act(act_), fill=f, hover=f, color=t)
        x += w + 6


seg('MeterSty', 498, '#T_Style#', [('P', '#T_Pastel#', 76, "SetStyle('pastel')", '#StPF#', '#StPT#'),
                                    ('S', '#T_Sade#', 76, "SetStyle('sade')", '#StSF#', '#StST#')])
seg('MeterMd', 536, '#T_Mode#', [('A', '#T_Light#', 76, "SetMode('acik')", '#MdAF#', '#MdAT#'),
                                  ('K', '#T_Dark#', 76, "SetMode('koyu')", '#MdKF#', '#MdKT#')])
txt('MeterSwL', G, 20, 588, '#T_Colour#', StringAlign='LeftCenter', FontSize=9.5)
for i in range(1, 6):
    sec(f'MeterSw{i}', Meter='Shape', X=146 + 36 * (i - 1), Y=OY + 574,
        Shape=f'Rectangle 3,3,22,22,#SwR# | Fill Color #Dot{i}# | StrokeWidth 0',
        Shape2=f'Rectangle 1,1,26,26,(#SwR#+2) | Fill Color 0,0,0,0 | Stroke Color #Ink#,#Sw{i}A# | StrokeWidth 1.5',
        DynamicVariables=1, Group=G, Hidden=1, ToolTipText=f'#DotN{i}#', LeftMouseUpAction=act(f'SetTheme({i})'))
txt('MeterBobL', G, 20, 628, '#T_Bob#', StringAlign='LeftCenter', FontSize=9.5)
pill('BtnBob', G, 150, 614, 70, '#BobTxt#', act('ToggleBob()'), fill='#Soft#', hover='#Pink#', color='#Berry#')
txt('MeterLangL', G, 20, 666, '#T_Language#', StringAlign='LeftCenter', FontSize=9.5)
pill('BtnLang', G, 150, 652, 90, '#T_LangName#', act('ToggleLang()'), fill='#Soft#', hover='#Pink#', color='#Berry#')
txt('MeterSizeL', G, 20, 704, '#T_Size#', StringAlign='LeftCenter', FontSize=9.5)
for k, x in (('100', 150), ('125', 226), ('150', 302)):
    pill(f'BtnSz{k}', G, x, 690, 70, f'#Sz{k}#', act(f"SetSize('{k}', 'set')"), fill='#Soft#', hover='#Pink#', color='#Berry#')
txt('MeterTip', G, 20, 730, '#T_Tip#', W=360, ClipString=1, FontSize=8, FontColor='#Mute#', FontFace='#FontMono#', StringCase='#Case#')

ini = '\n'.join(S)
for sfx, txt_ in boyut.variants(ini, crlf=False).items():
    w16(f'{base}/{SK}{sfx}.ini', txt_)

# ---------- package ----------
dest = os.environ.get('DEST', '/mnt/project-files/takvim')
rmskin_ini = (f'[rmskin]\nName={NAME}\nAuthor={NAME}\nVersion=1.0\nMinimumRainmeter=4.5.0\n'
              f'LoadType=Skin\nLoad={SK}\\{SK}.ini\nVariableFiles={SK}\\@Resources\\Variables.inc\n').replace('\n', '\r\n')
buf = io.BytesIO()
with zipfile.ZipFile(buf, 'w', zipfile.ZIP_DEFLATED) as z:
    z.writestr('RMSKIN.ini', rmskin_ini.encode('utf-16'))
    for root, _, files in os.walk(base):
        for f in sorted(files):
            p = os.path.join(root, f)
            z.write(p, 'Skins/' + os.path.relpath(p, out).replace(os.sep, '/'))
data = buf.getvalue()
open(f'{dest}/{SK}.rmskin', 'wb').write(data + struct.pack('<q', len(data)) + b'\x00RMSKIN\x00')
print('ok', len(data), len(S))
