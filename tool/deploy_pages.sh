#!/usr/bin/env bash
# ينشر نسخة الويب على GitHub Pages (فرع gh-pages) — بديل مؤقت للنشر التلقائي.
# التشغيل من مجلد المشروع بعد:  flutter build web --release --no-web-resources-cdn --base-href "/noor-wahuda/"
set -euo pipefail
REPO="https://github.com/MohammedAlamer401/noor-wahuda.git"
TMP="$(mktemp -d)"
cp -r build/web/. "$TMP"/
touch "$TMP/.nojekyll"
cd "$TMP"
git init -q -b gh-pages
git add -A
git commit -q -m "Deploy web build"
git remote add origin "$REPO"
git push -f origin gh-pages
echo "https://mohammedalamer401.github.io/noor-wahuda/"
