import 'package:flutter/material.dart';
import 'package:fe/pages/Admin/addproduct.dart';
import 'package:fe/pages/Users/cart.dart';
import 'package:fe/pages/category.dart';
import 'package:fe/pages/Users/detail_product.dart';
import '../../services/api.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class AdminHomepage extends StatefulWidget {
  const AdminHomepage({super.key});

  @override
  State<AdminHomepage> createState() => _AdminHomepageState();
}

class _AdminHomepageState extends State<AdminHomepage> {
  bool isLoadingCategories = true;
  List<Map<String, dynamic>> categories = [];

  bool isLoadingProducts = true;
  List<Map<String, dynamic>> products = [];

  // DATA GROOMING UNTUK REKAP
  bool isLoadingGrooming = true;
  List<Map<String, dynamic>> groomingServices = [];

  final Color orange = const Color(0xFFF28C52);
  final Color brown = const Color(0xFF754326);
  final Color background = const Color.fromARGB(255, 255, 255, 255);

  // FOTO KATEGORI MANUAL
  final Map<String, String> categoryImages = {
    'food': 'assets/category/food.jpg',
    'care': 'assets/category/Kit Banho A Seco Hidratante E Limpa Patas, Orelhas e Lágrimas.jpg',
    'accessories': 'assets/category/download (76).jpg',
    'toys': 'assets/category/Anna Averianova - Pet & Product Photographer _ Outdoor Lifestyle & Brand Visuals in Podgorica, Montenegro.jpg',
    'equipment': 'assets/category/Lovely Pets.jpg',
  };

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
    fetchGroomingServices();
  }

  // GET CATEGORIES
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

  // GET PRODUCTS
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

  // GET GROOMING SERVICES UNTUK REKAP
  Future<void> fetchGroomingServices() async {
    try {
      final response = await ApiServices.get('/grooming');

      if (response is Map && response['success'] == true) {
        final groomingData = response['data'];

        List<dynamic> groomingList = [];

        if (groomingData is List) {
          groomingList = groomingData;
        } else if (groomingData is Map) {
          groomingList =
              groomingData['groomingServices'] ??
              groomingData['services'] ??
              groomingData['grooming'] ??
              [];
        }

        if (!mounted) return;

        setState(() {
          groomingServices = groomingList
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoadingGrooming = false;
        });
      } else {
        throw Exception('Format response grooming tidak sesuai');
      }
    } catch (e) {
      debugPrint('ERROR GROOMING: $e');

      if (!mounted) return;

      setState(() {
        isLoadingGrooming = false;
        groomingServices = [];
      });
    }
  }

  // SUMMARY CARD
  Widget buildSummaryCard({
    required String title,
    required int total,
    required bool isLoading,
    required IconData icon,
    required Color cardColor,
  }) {
    return Expanded(
      child: Container(
        height: 124,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26754326),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),

            if (isLoading)
              SizedBox(
                height: 28,
                width: 28,
                child: CircularProgressIndicator(color: orange, strokeWidth: 2),
              )
            else
              Text(
                total.toString(),
                style: TextStyle(
                  color: brown,
                  fontSize: 28,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),

            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: brown.withOpacity(0.7),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FORMAT HARGA
  String formatPrice(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;

    return number.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  // BUKA HALAMAN KATEGORI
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

    final filteredProducts = products.where((product) {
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
          products: filteredProducts,
        ),
      ),
    );
  }

  // BUKA DETAIL PRODUK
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

  // TAMBAH KE KERANJANG
  void addToCart(Map<String, dynamic> product) {
    CartService.addProduct(product);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Product added to cart')));
  }

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER ADMIN
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: topInset + 150,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFF801D), Color(0xFFFFB27A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -55,
                            right: -25,
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -50,
                            left: -40,
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            top: topInset + 10,
                            right: 78,
                            child: Icon(
                              Icons.pets,
                              size: 66,
                              color: brown.withOpacity(0.10),
                            ),
                          ),
                          Positioned(
                            top: topInset + 62,
                            right: 26,
                            child: Icon(
                              Icons.pets,
                              size: 34,
                              color: brown.withOpacity(0.08),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.fromLTRB(20, topInset + 14, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                       Transform.translate(
                          offset: const Offset(-15, 0), // geser ke kiri 10 pixel
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/Logo.png',
                                width: 55,
                                height: 55,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 4),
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
                        const SizedBox(height: 8),
                        const Text(
                          'Halo, Admin',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF402719),
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            buildSummaryCard(
                              title: 'Products in Petopia',
                              total: products.length,
                              isLoading: isLoadingProducts,
                              icon: Icons.inventory_2_outlined,
                              cardColor: const Color(0xFFFF801D),
                            ),
                            const SizedBox(width: 12),
                            buildSummaryCard(
                              title: 'Grooming Services',
                              total: groomingServices.length,
                              isLoading: isLoadingGrooming,
                              icon: Icons.pets,
                              cardColor: brown,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // CATEGORIES HEADER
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

              // CATEGORY LIST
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

              // PRODUCTS HEADER
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Popular Products',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF754326),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // PRODUCT LIST
              if (isLoadingProducts)
                const Center(
                  child: CircularProgressIndicator(color: Color(0xFFF28C52)),
                )
              else if (products.isEmpty)
                const Center(
                  child: Text(
                    'Produk belum tersedia',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 15,
                          childAspectRatio: 0.60,
                        ),
                    itemBuilder: (context, index) {
                      final product = products[index];

                      final String image = product['image']?.toString() ?? '';

                      final String name =
                          product['name']?.toString() ?? 'Produk';

                      final String price = formatPrice(product['price'] ?? 0);

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => openProductDetail(product),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // GAMBAR PRODUK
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
                                                    Icons.image_not_supported,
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

                              // INFORMASI PRODUK
                              Padding(
                                padding: const EdgeInsets.all(9),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                              child: Iconify(
                                                Mdi.cart,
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
        ),
      ),

      // TOMBOL TAMBAH PRODUK
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProductPage()),
          );

          if (!mounted) return;

          if (result == true) {
            await fetchProducts();
          }
        },
        backgroundColor: const Color(0xFFF28C52),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
