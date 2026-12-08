import 'package:flutter/material.dart';
import 'package:fe/pages/Users/cart.dart';
import 'package:fe/pages/category.dart';
import 'package:fe/pages/Users/detail_product.dart';
import '../../services/api.dart';

class UserHomepage extends StatefulWidget {
  const UserHomepage({super.key});

  @override
  State<UserHomepage> createState() => _UserHomepageState();
}

class _UserHomepageState extends State<UserHomepage> {
  bool isLoadingCategories = true;
  List<Map<String, dynamic>> categories = [];

  bool isLoadingProducts = true;
  List<Map<String, dynamic>> products = [];

  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  final Color orange = const Color(0xFFF28C52);
  final Color background = const Color.fromARGB(255, 255, 255, 255);

  final Map<String, String> categoryImages = {
    'food': 'assets/category/food.jpg',
    'care': 'assets/category/Kit Banho A Seco Hidratante E Limpa Patas, Orelhas e Lágrimas.jpg',
    'accessories': 'assets/category/download (76).jpg',
    'toys': 'assets/category/Anna Averianova - Pet & Product Photographer _ Outdoor Lifestyle & Brand Visuals in Podgorica, Montenegro.jpg',
    'equipment': 'assets/category/Lovely Pets.jpg',
  };

  List<Map<String, dynamic>> get filteredProducts {
    if (searchQuery.trim().isEmpty) {
      return products;
    }

    final query = searchQuery.toLowerCase().trim();

    return products.where((product) {
      final name = product['name']?.toString() ?? '';
      final description = product['description']?.toString() ?? '';
      final categoryId = product['categoryId']?.toString();

      final category = categories.firstWhere(
        (item) => item['id']?.toString() == categoryId,
        orElse: () => {},
      );

      final categoryName = category['name']?.toString() ?? '';

      return name.toLowerCase().contains(query) ||
          description.toLowerCase().contains(query) ||
          categoryName.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
  }

  Future<void> fetchCategories() async {
    try {
      final response = await ApiServices.get('/categories');

      if (response is Map && response['success'] == true) {
        final categoryData = response['data'];

        final List<dynamic> categoryList = categoryData is List
            ? categoryData
            : categoryData is Map
            ? categoryData['categories'] ?? []
            : [];

        if (!mounted) return;

        setState(() {
          categories = categoryList
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoadingCategories = false;
        });
      } else {
        throw Exception('Format response kategori tidak sesuai');
      }
    } catch (e) {
      debugPrint('ERROR CATEGORIES: $e');

      if (!mounted) return;

      setState(() {
        isLoadingCategories = false;
        categories = [];
      });
    }
  }

  Future<void> fetchProducts() async {
    try {
      final response = await ApiServices.get('/products');

      if (response is Map && response['success'] == true) {
        final productData = response['data'];

        final List<dynamic> productList = productData is Map
            ? productData['products'] ?? []
            : [];

        if (!mounted) return;

        setState(() {
          products = productList
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoadingProducts = false;
        });
      } else {
        throw Exception('Format response produk tidak sesuai');
      }
    } catch (e) {
      debugPrint('ERROR PRODUCTS: $e');

      if (!mounted) return;

      setState(() {
        isLoadingProducts = false;
        products = [];
      });
    }
  }

  String formatPrice(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;

    return number.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  void openCategory(Map<String, dynamic> category) {
    if (isLoadingProducts) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk sedang dimuat, coba lagi sebentar.'),
        ),
      );
      return;
    }

    final categoryId = int.tryParse(category['id']?.toString() ?? '');

    if (categoryId == null) return;

    final categoryName = category['name']?.toString() ?? 'Kategori';

    final selectedProducts = products.where((product) {
      final productCategoryId = int.tryParse(
        product['categoryId']?.toString() ?? '',
      );

      return productCategoryId == categoryId;
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryProductsPage(
          categoryName: categoryName,
          products: selectedProducts,
        ),
      ),
    );
  }

