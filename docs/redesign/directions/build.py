#!/usr/bin/env python3
"""Builds index.html: three directions, five screens each, and three icon ideas. Run: python3 build.py"""
import base64, pathlib
H = pathlib.Path(__file__).resolve().parent
F = H.parents[2] / 'assets/fonts'
font = lambda fam, w, f: f"@font-face{{font-family:{fam};font-weight:{w};src:url(data:font/ttf;base64,{base64.b64encode((F/f).read_bytes()).decode()})}}"
fonts = ''.join([font('Zain', 700, 'Zain-Bold.ttf'), font('Zain', 800, 'Zain-ExtraBold.ttf'), font('Plex', 400, 'IBMPlexSansArabic-Regular.ttf'), font('Plex', 500, 'IBMPlexSansArabic-Medium.ttf'), font('Plex', 600, 'IBMPlexSansArabic-SemiBold.ttf')])
P = {
 'home': '<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/>', 'map': '<path d="M9 4L3.5 6.5v13L9 17l6 3 5.5-2.5v-13L15 7zM9 4v13M15 7v13"/>',
 'cal': '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8 3v4M16 3v4"/>', 'inbox': '<path d="M4 13l2.5-8h11L20 13v6H4zM4 13h5l1 3h4l1-3h5"/>',
 'today': '<circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/>', 'club': '<circle cx="9" cy="8" r="3"/><path d="M3.5 19c0-3.500 2.500-5.500 5.500-5.500s5.500 2 5.500 5.500M16 5.500a3 3 0 010 5.500M17.500 14c2 .7 3 2.400 3 5"/>',
 'review': '<rect x="5" y="4" width="14" height="17" rx="2"/><path d="M9 12.500l2 2 4-4"/>', 'search': '<circle cx="11" cy="11" r="6"/><path d="M15.500 15.500L20 20"/>',
 'scan': '<path d="M4 8V5a1 1 0 011-1h3M16 4h3a1 1 0 011 1v3M20 16v3a1 1 0 01-1 1h-3M8 20H5a1 1 0 01-1-1v-3M8 8h3v3H8zM13 13h3v3h-3z"/>',
 'chev': '<path d="M14 6l-6 6 6 6"/>', 'down': '<path d="M7 10l5 5 5-5"/>', 'back': '<path d="M5 12h14M13 6l6 6-6 6"/>', 'warn': '<path d="M12 4l9 16H3zM12 10v4M12 17v.1"/>'}
ic = lambda n, s=24: f'<svg class="i" width="{s}" height="{s}" viewBox="0 0 24 24" aria-hidden="true">{P[n]}</svg>'
n = lambda s: f'<bdi>{s}</bdi>'
btn = lambda t, i='', c='': f'<div class="btn {c}">{ic(i,20) if i else ""}<span>{t}</span></div>'
st = lambda t, c: f'<span class="st {c}">{t}</span>'
def tabs(role, on=0):
    T = {'s': [('home','الرئيسية'),('map','الخريطة'),('cal','فعالياتي'),('inbox','الوارد')], 'c': [('today','اليوم'),('cal','الفعاليات'),('club','النادي')], 'a': [('review','المراجعة'),('cal','الفعاليات'),('club','الأندية')]}[role]
    return '<nav>' + ''.join(f'<div class="{"on" if k==on else ""}">{ic(i)}<span>{t}</span>{"<b class=cnt>4</b>" if role=="a" and k==0 else ""}</div>' for k,(i,t) in enumerate(T)) + '</nav>'
def top(role, right=''):
    a, w = {'s': ('س','طالب'), 'c': ('أ','نادي الأمن السيبراني'), 'a': ('م','إدارة كلية تكنولوجيا المعلومات')}[role]
    return f'<header><div class="acc"><i>{a}</i><span>{w}</span>{ic("down",18) if role=="c" else ""}</div>{right}</header>'
bar = lambda t='': f'<header class="sub">{ic("back")}<span>{t}</span></header>'
seg = lambda a, b, on=0: f'<div class="seg"><span class="{"on" if on==0 else ""}">{a}</span><span class="{"on" if on==1 else ""}">{b}</span></div>'
def days(big=False):
    D = [('اليوم','24'),('الجمعة','25'),('السبت','26'),('الأحد','27'),('الاثنين','28')]
    return '<div class="days">' + ''.join(f'<div class="{"on" if k==0 else ""}"><small>{d}</small><b>{x}</b></div>' for k,(d,x) in enumerate(D)) + '</div>'
