"""CHARTS-PLUS mockups (T-411): S-21 Categories compare, S-29 category page, S-21 Burn rate + chips, pushed S-50, C-45 not-enough card.
Run:  FONT_DIR=<node_modules with @fontsource + material-symbols + playwright-core> python3 s_charts_plus.py && NODE_PATH=$FONT_DIR PW_CHANNEL=chrome node render.js cplus-
Then copy out/cplus-*.png to ../charts-plus/.  Text comes from docs/02-design/charts-plus-ux.md section 7 (and existing app_ar/app_en.arb keys); names and amounts are samples.
Sample world: today = 6 Dec 2026 (day 12 of the budget month "ديسمبر", 25 Nov - 24 Dec); S-29 shows the closed month "نوفمبر".
"""
import os, shutil
from lib import ar_digits, KIT
from s_plan_ahead import Ctx, ic, mas, OUT, mas as _m

shutil.copy(f'{KIT}/charts_plus.css', f'{OUT}/charts_plus.css')

class C(Ctx):
    def M(s, n, cur=None, size=None, cls=''):
        """amount tile style: number + small currency (EN: currency first)"""
        cur = cur or s.cur
        num = f'<bdi dir="ltr">{s.v(n)}</bdi>'
        cu = f'<small>{cur}</small>'
        st = f' style="font-size:{size}px"' if size else ''
        body = (cu + num) if not s.ar else (num + cu)
        return f'<span class="m {cls}"{st}>{body}</span>'
    def sm(s, n, cur=None, approx=False):
        cur = cur or s.cur
        n = s.v(n)
        ap = '≈ ' if approx else ''
        return (f'<bdi dir="ltr">{ap}{n} {cur}</bdi>' if cur!='ج.م' else f'<bdi>{ap}{n} {cur}</bdi>') if s.ar else f'<bdi>{ap}{cur} {n}</bdi>'

def page(c, body, name, tabs=1):
    d = 'rtl' if c.ar else 'ltr'
    names = [('home', c.t('الرئيسية', 'Home')), ('monitoring', c.t('الحسبة', 'Insights')), None,
             ('account_balance', c.t('فلوسي', 'Money')), ('chat_bubble', c.t('زغلول', 'Zaghlol'))]
    parts = []
    for i, n in enumerate(names):
        if n is None:
            parts.append(f'<div class="fabw"><div class="fab">{ic("add", 28)}</div>{c.t("سجّل", "Add")}</div>')
        else:
            parts.append(f'<div class="tb{" on" if i == tabs else ""}">{ic(n[0], None, "fill" if i == tabs else "")}<span>{n[1]}</span></div>')
    tb = '<div class="tabbar">' + ''.join(parts) + '</div>'
    sb = f'<div class="sb"><span>9:41</span><div class="isl"></div><div class="r">{ic("signal_cellular_alt")}{ic("wifi")}{ic("battery_full")}</div></div>'
    html = f'''<!doctype html><html lang="{c.lang}" dir="{d}" class="{'dark' if c.dark else ''}"><head><meta charset="utf-8"><link rel="stylesheet" href="plan_ahead.css"><link rel="stylesheet" href="charts_plus.css"></head>
<body><div class="stage"><div class="phone">{sb}{body}{tb}<div class="homeind"></div></div></div></body></html>'''
    if c.ar:
        html = ar_digits(html)
    open(f'{OUT}/{name}.html', 'w', encoding='utf-8').write(html)
    print('wrote', name)

def back(c, title, ctx=None, right=''):
    return f'''<div class="nav" style="height:60px"><div class="nb b48">{c.back()}</div><div class="sp"></div>{right}</div>
<div class="ttl">{title}</div>{f'<div class="ctx">{ctx}</div>' if ctx else ''}'''

def explainer(c, text, pose='professor'):
    return f'<div class="exp">{mas(pose, 84)}<div>{text}</div></div>'

