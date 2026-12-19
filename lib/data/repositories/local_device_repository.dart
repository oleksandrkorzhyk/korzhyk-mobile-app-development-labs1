import 'dart:convert';

import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDeviceRepository implements IDeviceRepository {
  static const String _devicesKey = 'smart_home_devices';

  @override
  Future<List<DeviceModel>> getDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_devicesKey);
    if (raw == null) {
      return const [
        DeviceModel(
          id: '1',
          title: 'Освітлення',
          room: 'Вітальня',
          isActive: true,
          value: '85% яскравості',
        ),
        DeviceModel(
          id: '2',
          title: 'Термостат',
          room: 'Спальня',
          isActive: true,
          value: '22.5 °C',
        ),
      ];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addDevice(DeviceModel device) async {
    final devices = await getDevices();
    await _save([...devices, device]);
  }

  @override
  Future<void> updateDevice(DeviceModel device) async {
    final devices = await getDevices();
    final updated = [for (final d in devices) d.id == device.id ? device : d];
    await _save(updated);
  }

  @override
  Future<void> deleteDevice(String id) async {
    final devices = await getDevices();
    final updated = devices.where((d) => d.id != id).toList();
    await _save(updated);
  }

  Future<void> saveAll(List<DeviceModel> devices) => _save(devices);
  Future<void> _save(List<DeviceModel> devices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _devicesKey,
      jsonEncode(devices.map((d) => d.toJson()).toList()),
    );
  }
}
