import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  final Map<String, dynamic> product;
  final ValueChanged<Map<String, dynamic>>? onAddToCart;

  const ProductDetailPage({
    super.key,
    required this.product,
    this.onAddToCart,
  });

  static const Color orange = Color(0xFFF28C52);
  static const Color peach = Color(0xFFFFE1CC);
  static const Color brown = Color(0xFF754326);
  static const Color background = Color(0xFFFFFAF6);

  String get productName {
    return product['name']?.toString() ??
        product['product_name']?.toString() ??
        product['title']?.toString() ??
        'Product';
  }

  String get productDescription {
    return product['description']?.toString() ?? 'No description available.';
  }

  String get productImage {
    return product['image']?.toString() ??
        product['image_url']?.toString() ??
        '';
  }

  double get productPrice {
    return double.tryParse(product['price']?.toString() ?? '0') ?? 0;
  }

  int get productStock {
    return int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
  }

  String formatRupiah(num value) {
    final formatted = value.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $formatted';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // PRODUCT IMAGE SECTION
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color.fromARGB(255, 255, 255, 255),
                    child: productImage.isNotEmpty
                        ? Image.network(
                            productImage,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) {
                              return const Icon(
                                Icons.pets,
                                size: 100,
                                color: orange,
                              );
                            },
                          )
                        : const Icon(
                            Icons.pets,
                            size: 100,
                            color: orange,
                          ),
                  ),

                  // BACK BUTTON
                  Positioned(
                    top: 15,
                    left: 15,
                    child: _circleButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            // PRODUCT INFORMATION
            Expanded(
              flex: 6,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // NAME
                    Text(
                      productName,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // RATING
                    const Row(
                      children: [
                        Icon(Icons.star, color: Color(0xFFFFB800), size: 17),
                        SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: brown,
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          '(256 reviews)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // PRICE
                    Text(
                      formatRupiah(productPrice),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // STOCK
                    Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          color: orange,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Stock: $productStock',
                          style: const TextStyle(
                            color: brown,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: productStock > 0
                                ? const Color(0xFFE8F5E9)
                                : const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            productStock > 0 ? 'Available' : 'Out of Stock',
                            style: TextStyle(
                              color: productStock > 0
                                  ? Colors.green
                                  : Colors.red,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Divider(color: Color(0xFFEEEEEE)),

                    const SizedBox(height: 12),

                    // DESCRIPTION
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          productDescription,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ADD TO CART BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: productStock > 0
                            ? () {
                                if (onAddToCart != null) {
                                  onAddToCart!(product);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Add to cart is not connected yet.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            : null,
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: Text(
                          productStock > 0 ? 'Add to Cart' : 'Out of Stock',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: brown,
            size: 22,
          ),
        ),
      ),
    );
  }
}
