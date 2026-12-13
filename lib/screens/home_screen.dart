import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../data/cart_store.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';
import 'detail_screen.dart';

/// Ana sayfa: baslik, tema dugmesi, arama, banner, kategori filtresi ve GridView.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _all = 'Tümü';

  final CartStore _cart = CartStore.instance;
  List<Product> _products = [];
  String _query = '';
  String _category = _all;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  /// JSON simulasyonu: assets/products.json dosyasindan veri okunur.
  Future<void> _loadProducts() async {
    try {
      final raw = await rootBundle.loadString('assets/products.json');
      final list = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _products = list
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Ürünler yüklenemedi: $e';
        _loading = false;
      });
    }
  }

  List<String> get _categories =>
      [_all, ..._products.map((p) => p.category).toSet()];

  /// Arama + kategori filtresi
  List<Product> get _filtered {
    final q = _query.trim().toLowerCase();
    return _products.where((p) {
      final okCategory = _category == _all || p.category == _category;
      final okQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.tagline.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return okCategory && okQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: c.accent))
            : _error != null
                ? Center(child: Text(_error!))
                : _buildContent(c),
      ),
    );
  }

  Widget _buildContent(AppPalette c) {
    final products = _filtered;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(c)),
        SliverToBoxAdapter(child: _buildSearch(c)),
        SliverToBoxAdapter(child: _buildBanner()),
        SliverToBoxAdapter(child: _buildCategories(c)),
        if (products.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text('Ürün bulunamadı', style: TextStyle(color: c.muted)),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 18,
                crossAxisSpacing: 16,
                childAspectRatio: 0.6,
              ),
              itemCount: products.length,
              itemBuilder: (context, i) => _ProductCard(product: products[i]),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(AppPalette c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PARİS · GÜZELLİK EVİ',
                    style: label(context, color: c.gold)),
                const SizedBox(height: 4),
                Text('Maison Éclat', style: serif(28, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  'Fark edilmek için tasarlanmış lüks makyaj.',
                  style: serif(13,
                      weight: FontWeight.w400, italic: true, color: c.muted),
                ),
              ],
            ),
          ),
          // Karanlik / aydinlik mod dugmesi
          IconButton(
            tooltip: isDark ? 'Aydınlık mod' : 'Karanlık mod',
            onPressed: () {
              themeModeNotifier.value =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          // Sepet ikonu: sepet degisince rozet otomatik guncellenir.
          ListenableBuilder(
            listenable: _cart,
            builder: (context, _) => IconButton(
              onPressed: () =>
                  Navigator.pushNamed(context, CartScreen.routeName),
              icon: Badge(
                backgroundColor: c.accent,
                isLabelVisible: _cart.count > 0,
                label: Text('${_cart.count}'),
                child: const Icon(Icons.local_mall_outlined, size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch(AppPalette c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: TextField(
        onChanged: (v) => setState(() => _query = v),
        cursorColor: c.accent,
        decoration: InputDecoration(
          hintText: 'Ruj, far paleti, fondöten ara…',
          hintStyle: TextStyle(fontSize: 13, color: c.muted),
          prefixIcon: Icon(Icons.search, size: 20, color: c.muted),
          filled: true,
          fillColor: c.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: c.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: c.accent),
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/images/banner.png',
          width: double.infinity,
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }

  /// Yatay kaydirilan kategori filtreleri
  Widget _buildCategories(AppPalette c) {
    final cats = _categories;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final name = cats[i];
          final selected = name == _category;
          return ChoiceChip(
            label: Text(name),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => _category = name),
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : c.ink,
            ),
            selectedColor: c.accent,
            backgroundColor: c.surface,
            side: BorderSide(color: selected ? c.accent : c.line),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30)),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: () {
        // Route Arguments ile urunu detay sayfasina tasi
        Navigator.pushNamed(
          context,
          DetailScreen.routeName,
          arguments: product,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Hero(
              tag: 'product-${product.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  product.image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(trUpper(product.category),
              style: label(context, color: c.gold, size: 9.5)),
          const SizedBox(height: 3),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: serif(14, weight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            product.priceText,
            style: serif(14, weight: FontWeight.w700, color: c.accent),
          ),
        ],
      ),
    );
  }
}
