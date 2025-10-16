import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'models/product_model.dart';
import 'products/products_page.dart';
import 'pocketbase_client.dart';
import 'widgets/category_chip.dart';
import 'widgets/product_card.dart';
import 'widgets/review_card.dart';
import 'seed/seed_products.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await seedProductsIfNeeded(
      collection: 'products',
      minCount: 8,
      batch: 8,
    );
  } catch (e) {
    debugPrint('Seed error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FOODJKH',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFF7043),
        scaffoldBackgroundColor: const Color(0xFFFFF8F3),
        fontFamily: 'Poppins',
      ),
      home: const ShopPage(),
    );
  }
}

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  int _currentIndex = 0;
  List<Product> _products = [];
  bool _isLoading = true;

  static const List<Review> popularReviews = [
    Review(
      reviewerName: 'Jane D.',
      rating: 5.0,
      comment: 'The Pad Thai was delicious! Great taste and portion 🍜',
    ),
    Review(
      reviewerName: 'Mike L.',
      rating: 4.8,
      comment: 'Love their smoothies! Fresh and healthy 🥤',
    ),
    Review(
      reviewerName: 'Amy S.',
      rating: 5.0,
      comment: 'Desserts are a must-try! The mango sticky rice is perfect 🍰',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final records = await pb.collection('products').getFullList(sort: '-created');
      setState(() {
        _products = records.map(Product.fromRecord).toList();
        _isLoading = false;
      });
    } on ClientException catch (e) {
      debugPrint('Error fetching products: ${e.response}');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 🔹 Header Section (ไม่มีรูป ใช้ gradient แทน)
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF7043), Color(0xFFFFA726)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.only(top: 60, left: 24, right: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foodie Haven 🍽️',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Discover your next favorite meal!',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🔹 Search Bar
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Search for dishes, drinks, or desserts...',
                  border: InputBorder.none,
                  icon: Icon(Icons.search_rounded, color: Colors.orangeAccent),
                ),
              ),
            ),
          ),

          // 🔹 Category Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Categories 🍕',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: const [
                      CategoryChip(
                        label: 'Main Dishes',
                        color: Color(0xFFFFAB91),
                        icon: Icons.restaurant_menu_rounded,
                      ),
                      CategoryChip(
                        label: 'Desserts',
                        color: Color(0xFFFFCC80),
                        icon: Icons.cake_rounded,
                      ),
                      CategoryChip(
                        label: 'Drinks',
                        color: Color(0xFF80CBC4),
                        icon: Icons.local_drink_rounded,
                      ),
                      CategoryChip(
                        label: 'Snacks',
                        color: Color(0xFFB39DDB),
                        icon: Icons.fastfood_rounded,
                      ),
                      CategoryChip(
                        label: 'Salads',
                        color: Color(0xFFA5D6A7),
                        icon: Icons.eco_rounded,
                      ),
                      CategoryChip(
                        label: 'Specials',
                        color: Color(0xFFFF8A65),
                        icon: Icons.star_rate_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 🔹 Product Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Chef’s Specials 👨‍🍳',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProductsPage()),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    label: const Text('View All'),
                  ),
                ],
              ),
            ),
          ),

          // 🔹 Product Slider
          SliverToBoxAdapter(
            child: SizedBox(
              height: 290,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : (_products.isEmpty
                      ? const Center(child: Text('No dishes found'))
                      : PageView.builder(
                          controller:
                              PageController(viewportFraction: 0.75, initialPage: _currentIndex),
                          padEnds: false,
                          onPageChanged: (i) => setState(() => _currentIndex = i),
                          itemCount: _products.length,
                          itemBuilder: (_, index) => ProductCard(product: _products[index]),
                        )),
            ),
          ),

          // 🔹 Reviews Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Customer Favorites ❤️',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  Column(
                    children: popularReviews
                        .map(
                          (review) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: ReviewCard(review: review),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
