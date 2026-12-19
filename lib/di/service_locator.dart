import 'package:flutter_application_1/data/repositories/local_auth_repository.dart';
import 'package:flutter_application_1/data/repositories/local_device_repository.dart';
import 'package:flutter_application_1/data/repositories/remote_device_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  if (sl.isRegistered<IAuthRepository>()) return;

  sl.registerLazySingleton<IAuthRepository>(() => LocalAuthRepository());
  sl.registerLazySingleton<LocalDeviceRepository>(
    () => LocalDeviceRepository(),
  );
  sl.registerLazySingleton<IDeviceRepository>(
    () => RemoteDeviceRepository(cache: sl<LocalDeviceRepository>()),
  );
  sl.registerLazySingleton<NetworkService>(() => NetworkService());
  sl.registerLazySingleton<MqttService>(() => MqttService());
}
