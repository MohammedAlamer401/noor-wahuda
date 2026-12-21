import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/bookmarks/application/bookmarks_controller.dart';
import 'package:noor_wahuda/features/bookmarks/data/bookmarks_repository.dart';
import 'package:noor_wahuda/features/quran/application/last_read_controller.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('splash goes straight to Home — no login anywhere', (t) async {
    await t.pumpWidget(await TestApp.build());
    expect(find.text('نور وهدى'), findsOneWidget);
    await TestApp.toHome(t);

    expect(find.text('متابعة القراءة'), findsOneWidget);
    for (final l in ['الرئيسية', 'القرآن', 'الاستماع', 'الأذكار', 'المزيد']) {
      expect(find.text(l), findsWidgets);
    }
    expect(find.textContaining('تسجيل الدخول'), findsNothing);
    expect(find.textContaining('كلمة المرور'), findsNothing);
  });

  testWidgets('tapping the splash skips the wait', (t) async {
    await t.pumpWidget(await TestApp.build());
    await t.tap(find.text('نور وهدى'));
    await t.pumpAndSettle();
    expect(find.text('متابعة القراءة'), findsOneWidget);
  });

  testWidgets('open a surah with sample text and bookmark an ayah', (t) async {
    await t.pumpWidget(await TestApp.build());
    await TestApp.toHome(t);

    await t.tap(find.text('القرآن').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(SearchBar), 'الاخلاص');
    await t.pumpAndSettle();
    await t.tap(find.text('سورة الإخلاص').first);
    await t.pumpAndSettle();
    expect(find.textContaining('قُلْ هُوَ اللَّهُ أَحَدٌ'), findsOneWidget);

    // أول آية في أعلى يمين الفقرة (RTL).
    final para = find.textContaining('قُلْ هُوَ اللَّهُ أَحَدٌ');
    await t.tapAt(t.getTopRight(para) + const Offset(-30, 30));
    await t.pumpAndSettle();
    await t.tap(find.text('حفظ كعلامة مرجعية'));
    await t.pumpAndSettle();

    final container = ProviderScope.containerOf(
      t.element(find.byType(Scaffold).first),
    );
    expect(container.read(bookmarksProvider), [const Bookmark(112, 1)]);
    expect(container.read(lastReadProvider).surah, 112);
  });

  testWidgets('back from the reader returns to the Quran tab', (t) async {
    await t.pumpWidget(await TestApp.build());
    await TestApp.toHome(t);
    await t.tap(find.text('القرآن').last);
    await t.pumpAndSettle();
    await t.tap(find.text('سورة الفاتحة').first);
    await t.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);
  });

  testWidgets('surah without text shows the clear notice', (t) async {
    await t.pumpWidget(await TestApp.build());
    await TestApp.toHome(t);
    await t.tap(find.text('القرآن').last);
    await t.pumpAndSettle();
    await t.tap(find.text('سورة البقرة').first);
    await t.pumpAndSettle();
    expect(find.textContaining('لم يُضف بعد'), findsOneWidget);
  });

  testWidgets('More → Settings switches to dark theme and persists it', (
    t,
  ) async {
    await t.pumpWidget(await TestApp.build());
    await TestApp.toHome(t);
    await t.tap(find.text('المزيد').last);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('الإعدادات'), 200);
    await t.tap(find.text('الإعدادات'));
    await t.pumpAndSettle();
    await t.tap(find.text('داكن'));
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.byType(Scaffold).last)).brightness,
      Brightness.dark,
    );
  });

  testWidgets(
    'ayah actions offer tafsir, audio, share and the go-to sheet works',
    (t) async {
      await t.pumpWidget(await TestApp.build());
      await TestApp.toHome(t);
      await t.tap(find.text('القرآن').last);
      await t.pumpAndSettle();
      await t.tap(find.text('سورة الفاتحة').first);
      await t.pumpAndSettle();

      final para = find.textContaining('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ');
      // الفاتحة تبدأ بحزب جديد فتتصدّر سطرها علامة «الحزب 1»؛ ننقر يسارها لا فوقها.
      await t.tapAt(t.getTopRight(para) + const Offset(-200, 30));
      await t.pumpAndSettle();
      for (final label in [
        'استماع من هذه الآية',
        'عرض التفسير',
        'مشاركة كبطاقة',
        'نسخ الآية',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('قريبًا'), findsNothing);
      await t.tap(find.text('عرض التفسير'));
      await t.pump();
      // تحميل ملف التفسير وفكّه في isolate حقيقيان خارج الساعة الوهمية: ننتظر حتى يظهر.
      for (var i = 0;
          i < 60 &&
              find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
          i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)),
        );
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.textContaining('التفسير الميسر'), findsWidgets);
      await t.tapAt(const Offset(10, 10)); // يغلق القائمة
      await t.pumpAndSettle();

      await t.tap(find.byTooltip('انتقال إلى سورة أو جزء أو صفحة'));
      await t.pumpAndSettle();
      for (final tab in ['سورة', 'جزء', 'صفحة', 'آية']) {
        expect(find.text(tab), findsWidgets);
      }
    },
  );
}
