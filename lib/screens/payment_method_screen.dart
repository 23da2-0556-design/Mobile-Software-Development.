import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../widgets/app_bar.dart';
import '../models/payment_card.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final DatabaseService _db = DatabaseService();

  void _showAddCardSheet(String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: _AddCardForm(userId: userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().userId;

    if (userId == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBg,
        appBar: const StyleSphereAppBar(showBack: true),
        body: const Center(child: Text('Not logged in', style: TextStyle(color: Colors.white))),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: const StyleSphereAppBar(showBack: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Text('Payment Method', style: AppTextStyles.headlineMedium),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                StreamBuilder<List<PaymentCard>>(
                  stream: _db.getPaymentCards(userId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.gold));
                    }
                    final cards = snapshot.data ?? [];
                    if (cards.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text('No saved cards.', style: AppTextStyles.bodyMedium),
                      );
                    }
                    return Column(
                      children: cards.map((card) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: _CardWidget(
                            card: card,
                            onDelete: () => _db.deletePaymentCard(userId, card.id),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text('Other Methods', style: AppTextStyles.headlineSmall.copyWith(fontSize: 16)),
                const SizedBox(height: 12),
                StreamBuilder<Map<String, bool>>(
                  stream: _db.getConnectedMethods(userId),
                  builder: (context, snapshot) {
                    final methods = snapshot.data ?? {};
                    final paypalConnected = methods['paypal'] ?? false;
                    final appleConnected = methods['apple'] ?? false;

                    return Column(
                      children: [
                        _OtherMethodTile(
                          icon: Icons.account_balance_wallet,
                          label: 'PayPal',
                          isConnected: paypalConnected,
                          onToggle: () => _db.toggleOtherPaymentMethod(userId, 'paypal', !paypalConnected),
                        ),
                        _OtherMethodTile(
                          icon: Icons.apple,
                          label: 'Apple Pay',
                          isConnected: appleConnected,
                          onToggle: () => _db.toggleOtherPaymentMethod(userId, 'apple', !appleConnected),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => _showAddCardSheet(userId),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.gold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('ADD NEW CARD', style: AppTextStyles.button.copyWith(color: AppColors.gold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCardForm extends StatefulWidget {
  final String userId;
  const _AddCardForm({required this.userId});

  @override
  State<_AddCardForm> createState() => _AddCardFormState();
}

class _AddCardFormState extends State<_AddCardForm> {
  final _numberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  String _cardType = 'VISA';
  final DatabaseService _db = DatabaseService();
  bool _isSaving = false;

  void _saveCard() async {
    final num = _numberCtrl.text.trim();
    if (num.length < 16) return;

    setState(() => _isSaving = true);
    
    // Auto format number as **** **** **** 1234
    final last4 = num.substring(num.length - 4);
    final formattedNum = '**** **** **** $last4';

    final card = PaymentCard(
      id: '',
      type: _cardType,
      number: formattedNum,
      expiry: _expiryCtrl.text.trim(),
      holder: _holderCtrl.text.trim().toUpperCase(),
      color: _cardType == 'VISA' ? 0xFF1A237E : 0xFF37474F,
    );

    await _db.addPaymentCard(widget.userId, card);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Add New Card', style: AppTextStyles.headlineSmall),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _cardType,
            dropdownColor: AppColors.surfaceBg,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              filled: true, fillColor: AppColors.inputBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
            items: ['VISA', 'Mastercard'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _cardType = v!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _numberCtrl,
            keyboardType: TextInputType.number,
            maxLength: 16,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Card Number',
              hintStyle: AppTextStyles.bodyMedium,
              filled: true, fillColor: AppColors.inputBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _expiryCtrl,
                  style: AppTextStyles.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'MM/YY',
                    hintStyle: AppTextStyles.bodyMedium,
                    filled: true, fillColor: AppColors.inputBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  style: AppTextStyles.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'CVV',
                    hintStyle: AppTextStyles.bodyMedium,
                    filled: true, fillColor: AppColors.inputBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _holderCtrl,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Cardholder Name',
              hintStyle: AppTextStyles.bodyMedium,
              filled: true, fillColor: AppColors.inputBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveCard,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: _isSaving 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primaryBg, strokeWidth: 2))
                  : Text('Save Card', style: AppTextStyles.button.copyWith(color: AppColors.primaryBg)),
            ),
          )
        ],
      ),
    );
  }
}

class _CardWidget extends StatelessWidget {
  final PaymentCard card;
  final VoidCallback onDelete;

  const _CardWidget({required this.card, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color = Color(card.color);
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(card.type, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                  const Icon(Icons.contactless, color: Colors.white, size: 24),
                ],
              ),
              const Spacer(),
              Text(card.number, style: const TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2, fontWeight: FontWeight.w500)),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CARD HOLDER', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
                      Text(card.holder, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EXPIRES', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
                      Text(card.expiry, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 0,
            right: 32,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.6), shape: BoxShape.circle),
                child: const Icon(Icons.delete_outline, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtherMethodTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isConnected;
  final VoidCallback onToggle;

  const _OtherMethodTile({required this.icon, required this.label, required this.isConnected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: isConnected ? AppColors.gold : AppColors.textMuted, size: 20),
      ),
      title: Text(label, style: AppTextStyles.bodyLarge),
      trailing: TextButton(
        onPressed: onToggle,
        child: Text(
          isConnected ? 'Disconnect' : 'Connect', 
          style: AppTextStyles.bodySmall.copyWith(color: isConnected ? AppColors.error : AppColors.success)
        ),
      ),
      onTap: onToggle,
    );
  }
}
