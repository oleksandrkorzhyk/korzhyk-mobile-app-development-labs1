// ignore: deprecated_member_use
import 'package:flutter_application_1/data/repositories/local_auth_repository.dart';
import 'package:flutter_application_1/data/repositories/local_device_repository.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Opens LoginScreen and navigates to Registration', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      SmartHomeApp(
        authRepository: LocalAuthRepository(),
        deviceRepository: LocalDeviceRepository(),
      ),
    );

    expect(find.text('SmartHome — Вхід'), findsOneWidget);
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();

    expect(find.text('Реєстрація'), findsOneWidget);
  });
}
