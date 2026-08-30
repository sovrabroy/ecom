import '../../models/product.dart';
import 'product_card.dart';

/// Bridges the API model to the presentation-only card model, so `ProductCard`
/// never needs to know about JSON or the API layer.
extension ProductCardMapper on Product {
  ProductCardData get cardData => ProductCardData(
    name: name,
    priceLabel: priceLabel,
    imageUrl: thumb ?? image,
    oldPriceLabel: oldPriceLabel,
    discountPercent: discountPercent,
    rating: rating,
    ratingCount: ratingCount,
    stockStatus: stockStatus,
  );
}
