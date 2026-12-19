import 'dart:async';

// ignore: deprecated_member_use
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/device_model.dart';
import 'package:flutter_application_1/logic/connectivity/connectivity_cubit.dart';
import 'package:flutter_application_1/logic/connectivity/connectivity_state.dart';
import 'package:flutter_application_1/logic/devices/devices_cubit.dart';
import 'package:flutter_application_1/logic/devices/devices_state.dart';
import 'package:flutter_application_1/widgets/device_card.dart';
import 'package:flutter_application_1/widgets/device_dialog.dart';
import 'package:flutter_application_1/widgets/mqtt_status_banner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  Future<void> _openDialog(BuildContext context, [DeviceModel? item]) async {
    final cubit = context.read<DevicesCubit>();
    final result = await showDialog<DeviceModel>(
      context: context,
      builder: (_) => DeviceDialog(initial: item),
    );
    if (result == null) return;
    if (item == null) {
      await cubit.addDevice(result);
    } else {
      await cubit.updateDevice(result);
    }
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
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<DevicesCubit>().loadDevices(),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          BlocBuilder<ConnectivityCubit, ConnectivityState>(
            builder: (_, net) => net.isOnline
                ? const SizedBox.shrink()
                : Container(
                    width: double.infinity,
                    color: Colors.red.shade700,
                    padding: const EdgeInsets.all(8),
                    child: const Text(
                      'Офлайн-режим: відображаються закешовані дані',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  BlocBuilder<ConnectivityCubit, ConnectivityState>(
                    builder: (_, net) => MqttStatusBanner(
                      connected: net.mqttConnected,
                      temperature: net.temperature,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<DevicesCubit, DevicesState>(
                    builder: (context, state) {
                      if (state is DevicesLoading || state is DevicesInitial) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (state is DevicesError) {
                        return Text('Помилка: ${state.message}');
                      }
                      final devices = (state as DevicesLoaded).devices;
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
                            onTap: () => _openDialog(context, d),
                            onLongPress: () =>
                                context.read<DevicesCubit>().deleteDevice(d.id),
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
