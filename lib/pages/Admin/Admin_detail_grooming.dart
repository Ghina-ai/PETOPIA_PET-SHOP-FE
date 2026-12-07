import 'dart:convert';

import 'package:fe/pages/Admin/Admin_menugaskan.dart';
import 'package:fe/services/api.dart';
import 'package:flutter/material.dart';

class AdminBookingDetailPage extends StatefulWidget {
  final Map<String, dynamic> booking;
  final Map<String, dynamic>? service;
  final List<Map<String, dynamic>> employees;
  final num? paidAmount;
  final Future<void> Function()? onConfirm;
  final Future<void> Function()? onReject;
  final Future<void> Function(String employeeId)? onAssign;

  const AdminBookingDetailPage({
    super.key,
    required this.booking,
    this.service,
    this.employees = const [],
    this.paidAmount,
    this.onConfirm,
    this.onReject,
    this.onAssign,
  });

  @override
  State<AdminBookingDetailPage> createState() =>
      _AdminBookingDetailPageState();
}

class _AdminBookingDetailPageState
    extends State<AdminBookingDetailPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFAF6);

  String? selectedEmployeeId;
  bool isProcessing = false;

  List<Map<String, dynamic>> paymentTransactions = [];
  bool isLoadingPayment = true;

  String currentPaymentStage = '-';
  String currentPaymentStatus = '-';
  double currentPaidAmount = 0;

  @override
