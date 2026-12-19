import 'dart:async';

import 'package:flutter_application_1/logic/connectivity/connectivity_state.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConnectivityCubit extends Cubit<ConnectivityState> {
  final NetworkService _networkService;
  final MqttService _mqttService;

  StreamSubscription<bool>? _netSub;
  StreamSubscription<bool>? _mqttSub;
  StreamSubscription<String>? _tempSub;

  ConnectivityCubit(this._networkService, this._mqttService)
    : super(const ConnectivityState());

  Future<void> startMonitoring() async {
    final online = await _networkService.hasConnection();
    emit(state.copyWith(isOnline: online));

    _netSub = _networkService.onStatusChanged.listen((status) {
      emit(state.copyWith(isOnline: status));
      if (status) _mqttService.connect();
    });
    _mqttSub = _mqttService.connectionStream.listen((connected) {
      emit(state.copyWith(mqttConnected: connected));
    });
    _tempSub = _mqttService.temperatureStream.listen((payload) {
      emit(state.copyWith(temperature: '$payload °C'));
    });

    if (online) await _mqttService.connect();
  }

  @override
  Future<void> close() async {
    await _netSub?.cancel();
    await _mqttSub?.cancel();
    await _tempSub?.cancel();
    await _mqttService.disconnect();
    return super.close();
  }
}
