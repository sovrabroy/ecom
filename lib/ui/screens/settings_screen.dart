import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../../models/models.dart';
import '../../state/session_controller.dart';
import '../widgets/async_states.dart';

/// Everything on this screen is `GET /api/settings`: shop identity, delivery
/// charges per zone, the payment options the backend actually offers, and the
/// website's static page URLs. Nothing is hard-coded, so when the shop owner
/// changes a delivery charge on the website, this screen changes with it.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final settings = session.settings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('সেটিংস ও তথ্য', style: AppType.h3)),
      body: settings == null
          ? ListView(
              children: [
                const SizedBox(height: 120),
                ErrorView(
                  message: session.bootError ?? 'শপের তথ্য লোড করা যায়নি।',
                  onRetry: session.boot,
                ),
              ],
            )
          : _Body(settings: settings),
    );
  }
}
class _Body extends StatelessWidget {
  const _Body({required this.settings});

  final ShopSettings settings;

  @override
  Widget build(BuildContext context) {
    final shop = settings.shop;
    final contacts = <({IconData icon, String label, String value})>[
      if (shop.phone != null)
        (icon: Icons.call_outlined, label: 'ফোন', value: shop.phone!),
      if (shop.whatsapp != null)
        (icon: Icons.chat_outlined, label: 'হোয়াটসঅ্যাপ', value: shop.whatsapp!),
      if (shop.email != null)
        (icon: Icons.mail_outline_rounded, label: 'ইমেইল', value: shop.email!),
      if (shop.address != null)
        (icon: Icons.place_outlined, label: 'ঠিকানা', value: shop.address!),
      if (shop.website != null)
        (icon: Icons.language_rounded, label: 'ওয়েবসাইট', value: shop.website!),
      if (shop.facebook != null)
        (icon: Icons.public_rounded, label: 'ফেসবুক', value: shop.facebook!),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.huge,
      ),
      children: [
        _ShopHeader(shop: shop),
        if (contacts.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('যোগাযোগ', style: AppType.label),
          const SizedBox(height: AppSpacing.xs),
          _Card(
            children: [
              for (final contact in contacts)
                _CopyRow(
                  icon: contact.icon,
                  label: contact.label,
                  value: contact.value,
                ),
            ],
          ),
        ],
        if (settings.shippingZones.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('ডেলিভারি চার্জ', style: AppType.label),
          const SizedBox(height: AppSpacing.xs),
          _Card(
            children: [
              for (final zone in settings.shippingZones)
                ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.local_shipping_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  title: Text(zone.name, style: AppType.body),
                  trailing: Text(zone.costLabel, style: AppType.bodyStrong),
                ),
            ],
          ),
        ],
        if (settings.paymentMethods.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('পেমেন্ট পদ্ধতি', style: AppType.label),
          const SizedBox(height: AppSpacing.xs),
          _Card(
            children: [
              for (final method in settings.paymentMethods)
                ListTile(
                  dense: true,
                  leading: Icon(
                    method.isCashOnDelivery
                        ? Icons.payments_outlined
                        : Icons.credit_card_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  title: Text(method.title, style: AppType.body),
                  subtitle: method.note == null && method.hint == null
                      ? null
                      : Text(
                          method.note ?? method.hint!,
                          style: AppType.caption,
                        ),
                ),
            ],
          ),
        ],
        if (settings.pages.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('নীতিমালা ও পেজ', style: AppType.label),
          const SizedBox(height: AppSpacing.xs),
          _Card(
            children: [
              for (final entry in settings.pages.entries)
                _CopyRow(
                  icon: Icons.description_outlined,
                  label: _pageTitle(entry.key),
                  value: entry.value,
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          'অ্যাপের সব তথ্য শপের সার্ভার থেকে সরাসরি আসে।',
          textAlign: TextAlign.center,
          style: AppType.caption,
        ),
      ],
    );
  }
}

/// Bengali labels for the `pages` keys the API returns (`about`, `contact`,
/// `privacy`, `terms`, `return` …). An unknown key falls back to itself so a
/// new page added on the website still shows up.
String _pageTitle(String key) {
  const titles = {
    'about': 'আমাদের সম্পর্কে',
    'contact': 'যোগাযোগ',
    'privacy': 'প্রাইভেসি পলিসি',
    'terms': 'শর্তাবলী',
    'return': 'রিটার্ন পলিসি',
    'refund': 'রিফান্ড পলিসি',
    'shipping': 'ডেলিভারি তথ্য',
    'faq': 'সাধারণ প্রশ্ন',
  };
  return titles[key] ?? key;
}
class _ShopHeader extends StatelessWidget {
  const _ShopHeader({required this.shop});

  final ShopInfo shop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: AppRadius.rMd,
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shop.name, style: AppType.section),
                if (shop.tagline != null)
                  Text(shop.tagline!, style: AppType.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            children[i],
          ],
        ],
      ),
    );
  }
}
/// Tapping copies the value. The app has no URL launcher dependency, so it
/// hands the phone number or link to the clipboard instead of pretending to
/// open it.
class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 20, color: AppColors.primary),
      title: Text(label, style: AppType.bodySmall),
      subtitle: Text(value, style: AppType.body),
      trailing: const Icon(
        Icons.copy_rounded,
        size: 17,
        color: AppColors.inkFaint,
      ),
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label কপি হয়েছে')),
        );
      },
    );
  }
}
