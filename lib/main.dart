// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/local_auth_repository.dart';
import 'package:flutter_application_1/data/repositories/local_device_repository.dart';
import 'package:flutter_application_1/data/repositories/remote_device_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/screens/main_screen.dart';
import 'package:flutter_application_1/screens/registration_screen.dart';
import 'package:flutter_application_1/screens/user_profile_screen.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_application_1/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final IAuthRepository authRepository = LocalAuthRepository();
  final localCache = LocalDeviceRepository();
  final IDeviceRepository deviceRepository = RemoteDeviceRepository(
    cache: localCache,
  );
  final networkService = NetworkService();
  final mqttService = MqttService();
  final currentUser = await authRepository.getCurrentUser();

  runApp(
    SmartHomeApp(
      authRepository: authRepository,
      deviceRepository: deviceRepository,
      networkService: networkService,
      mqttService: mqttService,
      initialRoute: currentUser != null ? '/main' : '/login',
    ),
  );
}

class SmartHomeApp extends StatelessWidget {
  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;
  final NetworkService networkService;
  final MqttService mqttService;
  final String initialRoute;

  const SmartHomeApp({
    required this.authRepository,
    required this.deviceRepository,
    required this.networkService,
    required this.mqttService,
    this.initialRoute = '/login',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartHome — Коржик Олександр',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      routes: {
        '/login': (_) => LoginScreen(
          authRepository: authRepository,
          networkService: networkService,
        ),
        '/register': (_) => RegistrationScreen(authRepository: authRepository),
        '/main': (_) => MainScreen(
          authRepository: authRepository,
          deviceRepository: deviceRepository,
          networkService: networkService,
          mqttService: mqttService,
        ),
        '/profile': (_) => UserProfileScreen(authRepository: authRepository),
      },
    );
  }
}
