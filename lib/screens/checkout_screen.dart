import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/order.dart';
import '../models/payment_card.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/database_service.dart';
import '../widgets/buttons.dart';
import '../widgets/text_field.dart';
import 'orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0; // 0 = delivery, 1 = payment, 2 = review
  final _formKey = GlobalKey<FormState>();

  // Delivery fields
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  // Payment fields
  PaymentCard? _selectedCard;
  final _cardNumCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _postalCtrl.dispose();
    _phoneCtrl.dispose();
    _cardNumCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    setState(() => _isLoading = true);

    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();

    final userId = auth.userId;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Build the delivery address string
    final address =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}, '
        '${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()} '
        '${_postalCtrl.text.trim()}';

    // Create order
    final orderId =
        'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    final order = Order(
      id: orderId,
      items: List.from(cart.items),
      total: cart.total,
      date: DateTime.now(),
      status: OrderStatus.processing,
      deliveryAddress: address,
    );

    try {
      // Save order to Firestore
      await DatabaseService().placeOrder(userId, order);

      // Clear cart (also clears Firestore cart doc)
      await cart.clear();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (_) => const OrdersScreen(showSuccess: true)),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: AppColors.textPrimary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('CHECKOUT',
            style: AppTextStyles.brandName.copyWith(letterSpacing: 3)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Step indicator
          _StepIndicator(currentStep: _step),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_step == 0) _buildDeliveryStep(),
                    if (_step == 1) _buildPaymentStep(),
                    if (_step == 2) _buildReviewStep(cart),
                  ],
                ),
              ),
            ),
          ),

          // Bottom button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            decoration: const BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              children: [
                if (_step == 2)
                  _SummaryRow(
                      'Total', '\$${cart.total.toStringAsFixed(2)}',
                      isTotal: true),
                if (_step == 2) const SizedBox(height: 12),
                PrimaryButton(
                  text: _step < 2 ? 'CONTINUE' : 'PLACE ORDER',
                  isLoading: _isLoading,
                  onPressed: () {
                    if (_step < 2) {
                      setState(() => _step++);
                    } else {
                      _placeOrder();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Delivery Information', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _LabeledField(
                  label: 'First Name',
                  child: StyleTextField(
                      hint: 'First name', controller: _firstNameCtrl)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LabeledField(
                  label: 'Last Name',
                  child: StyleTextField(
                      hint: 'Last name', controller: _lastNameCtrl)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _LabeledField(
            label: 'Shipping Address',
            child: StyleTextField(
                hint: 'Street address', controller: _addressCtrl)),
        const SizedBox(height: 14),
        _LabeledField(
            label: 'City',
            child: StyleTextField(hint: 'City', controller: _cityCtrl)),
        const SizedBox(height: 14),
        _LabeledField(
            label: 'Postal Code',
            child: StyleTextField(
                hint: 'Postal code', controller: _postalCtrl)),
        const SizedBox(height: 14),
        _LabeledField(
            label: 'Phone',
            child: StyleTextField(
                hint: 'Phone number',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone)),
      ],
    );
  }

  Widget _buildPaymentStep() {
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Method', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 20),
        StreamBuilder<List<PaymentCard>>(
          stream: DatabaseService().getPaymentCards(userId),
          builder: (context, snapshot) {
            final cards = snapshot.data ?? [];
            return Column(
              children: [
                if (cards.isNotEmpty) ...[
                  ...cards.map((card) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _selectedCard?.id == card.id ? AppColors.gold : Colors.transparent),
                    ),
                    child: RadioListTile<PaymentCard>(
                      title: Text('${card.type} ending in ${card.number.substring(card.number.length > 4 ? card.number.length - 4 : 0)}', style: AppTextStyles.bodyLarge),
                      subtitle: Text('Expires ${card.expiry}', style: AppTextStyles.bodySmall),
                      value: card,
                      // ignore: deprecated_member_use
                      groupValue: _selectedCard,
                      activeColor: AppColors.gold,
                      // ignore: deprecated_member_use
                      onChanged: (c) => setState(() => _selectedCard = c),
                      secondary: Icon(Icons.credit_card, color: _selectedCard?.id == card.id ? AppColors.gold : AppColors.textMuted),
                    ),
                  )),
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _selectedCard == null ? AppColors.gold : Colors.transparent),
                    ),
                    child: RadioListTile<PaymentCard?>(
                      title: Text('Use a different card', style: AppTextStyles.bodyLarge),
                      value: null,
                      // ignore: deprecated_member_use
                      groupValue: _selectedCard,
                      activeColor: AppColors.gold,
                      // ignore: deprecated_member_use
                      onChanged: (c) => setState(() => _selectedCard = null),
                    ),
                  ),
                ],
                if (_selectedCard == null) ...[
                  _LabeledField(
                    label: 'Card Number',
                    child: StyleTextField(
                      hint: 'Card Number',
                      controller: _cardNumCtrl,
                      keyboardType: TextInputType.number,
                      suffixIcon: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.credit_card, color: AppColors.textMuted, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _LabeledField(
                            label: 'MM/YY',
                            child: StyleTextField(hint: 'MM/YY', controller: _expiryCtrl)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _LabeledField(
                            label: 'CVV',
                            child: StyleTextField(hint: 'CVV', controller: _cvvCtrl, obscureText: true)),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewStep(CartProvider cart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your Order', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 16),
        ...cart.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      item.product.imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, url, err) => Container(
                        width: 80,
                        height: 80,
                        color: AppColors.cardBg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.product.name,
                            style: AppTextStyles.headlineSmall
                                .copyWith(fontSize: 14)),
                        Text(
                            'Size: ${item.selectedSize} · Qty: ${item.quantity}',
                            style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  Text('\$${item.totalPrice.toStringAsFixed(0)}',
                      style: AppTextStyles.priceSmall),
                ],
              ),
            )),
        const Divider(color: AppColors.divider),
        const SizedBox(height: 8),
        _SummaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
        const SizedBox(height: 6),
        _SummaryRow('Shipping', '\$${cart.shippingFee.toStringAsFixed(2)}'),
        const SizedBox(height: 12),
        Text(
          'By placing your order, you agree to the StyleSphere Terms of Service and Privacy Policy.',
          style: AppTextStyles.bodySmall.copyWith(height: 1.4),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    const steps = ['Shipping', 'Payment', 'Review'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(
              child: Container(
                height: 1,
                color: i ~/ 2 < currentStep
                    ? AppColors.gold
                    : AppColors.divider,
              ),
            );
          }
          final idx = i ~/ 2;
          final active = idx == currentStep;
          final done = idx < currentStep;
          return Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done || active ? AppColors.gold : AppColors.cardBg,
                  border: Border.all(
                    color: done || active
                        ? AppColors.gold
                        : AppColors.inputBorder,
                  ),
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.check,
                          size: 14, color: AppColors.textDark)
                      : Text(
                          '${idx + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? AppColors.textDark
                                : AppColors.textMuted,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[idx],
                style: TextStyle(
                  fontSize: 9,
                  color: active ? AppColors.gold : AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  const _SummaryRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: isTotal
                ? AppTextStyles.headlineSmall
                : AppTextStyles.bodyMedium),
        Text(value,
            style: isTotal
                ? AppTextStyles.price
                : AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textPrimary)),
      ],
    );
  }
}
