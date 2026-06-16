import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tunerio/main.dart';
import 'package:tunerio/services/locale_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Tunerio uygulaması açılır ve tuner görünür',
      (WidgetTester tester) async {
    final localeService = LocaleService();
    await localeService.load();

    await tester.pumpWidget(TunerioApp(localeService: localeService));
    await tester.pumpAndSettle();

    expect(find.text('Guitar Tuner'), findsOneWidget);
    expect(find.text('Tuner'), findsOneWidget);
    expect(find.text('Auto'), findsOneWidget);
  });
}
