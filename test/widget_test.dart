import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:news_application/app.dart';

void main() {
  testWidgets('يعرض تبويبات التطبيق الأربع ويفتتح على الشائع',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NewsPulseApp());
    await tester.pumpAndSettle();

    expect(find.text('شائع خلال ٢٤ ساعة'), findsOneWidget);
    expect(find.text('شائع'), findsOneWidget);
    expect(find.text('علامة'), findsOneWidget);
    expect(find.text('الأخبار'), findsOneWidget);
    expect(find.text('الاعدادات'), findsOneWidget);
  });

  testWidgets('يعرض تصميم صفحة الأخبار الجديد', (WidgetTester tester) async {
    await tester.pumpWidget(const NewsPulseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الأخبار'));
    await tester.pumpAndSettle();

    expect(find.text('الأخبار'), findsWidgets);
    expect(find.text('جريدة عمان'), findsOneWidget);
    expect(find.text('قناة الجزيرة'), findsOneWidget);
    expect(find.text('اقتصادي'), findsOneWidget);
    expect(find.text('سياسي'), findsOneWidget);
  });

  testWidgets('يبقي تصنيفات الأخبار ظاهرة أثناء التمرير',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NewsPulseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الأخبار'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey<String>('news-tab')),
      const Offset(0, -320),
    );
    await tester.pumpAndSettle();

    final double filterTop = tester.getTopLeft(find.text('اقتصادي')).dy;
    expect(filterTop, greaterThanOrEqualTo(0));
    expect(filterTop, lessThan(180));
  });

  testWidgets('يفتح شيت الاعدادات من الشريط السفلي',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NewsPulseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الاعدادات'));
    await tester.pumpAndSettle();

    expect(find.text('طلال'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
  });
}
