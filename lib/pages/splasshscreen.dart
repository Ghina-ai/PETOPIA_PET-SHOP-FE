import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color orange = Color(0xFFF28C52);
  static const Color peach = Color(0xFFFFE1CC);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            // HERO SECTION
            Expanded(
              flex: 6,
              child: ClipPath(
                clipper: WaveClipper(),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFC49D),
                        Color(0xFFFFE8D8),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // APP NAME
                      const Positioned(
                        top: 25,
                        left: 25,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Petopia',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: brown,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Your Pet, Our Priority',
                              style: TextStyle(
                                fontSize: 12,
                                color: brown,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // PAW DECORATION
                      const Positioned(
                        top: 25,
                        right: 30,
                        child: Icon(
                          Icons.pets,
                          size: 55,
                          color: cream,
                        ),
                      ),

                      // MAIN IMAGE
                      Positioned(
                        top: 65,
                        bottom: 30,
                        left: 5,
                        right: 5,
                        child: Image.asset(
                          'assets/splassscreen/Kucing_splasshscreen.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.pets,
                                size: 100,
                                color: orange,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // BOTTOM CONTENT
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 15, 25, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PAGE INDICATOR
                    Row(
                      children: [
                        Container(
                          width: 25,
                          height: 7,
                          decoration: BoxDecoration(
                            color: orange,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: peach,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: peach,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // TITLE
                    const Text(
                      'Smart Pet Care',
                      style: TextStyle(
                        fontSize: 35,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // DESCRIPTION
                    const Text(
                      'All your pet needs, from favorite products '
                      'to grooming services, in one place.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF927966),
                      ),
                    ),

                    const Spacer(),

                    // GET STARTED BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            '/login',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pets,
                              size: 20,
                              color: peach,
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Let's Go",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 19,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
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

// WAVE CLIPPER
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.78);

    path.cubicTo(
      size.width * 0.85,
      size.height * 0.95,
      size.width * 0.75,
      size.height * 0.80,
      size.width * 0.65,
      size.height * 0.88,
    );

    path.cubicTo(
      size.width * 0.48,
      size.height * 1.02,
      size.width * 0.42,
      size.height * 0.78,
      size.width * 0.30,
      size.height * 0.87,
    );

    path.cubicTo(
      size.width * 0.16,
      size.height * 0.98,
      size.width * 0.10,
      size.height * 0.78,
      0,
      size.height * 0.82,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
