import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grand_hospital_app/main.dart';

// نقطة بداية اختبارات الواجهة، بتتأكد إن التطبيق بيتبني بشكل سليم
void main() {
  // اختبار تجريبي افتراضي بيتأكد من عمل العداد
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // بناء التطبيق وتشغيل أول فريم
    await tester.pumpWidget(const MyApp());

    // التأكد إن القيمة المبدئية بتساوي 0
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // الضغط على زرار الزيادة وتحديث الواجهة
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // التأكد إن الرقم زاد وبقى 1
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
