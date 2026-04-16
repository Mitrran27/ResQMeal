// lib/features/auth/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref.read(authProvider.notifier).login(_emailCtrl.text.trim(), _passCtrl.text);
      if (mounted) context.go('/');
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(authProvider).error ?? 'Login failed'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              // Logo
              Center(child: Column(children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.green50, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: AppColors.green500.withOpacity(0.15), blurRadius: 20, offset: const Offset(0,8))],
                  ),
                  child: const Center(child: Text('🍱', style: TextStyle(fontSize: 40))),
                ),
                const SizedBox(height: 12),
                RichText(text: const TextSpan(children: [
                  TextSpan(text: 'ResQ', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 28, color: AppColors.green500)),
                  TextSpan(text: 'Meal', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 28, color: AppColors.orange400)),
                ])),
                const SizedBox(height: 4),
                const Text('Rescue food. Save money. 🌍', style: TextStyle(color: AppColors.gray600, fontSize: 13)),
              ])),
              const SizedBox(height: 40),
              const Text('Welcome back 👋', style: AppText.h2),
              const SizedBox(height: 4),
              const Text('Sign in to discover deals near you', style: TextStyle(color: AppColors.gray600)),
              const SizedBox(height: 28),
              Form(
                key: _formKey,
                child: Column(children: [
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                    validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => v == null || v.length < 6 ? 'Password too short' : null,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: () {}, child: const Text('Forgot password?', style: TextStyle(color: AppColors.green500))),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : const Text('Login'),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              Row(children: [
                const Expanded(child: Divider()), const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: AppColors.gray400))), const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Text('G', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF4285F4))),
                  label: const Text('Continue with Google'),
                ),
              ),
              const SizedBox(height: 32),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text("Don't have an account? ", style: TextStyle(color: AppColors.gray600)),
                GestureDetector(
                  onTap: () => context.push('/register'),
                  child: const Text('Sign up', style: TextStyle(color: AppColors.green500, fontWeight: FontWeight.w800)),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
