import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/vestra_gradients.dart';

enum PaymentMethod { cod, card }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _zip = TextEditingController();

  PaymentMethod _method = PaymentMethod.card;

  final _cardNumber = TextEditingController();
  final _cardName = TextEditingController();
  final _cardExp = TextEditingController();
  final _cardCvv = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _zip.dispose();
    _cardNumber.dispose();
    _cardName.dispose();
    _cardExp.dispose();
    _cardCvv.dispose();
    super.dispose();
  }

  String get _addressLine =>
      '${_address.text.trim()}, ${_city.text.trim()} ${_zip.text.trim()}';

  Future<void> _placeOrder() async {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _address.text.trim().isEmpty ||
        _city.text.trim().isEmpty ||
        _zip.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all delivery details')),
      );
      return;
    }

    if (_method == PaymentMethod.card) {
      if (_cardNumber.text.trim().isEmpty ||
          _cardName.text.trim().isEmpty ||
          _cardExp.text.trim().isEmpty ||
          _cardCvv.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all card details')),
        );
        return;
      }
    }

    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final app = context.read<AppState>();
    final paymentLabel =
        _method == PaymentMethod.cod ? 'Cash on Delivery (COD)' : 'Card';

    try {
      await app.placeOrder(
        addressLine: _addressLine,
        paymentLabel: paymentLabel,
        customerName: _name.text.trim(),
        customerPhone: _phone.text.trim(),
      );

      if (!mounted) return;
      setState(() => _submitting = false);

      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();

      final topInset = MediaQuery.of(context).padding.top;
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          margin: EdgeInsets.fromLTRB(12, topInset + 10, 12, 12),
          content: const Text('Order placed successfully, check your profile'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      
      final topInset = MediaQuery.of(context).padding.top;
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade800,
          margin: EdgeInsets.fromLTRB(12, topInset + 10, 12, 12),
          content: const Text('Failed to place order. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (app.cartItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: EmptyState(
          title: 'Nothing to checkout',
          subtitle: 'Add items to your cart first.',
          icon: Icons.shopping_bag_outlined,
          actionLabel: 'Go to Home',
          onAction: () => context.go('/'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        children: [
          Text(
            'Delivery address',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: scheme.onSurface.withOpacity(0.95),
            ),
          ),
          const SizedBox(height: 10),
          _SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _name,
                        decoration: const InputDecoration(
                          hintText: 'Full name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: 'Phone',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _address,
                  decoration: const InputDecoration(
                    hintText: 'Address line',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _city,
                        decoration: const InputDecoration(
                          hintText: 'City',
                          prefixIcon: Icon(Icons.location_city_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _zip,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'ZIP',
                          prefixIcon: Icon(Icons.local_post_office_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Payment method',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: scheme.onSurface.withOpacity(0.95),
            ),
          ),
          const SizedBox(height: 10),
          _PaymentOptionCard(
            selected: _method == PaymentMethod.cod,
            title: 'Cash on Delivery',
            subtitle: 'Pay when it arrives at your door.',
            icon: Icons.payments_outlined,
            onTap: () => setState(() => _method = PaymentMethod.cod),
          ),
          const SizedBox(height: 12),
          _PaymentOptionCard(
            selected: _method == PaymentMethod.card,
            title: 'Credit / Debit Card',
            subtitle: 'Fast & secure. Card preview included.',
            icon: Icons.credit_card_rounded,
            onTap: () => setState(() => _method = PaymentMethod.card),
          ),
          if (_method == PaymentMethod.card) ...[
            const SizedBox(height: 12),
            _RealisticCardPreview(
              number: _cardNumber.text,
              name: _cardName.text,
              exp: _cardExp.text,
              seed: isDark ? 1 : 2,
            ),
            const SizedBox(height: 12),
            _SectionCard(
              child: Column(
                children: [
                  TextField(
                    controller: _cardNumber,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Card number',
                      prefixIcon: Icon(Icons.numbers_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _cardName,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Name on card',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cardExp,
                          keyboardType: TextInputType.datetime,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'MM/YY',
                            prefixIcon: Icon(Icons.calendar_month_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _cardCvv,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          decoration: const InputDecoration(
                            hintText: 'CVV',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          _SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface.withOpacity(0.75),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$${app.cartTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: _method == PaymentMethod.cod ? 'Place order (COD)' : 'Pay & place order',
                  icon: Icons.verified_user_rounded,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _placeOrder,
                ),
                const SizedBox(height: 8),
                Text(
                  'Secure checkout • Encrypted payment • Privacy protected',
                  style: TextStyle(
                    color: scheme.onSurface.withOpacity(0.70),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.onSurface.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.42 : 0.06),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? scheme.primary.withOpacity(0.45)
                : scheme.onSurface.withOpacity(0.08),
            width: selected ? 1.2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.34 : 0.05),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: scheme.primary.withOpacity(isDark ? 0.20 : 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface.withOpacity(0.72),
                      ),
                    ),
                  ],
                ),
              ),
              Radio<bool>(
                value: true,
                groupValue: selected,
                onChanged: (_) => onTap(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RealisticCardPreview extends StatelessWidget {
  const _RealisticCardPreview({
    required this.number,
    required this.name,
    required this.exp,
    required this.seed,
  });

  final String number;
  final String name;
  final String exp;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark ? VestraGradients.neon(seed) : VestraGradients.pastel(seed);
    final displayNumber = _formatCardNumber(number);

    return Container(
      height: 210,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.55 : 0.12),
            blurRadius: 26,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                height: 130,
                width: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(isDark ? 0.12 : 0.45),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: -24,
              child: Container(
                height: 130,
                width: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(isDark ? 0.10 : 0.35),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'VESTRA',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.8,
                          color: scheme.onSurface,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 34,
                        width: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white.withOpacity(isDark ? 0.16 : 0.36),
                        ),
                        child: const Icon(Icons.wifi_rounded),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    displayNumber,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: 1.2,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CARDHOLDER',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                                letterSpacing: 1.2,
                                color: scheme.onSurface.withOpacity(0.75),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              (name.trim().isEmpty ? 'YOUR NAME' : name.trim()).toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'EXPIRES',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              letterSpacing: 1.2,
                              color: scheme.onSurface.withOpacity(0.75),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            exp.trim().isEmpty ? 'MM/YY' : exp.trim(),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCardNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '••••  ••••  ••••  ••••';
    final padded = digits.padRight(16, '•');
    final groups = <String>[];
    for (var i = 0; i < 16; i += 4) {
      groups.add(padded.substring(i, i + 4));
    }
    return groups.join('  ');
  }
}

