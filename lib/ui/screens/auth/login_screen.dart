import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/theme.dart';
import '../../../state/session_controller.dart';
import '../../widgets/form_bits.dart';
import 'register_screen.dart';

/// `POST /api/auth/login` — the server accepts either an email or a phone in
/// the same field, so the UI asks for one "email or mobile" value.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  bool _obscure = true;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _fieldErrors = const {};
    });
    if (!_form.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await context.read<SessionController>().signIn(
        identifier: _identifier.text,
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _fieldErrors = e.errors;
        _busy = false;
      });
    }
  }

  Future<void> _forgotPassword() async {
    final controller = TextEditingController(text: _identifier.text);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('পাসওয়ার্ড রিসেট'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'আপনার ইমেইল বা মোবাইল নম্বর দিন, রিসেট নির্দেশনা পাঠানো হবে।',
              style: AppType.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'ইমেইল বা মোবাইল'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('পাঠান'),
          ),
        ],
      ),
    );

    if (value == null || value.isEmpty || !mounted) return;
    final session = context.read<SessionController>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final isEmail = value.contains('@');
      await session.forgotPassword(
        email: isEmail ? value : null,
        phone: isEmail ? null : value,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('নির্দেশনা পাঠানো হয়েছে।')),
      );
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.huge,
            ),
            children: [
              Text('আবার স্বাগতম', style: AppType.display),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'অর্ডার ট্র্যাক করতে ও দ্রুত চেকআউট করতে লগইন করুন।',
                style: AppType.body,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_error != null) ErrorBanner(message: _error!),
              TextFormField(
                controller: _identifier,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'ইমেইল বা মোবাইল',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  errorText: _fieldErrors['email'] ?? _fieldErrors['phone'],
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'ইমেইল বা মোবাইল নম্বর দিন'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'পাসওয়ার্ড',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  errorText: _fieldErrors['password'],
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'পাসওয়ার্ড দিন' : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy ? null : _forgotPassword,
                  child: const Text('পাসওয়ার্ড ভুলে গেছেন?'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const ButtonSpinner()
                    : const Text('লগইন করুন'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('অ্যাকাউন্ট নেই?', style: AppType.bodySmall),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final done = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                            if (done == true && context.mounted) {
                              Navigator.of(context).pop(true);
                            }
                          },
                    child: const Text('রেজিস্টার করুন'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
