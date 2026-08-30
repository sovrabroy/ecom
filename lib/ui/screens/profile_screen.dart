import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/theme.dart';
import '../../models/models.dart';
import '../../state/session_controller.dart';
import '../widgets/form_bits.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'settings_screen.dart';

/// Account tab. Everything shown here comes from `GET /api/me` (user + counts)
/// and `GET /api/settings` (shop info), both already loaded into
/// [SessionController]. Editing posts back to `POST /api/me` and
/// `POST /api/me/password`.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('অ্যাকাউন্ট', style: AppType.h3),
        actions: [
          IconButton(
            tooltip: 'সেটিংস',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: session.isSignedIn
          ? _SignedIn(session: session)
          : const _GuestBody(),
    );
  }
}
/// Signed-out state: the app stays fully browsable, so this is an invitation
/// rather than a wall.
class _GuestBody extends StatelessWidget {
  const _GuestBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pageAll,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Container(
            height: 84,
            width: 84,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: AppRadius.rLg,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'আপনার অ্যাকাউন্টে ঢুকুন',
          textAlign: TextAlign.center,
          style: AppType.h3,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'প্রোফাইল দেখতে ও পরে অর্ডার করতে লগইন করুন।',
          textAlign: TextAlign.center,
          style: AppType.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          ),
          child: const Text('লগইন'),
        ),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          ),
          child: const Text('নতুন অ্যাকাউন্ট খুলুন'),
        ),
      ],
    );
  }
}
/// Signed-in state: identity card from `/me`, counts from the same payload,
/// then the account actions the API can actually serve.
class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.session});

  final SessionController session;

  Future<void> _refresh(BuildContext context) async {
    try {
      await session.refreshProfile();
    } on ApiException catch (e) {
      if (context.mounted) _toast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = session.user;
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final counts = session.counts;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.huge,
        ),
        children: [
          _IdentityCard(user: user),
          const SizedBox(height: AppSpacing.md),
          _CountsRow(counts: counts),
          const SizedBox(height: AppSpacing.md),
          _MenuGroup(
            children: [
              _MenuTile(
                icon: Icons.edit_outlined,
                label: 'প্রোফাইল সম্পাদনা',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                ),
              ),
              _MenuTile(
                icon: Icons.lock_outline_rounded,
                label: 'পাসওয়ার্ড বদলান',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ChangePasswordScreen(),
                  ),
                ),
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                label: 'সেটিংস ও তথ্য',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context, session),
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text('লগআউট'),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
          ),
        ],
      ),
    );
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _confirmSignOut(
  BuildContext context,
  SessionController session,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('লগআউট করবেন?', style: AppType.section),
      content: Text('আবার ঢুকতে ইমেইল/মোবাইল আর পাসওয়ার্ড লাগবে।',
          style: AppType.bodySmall),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('না'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('হ্যাঁ, লগআউট'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  await session.signOut();
}
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final lines = [user.phone, user.email].whereType<String>().toList();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: AppRadius.rMd,
            ),
            child: Text(
              user.initial,
              style: AppType.h2.copyWith(color: AppColors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: AppType.section),
                for (final line in lines)
                  Text(line, style: AppType.caption),
                if (!user.isActive)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(
                      'অ্যাকাউন্ট স্থগিত',
                      style: AppType.caption.copyWith(color: AppColors.danger),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
/// `counts` straight from `/me`. These are read-only for now: the API has no
/// order/wishlist/address endpoints yet, so tapping them could not open
/// anything real.
class _CountsRow extends StatelessWidget {
  const _CountsRow({required this.counts});

  final UserCounts counts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: AppDecorations.card(),
      child: Row(
        children: [
          _CountCell(label: 'অর্ডার', value: counts.orders),
          const _CountDivider(),
          _CountCell(label: 'উইশলিস্ট', value: counts.wishlist),
          const _CountDivider(),
          _CountCell(label: 'ঠিকানা', value: counts.addresses),
        ],
      ),
    );
  }
}

class _CountCell extends StatelessWidget {
  const _CountCell({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: AppType.h3.copyWith(color: AppColors.primary)),
          Text(label, style: AppType.caption),
        ],
      ),
    );
  }
}

class _CountDivider extends StatelessWidget {
  const _CountDivider();

  @override
  Widget build(BuildContext context) =>
      Container(height: 30, width: 1, color: AppColors.divider);
}
class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: AppSpacing.xxxl),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        height: 34,
        width: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.lavenderSoft,
          borderRadius: AppRadius.rXs,
        ),
        child: Icon(icon, size: 19, color: AppColors.primary),
      ),
      title: Text(label, style: AppType.body),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.inkFaint,
      ),
    );
  }
}
/// `POST /api/me` — name, email, phone. Fields are pre-filled from the profile
/// already in memory and only the changed keys are sent.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final SessionController _session = context.read<SessionController>();
  late final _name = TextEditingController(text: _session.user?.name ?? '');
  late final _email = TextEditingController(text: _session.user?.email ?? '');
  late final _phone = TextEditingController(text: _session.user?.phone ?? '');

  bool _saving = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    // Captured before the pop: the messenger must outlive this route.
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await _session.updateProfile(
        name: _name.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('প্রোফাইল আপডেট হয়েছে।')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _fieldErrors = e.errors;
        _saving = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('প্রোফাইল সম্পাদনা', style: AppType.h3)),
      body: Form(
        key: _form,
        child: ListView(
          padding: AppSpacing.pageAll,
          children: [
            if (_error != null) ErrorBanner(message: _error!),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'নাম',
                errorText: _fieldErrors['name'],
              ),
              validator: (value) => (value == null || value.trim().length < 2)
                  ? 'নাম লিখুন'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'মোবাইল নম্বর',
                errorText: _fieldErrors['phone'],
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                return RegExp(r'^01[3-9]\d{8}$').hasMatch(text)
                    ? null
                    : 'সঠিক ১১ ডিজিটের নম্বর দিন';
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'ইমেইল',
                errorText: _fieldErrors['email'],
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                return text.contains('@') && text.contains('.')
                    ? null
                    : 'সঠিক ইমেইল দিন';
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving ? const ButtonSpinner() : const Text('সেভ করুন'),
            ),
          ],
        ),
      ),
    );
  }
}
/// `POST /api/me/password`. The server re-checks the current password with the
/// website's own bcrypt hash, so a wrong value comes back as a field error.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  bool _saving = false;
  bool _obscure = true;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await context.read<SessionController>().changePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('পাসওয়ার্ড বদলে গেছে।')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _fieldErrors = e.errors;
        _saving = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('পাসওয়ার্ড বদলান', style: AppType.h3)),
      body: Form(
        key: _form,
        child: ListView(
          padding: AppSpacing.pageAll,
          children: [
            if (_error != null) ErrorBanner(message: _error!),
            TextFormField(
              controller: _current,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'বর্তমান পাসওয়ার্ড',
                errorText: _fieldErrors['current_password'],
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'পাসওয়ার্ড দিন' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _next,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'নতুন পাসওয়ার্ড',
                errorText: _fieldErrors['password'],
              ),
              validator: (value) => (value == null || value.length < 6)
                  ? 'কমপক্ষে ৬ অক্ষর দিন'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              decoration: const InputDecoration(
                labelText: 'নতুন পাসওয়ার্ড আবার',
              ),
              validator: (value) =>
                  value == _next.text ? null : 'দুটি পাসওয়ার্ড মিলছে না',
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving ? const ButtonSpinner() : const Text('আপডেট করুন'),
            ),
          ],
        ),
      ),
    );
  }
}
