import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

class CheckoutDetails {
  const CheckoutDetails({
    required this.deliveryAddress,
    required this.paymentMethod,
  });

  final String deliveryAddress;
  final String paymentMethod;
}

Future<CheckoutDetails?> showCheckoutSheet(
  BuildContext context, {
  required double totalPayable,
}) {
  return showModalBottomSheet<CheckoutDetails>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CheckoutSheetBody(totalPayable: totalPayable),
  );
}

class _CheckoutSheetBody extends StatefulWidget {
  const _CheckoutSheetBody({required this.totalPayable});

  final double totalPayable;

  @override
  State<_CheckoutSheetBody> createState() => _CheckoutSheetBodyState();
}

class _CheckoutSheetBodyState extends State<_CheckoutSheetBody> {
  final TextEditingController _addressController = TextEditingController(
    text: 'House 24, Road 12, Dhanmondi, Dhaka',
  );
  String _paymentMethod = 'Cash on Delivery';
  String? _addressError;

  static const List<(String, IconData)> _methods = [
    ('Cash on Delivery', Icons.payments_outlined),
    ('bKash / Mobile Banking', Icons.phone_android_rounded),
    ('Credit / Debit Card', Icons.credit_card_rounded),
  ];

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _confirm() {
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      setState(() => _addressError = 'Please enter a delivery address.');
      return;
    }
    Navigator.pop(
      context,
      CheckoutDetails(
        deliveryAddress: address,
        paymentMethod: _paymentMethod,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Confirm Delivery & Payment',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Review your delivery details before placing your order.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            const Text(
              'Delivery Address',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _addressController,
              maxLines: 2,
              onChanged: (_) {
                if (_addressError != null) {
                  setState(() => _addressError = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'Enter your full delivery address',
                errorText: _addressError,
                filled: true,
                fillColor: AppColors.cardMintBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            for (final method in _methods)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => setState(() => _paymentMethod = method.$1),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: _paymentMethod == method.$1
                          ? AppColors.primaryLight
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _paymentMethod == method.$1
                            ? AppColors.primary
                            : AppColors.border,
                        width: _paymentMethod == method.$1 ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          method.$2,
                          size: 20,
                          color: _paymentMethod == method.$1
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            method.$1,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: _paymentMethod == method.$1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          _paymentMethod == method.$1
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_off_rounded,
                          size: 20,
                          color: _paymentMethod == method.$1
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _confirm,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Place Order • ৳ ${widget.totalPayable.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
