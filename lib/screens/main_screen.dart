// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/domain/models/user_model.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/domain/repositories/i_device_repository.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/device_card.dart';
import 'package:flutter_application_1/widgets/device_dialog.dart';

class MainScreen extends StatefulWidget {
  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;

  const MainScreen({
    required this.authRepository,
    required this.deviceRepository,
    super.key,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<DeviceModel> _devices = [];
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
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
      body: _isLoading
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
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _devices.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
    );
  }
}
