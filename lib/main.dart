// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/di/service_locator.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/logic/auth/auth_cubit.dart';
import 'package:flutter_application_1/logic/connectivity/connectivity_cubit.dart';
import 'package:flutter_application_1/logic/devices/devices_cubit.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/screens/main_screen.dart';
import 'package:flutter_application_1/screens/registration_screen.dart';
import 'package:flutter_application_1/screens/user_profile_screen.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();

  final currentUser = await sl<IAuthRepository>().getCurrentUser();
  runApp(SmartHomeApp(initialRoute: currentUser != null ? '/main' : '/login'));
}

class SmartHomeApp extends StatelessWidget {
  final String initialRoute;

  const SmartHomeApp({this.initialRoute = '/login', super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthCubit(sl<IAuthRepository>(), sl<NetworkService>())
                ..checkSession(),
        ),
        BlocProvider(
          create: (_) => DevicesCubit(sl<IDeviceRepository>())..loadDevices(),
        ),
        BlocProvider(
          create: (_) =>
              ConnectivityCubit(sl<NetworkService>(), sl<MqttService>())
                ..startMonitoring(),
        ),
      ],
      child: MaterialApp(
        title: 'SmartHome — Коржик Олександр',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: initialRoute,
        routes: {
          '/login': (_) => LoginScreen(
            authRepository: sl<IAuthRepository>(),
            networkService: sl<NetworkService>(),
          ),
          '/register': (_) =>
              RegistrationScreen(authRepository: sl<IAuthRepository>()),
          '/main': (_) => const MainScreen(),
          '/profile': (_) => const UserProfileScreen(),
        },
      ),
    );
  }
}