MAP = '<svg class="mini" viewBox="0 0 96 96" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><rect width="96" height="96" class="m0"/><path class="m1" d="M-4 66L100 40M38 -4L58 100"/><rect class="m2" x="8" y="12" width="24" height="34" rx="3"/><rect class="m2" x="60" y="6" width="30" height="26" rx="3"/><rect class="m3" x="58" y="56" width="30" height="26" rx="3"/><rect class="m2" x="10" y="74" width="30" height="18" rx="3"/></svg>'
# Flat stand-ins for posters that clubs would upload themselves.
POST1 = '<svg class="cover" viewBox="0 0 320 170" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><rect width="320" height="170" fill="#1F4B43"/><rect x="176" y="0" width="144" height="170" fill="#E8E0CF"/><path d="M212 48h72v44c0 26-18 40-36 48-18-8-36-22-36-48z" fill="#1F4B43"/><path d="M232 88l12 12 22-24" fill="none" stroke="#E8E0CF" stroke-width="8"/><path d="M28 52h104M28 78h84M28 104h64" stroke="#E8E0CF" stroke-width="10"/></svg>'
POST2 = '<svg class="cover" viewBox="0 0 320 170" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><rect width="320" height="170" fill="#D9643A"/><circle cx="104" cy="92" r="54" fill="#2B2320"/><circle cx="104" cy="92" r="30" fill="#F3E6D3"/><rect x="196" y="38" width="96" height="100" fill="#F3E6D3"/></svg>'
row = lambda t, m, c, s='': f'<div class="row"><div><h3>{t}</h3><p>{m}</p><p>{c}</p></div>{s}</div>'
CY, PR, AR = 'نادي الأمن السيبراني', 'نادي البرمجة', 'نادي الفنون'
T1 = 'مقدمة في الأمن السيبراني'
DESC = 'ورشة عملية للمبتدئين عن حماية الحسابات وكلمات المرور. أحضر حاسوبك المحمول.'

