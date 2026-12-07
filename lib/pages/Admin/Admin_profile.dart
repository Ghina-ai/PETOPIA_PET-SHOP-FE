import 'package:fe/pages/updateprofile.dart';
import 'package:flutter/material.dart';
import 'package:fe/pages/adminprofile_admin.dart';
import '../../services/api.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFF0E3D8);

  String username = 'Administrator';
  String email = 'admin@petopia.com';
  String profileImage = '';

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAdminProfile();
  }

  // AMBIL DATA PROFILE ADMIN
  Future<void> loadAdminProfile() async {
    try {
      final response = await ApiServices.get('/users/profile');

      if (response is! Map || response['data'] is! Map) {
        throw Exception('Invalid profile response');
      }

      final data = Map<String, dynamic>.from(response['data']);

      if (!mounted) return;

      setState(() {
        username = data['username']?.toString() ?? 'Administrator';
        email = data['email']?.toString() ?? '';
        profileImage = data['image']?.toString() ?? '';
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // BUKA HALAMAN EDIT PROFILE
  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          user: {
            'username': username,
            'email': email,
            'image': profileImage,
          },
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        isLoading = true;
      });

      await loadAdminProfile();
    }
  }

  // LOGOUT
  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout Account?',
            style: TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from Petopia?',
            style: TextStyle(color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: brown),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await ApiServices.removeToken();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    }
  }

  // MENU YANG BELUM TERSEDIA
  void showComingSoon(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title feature is coming soon.'),
        backgroundColor: brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // PROFILE IMAGE
  Widget buildProfileImage() {
    if (profileImage.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          profileImage,
          width: 90,
          height: 90,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return buildDefaultAvatar();
          },
        ),
      );
    }

    return buildDefaultAvatar();
  }

  // DEFAULT AVATAR
  Widget buildDefaultAvatar() {
    return Container(
      width: 90,
      height: 90,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Text(
        username.isNotEmpty ? username[0].toUpperCase() : 'A',
        style: const TextStyle(
          fontSize: 35,
          fontWeight: FontWeight.bold,
          color: orange,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PAGE TITLE
              const Text(
                'My Profile',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: brown,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Manage your administrator account',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 25),

              // PROFILE HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFDFC9),
                      Color(0xFFF3B98F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    // PROFILE IMAGE + EDIT BUTTON
                    GestureDetector(
                      onTap: openEditProfile,
                      child: Stack(
                        children: [
                          Container(
                            width: 98,
                            height: 98,
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: buildProfileImage(),
                          ),

                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 29,
                              height: 29,
                              decoration: const BoxDecoration(
                                color: brown,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // USERNAME
                    isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: brown,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            username,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: brown,
                            ),
                          ),

                    const SizedBox(height: 5),

                    // EMAIL
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 13),

                    // EDIT PROFILE BUTTON
                    InkWell(
                      onTap: openEditProfile,
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit,
                              size: 12,
                              color: brown,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Edit profile',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: brown,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ACCOUNT SETTINGS
              _sectionTitle('Account Settings'),

              const SizedBox(height: 12),

              _menuCard([
                _menuItem(
                  icon: Icons.lock_outline,
                  title: 'Change Password',
                  subtitle: 'Update your account password',
                  onTap: () => showComingSoon('Change Password'),
                ),
                _menuItem(
                  icon: Icons.notifications_none,
                  title: 'Notifications',
                  subtitle: 'Manage notification preferences',
                  onTap: () => showComingSoon('Notifications'),
                ),
                _menuItem(
                  icon: Icons.shield_outlined,
                  title: 'Privacy & Security',
                  subtitle: 'Manage your account security',
                  onTap: () => showComingSoon('Privacy & Security'),
                  isLast: true,
                ),
              ]),

              const SizedBox(height: 25),

              // SUPPORT
              _sectionTitle('Support & Information'),

              const SizedBox(height: 12),

              _menuCard([
                _menuItem(
                  icon: Icons.pets_outlined,
                  title: 'About Petopia',
                  subtitle: 'Learn more about Petopia',
                  onTap: () => showComingSoon('About Petopia'),
                ),
                _menuItem(
                  icon: Icons.help_outline,
                  title: 'Help Center',
                  subtitle: 'Get help and support',
                  onTap: () => showComingSoon('Help Center'),
                ),
                _menuItem(
                  icon: Icons.description_outlined,
                  title: 'Terms & Conditions',
                  subtitle: 'Read our terms and conditions',
                  onTap: () => showComingSoon('Terms & Conditions'),
                  isLast: true,
                ),
              ]),

              const SizedBox(height: 25),

              // LOGOUT BUTTON
              SizedBox(
                width: double.infinity,
                height: 53,
                child: OutlinedButton(
                  onPressed: logout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(
                      color: Colors.red.shade200,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, size: 19),
                      SizedBox(width: 9),
                      Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  'PETOPIA • ADMIN PANEL',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1,
                    color: Colors.black38,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: brown,
      ),
    );
  }

  // MENU CARD
  Widget _menuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Column(children: children),
    );
  }

  // MENU ITEM
  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 14,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: orange,
                    size: 21,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: brown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.chevron_right,
                  color: Colors.black38,
                  size: 22,
                ),
              ],
            ),
          ),
        ),

        if (!isLast)
          const Padding(
            padding: EdgeInsets.only(left: 68),
            child: Divider(
              height: 1,
              color: border,
            ),
          ),
      ],
    );
  }
}
