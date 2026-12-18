import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Ekran 2: Kirish / Ro'yxatdan o'tish (lokal, Hive)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _pass = TextEditingController();
  final _passNode = FocusNode();
  bool _register = false;
  bool _hidden = true;

  @override
  void dispose() {
    _name.dispose();
    _pass.dispose();
    _passNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = context.read<AppController>();
    if (_register) {
      await app.register(_name.text, _pass.text);
    } else {
      app.login(_name.text, _pass.text);
    }
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.dim),
        filled: true,
        fillColor: AppColors.darker.withOpacity(0.7),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.dim.withOpacity(0.5), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold, width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return FantasyBackground(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 420,
            child: GamePanel(
              padding: const EdgeInsets.fromLTRB(28, 26, 28, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const TitleText('QAHRAMONLAR JANGI', size: 22),
                  const SizedBox(height: 18),
                  Text(
                    _register ? "RO'YXATDAN O'TISH" : 'KIRISH',
                    style: AppText.title,
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _name,
                    maxLength: 14,
                    style: AppText.body,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => app.clearError(),
                    onSubmitted: (_) => _passNode.requestFocus(),
                    decoration: _decoration('Foydalanuvchi nomi').copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pass,
                    focusNode: _passNode,
                    obscureText: _hidden,
                    style: AppText.body,
                    onChanged: (_) => app.clearError(),
                    onSubmitted: (_) => _submit(),
                    decoration: _decoration(
                      'Parol',
                      suffix: IconButton(
                        icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off,
                            color: AppColors.dim, size: 20),
                        onPressed: () => setState(() => _hidden = !_hidden),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 34,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: app.authError == null
                          ? const SizedBox.shrink()
                          : Text(app.authError!,
                              style: const TextStyle(color: AppColors.crimson, fontSize: 13)),
                    ),
                  ),
                  GameButton(
                    label: _register ? "RO'YXATDAN O'TISH" : 'KIRISH',
                    color: AppColors.emerald,
                    width: double.infinity,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      app.clearError();
                      setState(() => _register = !_register);
                    },
                    child: Text(
                      _register ? 'Hisobim bor — kirish' : "Yangi hisob ochish",
                      style: const TextStyle(color: AppColors.cyan, fontSize: 13),
                    ),
                  ),
                  const Divider(color: Color(0x33FFFFFF)),
                  const SizedBox(height: 8),
                  GameButton(
                    label: 'MEHMON SIFATIDA',
                    icon: Icons.person_outline,
                    ghost: true,
                    height: 44,
                    fontSize: 14,
                    width: double.infinity,
                    onPressed: app.guest,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