# ------------------------------------------------------------------ S-21 Categories compare
CATS = [  # name ar, en, P, C
    ('الأكل بره', 'Eating out', 1350, 1180), ('الفواتير', 'Bills', 1200, 915), ('السوبر ماركت', 'Groceries', 980, 1010),
    ('المواصلات', 'Transport', 760, 700), ('الترفيه', 'Fun', 420, 380), ('تانية', 'Other', 474, 520)]
assert sum(x[2] for x in CATS) == 5184 and sum(x[3] for x in CATS) == 4705

def s21_cats(c, name):
    k = 150 / 1350
    W = 329; gw = W / 6; sel = 1
    gs = ''
    for i, (a, e, p, q) in enumerate(CATS):
        col = '<div class="col"></div>' if i == sel else ''
        gs += f'<div class="g">{col}<div class="pair"><div class="gh" style="height:{round(q*k)}px"></div><div class="sd" style="height:{round(p*k)}px"></div></div></div>'
    lb = ''.join(f'<div>{c.t(a, e)}</div>' for a, e, p, q in CATS)
    cx = (sel + .5) * gw
    left = min(max(cx - 105, 0), W - 210)
    tip = f'''<div class="tip" style="inset-inline-start:{left}px"><b>{c.t('الفواتير','Bills')} · {c.sm('1,200')}</b><span>{c.t('نوفمبر','November')} {c.sm('915')} · {c.t('زادت 31%','up 31%')}</span></div>'''
    seg = f'''<div class="seg3"><div class="on">{c.t('الشهر اللي فات','Last month')}</div><div>{c.t('متوسط 3 شهور','Average of 3 months')}</div><div>{c.t('نفس الشهر من سنة','Same month last year')}</div></div>'''
    block = f'''<div class="card oc"><div class="band">{tip}</div><div class="plot">{gs}</div><div class="lbls">{lb}</div>
<div class="legend"><span><i class="sq"></i>{c.t('ديسمبر','December')}</span><span><i class="sq gh2"></i>{c.t('نوفمبر','November')}</span></div>
<div class="opnote">{c.t('ديسمبر لسه ماخلصش، فبقارن بنفس عدد الأيام.', "December isn't over yet, so I compare the same number of days.")}</div></div>'''
    line = f'''<div class="zl">{c.t('أكبر فرق كان في الفواتير: زاد 285 ج.م عن نوفمبر. الباقي قريب من نوفمبر.', 'The biggest change was Bills: up EGP 285 on November. The rest is close to November.')}
<div class="pb">{c.t('شوف الفواتير في ديسمبر', 'See Bills for December')}</div></div>'''
    chips = ['أكتر أماكن بصرف فيها', 'قارن الشهر ده باللي قبله', 'إيه أكبر حاجة صرفتها؟'], ['Where do I spend most?', 'Compare this month with the one before', 'What was my biggest expense?']
    chp = f'''<div class="cq-l">{ic('chat_bubble_outline')}{c.t('اسأل زغلول عن الرسم ده','Ask Zaghlol about this chart')}</div>
<div class="cq">{''.join(f'<span>{x}</span>' for x in (chips[0] if c.ar else chips[1]))}</div>'''
    dots = ['#0F7A55', '#2E9C72', '#5BBE93', '#8FD9B6', '#B8EED3', '#7A8F86'] if not c.dark else ['#62E0AB', '#46C08F', '#2E9C72', '#1F7A59', '#165C43', '#6B6B6B']
    pcs = [26, 23, 19, 15, 8, 9]
    assert sum(pcs) == 100
    rows = ''
    for i, (a, e, p, q) in enumerate(CATS):
        rows += f'<div class="ri"><i class="dt" style="background:{dots[i]}"></i><span class="n">{c.t(a, e)}</span>{c.M(f"{p:,}")}<span class="pc"><bdi dir="ltr">{pcs[i]}%</bdi></span>{c.chev() if i < 5 else "<span style=width:20px></span>"}</div>'
    lst = f'<div class="list">{rows}</div>'
    ex = explainer(c, c.t('الأكل بره واخد 26% من صرفك، يعني <bdi>1,350 ج.م</bdi>. وبعده الفواتير بـ 23%.', "Eating out takes 26% of your spending, that's EGP 1,350. Bills is next at 23%."))
    body = f'''<div class="body">{back(c, c.t('صرفت فين','Where it went'), c.t('كل الكروت · ج.م · 25 نوفمبر – 24 ديسمبر','All cards · EGP · 25 Nov – 24 Dec'))}
<div class="cap">{c.t('قارن بـ','Compare with')}</div>{seg}{block}<div class="gap"></div>{line}<div class="gap"></div>{chp}<div style="height:20px"></div>{lst}<div class="gap"></div>{ex}</div>'''
    page(c, body, name)

