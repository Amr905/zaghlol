"""PLAN-AHEAD mockups (T-402): Home additions, S-26, S-27, S-28, S-47, S-48, S-49.
Run:  FONT_DIR=<node_modules with @fontsource + material-symbols> python3 s_plan_ahead.py && PW_CHANNEL=chrome node render.js plan-
Strings come from docs/02-design/copy-deck.md Part 5 (and Part 1/2 keys it reuses); every name and amount is a sample.
"""
import os, shutil, re, sys
from lib import ar_digits, keep, KIT

FONT_DIR = os.environ.get('FONT_DIR', '/tmp/scratch/node_modules')
OUT = f'{KIT}/out'
os.makedirs(f'{OUT}/fonts', exist_ok=True)
for dst, src in {'ar400': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-arabic-400-normal.woff2',
                 'ar500': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-arabic-500-normal.woff2',
                 'ar600': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-arabic-600-normal.woff2',
                 'ar700': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-arabic-700-normal.woff2',
                 'la400': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-latin-400-normal.woff2',
                 'la500': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-latin-500-normal.woff2',
                 'la600': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-latin-600-normal.woff2',
                 'la700': 'ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-latin-700-normal.woff2'}.items():
    shutil.copy(f'{FONT_DIR}/@fontsource/{src}', f'{OUT}/fonts/{dst}.woff2')
shutil.copy(f'{FONT_DIR}/material-symbols/material-symbols-rounded.woff2', f'{OUT}/fonts/ms.woff2')
shutil.copy(f'{KIT}/plan_ahead.css', f'{OUT}/plan_ahead.css')

def ic(n, size=None, cls='', style=''):
    st = (f'font-size:{size}px;' if size else '') + style
    return f'<span class="ms {cls}" style="{st}">{n}</span>'

def mas(pose, h=58):
    return f'<img src="../assets/mascot-{pose}.png" style="height:{h}px">'

class Ctx:
    def __init__(s, lang, dark=False, hide=False):
        s.lang, s.dark, s.hide, s.ar = lang, dark, hide, lang == 'ar'
        s.cur = 'ج.م' if s.ar else 'EGP'
    def t(s, ar, en): return ar if s.ar else en
    def chev(s): return ic('chevron_left' if s.ar else 'chevron_right', 20)
    def back(s): return ic('arrow_forward' if s.ar else 'arrow_back', 22)
    def v(s, n):  # number text, masked when hidden
        return '****' if s.hide else n
    def m(s, n, sign='', cur=None, cls='', size=None, approx=False):
        cur = cur or s.cur
        st = f' style="font-size:{size}px"' if size else ''
        return f'<span class="m {cls}"{st}><bdi dir="ltr">{"≈ " if approx else ""}{sign}{s.v(n)}</bdi><small>{cur}</small></span>'
    def s_(s, n, approx=False):  # amount inside a sentence
        return f'<bdi>{"≈ " if approx else ""}{s.v(n)} {s.cur}</bdi>'

def page(c, body, name, h=852, overlay='', tabs=None, bg=None):
    d = 'rtl' if c.ar else 'ltr'
    sb = f'<div class="sb" style="{"color:#fff" if bg else ""}"><span>9:41</span><div class="isl"></div><div class="r">{ic("signal_cellular_alt")}{ic("wifi")}{ic("battery_full")}</div></div>'
    tb = ''
    if tabs is not None:
        names = [('home', c.t('الرئيسية', 'Home')), ('monitoring', c.t('الحسبة', 'Insights')), None,
                 ('account_balance', c.t('فلوسي', 'Money')), ('chat_bubble', c.t('زغلول', 'Zaghlol'))]
        parts = []
        for i, n in enumerate(names):
            if n is None:
                parts.append(f'<div class="fabw"><div class="fab">{ic("add", 28)}</div>{c.t("سجّل", "Add")}</div>')
            else:
                parts.append(f'<div class="tb{" on" if i == tabs else ""}">{ic(n[0], None, "fill" if i == tabs else "")}<span>{n[1]}</span></div>')
        tb = '<div class="fade"></div><div class="tabbar">' + ''.join(parts) + '</div>'
    html = f'''<!doctype html><html lang="{c.lang}" dir="{d}" class="{'dark' if c.dark else ''}"><head><meta charset="utf-8"><link rel="stylesheet" href="plan_ahead.css"></head>
<body><div class="stage"><div class="phone" style="height:{h}px;{("background:"+bg) if bg else ""}">{sb}{body}{tb}{overlay}<div class="homeind" style="{"background:#fff" if bg else ""}"></div></div></div></body></html>'''
    if c.ar:
        html = ar_digits(html)
    open(f'{OUT}/{name}.html', 'w', encoding='utf-8').write(html)
    print('wrote', name)

