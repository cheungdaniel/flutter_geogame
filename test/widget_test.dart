import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start screen shows the programme and the start button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const CityHuntApp());
    await tester.pumpAndSettle();

    expect(find.text(HuntCopy.organiserName), findsOneWidget);
    expect(find.text(HuntCopy.appTitle), findsOneWidget);
    expect(find.text(HuntCopy.start), findsOneWidget);
    expect(find.text(HuntCopy.routeLine), findsOneWidget);

    await tester.tap(find.text(HuntCopy.start));
    await tester.pumpAndSettle();
    expect(find.text(HuntCopy.registerTitle), findsOneWidget);
    expect(find.text(HuntCopy.nameLabel), findsOneWidget);
    expect(find.text(HuntCopy.schoolLabel), findsOneWidget);
  });
}