# ------------------------------------------------------------------ S-29 category page
def s29(c, name):
    t = c.t
    other = f'<div class="oc2">{ic("add_circle", 18) if False else ""}<span class="g1">{t("كمان","Plus")} {c.sm("40.00","USD") if c.ar else c.sm("40.00","USD")} {t("في نفس التصنيف","in this category")}</span>{c.chev()}</div>'
    tiles = f'''<div class="tiles"><div class="tile3"><div class="l">{t('صرفت','Spent')}</div><div class="v">{c.M('2,070')}</div></div>
<div class="tile3"><div class="l">{t('فاضل في الميزانية','Left in budget')}</div><div class="v">{c.M('430')}</div></div>
<div class="tile3"><div class="l">{t('متوسط الحركة','Average transaction')}</div><div class="v">{c.M('86')}</div></div></div>'''
    months = [(t('يونيو','Jun'), 1850), (t('يوليو','Jul'), 2100), (t('أغسطس','Aug'), 2380), (t('سبتمبر','Sep'), 1960), (t('أكتوبر','Oct'), 1850), (t('نوفمبر','Nov'), 2070)]
    sc = 140 / 2600
    bars = ''.join(f'<div class="b{" cur" if i == 5 else ""}"><i style="height:{round(v*sc)}px"></i></div>' for i, (m, v) in enumerate(months))
    mx = ''.join(f'<div class="{"cur" if i == 5 else ""}">{m}<small><bdi dir="ltr">{c.v(f"{v:,}")}</bdi></small></div>' for i, (m, v) in enumerate(months))
    by = 150 - round(2500 * sc)
    trend = f'''<div class="card oc"><div class="h3">{t('الأكل على آخر ست شهور','Food, 6 months')}</div>
<div class="tr"><div class="bl" style="top:{by}px"></div><div class="bll" style="top:{by-18}px">{t('الميزانية','Budget')} {c.sm('2,500')}</div>{bars}</div><div class="mx">{mx}</div>
<div class="opnote" style="margin-top:12px">{t('الخط المتقطّع هو ميزانية الأكل النهارده، مرسوم على كل الشهور.', "Dashed line: today's Food budget, drawn across every month.")}</div></div>'''
    pl = [('طلبات','Talabat',760,'مرة' ,16), ('ماكدونالدز',"McDonald's",330,'مرتين',2), ('كنتاكي','KFC',260,'مرتين',2), ('ستاربكس','Starbucks',210,'مرة',1), ('كوستا','Costa',170,'مرة',1),
          ('تانية','Other',190,'مرة',1), ('من غير اسم مكان','No place name',150,'مرة',1)]
    assert sum(x[2] for x in pl) == 2070 and sum(x[4] for x in pl) == 24
    def times(n):
        if c.ar: return {1: 'مرة', 2: 'مرتين'}.get(n, f'{n} مرات' if n <= 10 else f'{n} مرة')
        return {1: 'once', 2: 'twice'}.get(n, f'{n} times')
    prow = ''
    for a, e, v, _, n in pl:
        prow += f'<div class="pl"><div class="tp"><span class="n">{t(a, e)}</span><span class="c">{times(n)}</span>{c.M(f"{v:,}")}</div><div class="trk"><i style="width:{round(v/760*100)}%"></i></div></div>'
    places = f'<div class="card oc" style="padding:12px 16px"><div class="h3" style="margin:4px 0 4px">{t("بتتصرف فين","Where it goes")}</div>{prow}</div>'
    tip = f'''<div class="zl t">{mas('professor', 40)}<div>{t('طلبات لوحده', 'Talabat alone is')} {c.sm('760') if c.ar else c.sm('760')}{t('، يعني 37% من الأكل.', ', 37% of your Food.')} {t('لو قلّلت مرتين في الأسبوع، توفّر', 'Two fewer a week saves')} {c.sm('380', approx=True)} {t('في الشهر.', 'a month.')}</div></div>'''
    allb = f'<div class="pb sec">{t("شوف كل حركات الأكل (24)", "See all Food transactions (24)")}</div>'
    body = f'''<div class="body">{back(c, t('الأكل','Food'), None)}<div class="ctx" style="margin-top:-8px">{t('<bdi>نوفمبر 2026</bdi> · <bdi>31% من صرفك</bdi>','November 2026 · 31% of your spending')}</div>
{other}{tiles}{trend}<div class="gap"></div>{places}<div class="gap"></div>{tip}<div class="gap"></div>{allb}</div>'''
    page(c, body, name)