# ---------------------------------------------------------------- Home
def hero(c):
    big = '****' if c.hide else '314'
    sub = c.t('بعد الفواتير والحصّالة · فاضل 7 أيام على القبض', 'After bills and goals · 7 days to payday')
    k = lambda lb, v: f'<div><div class="k">{lb}</div><div class="v"><bdi dir="ltr">{c.v(v)}</bdi></div></div>'
    return f'''<div class="hero"><div class="lbl">{c.t('مسموحلك تصرف النهارده', 'Safe to spend today')}</div>
<div class="big"><bdi dir="ltr">{big}</bdi><small>{c.cur}</small></div><div class="sub">{sub}</div>
<div class="hbar"><i style="width:90%"></i></div>
<div class="kpis">{k(c.t('دخلك','Income'),'32,000')}{k(c.t('صرفت','Spent'),'19,800')}{k(c.t('فاضلك','Left'),'2,200')}</div></div>'''

def navrow(c):
    eye = 'visibility_off' if c.hide else 'visibility'
    return f'''<div class="nav"><span class="chip">{ic('filter_alt')}{c.t('كل الكروت','All cards')}{ic('expand_more')}</span><div class="sp"></div><div class="nb">{ic(eye)}</div><div class="nb">{ic('settings')}</div></div>
<div class="ltitle">{c.t('صباح الفل يا كبير ☀️','Good morning ☀️')}</div>'''

def setup_card(c):
    def st(done, label, btn=None):
        mk = ic('check', 15) if done else ''
        b = f'<div class="sbtn">{btn}</div>' if btn else ''
        return f'<div class="st {"done" if done else "open"}"><div class="mk">{mk}</div><div class="l">{label}</div>{b}</div>'
    return f'''<div class="setup"><div class="hd">{mas('guide',44)}<div class="tt"><b>{c.t('كمّل الإعداد','Finish setup')}</b><span>{c.t('2 من 4','2 of 4')}</span></div><div class="xb">{ic('close',22)}</div></div>
<div class="sbar"><i style="width:50%"></i></div>
{st(True, c.t('زغلول بيقرا رسايل البنك','Zaghlol reads bank texts'))}
{st(True, c.t('زغلول بيقرا إشعارات البنوك','Zaghlol reads bank app alerts'))}
{st(False, c.t('كروتك اتراجعت','Cards reviewed'), c.t('راجعها','Review'))}
{st(False, c.t('اقفل التطبيق','Lock the app'), c.t('شغّل','Turn on'))}</div>'''

def goalq_card(c):
    ch = [c.t('عمرة','Umrah'), c.t('موبايل','Phone'), c.t('جواز','Wedding'), c.t('طوارئ','Emergencies'), c.t('حاجة تانية','Something else')]
    return f'''<div class="sug"><div class="hd">{mas('proud',52)}<b>{c.t('بتحوّش لحاجة؟','Saving for something?')}</b><div class="xb">{ic('close',22)}</div></div>
<div class="chips">{''.join(f'<span class="chip">{x}</span>' for x in ch)}</div></div>'''

def review_pill(c):
    return f'<div class="pill">{ic("warning")}<span class="grow">{c.t("3 حركات مستنية رأيك 👀","3 transactions need review 👀")}</span>{c.chev()}</div>'

def strip(c):
    item = c.t('قسط <bdi>valU</bdi>', '<bdi>valU</bdi> instalment')
    lab = c.t(f'جاي عليك: {item} بعد 3 أيام', f'Next: {item} in 3 days')
    return f'<div class="strip">{ic("event")}<span class="grow">{lab}</span>{c.m("1,250","−")}{c.chev()}</div>'

