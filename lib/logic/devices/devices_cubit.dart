import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/logic/devices/devices_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DevicesCubit extends Cubit<DevicesState> {
  final IDeviceRepository _repository;

  DevicesCubit(this._repository) : super(const DevicesInitial());

  Future<void> loadDevices() async {
    emit(const DevicesLoading());
    try {
      final devices = await _repository.getDevices();
      emit(DevicesLoaded(devices));
    } catch (e) {
      emit(DevicesError(e.toString()));
    }
  }

  Future<void> addDevice(DeviceModel device) async {
    try {
      await _repository.addDevice(device);
      await loadDevices();
    } catch (e) {
      emit(DevicesError('Помилка додавання: $e'));
    }
  }

  Future<void> updateDevice(DeviceModel device) async {
    try {
      await _repository.updateDevice(device);
      await loadDevices();
    } catch (e) {
      emit(DevicesError('Помилка оновлення: $e'));
    }
  }

  Future<void> deleteDevice(String id) async {
    try {
      await _repository.deleteDevice(id);
      await loadDevices();
    } catch (e) {
      emit(DevicesError('Помилка видалення: $e'));
    }
  }
}
