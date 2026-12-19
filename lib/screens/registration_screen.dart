// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/user_model.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/custom_text_field.dart';
import 'package:flutter_application_1/widgets/responsive_container.dart';

class RegistrationScreen extends StatefulWidget {
  final IAuthRepository authRepository;

  const RegistrationScreen({required this.authRepository, super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _isLoading = false;
  String? _nameErr;
  String? _emailErr;
  String? _passErr;
  String? _confirmErr;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    final hasDigits = RegExp(r'\d').hasMatch(name);
    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

    setState(() {
      _nameErr = name.isEmpty
          ? 'Введіть ім’я'
          : (hasDigits ? 'Ім’я не повинно містити цифр' : null);
      _emailErr = emailOk ? null : 'Введіть коректний email (з @ і доменом)';
      _passErr = pass.length < 8 ? 'Пароль мінімум 8 символів' : null;
      _confirmErr = pass != confirm ? 'Паролі не співпадають' : null;
    });

    if (_nameErr != null ||
        _emailErr != null ||
        _passErr != null ||
        _confirmErr != null) {
      return;
    }

    setState(() => _isLoading = true);
    final ok = await widget.authRepository.register(
      UserModel(fullName: name, email: email, password: pass),
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Користувач з таким email вже існує')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Реєстрація')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const Text(
                  'Новий обліковий запис',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _nameCtrl,
                  errorText: _nameErr,
                  label: 'Ім’я та прізвище',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _emailCtrl,
                  errorText: _emailErr,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _passCtrl,
                  errorText: _passErr,
                  label: 'Пароль',
                  icon: Icons.lock_outline,
                  obscureText: true,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _confirmCtrl,
                  errorText: _confirmErr,
                  label: 'Підтвердіть пароль',
                  icon: Icons.lock_reset_outlined,
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  CustomButton(text: 'Зареєструватися', onPressed: _submit),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'Назад до входу',
                    isOutlined: true,
                    onPressed: () => Navigator.pop(context),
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