def streak(c):
    days = [('س','S'),('ح','S'),('ن','M'),('ث','T'),('ر','W'),('خ','T'),('ج','F')]
    st = ['k','k','k','t','','','']
    dots = ''.join(f'<div class="dot {s}"><i>{ic("check") if s=="k" else ""}</i>{c.t(a,b)}</div>' for (a, b), s in zip(days, st))
    return f'''<div class="streak"><div class="hd">{ic('local_fire_department',28,'fill')}<div><b>{c.t('5 أيام ورا بعض تحت المسموح','5 days in a row under your limit')}</b><span>{c.t('رقمك القياسي 9','Your best: 9')}</span></div></div><div class="dots">{dots}</div></div>'''

def recent(c):
    rows = [('🛒', c.t('كارفور المعادي','Carrefour Maadi'), c.t('الأهلي •4567 · 2:14 م','NBE •4567 · 2:14 pm'), c.m('450','−')),
            ('🍔', c.t('طلبات','Talabat'), c.t('<bdi>CIB</bdi> •1234 · 1:02 م','CIB •1234 · 1:02 pm'), c.m('285','−'))]
    r = ''.join(f'<div class="row"><div class="tile">{e}</div><div class="mid"><div class="t">{t}</div><div class="s">{s}</div></div>{a}</div>' for e,t,s,a in rows)
    return f'<div class="sect"><h3>{c.t("اللي اتصرف قريب","Recent")}</h3><a>{c.t("شوف الكل","See all")}</a></div><div class="list">{r}</div>'

def home(c, kind, name, h):
    prompt = setup_card(c) if kind == 'setup' else goalq_card(c)
    body = f'<div class="body">{navrow(c)}{hero(c)}<div class="gap"></div>{prompt}<div class="gap8"></div>{review_pill(c)}<div class="gap8"></div>{strip(c)}<div class="gap8"></div>{streak(c)}{recent(c)}</div>'
    page(c, body, name, h, tabs=0)

# ---------------------------------------------------------------- S-26
def topbar(c, title, right=''):
    return f'<div class="nav"><div class="nb">{c.back()}</div><div class="t">{title}</div><div class="sp"></div>{right}</div>'

