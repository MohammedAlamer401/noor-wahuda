"""يولّد build/web/sw.js من web/sw.template.js بعد `flutter build web`.

قائمة الملفات المخزَّنة مسبقًا = كل ملفات البناء عدا متغيّرات CanvasKit غير المستخدمة
وملفات الرموز (.symbols) والخرائط، ورقم النسخة = بصمة الأسماء والأحجام، فيتحدّث
عامل الخدمة تلقائيًا كلما تغيّر أي ملف.
"""
import hashlib
import json
import pathlib
import sys

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'build/web')
SKIP_PREFIXES = ('canvaskit/skwasm', 'canvaskit/wimp', 'canvaskit/experimental_webparagraph')
SKIP_SUFFIXES = ('.symbols', '.map')
SKIP_NAMES = {'flutter_service_worker.js', 'sw.js', '.nojekyll', 'privacy.html', 'sw.template.js'}

files = []
for p in sorted(root.rglob('*')):
    if not p.is_file():
        continue
    rel = p.relative_to(root).as_posix()
    if rel in SKIP_NAMES or rel.startswith(SKIP_PREFIXES) or rel.endswith(SKIP_SUFFIXES):
        continue
    files.append((rel, p.stat().st_size))

version = hashlib.sha1(json.dumps(files).encode()).hexdigest()[:10]
names = [f for f, _ in files]
if 'index.html' not in names:
    sys.exit('index.html غير موجود في ' + str(root))

template = pathlib.Path('web/sw.template.js').read_text(encoding='utf-8')
out = template.replace('__VERSION__', version).replace('__FILES__', json.dumps(names, ensure_ascii=False))
(root / 'sw.js').write_text(out, encoding='utf-8')
total = sum(s for _, s in files)
print(f'sw.js: النسخة {version}، {len(names)} ملفًا، {total / 1e6:.1f} ميغابايت')