# ---------- A: one lead item, then a quiet list ----------
A = [
 top('s', ic('search')) + f'''<main><section class="lead"><div class="lt"><span>التالية لك</span>{st('تحدث الآن','now')}</div><h1>{T1}</h1><p class="big">حتى {n('3:30')} م، قاعة {n('201')}، المكتبة</p>{btn('سجّل حضورك','scan')}</section>
 {seg('داخل الجامعة','خارج الجامعة')}{days()}<h2 class="first">اليوم</h2>{row('معرض مشاريع التخرج', f'{n("4:00")} م، ركن {n("4")}، المكتبة', PR)}
 <h2>السبت، {n('26')} كانون الأول</h2>{row('ورشة التصوير بالهاتف', f'{n("12:30")} م، قاعة {n("105")}، المكتبة', AR, st('ممتلئة','mut'))}{row('يوم التطوع', f'{n("2:00")} م، الصالة الرياضية', CY)}</main>''' + tabs('s'),
 bar() + f'''<main><h1 class="xl">مقدمة في الأمن السيبراني</h1><p class="who">{CY}</p>
 <section class="panel wh"><div><b>اليوم، الخميس {n('24')} كانون الأول</b><span>{n('1:30')} م إلى {n('3:30')} م</span><b class="sp">قاعة {n('201')}، المكتبة</b><span>الطابق {n('2')}</span><a>عرض على الخريطة</a></div>{MAP}</section>
 <p class="facts">بقي {n('18')} مقعداً. {n('5')} نقاط، وتشمل عذر غياب.</p><h2>عن الفعالية</h2><p class="body">{DESC}</p><h2>الوصول إلى القاعة</h2><p class="body">ادخل من الباب الرئيسي للمكتبة، ثم اصعد الدرج إلى الطابق الثاني.</p></main><footer>{btn('سجّل في الفعالية')}</footer>''',
 top('c') + f'''<main><section class="lead"><div class="lt"><span>فعالية اليوم</span>{st('تحدث الآن','now')}</div><h1>{T1}</h1><p class="big">{n('1:30')} م إلى {n('3:30')} م، قاعة {n('201')}</p><p class="count"><b>{n('12')}</b> حضروا من {n('30')} مسجّلاً</p>{btn('ابدأ تسجيل الحضور','scan')}</section>
 <h2>يحتاج إلى انتباهك</h2>{row('مسابقة اكتشاف الثغرات','رُفضت: موعدها يتعارض مع الامتحانات','عدّلها ثم أرسلها من جديد', st('مرفوضة','bad'))}{row('زيارة مختبر الشبكات','بانتظار موافقة الكلية منذ يومين','الأحد القادم', st('بانتظار الموافقة','wait'))}{row('أساسيات لينكس','ينقصها المكان والموعد','آخر تعديل أمس', st('مسودة','mut'))}</main>''' + tabs('c'),
 top('a') + f'''<main><h1 class="xl">{n('4')} طلبات تنتظر قرارك</h1><section class="lead"><div class="lt"><span>وصل قبل {n('3')} أيام</span>{st('موعدها غداً','wait')}</div><h1>ورشة كتابة السيرة الذاتية</h1><p class="big">الجمعة {n('25')}، {n('11:00')} ص، قاعة {n('201')}</p><p class="who">{PR}</p>{btn('راجع الطلب')}</section>
 <h2>بعدها</h2>{row('زيارة مختبر الشبكات','الأحد 27، قاعة 310', f'{CY}، قبل يومين')}{row('هاكاثون المدن الذكية','فعالية خارج الجامعة', f'اقترحها {PR}، أمس')}{row('بلاغ: رابط لا يعمل','ملتقى التوظيف التقني','قبل ساعتين')}</main>''' + tabs('a'),
 top('s') + f'''<main><h1 class="xl">فعالياتي</h1>{seg('القادمة','حضرتها',1)}<p class="total"><b>{n('15')}</b> نقطة مسجّلة في التطبيق</p><p class="who">تُحتسب في الجامعة بعد تسليم النموذج الورقي.</p>
 <h2>لم تُسلّمها بعد</h2><section class="lead tight"><h1>معرض مشاريع التخرج</h1><p class="big">الاثنين {n('21')} كانون الأول، {n('5')} نقاط</p>{btn('بيانات النموذج الورقي','','sec')}</section><h2>سلّمتها</h2>{row('مناظرة الذكاء الاصطناعي', f'{n("14")} كانون الأول، {n("5")} نقاط', PR)}{row('حملة زراعة الأشجار', f'{n("2")} كانون الأول، {n("5")} نقاط', CY)}</main>''' + tabs('s',2)]
# ---------- B: covers and posters, one event at a time ----------
def poster(t, m, c, cover='', s=''):
    face = f'<div class="face">{cover}</div><h3>{t}</h3>' if cover else f'<div class="face txt"><h1>{t}</h1></div>'
    return f'<article>{face}<p>{m}</p><p>{c}</p>{s}</article>'
