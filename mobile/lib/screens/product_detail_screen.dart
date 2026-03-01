import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/currency_provider.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({super.key, required this.product, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final currency = Provider.of<CurrencyProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final size = MediaQuery.of(context).size;
    final bool isDesktop = size.width > 900;

    String imageUrl = product.image;
    if (!kIsWeb) {
      if (imageUrl.contains('127.0.0.1')) {
        imageUrl = imageUrl.replaceFirst('127.0.0.1', '10.0.2.2');
      } else if (imageUrl.contains('localhost')) {
        imageUrl = imageUrl.replaceFirst('localhost', '10.0.2.2');
      }
    }

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(product.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: const EdgeInsets.all(40),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Side: Image
                Expanded(
                  flex: 1,
                  child: Hero(
                    tag: heroTag ?? 'product_image_${product.id}',
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey[100]),
                          errorWidget: (context, url, error) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 60),
                // Right Side: Details
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProductInfo(context, currency, cart, isDesktop: true),
                        const SizedBox(height: 40),
                        _buildDesktopActions(context, cart, product),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF00A693),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.9),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.black, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black, size: 20),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CartScreen()),
                        ),
                      ),
                      if (cart.totalQuantity > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                            child: Text(
                              '${cart.totalQuantity}',
                              style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(
                tag: heroTag ?? 'product_image_${product.id}',
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[200]),
                  errorWidget: (context, url, error) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              duration: const Duration(milliseconds: 500),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
                child: _buildProductInfo(context, currency, cart, isDesktop: false),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: isDesktop ? null : _buildMobileBuyBar(context, cart, product),
    );
  }

  Widget _buildProductInfo(BuildContext context, CurrencyProvider currency, CartProvider cart, {required bool isDesktop}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.categoryName.toUpperCase(),
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF00A693),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.name,
                    style: GoogleFonts.outfit(
                      fontSize: isDesktop ? 36 : 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (product.hasDiscount)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.orangeAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(
                  '${product.discountPercentage}% OFF',
                  style: GoogleFonts.outfit(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              currency.formatPrice(product.displayPrice),
              style: GoogleFonts.outfit(
                fontSize: isDesktop ? 40 : 32,
                color: const Color(0xFF00A693),
                fontWeight: FontWeight.bold,
              ),
            ),
            if (product.hasDiscount) ...[
              const SizedBox(width: 12),
              Text(
                currency.formatPrice(product.price),
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  color: Colors.grey[400],
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 20, color: Colors.grey[600]),
              const SizedBox(width: 12),
              Text(
                'Available Stock: ${product.stock} ${product.unit}',
                style: GoogleFonts.outfit(color: Colors.grey[600], fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text("About this product", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(
          product.description,
          style: GoogleFonts.outfit(fontSize: 15, color: Colors.black54, height: 1.6),
        ),
        if (product.specifications.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text("Specifications", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[100]!),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: product.specifications.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(entry.key, style: GoogleFonts.outfit(color: Colors.grey[600]))),
                      Expanded(child: Text(entry.value.toString(), style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.black87))),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDesktopActions(BuildContext context, CartProvider cart, Product product) {
    return Row(
      children: [
        Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.favorite_border_rounded, color: Colors.grey),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A693),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              shadowColor: const Color(0xFF00A693).withOpacity(0.3),
            ),
            onPressed: product.stock > 0 ? () => _addToCart(context, cart) : null,
            child: Text(
              product.stock > 0 ? 'Add to Cart' : 'Out of Stock',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileBuyBar(BuildContext context, CartProvider cart, Product product) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.favorite_border_rounded, color: Colors.grey),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A693),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: product.stock > 0 ? () => _addToCart(context, cart) : null,
                child: Text(
                  product.stock > 0 ? 'Add to Cart' : 'Out of Stock',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(BuildContext context, CartProvider cart) {
    cart.addItem(product);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('${product.name} added to cart'),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.tealAccent,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())),
        ),
      ),
    );
  }
}

