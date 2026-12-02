enum RepeatFrequency {
  everyThreeDays('Every 3 days'),
  weekly('Weekly'),
  biWeekly('Bi-weekly'),
  monthly('Monthly');

  const RepeatFrequency(this.label);
  final String label;
}

enum StoreFilter {
  all('All stores'),
  nearest('Nearest'),
  topRated('Top rated');

  const StoreFilter(this.label);
  final String label;
}

enum TopRankedFilter {
  all('All'),
  mostOrdered('Most Ordered'),
  topRated('Top Rated'),
  under500('Under Rs. 500');

  const TopRankedFilter(this.label);
  final String label;
}

enum PaymentMethod {
  cod(
    'Cash on Delivery (COD)',
    'Pay cash when rider arrives',
    '💵',
  ),
  wallet(
    'EasyPaisa / JazzCash',
    'Mobile wallet transfer on delivery or advance',
    '📱',
  ),
  card(
    'Debit / Credit Card',
    'Visa / Mastercard',
    '💳',
  );

  const PaymentMethod(this.title, this.subtitle, this.emoji);
  final String title;
  final String subtitle;
  final String emoji;
}

class DeliveryTimeSlot {
  const DeliveryTimeSlot({
    required this.id,
    required this.start,
    required this.end,
    required this.label,
    this.isEarliest = false,
  });

  final String id;
  final DateTime start;
  final DateTime end;
  final String label;
  final bool isEarliest;
}

class DeliveryLocation {
  const DeliveryLocation({
    required this.neighborhood,
    required this.streetAddress,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.mapX,
    required this.mapY,
    required this.isServiceable,
    this.storeCount = 3,
    this.etaRangeLabel = '12–25 mins',
  });

  final String neighborhood;
  final String streetAddress;
  final String city;
  final double latitude;
  final double longitude;
  final double mapX;
  final double mapY;
  final bool isServiceable;
  final int storeCount;
  final String etaRangeLabel;

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(4)}° N, ${longitude.toStringAsFixed(4)}° E';

  String get shortLabel => '$neighborhood, $city';

  String get fullAddress =>
      streetAddress.trim().isEmpty ? '$neighborhood, $city' : streetAddress.trim();

  DeliveryLocation copyWith({
    String? neighborhood,
    String? streetAddress,
    String? city,
    double? latitude,
    double? longitude,
    double? mapX,
    double? mapY,
    bool? isServiceable,
    int? storeCount,
    String? etaRangeLabel,
  }) {
    return DeliveryLocation(
      neighborhood: neighborhood ?? this.neighborhood,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      mapX: mapX ?? this.mapX,
      mapY: mapY ?? this.mapY,
      isServiceable: isServiceable ?? this.isServiceable,
      storeCount: storeCount ?? this.storeCount,
      etaRangeLabel: etaRangeLabel ?? this.etaRangeLabel,
    );
  }
}

class CoverageStatus {
  const CoverageStatus({
    required this.isCovered,
    required this.areaName,
    required this.headline,
    required this.detail,
  });

  final bool isCovered;
  final String areaName;
  final String headline;
  final String detail;
}

class GroceryProduct {
  const GroceryProduct({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.compareAtPrice,
    required this.storeId,
    required this.storeName,
    required this.category,
    required this.emoji,
    this.orderCount = 450,
    this.rating = 4.7,
  });

  final String id;
  final String name;
  final String unit;
  final double price;
  final double compareAtPrice;
  final String storeId;
  final String storeName;
  final String category;
  final String emoji;
  final int orderCount;
  final double rating;

  double get savingsPerUnit =>
      compareAtPrice > price ? compareAtPrice - price : 0.0;
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.etaMinutes,
    required this.discountBadge,
    required this.priceTierNote,
    required this.priceIndexMultiplier,
    required this.emoji,
    required this.mapX,
    required this.mapY,
    required this.catalog,
  });

  final String id;
  final String name;
  final String shortName;
  final String tagline;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String etaMinutes;
  final String discountBadge;
  final String priceTierNote;
  final double priceIndexMultiplier;
  final String emoji;
  final double mapX;
  final double mapY;
  final List<GroceryProduct> catalog;
}

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final GroceryProduct product;
  final int quantity;

  double get lineTotal => product.price * quantity;
  double get lineSavings => product.savingsPerUnit * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}

class RepeatItem {
  const RepeatItem({
    required this.product,
    required this.frequency,
    required this.defaultQuantity,
  });

  final GroceryProduct product;
  final RepeatFrequency frequency;
  final int defaultQuantity;

  RepeatItem copyWith({
    RepeatFrequency? frequency,
    int? defaultQuantity,
  }) {
    return RepeatItem(
      product: product,
      frequency: frequency ?? this.frequency,
      defaultQuantity: defaultQuantity ?? this.defaultQuantity,
    );
  }
}

class RankedProduct {
  const RankedProduct({
    required this.rank,
    required this.product,
  });

  final int rank;
  final GroceryProduct product;
}

class StoreQuote {
  const StoreQuote({
    required this.storeId,
    required this.storeName,
    required this.storeEmoji,
    required this.etaMinutes,
    required this.distanceKm,
    required this.estimatedTotal,
    required this.savingsVsHighest,
    required this.savingsPercent,
    required this.isBestValue,
  });

  final String storeId;
  final String storeName;
  final String storeEmoji;
  final String etaMinutes;
  final double distanceKm;
  final double estimatedTotal;
  final double savingsVsHighest;
  final int savingsPercent;
  final bool isBestValue;
}

class UserProfile {
  const UserProfile({
    required this.isSignedIn,
    this.fullName = '',
    this.email = '',
  });

  const UserProfile.guest()
      : isSignedIn = false,
        fullName = '',
        email = '';

  final bool isSignedIn;
  final String fullName;
  final String email;

  String get firstName {
    if (!isSignedIn || fullName.trim().isEmpty) return '';
    return fullName.trim().split(RegExp(r'\s+')).first;
  }

  String get initials {
    if (!isSignedIn || fullName.trim().isEmpty) return 'G';
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.emoji,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final String emoji;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      emoji: emoji,
      isRead: isRead ?? this.isRead,
    );
  }
}

class PlacedOrder {
  const PlacedOrder({
    required this.itemCount,
    required this.totalAmount,
    required this.savingsAmount,
    required this.slotLabel,
    required this.paymentMethod,
    required this.address,
    required this.deliveryNote,
  });

  final int itemCount;
  final double totalAmount;
  final double savingsAmount;
  final String slotLabel;
  final PaymentMethod paymentMethod;
  final String address;
  final String deliveryNote;
}
