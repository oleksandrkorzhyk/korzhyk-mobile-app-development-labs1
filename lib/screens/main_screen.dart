import 'dart:async';

// ignore: deprecated_member_use
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_application_1/widgets/device_card.dart';
import 'package:flutter_application_1/widgets/device_dialog.dart';
import 'package:flutter_application_1/widgets/mqtt_status_banner.dart';

class MainScreen extends StatefulWidget {
  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;
  final NetworkService networkService;
  final MqttService mqttService;

  const MainScreen({
    required this.authRepository,
    required this.deviceRepository,
    required this.networkService,
    required this.mqttService,
    super.key,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late Future<List<DeviceModel>> _devicesFuture;
  bool _isOnline = true;
  bool _mqttConnected = false;
  String _liveTemp = 'Очікування...';

  StreamSubscription<bool>? _netSub;
  StreamSubscription<String>? _tempSub;
  StreamSubscription<bool>? _mqttSub;

  @override
  void initState() {
    super.initState();
    _devicesFuture = widget.deviceRepository.getDevices();
    _initStreams();
  }

  Future<void> _initStreams() async {
    final online = await widget.networkService.hasConnection();
    if (!mounted) return;
    setState(() => _isOnline = online);

    _netSub = widget.networkService.onStatusChanged.listen((status) {
      if (!mounted) return;
      setState(() => _isOnline = status);
      if (status) widget.mqttService.connect();
    });
    _mqttSub = widget.mqttService.connectionStream.listen((c) {
      if (mounted) setState(() => _mqttConnected = c);
    });
    _tempSub = widget.mqttService.temperatureStream.listen((p) {
      if (mounted) setState(() => _liveTemp = '$p °C');
    });
    if (online) await widget.mqttService.connect();
  }

  @override
  void dispose() {
    _netSub?.cancel();
    _tempSub?.cancel();
    _mqttSub?.cancel();
    widget.mqttService.disconnect();
    super.dispose();
  }

  void _reload() => setState(() {
    _devicesFuture = widget.deviceRepository.getDevices();
  });

  Future<void> _addOrEdit([DeviceModel? existing]) async {
    final result = await showDialog<DeviceModel>(
      context: context,
      builder: (_) => DeviceDialog(initial: existing),
    );
    if (result == null) return;
    if (existing == null) {
      await widget.deviceRepository.addDevice(result);
    } else {
      await widget.deviceRepository.updateDevice(result);
    }
    _reload();
  }

  Future<void> _delete(String id) async {
    await widget.deviceRepository.deleteDevice(id);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final cols = MediaQuery.of(context).size.width >= 900 ? 4 : 2;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartHome — Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEdit(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (!_isOnline)
            Container(
              width: double.infinity,
              color: Colors.red.shade700,
              padding: const EdgeInsets.all(8),
              child: const Text(
                'Офлайн-режим: відображаються закешовані дані',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  MqttStatusBanner(
                    connected: _mqttConnected,
                    temperature: _liveTemp,
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<List<DeviceModel>>(
                    future: _devicesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (snapshot.hasError) {
                        return Text('Помилка: ${snapshot.error}');
                      }
                      final devices = snapshot.data ?? const [];
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: devices.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.9,
                        ),
                        itemBuilder: (_, i) {
                          final d = devices[i];
                          return InkWell(
                            onTap: () => _addOrEdit(d),
                            onLongPress: () => _delete(d.id),
                            child: DeviceCard(
                              title: d.title,
                              subtitle: d.room,
                              icon: Icons.devices_other,
                              isActive: d.isActive,
                              value: d.value,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
