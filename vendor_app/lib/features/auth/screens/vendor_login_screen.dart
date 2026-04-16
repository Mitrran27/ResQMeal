// lib/features/auth/screens/vendor_login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/vendor_auth_provider.dart';

class VendorLoginScreen extends ConsumerStatefulWidget {
  const VendorLoginScreen({super.key});
  @override ConsumerState<VendorLoginScreen> createState() => _State();
}

class _State extends ConsumerState<VendorLoginScreen> {
  final _key = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    try {
      await ref.read(vendorAuthProvider.notifier).login(_emailCtrl.text.trim(), _passCtrl.text);
      if (mounted) context.go('/dashboard');
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(vendorAuthProvider).error ?? 'Login failed'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(vendorAuthProvider).isLoading;
    return Scaffold(
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 32),
        Center(child: Column(children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.orange400, AppColors.yellow400]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(child: Text('🏪', style: TextStyle(fontSize: 38))),
          ),
          const SizedBox(height: 12),
          RichText(text: const TextSpan(children: [
            TextSpan(text: 'ResQ', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 28, color: AppColors.green500)),
            TextSpan(text: 'Meal', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 28, color: AppColors.orange400)),
          ])),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.orange50, borderRadius: BorderRadius.circular(100)),
            child: const Text('Vendor Portal', style: TextStyle(color: AppColors.orange400, fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ])),
        const SizedBox(height: 40),
        const Text('Vendor Sign In', style: AppText.h2),
        const SizedBox(height: 4),
        const Text('Manage your listings and rescue food from waste', style: TextStyle(color: AppColors.gray600)),
        const SizedBox(height: 28),
        Form(key: _key, child: Column(children: [
          TextFormField(
            controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Business Email', prefixIcon: Icon(Icons.email_outlined)),
            validator: (v) => v == null || !v.contains('@') ? 'Enter valid email' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passCtrl, obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure)),
            ),
            validator: (v) => v == null || v.length < 6 ? 'Password required' : null,
          ),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange400),
            onPressed: loading ? null : _submit,
            child: loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Sign In'),
          )),
        ])),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text("New vendor? ", style: TextStyle(color: AppColors.gray600)),
          GestureDetector(onTap: () => context.push('/register'), child: const Text('Register your store', style: TextStyle(color: AppColors.orange400, fontWeight: FontWeight.w800))),
        ]),
      ]))),
    );
  }
}
