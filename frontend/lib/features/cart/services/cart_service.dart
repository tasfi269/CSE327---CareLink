import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';

/// Self-contained Cart state store for the CareLink Cart module.
class CartService extends ChangeNotifier {
  CartService._() {
    _items.addAll(_defaultSampleItems);
  }

  static final CartService instance = CartService._();

  static const double freeDeliveryThreshold = 500.0;
  static const double standardDeliveryFee = 50.0;

  static const List<CartItem> _defaultSampleItems = [
    CartItem(
      id: 'med-napa-500',
      name: 'Napa 500 mg',
      genericName: 'Paracetamol',
      packInfo: 'Strip of 10 tablets',
      unitLabel: 'per tablet',
      description: 'Relieves fever and mild to moderate pain.',
      category: CartItemCategory.medicine,
      unitPrice: 3.0,
      quantity: 2,
    ),
    CartItem(
      id: 'med-histacin-10',
      name: 'Histacin 10 mg',
      genericName: 'Cetirizine',
      packInfo: 'Strip of 10 tablets',
      unitLabel: 'per tablet',
      description: 'Relieves sneezing, runny nose and allergy symptoms.',
      category: CartItemCategory.medicine,
      unitPrice: 5.0,
      quantity: 1,
    ),
    CartItem(
      id: 'med-nasalin-spray',
      name: 'Nasalin Spray',
      genericName: 'Saline Nasal Spray',
      packInfo: '30 ml bottle',
      unitLabel: 'per bottle',
      description: 'Helps clear blocked nose and relieve congestion.',
      category: CartItemCategory.medicine,
      unitPrice: 180.0,
      quantity: 1,
    ),
  ];

  static const List<CartItem> recommendedProducts = [
    CartItem(
      id: 'rec-ors-powder',
      name: 'ORS Powder',
      genericName: 'Oral Rehydration Salts',
      packInfo: '20.5 gm',
      unitLabel: 'per sachet',
      description: 'Restores essential fluids and electrolytes rapidly.',
      category: CartItemCategory.medicine,
      unitPrice: 20.0,
    ),
    CartItem(
      id: 'rec-vit-c-500',
      name: 'Vitamin C 500 mg',
      genericName: 'Ascorbic Acid',
      packInfo: 'Strip of 10',
      unitLabel: 'per strip',
      description: 'Supports immune health and daily antioxidant needs.',
      category: CartItemCategory.medicine,
      unitPrice: 40.0,
    ),
    CartItem(
      id: 'rec-hand-sanitizer',
      name: 'Hand Sanitizer',
      genericName: '70% Alcohol Gel',
      packInfo: '100 ml',
      unitLabel: 'per bottle',
      description: 'Kills 99.9% of germs without water.',
      category: CartItemCategory.healthProduct,
      unitPrice: 90.0,
    ),
    CartItem(
      id: 'rec-thermometer',
      name: 'Digital Thermometer',
      genericName: 'Clinical Thermometer',
      packInfo: '1 unit',
      unitLabel: 'per unit',
      description: 'Fast 10-second temperature reading with memory recall.',
      category: CartItemCategory.healthProduct,
      unitPrice: 220.0,
    ),
  ];

  final List<CartItem> _items = [];
  final Set<String> _wishlistedIds = {};
  String _note = '';
  String? _promoCode;

  List<CartItem> get items => List.unmodifiable(_items);
  String get note => _note;
  String? get promoCode => _promoCode;

  int get distinctItemCount => _items.length;

  int get totalItemCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => _items.isEmpty;

  bool get hasPrescriptionItems =>
      _items.any((item) => item.prescriptionRequired);

  bool isWishlisted(String id) => _wishlistedIds.contains(id);

  double get subtotal =>
      _items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee {
    if (_items.isEmpty) return 0.0;
    return subtotal >= freeDeliveryThreshold ? 0.0 : standardDeliveryFee;
  }

  double get amountForFreeDelivery =>
      (freeDeliveryThreshold - subtotal).clamp(0.0, double.infinity);

  double get discount {
    if (_items.isEmpty || _promoCode == null) return 0.0;
    switch (_promoCode) {
      case 'CARELINK10':
        return (subtotal * 0.10).roundToDouble();
      case 'HEALTH50':
        return subtotal >= 100 ? 50.0 : 0.0;
      default:
        return 0.0;
    }
  }

  double get total =>
      (subtotal + deliveryFee - discount).clamp(0.0, double.infinity);

  void setNote(String value) {
    _note = value;
  }

  void toggleWishlist(String id) {
    if (_wishlistedIds.contains(id)) {
      _wishlistedIds.remove(id);
    } else {
      _wishlistedIds.add(id);
    }
    notifyListeners();
  }

  void addItem(CartItem item) {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      final existing = _items[index];
      _items[index] = existing.copyWith(quantity: existing.quantity + item.quantity);
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void increment(String itemId) {
    final index = _items.indexWhere((e) => e.id == itemId);
    if (index < 0) return;
    _items[index] = _items[index].copyWith(quantity: _items[index].quantity + 1);
    notifyListeners();
  }

  void decrement(String itemId) {
    final index = _items.indexWhere((e) => e.id == itemId);
    if (index < 0) return;
    final current = _items[index];
    if (current.quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = current.copyWith(quantity: current.quantity - 1);
    }
    if (_items.isEmpty) {
      _promoCode = null;
    }
    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((e) => e.id == itemId);
    if (_items.isEmpty) {
      _promoCode = null;
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _promoCode = null;
    _note = '';
    notifyListeners();
  }

  void restoreSampleItems() {
    _items
      ..clear()
      ..addAll(_defaultSampleItems);
    _promoCode = null;
    notifyListeners();
  }

  /// Returns null on success, or an error message if invalid.
  String? applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return 'Please enter a promo code.';
    }
    if (code == 'CARELINK10' || code == 'HEALTH50') {
      _promoCode = code;
      notifyListeners();
      return null;
    }
    return 'Invalid code. Try CARELINK10 or HEALTH50.';
  }

  void removePromoCode() {
    _promoCode = null;
    notifyListeners();
  }

  CartOrderReceipt placeOrder({
    required String deliveryAddress,
    required String paymentMethod,
  }) {
    final receipt = CartOrderReceipt(
      orderId: 'CL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: List<CartItem>.from(_items),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      total: total,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      customerNote: _note.trim(),
      createdAt: DateTime.now(),
      promoCode: _promoCode,
    );
    clear();
    return receipt;
  }
}
