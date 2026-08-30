import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/theme.dart';
import '../../../state/session_controller.dart';
import '../../widgets/form_bits.dart';

/// `POST /api/auth/register` — name + password are required, plus at least one
/// of email / phone (the server needs one identifier to log in with later).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _busy = false;
  bool _obscure = true;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _fieldErrors = const {};
    });
    if (!_form.currentState!.validate()) return;

    if (_email.text.trim().isEmpty && _phone.text.trim().isEmpty) {
      setState(() => _error = 'ইমেইল অথবা মোবাইল নম্বর — অন্তত একটি দিন।');
      return;
    }

    setState(() => _busy = true);
    try {
      await context.read<SessionController>().signUp(
        name: _name.text,
        password: _password.text,
        email: _email.text.trim().isEmpty ? null : _email.text,
        phone: _phone.text.trim().isEmpty ? null : _phone.text,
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
              Text('অ্যাকাউন্ট খুলুন', style: AppType.display),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'একবার রেজিস্টার করলেই পরের অর্ডারগুলো আরও দ্রুত।',
                style: AppType.body,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_error != null) ErrorBanner(message: _error!),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'পুরো নাম',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  errorText: _fieldErrors['name'],
                ),
                validator: (v) =>
                    (v == null || v.trim().length < 2) ? 'নাম লিখুন' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'মোবাইল নম্বর',
                  hintText: '01XXXXXXXXX',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: _fieldErrors['phone'],
                ),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return null;
                  final ok = RegExp(r'^01[3-9]\d{8}$').hasMatch(value);
                  return ok ? null : '১১ ডিজিটের সঠিক নম্বর দিন';
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'ইমেইল',
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                  errorText: _fieldErrors['email'],
                ),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return null;
                  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
                  return ok ? null : 'সঠিক ইমেইল দিন';
                },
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
                validator: (v) => (v == null || v.length < 6)
                    ? 'কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _confirm,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'পাসওয়ার্ড আবার দিন',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
                validator: (v) =>
                    v == _password.text ? null : 'দুটি পাসওয়ার্ড মিলছে না',
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const ButtonSpinner()
                    : const Text('রেজিস্টার করুন'),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'রেজিস্টার করলে আপনি শপের শর্তাবলি মেনে নিচ্ছেন।',
                style: AppType.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
