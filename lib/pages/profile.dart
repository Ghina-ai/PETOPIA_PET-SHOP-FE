import 'package:fe/pages/updateprofile.dart';
import 'package:fe/services/api.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int selectedTab = 0;

  static const Color orange = Color(0xFFF28C52);
  static const Color peach = Color(0xFFFFE1CC);
  static const Color background = Colors.white;
  static const Color brown = Color(0xFF754326);

  final List<String> tabs = ['My Pets', 'Transactions', 'Grooming'];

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

  // GET MY PETS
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

  // GET TRANSACTIONS
  Future<List<Map<String, dynamic>>> getTransactions() async {
    final response = await ApiServices.get('/transactions');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data.map((item) => Map<String, dynamic>.from(item)).toList();
      }

      if (data is Map && data['transactions'] is List) {
        return (data['transactions'] as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    throw Exception('Gagal mengambil riwayat transaksi');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // PROFILE HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 25, 22, 30),
              decoration: const BoxDecoration(
                color: peach,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 105,
                    height: 105,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: FutureBuilder<Map<String, dynamic>>(
                      future: userFuture,
                      builder: (context, snapshot) {
                        final image = snapshot.data?['image']?.toString() ?? '';

                        if (image.isNotEmpty) {
                          return Image.network(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person,
                              size: 65,
                              color: orange,
                            ),
                          );
                        }

                        return const Icon(
                          Icons.person,
                          size: 65,
                          color: orange,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  FutureBuilder<Map<String, dynamic>>(
                    future: userFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator(color: orange);
                      }

                      if (snapshot.hasError || !snapshot.hasData) {
                        return const Text(
                          'Failed to load profile',
                          style: TextStyle(color: brown),
                        );
                      }

                      final user = snapshot.data!;

                      return Column(
                        children: [
                          Text(
                            user['username']?.toString() ?? '-',
                            style: const TextStyle(
                              color: brown,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            user['email']?.toString() ?? '-',
                            style: const TextStyle(color: brown, fontSize: 13),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  OutlinedButton.icon(
                    onPressed: () async {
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
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 16,
                    ),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brown,
                      side: const BorderSide(color: brown),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // TAB MENU
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: List.generate(tabs.length, (index) {
                  final isSelected = selectedTab == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedTab = index;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: isSelected ? orange : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            tabs[index],
                            style: TextStyle(
                              color: isSelected ? orange : Colors.grey,
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(child: _buildTabContent()),
          ],
        ),
      ),
    );
  }

  // TAB CONTENT
  Widget _buildTabContent() {
    switch (selectedTab) {
      case 0:
        return _buildPets();

      case 1:
        return _buildTransactions();

      case 2:
        return _buildEmptyContent(
          icon: Icons.content_cut_outlined,
          title: 'No Grooming History',
          subtitle: 'Your grooming bookings will appear here.',
        );

      default:
        return const SizedBox();
    }
  }

  // MY PETS
  Widget _buildPets() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: petsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: orange));
        }

        if (snapshot.hasError) {
          return _buildEmptyContent(
            icon: Icons.error_outline,
            title: 'Failed to Load Pets',
            subtitle: 'Please try again later.',
          );
        }

        final pets = snapshot.data ?? [];

        if (pets.isEmpty) {
          return _buildEmptyContent(
            icon: Icons.pets_outlined,
            title: 'No Pets Yet',
            subtitle: 'Your added pets will appear here.',
          );
        }

        return RefreshIndicator(
          color: orange,
          onRefresh: () async {
            setState(() {
              petsFuture = getMyPets();
            });
            await petsFuture;
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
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
                      width: 115,
                      height: 125,
                      decoration: BoxDecoration(
                        color: index.isEven ? peach : const Color(0xFFDCEAF2),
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
                                  color: orange,
                                );
                              },
                            )
                          : const Icon(Icons.pets, size: 50, color: orange),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  pet['name']?.toString() ?? '-',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: brown,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                          ),

                          const SizedBox(height: 4),

                          Text(
                            pet['breed']?.toString().isNotEmpty == true
                                ? pet['breed'].toString()
                                : pet['type']?.toString() ?? '-',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 10),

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
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // TRANSACTIONS
  Widget _buildTransactions() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: transactionsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: orange));
        }

        if (snapshot.hasError) {
          return _buildEmptyContent(
            icon: Icons.error_outline,
            title: 'Failed to Load Transactions',
            subtitle: 'Please try again later.',
          );
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          return _buildEmptyContent(
            icon: Icons.receipt_long_outlined,
            title: 'No Transactions Yet',
            subtitle: 'Your purchase history will appear here.',
          );
        }

        return RefreshIndicator(
          color: orange,
          onRefresh: () async {
            setState(() {
              transactionsFuture = getTransactions();
            });
            await transactionsFuture;
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];

              final status = transaction['status']?.toString() ?? 'Pending';

              final productName =
                  transaction['product_name']?.toString() ??
                  transaction['name']?.toString() ??
                  'Product';

              final totalPrice =
                  transaction['total_price'] ?? transaction['amount'] ?? 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Purchase',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: brown,
                            fontSize: 16,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: peach,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(
                              color: brown,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      productName,
                      style: const TextStyle(fontSize: 14, color: brown),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Rp $totalPrice',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: orange,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // EMPTY CONTENT
  Widget _buildEmptyContent({
    required IconData icon,
    required String title,
    required String subtitle,
    String? buttonText,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: orange, size: 55),

              const SizedBox(height: 15),

              Text(
                title,
                style: const TextStyle(
                  color: brown,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              if (buttonText != null) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(buttonText),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
