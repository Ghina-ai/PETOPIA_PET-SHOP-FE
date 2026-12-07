import 'package:flutter/material.dart';
import '../../services/api.dart';

class DetailTugasKaryawan extends StatefulWidget {
  final Map<String, dynamic> booking;

  const DetailTugasKaryawan({
    super.key,
    required this.booking,
  });

  @override
  State<DetailTugasKaryawan> createState() =>
      _DetailTugasKaryawanState();
}

class _DetailTugasKaryawanState extends State<DetailTugasKaryawan> {
  static const Color orange = Color(0xFFFF7A24);
  static const Color green = Color(0xFF27845B);
  static const Color cream = Color(0xFFFAF8F5);
  static const Color textDark = Color(0xFF302722);
  static const Color textMuted = Color(0xFF887A70);
  static const Color borderColor = Color(0xFFEFE8E2);

  late String bookingStatus;

  bool isHandedOver = false;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    bookingStatus =
        widget.booking['status']?.toString() ?? 'confirmed';
  }

  dynamic getValue(List<String> keys, [dynamic fallback = '-']) {
    for (final key in keys) {
      final value = widget.booking[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value;
      }
    }

    return fallback;
  }

  DateTime get bookingDate {
    return DateTime.tryParse(
          widget.booking['bookingDate']?.toString() ?? '',
        )?.toLocal() ??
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

  int get currentStep {
    if (bookingStatus == 'completed') return 2;
    if (bookingStatus == 'processing') return 1;
    return 0;
  }

  Future<void> updateBookingStatus(String newStatus) async {
    if (isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final id = widget.booking['id'];

      final response = await ApiServices.patch(
        '/booking/$id/employee-status',
        {'status': newStatus},
      );

      if (response is! Map) {
        throw Exception('Invalid server response');
      }

      if (!mounted) return;

      setState(() {
        bookingStatus = newStatus;
      });

      if (newStatus == 'completed') {
        await showCompletedDialog();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  Future<void> showCompletedDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 75,
                  width: 75,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5F3EB),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: green,
                    size: 43,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Grooming Completed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'The grooming task has been successfully completed. '
                  'This booking is now marked as Completed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Got It',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAssigned = bookingStatus == 'confirmed';
    final isProcessing = bookingStatus == 'processing';
    final isCompleted = bookingStatus == 'completed';

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: textDark,
          ),
        ),
        title: const Text(
          'Task Details',
          style: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildProgressTracker(),
            const SizedBox(height: 15),

            buildPetCard(),
            const SizedBox(height: 14),

            buildPetNotes(),
            const SizedBox(height: 15),

            buildBookingCard(),
            const SizedBox(height: 13),

            if (isCompleted) buildCompletedBadge(),
          ],
        ),
      ),

      bottomNavigationBar: buildBottomAction(
        isAssigned,
        isProcessing,
        isCompleted,
      ),
    );
  }

  Widget buildProgressTracker() {
    final labels = ['Assigned', 'In Progress', 'Completed'];

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 22, 15, 17),
      child: Row(
        children: List.generate(3, (index) {
          final isDone = index < currentStep;
          final isActive = index == currentStep;
          final isLast = index == 2;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 34,
                        width: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone
                              ? green
                              : isActive
                                  ? orange
                                  : Colors.white,
                          border: Border.all(
                            color: isDone
                                ? green
                                : isActive
                                    ? orange
                                    : const Color(0xFFD8D2CC),
                            width: 2,
                          ),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: orange.withOpacity(0.20),
                                    blurRadius: 0,
                                    spreadRadius: 5,
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          isDone
                              ? Icons.check_rounded
                              : isActive
                                  ? Icons.circle
                                  : Icons.circle_outlined,
                          color: isDone || isActive
                              ? Colors.white
                              : Colors.transparent,
                          size: isActive ? 11 : 19,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDone || isActive
                              ? textDark
                              : textMuted,
                          fontSize: 10,
                          fontWeight: isDone || isActive
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(
                        left: 2,
                        right: 2,
                        bottom: 23,
                      ),
                      color: index < currentStep
                          ? green
                          : const Color(0xFFE5E0DB),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget buildPetCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 55,
                width: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBDD),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.pets_rounded,
                  color: orange,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getValue(['petName']).toString(),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      getValue(['petType']).toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: borderColor, height: 1),
          const SizedBox(height: 15),
          petInfoRow(
            'Breed',
            getValue(['petBreed', 'breed']).toString(),
          ),
          petInfoRow(
            'Age',
            getValue(['petAge', 'age'], 'Not provided').toString(),
          ),
          petInfoRow(
            'Weight',
            getValue(['petWeight', 'weight'], 'Not provided').toString(),
          ),
        ],
      ),
    );
  }

  Widget petInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: textMuted,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPetNotes() {
    final notes = getValue(
      ['petNotes', 'pet_notes', 'animalNotes'],
      '',
    ).toString();

    if (notes.trim().isEmpty || notes == '-') {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD8BD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                color: orange,
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Pet Notes',
                style: TextStyle(
                  color: textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            notes,
            style: const TextStyle(
              color: textMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBookingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: orange,
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Booking Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          bookingInfoRow(
            'Service',
            getValue(['serviceName', 'layananName']).toString(),
          ),
          bookingInfoRow(
            'Date',
            formatDate(bookingDate),
          ),
          bookingInfoRow(
            'Time',
            formatTime(bookingDate),
          ),
          bookingInfoRow(
            'Owner',
            getValue(['ownerName']).toString(),
          ),
          bookingInfoRow(
            'Price',
            formatPrice(widget.booking['totalPrice']),
          ),
          bookingInfoRow(
            'Owner Notes',
            getValue(['notes'], 'No notes').toString(),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget bookingInfoRow(
    String label,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: borderColor),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: textMuted,
                fontSize: 12,
              ),
            ),
          ),
          const Text(
            ':  ',
            style: TextStyle(color: textMuted),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCompletedBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EE),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFC9E5D2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This grooming task has been completed.',
              style: TextStyle(
                color: green,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBottomAction(
    bool isAssigned,
    bool isProcessing,
    bool isCompleted,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
      decoration: const BoxDecoration(
        color: cream,
        border: Border(
          top: BorderSide(color: borderColor),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAssigned) ...[
              Row(
                children: [
                  Checkbox(
                    value: isHandedOver,
                    activeColor: orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    onChanged: isUpdating
                        ? null
                        : (value) {
                            setState(() {
                              isHandedOver = value ?? false;
                            });
                          },
                  ),
                  const Expanded(
                    child: Text(
                      'Pet has been handed over by the owner',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(left: 12, bottom: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Check this box to enable the Start Grooming button.',
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              actionButton(
                title: 'Start Grooming',
                enabled: isHandedOver,
                onPressed: () => updateBookingStatus('processing'),
              ),
            ] else if (isProcessing) ...[
              actionButton(
                title: 'Complete Grooming',
                enabled: true,
                onPressed: () => updateBookingStatus('completed'),
              ),
            ] else if (isCompleted) ...[
              Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: green,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Grooming Completed',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget actionButton({
    required String title,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: !enabled || isUpdating ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: orange,
          disabledBackgroundColor: const Color(0xFFE5E0DB),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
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
            : Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
      ),
    );
  }
}
