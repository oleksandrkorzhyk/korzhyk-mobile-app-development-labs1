// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App opens LoginScreen and navigates to Registration', (
    tester,
  ) async {
    await tester.pumpWidget(const SmartHomeApp());

    expect(find.text('SmartHome — Вхід'), findsOneWidget);
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();

    expect(find.text('Реєстрація'), findsOneWidget);
  });

  testWidgets('User can navigate to Dashboard and Profile', (tester) async {
    await tester.pumpWidget(const SmartHomeApp());

    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();

    expect(find.text('SmartHome — Dashboard'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Профіль користувача'), findsOneWidget);
  });
}
