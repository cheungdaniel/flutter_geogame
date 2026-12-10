import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geogame/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start screen shows the programme and the start button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const CityHuntApp());
    await tester.pumpAndSettle();

    expect(find.text('基督教勵行會安泰服務中心'), findsOneWidget);
    expect(find.text('港島城市定向'), findsOneWidget);
    expect(find.text('開始'), findsOneWidget);

    await tester.tap(find.text('開始'));
    await tester.pumpAndSettle();
    expect(find.text('註冊'), findsOneWidget);
    expect(find.text('姓名'), findsOneWidget);
    expect(find.text('學校'), findsOneWidget);
  });
}