# ------------------------------------------------------------------ S-21 Burn rate + chips
def pace_svg(c):
    pts = {0:0,1:210,2:480,3:600,4:1150,5:1400,6:2100,7:2350,8:3000,9:3600,10:4100,11:4600,12:5184}
    W, top, bot = 329, 12, 160
    x = lambda d: (8 + d / 30 * 313) if not c.ar else (321 - d / 30 * 313)
    y = lambda v: bot - v / 12000 * (bot - top)
    line = ' '.join(f'{x(d):.1f},{y(v):.1f}' for d, v in pts.items())
    area = f'M{x(0):.1f},{bot} L' + line.replace(' ', ' L') + f' L{x(12):.1f},{bot} Z'
    ticks = ''.join(f'<text x="{x(d):.1f}" y="180" text-anchor="middle" font-size="11.5" fill="var(--muted)">{d}</text>' for d in (1, 10, 20, 30))
    col = 'var(--bar)'
    return f'''<svg viewBox="0 0 {W} 190" width="100%" style="display:block"><line x1="8" x2="321" y1="{bot}" y2="{bot}" stroke="var(--outline)"/>
<path d="{area}" fill="{col}" opacity=".14"/><line x1="{x(0)}" y1="{y(0)}" x2="{x(30)}" y2="{y(12000)}" stroke="#FFB86B" stroke-width="2" stroke-dasharray="6 5"/>
<polyline points="{line}" fill="none" stroke="{col}" stroke-width="2.6" stroke-linejoin="round" stroke-linecap="round"/>
<circle cx="{x(12):.1f}" cy="{y(5184):.1f}" r="6" fill="{col}" stroke="var(--surface)" stroke-width="2.5"/>{ticks}</svg>'''

BURN_CHIPS = (['ليه ماشي أسرع الشهر ده؟', 'هيفضل معايا كام آخر الشهر؟', 'إيه أكتر يوم صرفت فيه؟'],
              ['Why am I spending faster this month?', 'How much will I have left at month end?', 'Which day did I spend the most?'])