B = [
 top('s', ic('search')) + f'''<main><section class="slim"><div><b>{T1}</b><span>تحدث الآن، قاعة {n('201')}</span></div><div class="btn sm"><span>سجّل حضورك</span></div></section>{seg('داخل الجامعة','خارج الجامعة')}{days()}
 {poster('ورشة التصوير بالهاتف', f'اليوم {n("4:00")} م، قاعة {n("105")}، المكتبة', AR, POST2)}{poster('معرض مشاريع التخرج', f'اليوم {n("4:00")} م، ركن {n("4")}، المكتبة', PR)}</main>''' + tabs('s'),
 f'''<div class="hero">{POST1}<div class="round">{ic('back')}</div></div><main class="pull"><h1 class="xl">{T1}</h1><p class="who">{CY}</p><div class="two"><div><small>متى</small><b>اليوم {n('1:30')} م</b><span>حتى {n('3:30')} م</span></div><div><small>أين</small><b>قاعة {n('201')}</b><span>المكتبة، الطابق {n('2')}</span></div></div><p class="facts">بقي {n('18')} مقعداً. {n('5')} نقاط، وتشمل عذر غياب.</p><h2>عن الفعالية</h2><p class="body">{DESC}</p></main><footer>{btn('سجّل في الفعالية')}</footer>''',
 top('c') + f'''<main><div class="face">{POST1}</div><div class="lt mt">{st('تحدث الآن','now')}</div><h1>{T1}</h1><p class="big">حتى {n('3:30')} م، قاعة {n('201')}</p><div class="hall"><b>{n('12')}</b><span>حضروا<br>من {n('30')} مسجّلاً</span></div>{btn('ابدأ تسجيل الحضور','scan')}<h2>يحتاج إلى انتباهك</h2><div class="pair"><div class="tile">{st('مرفوضة','bad')}<b>مسابقة اكتشاف الثغرات</b></div><div class="tile">{st('مسودة','mut')}<b>أساسيات لينكس</b></div></div></main>''' + tabs('c'),
 top('a') + f'''<main><div class="pager"><b>الطلب {n('1')} من {n('4')}</b><span>وصل قبل {n('3')} أيام</span></div><div class="face txt"><h1>ورشة كتابة السيرة الذاتية</h1></div><p class="who ltr">CV writing workshop</p><div class="two"><div><small>متى</small><b>الجمعة {n('25')}، {n('11:00')} ص</b><span>حتى {n('1:00')} م</span></div><div><small>أين</small><b>قاعة {n('201')}</b><span>المكتبة، {n('40')} مقعداً</span></div></div><p class="alert">{ic('warn',20)}<span>القاعة محجوزة لفعالية أخرى حتى {n('11:30')} ص</span></p><p class="body">خطوات كتابة سيرة ذاتية واضحة، مع مراجعة فردية لكل طالب.</p></main><footer class="up"><div class="duo">{btn('رفض','','sec')}{btn('موافقة')}</div></footer>''' + tabs('a'),
 top('s') + f'''<main><h1 class="xl">فعالياتي</h1>{seg('القادمة','حضرتها',1)}<p class="total"><b>{n('15')}</b> نقطة مسجّلة في التطبيق</p><div class="grid"><div>{'<div class="face">'+POST2+'</div>'}<b>معرض مشاريع التخرج</b><span>{n('5')} نقاط، لم تُسلّم</span></div><div>{'<div class="face">'+POST1+'</div>'}<b>مناظرة الذكاء الاصطناعي</b><span>{n('5')} نقاط، سُلّمت</span></div><div><div class="face txt"><em>حملة زراعة الأشجار</em></div><span>{n('5')} نقاط، سُلّمت</span></div></div></main>''' + tabs('s',2)]