def s26(c, name):
    letters = [('ث','T'),('ر','W'),('خ','T'),('ج','F'),('س','S'),('ح','S'),('ن','M')]
    nums = [17,18,19,20,21,22,23]
    hs = [.81,.72,.65,.57,.04,1.0,.93]
    vals = {0: '2,600', 4: '96'}
    cols = ''
    for i, (n, hh) in enumerate(zip(nums, hs)):
        cls = 'today' if i == 0 else 'low' if i == 4 else ''
        vl = f'<div class="v {"b" if i==4 else ""}"><bdi dir="ltr">{"≈ "+c.v(vals[i]) if i in vals else ""}</bdi></div>'
        cols += f'<div class="bc {cls}">{vl}<div class="br" style="height:{max(6,int(hh*100))}px"></div><div class="d">{n}</div><div class="w">{c.t(*letters[i])}</div></div>'
    day = c.t('السبت 21', 'Sat 21')
    item1, item2 = c.t('قسط valU', 'the valU instalment'), c.t('فاتورة النت', 'the internet bill')
    rows = [('📺', 'Netflix', c.t('الخميس 19','Thu 19'), c.m('200','−')),
            ('💳', c.t('قسط valU · 5 من 12','valU · 5 of 12'), c.t('السبت 21','Sat 21'), c.m('1,250','−')),
            ('📶', c.t('فاتورة النت','Internet bill'), c.t('السبت 21','Sat 21'), c.m('420','−', approx=True)),
            ('📈', c.t('شهادة استثمار','Certificate payout'), c.t('الأحد 22','Sun 22'), c.m('3,375','+', cls='inc'))]
    rws = ''.join(f'<div class="row"><div class="tile">{e}</div><div class="mid"><div class="t">{t}</div><div class="s">{s}</div></div>{a}</div>' for e,t,s,a in rows)
    when = c.t('النهارده 9:41', 'today 9:41')
    body = f'''<div class="body">{topbar(c, c.t('الأيام الجاية','Days ahead'), f'<span class="badge">{c.t("فاضل 7 أيام على القبض","7 days to payday")}</span>')}
<div class="ctl"><span class="chip">{c.t('شهر المرتب ده','This pay month')}{ic('expand_more')}</span><div class="seg"><div class="on">{c.cur}</div><div>USD</div></div></div>
<div class="card"><div class="vcard-t"><b>{c.t('فلوسك المتوقعة كل يوم','Expected money each day')}</b><span class="badge">{c.t('≈ تقدير','≈ estimate')}</span></div>
<div class="bars">{cols}</div>
<div class="warnstrip">{ic('info',20)}<span>{c.t('أقل يوم: ','Tightest day: ')}{day} · {c.t('هيفضل معاك ','')}{c.s_('96', True)}{c.t('',' left')}</span></div></div>
<div class="gap8"></div>
<div class="mas">{mas('shocked',58)}<p>{c.t(f'يوم {day} عليه {item1} و{item2} مع بعض. خليك خفيف يومين قبلها.', f'{day} has {item1} and {item2} together. Go easy for two days before.')}</p></div>
<div class="sect"><h3>{c.t('اللي جاي','Coming up')}</h3><a></a></div><div class="list">{rws}</div>
<div class="note">{c.t(f'الحسبة بادئة من رصيدك المعروف ({when}).', f'Starts from your known balances ({when}).')}<br>{c.t('هذه أرقام تقديرية وليست رصيدًا فعليًا.','These figures are estimates, not an actual balance.')}</div></div>'''
    page(c, body, name, 900)

# ---------------------------------------------------------------- S-27
def s27(c, name):
    types = [(c.t('فرق عملة على مشتريات بره','Foreign-currency fees'), c.t('3 حركات','3 transactions'), '110', '#0B5E43', 110),
             (c.t('سحب من ATM بنك تاني','ATM at another bank'), c.t('6 حركات','6 transactions'), '90', '#34B27D', 90),
             (c.t('رسوم تحويل','Transfer fees'), c.t('14 حركة','14 transactions'), '46', '#FFA94D', 46),
             (c.t('سحب كاش من المحفظة','Wallet cash-out'), c.t('4 حركات','4 transactions'), '40', '#B8EED3', 40)]
    if c.dark:
        types = [(a,b,v,col,w) for (a,b,v,_,w), col in zip(types, ['#62E0AB','#2E9C72','#FFB86B','#D5F5E6'])]
    split = ''.join(f'<i style="flex:{w};background:{col}"></i>' for _,_,_,col,w in types)
    rws = ''.join(f'<div class="row"><div class="dotc" style="background:{col}"></div><div class="mid"><div class="t">{a}</div><div class="s">{b}</div></div>{c.m(v,"−")}{c.chev()}</div>' for a,b,v,col,_ in types)
    body = f'''<div class="body">{topbar(c, c.t('رادار الرسوم','Fees radar'))}
<div class="ctl"><span class="chip on">{c.t('شهر المرتب ده','This pay month')}{ic('expand_more')}</span><span class="chip">{ic('filter_alt')}{c.t('كل الكروت','All cards')}{ic('expand_more')}</span></div>
<div class="ctl"><div class="seg"><div class="on">{c.cur}</div><div>USD</div></div></div>
<div class="card"><div style="font-size:13px;color:var(--muted);font-weight:600">{c.t('رسوم دفعتها الشهر ده','Fees you paid this month')}</div>
<div class="bigfig"><bdi dir="ltr">{c.v('286')}</bdi><small>{c.cur}</small></div>
<div style="font-size:13px;color:var(--muted);margin-top:2px">{c.s_('34')} {c.t('أكتر من أكتوبر','more than October')} · {c.t('27 حركة','27 transactions')}</div>
<div class="split">{split}</div></div>
<div class="gap8"></div>
<div class="mas">{mas('detective',58)}<p>{c.t(f'6 سحبات من ماكينة بنك تاني كلّفوك {c.s_("90")}. اسحب من ماكينة بنكك وتوفّرهم.', f'6 withdrawals from another bank\'s machine cost you {c.s_("90")}. Use your own bank\'s machine and keep it.')}</p></div>
<div class="sect"><h3>{c.t('راحوا فين؟','Where did they go?')}</h3><a></a></div><div class="list">{rws}</div>
<div class="note">{c.t('زغلول بيلقط الرسوم من نفس رسايل البنك اللي بيقراها. بيانات الرسوم بتفضل على موبايلك.','Zaghlol reads fees from the same bank messages. Your fee data stays on your phone.')}<br>{c.t('بنحسب بس الرسوم المكتوبة في الرسالة أو اللي إنت علّمتها.','Only fees stated in a message or marked by you are counted.')}</div></div>'''
    page(c, body, name, 880)

