class Product {
  final String id;
  final String title;
  final String image;
  final List<String> gallery;
  final double price;
  final double originalPrice;
  final String category;
  final double rating;
  final int reviewCount;
  final String description;
  final bool isFlashSale;
  final bool isNewArrival;

  const Product({
    required this.id,
    required this.title,
    required this.image,
    this.gallery = const [],
    required this.price,
    required this.originalPrice,
    required this.category,
    this.rating = 4.5,
    this.reviewCount = 120,
    required this.description,
    this.isFlashSale = false,
    this.isNewArrival = false,
  });

  int get discountPercent {
    if (originalPrice <= price) return 0;
    return (((originalPrice - price) / originalPrice) * 100).round();
  }

  List<String> get images {
    if (gallery.isNotEmpty) return gallery;
    return [image];
  }
}

class CategoryModel {
  final String id;
  final String title;
  final String icon;
  final int colorValue;

  const CategoryModel({
    required this.id,
    required this.title,
    required this.icon,
    required this.colorValue,
  });
}
