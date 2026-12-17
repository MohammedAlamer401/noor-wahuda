import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('reciter sheet shows its header, the add button and Maher', (
    t,
  ) async {
    t.view.physicalSize = const Size(828, 1792);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(await TestApp.build());
    await TestApp.toHome(t);
    await t.tap(find.text('الاستماع').last);
    await t.pumpAndSettle();
    await t.tap(find.text('تغيير'));
    await t.pumpAndSettle();

    final title = find.text('اختر القارئ');
    expect(title, findsOneWidget);
    final top = t.getTopLeft(title).dy;
    final firstReciter = t
        .getTopLeft(find.text('الشيخ محمود خليل الحصري').last)
        .dy;
    // العنوان فوق أول قارئ وبينهما مسافة معقولة (لا فراغ كبير).
    expect(firstReciter - top, lessThan(120));
    expect(find.text('إضافة قارئ'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('الشيخ ماهر المعيقلي'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('الشيخ ماهر المعيقلي'), findsOneWidget);
  });
}
