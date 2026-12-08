import 'package:fe/pages/Admin/Admin_detail_grooming.dart';
import 'package:fe/pages/Admin/addgrooming.dart';
import 'package:fe/pages/Users/detailgrooming.dart';
import 'package:flutter/material.dart';
import '../../services/api.dart';

class AdminGroomingPage extends StatefulWidget {
  const AdminGroomingPage({super.key});

  @override
  State<AdminGroomingPage> createState() => _AdminGroomingPageState();
}

class _AdminGroomingPageState extends State<AdminGroomingPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color darkOrange = Color(0xFF9E4E27);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color.fromARGB(255, 255, 255, 255);
  static const Color lightPeach = Color.fromARGB(255, 213, 251, 180);
  static const Color lightYellow = Color.fromARGB(255, 252, 176, 166);

  bool isLoading = true;
  String? errorMessage;

  int selectedTab = 1;

  List<Map<String, dynamic>> bookings = [];
  List<Map<String, dynamic>> payments = [];
  List<Map<String, dynamic>> groomingServices = [];

  late DateTime selectedMonth;
  late List<DateTime> monthOptions;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    selectedMonth = DateTime(now.year, now.month);

    monthOptions = List.generate(
      12,
      (index) => DateTime(now.year, now.month - index),
    );

    fetchData();
  }

  List<Map<String, dynamic>> extractList(dynamic response) {
    if (response is! Map) return [];

    final data = response['data'];

    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (data is Map) {
      final list = data['bookings'] ??
          data['payments'] ??
          data['transactions'] ??
          [];

      if (list is List) {
        return list
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    return [];
  }

  List<Map<String, dynamic>> extractServiceList(dynamic response) {
    if (response is! Map) return [];

    final data = response['data'];

    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (data is Map) {
      final list = data['services'] ??
          data['groomingServices'] ??
          data['grooming'] ??
          [];

      if (list is List) {
        return list
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    return [];
  }

  Future<void> fetchData({bool showLoading = true}) async {
    if (!mounted) return;

    setState(() {
      if (showLoading) {
        isLoading = true;
      }
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiServices.get('/booking/admin'),
        ApiServices.get('/payment/admin'),
      ]);

      final bookingResponse = results[0];
      final paymentResponse = results[1];

      if (bookingResponse is! Map ||
          bookingResponse['success'] != true) {
        throw Exception('Failed to load bookings');
      }

      if (paymentResponse is! Map ||
          paymentResponse['success'] != true) {
        throw Exception('Failed to load payments');
      }

      if (!mounted) return;

      setState(() {
        bookings = extractList(bookingResponse);
        payments = extractList(paymentResponse);
        isLoading = false;
      });

      try {
        final serviceResponse = await ApiServices.get('/grooming');

        if (serviceResponse is Map &&
            serviceResponse['success'] == true &&
            mounted) {
          setState(() {
            groomingServices = extractServiceList(serviceResponse);
          });
        }
      } catch (_) {}
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  bool isSameMonth(DateTime? date, DateTime month) {
    return date != null &&
        date.year == month.year &&
        date.month == month.month;
  }

  String monthName(int month) {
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

    return months[month - 1];
  }

  String formatPrice(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '0') ?? 0;

    return 'Rp ${number.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  double numberValue(dynamic value) {
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }

  String formatBookingDate(dynamic value) {
    final date = parseDate(value);

    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')} '
        '${monthName(date.month)} ${date.year}';
  }

  String formatBookingTime(dynamic value) {
    final date = parseDate(value);

    if (date == null) return '-';

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  List<Map<String, dynamic>> get monthlyPayments {
    return payments.where((payment) {
      return payment['paymentStatus'] == 'success' &&
          isSameMonth(
            parseDate(payment['paidAt']),
            selectedMonth,
          );
    }).toList();
  }

  // TOTAL DP
  double get dpRevenue {
    return monthlyPayments
        .where((p) => p['paymentStage'] == 'dp')
        .fold<double>(
          0,
          (total, p) => total + numberValue(p['jumlah']),
        );
  }

  // TOTAL SETTLEMENT / PELUNASAN
  double get settlementRevenue {
    return monthlyPayments
        .where((p) => p['paymentStage'] == 'lunasan')
        .fold<double>(
          0,
          (total, p) => total + numberValue(p['jumlah']),
        );
  }

  // TOTAL FULL PAYMENT
  double get fullPaymentRevenue {
    return monthlyPayments
        .where((p) => p['paymentStage'] == 'full')
        .fold<double>(
          0,
          (total, p) => total + numberValue(p['jumlah']),
        );
  }

  // TOTAL KESELURUHAN
  double get totalRevenue =>
      dpRevenue + settlementRevenue + fullPaymentRevenue;

  List<Map<String, dynamic>> get monthlyBookings {
    return bookings.where((booking) {
      final status = booking['status']?.toString().toLowerCase();

      return isSameMonth(
            parseDate(booking['bookingDate']),
            selectedMonth,
          ) &&
          (status == 'pending' || status == 'confirmed');
    }).toList()
      ..sort((a, b) {
        final dateA = parseDate(a['bookingDate']);
        final dateB = parseDate(b['bookingDate']);

        if (dateA == null || dateB == null) return 0;

        return dateA.compareTo(dateB);
      });
  }

  int get unconfirmedCount {
    return monthlyBookings
        .where((b) => b['status'] == 'pending')
        .length;
  }

  int get unassignedCount {
    return monthlyBookings
        .where((b) =>
            b['status'] == 'confirmed' &&
            b['employeeId'] == null)
        .length;
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 15, 17, 13),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Grooming',
                  style: TextStyle(
                    color: brown,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Payments, bookings, and process',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRevenueCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            orange,
            Color(0xFFE8793B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: orange.withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grooming Revenue',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<DateTime>(
                    value: selectedMonth,
                    isDense: true,
                    dropdownColor: darkOrange,
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                      size: 15,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                    items: monthOptions.asMap().entries.map((entry) {
                      final month = entry.value;

                      return DropdownMenuItem<DateTime>(
                        value: month,
                        child: Text(
                          entry.key == 0
                              ? 'This Month'
                              : '${monthName(month.month)} ${month.year}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedMonth = value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatPrice(totalRevenue),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.28),
          ),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: paymentItem(
                  color: const Color(0xFFFFD1A8),
                  title: 'DP Payment',
                  amount: dpRevenue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: paymentItem(
                  color: const Color(0xFFB9E6CE),
                  title: 'Settlement',
                  amount: settlementRevenue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: paymentItem(
                  color: const Color(0xFFFFE08A),
                  title: 'Full Payment',
                  amount: fullPaymentRevenue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget paymentItem({
    required Color color,
    required String title,
    required double amount,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatPrice(amount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildCountCard({
    required int count,
    required String title,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count.toString(),
              style: const TextStyle(
                color: brown,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(
                color: brown,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color statusColor(String status) {
    if (status.toLowerCase() == 'pending') {
      return orange;
    }

    return const Color(0xFF39966B);
  }

  Widget buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => selectedTab = 0);
              },
              child: Column(
                children: [
                  Text(
                    'Grooming Services',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selectedTab == 0 ? brown : Colors.black45,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: selectedTab == 0
                          ? orange
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => selectedTab = 1);
              },
              child: Column(
                children: [
                  Text(
                    'Grooming Bookings',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selectedTab == 1 ? brown : Colors.black45,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: selectedTab == 1
                          ? orange
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget buildServiceCard(Map<String, dynamic> service) {
    final image = service['image']?.toString() ?? '';
    final name = service['name']?.toString() ?? 'Grooming';
    final price = service['price'] ?? 0;

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GroomingDetailPage(
              service: service,
               isAdmin: true,
            ),
          ),
        );

        if (result == true) {
          fetchData();
        }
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
            // GAMBAR
            Expanded(
              flex: 7,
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

            // NAMA DAN HARGA
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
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
                    const SizedBox(height: 7),
                    Text(
                      formatPrice(price),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF28C52),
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

  
  Widget buildServicesSection() {
    if (groomingServices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 35),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.pets_outlined,
                color: orange.withOpacity(0.6),
                size: 38,
              ),
              const SizedBox(height: 8),
              const Text(
                'No grooming services available',
                style: TextStyle(
                  color: brown,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: groomingServices.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 15,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return buildServiceCard(groomingServices[index]);
      },
    );
  }


  Widget buildBookingCard(Map<String, dynamic> booking) {
  final status = booking['status']?.toString() ?? 'pending';
  final serviceName = booking['serviceName']?.toString() ?? 'Grooming Service';
  final imageUrl = booking['serviceImage']?.toString() ?? '';
  final employeeName = booking['employeeName']?.toString().trim() ?? '';

  return GestureDetector(
    onTap: () async {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AdminBookingDetailPage(
            booking: booking,
          ),
        ),
      );

      if (result == true) {
        fetchData();
      }
    },
    child: Container(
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
            color: brown.withOpacity(0.05),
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
                            color: orange,
                            size: 35,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFFFFE6D6),
                      child: const Icon(
                        Icons.pets,
                        color: orange,
                        size: 35,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 112,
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
                            color: brown,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor(status).withOpacity(0.13),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status == 'pending' ? 'Pending' : 'Confirmed',
                          style: TextStyle(
                            color: statusColor(status),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    formatPrice(numberValue(booking['totalPrice'])),
                    style: const TextStyle(
                      color: orange,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 1,
                    color: const Color(0xFFF1E8E2),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: orange,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          formatBookingDate(booking['bookingDate']),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: brown,
                            fontSize: 10,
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
                        size: 13,
                        color: orange,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        formatBookingTime(booking['bookingDate']),
                        style: const TextStyle(
                          color: brown,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  if (employeeName.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 13,
                          color: orange,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            employeeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: brown,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget buildBookingSection() {
    if (monthlyBookings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 25),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.pets_outlined,
                color: orange.withOpacity(0.6),
                size: 38,
              ),
              const SizedBox(height: 8),
              const Text(
                'No bookings available',
                style: TextStyle(
                  color: brown,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: monthlyBookings.map((booking) {
        return buildBookingCard(booking);
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: orange),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: brown),
                      ),
                    ),
                  )
                : RefreshIndicator(
                    color: orange,
                    onRefresh: fetchData,
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 20),
                      children: [
                        buildHeader(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                          ),
                          child: buildRevenueCard(),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                          ),
                          child: Row(
                            children: [
                              buildCountCard(
                                count: unconfirmedCount,
                                title: 'Unconfirmed',
                                color: lightYellow,
                              ),
                              const SizedBox(width: 9),
                              buildCountCard(
                                count: unassignedCount,
                                title: 'Unassigned',
                                color: lightPeach,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        buildTabs(),
                        const SizedBox(height: 15),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                          ),
                          child: selectedTab == 0
                              ? buildServicesSection()
                              : buildBookingSection(),
                        ),
                      ],
                    ),
                  ),
                ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: orange,
        elevation: 4,
        shape: const CircleBorder(),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TambahGroomingPage(),
            ),
          );

          if (result == true) {
            fetchData(showLoading: false);          }
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
