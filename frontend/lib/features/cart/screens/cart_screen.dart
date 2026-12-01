import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_note_card.dart';
import '../widgets/cart_order_summary.dart';
import '../widgets/cart_promo_bar.dart';
import '../widgets/cart_recommended_section.dart';
import '../widgets/cart_trust_badges.dart';
import '../widgets/checkout_sheet.dart';
import 'order_success_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClearCart(BuildContext context, CartService cart) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart?'),
        content: const Text(
          'Are you sure you want to remove all items from your cart?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear Cart'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      cart.clear();
    }
  }

  void _showItemDetails(BuildContext context, CartItem item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.genericName} • ${item.packInfo}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '৳ ${item.unitPrice.toStringAsFixed(0)} ${item.unitLabel}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.inStock ? 'In Stock' : 'Out of Stock',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleCheckout(BuildContext context, CartService cart) async {
    final details = await showCheckoutSheet(
      context,
      totalPayable: cart.total,
    );
    if (details == null || !context.mounted) return;

    final receipt = cart.placeOrder(
      deliveryAddress: details.deliveryAddress,
      paymentMethod: details.paymentMethod,
    );

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderSuccessScreen(receipt: receipt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Column(
                  children: [
                    _buildHeader(context, cart),
                    Expanded(
                      child: cart.isEmpty
                          ? _buildEmptyState(context, cart)
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final wide = constraints.maxWidth >= 780;
                                return wide
                                    ? _buildWideLayout(context, cart)
                                    : _buildMobileLayout(context, cart);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, CartService cart) {
    final count = cart.distinctItemCount;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 20,
            ),
            tooltip: 'Back',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Your Cart ($count ${count == 1 ? 'item' : 'items'})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                const Text(
                  'Review your items and proceed to checkout',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!cart.isEmpty) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _confirmClearCart(context, cart),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEECEB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Clear Cart',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, CartService cart) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        for (final item in cart.items) ...[
          CartItemCard(
            item: item,
            onIncrement: () => cart.increment(item.id),
            onDecrement: () => cart.decrement(item.id),
            onRemove: () => cart.removeItem(item.id),
            onViewDetails: () => _showItemDetails(context, item),
          ),
          const SizedBox(height: 12),
        ],
        CartNoteCard(
          initialValue: cart.note,
          onChanged: cart.setNote,
        ),
        const SizedBox(height: 12),
        CartPromoBar(
          appliedCode: cart.promoCode,
          onApply: cart.applyPromoCode,
          onRemove: cart.removePromoCode,
        ),
        const SizedBox(height: 12),
        CartOrderSummary(
          itemCount: cart.totalItemCount,
          subtotal: cart.subtotal,
          deliveryFee: cart.deliveryFee,
          discount: cart.discount,
          total: cart.total,
          hasPrescriptionItems: cart.hasPrescriptionItems,
          onCheckout: () => _handleCheckout(context, cart),
        ),
        const SizedBox(height: 12),
        const CartTrustBadges(),
        const SizedBox(height: 12),
        CartRecommendedSection(
          products: CartService.recommendedProducts,
          isWishlisted: cart.isWishlisted,
          onToggleWishlist: cart.toggleWishlist,
          onAddToCart: (item) {
            cart.addItem(item);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${item.name} added to cart'),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );
          },
          onViewAll: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Pharmacy catalog will be linked after team merge.'),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context, CartService cart) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              children: [
                for (final item in cart.items) ...[
                  CartItemCard(
                    item: item,
                    onIncrement: () => cart.increment(item.id),
                    onDecrement: () => cart.decrement(item.id),
                    onRemove: () => cart.removeItem(item.id),
                    onViewDetails: () => _showItemDetails(context, item),
                  ),
                  const SizedBox(height: 12),
                ],
                CartNoteCard(
                  initialValue: cart.note,
                  onChanged: cart.setNote,
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                CartPromoBar(
                  appliedCode: cart.promoCode,
                  onApply: cart.applyPromoCode,
                  onRemove: cart.removePromoCode,
                ),
                const SizedBox(height: 12),
                CartOrderSummary(
                  itemCount: cart.totalItemCount,
                  subtotal: cart.subtotal,
                  deliveryFee: cart.deliveryFee,
                  discount: cart.discount,
                  total: cart.total,
                  hasPrescriptionItems: cart.hasPrescriptionItems,
                  onCheckout: () => _handleCheckout(context, cart),
                ),
                const SizedBox(height: 12),
                const CartTrustBadges(),
                const SizedBox(height: 12),
                CartRecommendedSection(
                  products: CartService.recommendedProducts,
                  isWishlisted: cart.isWishlisted,
                  onToggleWishlist: cart.toggleWishlist,
                  onAddToCart: (item) {
                    cart.addItem(item);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.name} added to cart'),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  onViewAll: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, CartService cart) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(26),
          constraints: const BoxConstraints(maxWidth: 440),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandNavy.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.primary,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your CareLink Cart is Empty',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add prescribed medicines, lab tests, or healthcare essentials to get started.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: cart.restoreSampleItems,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
                  label: const Text(
                    'Load Sample Healthcare Items',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Back to AI Assistant',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