void initState() {
  super.initState();
  fetchPaymentInformation();
}

  Future<void> fetchPaymentInformation() async {
    try {
      final bookingId = int.tryParse(booking['id'].toString());

      if (bookingId == null) {
        throw Exception('Booking ID tidak valid');
      }

      final transactions =
          await ApiServices.getPaymentStatus(bookingId);

      if (!mounted) return;

      double totalPaid = 0;

      for (final transaction in transactions) {
        final status =
            transaction['paymentStatus']?.toString().toLowerCase();

        if (status == 'success') {
          totalPaid +=
              double.tryParse(transaction['jumlah'].toString()) ?? 0;
        }
      }

      setState(() {
        paymentTransactions = transactions;

        if (transactions.isNotEmpty) {
          currentPaymentStage =
              transactions.first['paymentStage']?.toString() ?? '-';

          currentPaymentStatus =
              transactions.first['paymentStatus']?.toString() ?? '-';
        }

        currentPaidAmount = totalPaid;
        isLoadingPayment = false;
      });
    } catch (e) {
      debugPrint('Fetch payment information error: $e');

      if (!mounted) return;

      setState(() {
        isLoadingPayment = false;
      });
    }
  }

  Map<String, dynamic> get booking => widget.booking;

  Map<String, dynamic> get petData {
    final value = booking['pet'];

    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  String getValue(dynamic value, [String fallback = '-']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString().trim();
  }

  String getFirstValue(
    List<dynamic> values, [
    String fallback = '-',
  ]) {
    for (final value in values) {
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return fallback;
  }

  double get totalPrice {
    return double.tryParse(
          booking['totalPrice']?.toString() ?? '0',
        ) ??
        0;
  }

  double get paidAmount => currentPaidAmount;

  double get remainingPayment {
    return (totalPrice - paidAmount).clamp(0, double.infinity);
  }

  String formatPrice(num value) {
    return 'Rp ${value.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  DateTime? get bookingDate {
    final value = booking['bookingDate'];

    if (value == null) return null;

    return DateTime.tryParse(value.toString())?.toLocal();
  }

  String get formattedDate {
    final date = bookingDate;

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

  String get formattedTime {
    final date = bookingDate;

    if (date == null) return '-';

    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String get status {
    return getValue(booking['status'], 'pending').toLowerCase();
  }

  String get serviceName {
    return getFirstValue([
      booking['serviceName'],
      widget.service?['name'],
    ], 'Grooming Service');
  }

  String get imageUrl {
    return getFirstValue([
      booking['serviceImage'],
      widget.service?['image'],
    ], '');
  }

  String get petName {
    return getFirstValue([
      booking['petName'],
      petData['name'],
    ]);
  }

  String get petType {
    return getFirstValue([
      booking['petType'],
      booking['type'],
      booking['pet_type'],
      petData['type'],
      petData['petType'],
    ]);
  }

  String get petBreed {
    return getFirstValue([
      booking['petBreed'],
      booking['breed'],
      booking['pet_breed'],
      petData['breed'],
      petData['petBreed'],
    ]);
  }

  String get ownerName {
    return getFirstValue([
      booking['username'],
      booking['ownerName'],
    ]);
  }

  String get paymentStage => currentPaymentStage;

  String get serviceDescription {
    return getFirstValue([
      booking['serviceDescription'],
      booking['description'],
      widget.service?['description'],
    ], 'No service description available.');
  }

  List<String> get treatmentList {
    final rawValue = booking['serviceTreatments'] ??
        booking['treatments'] ??
        widget.service?['treatments'] ??
        widget.service?['includes'] ??
        widget.service?['features'] ??
        widget.service?['facilities'];

    if (rawValue == null || rawValue.toString().trim().isEmpty) {
      return [];
    }

    // Jika data berupa List
    if (rawValue is List) {
      return rawValue
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    final text = rawValue.toString().trim();

    // Jika data berupa JSON array
    try {
      final decoded = jsonDecode(text);

      if (decoded is List) {
        return decoded
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList();
      }
    } catch (_) {}

    // Samakan dengan Detail Grooming
    return text
        .split(RegExp(r'(?<=\.)\s+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .map((item) {
          return item.replaceFirst(
            RegExp(r'^\d+[\.\)]\s*'),
            '',
          );
        })
        .toList();
  }

  List<dynamic> get serviceIncludes {
    final value = widget.service?['includes'] ??
        widget.service?['features'] ??
        widget.service?['facilities'];

    if (value is List) return value;

    return [];
  }

  
  Future<void> handleConfirm() async {
    if (status != 'pending') return;

    setState(() => isProcessing = true);

    try {
      final bookingId = int.tryParse(booking['id'].toString());

      if (bookingId == null) {
        throw Exception('Booking ID tidak valid');
      }

      await ApiServices.patch(
        '/booking/$bookingId/confirm',
        {},
      );

      if (!mounted) return;

      showMessage('Booking confirmed successfully');

      // Kembali ke daftar booking agar data diperbarui
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> handleOpenAssign() async {
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (context) => AssignEmployeePage(
        booking: booking,
      ),
    ),
  );

  if (!mounted) return;

  if (result == true) {
    Navigator.pop(context, true);
  }
}

  Future<void> handleReject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Booking'),
        content: const Text(
          'Are you sure you want to reject this booking?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Reject',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (widget.onReject == null) {
      showMessage('Reject action has not been connected yet');
      return;
    }

    setState(() => isProcessing = true);

    try {
      await widget.onReject!();

      if (!mounted) return;

      showMessage('Booking rejected');
      Navigator.pop(context, true);
    } catch (e) {
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> handleAssign() async {
    if (selectedEmployeeId == null) {
      showMessage('Please select an employee first');
      return;
    }

    if (widget.onAssign == null) {
      showMessage('Employee assignment has not been connected yet');
      return;
    }

    setState(() => isProcessing = true);

    try {
      await widget.onAssign!(selectedEmployeeId!);

      if (!mounted) return;

      showMessage('Employee assigned successfully');
    } catch (e) {
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFECE8E3)),
        boxShadow: [
          BoxShadow(
            color: brown.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            child: Row(
              children: [
                Icon(icon, color: orange, size: 21),
                const SizedBox(width: 11),
                Text(
                  title,
                  style: const TextStyle(
                    color: brown,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFECE8E3)),
          child,
        ],
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: brown,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBookingSummary() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECE8E3)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: 105,
              height: 105,
              color: const Color(0xFFFFE6D6),
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.pets,
                        color: orange,
                        size: 38,
                      ),
                    )
                  : const Icon(
                      Icons.pets,
                      color: orange,
                      size: 38,
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking #${getValue(booking['id'])}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  serviceName,
                  style: const TextStyle(
                    color: brown,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatPrice(totalPrice),
                  style: const TextStyle(
                    color: orange,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: (status == 'pending'
                            ? orange
                            : const Color(0xFF39966B))
                        .withOpacity(0.13),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status == 'pending' ? 'Pending' : 'Confirmed',
                    style: TextStyle(
                      color: status == 'pending'
                          ? orange
                          : const Color(0xFF39966B),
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
    );
  }

  Widget buildPaymentSection() {
    return sectionCard(
      title: 'Payment Information',
      icon: Icons.receipt_long_outlined,
      child: isLoadingPayment
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: CircularProgressIndicator(
                  color: orange,
                ),
              ),
            )
          : Column(
              children: [
                infoRow('Total Price', formatPrice(totalPrice)),
                const Divider(
                  height: 1,
                  color: Color(0xFFECE8E3),
                ),
                infoRow('Payment Stage', paymentStage),
                const Divider(
                  height: 1,
                  color: Color(0xFFECE8E3),
                ),
                infoRow('Payment Status', currentPaymentStatus),
                const Divider(
                  height: 1,
                  color: Color(0xFFECE8E3),
                ),
                infoRow('Paid Amount', formatPrice(paidAmount)),
                const Divider(
                  height: 1,
                  color: Color(0xFFECE8E3),
                ),
                infoRow(
                  'Remaining Payment',
                  formatPrice(remainingPayment),
                ),
              ],
            ),
    );
  }

  Widget buildServiceSection() {
    final treatments = treatmentList;

    return sectionCard(
      title: 'About the Service',
      icon: Icons.spa_outlined,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Service Description',
              style: TextStyle(
                color: brown,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              serviceDescription,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Treatments Included',
              style: TextStyle(
                color: brown,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (treatments.isEmpty)
            const Text(
              'No treatments available.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < treatments.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == treatments.length - 1 ? 0 : 14,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 25,
                          height: 25,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: orange,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            treatments[i],
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: brown,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ]
        ),
      )
    );
  }

  Widget buildEmployeeSection() {
    return sectionCard(
      title: 'Assign Employee',
      icon: Icons.person_outline,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedEmployeeId,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: 'Select Employee',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5E1DD),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5E1DD),
                  ),
                ),
              ),
              items: widget.employees.map((employee) {
                final id = employee['id'].toString();

                final name = getValue(
                  employee['username'] ?? employee['name'],
                  'Employee',
                );

                return DropdownMenuItem<String>(
                  value: id,
                  child: Text(name),
                );
              }).toList(),
              onChanged: isProcessing
                  ? null
                  : (value) {
                      setState(() => selectedEmployeeId = value);
                    },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: OutlinedButton(
                onPressed: isProcessing ? null : handleAssign,
                style: OutlinedButton.styleFrom(
                  foregroundColor: orange,
                  side: const BorderSide(color: orange),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: const Text(
                  'Assign Employee',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: brown,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Booking Detail',
          style: TextStyle(
            color: brown,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                buildBookingSummary(),
                sectionCard(
                  title: 'Booking Schedule',
                  icon: Icons.calendar_month_outlined,
                  child: Column(
                    children: [
                      infoRow('Date', formattedDate),
                      const Divider(
                        height: 1,
                        color: Color(0xFFECE8E3),
                      ),
                      infoRow('Time', formattedTime),
                    ],
                  ),
                ),
                sectionCard(
                  title: 'Pet Information',
                  icon: Icons.pets,
                  child: Column(
                    children: [
                      infoRow('Pet Name', petName),
                      const Divider(
                        height: 1,
                        color: Color(0xFFECE8E3),
                      ),
                      infoRow('Type', petType),
                      const Divider(
                        height: 1,
                        color: Color(0xFFECE8E3),
                      ),
                      infoRow('Breed', petBreed),
                      const Divider(
                        height: 1,
                        color: Color(0xFFECE8E3),
                      ),
                      infoRow('Owner', ownerName),
                    ],
                  ),
                ),
                buildPaymentSection(),
                sectionCard(
                  title: 'Customer Notes',
                  icon: Icons.notes_outlined,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      getValue(
                        booking['notes'],
                        'No additional notes from the customer.',
                      ),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                buildServiceSection(),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            decoration: BoxDecoration(
              color: cream,
              border: Border(
                top: BorderSide(
                  color: Colors.grey.withOpacity(0.15),
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: isProcessing ? null : handleReject,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: brown,
                          side: const BorderSide(
                            color: Color(0xFFD8D2CC),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Reject',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isProcessing
                            ? null
                            : status == 'pending'
                                ? handleConfirm
                                : handleOpenAssign,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isProcessing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                status == 'pending'
                                    ? 'Confirm Booking'
                                    : 'Assign Employee',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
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
    );
  }
}
