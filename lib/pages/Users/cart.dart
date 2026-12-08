import 'package:fe/pages/Users/checkout.dart';
import 'package:flutter/material.dart';


class CartService {
  static final ValueNotifier<List<Map<String, dynamic>>> cartItems =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static void addProduct(Map<String, dynamic> product) {
    final items = List<Map<String, dynamic>>.from(cartItems.value);

    final index = items.indexWhere(
      (item) => item['id'] == product['id'],
    );

    if (index != -1) {
      items[index]['quantity'] =
          (items[index]['quantity'] ?? 1) + 1;
    } else {
      items.add({
        ...product,
        'quantity': 1,
      });
    }

    cartItems.value = items;
  }

  static void removeProduct(dynamic id) {
    cartItems.value = cartItems.value
        .where((item) => item['id'] != id)
        .toList();
  }

  static void changeQuantity(dynamic id, int change) {
    final items = List<Map<String, dynamic>>.from(cartItems.value);

    final index = items.indexWhere((item) => item['id'] == id);

    if (index == -1) return;

    final quantity = (items[index]['quantity'] ?? 1) + change;

    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index]['quantity'] = quantity;
    }

    cartItems.value = items;
  }
}


class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Set<dynamic> selectedProducts = {};

  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color background = Color.fromARGB(255, 255, 255, 255);

  int get totalPrice {
    int total = 0;

    for (final item in CartService.cartItems.value) {
      if (selectedProducts.contains(item['id'])) {
        final price = num.tryParse(item['price'].toString()) ?? 0;
        final quantity = item['quantity'] ?? 1;

        total += price.toInt() * (quantity as int);
      }
    }

    return total;
  }

  String formatPrice(dynamic price) {
    final value = num.tryParse(price.toString()) ?? 0;
    return 'Rp ${value.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'My Cart',
          style: TextStyle(
            color: brown,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: CartService.cartItems,
        builder: (context, items, child) {
          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 75, color: orange),
                  SizedBox(height: 12),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      color: brown,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Add some products to get started',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // SELECT ALL
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10),
                child: Row(
                  children: [
                    Checkbox(
                      activeColor: orange,
                      value: items.isNotEmpty &&
                          items.every((item) =>
                              selectedProducts.contains(item['id'])),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            selectedProducts.addAll(
                              items.map((item) => item['id']),
                            );
                          } else {
                            selectedProducts.clear();
                          }
                        });
                      },
                    ),
                    const Text(
                      'Select all products',
                      style: TextStyle(
                        color: brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // PRODUCT LIST
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final id = item['id'];
                    final image = item['image'];
                    final quantity = item['quantity'] ?? 1;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            activeColor: orange,
                            value: selectedProducts.contains(id),
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  selectedProducts.add(id);
                                } else {
                                  selectedProducts.remove(id);
                                }
                              });
                            },
                          ),

                          // PRODUCT IMAGE
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: image != null && image.toString().isNotEmpty
                                ? Image.network(
                                    image.toString(),
                                    width: 85,
                                    height: 85,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const _ProductPlaceholder(),
                                  )
                                : const _ProductPlaceholder(),
                          ),

                          const SizedBox(width: 12),

                          // PRODUCT DETAILS
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name']?.toString() ?? 'Product',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: brown,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  formatPrice(item['price'] ?? 0),
                                  style: const TextStyle(
                                    color: orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    _quantityButton(
                                      icon: Icons.remove,
                                      onTap: () {
                                        CartService.changeQuantity(id, -1);
                                        if ((item['quantity'] ?? 1) <= 1) {
                                          selectedProducts.remove(id);
                                        }
                                      },
                                    ),

                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: Text(
                                        '$quantity',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    _quantityButton(
                                      icon: Icons.add,
                                      onTap: () {
                                        CartService.changeQuantity(id, 1);
                                      },
                                    ),

                                    const Spacer(),

                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          selectedProducts.remove(id);
                                        });
                                        CartService.removeProduct(id);
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),

      // BOTTOM TOTAL
      bottomNavigationBar: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: CartService.cartItems,
        builder: (context, items, child) {
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 15,
                  spreadRadius: 1,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total price',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatPrice(totalPrice),
                          style: const TextStyle(
                            color: brown,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  ElevatedButton(
                    onPressed: selectedProducts.isEmpty
                      ? null
                      : () async {
                          final selectedItems = items
                              .where(
                                (item) => selectedProducts.contains(item['id']),
                              )
                              .map((item) => Map<String, dynamic>.from(item))
                              .toList();

                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CheckoutPage(
                                selectedProducts: selectedItems,
                              ),
                            ),
                          );

                          if (result == true) {
                            for (final item in selectedItems) {
                              CartService.removeProduct(item['id']);
                            }

                            setState(() {
                              selectedProducts.clear();
                            });
                          }
                        },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      disabledBackgroundColor: const Color.fromARGB(255, 255, 255, 255),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Checkout',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0E7),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 16, color: brown),
      ),
    );
  }
}

class _ProductPlaceholder extends StatelessWidget {
  const _ProductPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 85,
      height: 85,
      color: const Color(0xFFFFF0E7),
      child: const Icon(
        Icons.pets,
        size: 35,
        color: Color(0xFFF28C52),
      ),
    );
  }
}
