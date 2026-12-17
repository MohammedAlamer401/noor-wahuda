"""يولّد كل أيقونات التطبيق من assets/brand/app_icon.svg (متجه، بلا تكبير بكسلي).

التشغيل:  python tool/generate_icons.py
يتطلب: Pillow وGoogle Chrome (لرسم SVG بدقة 1024).
"""
import json, pathlib, subprocess, sys
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
SVG = ROOT / 'assets/brand/app_icon.svg'
TMP = pathlib.Path(__import__('tempfile').gettempdir())
CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'

def render(size=1024):
    html = TMP / '_icon.html'
    out = TMP / '_icon_master.png'
    html.write_text(f'<!doctype html><meta charset="utf-8"><style>html,body{{margin:0}}svg{{display:block;width:{size}px;height:{size}px}}</style>' + SVG.read_text(encoding='utf-8'), encoding='utf-8')
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', f'--window-size={size},{size}',
                    f'--screenshot={out}', html.as_uri()], capture_output=True, timeout=120, check=True)
    return Image.open(out).convert('RGB')

def rounded(img, radius_ratio=.2237):
    s = img.size[0]
    mask = Image.new('L', (s * 4, s * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, s * 4 - 1, s * 4 - 1), radius=int(s * 4 * radius_ratio), fill=255)
    mask = mask.resize((s, s), Image.LANCZOS)
    out = img.convert('RGBA'); out.putalpha(mask); return out

def maskable(img, scale=.8):
    # محتوى الأيقونة داخل المنطقة الآمنة (80%) فوق خلفية بنفس اللون.
    s = img.size[0]
    bg = img.resize((1, 1), Image.LANCZOS).getpixel((0, 0))
    canvas = Image.new('RGB', (s, s), img.getpixel((4, 4)))
    inner = img.resize((int(s * scale),) * 2, Image.LANCZOS)
    canvas.paste(inner, ((s - inner.size[0]) // 2,) * 2)
    return canvas

def save(img, path, size):
    path = ROOT / path
    path.parent.mkdir(parents=True, exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(path)

master = render(1024)
flat = master                  # iOS / المتاجر: مربّع بلا شفافية
round_ = rounded(master)       # أندرويد القديم / الويب / الشعار داخل التطبيق
mask_ = maskable(master)

# الشعار داخل التطبيق
save(round_, 'assets/images/icon-rounded.png', 512)

# أندرويد
for d, s in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(round_, f'android/app/src/main/res/mipmap-{d}/ic_launcher.png', s)

# iOS: الأسماء والأحجام من Contents.json نفسه
ios_dir = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
contents = json.loads((ios_dir / 'Contents.json').read_text(encoding='utf-8'))
for im in contents['images']:
    base = float(im['size'].split('x')[0]); scale = int(im['scale'].rstrip('x'))
    px = round(base * scale)
    flat.resize((px, px), Image.LANCZOS).save(ios_dir / im['filename'])

# الويب
save(round_, 'web/favicon.png', 32)
for s in (192, 512):
    save(round_, f'web/icons/Icon-{s}.png', s)
    save(mask_, f'web/icons/Icon-maskable-{s}.png', s)

# ملفات المتاجر الجاهزة للرفع
save(flat, 'store/icon-1024-appstore.png', 1024)          # App Store: بلا شفافية
save(round_, 'store/icon-512-play.png', 512)              # Google Play
print('ok')
