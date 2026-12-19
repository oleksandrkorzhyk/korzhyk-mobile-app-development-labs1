// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/custom_text_field.dart';
import 'package:flutter_application_1/widgets/responsive_container.dart';

class LoginScreen extends StatefulWidget {
  final IAuthRepository authRepository;
  final NetworkService networkService;

  const LoginScreen({
    required this.authRepository,
    required this.networkService,
    super.key,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final hasNet = await widget.networkService.hasConnection();
    if (!mounted) return;
    if (!hasNet) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Немає підключення до інтернету. Вхід заблоковано.'),
        ),
      );
      return;
    }

    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заповніть email та пароль')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final user = await widget.authRepository.login(email, pass);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (user != null) {
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Невірний email або пароль')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SmartHome — Вхід')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                const Icon(
                  Icons.home_work_outlined,
                  size: 72,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ласкаво просимо',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passCtrl,
                  label: 'Пароль',
                  icon: Icons.lock_outline,
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  CustomButton(text: 'Увійти', onPressed: _login),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'Створити акаунт',
                    isOutlined: true,
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
