// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/theme/app_theme.dart';

class MqttStatusBanner extends StatelessWidget {
  final bool connected;
  final String temperature;

  const MqttStatusBanner({
    required this.connected,
    required this.temperature,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final color = connected ? Colors.green : Colors.orange;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(Icons.thermostat, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MQTT: sensor/temperature',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  connected ? 'Брокер підключено' : 'Очікування підключення...',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            temperature,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
