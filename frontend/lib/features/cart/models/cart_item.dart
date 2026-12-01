enum CartItemCategory {
  medicine,
  labTest,
  healthProduct,
}

extension CartItemCategoryX on CartItemCategory {
  String get label {
    switch (this) {
      case CartItemCategory.medicine:
        return 'Medicine';
      case CartItemCategory.labTest:
        return 'Lab Test';
      case CartItemCategory.healthProduct:
        return 'Health Care';
    }
  }
}

class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.genericName,
    required this.packInfo,
    required this.unitLabel,
    required this.description,
    required this.category,
    required this.unitPrice,
    this.quantity = 1,
    this.inStock = true,
    this.prescriptionRequired = false,
  });

  final String id;
  final String name;
  final String genericName;
  final String packInfo;
  final String unitLabel;
  final String description;
  final CartItemCategory category;
  final double unitPrice;
  final int quantity;
  final bool inStock;
  final bool prescriptionRequired;

  double get lineTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      name: name,
      genericName: genericName,
      packInfo: packInfo,
      unitLabel: unitLabel,
      description: description,
      category: category,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      inStock: inStock,
      prescriptionRequired: prescriptionRequired,
    );
  }
}

class CartOrderReceipt {
  const CartOrderReceipt({
    required this.orderId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.createdAt,
    this.customerNote = '',
    this.promoCode,
  });

  final String orderId;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final String deliveryAddress;
  final String paymentMethod;
  final DateTime createdAt;
  final String customerNote;
  final String? promoCode;
}
