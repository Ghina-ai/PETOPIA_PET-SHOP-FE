import 'package:fe/pages/Users/detailgrooming.dart';
import 'package:flutter/material.dart';
import '../../services/api.dart';

class GroomingPage extends StatefulWidget {
  const GroomingPage({super.key});

  @override
  State<GroomingPage> createState() => _GroomingPageState();
}

class _GroomingPageState extends State<GroomingPage> {
  final TextEditingController searchController = TextEditingController();

  final Color orange = const Color(0xFFF28C52);
  final Color darkBrown = const Color(0xFF754326);
  final Color background = Colors.white;

  List<Map<String, dynamic>> services = [];
  bool isLoading = true;
  String searchQuery = '';

  int selectedTab = 0;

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

  // TAB BUTTON
  Widget buildTab(String title, int index) {
    final isSelected = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? orange : Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 2,
              width: double.infinity,
              color: isSelected ? orange : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  // GROOMING SERVICE CARD
  Widget buildServiceCard(Map<String, dynamic> service) {
    final image = service['image']?.toString() ?? '';
    final name = service['name']?.toString() ?? 'Grooming';
    final price = service['price'] ?? 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GroomingDetailPage(
              service: service,
            ),
          ),
        );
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
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: image.isNotEmpty
                      ? Image.network(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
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
                crossAxisAlignment: CrossAxisAlignment.start,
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
  }

  // GROOMING SERVICES CONTENT
  Widget buildGroomingServices() {
    final displayedServices = filteredServices;

    if (isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: CircularProgressIndicator(color: orange),
        ),
      );
    }

    if (displayedServices.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text(
            'Layanan grooming belum tersedia',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Padding(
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
          return buildServiceCard(displayedServices[index]);
        },
      ),
    );
  }

  // MY GROOMING CONTENT
  Widget buildMyGrooming() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Track Your Grooming',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF754326),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Keep track of your pet grooming bookings '
            'and their progress.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 35),

          Center(
            child: Column(
              children: [
                Container(
                  width: 115,
                  height: 115,
                  child: const Icon(
                    Icons.pets_rounded,
                    size: 55,
                    color: Color(0xFFF28C52),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'No Grooming Bookings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF754326),
                  ),
                ),
                const SizedBox(height: 8),
                
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SEARCH BAR - ALWAYS VISIBLE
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
                      Icon(
                        Icons.search,
                        color: Colors.grey.shade500,
                      ),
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

              // PROMOTION BANNER - ALWAYS VISIBLE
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

              // TAB MENU - ALWAYS VISIBLE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    buildTab('Grooming Services', 0),
                    const SizedBox(width: 20),
                    buildTab('My Grooming', 1),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // CONTENT BASED ON SELECTED TAB
              if (selectedTab == 0) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Our Grooming Services',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF754326),
                    ),
                  ),
                ),
                const SizedBox(height: 17),
                buildGroomingServices(),
              ] else ...[
                buildMyGrooming(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
