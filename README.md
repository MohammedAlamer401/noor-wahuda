# نور وهدى — القرآن الكريم

تطبيق فلاتر عربي للقرآن الكريم. **بدون تسجيل دخول وبدون إنترنت**؛ كل بيانات المستخدم (آخر موضع، العلامات، الختمة، عدّادات الأذكار، الإعدادات) محفوظة على الجهاز.

التفاصيل والقرارات: [docs/noor_wahuda_spec.md](docs/noor_wahuda_spec.md).

## الحالة

| الميزة | الحالة |
|--------|--------|
| شاشة الإقلاع (من التصميم المعتمد) → الرئيسية مباشرة | ✅ |
| الرئيسية: متابعة القراءة، ورد اليوم، القارئ، اختصارات | ✅ |
| القرآن: السور والأجزاء والبحث في كامل النص، شاشة القراءة وحجم الخط | ✅ |
| العلامات المرجعية، آخر موضع قراءة | ✅ |
| الختمة والورد اليومي (إعادة توزيع تلقائية عند التأخر) | ✅ |
| الأذكار بعدّادات تُصفَّر يوميًا | ✅ (مجموعة أولية) |
| المظهر فاتح/داكن/تلقائي | ✅ |
| الاستماع | ⏳ اختيار القارئ فقط؛ التشغيل بعد حسم المصادر والتراخيص |
| التفسير والترجمة والمشاركة والإشعارات والحفظ | ⏳ مراحل لاحقة |

## نص القرآن

النص الكامل (114 سورة، 6236 آية) من مشروع **تنزيل** (Tanzil، الرسم العثماني v1.1، رخصة CC BY 3.0) في `assets/data/quran.json`، مولَّد من نسخة حرفية محفوظة في `tool/data` بالأمر `dart run tool/build_quran_json.dart` الذي يفشل عند أي اختلاف في عدد الآيات. الإجراء الوحيد على النص فصل البسملة المكرَّرة عن أول آية (تُعرض في رأس السورة). وقورن حرفيًا (هيكل الحروف) بنص Quran.com فتطابقت 6234 آية، والآيتان 12:39 و12:41 خلافهما إملائي معروف. التفاصيل في [assets/data/README.md](assets/data/README.md). خط المصحف: Amiri Quran (OFL). الإسناد ظاهر في التطبيق: المزيد ← «مصدر نص القرآن».

## التشغيل

```powershell
flutter pub get
flutter run
flutter test
```

> المجلد الأب اسمه بحروف عربية، وأداة التحليل (`flutter analyze`) تتعطل على هذا المسار. الحل: وصلة (junction) بمسار إنجليزي ثم التشغيل منها:
> `New-Item -ItemType Junction -Path C:\Dev\links\noor_wahuda -Target "<مسار المشروع>"`
> وفي `android/gradle.properties` فُعِّل `android.overridePathCheck=true` لبناء أندرويد.

## التوزيع (على طريقة «مواعيدي»)

**للتجربة الآن:** نسخة ويب (PWA) تُثبَّت على الشاشة الرئيسية، منشورة على GitHub Pages: https://mohammedalamer401.github.io/noor-wahuda/ — لا حاجة لخادم لأن التطبيق بلا إشعارات. التحديث: `flutter build web --release --no-web-resources-cdn --base-href "/noor-wahuda/"` ثم `bash tool/deploy_pages.sh`. للنشر التلقائي مع كل push انقل `docs/ci/pages.yml` إلى `.github/workflows/` (يلزم أولًا `gh auth refresh -s workflow` لمنح التوكن صلاحية workflow).

**`codemagic.yaml`:**

- **android-apk** — تلقائي مع كل push على `main`: تحليل واختبارات ثم `noor-wahuda-<الإصدار>-<رقم البناء>.apk` (+ `-arm64` و`-armv7`).
- **ios-unsigned** — يدوي: IPA غير موقّع يُثبَّت عبر Sideloadly أو AltStore.
- **ios-testflight** — يدوي، يحتاج حساب Apple Developer ومفتاح App Store Connect باسم `NoorWahuda ASC`.

### قبل النشر على المتاجر (Google Play / App Store)

- [ ] توقيع أندرويد: البناء الحالي موقَّع بمفتاح debug؛ أنشئ keystore حقيقيًا واحفظه وكلمة مروره في مكان آمن (فقده يمنع تحديث التطبيق).
- [ ] توحيد معرّف الحزمة: أندرويد `com.noorwahuda.noor_wahuda` وiOS `com.noorwahuda.noorWahuda`، وبعد أول نشر لا يمكن تغييره.
- [x] نص القرآن الكامل من مصدر موثّق وخط مصحف مرخَّص.
- [x] سياسة الخصوصية (`web/privacy.html` تُنشر مع نسخة الويب)، ووصف المتجرين في `store/store_listing.md`، ولقطات الشاشة 1290×2796 في `store/screenshots/`.
- [x] أيقونة 1024 متجهة بلا تكبير (`assets/brand/app_icon.svg` ← `python tool/generate_icons.py`)، وملفا المتجرين في `store/`.
- [ ] مراجعة النص والأذكار من مختص قبل الإصدار الأول (توصية الدراسة).

## الهيكل

`lib/{app,core,features}` وداخل كل ميزة `{application,data,domain,presentation}` — انظر المواصفات.
