class ProductModel {
  final String id;
  final String brand;
  final String name;
  final String category;
  final String description;
  final double price;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.brand,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final parsedPrice = double.tryParse(json['price']?.toString() ?? '') ?? 0.0;
    final rawImage = json['image_link']?.toString() ?? '';
    final normalizedImage = rawImage.startsWith('//')
        ? 'https:$rawImage'
        : rawImage;

    return ProductModel(
      id: json['id']?.toString() ?? '',
      brand: (json['brand']?.toString().trim().isNotEmpty ?? false)
          ? json['brand'].toString()
          : 'SOLE',
      name: json['name']?.toString() ?? 'Cosmetic Formula',
      category: json['product_type']?.toString() ?? 'Cosmetics',
      description: (json['description']?.toString().trim().isNotEmpty ?? false)
          ? json['description'].toString().trim()
          : 'Formulated for smooth application and daily skin comfort.',
      price: parsedPrice > 0 ? parsedPrice : 24.00,
      imageUrl: normalizedImage,
    );
  }
}
