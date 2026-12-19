import 'package:flutter_application_1/di/service_locator.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Opens LoginScreen and navigates to Registration', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    setupServiceLocator();

    await tester.pumpWidget(const SmartHomeApp());
    expect(find.text('SmartHome — Вхід'), findsOneWidget);

    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Реєстрація'), findsOneWidget);
  });
}