# ---------------------------------------------------------------- S-28
def s28(c, name):
    t = lambda a, b: c.t(a, b)
    segs = '<i class="on"></i><i class="on"></i><i></i><i></i><i></i>'
    body = f'''<div class="story" style="padding-top:0"><div class="segs">{segs}</div>
<div class="top"><span class="tt">{t('حصاد نوفمبر','November recap')} · {t('2 من 5','2 of 5')}</span><div class="xb" style="color:#fff">{ic('close',24)}</div></div>
<div class="lab" style="margin-top:34px">{t('وفّرت من دخلك','saved of your income') if False else ''}</div>
<div class="big"><bdi dir="ltr">18%</bdi></div>
<div class="lab">{t('وفّرت من دخلك','saved of your income')}</div>
<div class="sub">{t('أحسن شهر ليك من ساعة ما بدأنا.','Your best month since we started.')}</div>
<div class="tl">{t('أكتر مكان روحته · 9 زيارات','Most visited · 9 visits')}<small>{t('كارفور المعادي','Carrefour Maadi')}</small></div>
<div class="tl">{t('أهدى يوم في الأسبوع · ولا جنيه','Quietest day of the week · nothing spent')}<small>{t('الثلاثاء','Tuesday')}</small></div>
<div class="tl">{t('مطاعم نزل 22% عن أكتوبر','Dining out down 22% vs October')}</div>
<div class="sbub">{mas('proud',58)}<span>{t('شهر نضيف يا كبير. الشهر الجاي نكسر رقم التوفير؟','A clean month. Shall we beat it next month?')}</span></div>
<div class="shbtn">{ic('ios_share',22)}{t('شارك الحصاد','Share this card')}</div>
<div class="shnote">{t('المبالغ مستخبية في الصورة. النِسب بس اللي بتظهر.','Amounts are hidden in the image. Only percentages show.')}</div></div>'''
    page(c, body, name, 852, bg='var(--recapBg)')

# ---------------------------------------------------------------- S-47..49
def goals_list(c, with_gold=True):
    def goal(emo, name, pct, of, line, chip, behind=False, badge=''):
        return f'''<div class="goal"><div class="h"><div class="gi">{emo}</div><div style="flex:1"><div class="n">{name}{badge}</div><div style="font-size:13px;color:var(--muted);margin-top:2px">{of}</div></div><div class="pct"><bdi dir="ltr">{pct}%</bdi></div></div>
<div class="pbar {'behind' if behind else ''}"><i style="width:{pct}%"></i></div><div class="f"><span>{line}</span><span class="st-chip {'w' if behind else ''}">{chip}</span></div></div>'''
    gold = f'<span class="badge gold">{ic("workspace_premium",14,"fill")}{c.t("جولد","Gold")}</span>'
    g1 = goal('✈️', c.t('عمرة','Umrah'), 71, f'{c.s_("32,000")} {c.t("من","of")} {c.s_("45,000")}' if False else f'<bdi>{c.v("32,000")}</bdi> {c.t("من","of")} <bdi>{c.v("45,000")} {c.cur}</bdi>',
              c.t(f'فاضل 3 شهور · {c.s_("4,300")} في الشهر', f'3 months left · {c.s_("4,300")} a month'), c.t('ماشي تمام','On track'))
    g2 = goal('📱', c.t('موبايل جديد','New phone'), 32, f'<bdi>{c.v("9,500")}</bdi> {c.t("من","of")} <bdi>{c.v("30,000")} {c.cur}</bdi>',
              c.t(f'زوّد {c.s_("600")} في الشهر وتلحق ميعادك', f'Add {c.s_("600")} a month to make your date'), c.t('متأخر شوية','A bit behind'), True)
    g3 = goal('🪙', c.t('جنيه دهب','Gold pound'), 63, f'<bdi>{c.v("5")} {c.t("جرام","g")}</bdi> {c.t("من","of")} <bdi>{c.v("8")} {c.t("جرام","g")}</bdi> · {c.t("عيار 21","21K")}',
              c.t('الهدف بالجرام، مش بالجنيه','This goal is in grams, not pounds'), c.t('ماشي تمام','On track'), False, gold)
    return f'<div class="list">{g1}{g2}{g3}</div>'

