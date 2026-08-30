import '../core/api/json.dart';

class ShopInfo {
  const ShopInfo({
    required this.name,
    this.tagline,
    this.logo,
    this.phone,
    this.email,
    this.address,
    this.whatsapp,
    this.facebook,
    this.currency = '৳',
    this.website,
  });

  final String name;
  final String? tagline;
  final String? logo;
  final String? phone;
  final String? email;
  final String? address;
  final String? whatsapp;
  final String? facebook;
  final String currency;
  final String? website;

  factory ShopInfo.fromJson(Map<String, dynamic> json) => ShopInfo(
    name: J.str(json['name'], 'Eco Shop'),
    tagline: J.strOrNull(json['tagline']),
    logo: J.strOrNull(json['logo']),
    phone: J.strOrNull(json['phone']),
    email: J.strOrNull(json['email']),
    address: J.strOrNull(json['address']),
    whatsapp: J.strOrNull(json['whatsapp']),
    facebook: J.strOrNull(json['facebook']),
    currency: J.str(json['currency'], '৳'),
    website: J.strOrNull(json['website']),
  );
}

class ShippingZone {
  const ShippingZone({
    required this.id,
    required this.name,
    required this.cost,
    required this.costLabel,
  });

  final int id;
  final String name;
  final double cost;
  final String costLabel;

  factory ShippingZone.fromJson(Map<String, dynamic> json) => ShippingZone(
    id: J.intOf(json['id']),
    name: J.str(json['name']),
    cost: J.dbl(json['cost']),
    costLabel: J.str(json['cost_label']),
  );
}

class PaymentMethod {
  const PaymentMethod({
    required this.code,
    required this.title,
    this.note,
    this.hint,
  });

  /// e.g. `cod`, later `sslcommerz` / `bkash`.
  final String code;
  final String title;
  final String? note;
  final String? hint;

  bool get isCashOnDelivery => code == 'cod';

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    code: J.str(json['code']),
    title: J.str(json['title']),
    note: J.strOrNull(json['note']),
    hint: J.strOrNull(json['hint']),
  );
}

/// `/settings` — shop identity, delivery charges, payment options and the
/// website URLs for the static pages shown in the profile tab.
class ShopSettings {
  const ShopSettings({
    required this.shop,
    this.themeColor,
    this.shippingZones = const [],
    this.paymentMethods = const [],
    this.pages = const {},
  });

  final ShopInfo shop;

  /// The website's own brand colour. The app keeps its purple design system,
  /// so this is informational only.
  final String? themeColor;

  final List<ShippingZone> shippingZones;
  final List<PaymentMethod> paymentMethods;
  final Map<String, String> pages;

  String? page(String key) => pages[key];

  factory ShopSettings.fromJson(Map<String, dynamic> json) {
    final rawPages = J.map(json['pages']);
    return ShopSettings(
      shop: ShopInfo.fromJson(J.map(json['shop'])),
      themeColor: J.strOrNull(json['theme_color']),
      shippingZones: J
          .list(json['shipping_zones'])
          .map(ShippingZone.fromJson)
          .toList(growable: false),
      paymentMethods: J
          .list(json['payment_methods'])
          .map(PaymentMethod.fromJson)
          .toList(growable: false),
      pages: {
        for (final entry in rawPages.entries)
          if (J.strOrNull(entry.value) != null)
            entry.key: J.str(entry.value),
      },
    );
  }
}
