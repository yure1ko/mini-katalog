import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// Basit alisveris cantasi (simulasyon). Ekstra paket kullanilmadan,
/// Flutter'in kendi ChangeNotifier sinifi ile state guncellenir.
class CartStore extends ChangeNotifier {
  CartStore._();
  static final CartStore instance = CartStore._();

  /// Ucretsiz kargo siniri (euro)
  static const double freeShippingLimit = 150;

  /// Bir urunden en fazla kac adet alinabilir
  static const int maxQuantity = 10;

  final List<Product> _items = [];
  final Map<int, String> _shadeById = {};
  final Map<int, int> _quantityById = {};

  List<Product> get items => List.unmodifiable(_items);

  /// Cantadaki toplam adet (ana sayfadaki rozet icin)
  int get count => _quantityById.values.fold(0, (sum, q) => sum + q);

  /// Toplam tutar (fiyat x adet)
  double get total =>
      _items.fold(0, (sum, p) => sum + p.price * quantityOf(p));

  bool contains(Product p) => _items.any((e) => e.id == p.id);

  /// Urune ait secilen ton adi (yoksa null)
  String? shadeOf(Product p) => _shadeById[p.id];

  /// Urunun cantadaki adedi (yoksa 0)
  int quantityOf(Product p) => _quantityById[p.id] ?? 0;

  void add(Product p, {String? shade}) {
    if (contains(p)) return;
    _items.add(p);
    _quantityById[p.id] = 1;
    if (shade != null) _shadeById[p.id] = shade;
    notifyListeners();
  }

  /// Adedi 1 arttirir (en fazla [maxQuantity])
  void increase(Product p) {
    final q = quantityOf(p);
    if (q == 0 || q >= maxQuantity) return;
    _quantityById[p.id] = q + 1;
    notifyListeners();
  }

  /// Adedi 1 azaltir (en az 1; silmek icin remove kullanilir)
  void decrease(Product p) {
    final q = quantityOf(p);
    if (q <= 1) return;
    _quantityById[p.id] = q - 1;
    notifyListeners();
  }

  void remove(Product p) {
    _items.removeWhere((e) => e.id == p.id);
    _shadeById.remove(p.id);
    _quantityById.remove(p.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _shadeById.clear();
    _quantityById.clear();
    notifyListeners();
  }
}
