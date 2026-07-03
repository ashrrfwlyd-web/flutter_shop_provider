import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class ShopProvider with ChangeNotifier {
  List<Product> _items = [];
  Map<String, CartItem> _cartItems = {};

  bool _isLoading = false;
  bool _isOffline = false;

  List<Product> get items => [..._items];
  List<Product> get favoriteItems => _items.where((prod) => prod.isFavorite).toList();
  Map<String, CartItem> get cartItems => {..._cartItems};
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  double get totalAmount {
    var total = 0.0;
    _cartItems.forEach((key, cartItem) => total += cartItem.price * cartItem.quantity);
    return total;
  }

  // --- 1. جلب البيانات من API ودعم وضع الـ Offline ---
  Future<void> fetchAndSetProducts() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    // استخدمنا رابط حقيقي لبيانات منتجات اختبارية (FakeStore API)
    final url = Uri.parse('https://fakestoreapi.com/products');

    try {
      // نحاول الاتصال بالإنترنت
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final extractedData = json.decode(response.body) as List<dynamic>;

        // حفظنا البيانات في الذاكرة كـ Cache لوضع الأوفلاين
        prefs.setString('cached_products', response.body);
        _isOffline = false;

        _processLoadedData(extractedData, prefs);
      }
    } catch (error) {
      // إذا فشل الاتصال (لا يوجد إنترنت) -> وضع Offline
      _isOffline = true;
      final cachedData = prefs.getString('cached_products'); // نقرأ البيانات المحفوظة سابقاً

      if (cachedData != null) {
        final extractedData = json.decode(cachedData) as List<dynamic>;
        _processLoadedData(extractedData, prefs);
      } else {
        _items = []; // لا يوجد إنترنت ولم يتم حفظ بيانات من قبل
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // دالة مساعدة لتحويل البيانات واسترجاع المفضلة المحفوظة
  void _processLoadedData(List<dynamic> extractedData, SharedPreferences prefs) {
    // نجلب قائمة الـ IDs للمنتجات اللي فضلها المستخدم سابقاً
    List<String> favIds = prefs.getStringList('favorite_ids') ?? [];

    final List<Product> loadedProducts = [];
    for (var prodData in extractedData) {
      Product product = Product.fromJson(prodData);

      // إذا كان المنتج ضمن المفضلة المحفوظة، نضيء القلب
      if (favIds.contains(product.id)) {
        product.isFavorite = true;
      }
      loadedProducts.add(product);
    }
    _items = loadedProducts;
  }

  // --- 2. حفظ المفضلة محلياً (Local Storage) ---
  Future<void> toggleFavorite(String id) async {
    final productIndex = _items.indexWhere((prod) => prod.id == id);
    if (productIndex >= 0) {
      // تغيير حالة المفضلة
      _items[productIndex].isFavorite = !_items[productIndex].isFavorite;
      notifyListeners();

      // حفظ التحديث في الذاكرة ليظل بعد إغلاق التطبيق
      final prefs = await SharedPreferences.getInstance();
      List<String> favIds = prefs.getStringList('favorite_ids') ?? [];

      if (_items[productIndex].isFavorite) {
        if (!favIds.contains(id)) favIds.add(id); // إضافة للمفضلة
      } else {
        favIds.remove(id); // إزالة من المفضلة
      }
      await prefs.setStringList('favorite_ids', favIds);
    }
  }

  // --- دوال السلة (كما هي لم تتغير) ---
  void addItemToCart(String productId, double price, String title, String imageUrl) {
    if (_cartItems.containsKey(productId)) {
      _cartItems.update(productId, (existing) => CartItem(
          id: existing.id, title: existing.title, price: existing.price, imageUrl: existing.imageUrl, quantity: existing.quantity + 1));
    } else {
      _cartItems.putIfAbsent(productId, () => CartItem(
          id: DateTime.now().toString(), title: title, price: price, imageUrl: imageUrl, quantity: 1));
    }
    notifyListeners();
  }

  void removeCartItem(String productId) {
    _cartItems.remove(productId);
    notifyListeners();
  }

  void decreaseCartQuantity(String productId) {
    if (!_cartItems.containsKey(productId)) return;
    if (_cartItems[productId]!.quantity > 1) {
      _cartItems.update(productId, (existing) => CartItem(
          id: existing.id, title: existing.title, price: existing.price, imageUrl: existing.imageUrl, quantity: existing.quantity - 1));
    } else {
      _cartItems.remove(productId);
    }
    notifyListeners();
  }
}