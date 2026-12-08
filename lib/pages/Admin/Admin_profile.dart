import 'package:fe/pages/updateprofile.dart';
import 'package:flutter/material.dart';
import '../../services/api.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color darkOrange = Color(0xFF9E4E27);
  static const Color brown = Color(0xFF754326);
  static const Color peach = Color(0xFFFFE1CC);
  static const Color softOrange = Color(0xFFFFF0E5);
  static const Color pageBg = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFF0E3D8);
  static const Color mutedText = Color(0xFF9A8576);
  static const Color shadowColor = Color(0x1A754326);

  String username = 'Administrator';
  String email = 'admin@petopia.com';
  String profileImage = '';
  String bio = '';

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAdminProfile();
  }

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
        bio = data['bio']?.toString() ?? '';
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

  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          user: {
            'username': username,
            'email': email,
            'image': profileImage,
            'bio': bio,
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

  void showComingSoon(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title feature is coming soon.'),
        backgroundColor: brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget buildProfileImage() {
    if (profileImage.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          profileImage,
          width: 92,
          height: 92,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return buildDefaultAvatar();
          },
        ),
      );
    }

    return buildDefaultAvatar();
  }

  Widget buildDefaultAvatar() {
    return Container(
      width: 92,
      height: 92,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: peach,
        shape: BoxShape.circle,
      ),
      child: Text(
        username.isNotEmpty ? username[0].toUpperCase() : 'A',
        style: const TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: darkOrange,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: RefreshIndicator(
        color: orange,
        onRefresh: loadAdminProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionTitle('Account Details'),
                    const SizedBox(height: 12),
                    menuCard([
                      infoItem(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: email.isEmpty ? '-' : email,
                      ),
                      infoItem(
                        icon: Icons.verified_user_outlined,
                        label: 'Role',
                        value: 'Administrator',
                      ),
                      infoItem(
                        icon: Icons.edit_note_rounded,
                        label: 'Bio',
                        value: bio.isEmpty ? '-' : bio,
                        isLast: true,
                      ),
                    ]),
                    const SizedBox(height: 28),
                    sectionTitle('Account Settings'),
                    const SizedBox(height: 12),
                    menuCard([
                      menuItem(
                        icon: Icons.lock_outline,
                        title: 'Change Password',
                        subtitle: 'Update your account password',
                        onTap: () => showComingSoon('Change Password'),
                      ),
                      menuItem(
                        icon: Icons.shield_outlined,
                        title: 'Privacy & Security',
                        subtitle: 'Manage your account security',
                        onTap: () => showComingSoon('Privacy & Security'),
                        isLast: true,
                      ),
                    ]),
                    const SizedBox(height: 28),
                    sectionTitle('Support & Information'),
                    const SizedBox(height: 12),
                    menuCard([
                      menuItem(
                        icon: Icons.pets_outlined,
                        title: 'About Petopia',
                        subtitle: 'Learn more about Petopia',
                        onTap: () => showComingSoon('About Petopia'),
                      ),
                      menuItem(
                        icon: Icons.help_outline,
                        title: 'Help Center',
                        subtitle: 'Get help and support',
                        onTap: () => showComingSoon('Help Center'),
                      ),
                      menuItem(
                        icon: Icons.description_outlined,
                        title: 'Terms & Conditions',
                        subtitle: 'Read our terms and conditions',
                        onTap: () => showComingSoon('Terms & Conditions'),
                        isLast: true,
                      ),
                    ]),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: logout,
                        icon: const Icon(Icons.logout_rounded, size: 20),
                        label: const Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red.shade600,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: Colors.red.shade200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    final double topInset = MediaQuery.of(context).padding.top;
    final double coverHeight = topInset + 128;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: coverHeight + 50,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: coverHeight,
                child: buildCover(),
              ),
              Positioned(
                left: 20,
                bottom: 0,
                child: buildAvatar(),
              ),
              Positioned(
                right: 20,
                bottom: 6,
                child: buildEditButton(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 28,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: orange,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: brown,
                            letterSpacing: -0.4,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: mutedText),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: peach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 6),
                    Text(
                      'Administrator',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: darkOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildCover() {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        gradient: LinearGradient(
          colors: [Color(0xFFFFB27A), orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 22,
            top: MediaQuery.of(context).padding.top + 14,
            child: Transform.rotate(
              angle: 0.35,
              child: const Icon(
                Icons.pets,
                size: 66,
                color: Color(0x40FFFFFF),
              ),
            ),
          ),
          Positioned(
            right: 96,
            bottom: 14,
            child: Transform.rotate(
              angle: -0.3,
              child: const Icon(
                Icons.pets,
                size: 32,
                color: Color(0x33FFFFFF),
              ),
            ),
          ),
          Positioned(
            left: 118,
            top: MediaQuery.of(context).padding.top + 24,
            child: Transform.rotate(
              angle: 0.2,
              child: const Icon(
                Icons.pets,
                size: 24,
                color: Color(0x2EFFFFFF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAvatar() {
    return GestureDetector(
      onTap: openEditProfile,
      child: SizedBox(
        width: 100,
        height: 100,
        child: Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: buildProfileImage(),
            ),
            Positioned(
              right: 0,
              bottom: 2,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEditButton() {
    return Material(
      color: softOrange,
      shape: const StadiumBorder(
        side: BorderSide(color: Color(0xFFF5D3BC)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: openEditProfile,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.edit_outlined, size: 15, color: darkOrange),
              SizedBox(width: 6),
              Text(
                'Edit profile',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: darkOrange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: orange,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: brown,
          ),
        ),
      ],
    );
  }

  Widget menuCard(List<Widget> children) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: border),
      ),
      child: Column(children: children),
    );
  }

  Widget iconCircle(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        color: softOrange,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: orange, size: 21),
    );
  }

  Widget rowDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 73),
      child: Divider(height: 1, color: border),
    );
  }

  Widget infoItem({
    required IconData icon,
    required String label,
    required String value,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              iconCircle(icon),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: mutedText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: brown,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast) rowDivider(),
      ],
    );
  }

  Widget menuItem({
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                iconCircle(icon),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: brown,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: mutedText,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        if (!isLast) rowDivider(),
      ],
    );
  }
}