def s47(c, name, overlay=''):
    body = f'''<div class="body">{topbar(c, c.t('الحصّالة','Savings goals'), f'<div class="nb">{ic("add")}</div>')}
<div class="card"><div style="font-size:13px;color:var(--muted);font-weight:600">{c.t('محوّش لحد دلوقتي','Saved so far')}</div>
<div class="bigfig"><bdi dir="ltr">{c.v('41,500')}</bdi><small>{c.cur}</small></div>
<div class="chips"><span class="chip on" style="height:32px"><bdi>{c.v('5')} {c.t('جرام','g')}</bdi> · {c.t('دهب عيار 21','Gold 21K')}</span><span class="chip on" style="height:32px">{c.t(f'{c.s_("5,300")} كل قبض', f'{c.s_("5,300")} every payday')}</span></div></div>
<div class="gap8"></div>
<div class="mas">{mas('proud',58)}<p>{c.t('ماشي بالمسطرة! عمرة فاضلها 3 قبضات بس وتتقفل.','Right on track! Umrah closes in just 3 paydays.')}</p></div>
<div class="gap"></div>{goals_list(c)}
<div class="note">{c.t('اللي بتحوّشه بيتخصم من «مسموحلك تصرف النهارده» قبل ما تشوفه.','What you save is taken out of "safe to spend today" before you see it.')}</div></div>'''
    page(c, body, name, 840 if not overlay else 852, overlay=overlay)

def s48(c, name):
    rows = [(c.t('25 أكتوبر','25 Oct'), c.t('حط في الحصّالة','Put money aside'), '4,300', '+'),
            (c.t('25 أكتوبر','25 Oct'), c.t('تحويل الأهلي ← حساب التوفير','Transfer NBE → savings'), '3,500', '+'),
            (c.t('2 أكتوبر','2 Oct'), c.t('اسحب','Take out'), '1,000', '−')]
    hr = ''.join(f'<div class="hrow"><div class="mid"><div class="t" style="font-size:15px;font-weight:600">{t}</div><div class="s" style="font-size:12.5px;color:var(--muted)">{d}</div></div>{c.m(a, s, cls="inc" if s=="+" else "")}{c.chev() if "→" in t or "←" in t else ""}</div>' for d,t,a,s in rows)
    body = f'''<div class="body">{topbar(c, c.t('عمرة','Umrah'), f'<div class="nb">{ic("edit")}</div>')}
<div class="ring" style="background:conic-gradient(var(--fill) 71%, var(--surfaceAlt) 0)"><div class="in"><bdi dir="ltr">71%</bdi></div></div>
<div style="text-align:center;font-size:18px;font-weight:700"><bdi>{c.v('32,000')}</bdi> {c.t('من','of')} <bdi>{c.v('45,000')} {c.cur}</bdi></div>
<div style="text-align:center;font-size:13px;color:var(--muted);margin:4px 0 14px">{c.t(f'فاضل 3 شهور · {c.s_("4,300")} في الشهر', f'3 months left · {c.s_("4,300")} a month')}</div>
<div class="card" style="padding:6px 16px"><div class="li"><span class="grow" style="color:var(--muted)">{c.t('محتاج كل قبض','Needed each payday')}</span>{c.m('4,300')}</div>
<div class="li" style="border-top:1px solid var(--outline)"><span class="grow" style="color:var(--muted)">{c.t('إنت مخطط','You planned')}</span>{c.m('4,300')}</div></div>
<div class="gap8"></div>
<div class="card" style="padding:4px 16px"><div class="li"><span class="grow">{c.t('اخصمه من المسموح اليومي','Take it out of my daily limit')}</span><div class="sw"></div></div></div>
<div class="gap"></div>
<div class="flex"><div class="btn p">{c.t('حط في الحصّالة','Put money aside')}</div><div class="btn s">{c.t('اسحب','Take out')}</div></div>
<div class="gap"></div><div class="list">{hr}</div></div>'''
    page(c, body, name, 880)

