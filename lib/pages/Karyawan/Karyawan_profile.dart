import 'package:fe/pages/adminprofile_admin.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api.dart';

class KaryawanProfilePage extends StatefulWidget {
  const KaryawanProfilePage({super.key});

  @override
  State<KaryawanProfilePage> createState() =>
      _KaryawanProfilePageState();
}

class _KaryawanProfilePageState extends State<KaryawanProfilePage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color darkOrange = Color(0xFF9E4E27);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);
  static const Color textDark = Color(0xFF402719);

  bool isLoading = true;

  String employeeName = 'Employee';
  String employeeEmail = '-';
  String employeeId = '-';

  int totalCompleted = 0;
  int completedThisMonth = 0;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAdminProfilePage(
          username: employeeName,
          email: employeeEmail,
        ),
      ),
    );

    if (result == true) {
      loadProfile();
    }
  }

  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final user = await ApiServices.getUserFromToken();
      final response = await ApiServices.get('/booking/employee');

      if (response is! Map || response['data'] is! List) {
        throw Exception('Invalid booking data');
      }

      final bookings = (response['data'] as List)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      final completedBookings = bookings.where((booking) {
        return booking['status']?.toString() == 'completed';
      }).toList();

      final now = DateTime.now();

      final monthlyBookings = completedBookings.where((booking) {
        final bookingDate = DateTime.tryParse(
          booking['bookingDate']?.toString() ?? '',
        )?.toLocal();

        if (bookingDate == null) return false;

        return bookingDate.month == now.month &&
            bookingDate.year == now.year;
      }).toList();

      if (!mounted) return;

      setState(() {
        employeeName =
            user['username']?.toString() ?? 'Employee';

        employeeEmail =
            user['email']?.toString() ?? '-';

        employeeId =
            user['id']?.toString() ?? '-';

        totalCompleted = completedBookings.length;
        completedThisMonth = monthlyBookings.length;
      });
    } catch (e) {
      debugPrint('PROFILE LOAD ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: $e'),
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

  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is not available yet.'),
        backgroundColor: darkOrange,
      ),
    );
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: brown),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token-flutter');

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: RefreshIndicator(
        color: orange,
        onRefresh: loadProfile,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: buildProfileHeader(),
            ),
            SliverToBoxAdapter(
              child: isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(35),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: orange,
                        ),
                      ),
                    )
                  : buildProfileContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 48, 22, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFF801D),
            Color(0xFFFFAD66),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 82,
                width: 82,
                decoration: BoxDecoration(
                  color: cream,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 48,
                  color: darkOrange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      employeeEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: brown,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Grooming Staff',
                        style: TextStyle(
                          color: darkOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: openEditProfile,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: darkOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildProfileContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Work Information'),
          const SizedBox(height: 12),
          buildWorkInformation(),

          const SizedBox(height: 25),

          sectionTitle('My Performance'),
          const SizedBox(height: 12),
          buildPerformance(),

          const SizedBox(height: 25),

          sectionTitle('Account Settings'),
          const SizedBox(height: 12),
          buildSettings(),

          const SizedBox(height: 25),

          Center(
            child: Text(
              'PETOPIA • Grooming Staff',
              style: TextStyle(
                color: Colors.brown.shade300,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: textDark,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget buildWorkInformation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF0E6DE),
        ),
      ),
      child: Column(
        children: [
          informationRow(
            Icons.badge_outlined,
            'Employee ID',
            'EMP-$employeeId',
          ),
          const Divider(height: 24),
          informationRow(
            Icons.work_outline,
            'Position',
            'Grooming Staff',
          ),
          const Divider(height: 24),
          informationRow(
            Icons.email_outlined,
            'Email',
            employeeEmail,
          ),
          const Divider(height: 24),
          informationRow(
            Icons.verified_user_outlined,
            'Account Role',
            'Employee',
          ),
        ],
      ),
    );
  }

  Widget informationRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0E5),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: darkOrange,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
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
        ),
      ],
    );
  }

  Widget buildPerformance() {
    return Row(
      children: [
        Expanded(
          child: performanceCard(
            Icons.check_circle_outline,
            totalCompleted.toString(),
            'Completed Tasks',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: performanceCard(
            Icons.calendar_month_outlined,
            completedThisMonth.toString(),
            'This Month',
          ),
        ),
      ],
    );
  }

  Widget performanceCard(
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF0E6DE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: orange,
            size: 25,
          ),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSettings() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF0E6DE),
        ),
      ),
      child: Column(
        children: [
          settingItem(
            Icons.person_outline,
            'Edit Profile',
            onTap: openEditProfile,
          ),
          const Divider(height: 1),
          settingItem(
            Icons.lock_outline,
            'Change Password',
            onTap: () => showComingSoon('Change Password'),
          ),
          const Divider(height: 1),
          settingItem(
            Icons.info_outline,
            'About Petopia',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Petopia',
              applicationVersion: '1.0.0',
              children: const [
                Text(
                  'Petopia is a pet shop and grooming application.',
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          settingItem(
            Icons.logout,
            'Logout',
            isLogout: true,
            onTap: logout,
          ),
        ],
      ),
    );
  }

  Widget settingItem(
    IconData icon,
    String title, {
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Icon(
              icon,
              color: isLogout ? Colors.redAccent : darkOrange,
              size: 21,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isLogout ? Colors.redAccent : textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.black38,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }
}
