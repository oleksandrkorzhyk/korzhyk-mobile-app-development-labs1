// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/device_card.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth >= 900
        ? 4
        : screenWidth >= 600
        ? 3
        : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartHome — Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Профіль',
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Вітаємо, Олександре!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Стан підключених IoT-пристроїв',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: const [
                  DeviceCard(
                    title: 'Освітлення',
                    subtitle: 'Вітальня',
                    icon: Icons.lightbulb_outline,
                    isActive: true,
                    value: '85% яскравості',
                  ),
                  DeviceCard(
                    title: 'Термостат',
                    subtitle: 'Спальня',
                    icon: Icons.thermostat_outlined,
                    isActive: true,
                    value: '22.5 °C',
                  ),
                  DeviceCard(
                    title: 'Кондиціонер',
                    subtitle: 'Кухня',
                    icon: Icons.ac_unit,
                    isActive: false,
                    value: 'Вимкнено',
                  ),
                  DeviceCard(
                    title: 'Розумна розетка',
                    subtitle: 'Робочий стіл',
                    icon: Icons.power_outlined,
                    isActive: true,
                    value: '142 Вт',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
