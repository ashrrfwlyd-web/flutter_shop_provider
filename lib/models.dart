class Product {
  final String id;
  final String title;
  final double price;
  final String imageUrl;
  bool isFavorite;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    this.isFavorite = false,
  });

  // 1. دالة لتحويل البيانات القادمة من الإنترنت أو الذاكرة (JSON) إلى Product
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(), // نتأكد أن الـ ID نص
      title: json['title'] ?? 'No Title', // إذا لم يوجد اسم نضع قيمة افتراضية
      price: double.tryParse(json['price'].toString()) ?? 0.0, // نتأكد من تحويل السعر لرقم
      imageUrl: json['image'] ?? '📦', // صورة افتراضية
      isFavorite: json['isFavorite'] ?? false, // إذا كانت محفوظة كمفضلة نقرأها، وإلا false
    );
  }

  // 2. دالة لتحويل الـ Product إلى JSON عشان نحفظه في الذاكرة المحلية
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'image': imageUrl,
      'isFavorite': isFavorite,
    };
  }
}

// كلاس السلة كما هو لم يتغير
class CartItem {
  final String id;
  final String title;
  final int quantity;
  final double price;
  final String imageUrl;

  CartItem({
    required this.id,
    required this.title,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });
}