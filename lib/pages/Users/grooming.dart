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

  List<Map<String, dynamic>> myBookings = [];
  bool isBookingLoading = true;

  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    fetchGrooming();
    fetchMyBookings();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchMyBookings() async {
    try {
      final response = await ApiServices.get('/booking');

      if (response is Map && response['success'] == true) {
        final data = response['data'];

        if (!mounted) return;

        setState(() {
          myBookings = data is List
              ? data
                  .whereType<Map>()
                  .map((item) => Map<String, dynamic>.from(item))
                  .where((booking) {
                    final status =
                        booking['status']?.toString().toLowerCase();

                    return [
                      'pending',
                      'confirmed',
                      'processing',
                    ].contains(status);
                  }).toList()
              : [];

          isBookingLoading = false;
        });
      } else {
        throw Exception('Failed to load grooming bookings');
      }
    } catch (e) {
      debugPrint('ERROR MY GROOMING: $e');

      if (!mounted) return;

      setState(() {
        isBookingLoading = false;
      });
    }
  }

  String formatBookingDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return '-';

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String formatBookingTime(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return '-';

    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String formatBookingPrice(dynamic value) {
    final price = double.tryParse(value?.toString() ?? '0') ?? 0;

    return 'Rp ${price.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  Color getBookingStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF28C52);
      case 'confirmed':
        return const Color(0xFF39966B);
      case 'processing':
        return const Color(0xFF5687C7);
      default:
        return Colors.grey;
    }
  }

  String getBookingStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'processing':
        return 'Processing';
      default:
        return status;
    }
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
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return services;

    return services.where((service) {
      final name = (service['name'] ?? '').toString().toLowerCase();
      final description = (service['description'] ?? '')
          .toString()
          .toLowerCase();

      return name.contains(query) || description.contains(query);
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Text(
            searchQuery.trim().isNotEmpty
                ? 'No grooming services found'
                : 'Grooming services are not available yet',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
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
    if (isBookingLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFF28C52)),
        ),
      );
    }

    if (myBookings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 35),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.pets_outlined,
                size: 45,
                color: orange.withOpacity(0.6),
              ),
              const SizedBox(height: 10),
              const Text(
                'No Grooming Bookings',
                style: TextStyle(
                  color: Color(0xFF754326),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Your grooming bookings will appear here',
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: myBookings.map((booking) {
          final status = booking['status']?.toString() ?? 'pending';
          final serviceName = booking['serviceName']?.toString() ?? 'Grooming Service';
          final petName = booking['petName']?.toString() ?? 'Pet';
          final imageUrl = booking['serviceImage']?.toString() ?? '';
          final statusColor = getBookingStatusColor(status);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: const Color(0xFFF0E5DD),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF754326).withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: SizedBox(
                    width: 105,
                    height: 135,
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color(0xFFFFE6D6),
                                child: const Icon(
                                  Icons.pets,
                                  color: Color(0xFFF28C52),
                                ),
                              );
                            },
                          )
                        : Container(
                            color: const Color(0xFFFFE6D6),
                            child: const Icon(
                              Icons.pets,
                              color: Color(0xFFF28C52),
                              size: 35,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 135,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                serviceName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF754326),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.13),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                getBookingStatusLabel(status),
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          petName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          formatBookingPrice(booking['totalPrice']),
                          style: const TextStyle(
                            color: Color(0xFFF28C52),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          height: 1,
                          color: const Color(0xFFF1E8E2),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: Color(0xFFF28C52),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                formatBookingDate(booking['bookingDate']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF754326),
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 12,
                              color: Color(0xFFF28C52),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formatBookingTime(booking['bookingDate']),
                              style: const TextStyle(
                                color: Color(0xFF754326),
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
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
                          textInputAction: TextInputAction.search,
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
                            isDense: true,
                          ),
                        ),
                      ),
                      if (searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            searchController.clear();
                            setState(() {
                              searchQuery = '';
                            });
                          },
                          child: const Icon(
                            Icons.close,
                            size: 19,
                            color: Colors.grey,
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
