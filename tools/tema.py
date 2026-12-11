# Takvim Defteri renkleri: tasarim (pastel / sade) x mod (acik / koyu) x renk.
# build.py bundan Tema.inc'i, Lua'daki PALETTES tablosunu ve simgeleri uretir.
TONES = ['pembe', 'mavi', 'yesil', 'sari', 'lila']
STYLES = ['pastel', 'sade']
MODES = ['acik', 'koyu']
KEYS = ['Ink', 'HeadInk', 'Pink', 'Pink2', 'Berry', 'Red', 'Mute', 'Line', 'Soft', 'Paper', 'Card', 'OnAcc']


def h(x): return ','.join(str(int(x[i:i + 2], 16)) for i in (0, 2, 4))


PASTEL_ACIK = {  # Windows surumunun bugune kadarki renkleri (degismedi)
    'pembe': dict(Ink='90,42,62', HeadInk='58,16,39', Pink='247,198,217', Pink2='229,143,177', Berry='185,85,127', Red='194,24,91', Mute='160,113,134', Line='246,220,231', Soft='255,241,246', Paper='255,250,252'),
    'mavi': dict(Ink='40,58,88', HeadInk='22,38,66', Pink='196,220,245', Pink2='140,182,228', Berry='74,120,178', Red='200,62,82', Mute='112,132,160', Line='220,232,246', Soft='239,246,255', Paper='250,252,255'),
    'yesil': dict(Ink='44,72,52', HeadInk='24,48,32', Pink='200,232,208', Pink2='142,198,158', Berry='74,140,96', Red='196,72,72', Mute='112,144,120', Line='222,240,226', Soft='240,250,242', Paper='250,254,251'),
    'sari': dict(Ink='84,66,28', HeadInk='60,44,10', Pink='250,230,170', Pink2='236,200,110', Berry='176,132,30', Red='200,72,48', Mute='150,130,90', Line='246,236,206', Soft='255,250,232', Paper='255,253,246'),
    'lila': dict(Ink='70,48,92', HeadInk='46,26,68', Pink='224,208,244', Pink2='184,156,224', Berry='128,92,180', Red='196,40,110', Mute='136,118,160', Line='236,228,248', Soft='247,242,255', Paper='252,250,255'),
}
BASE = {
    ('pastel', 'koyu'): dict(Ink='f5dce7', HeadInk='fff0f6', Red='ff7fae', Mute='bf91a6', Line='4a3340', Soft='3a2630', Paper='24171d', Card='2e1e25', OnAcc='2a1720'),
    ('sade', 'acik'): dict(Ink='2b3038', HeadInk='12161c', Red='b42318', Mute='7d8591', Line='e2e5e9', Soft='f1f3f5', Paper='f7f8fa', Card='ffffff', OnAcc='ffffff', Pink='eceef1'),
    ('sade', 'koyu'): dict(Ink='d9dde3', HeadInk='f2f4f7', Red='f97066', Mute='848c98', Line='363b43', Soft='2a2f36', Paper='1b1e23', Card='23272e', OnAcc='14171b', Pink='2a2e35'),
}
TONE = {  # (Pink, Pink2, Berry)
    ('pastel', 'koyu'): {'pembe': ('5a3445', 'e58fb1', 'f29bc0'), 'mavi': ('2f4766', '8cb6e4', '9cc2f0'), 'yesil': ('2f5240', '8ec69e', '96d3a8'),
                         'sari': ('5a4a22', 'ecc86e', 'f0cf72'), 'lila': ('47385f', 'b89ce0', 'c4a9ee')},
    # sade: grafit, petrol, haki, lacivert, kiremit
    ('sade', 'acik'): {'pembe': '3f4a5a', 'mavi': '2f6b66', 'yesil': '5f6440', 'sari': '2f4a6d', 'lila': '9a4f33'},
    ('sade', 'koyu'): {'pembe': 'a9b3c1', 'mavi': '7cc0b8', 'yesil': 'b8bd8e', 'sari': '8fb0dc', 'lila': 'e3987d'},
}
DOTS = {'pastel': ['229,143,177', '140,182,228', '142,198,158', '236,200,110', '184,156,224'],
        'sade': [h(x) for x in ('5b6573', '2f6b66', '6b7048', '2f4a6d', 'a45a3c')]}
