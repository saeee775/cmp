class College {
  final String id;
  final String name;
  final String city;
  final String domain;

  College({
    required this.id,
    required this.name,
    required this.city,
    required this.domain,
  });
}

class Product {
  final String id;
  final String title;
  final String price;
  final String condition;
  final String collegeId; // Reference to College
  final String imageUrl;
  final String category;
  final String sellerId;
  final String sellerName;
  final double rating;
  final int reviews;
  bool isFavorite;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.condition,
    required this.collegeId,
    required this.imageUrl,
    required this.category,
    required this.sellerId,
    required this.sellerName,
    this.rating = 4.5,
    this.reviews = 12,
    this.isFavorite = false,
  });
}
