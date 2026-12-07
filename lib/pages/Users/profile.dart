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

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>> userFuture;
  late Future<List<Map<String, dynamic>>> petsFuture;
  late Future<List<Map<String, dynamic>>> transactionsFuture;

  @override
  void initState() {
    super.initState();
    userFuture = ApiServices.getProfile();
    petsFuture = getMyPets();
    transactionsFuture = getTransactions();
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
        return data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    throw Exception('Gagal mengambil riwayat transaksi');
  }

  Future<List<Map<String, dynamic>>> getGroomingHistory() async {
    final response = await ApiServices.get('/booking/history');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    throw Exception('Gagal mengambil grooming history');
  }

  Future<void> _openEditProfile() async {
    try {
      final user = await userFuture;

      if (!context.mounted) return;

      final updatedUser = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditProfilePage(user: user),
        ),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text(
          'Log Out',
          style: TextStyle(
            color: _brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Log Out',
              style: TextStyle(
                color: _red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _clearSession();

      if (!context.mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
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
      transactionsFuture = getTransactions();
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
          Container(
            height: 300,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _gradientTop,
                  Color.fromARGB(255, 253, 251, 250),
                  Color.fromARGB(255, 255, 255, 255),
                ],
                stops: [0.0, 0.55, 1.0],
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
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    children: [
                      const SizedBox(height: 46),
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
                                  builder: (context) => MyPetsPage(
                                    loader: getMyPets,
                                  ),
                                ),
                              );
                            },
                          ),
                          _divider(),
                          _menuRow(
                            icon: Icons.receipt_long_outlined,
                            title: 'Transactions',
                            trailing: _countText(transactionsFuture),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TransactionsPage(
                                    loader: getTransactions,
                                  ),
                                ),
                              );
                            },
                          ),
                          _divider(),
                          _menuRow(
                            icon: Icons.content_cut_outlined,
                            title: 'Grooming History',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GroomingHistoryPage(
                                    loader: getGroomingHistory,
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
                                  Icon(
                                    Icons.logout,
                                    color: _red,
                                    size: 24,
                                  ),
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
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.person,
                    size: 50,
                    color: _orange,
                  ),
                )
              : const Icon(
                  Icons.person,
                  size: 50,
                  color: _orange,
                ),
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
                style: const TextStyle(
                  color: _brown,
                  fontSize: 13,
                ),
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
          icon: const Icon(
            Icons.edit_outlined,
            color: _brown,
            size: 22,
          ),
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
    return Column(
      children: [
        _divider(),
        ...children,
        _divider(),
      ],
    );
  }

  Widget _divider() {
    return const Divider(
      color: _line,
      height: 1,
      thickness: 1,
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 2,
        vertical: 14,
      ),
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
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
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
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 15,
        ),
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
            if (trailing != null) ...[
              trailing,
              const SizedBox(width: 8),
            ],
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 22,
            ),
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

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: _peach,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            snapshot.data!.length.toString(),
            style: const TextStyle(
              color: _orangeText,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}

class MyPetsPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() loader;

  const MyPetsPage({
    super.key,
    required this.loader,
  });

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
                        child: pet['image'] != null &&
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
                            : const Icon(
                                Icons.pets,
                                size: 50,
                                color: _orange,
                              ),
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

class TransactionsPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() loader;

  const TransactionsPage({
    super.key,
    required this.loader,
  });

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late Future<List<Map<String, dynamic>>> transactionsFuture;

  @override
  void initState() {
    super.initState();
    transactionsFuture = widget.loader();
  }

  Color _statusBg(String status) {
    final s = status.toLowerCase();

    if (s == 'success' || s == 'paid' || s == 'settlement') {
      return const Color(0xFFD9F0E4);
    }

    if (s == 'failed' || s == 'cancelled' || s == 'expire') {
      return const Color(0xFFFFDDE3);
    }

    return _peach;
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

  String _formatPrice(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '0') ?? 0;
    final formatted = amount.toInt().toString();
    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $result';
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '-';

    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');

    return '$day/$month/${localDate.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: _subAppBar('Transactions'),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }

          if (snapshot.hasError) {
            return const _EmptyContent(
              icon: Icons.error_outline,
              title: 'Failed to Load Transactions',
              subtitle: 'Please try again later.',
            );
          }

          final transactions = snapshot.data ?? [];

          if (transactions.isEmpty) {
            return const _EmptyContent(
              icon: Icons.receipt_long_outlined,
              title: 'No Transactions Yet',
              subtitle: 'Your purchase history will appear here.',
            );
          }

          return RefreshIndicator(
            color: _orange,
            onRefresh: () async {
              setState(() {
                transactionsFuture = widget.loader();
              });
              await transactionsFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];

                final type =
                    transaction['transactionType']?.toString() ?? 'product';
                final isGrooming = type == 'grooming';

                final title = transaction['title']?.toString() ??
                    (isGrooming ? 'Grooming' : 'Product Purchase');

                final description =
                    transaction['description']?.toString() ?? '';

                final status =
                    transaction['paymentStatus']?.toString() ?? 'pending';

                final stage = transaction['paymentStage'];
                final amount = transaction['amount'] ?? 0;
                final date =
                    transaction['paidAt'] ?? transaction['createdAt'];

                final items = transaction['items'] is List
                    ? transaction['items'] as List
                    : [];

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
                          if (isGrooming)
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _peach,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: transaction['petImage'] != null &&
                                    transaction['petImage'].toString().isNotEmpty
                                ? Image.network(
                                    transaction['petImage'].toString(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) {
                                      return const Icon(
                                        Icons.pets,
                                        color: _orange,
                                        size: 24,
                                      );
                                    },
                                  )
                                : const Icon(
                                    Icons.pets,
                                    color: _orange,
                                    size: 24,
                                  ),
                          )                        else
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _peach,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: items.isNotEmpty &&
                                    items.first['productImage'] != null &&
                                    items.first['productImage'].toString().isNotEmpty
                                ? Image.network(
                                    items.first['productImage'].toString(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) {
                                      return const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: _orange,
                                        size: 24,
                                      );
                                    },
                                  )
                                : const Icon(
                                    Icons.shopping_bag_outlined,
                                    color: _orange,
                                    size: 24,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isGrooming
                                      ? 'Grooming'
                                      : 'Product Purchase',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _brown,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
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
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (isGrooming) ...[
                        Text(
                          'Pet: $description',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _stageLabel(stage),
                          style: const TextStyle(
                            color: _orangeText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else if (items.isNotEmpty) ...[
                        const Text(
                          'Products',
                          style: TextStyle(
                            color: _brown,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...items.map((item) {
                          final product =
                              Map<String, dynamic>.from(item as Map);
                          final name =
                              product['productName']?.toString() ?? 'Product';
                          final quantity = product['quantity'] ?? 0;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    color: _orange,
                                    fontSize: 13,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '$name (x$quantity)',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ] else if (description.isNotEmpty) ...[
                        Text(
                          description,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      const Divider(color: _line, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDate(date),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _formatPrice(amount),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _brown,
                              fontSize: 15,
                            ),
                          ),
                        ],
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

class GroomingHistoryPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() loader;

  const GroomingHistoryPage({
    super.key,
    required this.loader,
  });

  @override
  State<GroomingHistoryPage> createState() => _GroomingHistoryPageState();
}

class _GroomingHistoryPageState extends State<GroomingHistoryPage> {
  late Future<List<Map<String, dynamic>>> historyFuture;

  @override
  void initState() {
    super.initState();
    historyFuture = widget.loader();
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

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '-';

    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');

    return '$day/$month/${localDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: _subAppBar('Grooming History'),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }

          if (snapshot.hasError) {
            return const _EmptyContent(
              icon: Icons.error_outline,
              title: 'Failed to Load History',
              subtitle: 'Please try again later.',
            );
          }

          final history = snapshot.data ?? [];

          if (history.isEmpty) {
            return const _EmptyContent(
              icon: Icons.content_cut_outlined,
              title: 'No Grooming History',
              subtitle: 'Your completed grooming bookings will appear here.',
            );
          }

          return RefreshIndicator(
            color: _orange,
            onRefresh: () async {
              setState(() {
                historyFuture = widget.loader();
              });
              await historyFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final booking = history[index];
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
                                : const Icon(
                                    Icons.pets,
                                    color: _orange,
                                    size: 32,
                                  ),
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
                                  [petType, petBreed]
                                      .where((value) => value.isNotEmpty)
                                      .join(' • '),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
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
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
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
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (employeeNotes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Employee Notes',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          employeeNotes,
                          style: const TextStyle(
                            color: _brown,
                            fontSize: 12,
                          ),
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
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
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
              },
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
        padding: const EdgeInsets.all(25),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 30,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _softBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: _peach,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: _orange,
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: _brown,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              if (buttonText != null) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {},
                  child: Text(buttonText!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
