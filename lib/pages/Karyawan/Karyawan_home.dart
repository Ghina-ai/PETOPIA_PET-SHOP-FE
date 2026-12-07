import 'dart:convert';
import 'package:fe/pages/Karyawan/Karyawan_detail_tugas.dart';
import 'package:flutter/material.dart';
import '../../services/api.dart';

class KaryawanHomepage extends StatefulWidget {
  const KaryawanHomepage({super.key});

  @override
  State<KaryawanHomepage> createState() => _KaryawanHomepageState();
}

class _KaryawanHomepageState extends State<KaryawanHomepage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color darkOrange = Color(0xFF9E4E27);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);
  static const Color textDark = Color(0xFF402719);

  bool isLoading = true;
  bool isUpdating = false;
  String selectedTab = 'confirmed';

  String employeeName = 'Employee';
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final user = await ApiServices.getUserFromToken();

      final response = await ApiServices.get('/booking/employee');

      if (response is! Map || response['data'] is! List) {
        throw Exception('Invalid booking data format');
      }

      final List<Map<String, dynamic>> fetchedBookings =
          (response['data'] as List)
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

      if (!mounted) return;

      setState(() {
        employeeName = user['username']?.toString() ?? 'Employee';
        bookings = fetchedBookings;
      });

      debugPrint('EMPLOYEE NAME: $employeeName');
      debugPrint('BOOKING COUNT: ${bookings.length}');
      debugPrint('BOOKING DATA: $bookings');
    } catch (e, stackTrace) {
      debugPrint('EMPLOYEE LOAD ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load tasks: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get filteredBookings {
    return bookings.where((booking) {
      return booking['status']?.toString() == selectedTab;
    }).toList()
      ..sort((a, b) {
        final dateA = DateTime.tryParse(
              a['bookingDate']?.toString() ?? '',
            ) ??
            DateTime(2000);

        final dateB = DateTime.tryParse(
              b['bookingDate']?.toString() ?? '',
            ) ??
            DateTime(2000);

        return dateA.compareTo(dateB);
      });
  }

  DateTime parseDate(dynamic value) {
    return DateTime.tryParse(value?.toString() ?? '')?.toLocal() ??
        DateTime.now();
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String formatPrice(dynamic price) {
    final number = double.tryParse(price?.toString() ?? '0') ?? 0;
    final value = number.toInt().toString();
    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  Future<void> acceptBooking(
    Map<String, dynamic> booking,
    BuildContext sheetContext,
  ) async {
    if (isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final id = booking['id'];

      final response = await ApiServices.patch(
        '/booking/$id/employee-status',
        {
          'status': 'processing',
        },
      );

      if (response is! Map) {
        throw Exception('Invalid server response');
      }

      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }

      if (!mounted) return;

      setState(() {
        selectedTab = 'processing';
      });

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pet successfully accepted!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept pet: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  void showBookingDetail(Map<String, dynamic> booking) {
    final date = parseDate(booking['bookingDate']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (context) {
        final isAssigned = booking['status'] == 'confirmed';

        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Booking Details',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 18),

                  Center(
                    child: booking['serviceImage'] != null &&
                            booking['serviceImage'].toString().isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              booking['serviceImage'].toString(),
                              height: 145,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => servicePlaceholder(),
                            ),
                          )
                        : servicePlaceholder(),
                  ),

                  const SizedBox(height: 18),
                  Text(
                    booking['serviceName']?.toString() ?? 'Grooming Service',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 15),

                  detailRow(
                    Icons.pets_outlined,
                    'Pet Name',
                    booking['petName']?.toString() ?? '-',
                  ),
                  detailRow(
                    Icons.category_outlined,
                    'Pet Type',
                    booking['petType']?.toString() ?? '-',
                  ),
                  detailRow(
                    Icons.person_outline,
                    'Owner Name',
                    booking['ownerName']?.toString() ?? '-',
                  ),
                  detailRow(
                    Icons.calendar_month_outlined,
                    'Date',
                    formatDate(date),
                  ),
                  detailRow(
                    Icons.access_time,
                    'Time',
                    formatTime(date),
                  ),
                  detailRow(
                    Icons.payments_outlined,
                    'Price',
                    formatPrice(booking['totalPrice']),
                  ),
                  detailRow(
                    Icons.info_outline,
                    'Status',
                    isAssigned ? 'Assigned' : 'In Progress',
                  ),

                  if (booking['notes'] != null &&
                      booking['notes'].toString().trim().isNotEmpty)
                    detailRow(
                      Icons.notes_outlined,
                      'Owner Notes',
                      booking['notes'].toString(),
                    ),

                  if (isAssigned) ...[
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isUpdating
                            ? null
                            : () => acceptBooking(booking, context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: isUpdating
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Accept Pet',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget servicePlaceholder() {
    return Container(
      height: 145,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFE6D5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(
        Icons.pets,
        size: 60,
        color: orange,
      ),
    );
  }

  Widget detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: darkOrange),
          const SizedBox(width: 12),
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ),
          const Text(':  '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: textDark,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: RefreshIndicator(
        color: orange,
        onRefresh: loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: buildHeader()),
            SliverToBoxAdapter(child: buildTabs()),
            SliverToBoxAdapter(child: buildSectionTitle()),
            if (isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: orange),
                ),
              )
            else if (filteredBookings.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: buildEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final booking = filteredBookings[index];

                      return buildTimelineItem(
                        booking,
                        index,
                        index == filteredBookings.length - 1,
                      );
                    },
                    childCount: filteredBookings.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      height: 178,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF801D), Color(0xFFFFAD66)],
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
                height: 160,
                width: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.13),
                ),
              ),
            ),
            Positioned(
              top: 72,
              right: 70,
              child: Icon(
                Icons.pets,
                size: 85,
                color: brown.withOpacity(0.10),
              ),
            ),
            Positioned(
              top: 118,
              right: 20,
              child: Icon(
                Icons.pets,
                size: 45,
                color: brown.withOpacity(0.08),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 38, 20, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $employeeName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'My Tasks',
                          style: TextStyle(
                            fontSize: 31,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Manage your grooming tasks today',
                          style: TextStyle(
                            fontSize: 12,
                            color: brown,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 45,
                    width: 45,
                    decoration: BoxDecoration(
                      color: cream.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: darkOrange,
                      size: 27,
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

  
  Widget buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 5),
      child: Row(
        children: [
          Expanded(
            child: tabButton('confirmed', 'Assigned'),
          ),
          Expanded(
            child: tabButton('processing', 'In Progress'),
          ),
          Expanded(
            child: tabButton('completed', 'History'),
          ),
        ],
      ),
    );
  }
  

  Widget tabButton(String value, String title) {
    final active = selectedTab == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = value;
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active
                  ? const Color(0xFFFF7A24)
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: active
                ? const Color(0xFFFF7A24)
                : const Color(0xFF999999),
            fontSize: 13,
            fontWeight: active
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }


  Widget buildSectionTitle() {
    String title;

    if (selectedTab == 'confirmed') {
      title = 'NEW ASSIGNED TASKS';
    } else if (selectedTab == 'processing') {
      title = 'GROOMING IN PROGRESS';
    } else {
      title = 'COMPLETED GROOMING HISTORY';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 15, 22, 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF9A887A),
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            '${filteredBookings.length} bookings',
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEBDD),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.pets_outlined,
                size: 48,
                color: orange,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              selectedTab == 'confirmed'
                  ? 'No Assigned Tasks Yet'
                  : selectedTab == 'processing'
                      ? 'No Grooming in Progress'
                      : 'No Grooming History Yet',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Bookings assigned to you will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTimelineItem(
    Map<String, dynamic> booking,
    int index,
    bool isLast,
  ) {
    final date = parseDate(booking['bookingDate']);
    final isActive = index == 0;
    final isAssigned = booking['status'] == 'confirmed';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatTime(date),
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDate(date),
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      height: 11,
                      width: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? orange : Colors.grey.shade300,
                        border: Border.all(
                          color: isActive ? darkOrange : Colors.grey.shade400,
                          width: 1,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: isLast
                            ? Colors.transparent
                            : const Color(0xFFE7D8CC),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.only(left: 5),
                    color: isLast
                        ? Colors.transparent
                        : const Color(0xFFE7D8CC),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: bookingCard(booking, isAssigned, isActive),
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingCard(
    Map<String, dynamic> booking,
    bool isAssigned,
    bool isActive,
  ) {
    final serviceImage = booking['serviceImage']?.toString() ?? '';
    final status = booking['status']?.toString() ?? '';
    final isAssigned = status == 'confirmed';
    final isCompleted = status == 'completed';

    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailTugasKaryawan(
              booking: booking,
            ),
          ),
        );

        if (result == true) {
          await loadData();
        }
      },      
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isActive ? orange : const Color(0xFFECE4DD),
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.035),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: serviceImage.isNotEmpty
                  ? Image.network(
                      serviceImage,
                      height: 78,
                      width: 78,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => servicePlaceholderSmall(),
                    )
                  : servicePlaceholderSmall(),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking['serviceName']?.toString() ??
                        'Grooming Service',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Pet: ${booking['petName'] ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: brown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Owner: ${booking['ownerName'] ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isAssigned
                          ? const Color(0xFFFFEBDD)
                          : isCompleted
                              ? const Color(0xFFEAF3E9)
                              : const Color(0xFFEAF3F8),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      isAssigned
                          ? 'Assigned'
                          : isCompleted
                              ? 'Completed'
                              : 'In Progress',
                      style: TextStyle(
                        color: isAssigned
                            ? darkOrange
                            : isCompleted
                                ? const Color(0xFF548052)
                                : const Color(0xFF477A9B),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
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

  Widget servicePlaceholderSmall() {
    return Container(
      height: 58,
      width: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBDD),
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Icon(
        Icons.spa_outlined,
        color: orange,
        size: 29,
      ),
    );
  }

  Widget petPlaceholder() {
    return Container(
      height: 58,
      width: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBDD),
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Icon(
        Icons.pets,
        color: orange,
        size: 29,
      ),
    );
  }
}