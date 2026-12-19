// ignore: deprecated_member_use
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/domain/models/user_model.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/services/mqtt_service.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/device_card.dart';
import 'package:flutter_application_1/widgets/device_dialog.dart';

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
  List<DeviceModel> _devices = [];
  UserModel? _user;
  bool _isLoading = true;
  bool _isOnline = true;
  bool _mqttConnected = false;
  String _liveTemp = 'Очікування...';

  StreamSubscription<bool>? _netSub;
  StreamSubscription<String>? _tempSub;
  StreamSubscription<bool>? _mqttSub;

  @override
  void initState() {
    super.initState();
    _initStreamsAndData();
  }

  Future<void> _initStreamsAndData() async {
    final online = await widget.networkService.hasConnection();
    if (!mounted) return;
    setState(() => _isOnline = online);

    _netSub = widget.networkService.onStatusChanged.listen((status) {
      if (!mounted) return;
      setState(() => _isOnline = status);
      if (status) widget.mqttService.connect();
    });

    _mqttSub = widget.mqttService.connectionStream.listen((connected) {
      if (!mounted) return;
      setState(() => _mqttConnected = connected);
    });

    _tempSub = widget.mqttService.temperatureStream.listen((payload) {
      if (!mounted) return;
      setState(() => _liveTemp = '$payload °C');
    });

    await _loadData();
    if (online) {
      await widget.mqttService.connect();
    }
  }

  @override
  void dispose() {
    _netSub?.cancel();
    _tempSub?.cancel();
    _mqttSub?.cancel();
    widget.mqttService.disconnect();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await widget.authRepository.getCurrentUser();
    final devices = await widget.deviceRepository.getDevices();
    if (!mounted) return;
    setState(() {
      _user = user;
      _devices = devices;
      _isLoading = false;
    });
  }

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
    await _loadData();
  }

  Future<void> _delete(String id) async {
    await widget.deviceRepository.deleteDevice(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cols = width >= 900 ? 4 : (width >= 600 ? 3 : 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartHome — Dashboard'),
        actions: [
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
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: const Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Немає інтернету — режим обмеженої функціональності',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Вітаємо, ${_user?.fullName ?? 'користувачу'}!',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _mqttConnected
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.thermostat,
                                color: _mqttConnected
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'MQTT: sensor/temperature',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _mqttConnected
                                          ? 'Брокер підключено'
                                          : 'Очікування підключення...',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _liveTemp,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _devices.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.9,
                              ),
                          itemBuilder: (_, i) {
                            final d = _devices[i];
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
