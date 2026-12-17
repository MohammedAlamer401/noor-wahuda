"""ينزّل من Quran.com (واجهة v4) توقيت بداية كل آية داخل تلاوة السورة الكاملة، ويحفظه كملفات
assets/data/audio/<reciter>.json حتى لا يعتمد التطبيق على الواجهة وقت التشغيل
(الواجهة معلَّمة بأنها ستُوقَف قريبًا). يتحقق من أن عدد الآيات يطابق بيانات التطبيق
ومن أن رابط الملف يتبع قالبًا واحدًا لكل قارئ.

الاستعمال:  python tool/build_audio_timings.py
"""
import concurrent.futures as cf
import json
import pathlib
import re
import sys
import urllib.request

# مفتاح القارئ في التطبيق -> رقمه في Quran.com
RECITERS = {'husary': 6, 'minshawi': 9, 'afasy': 7, 'basit': 2, 'sudais': 3, 'shuraym': 10, 'shatri': 4}
OUT = pathlib.Path('assets/data/audio')
OUT.mkdir(parents=True, exist_ok=True)
quran = json.loads(pathlib.Path('assets/data/quran.json').read_text(encoding='utf-8'))
# عدد آيات كل سورة من نص التطبيق
counts = {int(k): len(v) for k, v in (quran['surahs'] if 'surahs' in quran else quran).items()} if isinstance(quran, dict) else {}


def get(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'quran-audio-tool/1.0'})
    for attempt in range(4):
        try:
            return json.load(urllib.request.urlopen(req, timeout=40))
        except Exception as e:  # noqa: BLE001
            if attempt == 3:
                raise
    return None


def fetch(rid, ch):
    d = get(f'https://api.quran.com/api/v4/chapter_recitations/{rid}/{ch}?segments=true')['audio_file']
    ts = d['timestamps']
    starts = [t['timestamp_from'] for t in ts]
    return ch, d['audio_url'], starts, ts[-1]['timestamp_to'], [t['verse_key'] for t in ts]


for key, rid in RECITERS.items():
    with cf.ThreadPoolExecutor(8) as ex:
        results = list(ex.map(lambda c: fetch(rid, c), range(1, 115)))
    surahs = {}
    cands = {'{n}', '{nnn}'}
    base = None
    for ch, url, starts, end, keys in results:
        m = re.match(r'^(.*/)(\d+)\.mp3$', url)
        if not m or int(m.group(2)) != ch:
            sys.exit(f'{key}: رابط غير متوقع {url}')
        base = base or m.group(1)
        if m.group(1) != base:
            sys.exit(f'{key}: اختلاف المجلد {m.group(1)}')
        if m.group(2) != str(ch):
            cands.discard('{n}')
        if m.group(2) != '%03d' % ch:
            cands.discard('{nnn}')
        expect = [f'{ch}:{i}' for i in range(1, len(keys) + 1)]
        if keys != expect:
            sys.exit(f'{key}: ترتيب الآيات في السورة {ch} غير متوقع')
        if counts and counts.get(ch) not in (None, len(keys)):
            sys.exit(f'{key}: عدد آيات السورة {ch} = {len(keys)} لا يطابق {counts[ch]}')
        if starts != sorted(starts) or starts[0] != 0:
            sys.exit(f'{key}: توقيت غير مرتّب في {ch}')
        surahs[str(ch)] = starts + [end]
    if not cands:
        sys.exit(f'{key}: لا قالب موحّد للرابط')
    template = base + sorted(cands)[0] + '.mp3'
    (OUT / f'{key}.json').write_text(json.dumps({'url': template, 'surahs': surahs}, separators=(',', ':')), encoding='utf-8')
    print(key, rid, template, 'OK', sum(len(v) - 1 for v in surahs.values()), 'آية')

# قرّاء من mp3quran.net (توقيت ayat_timing): مفتاح القارئ -> (رقم القراءة، مجلد الملفات)
MP3QURAN = {'maher': (102, 'https://cdn.mp3quran.net/audio/maher-muaiqly/r1/')}


def mq_fetch(read, ch):
    rows = get(f'https://mp3quran.net/api/v3/ayat_timing?surah={ch}&read={read}')
    rows = [r for r in rows if r['ayah'] >= 1]
    rows.sort(key=lambda r: r['ayah'])
    return ch, [r['ayah'] for r in rows], [r['start_time'] for r in rows], rows[-1]['end_time']


for key, (read, folder) in MP3QURAN.items():
    with cf.ThreadPoolExecutor(8) as ex:
        results = list(ex.map(lambda c: mq_fetch(read, c), range(1, 115)))
    surahs = {}
    for ch, ayahs, starts, end in results:
        if ayahs != list(range(1, len(ayahs) + 1)):
            sys.exit(f'{key}: ترقيم الآيات غير متصل في {ch}')
        if counts and counts.get(ch) not in (None, len(ayahs)):
            sys.exit(f'{key}: عدد آيات السورة {ch} = {len(ayahs)} لا يطابق {counts[ch]}')
        if starts != sorted(starts):
            sys.exit(f'{key}: توقيت غير مرتّب في {ch}')
        starts[0] = 0  # الآية الأولى تشمل البسملة/الاستعاذة قبلها
        surahs[str(ch)] = starts + [end]
    (OUT / f'{key}.json').write_text(json.dumps({'url': folder + '{nnn}.mp3', 'surahs': surahs}, separators=(',', ':')), encoding='utf-8')
    print(key, read, folder, 'OK', sum(len(v) - 1 for v in surahs.values()), 'آية')
