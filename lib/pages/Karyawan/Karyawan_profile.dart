import 'package:fe/pages/updateprofile.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api.dart';

class KaryawanProfilePage extends StatefulWidget {
  const KaryawanProfilePage({super.key});

  @override
  State<KaryawanProfilePage> createState() => _KaryawanProfilePageState();
}

class _KaryawanProfilePageState extends State<KaryawanProfilePage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color darkOrange = Color(0xFF9E4E27);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);
  static const Color textDark = Color(0xFF402719);
  static const Color pageBg = Color(0xFFFCF8F4);
  static const Color peach = Color(0xFFFFE1CC);
  static const Color gradientTop = Color(0xFFFFB27A);
  static const Color line = Color(0xFFEADFD3);
  static const Color mutedText = Color(0xFF9A8576);
  static const Color shadowColor = Color(0x22754326);
  static const Color whiteSoft = Color(0x38FFFFFF);

  static const double statsCardHeight = 92;
  static const double statsOverlap = 46;

  bool isLoading = true;
  bool notificationsOn = true;

  String employeeName = 'Employee';
  String employeeEmail = '-';
  String employeeId = '-';
  String employeeImage = '';
  String employeeBio = '';
  Map<String, dynamic> userData = {};

  int totalCompleted = 0;
  int completedThisMonth = 0;
  int completedToday = 0;

  @override
  void initState() {
    super.initState();
    loadPreferences();
    loadProfile();
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      notificationsOn = prefs.getBool('notif_enabled') ?? true;
    });
  }

  Future<void> toggleNotifications(bool value) async {
    setState(() {
      notificationsOn = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_enabled', value);
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(user: userData),
      ),
    );

    // Jika proses edit berhasil, ambil ulang data dari database.
    if (result != null && mounted) {
      await loadProfile();
    }
  }

  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      // AMBIL DATA PROFILE TERBARU DARI DATABASE
      final user = await ApiServices.getProfile();

      if (!mounted) return;

      setState(() {
        userData = Map<String, dynamic>.from(user);

        employeeName = user['username']?.toString() ?? 'Employee';
        employeeEmail = user['email']?.toString() ?? '-';
        employeeId = user['id']?.toString() ?? '-';
        employeeImage = user['image']?.toString() ?? '';
        employeeBio = user['bio']?.toString() ?? '';
      });

      // AMBIL DATA BOOKING KARYAWAN
      try {
        final response = await ApiServices.get('/booking/employee');

        if (response is Map && response['data'] is List) {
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

          final todayBookings = completedBookings.where((booking) {
            final bookingDate = DateTime.tryParse(
              booking['bookingDate']?.toString() ?? '',
            )?.toLocal();

            if (bookingDate == null) return false;

            return bookingDate.day == now.day &&
                bookingDate.month == now.month &&
                bookingDate.year == now.year;
          }).toList();

          if (!mounted) return;

          setState(() {
            totalCompleted = completedBookings.length;
            completedThisMonth = monthlyBookings.length;
            completedToday = todayBookings.length;
          });
        }
      } catch (e) {
        debugPrint('BOOKING LOAD ERROR: $e');
      }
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
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(color: textDark, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: brown),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
            SliverToBoxAdapter(child: buildHeader()),
            SliverToBoxAdapter(
              child: isLoading
                  ? const Padding(
                      padding: EdgeInsets.only(
                        top: statsOverlap + 50,
                        bottom: 40,
                      ),
                      child: Center(
                        child: CircularProgressIndicator(color: orange),
                      ),
                    )
                  : buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    final double topInset = MediaQuery.of(context).padding.top;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(36),
          ),
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [gradientTop, orange],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -50,
                  right: -40,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: const BoxDecoration(
                      color: whiteSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: -50,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: const BoxDecoration(
                      color: whiteSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const Positioned(
                  top: 86,
                  right: 26,
                  child: Icon(Icons.pets, size: 54, color: whiteSoft),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    22,
                    topInset + 14,
                    22,
                    statsOverlap + 26,
                  ),
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Profile',
                          style: TextStyle(
                            color: textDark,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      buildAvatar(),
                      const SizedBox(height: 14),
                      Text(
                        employeeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        employeeEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: brown, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Grooming Staff',
                              style: TextStyle(
                                color: darkOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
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

        Positioned(
          left: 20,
          right: 20,
          bottom: -statsOverlap,
          child: buildStatsCard(),
        ),
      ],
    );
  }

  Widget buildAvatar() {
    return SizedBox(
      width: 104,
      height: 104,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ClipOval(
              child: Container(
                color: peach,
                child: employeeImage.isNotEmpty
                    ? Image.network(
                        employeeImage,
                        fit: BoxFit.cover,
                        width: 96,
                        height: 96,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person_outline,
                          size: 48,
                          color: darkOrange,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline,
                        size: 48,
                        color: darkOrange,
                      ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 2,
            child: Semantics(
              button: true,
              label: 'Edit Profile',
              child: GestureDetector(
                onTap: openEditProfile,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: textDark,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatsCard() {
    return Container(
      height: statsCardHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: shadowColor,
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: statItem(
              isLoading ? '-' : totalCompleted.toString(),
              'Completed',
            ),
          ),
          statDivider(),
          Expanded(
            child: statItem(
              isLoading ? '-' : completedThisMonth.toString(),
              'This Month',
            ),
          ),
          statDivider(),
          Expanded(
            child: statItem(
              isLoading ? '-' : completedToday.toString(),
              'Today',
            ),
          ),
        ],
      ),
    );
  }

  Widget statDivider() {
    return Container(width: 1, height: 44, color: line);
  }

  Widget statItem(String value, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: textDark,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: brown,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, statsOverlap + 26, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Work Information'),
          const SizedBox(height: 10),
          sectionCard([
            infoRow(Icons.mail_outline, 'Email', employeeEmail),
            infoRow(Icons.work_outline, 'Position', 'Grooming Staff'),
            infoRow(
              Icons.edit_note,
              'Bio',
              employeeBio.isEmpty ? '-' : employeeBio,
            ),
          ]),
          const SizedBox(height: 26),
          sectionTitle('Account'),
          const SizedBox(height: 10),
          sectionCard([
            actionRow(
              Icons.person_outline,
              'Edit Profile',
              onTap: openEditProfile,
            ),
            actionRow(
              Icons.lock_outline,
              'Change Password',
              onTap: () => showComingSoon('Change Password'),
            ),
            actionRow(
              Icons.info_outline,
              'About Petopia',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Petopia',
                applicationVersion: '1.0.0',
                children: const [
                  Text('Petopia is a pet shop and grooming application.'),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Logout',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB42318),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFE9B8B2), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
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
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        title,
        style: const TextStyle(
          color: textDark,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget sectionCard(List<Widget> rows) {
    final children = <Widget>[];
    for (int i = 0; i < rows.length; i++) {
      if (i > 0) {
        children.add(const Divider(
          height: 1,
          thickness: 1,
          color: line,
          indent: 68,
        ));
      }
      children.add(rows[i]);
    }

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: line),
      ),
      child: Column(children: children),
    );
  }

  Widget iconTile(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: peach,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: darkOrange, size: 21),
    );
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          iconTile(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: mutedText, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: textDark,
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

  Widget actionRow(
    IconData icon,
    String title, {
    required VoidCallback onTap,
    String? subtitle,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: trailing is Switch ? 8 : 13,
        ),
        child: Row(
          children: [
            iconTile(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: mutedText, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: mutedText,
                  size: 24,
                ),
          ],
        ),
      ),
    );
  }
}
