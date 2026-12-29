
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:product_card/product_card.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/category_chip.dart';
import 'product_detail_screen.dart';

class HomeTab extends StatefulWidget {
  @override
  _HomeTabState createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final ApiService apiService = ApiService();
  final StorageService storageService = StorageService();

  List<Product> allProducts = [];
  List<Product> displayedProducts = [];

  bool isLoading = true;
  String selectedCategory = 'all';

  final List<String> bannerTexts = [
    'Summer Sale - Up to 50% Off!',
    'Discover Our New Arrivals',
    'Find Your Favorite Products',
  ];

  final List<Color> bannerColors = [
    Colors.blue,
    Colors.purple,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      List<Product> products = await apiService.getProducts();

      if (!mounted) return;

      setState(() {
        allProducts = products;
        displayedProducts = products;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load products. Check your internet.'),
        ),
      );
    }
  }

  void filterByCategory(String category) {
    setState(() {
      selectedCategory = category;

      if (category == 'all') {
        displayedProducts = allProducts;
      } else {
        displayedProducts = allProducts
            .where((product) => product.category == category)
            .toList();
      }
    });
  }

  Future<void> addToCart(Product product) async {
    List<Product> cart = await storageService.loadCart();

    bool alreadyInCart = cart.any((item) => item.id == product.id);

    if (!alreadyInCart) {
      cart.add(product);
      await storageService.saveCart(cart);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alreadyInCart ? 'Already in your cart!' : 'Added to cart!',
        ),
      ),
    );
  }

  Widget buildCategoryButton(String category, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: CategoryChip(
        label: label,
        isSelected: selectedCategory == category,
        onTap: () => filterByCategory(category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ShopEase'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(height: 12),

                CarouselSlider(
                  options: CarouselOptions(
                    height: 140,
                    autoPlay: true,
                    autoPlayInterval: Duration(seconds: 3),
                    enlargeCenterPage: true,
                  ),
                  items: List.generate(
                    bannerTexts.length,
                    (index) {
                      return Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: bannerColors[index],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              bannerTexts[index],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 12),

                // Category filters using our custom component
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      buildCategoryButton('all', 'All'),
                      buildCategoryButton('electronics', 'Electronics'),
                      buildCategoryButton('jewelery', 'Jewelry'),
                      buildCategoryButton("men's clothing", "Men's"),
                      buildCategoryButton("women's clothing", "Women's"),
                    ],
                  ),
                ),

                SizedBox(height: 8),

                Expanded(
                  child: displayedProducts.isEmpty
                      ? Center(
                          child: Text('No products found.'),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.all(8),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.68,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: displayedProducts.length,
                          itemBuilder: (context, index) {
                            Product product = displayedProducts[index];

                            return ProductCard(
                              title: product.title,
                              price: product.price,
                              rating: product.rating,
                              imageUrl: product.image,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ProductDetailScreen(
                                      product: product,
                                    ),
                                  ),
                                );
                              },
                              onAddToCart: () {
                                addToCart(product);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
