// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/logic/auth/auth_cubit.dart';
import 'package:flutter_application_1/logic/auth/auth_state.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/responsive_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Підтвердження виходу'),
        content: const Text('Ви дійсно бажаєте вийти з облікового запису?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль користувача')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final user = state is Authenticated ? state.user : null;
                return Column(
                  children: [
                    const SizedBox(height: 16),
                    const CircleAvatar(
                      radius: 48,
                      backgroundColor: AppTheme.primary,
                      child: Icon(Icons.person, size: 52, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.fullName ?? 'Гість',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? 'Не авторизовано',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 28),
                    CustomButton(
                      text: 'Повернутися на Dashboard',
                      isOutlined: true,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Вийти з акаунта',
                      onPressed: () => _confirmLogout(context),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