# ---------- C: a board ordered by time, action docked at the thumb ----------
tr = lambda t, a, m, s='', c='': f'<div class="tr {c}"><time>{t}</time><div><h3>{a}</h3><p>{m}</p>{s}</div></div>'
C = [
 top('s', ic('search')) + f'''<main>{seg('داخل الجامعة','خارج الجامعة')}{days()}{tr(n('9:30'),'معرض مشاريع التخرج', f'ركن {n("4")}، المكتبة', st('تحدث الآن','now'))}{tr(n('1:30'),T1, f'قاعة {n("201")}، المكتبة')}{tr(n('4:00'),'ورشة التصوير بالهاتف', f'قاعة {n("105")}، المكتبة', st('ممتلئة','mut'))}{tr(n('5:30'),'بطولة كرة الطاولة','الصالة الرياضية')}{tr(n('6:00'),'أمسية شعرية','مدرج كلية الآداب')}</main><div class="dock"><div><b>{T1}</b><span>تحدث الآن، قاعة {n('201')}</span></div>{btn('سجّل حضورك','scan')}</div>''' + tabs('s'),
 bar() + f'''<main><h1>{T1}</h1><p class="who">{CY}</p><dl><div><dt>التاريخ</dt><dd>الخميس {n('24')} كانون الأول</dd></div><div><dt>الوقت</dt><dd>{n('1:30')} م إلى {n('3:30')} م</dd></div><div><dt>المكان</dt><dd>قاعة {n('201')}، المكتبة<a>الخريطة</a></dd></div><div><dt>المقاعد</dt><dd>بقي {n('18')} من {n('30')}</dd></div><div><dt>النقاط</dt><dd>{n('5')}</dd></div><div><dt>عذر الغياب</dt><dd>تشمل عذر غياب</dd></div></dl><h2>عن الفعالية</h2><p class="body">{DESC}</p></main><footer>{btn('سجّل في الفعالية')}</footer>''',
 top('c') + f'''<main><h1>{T1}</h1><p class="big">قاعة {n('201')}، المكتبة</p><div class="steps">{tr(n('1:15'),'فُتح تسجيل الحضور', f'حضر {n("12")} من {n("30")}','','done')}{tr(n('1:30'),'بدأت الفعالية','جارية الآن', st('تحدث الآن','now'))}{tr(n('3:30'),'تنتهي الفعالية','بعد ساعة و55 دقيقة')}{tr(n('3:45'),'يُغلق تسجيل الحضور','ثم تصدر قائمة الحضور')}</div><h2>يحتاج إلى انتباهك</h2><p class="line"><b>مسابقة اكتشاف الثغرات</b><span>مرفوضة</span></p><p class="line"><b>أساسيات لينكس</b><span>مسودة</span></p></main><div class="dock">{btn('ابدأ تسجيل الحضور','scan')}</div>''' + tabs('c'),
 top('a') + f'''<main><h1 class="xl">المراجعة</h1><div class="tb"><div class="th"><span>الطلب</span><span>الموعد</span><span>ينتظر</span></div><div><span><b>ورشة كتابة السيرة الذاتية</b><i class="w">{ic('warn',16)} تعارض في القاعة</i></span><span>الجمعة {n('25')}</span><span>{n('3')} أيام</span></div><div><span><b>زيارة مختبر الشبكات</b><i>{CY}</i></span><span>الأحد {n('27')}</span><span>يومان</span></div><div><span><b>هاكاثون المدن الذكية</b><i>خارج الجامعة</i></span><span>{n('3')} كانون الثاني</span><span>يوم</span></div><div><span><b>بلاغ: رابط لا يعمل</b><i>ملتقى التوظيف التقني</i></span><span></span><span>ساعتان</span></div></div></main>''' + tabs('a'),
 top('s') + f'''<main><h1 class="xl">فعالياتي</h1>{seg('القادمة','حضرتها',1)}<div class="tb pts"><div class="th"><span>لم تُسلّمها بعد</span><span>نقاط</span></div><div><span><b>معرض مشاريع التخرج</b><i>الاثنين {n('21')} كانون الأول</i></span><span>{n('5')}</span></div><div class="th"><span>سلّمتها</span><span>نقاط</span></div><div><span><b>مناظرة الذكاء الاصطناعي</b><i>{n('14')} كانون الأول</i></span><span>{n('5')}</span></div><div><span><b>حملة زراعة الأشجار</b><i>{n('2')} كانون الأول</i></span><span>{n('5')}</span></div><div class="sum"><span><b>المجموع</b></span><span>{n('15')}</span></div></div><p class="who">تُحتسب في الجامعة بعد تسليم النموذج الورقي.</p></main>''' + tabs('s',2)]

names = ['Home', 'Event details', 'Club: Today', 'Admin: Review', 'My Events: Attended']
about = {
 'a': ('A. First things first', 'One item leads every screen, with its button. The rest is a quiet list, with space between groups.', 'Clear in one look. Works with no pictures. Same idea for students, clubs and admins.', 'Shows fewer events before scrolling than C.'),
 'b': ('B. Posters', 'Each event is a large picture from the club, or its title set large. Admins see one request at a time.', 'The most colourful. Rewards clubs that make good covers.', 'Only about two events fit on a screen. Looks plain if clubs add no covers. Next up becomes a small strip.'),
 'c': ('C. The board', 'Ordered by time, like a departures board. The main action stays docked at the bottom, near the thumb.', 'Shows the most at once. Best for a busy day and for admins with many requests.', 'Closest to the old time list. The dock covers content when text is very large.')}
sect = ''.join(f'<section class="dir" id="{k}"><h2>{about[k][0]}</h2><p class="idea">{about[k][1]}</p><p class="pc"><b>Good:</b> {about[k][2]}<br><b>Weak:</b> {about[k][3]}</p><div class="phones">' + ''.join(f'<figure><figcaption>{names[i]}</figcaption><div class="ph {k}" dir="rtl" lang="ar">{s}</div></figure>' for i, s in enumerate(S)) + '</div></section>' for k, S in (('a',A),('b',B),('c',C)))

