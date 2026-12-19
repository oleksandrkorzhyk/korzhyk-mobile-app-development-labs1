import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/repositories/local_device_repository.dart';
import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';

class RemoteDeviceRepository implements IDeviceRepository {
  final Dio _dio;
  final LocalDeviceRepository _cache;

  RemoteDeviceRepository({required this._cache, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://jsonplaceholder.typicode.com',
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 5),
            ),
          );

  @override
  Future<List<DeviceModel>> getDevices() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/todos',
        queryParameters: {'_limit': 6},
      );

      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300 || response.data == null) {
        throw Exception('Помилка сервера (HTTP $status)');
      }

      final devices = response.data!.map((raw) {
        final map = raw as Map<String, dynamic>;
        final active = map['completed'] as bool? ?? false;
        final words = (map['title'] as String? ?? 'Кімната').split(' ');
        return DeviceModel(
          id: map['id'].toString(),
          title: 'IoT Пристрій #${map['id']}',
          room: words.take(2).join(' '),
          isActive: active,
          value: active ? 'Онлайн' : 'Офлайн',
        );
      }).toList();

      await _cache.saveAll(devices);
      return devices;
    } on DioException catch (_) {
      final cached = await _cache.getDevices();
      if (cached.isNotEmpty) return cached;
      throw Exception('Немає з’єднання з сервером і кеш порожній.');
    } catch (e) {
      final cached = await _cache.getDevices();
      if (cached.isNotEmpty) return cached;
      throw Exception('Не вдалося завантажити пристрої: $e');
    }
  }

  @override
  Future<void> addDevice(DeviceModel device) async {
    await _cache.addDevice(device);
  }

  @override
  Future<void> updateDevice(DeviceModel device) async {
    await _cache.updateDevice(device);
  }

  @override
  Future<void> deleteDevice(String id) async {
    await _cache.deleteDevice(id);
  }
}
