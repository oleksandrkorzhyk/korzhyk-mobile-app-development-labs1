import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  static const String broker = 'broker.hivemq.com';
  static const int port = 1883;
  static const String topic = 'sensor/temperature';

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updatesSub;

  final _temperatureController = StreamController<String>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<String> get temperatureStream => _temperatureController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  Future<void> connect() async {
    if (kIsWeb) {
      _connectionController.add(false);
      return;
    }

    final clientId =
        'smarthome_korzhyk_${DateTime.now().millisecondsSinceEpoch}';
    final client = MqttServerClient(broker, clientId);
    client.port = port;
    client.logging(on: false);
    client.keepAlivePeriod = 20;
    client.onConnected = () => _connectionController.add(true);
    client.onDisconnected = () => _connectionController.add(false);

    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);

    _client = client;

    try {
      await client.connect();
    } catch (_) {
      _connectionController.add(false);
      client.disconnect();
      return;
    }

    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      _connectionController.add(true);
      client.subscribe(topic, MqttQos.atMostOnce);

      await _updatesSub?.cancel();
      _updatesSub = client.updates?.listen((messages) {
        if (messages.isEmpty) return;
        final recMess = messages[0].payload as MqttPublishMessage;
        final payload = MqttPublishPayload.bytesToStringAsString(
          recMess.payload.message,
        );
        _temperatureController.add(payload);
      });
    }
  }

  Future<void> disconnect() async {
    await _updatesSub?.cancel();
    _updatesSub = null;
    _client?.disconnect();
    _client = null;
    _connectionController.add(false);
  }

  void dispose() {
    _updatesSub?.cancel();
    _client?.disconnect();
    _temperatureController.close();
    _connectionController.close();
  }
}