  void openProductDetail(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(
          product: product,
          onAddToCart: (selectedProduct) {
            CartService.addProduct(selectedProduct);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Product added to cart')),
            );
          },
        ),
      ),
    );
  }

  void addToCart(Map<String, dynamic> product) {
    CartService.addProduct(product);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Product added to cart')));
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.fromARGB(255, 227, 141, 84),
                            Color.fromARGB(255, 240, 178, 136),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -50,
                            right: -40,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0x2EFFFFFF),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -30,
                            left: -30,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0x24FFFFFF),
                              ),
                            ),
                          ),
                          const Positioned(
                            right: 28,
                            top: 90,
                            child: Icon(
                              Icons.pets,
                              size: 96,
                              color: Color(0x1A754326),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(25, 18, 20, 32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Transform.translate(
                                  offset: const Offset(-15, 0), // geser ke kiri 10 pixel
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        'assets/Logo.png',
                                        width: 55,
                                        height: 55,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.pets,
                                                size: 35,
                                                color: Color(0xFF754326),
                                              );
                                            },
                                      ),
                                      const SizedBox(width: 3),
                                      const Text(
                                        'Petopia',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF754326),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 35),

                                Transform.translate(
                                  offset: const Offset(0, -20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'For Your\nLovely Pets',
                                        style: TextStyle(
                                          fontSize: 32,
                                          height: 1.1,
                                          letterSpacing: -0.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF754326),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Everything your furry friends need is here',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF754326),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -24,
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.only(left: 16, right: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search,
                            color: Color(0xFF999999),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 26,
                              child: TextField(
                                controller: searchController,
                                textAlignVertical: TextAlignVertical.center,
                                textInputAction: TextInputAction.search,
                                onChanged: (value) {
                                  setState(() {
                                    searchQuery = value;
                                  });
                                },
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF754326),
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Search food, toys, and pet care',
                                  hintStyle: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF999999),
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                          if (searchQuery.isNotEmpty)
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  searchController.clear();
                                  searchQuery = '';
                                });
                                FocusScope.of(context).unfocus();
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Color(0xFF8B817A),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 48),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Categories',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF754326),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 65,
                child: isLoadingCategories
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFF28C52),
                        ),
                      )
                    : categories.isEmpty
                    ? const Center(
                        child: Text(
                          'Kategori belum tersedia',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final category = categories[index];

                          final String name =
                              category['name']?.toString() ?? '';

                          final String imagePath =
                              categoryImages[name.toLowerCase()] ?? '';

                          return Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(35),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(35),
                              hoverColor: const Color(0xFFFFE1CC),
                              splashColor: orange.withOpacity(0.15),
                              highlightColor: const Color(0xFFFFE1CC),
                              onTap: () {
                                openCategory(category);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(35),
                                  border: Border.all(
                                    color: const Color(0xFFEEEEEE),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ClipOval(
                                      child: Container(
                                        width: 43,
                                        height: 43,
                                        color: Colors.white,
                                        child: imagePath.isNotEmpty
                                            ? Image.asset(
                                                imagePath,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                      Icons.pets,
                                                      color: Color(0xFFF28C52),
                                                    ),
                                              )
                                            : const Icon(
                                                Icons.pets,
                                                color: Color(0xFFF28C52),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF754326),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 25),

              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        searchQuery.isEmpty
                            ? 'Popular Products'
                            : 'Search Results',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF754326),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (isLoadingProducts)
                    const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF28C52),
                      ),
                    )
                  else if (filteredProducts.isEmpty)
                    Center(
                      child: Text(
                        searchQuery.isEmpty
                            ? 'Produk belum tersedia'
                            : 'Produk tidak ditemukan',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredProducts.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 15,
                              childAspectRatio: 0.60,
                            ),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];

                          final String image =
                              product['image']?.toString() ?? '';

                          final String name =
                              product['name']?.toString() ?? 'Produk';

                          final String price = formatPrice(
                            product['price'] ?? 0,
                          );

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => openProductDetail(product),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFEEEEEE),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: image.isNotEmpty
                                            ? Image.network(
                                                image,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Center(
                                                      child: Icon(
                                                        Icons
                                                            .image_not_supported,
                                                        color: Colors.grey,
                                                        size: 35,
                                                      ),
                                                    ),
                                              )
                                            : const Center(
                                                child: Icon(
                                                  Icons.pets,
                                                  color: Colors.grey,
                                                  size: 35,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(9),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF754326),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Row(
                                          children: [
                                            Icon(
                                              Icons.star,
                                              color: Color(0xFFFFB800),
                                              size: 15,
                                            ),
                                            SizedBox(width: 3),
                                            Text(
                                              '4.8',
                                              style: TextStyle(fontSize: 13),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'Rp $price',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF754326),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => addToCart(product),
                                              child: Container(
                                                width: 34,
                                                height: 34,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFFF28C52),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Center(
                                                  child: Icon(
                                                    Icons
                                                        .shopping_cart_outlined,
                                                    color: Colors.white,
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
