import 'package:flutter_test/flutter_test.dart';
import 'package:kkh_diary/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KkhDiaryApp());
    await tester.pumpAndSettle();

    expect(find.text('오늘'), findsOneWidget);
    expect(find.text('캘린더'), findsOneWidget);
    expect(find.text('통계'), findsOneWidget);
  });
}
