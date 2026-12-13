import 'package:flutter/material.dart';

import '../data/cart_store.dart';
import '../theme/app_theme.dart';

/// Alisveris cantasi ekrani: liste, silme, toplam ve bos durum.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/cart';

  @override
  Widget build(BuildContext context) {
    final cart = CartStore.instance;
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Çantam', style: serif(20, weight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          final items = cart.items;
          final remaining = CartStore.freeShippingLimit - cart.total;
          final shippingText = items.isEmpty
              ? '150 € ve üzeri siparişlerde ücretsiz kargo.'
              : remaining > 0
                  ? 'Ücretsiz kargo için ${remaining.toStringAsFixed(0)} € daha ekleyin.'
                  : 'Ücretsiz kargo kazandınız.';

          return Column(
            children: [
              Expanded(
                child: items.isEmpty
                    ? const _EmptyCart()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            Divider(color: c.line, height: 20),
                        itemBuilder: (context, i) {
                          final p = items[i];
                          final shade = cart.shadeOf(p);
                          final qty = cart.quantityOf(p);
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  p.image,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: serif(14.5)),
                                    const SizedBox(height: 3),
                                    Text(
                                      shade == null
                                          ? p.priceText
                                          : '${p.priceText}  ·  $shade',
                                      style: TextStyle(
                                          fontSize: 12.5, color: c.muted),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        // Adet secici: - 1 +
                                        _QuantityStepper(
                                          quantity: qty,
                                          onMinus: qty > 1
                                              ? () => cart.decrease(p)
                                              : null,
                                          onPlus: qty < CartStore.maxQuantity
                                              ? () => cart.increase(p)
                                              : null,
                                        ),
                                        const Spacer(),
                                        Text(
                                          '€${(p.price * qty).toStringAsFixed(0)}',
                                          style: serif(15,
                                              weight: FontWeight.w700,
                                              color: c.accent),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Çantadan çıkar',
                                icon: Icon(Icons.close,
                                    size: 20, color: c.muted),
                                onPressed: () => cart.remove(p),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.line)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.local_shipping_outlined,
                                size: 18, color: c.gold),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                shippingText,
                                style:
                                    TextStyle(fontSize: 12.5, color: c.muted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Toplam', style: serif(16)),
                            Text('€${cart.total.toStringAsFixed(0)}',
                                style: serif(20,
                                    weight: FontWeight.w700, color: c.accent)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.accent,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: c.line,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: items.isEmpty
                                ? null
                                : () {
                                    cart.clear();
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Teşekkürler! Siparişiniz alındı (simülasyon).'),
                                      ),
                                    );
                                  },
                            child: const Text('Siparişi tamamla',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kucuk adet secici: [-]  adet  [+]
class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _QuantityStepper({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(30),
        color: c.surface,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(icon: Icons.remove, onTap: onMinus),
          SizedBox(
            width: 28,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          _StepButton(icon: Icons.add, onTap: onPlus),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? c.line : c.ink,
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_mall_outlined, size: 52, color: c.gold),
          const SizedBox(height: 14),
          Text('Çantanız boş', style: serif(18)),
          const SizedBox(height: 4),
          Text('Bugün güzel bir şey keşfedin',
              style: TextStyle(fontSize: 12.5, color: c.muted)),
        ],
      ),
    );
  }
}
