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
  final bool isSellerVerified;
  final String campusLocation;
  final String purchaseYear;
  final bool isNegotiable;
  final String status; // 'available', 'sold', 'pending'
  bool isFavorite;

  bool get isSold => status == 'sold';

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
    required this.campusLocation,
    required this.purchaseYear,
    this.isNegotiable = true,
    this.isSellerVerified = false,
    this.status = 'available',
    this.isFavorite = false,
  });
}
