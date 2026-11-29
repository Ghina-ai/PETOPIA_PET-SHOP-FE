import 'package:flutter/material.dart';
import '../services/api.dart';

class GroomingPage extends StatefulWidget {
  const GroomingPage({super.key});

  @override
  State<GroomingPage> createState() => _GroomingPageState();
}

class _GroomingPageState extends State<GroomingPage> {
  final TextEditingController searchController =
      TextEditingController();

  final Color orange = const Color(0xFFF28C52);
  final Color darkBrown = const Color(0xFF754326);
  final Color background = const Color.fromARGB(255, 255, 255, 255);

  List<Map<String, dynamic>> services = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchGrooming();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // GET GROOMING SERVICES
  Future<void> fetchGrooming() async {
    try {
      final response = await ApiServices.get('/grooming');

      debugPrint('RESPONSE GROOMING: $response');

      if (response is Map && response['success'] == true) {
        final data = response['data'];

        final List<dynamic> serviceList = data is List
            ? data
            : data is Map
                ? data['services'] ??
                    data['groomingServices'] ??
                    data['grooming'] ??
                    []
                : [];

        if (!mounted) return;

        setState(() {
          services = serviceList
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoading = false;
        });
      } else {
        throw Exception('Format response grooming tidak sesuai');
      }
    } catch (e) {
      debugPrint('ERROR GROOMING: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // FORMAT HARGA
  String formatPrice(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;

    return number.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  // FILTER SEARCH
  List<Map<String, dynamic>> get filteredServices {
    return services.where((service) {
      final name = service['name']?.toString().toLowerCase() ?? '';

      return name.contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayedServices = filteredServices;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // SEARCH BAR
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFFF1E6DE),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey.shade500),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          decoration: const InputDecoration(
                            hintText: 'Search grooming services...',
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // PROMOTION BANNER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  height: 160,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFF7D7C1),
                        Color(0xFFFFEADD),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Stack(
                    children: [
                      // TEKS PROMO
                      Positioned(
                        left: 26,
                        top: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Combo Offer\nDiscount',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF754326),
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Upto 30% off',
                              style: TextStyle(
                                fontSize: 17,
                                color: Color(0xFFF28C52),
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Use code COMBO20\nand grab the offer.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF9A8170),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // FOTO ANJING
                      Positioned(
                        right: 12,
                        bottom: 0,
                        child: Image.asset(
                          'assets/grooming/download__72_-removebg-preview.png',
                          width: 115,
                          height: 145,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // GROOMING TITLE
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Our Grooming Services',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF754326),
                      ),
                    ),
                    SizedBox(height: 5),
                  ],
                ),
              ),

              const SizedBox(height: 17),

              // SERVICE LIST
              if (isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: orange,
                    ),
                  ),
                )
              else if (displayedServices.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'Layanan grooming belum tersedia',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayedServices.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final service = displayedServices[index];

                      final image =
                          service['image']?.toString() ?? '';
                      final name =
                          service['name']?.toString() ?? 'Grooming';
                      final price =
                          service['price'] ?? 0;

                      return GestureDetector(
                        onTap: () {
                          // Nanti diarahkan ke detail layanan
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(
                              color: const Color(0xFFF0E8E2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius:
                                      const BorderRadius.vertical(
                                    top: Radius.circular(17),
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: image.isNotEmpty
                                        ? Image.network(
                                            image,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (_, __, ___) {
                                              return const Center(
                                                child: Icon(
                                                  Icons.pets,
                                                  size: 45,
                                                  color: Color(0xFFE9B99B),
                                                ),
                                              );
                                            },
                                          )
                                        : const Center(
                                            child: Icon(
                                              Icons.pets,
                                              size: 45,
                                              color: Color(0xFFE9B99B),
                                            ),
                                          ),
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(11),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: darkBrown,
                                      ),
                                    ),
                                    const SizedBox(height: 9),
                                    Text(
                                      'Rp ${formatPrice(price)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: orange,
                                      ),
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
            ],
          ),
        ),
      ),
    );
  }
}