def s21_burn(c, name):
    t = c.t
    card = f'''<div class="card oc">{pace_svg(c)}
<div class="legend" style="margin-top:6px"><span><i class="sq"></i>{t('صرفت','Spent')}</span><span><i class="sq" style="background:none;border-top:2px dashed #FFB86B;border-radius:0;height:0;width:16px"></i>{t('الخط المثالي','Ideal pace')}</span></div>
<div class="tiles" style="margin:14px 0 0"><div class="tile3"><div class="l">{t('صرفت','Spent')}</div><div class="v">{c.M('5,184')}</div></div><div class="tile3"><div class="l">{t('فاضل في الميزانية','Left in budget')}</div><div class="v">{c.M('6,816')}</div></div></div></div>'''
    chips = f'''<div class="cq-l">{ic('chat_bubble_outline')}{t('اسأل زغلول عن الرسم ده','Ask Zaghlol about this chart')}</div>
<div class="cq">{''.join(f'<span>{x}</span>' for x in BURN_CHIPS[0 if c.ar else 1])}</div>'''
    ex = explainer(c, t(f"إنت في اليوم 12 من الشهر وصارف {c.sm('5,184')} من {c.sm('12,000')}، يعني فوق الخط المثالي. الباقي يكفي {c.sm('379')} في اليوم بس. في نفس اليوم في الشهر اللي فات كنت صارف أقل بـ {c.sm('479')}.",
        f"You're on day 12 of the month and have spent {c.sm('5,184')} of {c.sm('12,000')}, above the ideal pace. What's left covers {c.sm('379')} a day. At this point last month you had spent {c.sm('479')} less."))
    body = f'''<div class="body">{back(c, t('سرعة الصرف لحد القبض','Burn rate to payday'), t('كل الكروت · ج.م · 25 نوفمبر – 24 ديسمبر','All cards · EGP · 25 Nov – 24 Dec'))}
{card}<div class="gap"></div>{chips}<div style="height:20px"></div>{ex}</div>'''
    page(c, body, name)

def s50(c, name):
    t = c.t
    q = BURN_CHIPS[0 if c.ar else 1][0]
    ans = f'''<div class="ab">{mas('professor', 64)}<div><p>{t(f"لحد يوم 12 صرفت {c.sm('5,184')}، أسرع من الميزانية بحوالي 8% (المفروض {c.sm('4,800')}).", f"By day 12 you've spent {c.sm('5,184')}, about 8% ahead of your budget's even pace ({c.sm('4,800')}).")}</p>
<p>{t(f"أكتر حاجات زادت عن نفس الأيام من الشهر اللي فات: الفواتير (+{c.sm('285')})، الأكل بره (+{c.sm('170')}).", f"What rose most against the same days last month: Bills (+{c.sm('285')}), Eating out (+{c.sm('170')}).")}</p></div></div>'''
    ch = ['أكتر أماكن بصرف فيها', 'إيه أكبر حاجة صرفتها؟'] if c.ar else ['Where do I spend most?', 'What was my biggest expense?']
    hdr = f'''<div class="nav" style="height:60px"><div class="nb b48">{c.back()}</div><div class="ttl" style="margin:0 6px;flex:1">{t('اسأل زغلول','Ask Zaghlol')}</div><div class="nb b48">{ic('more_vert')}</div></div>'''
    body = f'''<div class="body" style="display:flex;flex-direction:column;min-height:760px">{hdr}<div style="height:12px"></div><div class="ub">{q}</div>{ans}
<div style="flex:1;min-height:250px"></div><div class="askchips">{''.join(f'<span>{x}</span>' for x in ch)}</div><div class="inp"><span class="sp">{t('اسألني أي حاجة عن فلوسك…','Ask me about your money…')}</span><div class="send">{ic('send',20)}</div></div></div>'''
    page(c, body, name)

# ------------------------------------------------------------------ C-45 not-enough
def shape(c, kind):
    if c.dark: fill, st = '#202020', 'rgba(98,224,171,.3)'
    else: fill, st = 'rgba(215,243,229,.7)', 'rgba(15,122,85,.35)'
    a = f'fill="{fill}" stroke="{st}" stroke-width="1.5" stroke-dasharray="2 7" stroke-linecap="round"'
    if kind == 'columns':
        hs = [34, 52, 28, 62, 44, 56]
        return '<svg width="260" height="76">' + ''.join(f'<rect x="{10+i*42}" y="{72-h}" width="26" height="{h}" rx="7" {a}/>' for i, h in enumerate(hs)) + '</svg>'
    if kind == 'line':
        return f'<svg width="260" height="76"><path d="M8,66 C50,60 80,56 110,44 S170,36 252,10 L252,72 L8,72 Z" {a}/><path d="M8,66 C50,60 80,56 110,44 S170,36 252,10" fill="none" stroke="{st}" stroke-width="2" stroke-dasharray="2 7" stroke-linecap="round"/></svg>'
    if kind == 'grid':
        tints = [.25, .6, .4, .8, .3, .55, .2]
        out = ''
        for r in range(4):
            for q in range(7):
                o = .35 + .6 * tints[(r * 3 + q * 2) % 7]
                out += f'<rect x="{q*37+4}" y="{r*19}" width="30" height="14" rx="4" {a} opacity="{o:.2f}"/>'
        return '<svg width="262" height="78">' + out + '</svg>'