NAMES = {'pastel': [('Pembe', 'Pink'), ('Mavi', 'Blue'), ('Yeşil', 'Green'), ('Sarı', 'Yellow'), ('Lila', 'Lilac')],
         'sade': [('Grafit', 'Graphite'), ('Petrol', 'Teal'), ('Haki', 'Olive'), ('Lacivert', 'Navy'), ('Kiremit', 'Terracotta')]}

STYLE_VARS = {
    'pastel': dict(FontHead='Cormorant Garamond', HeadStyle='Italic', HScale='1', FontBody='Nunito', W7='700', W8='800', W9='900',
                   FrameW='3', ScA='255', IconHide='0', TitleX='50', PanelR='20', HeadR='19', CardR='16', PillR='14', TabR='13', TabR2='11',
                   TickR='13', DotR='10.5', BarR='6', SwR='11', BigR='10', BoxR='15'),
    'sade': dict(FontHead='Inter', HeadStyle='Normal', HScale='0.8', FontBody='Inter', W7='500', W8='600', W9='600',
                 FrameW='1', ScA='0', IconHide='1', TitleX='18', PanelR='12', HeadR='11', CardR='10', PillR='6', TabR='6', TabR2='5',
                 TickR='7', DotR='5', BarR='3', SwR='4', BigR='5', BoxR='6'),
}


def pal(style, mode, tone):
    if (style, mode) == ('pastel', 'acik'):
        p = dict(PASTEL_ACIK[tone]); p.update(Card='255,255,255', OnAcc='255,255,255')
        return p
    p = {k: h(v) for k, v in BASE[style, mode].items()}
    t = TONE[style, mode][tone]
    if style == 'pastel':
        p.update(Pink=h(t[0]), Pink2=h(t[1]), Berry=h(t[2]))
    else:
        p.update(Pink2=h(t), Berry=h(t))
    return p


def img_sfx(style, mode, tone):
    if (style, mode) == ('pastel', 'acik'):
        return '' if tone == 'pembe' else '-' + tone
    return f'-{style}-{mode}-{tone}'


def tema_vars(style, mode, tone):
    v = dict(Theme=tone, Style=style, Mode=mode, ImgSfx=img_sfx(style, mode, tone))
    v.update(STYLE_VARS[style])
    p = pal(style, mode, tone)
    v.update(p)
    sade, koyu = style == 'sade', mode == 'koyu'
    v['HeadBg'] = p['Card'] if sade else p['Pink']
    v['Frame'] = p['Line'] if sade else p['Pink']
    v['HeadCol'] = p['HeadInk'] if sade else p['Berry']
    v['PillF'] = p['Soft'] if sade else ('0,0,0,70' if koyu else '255,255,255,140')
    v['PillH'] = p['Line'] if sade else ('0,0,0,130' if koyu else '255,255,255,255')
    v['PillS'] = p['Line'] + (',255' if sade else ',0')
    for i, c in enumerate(DOTS[style], 1):
        v[f'Dot{i}'] = c
    for i, (tr, en) in enumerate(NAMES[style], 1):
        v[f'DotN{i}'] = tr
    return v


def lua_table():
    out = ['PALETTES = {']
    for s in STYLES:
        for m in MODES:
            for t in TONES:
                v = tema_vars(s, m, t)
                out.append(f"  ['{s}/{m}/{t}'] = {{" + ', '.join(f"{k}='{x}'" for k, x in v.items()) + '},')
    out.append('}')
    return '\n'.join(out)
