import 'package:fe/pages/Admin/Editgrooming.dart';
import 'package:fe/pages/Users/booking.dart';
import 'package:flutter/material.dart';

class GroomingDetailPage extends StatefulWidget {
  final Map<String, dynamic> service;
  final VoidCallback? onBook;
  final bool isAdmin;

  const GroomingDetailPage({
    super.key,
    required this.service,
    this.onBook,
    this.isAdmin = false,
  });

  @override
  State<GroomingDetailPage> createState() => _GroomingDetailPageState();
}

class _GroomingDetailPageState extends State<GroomingDetailPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color border = Color(0xFFF0E3D8);

  String get serviceName =>
      widget.service['name']?.toString() ?? 'Grooming Service';

  String get serviceDescription =>
      widget.service['description']?.toString() ??
      'No description available for this service.';

  String get serviceImage =>
      widget.service['image']?.toString() ??
      widget.service['image_url']?.toString() ??
      '';

  double get servicePrice =>
      double.tryParse(widget.service['price']?.toString() ?? '0') ?? 0;

  bool get isAvailable =>
      widget.service['status']?.toString().toLowerCase() == 'available';

  List<String> get serviceTreatments {
    final data = widget.service['treatments'];

    if (data == null || data.toString().trim().isEmpty) {
      return [];
    }

    return data
        .toString()
        .split(RegExp(r'(?<=\.)\s+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .map((item) {
          return item.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '');
        })
        .toList();
  }

  String formatRupiah(num value) {
    final formatted = value.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  // MENU EDIT DAN DELETE
  Future<void> handleMenuAction(String value) async {
    if (value == 'edit') {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditGroomingPage(service: widget.service),
        ),
      );

      if (!mounted) return;

      if (result == true) {
        Navigator.pop(context, true);
      }
    } else if (value == 'delete') {
      showDeleteConfirmation();
    }
  }

  // KONFIRMASI HAPUS
  void showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Delete Grooming Service?',
            style: TextStyle(color: brown, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete $serviceName?',
            style: const TextStyle(color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel', style: TextStyle(color: brown)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Delete API has not been connected yet.'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // HEADER IMAGE
          SizedBox(
            height: 260,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: serviceImage.isNotEmpty
                      ? Image.network(
                          serviceImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.pets,
                                size: 100,
                                color: Colors.white,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(
                            Icons.pets,
                            size: 100,
                            color: Colors.white,
                          ),
                        ),
                ),

                // BACK BUTTON
                Positioned(
                  top: MediaQuery.of(context).padding.top + 30,
                  left: 20,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color.fromARGB(255, 0, 0, 0),
                      size: 23,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),

                // THREE DOTS - ADMIN ONLY
                if (widget.isAdmin)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 12,
                    right: 20,
                    child: Container(
                      child: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Color.fromARGB(255, 0, 0, 0),
                          size: 24,
                        ),
                        tooltip: 'More options',
                        onSelected: handleMenuAction,
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  color: brown,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Text('Edit Service'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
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
                                  'Delete Service',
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

          // WHITE CONTENT CARD
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -22),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(22, 25, 22, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // STATUS BADGE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isAvailable
                                ? const Color(0xFFFFE9D9)
                                : const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: isAvailable ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                isAvailable ? 'AVAILABLE' : 'UNAVAILABLE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isAvailable
                                      ? Colors.green
                                      : Colors.red,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // SERVICE NAME
                        Text(
                          serviceName,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: brown,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // DESCRIPTION
                        Text(
                          serviceDescription,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Colors.black54,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // ABOUT THIS SERVICE
                        const Text(
                          'About This Service',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: brown,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // TREATMENTS
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cream,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: serviceTreatments.isEmpty
                              ? const Text(
                                  'No treatment information available.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (
                                      int i = 0;
                                      i < serviceTreatments.length;
                                      i++
                                    )
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom:
                                              i == serviceTreatments.length - 1
                                              ? 0
                                              : 14,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 25,
                                              height: 25,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: orange.withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(8),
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
                                                serviceTreatments[i],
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
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // BOTTOM BOOKING BAR
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          13,
          20,
          13 + MediaQuery.of(context).padding.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Price',
                    style: TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    formatRupiah(servicePrice),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: brown,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              flex: 2,
              child: SizedBox(
                height: 53,
                child: ElevatedButton(
                  onPressed: !widget.isAdmin && isAvailable
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  BookingPage(service: widget.service),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    widget.isAdmin ? 'Admin View' : 'Booking',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TREATMENT ITEM
  Widget _treatmentItem(String title, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: orange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, height: 1.5, color: brown),
            ),
          ),
        ],
      ),
    );
  }
}