def ne_card(c, kind, title, line, have, need, unit_have, left_txt, show_title=True):
    pct = round(min(have, need) / need * 100)
    h = f'<h4>{title}</h4>' if show_title else ''
    return f'''<div class="ne">{h}<div class="pv">{shape(c, kind)}</div><div class="zb">{mas('professor', 40)}<div>{line}</div></div>
<div class="pr"><span>{unit_have}</span><span>{left_txt}</span></div><div class="pt"><i style="width:{pct}%"></i></div></div>'''

def s21_ne(c, name):
    t = c.t
    card = ne_card(c, 'grid', t('إمتى بتصرف؟', 'When you spend'), t('محتاج 4 حركات كمان عشان الرسم ده يبان.', 'I need 4 more transactions for this chart to show.'), 6, 10,
                   t('6 من 10 حركات', '6 of 10 transactions'), t('فاضل 4 حركات', '4 transactions to go'), show_title=False)
    body = f'''<div class="body" style="min-height:760px">{back(c, t('إمتى بتصرف؟','When you spend'), t('كل الكروت · ج.م · 25 نوفمبر – 24 ديسمبر','All cards · EGP · 25 Nov – 24 Dec'))}{card}</div>'''
    page(c, body, name)

def ne_list(c, name):
    t = c.t
    cards = [
        ne_card(c, 'columns', t('الشهر ده قصاد متوسط تلات شهور', 'This month vs your 3-month average'), t('محتاج شهر كمان عشان الرسم ده يبان.', 'I need 1 month more for this chart to show.'), 1, 2, t('1 من 2 شهر', '1 of 2 months'), t('فاضل شهر', '1 month to go')),
        ne_card(c, 'line', t('الغلاء على سلتك إنت', 'Your personal inflation'), t('محتاج أسعار من مكانين كمان عشان الرسم ده يبان.', 'I need prices from 2 more places for this chart to show.'), 1, 3, t('1 من 3 أماكن', '1 of 3 places'), t('فاضل مكانين', '2 places to go')),
        ne_card(c, 'grid', t('إمتى بتصرف؟', 'When you spend'), t('محتاج 4 حركات كمان عشان الرسم ده يبان.', 'I need 4 more transactions for this chart to show.'), 6, 10, t('6 من 10 حركات', '6 of 10 transactions'), t('فاضل 4 حركات', '4 transactions to go'))]
    body = f'<div class="body"><div class="ttl" style="margin-top:14px">{t("الحسبة","Insights")}</div><div class="ctx">{t("كل الكروت · ج.م · 25 نوفمبر – 24 ديسمبر","All cards · EGP · 25 Nov – 24 Dec")}</div>' + '<div class="gap"></div>'.join(cards) + '</div>'
    page(c, body, name)

if __name__ == '__main__':
    for lang, dark, sfx in [('ar', False, 'ar-light'), ('ar', True, 'ar-dark'), ('en', False, 'en-light')]:
        c = C(lang, dark)
        s21_cats(c, f'cplus-01-s21-categories-compare-{sfx}')
        s29(c, f'cplus-02-s29-category-page-{sfx}')
        s21_burn(c, f'cplus-03-s21-burn-rate-chips-{sfx}')
        s50(c, f'cplus-04-s50-ask-from-chip-{sfx}')
        s21_ne(c, f'cplus-05-s21-not-enough-{sfx}')
    s29(C('ar', False, True), 'cplus-02-s29-category-page-hidden-amounts-ar-light')
    ne_list(C('ar'), 'cplus-06-not-enough-cards-ar-light')
