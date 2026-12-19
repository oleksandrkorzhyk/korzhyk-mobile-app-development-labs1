// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/local_auth_repository.dart';
import 'package:flutter_application_1/data/repositories/local_device_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/screens/main_screen.dart';
import 'package:flutter_application_1/screens/registration_screen.dart';
import 'package:flutter_application_1/screens/user_profile_screen.dart';
import 'package:flutter_application_1/theme/app_theme.dart';

void main() {
  final IAuthRepository authRepository = LocalAuthRepository();
  final IDeviceRepository deviceRepository = LocalDeviceRepository();
  runApp(
    SmartHomeApp(
      authRepository: authRepository,
      deviceRepository: deviceRepository,
    ),
  );
}

class SmartHomeApp extends StatelessWidget {
  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;

  const SmartHomeApp({
    required this.authRepository,
    required this.deviceRepository,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartHome — Коржик Олександр',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (_) => LoginScreen(authRepository: authRepository),
        '/register': (_) => RegistrationScreen(authRepository: authRepository),
        '/main': (_) => MainScreen(
          authRepository: authRepository,
          deviceRepository: deviceRepository,
        ),
        '/profile': (_) => UserProfileScreen(authRepository: authRepository),
      },
    );
  }
}