def s49(c, name):
    sheet = f'''<div class="dim"></div><div class="sheet"><div class="grab"></div>
<div class="flex" style="margin-bottom:12px"><h2>{c.t('هدف جديد','New goal')}</h2><div class="xb">{ic('close',22)}</div></div>
<div class="flex"><div class="gi" style="width:56px;height:56px;font-size:28px">✈️</div><div class="fld" style="flex:1"><div class="lb">{c.t('الاسم','Name')}</div><div class="vl">{c.t('عمرة','Umrah')}</div></div></div>
<div style="font-size:12px;color:var(--muted);font-weight:600;margin:12px 4px 6px">{c.t('الهدف','Target')}</div>
<div class="seg" style="width:100%"><div class="on" style="flex:1">{c.t('مبلغ','Amount')}</div><div style="flex:1">{c.t('جرامات دهب','Gold grams')} <span class="badge gold" style="height:20px;padding:0 6px">{ic('workspace_premium',13,'fill')}{c.t('جولد','Gold')}</span></div></div>
<div class="gap8"></div><div class="fld"><div class="vl"><bdi dir="ltr">{c.v('45,000')}</bdi><span style="color:var(--muted);font-size:14px">{c.cur}</span></div></div>
<div class="gap8"></div><div class="flex"><div class="fld" style="flex:1"><div class="lb">{c.t('لحد إمتى؟ (اختياري)','By when? (optional)')}</div><div class="vl">{c.t('فبراير 2027','Feb 2027')}</div></div>
<div class="fld" style="flex:1"><div class="lb">{c.t('كل قبض (اختياري)','Each payday (optional)')}</div><div class="vl"><bdi dir="ltr">{c.v('4,300')}</bdi></div></div></div>
<div class="chips" style="margin-top:8px"><span class="chip on" style="height:34px">{ic('auto_awesome',16)}{c.s_('4,300')} {c.t('توصّلك في ميعادك','gets you there on time')}</span></div>
<div class="li" style="margin-top:6px"><span class="grow">{c.t('اخصمه من المسموح اليومي','Take it out of my daily limit')}</span><div class="sw"></div></div>
<div class="btn p" style="margin-top:8px">{c.t('احفظ','Save')}</div></div>'''
    s47(c, name, overlay=sheet)

# ---------------------------------------------------------------- build
if __name__ == '__main__':
    for lang, dark, sfx in [('ar', False, 'ar-light'), ('ar', True, 'ar-dark'), ('en', False, 'en-light')]:
        c = Ctx(lang, dark)
        home(c, 'setup', f'plan-01-home-setup-{sfx}', 1260)
        home(c, 'goalq', f'plan-02-home-goal-question-{sfx}', 1110)
        s26(c, f'plan-04-s26-days-ahead-{sfx}')
        s47(c, f'plan-07-s47-savings-goals-{sfx}')
    c = Ctx('ar'); 
    home(Ctx('ar', False, True), 'setup', 'plan-03-home-hidden-amounts-ar-light', 1260)
    s27(c, 'plan-05-s27-fees-radar-ar-light'); s28(c, 'plan-06-s28-recap-ar-light')
    s48(c, 'plan-08-s48-goal-detail-ar-light'); s49(c, 'plan-09-s49-add-goal-ar-light')