# ---------- Icons, drawn on Android's 108 grid ----------
INK, GOLD, PAPER = '#10203F', '#F0B557', '#F7F4EC'
ICONS = {
 'door': ('1. The open door', 'A doorway with light falling out of it: something is on, come in.', INK, GOLD, '<path d="M46 25h20a2 2 0 012 2v36H44V27a2 2 0 012-2z"/><path d="M44 67h24L56 81H34z"/>'),
 'court': ('2. The courtyard', 'Four buildings around an open space, and the paths between them: where people meet.', PAPER, INK, '<path fill-rule="evenodd" d="M38 28h13v15a11.500 11.500 0 00-8 8H28V38a10 10 0 0110-10zM57 28h13a10 10 0 0110 10v13H65a11.500 11.500 0 00-8-8zM80 57v13a10 10 0 01-10 10H57V65a11.500 11.500 0 008-8zM51 80H38a10 10 0 01-10-10V57h15a11.500 11.500 0 008 8z"/>'),
 'steps': ('3. The steps', 'Campus steps with someone sitting on them, waiting for friends or for the next event.', GOLD, INK, '<g transform="translate(7.400 6.500) scale(.86)"><path d="M27 78V66a3 3 0 013-3h13V52a3 3 0 013-3h14V38a3 3 0 013-3h15a3 3 0 013 3v40a3 3 0 01-3 3H30a3 3 0 01-3-3z"/><circle cx="51" cy="38" r="7.500"/></g>')}
def svg(k, size, mask='sq', mono=None, attr=''):
    _, _, bg, fg, d = ICONS[k]
    if mono: return f'<svg width="{size}" height="{size}" viewBox="18 18 72 72" {attr}><g fill="{mono}">{d}</g></svg>'
    shape = {'sq': '<rect x="18" y="18" width="72" height="72" rx="18"', 'round': '<circle cx="54" cy="54" r="36"', 'square': '<rect x="18" y="18" width="72" height="72" rx="6"'}[mask]
    return f'<svg width="{size}" height="{size}" viewBox="18 18 72 72" {attr}>{shape} fill="{bg}"/><g fill="{fg}">{d}</g></svg>'
for k, v in ICONS.items():
    (H.parent / 'icons' / f'{k}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108"><rect width="108" height="108" fill="{v[2]}"/><g fill="{v[3]}">{v[4]}</g></svg>\n')
    (H.parent / 'icons' / f'{k}-mono.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108"><g fill="#000">{v[4]}</g></svg>\n')
icons = ''.join(f'''<article class="ico"><h3>{v[0]}</h3><p>{v[1]}</p>{svg(k,512,attr='class="huge" role="img" aria-label="App icon idea"')}
<div class="strip light"><span>{svg(k,48)}<small>48</small></span><span>{svg(k,24)}<small>24</small></span><span>{svg(k,48,mono="#14171F")}<small>One colour</small></span><span>{svg(k,24,mono="#14171F")}<small>24</small></span><span>{svg(k,48,"round")}<small>Round</small></span><span>{svg(k,48,"square")}<small>Square</small></span></div>
<div class="strip dark"><span>{svg(k,48)}<small>48</small></span><span>{svg(k,24)}<small>24</small></span><span>{svg(k,48,mono="#F2F3F5")}<small>One colour</small></span><span>{svg(k,24,mono="#F2F3F5")}<small>24</small></span><span>{svg(k,48,"round")}<small>Round</small></span><span>{svg(k,48,"square")}<small>Square</small></span></div></article>''' for k, v in ICONS.items())

css = (H / 'style.css').read_text()
html = f'''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Campus Events: choose a direction</title><style>{fonts}{css}</style>
<body><div class="page"><div class="intro"><h1>Choose a direction and an icon</h1><p>Three ways to lay out the app, each on the same five screens. The content is sample data. Colours are nearly the same on purpose, so you can compare the layout.</p><p><b>My recommendation: A, with the steps icon.</b> A works for all three roles, does not depend on pictures, and has the most room for large text. The steps show a person and a place, and stay clear at small sizes.</p><nav class="jump"><a href="#a">A. First things first</a><a href="#b">B. Posters</a><a href="#c">C. The board</a><a href="#icons">Icons</a><button id="t" type="button" aria-pressed="false">Show dark mode</button></nav></div>{sect}
<section class="dir" id="icons"><h2>App icon</h2><p class="idea">Three ideas, two colours each. None uses the university’s blue, a seal or rays, so they do not look official.</p><div class="icons">{icons}</div></section></div>
<script>const b=document.getElementById('t');b.onclick=()=>{{const d=document.body.classList.toggle('dk');b.textContent=d?'Show light mode':'Show dark mode';b.setAttribute('aria-pressed',d)}};if(location.hash=='#dark')b.click()</script></body></html>'''
(H / 'index.html').write_text(html)
print('ok', len(html) // 1024, 'KB')
