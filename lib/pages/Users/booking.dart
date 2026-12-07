import 'package:flutter/material.dart';
import '../../services/api.dart';
import 'payment.dart';

class BookingPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const BookingPage({
    super.key,
    required this.service,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFF0E3D8);

  late DateTime selectedDate;

  String? selectedTime;
  int? selectedPetId;

  final TextEditingController notesController =
      TextEditingController();

  List<Map<String, dynamic>> pets = [];

  bool isLoadingPets = true;
  bool isSubmitting = false;

  final List<String> timeSlots = [
    '09:00',
    '10:00',
    '11:00',
    '13:00',
    '14:00',
    '15:00',
  ];

  DateTime get firstBookingDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  DateTime get lastBookingDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 365);
  }

  String get serviceName =>
      widget.service['name']?.toString() ?? 'Grooming Service';

  double get servicePrice =>
      double.tryParse(widget.service['price']?.toString() ?? '0') ?? 0;

  String get serviceImage =>
      widget.service['image']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    selectedDate = firstBookingDate;
    fetchPets();
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  // GET PETS MILIK USER
  Future<void> fetchPets() async {
    try {
      final response = await ApiServices.get('/pets');

      if (response is Map && response['success'] == true) {
        final data = response['data'];

        final List<dynamic> petList = data is List
            ? data
            : data is Map
                ? data['pets'] ?? data['data'] ?? []
                : [];

        if (!mounted) return;

        setState(() {
          pets = petList
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoadingPets = false;
        });
      } else {
        throw Exception('Failed to load pets');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingPets = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load your pets.'),
        ),
      );
    }
  }

  Map<String, dynamic>? get selectedPet {
    try {
      return pets.firstWhere(
        (pet) =>
            int.tryParse(pet['id'].toString()) == selectedPetId,
      );
    } catch (_) {
      return null;
    }
  }

  DateTime get bookingDateTime {
    final parts = selectedTime!.split(':');

    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  String formatPrice(num price) {
    return price.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  String formatTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour =
        hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '$displayHour:$minute $period';
  }

  // AMBIL BOOKING ID DARI RESPONSE API
  int getBookingId(dynamic response) {
    dynamic data = response;

    for (int i = 0; i < 3; i++) {
      if (data is! Map) break;

      if (data['id'] != null) {
        final id = int.tryParse(data['id'].toString());
        if (id != null && id > 0) return id;
      }

      if (data['data'] != null) {
        data = data['data'];
      } else if (data['booking'] != null) {
        data = data['booking'];
      } else {
        break;
      }
    }

    debugPrint('BOOKING RESPONSE: $response');

    throw Exception(
      'Booking ID tidak ditemukan. Periksa response API.',
    );
  }

  // SIMPAN BOOKING DAN BUKA PAYMENT PAGE
  Future<void> submitBooking() async {
    if (selectedPetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your pet first.'),
        ),
      );
      return;
    }

    if (selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a grooming time.'),
        ),
      );
      return;
    }

    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      final booking = await ApiServices.createBooking(
        petId: selectedPetId!,
        layanan: int.parse(widget.service['id'].toString()),
        bookingDate: bookingDateTime.toIso8601String(),
        notes: notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
      );

      if (!mounted) return;

      final bookingId = getBookingId(booking);

      final petName =
          selectedPet?['name']?.toString() ?? 'My Pet';

      final totalPrice = servicePrice.round();

      if (totalPrice <= 0) {
        throw Exception('Harga grooming tidak valid.');
      }

      setState(() {
        isSubmitting = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentPage(
            bookingId: bookingId,
            serviceName: serviceName,
            petName: petName,
            totalPrice: totalPrice,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: brown,
      ),
    );
  }

  // CARD DECORATION
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: border),
      boxShadow: [
        BoxShadow(
          color: brown.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // BACK BUTTON
  Widget _backButton() {
    return InkWell(
      onTap: () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 17,
          color: brown,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  _backButton(),
                  const SizedBox(width: 15),
                  const Text(
                    'Book Grooming',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CHOOSE DATE
                    _sectionTitle('Choose Your Date'),
                    const SizedBox(height: 5),
                    const Text(
                      'Select a date for your pet grooming appointment.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // CALENDAR
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: _cardDecoration(),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: orange,
                            onPrimary: Colors.white,
                            onSurface: brown,
                          ),
                        ),
                        child: CalendarDatePicker(
                          initialDate: selectedDate,
                          firstDate: firstBookingDate,
                          lastDate: lastBookingDate,
                          currentDate: DateUtils.dateOnly(DateTime.now()),
                          onDateChanged: (date) {
                            setState(() {
                              selectedDate = date;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // CHOOSE TIME
                    _sectionTitle('Choose Time'),
                    const SizedBox(height: 6),
                    const Text(
                      'Choose your preferred appointment time.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: timeSlots.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 3.2,
                      ),
                      itemBuilder: (context, index) {
                        final time = timeSlots[index];
                        final isSelected = selectedTime == time;

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() {
                              selectedTime = time;
                            });
                          },
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? orange : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? orange : border,
                              ),
                            ),
                            child: Text(
                              formatTime(time),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : brown,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    // CHOOSE PET
                    _sectionTitle('Choose Your Pet'),
                    const SizedBox(height: 6),
                    const Text(
                      'Which pet needs a grooming session?',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (isLoadingPets)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: orange,
                          ),
                        ),
                      )
                    else if (pets.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: _cardDecoration(),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.pets_rounded,
                              color: orange,
                              size: 35,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No pets found',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: brown,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Please add your pet in My Pets first.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                        ),
                        decoration: _cardDecoration(),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: selectedPetId,
                            isExpanded: true,
                            hint: const Text(
                              'Select your pet',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black45,
                              ),
                            ),
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: brown,
                            ),
                            items: pets.map((pet) {
                              final id = int.tryParse(
                                pet['id'].toString(),
                              );

                              return DropdownMenuItem<int>(
                                value: id,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.pets_rounded,
                                      color: orange,
                                      size: 21,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        '${pet['name'] ?? 'Pet'}'
                                        ' • ${pet['type'] ?? 'Animal'}',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: brown,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).where((item) => item.value != null).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedPetId = value;
                              });
                            },
                          ),
                        ),
                      ),

                    const SizedBox(height: 25),

                    // SPECIAL NOTES
                    _sectionTitle('Special Notes'),
                    const SizedBox(height: 6),
                    const Text(
                      'Tell us if your pet has any special needs.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      decoration: _cardDecoration(),
                      child: TextField(
                        controller: notesController,
                        maxLines: 4,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          hintText:
                              'Add special instructions for your pet...',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: Colors.black38,
                          ),
                          contentPadding: EdgeInsets.all(15),
                          border: InputBorder.none,
                          counterStyle: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // SELECTED SERVICE
                    _sectionTitle('Selected Service'),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: _cardDecoration(),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: SizedBox(
                              width: 78,
                              height: 78,
                              child: serviceImage.isNotEmpty
                                  ? Image.network(
                                      serviceImage,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) {
                                        return Container(
                                          color: const Color(0xFFFFEFE3),
                                          child: const Icon(
                                            Icons.pets_rounded,
                                            color: orange,
                                            size: 32,
                                          ),
                                        );
                                      },
                                    )
                                  : Container(
                                      color: const Color(0xFFFFEFE3),
                                      child: const Icon(
                                        Icons.pets_rounded,
                                        color: orange,
                                        size: 32,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  serviceName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: brown,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  'Rp ${formatPrice(servicePrice)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: orange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: orange,
                            size: 21,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // BOOKING BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 53,
                      child: ElevatedButton(
                        onPressed: isLoadingPets ||
                                pets.isEmpty ||
                                isSubmitting
                            ? null
                            : submitBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brown,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Booking',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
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
      ),
    );
  }
}
