import 'package:flutter/material.dart';

import '../data/cart_store.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';

/// Urun detay sayfasi. Urun, Route Arguments ile gelir.
/// Ton secimi icin StatefulWidget kullanilir.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.product});

  static const routeName = '/detail';

  final Product product;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int _selectedShade = 0;

  Product get product => widget.product;

  String? get _shadeName =>
      product.shades.isEmpty ? null : product.shades[_selectedShade].name;

  @override
  Widget build(BuildContext context) {
    final cart = CartStore.instance;
    final c = AppColors.of(context);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildImage(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trUpper(product.category),
                    style: label(context, color: c.gold)),
                const SizedBox(height: 6),
                Text(product.name, style: serif(26, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  product.tagline,
                  style: serif(14,
                      weight: FontWeight.w400, italic: true, color: c.muted),
                ),
                if (product.shades.length > 1) ...[
                  const SizedBox(height: 22),
                  _buildShades(context, c),
                ],
                const SizedBox(height: 24),
                Text('Ürün Hikayesi', style: serif(17)),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
                const SizedBox(height: 24),
                Text('Detaylar', style: serif(17)),
                const SizedBox(height: 4),
                ...product.specs.entries
                    .map((e) => _SpecRow(label: e.key, value: e.value)),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context, cart, c),
    );
  }

  Widget _buildImage(BuildContext context) {
    return Stack(
      children: [
        Hero(
          tag: 'product-${product.id}',
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28)),
            child: Image.asset(
              product.image,
              height: 380,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _RoundButton(
                  icon: Icons.arrow_back_ios_new,
                  onTap: () => Navigator.pop(context),
                ),
                _RoundButton(
                  icon: Icons.local_mall_outlined,
                  onTap: () =>
                      Navigator.pushNamed(context, CartScreen.routeName),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShades(BuildContext context, AppPalette c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('TON', style: label(context)),
            const SizedBox(width: 10),
            Text(_shadeName ?? '',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          children: List.generate(product.shades.length, (i) {
            final selected = i == _selectedShade;
            return GestureDetector(
              onTap: () => setState(() => _selectedShade = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? c.accent : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: product.shades[i].color,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.line),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, CartStore cart, AppPalette c) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
          // Sepete ekle: state degisince buton otomatik guncellenir.
          child: ListenableBuilder(
            listenable: cart,
            builder: (context, _) {
              final inBag = cart.contains(product);
              return Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FİYAT', style: label(context, size: 9.5)),
                      const SizedBox(height: 2),
                      Text(product.priceText,
                          style: serif(22, weight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: inBag
                            ? () => Navigator.pushNamed(
                                context, CartScreen.routeName)
                            : () {
                                cart.add(product, shade: _shadeName);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${product.name} çantaya eklendi'),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                        child: Text(
                          inBag ? 'Çantamı gör' : 'Çantaya ekle',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 18, color: Colors.black87),
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: c.muted)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
