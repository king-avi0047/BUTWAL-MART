import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/currency_provider.dart';
import '../widgets/shimmer_loader.dart';
import 'product_detail_screen.dart';
import 'category_screen.dart';
import 'account_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Category> _categories = [];
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<Product> _recommendations = [];
  bool _isLoading = true;
  int _selectedIndex = 0; // For Bottom Navigation
  int? _selectedCategoryId; // Added for category filtering
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userEmail = prefs.getString('user_email');

      if (_categories.isEmpty) {
        _categories = await _apiService.getCategories();
      }
      
      // Fetch products and recommendations in parallel
      final results = await Future.wait([
        _apiService.getProducts(categoryId: _selectedCategoryId),
        _apiService.getRecommendations(email: userEmail),
      ]);

      _allProducts = results[0];
      _recommendations = results[1];
      
      _applyFilters();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) print('Error fetching data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredProducts = _allProducts;
      } else {
        _filteredProducts = _allProducts
            .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                          p.categoryName.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
      }
    });
  }

  void _onCategorySelected(int? id) {
    if (_selectedCategoryId == id) return;
    setState(() {
      _selectedCategoryId = id;
    });
    _fetchData();
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
       Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CategoryScreen()),
      ).then((_) => setState(() => _selectedIndex = 0));
    } else if (index == 2) {
       Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AccountScreen()),
      ).then((_) => setState(() => _selectedIndex = 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = Provider.of<CurrencyProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final size = MediaQuery.of(context).size;
    final bool isDesktop = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: isDesktop ? 1200 : double.infinity),
          child: RefreshIndicator(
            onRefresh: _fetchData,
            color: const Color(0xFF00A693),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
            // Custom Sliver AppBar
            SliverAppBar(
              expandedHeight: 0,
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: const Color(0xFF00A693),
              title: Text(
                'Butwal Mart',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              actions: [
                _buildAppBarAction(
                  icon: Icons.currency_exchange,
                  onTap: () => _showCurrencyPicker(context, currency),
                ),
                Stack(
                  children: [
                    _buildAppBarAction(
                      icon: Icons.shopping_cart_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      ),
                    ),
                    if (cart.totalQuantity > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: FadeInDown(
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            child: Text(
                              '${cart.totalQuantity}',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),

            // Search Bar Area
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Hero(
                  tag: 'search_bar',
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Adjusted margin to 0,0 as padding is already on parent
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: TextField(
              controller: _searchController, // Retained controller
              onChanged: (value) { // Updated onChanged
                setState(() {
                  _searchQuery = value;
                  _applyFilters();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search fresh items...', // Updated hintText
                hintStyle: GoogleFonts.outfit(color: Colors.grey[400], fontSize: 14), // Updated hintStyle
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00A693), size: 20), // Updated prefixIcon size
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () { // Updated onPressed
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                            _applyFilters();
                          });
                        })
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none, // Changed to BorderSide.none
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF00A693), width: 1),
                ),
              ),
            ),
          ),
                  ),
                ),
              ),
            ),

            if (_searchQuery.isEmpty) ...[
              // Premium Banner Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: CarouselSlider(
                    options: CarouselOptions(
                      height: 180,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      aspectRatio: 16 / 9,
                      autoPlayCurve: Curves.fastOutSlowIn,
                      enableInfiniteScroll: true,
                      autoPlayAnimationDuration: const Duration(milliseconds: 800),
                      viewportFraction: 0.92,
                    ),
                    items: [1, 2, 3].map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [Colors.teal.shade400, Colors.teal.shade700],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -20,
                                  bottom: -20,
                                  child: Icon(Icons.shopping_bag_outlined, size: 150, color: Colors.white.withOpacity(0.1)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                        child: Text('HOT DEALS', style: GoogleFonts.outfit(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                      ),
                                      const SizedBox(height: 12),
                                      Text('Fresh Items\nlucky discount', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1)),
                                      const SizedBox(height: 8),
                                      Text('Up to 50% Off Today', style: GoogleFonts.outfit(fontSize: 14, color: Colors.white70)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Categories Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Explore Categories', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryScreen())),
                        child: Text('View All', style: GoogleFonts.outfit(color: const Color(0xFF00A693), fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),

              // Horizontal Categories List
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 100,
                  child: _isLoading && _categories.isEmpty
                      ? ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: 5,
                          itemBuilder: (_, __) => const Padding(
                            padding: EdgeInsets.only(right: 16),
                            child: ShimmerLoader.circular(width: 70, height: 70),
                          ),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _categories.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return _buildCategoryItem('All', Icons.grid_view_rounded, null, _selectedCategoryId == null);
                            }
                            final cat = _categories[index - 1];
                            return _buildCategoryItem(cat.name, Icons.category_rounded, cat.id, _selectedCategoryId == cat.id);
                          },
                        ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // User Recommendations (User-Based)
              if (_recommendations.isNotEmpty || _isLoading) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: Color(0xFF00A693), size: 18),
                        const SizedBox(width: 8),
                        Text('Picked for You', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 245,
                    child: _isLoading && _recommendations.isEmpty
                        ? ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.all(16),
                            itemCount: 3,
                            itemBuilder: (_, __) => Container(
                              width: 160,
                              margin: const EdgeInsets.only(right: 16),
                              child: ShimmerLoader.rectangular(height: 200, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.all(16),
                            itemCount: _recommendations.length,
                            itemBuilder: (context, index) {
                              final product = _recommendations[index];
                              return FadeInRight(
                                delay: Duration(milliseconds: index * 100),
                                child: Container(
                                  width: 170,
                                  margin: const EdgeInsets.only(right: 16),
                                  child: _buildProductCard(product, currency, cart, isCompact: true),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
              ],
            ],

            // Products Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  _searchQuery.isEmpty ? 'Explore All' : 'Search Results for "$_searchQuery"',
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
            ),

            // Products Grid
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: _isLoading && _filteredProducts.isEmpty
                  ? SliverGrid(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        childAspectRatio: 0.65,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => ShimmerLoader.rectangular(height: 250, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                        childCount: 6,
                      ),
                    )
                  : _filteredProducts.isEmpty
                      ? SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 80),
                            child: Column(
                              children: [
                                Icon(Icons.search_off_rounded, size: 60, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text("No products found", style: GoogleFonts.outfit(color: Colors.grey, fontSize: 16)),
                              ],
                            ),
                          ),
                        )
                      : SliverGrid(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            childAspectRatio: 0.68,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return FadeInUp(
                                delay: Duration(milliseconds: index * 50),
                                duration: const Duration(milliseconds: 400),
                                child: _buildProductCard(_filteredProducts[index], currency, cart),
                              );
                            },
                            childCount: _filteredProducts.length,
                          ),
                        ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: isDesktop ? null : _buildBottomNavigationBar(),
  );
}

  Widget _buildAppBarAction({required IconData icon, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onTap,
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, CurrencyProvider currency) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Currency', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...currency.availableCurrencies.map((cur) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(cur, style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                  trailing: currency.currentCurrency == cur ? const Icon(Icons.check_circle, color: Color(0xFF00A693)) : null,
                  onTap: () {
                    currency.setCurrency(cur);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        elevation: 0,
        backgroundColor: Colors.transparent,
        selectedItemColor: const Color(0xFF00A693),
        unselectedItemColor: Colors.grey[400],
        selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.outfit(fontSize: 12),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category_outlined), activeIcon: Icon(Icons.category_rounded), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String title, IconData icon, int? id, bool isSelected) {
    return GestureDetector(
      onTap: () => _onCategorySelected(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 85,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF00A693) : Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: (isSelected ? const Color(0xFF00A693) : Colors.black).withOpacity(isSelected ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: Icon(icon, color: isSelected ? Colors.white : const Color(0xFF00A693), size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF00A693) : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product, CurrencyProvider currency, CartProvider cart, {bool isCompact = false}) {
    String imageUrl = product.image;
    if (!kIsWeb) {
      if (imageUrl.contains('127.0.0.1')) imageUrl = imageUrl.replaceFirst('127.0.0.1', '10.0.2.2');
    }

    final String cardHeroTag = 'product_image_${product.id}_${isCompact ? "compact" : "grid"}';

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product, heroTag: cardHeroTag))),
        child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Hero(
                    tag: cardHeroTag,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const ShimmerLoader.rectangular(height: double.infinity),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[100],
                          child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: isCompact ? 5 : 10,
                      left: isCompact ? 5 : 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(color: Colors.orangeAccent, borderRadius: BorderRadius.circular(6)),
                        child: Text('${product.discountPercentage}% OFF', style: GoogleFonts.outfit(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isCompact ? 8 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: isCompact ? 13 : 15, color: Colors.black87),
                  ),
                  const SizedBox(height: 2),
                  if (!isCompact)
                    Text(
                      product.categoryName,
                      style: GoogleFonts.outfit(color: Colors.grey[500], fontSize: 11),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          currency.formatPrice(product.displayPrice),
                          style: GoogleFonts.outfit(color: const Color(0xFF00A693), fontWeight: FontWeight.bold, fontSize: isCompact ? 14 : 16),
                        ),
                      ),
                      _buildAddToCartButton(cart, product, isCompact: isCompact),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildAddToCartButton(CartProvider cart, Product product, {bool isCompact = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          cart.addItem(product);
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF334155),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.tealAccent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text('${product.name} added to cart', style: GoogleFonts.outfit(fontSize: 14))),
                ],
              ),
              action: SnackBarAction(
                label: 'CART',
                textColor: Colors.tealAccent,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(isCompact ? 6 : 8),
          decoration: BoxDecoration(
            color: const Color(0xFF00A693).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.add_shopping_cart_rounded, size: isCompact ? 16 : 18, color: const Color(0xFF00A693)),
        ),
      ),
    );
  }
}
