import 'package:fe/pages/updateprofile.dart';
import 'package:fe/services/api.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _orange = Color(0xFFF28C52);
const Color _orangeText = Color(0xFFC2500A);
const Color _peach = Color(0xFFFFE1CC);
const Color _brown = Color(0xFF754326);
const Color _softBorder = Color(0xFFF3E7DD);
const Color _line = Color(0xFFEADFD3);
const Color _pageBg = Color.fromARGB(255, 255, 255, 255);
const Color _gradientTop = Color(0xFFFFB27A);
const Color _red = Color(0xFFD32F2F);

const String _coverImage = 'assets/profile_cover.jpeg';
const double _coverHeight = 220;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>> userFuture;
  late Future<List<Map<String, dynamic>>> petsFuture;
  late Future<int> activityCountFuture;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    userFuture = ApiServices.getProfile();
    petsFuture = getMyPets();
    activityCountFuture = getActivityCount();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> getMyPets() async {
    final response = await ApiServices.get('/pets');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data.map((pet) => Map<String, dynamic>.from(pet)).toList();
      }

      if (data is Map && data['pets'] is List) {
        return (data['pets'] as List)
            .map((pet) => Map<String, dynamic>.from(pet))
            .toList();
      }
    }

    throw Exception('Gagal mengambil data hewan');
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    final response = await ApiServices.get('/payment/transactions');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    }

    throw Exception('Gagal mengambil riwayat transaksi');
  }

  Future<List<Map<String, dynamic>>> getGroomingHistory() async {
    final response = await ApiServices.get('/booking/history');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    }

    throw Exception('Gagal mengambil grooming history');
  }

  Future<int> getActivityCount() async {
    final results = await Future.wait([
      getTransactions(),
      getGroomingHistory(),
    ]);

    return results[0].length + results[1].length;
  }

  Future<void> _openEditProfile() async {
    try {
      final user = await userFuture;

      if (!context.mounted) return;

      final updatedUser = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EditProfilePage(user: user)),
      );

      if (!context.mounted) return;

      if (updatedUser != null) {
        setState(() {
          userFuture = ApiServices.getProfile();
        });
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open edit profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Log Out',
          style: TextStyle(color: _brown, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Log Out',
              style: TextStyle(color: _red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _clearSession();

      if (!context.mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to log out: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _refreshAll() async {
    setState(() {
      userFuture = ApiServices.getProfile();
      petsFuture = getMyPets();
      activityCountFuture = getActivityCount();
    });

    try {
      await userFuture;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _scrollController,
            builder: (context, child) {
              final offset = _scrollController.hasClients
                  ? _scrollController.offset
                  : 0.0;

              return Positioned(
                top: -offset,
                left: 0,
                right: 0,
                child: child!,
              );
            },
            child: SizedBox(
              height: _coverHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _coverImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => 
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_gradientTop, Color(0xFFFFE9DA)],
                        ),
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                        stops: [0.22, 0.62],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: FutureBuilder<Map<String, dynamic>>(
              future: userFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _orange),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Failed to load profile',
                          style: TextStyle(color: _brown),
                        ),
                        TextButton(
                          onPressed: _refreshAll,
                          child: const Text(
                            'Try again',
                            style: TextStyle(color: _orangeText),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final user = snapshot.data!;

                return RefreshIndicator(
                  color: _orange,
                  onRefresh: _refreshAll,
                  child: ListView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    children: [
                      const SizedBox(height: 96),
                      _buildHeaderCard(user),
                      const SizedBox(height: 46),
                      _sectionTitle('Personal Information'),
                      _card(
                        children: [
                          _infoRow(
                            icon: Icons.mail_outline,
                            label: 'Email Address',
                            value: user['email']?.toString() ?? '-',
                          ),
                          _divider(),
                          _infoRow(
                            icon: Icons.info_outline,
                            label: 'Bio',
                            value: _textOrDefault(user['bio']),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      _sectionTitle('My Activity'),
                      _card(
                        children: [
                          _menuRow(
                            icon: Icons.pets_outlined,
                            title: 'My Pets',
                            trailing: _countText(petsFuture),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MyPetsPage(loader: getMyPets),
                                ),
                              );
                            },
                          ),
                          _divider(),
                          _menuRow(
                            icon: Icons.calendar_month_outlined,
                            title: 'My History',
                            trailing: _intCountText(activityCountFuture),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MyActivityPage(
                                    transactionLoader: getTransactions,
                                    groomingLoader: getGroomingHistory,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      _sectionTitle('Account Settings'),
                      _card(
                        children: [
                          _menuRow(
                            icon: Icons.camera_alt_outlined,
                            title: 'Change Profile Photo',
                            onTap: _openEditProfile,
                          ),
                          _divider(),
                          _menuRow(
                            icon: Icons.lock_outline,
                            title: 'Change Password',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Change password is not available yet',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _card(
                        children: [
                          InkWell(
                            onTap: _logout,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 15,
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.logout, color: _red, size: 24),
                                  SizedBox(width: 16),
                                  Text(
                                    'Log Out',
                                    style: TextStyle(
                                      color: _red,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(Map<String, dynamic> user) {
    final image = user['image']?.toString() ?? '';
    final role = user['role'] is String ? user['role'] as String : '';

    return Row(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26754326),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: image.isNotEmpty
              ? Image.network(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.person, size: 50, color: _orange),
                )
              : const Icon(Icons.person, size: 50, color: _orange),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user['username']?.toString() ?? '-',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _brown,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                user['email']?.toString() ?? '-',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _brown, fontSize: 13),
              ),
              if (role.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  role,
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          onPressed: _openEditProfile,
          tooltip: 'Edit Profile',
          icon: const Icon(Icons.edit_outlined, color: _brown, size: 22),
        ),
      ],
    );
  }

  String _textOrDefault(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? 'Not provided' : text;
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        title,
        style: const TextStyle(
          color: _brown,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Column(children: [_divider(), ...children, _divider()]);
  }

  Widget _divider() {
    return const Divider(color: _line, height: 1, thickness: 1);
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: _brown, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: _brown, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: _brown,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null) ...[trailing, const SizedBox(width: 8)],
            const Icon(Icons.chevron_right, color: Colors.grey, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _countText(Future<List<Map<String, dynamic>>> future) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        return _countBadge(snapshot.data!.length);
      },
    );
  }

  Widget _intCountText(Future<int> future) {
    return FutureBuilder<int>(
      future: future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        return _countBadge(snapshot.data!);
      },
    );
  }

  Widget _countBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: _peach,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        count.toString(),
        style: const TextStyle(
          color: _orangeText,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class MyPetsPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() loader;

  const MyPetsPage({super.key, required this.loader});

  @override
  State<MyPetsPage> createState() => _MyPetsPageState();
}

class _MyPetsPageState extends State<MyPetsPage> {
  late Future<List<Map<String, dynamic>>> petsFuture;

  @override
  void initState() {
    super.initState();
    petsFuture = widget.loader();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: _subAppBar('My Pets'),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: petsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }

          if (snapshot.hasError) {
            return const _EmptyContent(
              icon: Icons.error_outline,
              title: 'Failed to Load Pets',
              subtitle: 'Please try again later.',
            );
          }

          final pets = snapshot.data ?? [];

          if (pets.isEmpty) {
            return const _EmptyContent(
              icon: Icons.pets_outlined,
              title: 'No Pets Yet',
              subtitle: 'Your added pets will appear here.',
            );
          }

          return RefreshIndicator(
            color: _orange,
            onRefresh: () async {
              setState(() {
                petsFuture = widget.loader();
              });
              await petsFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              itemCount: pets.length,
              itemBuilder: (context, index) {
                final pet = pets[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _softBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 104,
                        height: 112,
                        decoration: BoxDecoration(
                          color: index.isEven
                              ? _peach
                              : const Color(0xFFDCEAF2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child:
                            pet['image'] != null &&
                                pet['image'].toString().isNotEmpty
                            ? Image.network(
                                pet['image'].toString(),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return const Icon(
                                    Icons.pets,
                                    size: 50,
                                    color: _orange,
                                  );
                                },
                              )
                            : const Icon(Icons.pets, size: 50, color: _orange),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              pet['name']?.toString() ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _brown,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _peach,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                pet['breed']?.toString().isNotEmpty == true
                                    ? pet['breed'].toString()
                                    : pet['type']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _brown,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.cake_outlined,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  pet['age'] != null &&
                                          pet['age'].toString().isNotEmpty
                                      ? '${pet['age']} years old'
                                      : 'Age not specified',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ActivityData {
  final List<Map<String, dynamic>> transactions;
  final List<Map<String, dynamic>> grooming;

  const _ActivityData({required this.transactions, required this.grooming});
}

class MyActivityPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() transactionLoader;
  final Future<List<Map<String, dynamic>>> Function() groomingLoader;

  const MyActivityPage({
    super.key,
    required this.transactionLoader,
    required this.groomingLoader,
  });

  @override
  State<MyActivityPage> createState() => _MyActivityPageState();
}

class _MyActivityPageState extends State<MyActivityPage> {
  late Future<_ActivityData> activityFuture;

  DateTime focusedDate = DateTime.now();
  DateTime? selectedDate;

  final Color activeColor = _orangeText;
  final Color activeBorder = _orange;
  final Color inactiveColor = const Color(0xFF929292);
  final Color inactiveBorder = const Color(0xFFEAEAEA);

  String selectedCategory = 'transaction';

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'paid':
      case 'completed':
        return const Color(0xFFE8F5E9);
      case 'pending':
        return const Color(0xFFFFF3E0);
      case 'failed':
      case 'cancelled':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  @override
  void initState() {
    super.initState();
    activityFuture = _loadActivities();
  }

  Future<_ActivityData> _loadActivities() async {
    final results = await Future.wait([
      widget.transactionLoader(),
      widget.groomingLoader(),
    ]);

    final transactions = results[0]
        .where(
          (item) =>
              (item['transactionType']?.toString().toLowerCase() ??
                  'product') !=
              'grooming',
        )
        .toList();

    return _ActivityData(transactions: transactions, grooming: results[1]);
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final raw = value.toString();
    final parsed = DateTime.tryParse(raw);

    if (parsed == null) return null;

    if (!raw.contains('T') && !raw.contains(' ')) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }

    return parsed.toLocal();
  }

  bool _isSameDate(DateTime? first, DateTime? second) {
    if (first == null || second == null) return false;

    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _monthName(int month) {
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

  String _formatDate(dynamic value) {
    final date = _parseDate(value);
    if (date == null) return '-';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _formatPrice(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '0') ?? 0;
    final formatted = amount.toInt().toString();

    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $result';
  }

  Color _statusFg(String status) {
    final s = status.toLowerCase();

    if (s == 'success' || s == 'paid' || s == 'settlement') {
      return const Color(0xFF1F5C41);
    }

    if (s == 'failed' || s == 'cancelled' || s == 'expire') {
      return const Color(0xFF8A2B45);
    }

    return _brown;
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'paid':
      case 'settlement':
        return 'Success';
      case 'pending':
        return 'Pending';
      case 'failed':
      case 'cancelled':
      case 'expire':
        return 'Failed';
      default:
        return status;
    }
  }

  String _stageLabel(dynamic value) {
    switch (value?.toString().toLowerCase()) {
      case 'dp':
        return 'Down Payment';
      case 'lunasan':
        return 'Final Payment';
      case 'full':
        return 'Full Payment';
      default:
        return 'Payment';
    }
  }

  void _changeMonth(int amount) {
    setState(() {
      final nextMonth = DateTime(
        focusedDate.year,
        focusedDate.month + amount,
        1,
      );

      focusedDate = nextMonth;
      selectedDate = null;
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      if (_isSameDate(selectedDate, date)) {
        selectedDate = null;
      } else {
        selectedDate = date;
      }

      focusedDate = date;
    });
  }

  List<DateTime> _getWeekDates() {
    final firstDay = DateTime(
      focusedDate.year,
      focusedDate.month,
      focusedDate.day,
    );

    final sundayOffset = firstDay.weekday % 7;
    final sunday = firstDay.subtract(Duration(days: sundayOffset));

    return List.generate(7, (index) => sunday.add(Duration(days: index)));
  }

  List<Map<String, dynamic>> _filterActivities(
    List<Map<String, dynamic>> activities,
    String dateField,
  ) {
    if (selectedDate == null) return activities;

    return activities.where((activity) {
      final activityDate = _parseDate(activity[dateField]);
      return _isSameDate(activityDate, selectedDate);
    }).toList();
  }

  Widget _buildCalendar() {
    final dates = _getWeekDates();

    const weekdays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _softBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: _orange,
                size: 21,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '${_monthName(focusedDate.month)} ${focusedDate.year}',
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(-1),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.chevron_left, color: _brown, size: 23),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.chevron_right, color: _brown, size: 23),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: List.generate(7, (index) {
              final date = dates[index];
              final isSelected = _isSameDate(selectedDate, date);
              final isToday = _isSameDate(DateTime.now(), date);

              return Expanded(
                child: GestureDetector(
                  onTap: () => _selectDate(date),
                  child: Column(
                    children: [
                      Text(
                        weekdays[index],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 37,
                        height: 37,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? _orange
                              : isToday
                              ? _peach
                              : const Color(0xFFFFF5EF),
                        ),
                        child: Text(
                          date.day.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : _brown,
                            fontSize: 13,
                            fontWeight: isSelected || isToday
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              selectedDate == null
                  ? 'Showing all dates'
                  : 'Selected date: ${_formatDate(selectedDate!.toIso8601String())}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return Row(
      children: [
        Expanded(
          child: _filterButton(
            label: 'Transaction',
            icon: Icons.receipt_long_outlined,
            category: 'transaction',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _filterButton(
            label: 'Grooming',
            icon: Icons.pets_outlined,
            category: 'grooming',
          ),
        ),
      ],
    );
  }

  Widget _filterButton({
    required String label,
    required IconData icon,
    required String category,
  }) {
    final isActive = selectedCategory == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive ? _orangeText : _orange,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 21, color: isActive ? _orangeText : _orange),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? _orangeText : _orange,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final status = transaction['paymentStatus']?.toString() ?? 'pending';
    final amount = transaction['amount'] ?? 0;
    final date = transaction['paidAt'] ?? transaction['createdAt'];

    final items = transaction['items'] is List
        ? transaction['items'] as List
        : [];

    final firstProduct = items.isNotEmpty && items.first is Map
        ? Map<String, dynamic>.from(items.first as Map)
        : <String, dynamic>{};

    final productImage =
        firstProduct['productImage']?.toString() ??
        firstProduct['image']?.toString() ??
        '';

    dynamic categoryData =
        firstProduct['category'] ??
        firstProduct['categoryName'] ??
        firstProduct['categoryTitle'];

    String category = '';

    if (categoryData is Map) {
      category =
          (categoryData['title'] ??
                  categoryData['name'] ??
                  categoryData['categoryName'] ??
                  '')
              .toString();
    } else {
      category = categoryData?.toString() ?? '';
    }

    final productName =
        (firstProduct['productName'] ??
                firstProduct['product_name'] ??
                firstProduct['name'] ??
                'Product')
            .toString();

    final quantity = firstProduct['quantity'] ?? 1;
    final description = firstProduct['description']?.toString() ?? '';

    final shortDescription = description.length > 85
        ? '${description.substring(0, 82)}...'
        : description;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _softBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76,
                height: 88,
                decoration: BoxDecoration(
                  color: _peach,
                  borderRadius: BorderRadius.circular(17),
                ),
                clipBehavior: Clip.antiAlias,
                child: productImage.isNotEmpty
                    ? Image.network(
                        productImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.shopping_bag_outlined,
                          color: _orange,
                          size: 30,
                        ),
                      )
                    : const Icon(
                        Icons.shopping_bag_outlined,
                        color: _orange,
                        size: 30,
                      ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.isNotEmpty ? category : '-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _orangeText,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusBg(status),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusLabel(status),
                            style: TextStyle(
                              color: _statusFg(status),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _brown,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${quantity}x',
                      style: const TextStyle(
                        color: _orangeText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (shortDescription.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              shortDescription,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 13),
          const Divider(color: _line, height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(date),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                _formatPrice(amount),
                style: const TextStyle(
                  color: _brown,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroomingCard(Map<String, dynamic> booking) {
    final petName = booking['petName']?.toString() ?? 'Pet';
    final petType = booking['petType']?.toString() ?? '';
    final petBreed = booking['petBreed']?.toString() ?? '';
    final serviceName = booking['serviceName']?.toString() ?? 'Grooming';
    final serviceDescription = booking['serviceDescription']?.toString() ?? '';
    final employeeNotes = booking['employeeNotes']?.toString() ?? '';
    final image = booking['petImage']?.toString() ?? '';
    final date = booking['bookingDate'];
    final price = booking['totalPrice'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _softBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: _peach,
                  borderRadius: BorderRadius.circular(17),
                ),
                clipBehavior: Clip.antiAlias,
                child: image.isNotEmpty
                    ? Image.network(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.pets,
                            color: _orange,
                            size: 32,
                          );
                        },
                      )
                    : const Icon(Icons.pets, color: _orange, size: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      petName,
                      style: const TextStyle(
                        color: _brown,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        petType,
                        petBreed,
                      ].where((value) => value.isNotEmpty).join(' • '),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9F0E4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Completed',
                        style: TextStyle(
                          color: Color(0xFF1F5C41),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: _line, height: 1),
          const SizedBox(height: 12),
          const Text(
            'Grooming Service',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            serviceName,
            style: const TextStyle(
              color: _brown,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (serviceDescription.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              serviceDescription,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
          if (employeeNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Employee Notes',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              employeeNotes,
              style: const TextStyle(color: _brown, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(color: _line, height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(date),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                _formatPrice(price),
                style: const TextStyle(
                  color: _brown,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityContent(_ActivityData data) {
    final isTransaction = selectedCategory == 'transaction';

    final activities = isTransaction
        ? _filterActivities(data.transactions, 'paidAt')
        : _filterActivities(data.grooming, 'bookingDate');

    final title = isTransaction ? 'Transaction History' : 'Grooming History';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: _brown,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${activities.length} ${activities.length == 1 ? 'activity' : 'activities'}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (activities.isEmpty)
          _EmptyContent(
            icon: selectedDate == null
                ? (isTransaction
                      ? Icons.receipt_long_outlined
                      : Icons.pets_outlined)
                : Icons.calendar_today_outlined,
            title: selectedDate == null
                ? (isTransaction
                      ? 'No Transactions Yet'
                      : 'No Grooming History Yet')
                : 'No Activity on This Date',
            subtitle: selectedDate == null
                ? (isTransaction
                      ? 'Your product transactions will appear here.'
                      : 'Your grooming history will appear here.')
                : 'Try selecting another date.',
          )
        else
          ...activities.map((activity) {
            if (isTransaction) {
              return _buildTransactionCard(activity);
            }

            return _buildGroomingCard(activity);
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: _subAppBar('My History'),
      body: FutureBuilder<_ActivityData>(
        future: activityFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }

          if (snapshot.hasError) {
            return const _EmptyContent(
              icon: Icons.error_outline,
              title: 'Failed to Load Activity',
              subtitle: 'Please try again later.',
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const _EmptyContent(
              icon: Icons.history,
              title: 'No Activity Yet',
              subtitle: 'Your activity will appear here.',
            );
          }

          return RefreshIndicator(
            color: _orange,
            onRefresh: () async {
              setState(() {
                activityFuture = _loadActivities();
              });
              await activityFuture;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                _buildCalendar(),
                const SizedBox(height: 22),
                _buildCategoryFilters(),
                const SizedBox(height: 24),
                _buildActivityContent(data),
              ],
            ),
          );
        },
      ),
    );
  }
}

PreferredSizeWidget _subAppBar(String title) {
  return AppBar(
    backgroundColor: _pageBg,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    foregroundColor: _brown,
    title: Text(
      title,
      style: const TextStyle(
        color: _brown,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _EmptyContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonText;

  const _EmptyContent({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _orange, size: 38),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _brown,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
