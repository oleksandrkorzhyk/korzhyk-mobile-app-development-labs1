import 'package:equatable/equatable.dart';

class ConnectivityState extends Equatable {
  final bool isOnline;
  final bool mqttConnected;
  final String temperature;

  const ConnectivityState({
    this.isOnline = true,
    this.mqttConnected = false,
    this.temperature = 'Очікування...',
  });

  ConnectivityState copyWith({
    bool? isOnline,
    bool? mqttConnected,
    String? temperature,
  }) {
    return ConnectivityState(
      isOnline: isOnline ?? this.isOnline,
      mqttConnected: mqttConnected ?? this.mqttConnected,
      temperature: temperature ?? this.temperature,
    );
  }

  @override
  List<Object?> get props => [isOnline, mqttConnected, temperature];
}
