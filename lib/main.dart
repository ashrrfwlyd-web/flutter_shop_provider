import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'shop_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ShopProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce App',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E2C),
        primaryColor: Colors.blueAccent,
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    // هذه الدالة تعمل مرة واحدة عند فتح التطبيق لجلب البيانات من الإنترنت أو من الذاكرة
    if (_isInit) {
      context.read<ShopProvider>().fetchAndSetProducts().then((_) {
        // التحقق مما إذا كنا في وضع الأوفلاين لإظهار رسالة
        if (context.read<ShopProvider>().isOffline) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Offline Mode: Showing last saved products ⚡', style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
      });
      _isInit = false;
    }
    super.didChangeDependencies();
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoriesScreen(),
    const FavoritesScreen(),
    const CartScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF2A2A3D),
        selectedItemColor: Colors.amberAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
        ],
      ),
    );
  }
}

// --- 1. شاشة الرئيسية ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final products = provider.items;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Today Deals', style: TextStyle(fontWeight: FontWeight.bold)),
            // إظهار أيقونة سحابة مقطوعة إذا كنا أوفلاين
            if (provider.isOffline) ...[
              const SizedBox(width: 10),
              const Icon(Icons.cloud_off, color: Colors.orange, size: 20),
            ]
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      // إذا كان جاري التحميل نظهر دائرة، وإلا نظهر المنتجات
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amberAccent))
          : products.isEmpty
          ? const Center(child: Text('No products available'))
          : GridView.builder(
        padding: const EdgeInsets.all(15),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.60, // تم تعديل المقاس ليتناسب مع الصور الحقيقية
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemCount: products.length,
        itemBuilder: (context, i) {
          final prod = products[i];
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A3D),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    // عرض الصورة الحقيقية من الإنترنت
                    Container(
                      height: 110,
                      width: double.infinity,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white, // خلفية بيضاء لصور المنتجات
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          prod.imageUrl,
                          fit: BoxFit.contain,
                          // إذا فشل تحميل الصورة يظهر أيقونة بديلة
                          errorBuilder: (ctx, err, stack) => const Icon(Icons.image_not_supported, color: Colors.grey, size: 50),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        icon: Icon(prod.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.redAccent),
                        onPressed: () => context.read<ShopProvider>().toggleFavorite(prod.id),
                      ),
                    )
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    prod.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // لقص النص الطويل
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 5),
                Text('\$${prod.price}', style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      minimumSize: const Size(110, 35),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  onPressed: () {
                    context.read<ShopProvider>().addItemToCart(prod.id, prod.price, prod.title, prod.imageUrl);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to Cart'), duration: Duration(seconds: 1)));
                  },
                  child: const Text('Add to Cart', style: TextStyle(fontSize: 12, color: Colors.white)),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- 2. شاشة التصنيفات ---
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> cats = [
      {'name': 'Electronics', 'icon': Icons.electrical_services},
      {'name': 'Fashion', 'icon': Icons.checkroom},
      {'name': 'Sports', 'icon': Icons.sports_soccer},
      {'name': 'Perfumes', 'icon': Icons.sanitizer},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Categories'), backgroundColor: Colors.transparent, elevation: 0),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 20, mainAxisSpacing: 20),
        itemCount: cats.length,
        itemBuilder: (context, i) => Container(
          decoration: BoxDecoration(color: const Color(0xFF2A2A3D), borderRadius: BorderRadius.circular(15)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(cats[i]['icon'], size: 50, color: Colors.blueAccent),
              const SizedBox(height: 10),
              Text(cats[i]['name']),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 3. شاشة المفضلة ---
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<ShopProvider>().favoriteItems;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites'), backgroundColor: Colors.transparent, elevation: 0),
      body: favs.isEmpty
          ? const Center(child: Text('Your favorites list is empty'))
          : ListView.builder(
        itemCount: favs.length,
        itemBuilder: (context, i) => Card(
          margin: const EdgeInsets.all(10),
          color: const Color(0xFF2A2A3D),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(favs[i].imageUrl, fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.image, color: Colors.grey)),
              ),
            ),
            title: Text(favs[i].title, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              icon: const Icon(Icons.favorite, color: Colors.redAccent),
              onPressed: () => context.read<ShopProvider>().toggleFavorite(favs[i].id),
            ),
          ),
        ),
      ),
    );
  }
}

// --- 4. شاشة السلة ---
class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<ShopProvider>();
    final cartItems = cart.cartItems.values.toList();
    final cartKeys = cart.cartItems.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Cart'), backgroundColor: Colors.transparent, elevation: 0),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, i) => Card(
                margin: const EdgeInsets.all(10),
                color: const Color(0xFF2A2A3D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(cartItems[i].imageUrl, fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.image, color: Colors.grey)),
                    ),
                  ),
                  title: Text(cartItems[i].title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('\$${(cartItems[i].price * cartItems[i].quantity).toStringAsFixed(2)}', style: const TextStyle(color: Colors.amberAccent)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.white), onPressed: () => cart.decreaseCartQuantity(cartKeys[i])),
                      Text('${cartItems[i].quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.white), onPressed: () => cart.addItemToCart(cartKeys[i], cartItems[i].price, cartItems[i].title, cartItems[i].imageUrl)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF2A2A3D),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('\$${cart.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: cartItems.isEmpty ? null : () {},
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amberAccent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                    child: const Text('Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}