// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/user_model.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/responsive_container.dart';

class UserProfileScreen extends StatefulWidget {
  final IAuthRepository authRepository;

  const UserProfileScreen({required this.authRepository, super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await widget.authRepository.getCurrentUser();
    if (!mounted) return;
    setState(() => _user = user);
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
            child: Column(
              children: [
                const SizedBox(height: 16),
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.primary,
                  child: Icon(Icons.person, size: 52, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  _user?.fullName ?? 'Гість',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _user?.email ?? 'Не авторизовано',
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
                  onPressed: _confirmLogout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
