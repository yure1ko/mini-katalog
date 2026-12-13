import 'dart:ui' show Color;

/// Urun rengi / tonu (ornek: "Cardinal Red", #9A1432).
class Shade {
  final String name;
  final String hex;

  const Shade({required this.name, required this.hex});

  factory Shade.fromJson(Map<String, dynamic> json) =>
      Shade(name: json['name'] as String, hex: json['color'] as String);

  Map<String, dynamic> toJson() => {'name': name, 'color': hex};

  /// "#RRGGBB" -> Color
  Color get color => Color(int.parse(hex.replaceFirst('#', '0xFF')));
}

/// Urun veri modeli (JSON mantigi, fromJson / toJson).
class Product {
  final int id;
  final String name;
  final String category;
  final String tagline;
  final String description;
  final double price;
  final String image;
  final Map<String, String> specs;
  final List<Shade> shades;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.description,
    required this.price,
    required this.image,
    required this.specs,
    required this.shades,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawSpecs = (json['specs'] as Map<String, dynamic>?) ?? {};
    final rawShades = (json['shades'] as List<dynamic>?) ?? [];
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      category: (json['category'] as String?) ?? 'Other',
      tagline: (json['tagline'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String,
      specs: rawSpecs.map((k, v) => MapEntry(k, v.toString())),
      shades: rawShades
          .map((e) => Shade.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'tagline': tagline,
        'description': description,
        'price': price,
        'image': image,
        'specs': specs,
        'shades': shades.map((s) => s.toJson()).toList(),
      };

  String get priceText => '€${price.toStringAsFixed(0)}';
}
