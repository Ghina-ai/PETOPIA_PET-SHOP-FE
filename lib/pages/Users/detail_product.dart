import 'package:fe/pages/Admin/Editproduct.dart';
import 'package:fe/pages/Users/cart.dart';
import 'package:fe/pages/Users/checkout.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;
  final ValueChanged<Map<String, dynamic>>? onAddToCart;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductDetailPage({
    super.key,
    required this.product,
    this.onAddToCart,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);

  bool isAdmin = false;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    checkRole();
  }

  Future<void> checkRole() async {
    final prefs = await SharedPreferences.getInstance();
    final roleId = prefs.getInt('roleId');

    if (!mounted) return;

    setState(() {
      isAdmin = roleId == 1;
    });
  }

  String get productName {
    return widget.product['name']?.toString() ??
        widget.product['product_name']?.toString() ??
        widget.product['title']?.toString() ??
        'Product';
  }

  String get productCategory {
    dynamic category =
        widget.product['category'] ??
        widget.product['categoryName'] ??
        widget.product['category_name'];

    if (category is Map) {
      category =
          category['name'] ?? category['category_name'] ?? category['title'];
    }

    final result = category?.toString().trim() ?? '';
    return result.isNotEmpty ? result : '';
  }

  String get productDescription {
    final description = widget.product['description']?.toString().trim() ?? '';

    return description.isNotEmpty ? description : 'No description available.';
  }

  String get productImage {
    return widget.product['image']?.toString() ??
        widget.product['image_url']?.toString() ??
        '';
  }

  double get productPrice {
    return double.tryParse(widget.product['price']?.toString() ?? '0') ?? 0;
  }

  int get productStock {
    return int.tryParse(widget.product['stock']?.toString() ?? '0') ?? 0;
  }

  String formatRupiah(num value) {
    final formatted = value.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  Future<void> showProductMenu(String value) async {
    if (value == 'edit') {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditProductPage(product: widget.product),
        ),
      );

      if (result == true && mounted) {
        Navigator.pop(context, true);
      }
    } else if (value == 'delete') {
      await confirmDelete();
    }
  }

  Future<void> confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Product?',
            style: TextStyle(color: brown, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete "$productName"?',
            style: const TextStyle(color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: brown)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      if (widget.onDelete != null) {
        widget.onDelete!();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delete Product is not connected yet.')),
        );
      }
    }
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.white.withOpacity(0.85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: brown, size: 22),
        ),
      ),
    );
  }

  void increaseQuantity() {
    if (quantity < productStock) {
      setState(() {
        quantity++;
      });
    }
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  void addToCart() {
    if (productStock <= 0) return;

    final productWithQuantity = {...widget.product, 'quantity': quantity};

    if (widget.onAddToCart != null) {
      widget.onAddToCart!(productWithQuantity);
    } else {
      CartService.addProduct(productWithQuantity);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$productName added to cart'),
        backgroundColor: orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> buyNow() async {
    if (productStock <= 0) return;

    final selectedProduct = {...widget.product, 'quantity': quantity};

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutPage(selectedProducts: [selectedProduct]),
      ),
    );
  }

  Widget buildQuantitySelector() {
    return Row(
      children: [
        const Text(
          'Quantity',
          style: TextStyle(
            color: brown,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5EF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: quantity > 1 ? decreaseQuantity : null,
                icon: const Icon(Icons.remove),
                color: brown,
                disabledColor: Colors.grey.shade400,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 36),
              ),
              SizedBox(
                width: 30,
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                onPressed: quantity < productStock ? increaseQuantity : null,
                icon: const Icon(Icons.add),
                color: brown,
                disabledColor: Colors.grey.shade400,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 36),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // SELURUH KONTEN BISA DI-SCROLL
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PRODUCT IMAGE
                    SizedBox(
                      height: 320,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Colors.white,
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

                          Positioned(
                            top: 15,
                            left: 15,
                            child: _circleButton(
                              icon: Icons.arrow_back,
                              onTap: () => Navigator.pop(context),
                            ),
                          ),

                          if (isAdmin)
                            Positioned(
                              top: 15,
                              right: 15,
                              child: Material(
                                color: Colors.white.withOpacity(0.9),
                                shape: const CircleBorder(),
                                child: PopupMenuButton<String>(
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: brown,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  onSelected: showProductMenu,
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.edit_outlined,
                                            color: brown,
                                            size: 20,
                                          ),
                                          SizedBox(width: 10),
                                          Text('Edit Product'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Delete Product',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // PRODUCT INFORMATION
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // CATEGORY + AVAILABLE
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (productCategory.isNotEmpty)
                                Text(
                                  productCategory,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF9F9F9F),
                                  ),
                                )
                              else
                                const SizedBox(),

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
                                  productStock > 0
                                      ? 'Available'
                                      : 'Out of Stock',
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

                          const SizedBox(height: 12),

                          // PRODUCT NAME
                          Text(
                            productName,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: brown,
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: Color(0xFFFFB800),
                                size: 17,
                              ),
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
                            ],
                          ),

                          if (!isAdmin && productStock > 0) ...[
                            const SizedBox(height: 15),
                            buildQuantitySelector(),
                          ],

                          const SizedBox(height: 17),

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

                          Text(
                            productDescription,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // BUTTON TETAP DI BAWAH, TIDAK IKUT SCROLL
            if (!isAdmin)
              Container(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // ADD TO CART
                    SizedBox(
                      width: 54,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: productStock > 0 ? addToCart : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: orange,
                          disabledForegroundColor: Colors.grey,
                          side: const BorderSide(color: orange, width: 1.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 23,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // BUY NOW
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: productStock > 0 ? buyNow : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade300,
                            disabledForegroundColor: Colors.grey,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            productStock > 0 ? 'Buy Now' : 'Out of Stock',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
