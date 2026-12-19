// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/logic/auth/auth_cubit.dart';
import 'package:flutter_application_1/logic/auth/auth_state.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/responsive_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  Future<void> _onSecretFlashlightTrigger(BuildContext context) async {
    final result = await MyFlashlightPlugin.toggle();
    if (!context.mounted) return;

    if (!result.supported) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Функція недоступна'),
          content: Text(
            result.message ?? 'Ліхтарик не підтримується на цій платформі.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Зрозуміло'),
            ),
          ],
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message ?? 'Стан ліхтарика змінено')),
    );
  }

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

  Future<void> _confirmLogout() async {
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

    if (confirmed != true) return;
    await widget.authRepository.logout();
    if (!mounted) return;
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
                    GestureDetector(
                      onLongPress: () => _onSecretFlashlightTrigger(context),
                      child: const CircleAvatar(
                        radius: 48,
                        backgroundColor: AppTheme.primary,
                        child: Icon(
                          Icons.person,
                          size: 52,
                          color: Colors.white,
                        ),
                      ),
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
