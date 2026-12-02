import 'package:flutter/material.dart';
import '../data/g13_sample_data.dart';
import '../models/app_models.dart';
import '../utils/time_slot_helper.dart';

/// Main app state for GroceryGo (Sector G-13, Islamabad).
/// Keeps cart, delivery location, same-day time slots, checkout, and repeats in one clear place.
class GroceryGoState extends ChangeNotifier {
  GroceryGoState({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _repeatItems = G13SampleData.initialRepeats();
    _notifications = List<AppNotification>.from(
      G13SampleData.initialNotifications(),
    );
    refreshTimeSlots(notify: false);
  }

  static const int maxRepeatItems = 30;
  static const double freeDeliveryThreshold = 2000.0;
  static const double standardDeliveryFee = 99.0;
  static const double referenceBundlePkr = 7500.0;

  static final RegExp _outsideSectorPattern = RegExp(
    r'\b(f-?[5-9]|f-?1[0-7]|g-?[5-9]|g-?1[0-2]|g-?1[4-7]|e-?[7-9]|e-?1[0-2]|d-?1[0-7]|i-?[8-9]|i-?1[0-6]|h-?[8-9]|h-?1[0-3]|dha|bahria|rawalpindi|chaklala|saddar|blue\s*area|gulberg|b-?17)\b',
    caseSensitive: false,
  );

  final DateTime Function() _clock;

  // Navigation state (starts on Location Check for guest browsing)
  bool showLocationScreen = true;
  bool returningFromHome = false;
  int activeTabIndex = 0;

  // Shopper profile (starts as Guest; optional Sign In via Profile)
  UserProfile profile = const UserProfile.guest();

  // Location & waitlist
  DeliveryLocation selectedLocation = G13SampleData.locations.first;
  final Set<String> _waitlistedAreas = {};

  // Store & search state
  StoreFilter storeFilter = StoreFilter.all;
  String? selectedStoreId;
  String preferredValueStoreId = 'store_almadina';
  String homeSearchQuery = '';

  // Cart & weekly budget (PKR)
  double weeklyBudget = 15000.0;
  bool smartSwapEnabled = true;
  final Map<String, CartItem> _cart = {};

  // Same-day delivery time-slot & checkout state
  List<DeliveryTimeSlot> availableSlots = const [];
  DeliveryTimeSlot? selectedSlot;
  PaymentMethod paymentMethod = PaymentMethod.cod;
  String deliveryNote = '';

  // Repeats & notifications
  late final List<RepeatItem> _repeatItems;
  late final List<AppNotification> _notifications;

  // --- Simple getters ---

  bool get isGuest => !profile.isSignedIn;
  List<DeliveryLocation> get presetLocations => G13SampleData.locations;
  List<Store> get allStores => G13SampleData.stores;
  List<GroceryProduct> get allProducts =>
      allStores.expand((s) => s.catalog).toList(growable: false);

  List<CartItem> get cartItems => _cart.values.toList(growable: false);
  bool get isCartEmpty => _cart.isEmpty;

  int get cartItemCount =>
      _cart.values.fold<int>(0, (sum, item) => sum + item.quantity);

  double get cartSubtotal =>
      _cart.values.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  double get cartSavings =>
      _cart.values.fold<double>(0.0, (sum, item) => sum + item.lineSavings);

  double get deliveryFee => isCartEmpty
      ? 0.0
      : (cartSubtotal >= freeDeliveryThreshold ? 0.0 : standardDeliveryFee);

  double get cartTotal => cartSubtotal + deliveryFee;

  bool get isOverBudget => cartTotal > weeklyBudget;

  double get budgetRemaining =>
      (weeklyBudget - cartTotal).clamp(0.0, weeklyBudget);

  double get budgetUsageRatio =>
      weeklyBudget <= 0 ? 0.0 : (cartTotal / weeklyBudget).clamp(0.0, 1.0);

  bool get hasAvailableSlots => availableSlots.isNotEmpty;

  List<RepeatItem> get repeatItems => List.unmodifiable(_repeatItems);
  int get repeatCount => _repeatItems.length;
  double get repeatEstimatedTotal => _repeatItems.fold<double>(
        0.0,
        (sum, r) => sum + (r.product.price * r.defaultQuantity),
      );

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotifications => _notifications.where((n) => !n.isRead).length;

  List<Store> get filteredStores {
    final list = List<Store>.from(allStores);
    if (storeFilter == StoreFilter.nearest) {
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else if (storeFilter == StoreFilter.topRated) {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  List<Store> get matchingStores {
    final q = homeSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return allStores
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.tagline.toLowerCase().contains(q),
        )
        .toList();
  }

  List<GroceryProduct> get matchingProducts {
    final q = homeSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return allProducts
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q) ||
              p.storeName.toLowerCase().contains(q),
        )
        .toList();
  }

  Store? findStoreById(String id) {
    for (final store in allStores) {
      if (store.id == id) return store;
    }
    return null;
  }

  // --- Coverage, ranking & basket comparison helpers ---

  CoverageStatus checkCoverage(DeliveryLocation location) {
    final street = location.streetAddress.trim();
    final area = location.neighborhood.trim();
    final outsideMatch =
        _outsideSectorPattern.firstMatch(street) ??
            _outsideSectorPattern.firstMatch(area);

    if (!location.isServiceable || outsideMatch != null) {
      final outsideName = outsideMatch?.group(0)?.toUpperCase() ??
          (area.isNotEmpty ? area : 'your sector');
      return CoverageStatus(
        isCovered: false,
        areaName: outsideName,
        headline: 'We currently deliver exclusively in Sector G-13, Islamabad.',
        detail:
            'Expanding to $outsideName soon! Join the waitlist or switch back to Sector G-13.',
      );
    }

    return CoverageStatus(
      isCovered: true,
      areaName: location.neighborhood,
      headline:
          'Great news! ${location.storeCount} G-13 stores deliver to ${location.neighborhood} in ${location.etaRangeLabel}',
      detail:
          'Packaged pantry & household essentials · Free delivery over Rs. 2,000.',
    );
  }

  List<RankedProduct> getRankedProducts([
    TopRankedFilter filter = TopRankedFilter.all,
  ]) {
    final list = List<GroceryProduct>.from(allProducts);
    if (filter == TopRankedFilter.topRated) {
      list.sort((a, b) {
        final rateCmp = b.rating.compareTo(a.rating);
        return rateCmp != 0 ? rateCmp : b.orderCount.compareTo(a.orderCount);
      });
    } else if (filter == TopRankedFilter.under500) {
      list.removeWhere((p) => p.price > 500);
      list.sort((a, b) => b.orderCount.compareTo(a.orderCount));
    } else {
      list.sort((a, b) => b.orderCount.compareTo(a.orderCount));
    }

    return [
      for (var i = 0; i < list.length; i++)
        RankedProduct(rank: i + 1, product: list[i]),
    ];
  }

  List<RankedProduct> get topOrderedPreview =>
      getRankedProducts(TopRankedFilter.mostOrdered).take(5).toList();

  List<StoreQuote> compareStores() {
    final baseAmount = cartSubtotal > 0 ? cartSubtotal : referenceBundlePkr;
    final quotes = allStores
        .map(
          (store) => (
            store: store,
            total: (baseAmount * store.priceIndexMultiplier).roundToDouble(),
          ),
        )
        .toList();

    quotes.sort((a, b) => a.total.compareTo(b.total));
    final lowest = quotes.first.total;
    final highest = quotes.last.total;

    return quotes.map((entry) {
      final savings = (highest - entry.total).clamp(0.0, highest);
      final pct = highest > 0 ? ((savings / highest) * 100).round() : 0;
      return StoreQuote(
        storeId: entry.store.id,
        storeName: entry.store.name,
        storeEmoji: entry.store.emoji,
        etaMinutes: entry.store.etaMinutes,
        distanceKm: entry.store.distanceKm,
        estimatedTotal: entry.total,
        savingsVsHighest: savings.roundToDouble(),
        savingsPercent: pct,
        isBestValue: entry.total == lowest,
      );
    }).toList();
  }

  // --- Same-Day Delivery Time-Slot Actions ---

  void refreshTimeSlots({bool notify = true}) {
    availableSlots = buildTimeSlots(_clock());

    // Keep the previously chosen slot if it's still available; otherwise pick the earliest.
    if (availableSlots.isEmpty) {
      selectedSlot = null;
    } else if (selectedSlot == null ||
        !availableSlots.any((s) => s.id == selectedSlot!.id)) {
      selectedSlot = availableSlots.first;
    }

    if (notify) notifyListeners();
  }

  void selectSlot(DeliveryTimeSlot slot) {
    selectedSlot = slot;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    paymentMethod = method;
    notifyListeners();
  }

  void setDeliveryNote(String note) {
    deliveryNote = note;
  }

  /// Creates the confirmed order record and clears the active basket.
  PlacedOrder placeOrder() {
    final slotText = selectedSlot?.label ?? 'Next available slot';
    final order = PlacedOrder(
      itemCount: cartItemCount,
      totalAmount: cartTotal,
      savingsAmount: cartSavings,
      slotLabel: slotText,
      paymentMethod: paymentMethod,
      address: selectedLocation.fullAddress,
      deliveryNote: deliveryNote.trim(),
    );
    _cart.clear();
    deliveryNote = '';
    notifyListeners();
    return order;
  }

  // --- Navigation & Location Actions ---

  void confirmLocation(DeliveryLocation location) {
    selectedLocation = location;
    showLocationScreen = false;
    returningFromHome = false;
    notifyListeners();
  }

  void openLocationScreen() {
    returningFromHome = true;
    showLocationScreen = true;
    notifyListeners();
  }

  void closeLocationScreen() {
    if (returningFromHome) {
      returningFromHome = false;
      showLocationScreen = false;
      notifyListeners();
    }
  }

  bool isAreaWaitlisted(String area) =>
      _waitlistedAreas.contains(area.trim().toLowerCase());

  void joinWaitlist(String area) {
    _waitlistedAreas.add(area.trim().toLowerCase());
    notifyListeners();
  }

  void setTab(int index) {
    if (index < 0 || index > 4) return;
    activeTabIndex = index;
    if (index == 2) {
      // Refresh same-day slots whenever the shopper opens the Cart tab.
      refreshTimeSlots(notify: false);
    }
    notifyListeners();
  }

  // --- Search, Filters, Budget & Cart Actions ---

  void setHomeSearchQuery(String query) {
    homeSearchQuery = query;
    notifyListeners();
  }

  void markNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void setStoreFilter(StoreFilter filter) {
    storeFilter = filter;
    notifyListeners();
  }

  void selectStore(String? storeId) {
    selectedStoreId = storeId;
    notifyListeners();
  }

  void selectPreferredValueStore(String storeId) {
    preferredValueStoreId = storeId;
    notifyListeners();
  }

  void setWeeklyBudget(double amount) {
    weeklyBudget = amount.clamp(3000.0, 50000.0);
    notifyListeners();
  }

  void toggleSmartSwap(bool enabled) {
    smartSwapEnabled = enabled;
    notifyListeners();
  }

  int quantityInCart(String productId) => _cart[productId]?.quantity ?? 0;

  void addToCart(GroceryProduct product, {int quantity = 1}) {
    final existing = _cart[product.id];
    if (existing != null) {
      _cart[product.id] =
          existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _cart[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void decrementCartItem(String productId) {
    final existing = _cart[productId];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      _cart.remove(productId);
    } else {
      _cart[productId] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  int addAllRepeatsToCart() {
    var added = 0;
    for (final repeat in _repeatItems) {
      addToCart(repeat.product, quantity: repeat.defaultQuantity);
      added += repeat.defaultQuantity;
    }
    return added;
  }

  void updateRepeatFrequency(String productId, RepeatFrequency frequency) {
    final idx = _repeatItems.indexWhere((r) => r.product.id == productId);
    if (idx == -1) return;
    _repeatItems[idx] = _repeatItems[idx].copyWith(frequency: frequency);
    notifyListeners();
  }

  bool addRepeatShortcut({
    required String name,
    required String unit,
    required double price,
    required RepeatFrequency frequency,
  }) {
    if (_repeatItems.length >= maxRepeatItems) return false;
    final id = 'rep_custom_${DateTime.now().millisecondsSinceEpoch}';
    _repeatItems.insert(
      0,
      RepeatItem(
        product: GroceryProduct(
          id: id,
          name: name.trim(),
          unit: unit.trim().isEmpty ? '1 pack' : unit.trim(),
          price: price,
          compareAtPrice: (price * 1.12).roundToDouble(),
          storeId: 'store_g13_cash_carry',
          storeName: 'G-13 Cash & Carry',
          category: 'Pantry',
          emoji: '📦',
          orderCount: 150,
          rating: 4.8,
        ),
        frequency: frequency,
        defaultQuantity: 1,
      ),
    );
    notifyListeners();
    return true;
  }

  void removeRepeatItem(String productId) {
    _repeatItems.removeWhere((r) => r.product.id == productId);
    notifyListeners();
  }

  // --- Optional Profile Auth ---

  void signIn({required String email, required String fullName}) {
    final cleanEmail = email.trim();
    final name = fullName.trim().isNotEmpty
        ? fullName.trim()
        : (cleanEmail.contains('@')
            ? _titleCase(cleanEmail.split('@').first.replaceAll('.', ' '))
            : 'Shopper');

    profile = UserProfile(
      isSignedIn: true,
      fullName: name,
      email: cleanEmail,
    );
    notifyListeners();
  }

  void signOutToGuest() {
    profile = const UserProfile.guest();
    notifyListeners();
  }

  String _titleCase(String value) {
    return value
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }
}

/// Simple InheritedNotifier so any screen can read [GroceryGoState] cleanly.
class GroceryGoScope extends InheritedNotifier<GroceryGoState> {
  const GroceryGoScope({
    super.key,
    required GroceryGoState state,
    required super.child,
  }) : super(notifier: state);

  static GroceryGoState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GroceryGoScope>();
    assert(scope != null, 'GroceryGoScope not found in widget tree');
    return scope!.notifier!;
  }
}
