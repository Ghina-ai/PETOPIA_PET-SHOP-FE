import 'package:flutter/material.dart';
import '../../../services/api.dart';

class AssignEmployeePage extends StatefulWidget {
  final Map<String, dynamic> booking;

  const AssignEmployeePage({
    super.key,
    required this.booking,
  });

  @override
  State<AssignEmployeePage> createState() =>
      _AssignEmployeePageState();
}

class _AssignEmployeePageState extends State<AssignEmployeePage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color darkOrange = Color(0xFF9E4E27);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);
  static const Color pink = Color(0xFFFFE5E5);

  List<Map<String, dynamic>> employees = [];

  int? selectedEmployeeId;
  bool isLoading = true;
  bool isAssigning = false;

  String searchQuery = '';
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    fetchEmployees();
  }

  // FETCH EMPLOYEES
  Future<void> fetchEmployees() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final response = await ApiServices.get(
        '/booking/admin/employees?bookingId=${widget.booking['id']}',
      );
      
      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        final data = response['data'];

        if (data is List) {
          setState(() {
            employees = data
                .map((item) => Map<String, dynamic>.from(item))
                .toList();
            isLoading = false;
          });
        } else {
          throw Exception('Invalid employee data');
        }
      } else {
        throw Exception('Failed to fetch employees');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to fetch employees: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // FILTER EMPLOYEES
  List<Map<String, dynamic>> get filteredEmployees {
    return employees.where((employee) {
      final username =
          (employee['username'] ?? '').toString().toLowerCase();

      final email =
          (employee['email'] ?? '').toString().toLowerCase();

      final matchesSearch =
          username.contains(searchQuery.toLowerCase()) ||
          email.contains(searchQuery.toLowerCase());

      final hasTask = employee['hasTaskToday'] == true;

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'Available' && !hasTask);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // FORMAT DATE
  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  // FORMAT TIME
  String formatTime(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }

  // FORMAT PRICE
  String formatPrice(dynamic value) {
    final price = double.tryParse(value.toString()) ?? 0;
    final formatted = price.toInt().toString();

    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $result';
  }

  // ASSIGN EMPLOYEE
  Future<void> assignEmployee() async {
    if (selectedEmployeeId == null) return;

    setState(() {
      isAssigning = true;
    });

    try {
      final bookingId = widget.booking['id'];

      final response = await ApiServices.patch(
        '/booking/$bookingId/assign',
        {
          'employeeId': selectedEmployeeId,
        },
      );

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Employee assigned successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Failed to assign employee'
              : 'Failed to assign employee',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAssigning = false;
        });
      }
    }
  }

  // SERVICE IMAGE
  Widget serviceImage() {
    final image = widget.booking['serviceImage']?.toString();

    if (image != null && image.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          image,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => serviceImageFallback(),
        ),
      );
    }

    return serviceImageFallback();
  }

  Widget serviceImageFallback() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.pets,
        color: orange,
        size: 34,
      ),
    );
  }

  // EMPLOYEE AVATAR
  Widget employeeAvatar(Map<String, dynamic> employee) {
    final image = employee['image']?.toString();

    return CircleAvatar(
      radius: 25,
      backgroundColor: orange.withOpacity(0.15),
      backgroundImage:
          image != null && image.isNotEmpty
              ? NetworkImage(image)
              : null,
      child: image == null || image.isEmpty
          ? const Icon(
              Icons.person,
              color: darkOrange,
              size: 27,
            )
          : null,
    );
  }

  // BOOKING DETAIL CARD
  Widget buildBookingDetail() {
    final booking = widget.booking;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF1E2D8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              serviceImage(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking['serviceName']?.toString() ??
                          'Grooming Service',
                      style: const TextStyle(
                        color: brown,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${booking['petName'] ?? 'Pet Name'} · '
                      '${booking['username'] ?? 'Owner'}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: brown,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            formatDate(booking['bookingDate']),
                            style: const TextStyle(
                              color: brown,
                              fontSize: 12,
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
                          color: brown,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formatTime(booking['bookingDate']),
                          style: const TextStyle(
                            color: brown,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(
            color: Color(0x33754326),
            height: 25,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Price',
                style: TextStyle(
                  color: brown,
                  fontSize: 13,
                ),
              ),
              Text(
                formatPrice(booking['totalPrice']),
                style: const TextStyle(
                  color: orange,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // FILTER BUTTON
  Widget buildFilterButton(String title) {
    final isActive = selectedFilter == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: isActive ? orange : cream,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive ? orange : const Color(0xFFF1E2D8),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : brown,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // EMPLOYEE CARD
  Widget buildEmployeeCard(Map<String, dynamic> employee) {
    final id = int.tryParse(employee['id'].toString());
    final hasTask = employee['hasTaskToday'] == true;
    final isSelected = selectedEmployeeId == id;

    return GestureDetector(
      onTap: hasTask
          ? null
          : () {
              setState(() {
                selectedEmployeeId = id;
              });
            },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? orange : const Color(0xFFF1E2D8),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: brown.withOpacity(0.035),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            employeeAvatar(employee),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee['username']?.toString() ??
                        'Employee Name',
                    style: const TextStyle(
                      color: brown,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    employee['email']?.toString() ?? '-',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: hasTask
                            ? Colors.red
                            : Colors.green,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        hasTask
                            ? 'Already Assigned'
                            : 'Available',
                        style: TextStyle(
                          color: hasTask
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? orange : Colors.transparent,
                border: Border.all(
                  color: hasTask
                      ? Colors.red.shade200
                      : isSelected
                          ? orange
                          : brown.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 17,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedEmployee = employees.where(
      (employee) =>
          int.tryParse(employee['id'].toString()) ==
          selectedEmployeeId,
    );

    final selectedName = selectedEmployee.isNotEmpty
        ? selectedEmployee.first['username'].toString()
        : 'No employee selected';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: orange,
                onRefresh: fetchEmployees,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  children: [
                    // HEADER
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                              color: brown,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Text(
                          'Assign Employee',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: brown,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Choose an employee for this booking',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // BOOKING DETAIL
                    buildBookingDetail(),

                    const SizedBox(height: 24),

                    // EMPLOYEE TITLE AND FILTER
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Employees',
                          style: TextStyle(
                            color: brown,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            buildFilterButton('All'),
                            const SizedBox(width: 7),
                            buildFilterButton('Available'),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // SEARCH
                    TextField(
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search employee name or email...',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Colors.black38,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: orange,
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 255, 255, 255),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: orange,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: orange,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.all(35),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: orange,
                          ),
                        ),
                      )
                    else if (filteredEmployees.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(
                          child: Text(
                            'No employees found',
                            style: TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      )
                    else
                      ...filteredEmployees.map(buildEmployeeCard),
                  ],
                ),
              ),
            ),

            // BOTTOM ASSIGN BUTTON
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
                border: const Border(
                  top: BorderSide(
                    color: Color(0xFFF1E2D8),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: brown.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Selected Employee',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            selectedName,
                            style: const TextStyle(
                              color: brown,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: selectedEmployeeId == null ||
                                isAssigning
                            ? null
                            : assignEmployee,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          disabledBackgroundColor:
                              orange.withOpacity(0.35),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: isAssigning
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Assign Employee',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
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
