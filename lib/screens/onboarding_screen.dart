import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';
import '../widgets/mood_style.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color _primaryPurple = Color(0xFF4F3CC9);
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingSlideData> _slides = const [
    _OnboardingSlideData(
      title: 'Kenali Setiap\nPerasaanmu',
      subtitle:
          'Setiap mood yang kamu rasakan itu berharga.\nCatat, pahami, dan rayakan perjalanan\nemosimu.',
    ),
    _OnboardingSlideData(
      title: 'Catat Mood dalam\nHitungan Detik',
      subtitle:
          'Pilih mood, tambahkan catatan singkat, dan\nselesai. Secepat itu untuk mengenal dirimu lebih\nbaik.',
    ),
    _OnboardingSlideData(
      title: 'Temukan Pola\n& Pemicunya',
      subtitle:
          'Lihat tren emosimu dari waktu ke waktu dan\npahami apa yang memengaruhi harimu.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  void _onNextPressed() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Align(
                alignment: Alignment.centerRight,
                child: isLastPage
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: _completeOnboarding,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black54,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                        ),
                        child: const Text(
                          'Lewati',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Column(
                    children: [
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 310,
                        width: double.infinity,
                        child: _buildIllustration(index),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          children: [
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: Colors.black54,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (index) {
                final isActive = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isActive
                        ? _primaryPurple
                        : const Color(0xFFD8DCE3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _onNextPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isLastPage ? 'Mulai Sekarang' : 'Lanjut',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration(int index) {
    switch (index) {
      case 0:
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              left: -35,
              top: 10,
              child: _CircleCharacter(
                size: 165,
                color: MoodStyle.colorFor(MoodType.bersemangat),
                mood: MoodType.bersemangat,
              ),
            ),
            Positioned(
              right: -30,
              bottom: 5,
              child: _CircleCharacter(
                size: 175,
                color: MoodStyle.colorFor(MoodType.tenang),
                mood: MoodType.tenang,
              ),
            ),
            _SquareCharacter(
              size: 112,
              mood: MoodType.senang,
              elevation: 8,
            ),
          ],
        );
      case 1:
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -45,
              top: 0,
              child: Container(
                width: 175,
                height: 175,
                decoration: BoxDecoration(
                  color: MoodStyle.colorFor(MoodType.senang),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: -45,
              bottom: 10,
              child: Container(
                width: 165,
                height: 165,
                decoration: BoxDecoration(
                  color: MoodStyle.colorFor(MoodType.sedih),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 72,
              top: 48,
              child: Transform.rotate(
                angle: -0.1,
                child: const _SquareCharacter(
                  size: 74,
                  mood: MoodType.tenang,
                ),
              ),
            ),
            Positioned(
              right: 76,
              top: 32,
              child: Transform.rotate(
                angle: 0.12,
                child: const _SquareCharacter(
                  size: 76,
                  mood: MoodType.senang,
                ),
              ),
            ),
            Positioned(
              left: 78,
              bottom: 54,
              child: Transform.rotate(
                angle: -0.08,
                child: const _SquareCharacter(
                  size: 76,
                  mood: MoodType.sedih,
                ),
              ),
            ),
            Positioned(
              right: 76,
              bottom: 62,
              child: Transform.rotate(
                angle: 0.08,
                child: const _SquareCharacter(
                  size: 74,
                  mood: MoodType.bersemangat,
                ),
              ),
            ),
          ],
        );
      default:
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              left: -55,
              top: 30,
              child: Container(
                width: 175,
                height: 175,
                decoration: BoxDecoration(
                  color: MoodStyle.colorFor(MoodType.cemas).withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: -45,
              bottom: 15,
              child: Container(
                width: 165,
                height: 165,
                decoration: BoxDecoration(
                  color: MoodStyle.colorFor(MoodType.marah),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const Positioned(
              left: 66,
              top: 28,
              child: _SquareCharacter(size: 64, mood: MoodType.senang),
            ),
            const Positioned(
              top: 16,
              child: _SquareCharacter(size: 64, mood: MoodType.sedih),
            ),
            const Positioned(
              right: 66,
              top: 30,
              child: _SquareCharacter(size: 64, mood: MoodType.marah),
            ),
            const Positioned(
              left: 68,
              top: 118,
              child: _SquareCharacter(size: 64, mood: MoodType.tenang),
            ),
            const Positioned(
              top: 128,
              child: _SquareCharacter(size: 64, mood: MoodType.cemas),
            ),
            const Positioned(
              top: 212,
              child: _SquareCharacter(size: 64, mood: MoodType.bersemangat),
            ),
          ],
        );
    }
  }
}

class _OnboardingSlideData {
  final String title;
  final String subtitle;

  const _OnboardingSlideData({
    required this.title,
    required this.subtitle,
  });
}

class _SquareCharacter extends StatelessWidget {
  final double size;
  final MoodType mood;
  final double elevation;

  const _SquareCharacter({
    required this.size,
    required this.mood,
    this.elevation = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MoodStyle.colorFor(mood),
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: elevation * 2,
            offset: Offset(0, elevation),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _MoodFacePainter(mood),
      ),
    );
  }
}

class _CircleCharacter extends StatelessWidget {
  final double size;
  final Color color;
  final MoodType mood;

  const _CircleCharacter({
    required this.size,
    required this.color,
    required this.mood,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: CustomPaint(
        painter: _MoodFacePainter(mood),
      ),
    );
  }
}

class _MoodFacePainter extends CustomPainter {
  final MoodType mood;

  const _MoodFacePainter(this.mood);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = const Color(0xFF1F2328)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = const Color(0xFF1F2328)
      ..style = PaintingStyle.fill;

    final eyeRadius = w * 0.04;
    final leftEye = Offset(w * 0.35, h * 0.43);
    final rightEye = Offset(w * 0.65, h * 0.43);

    switch (mood) {
      case MoodType.senang:
        canvas.drawCircle(leftEye, eyeRadius, fillPaint);
        canvas.drawCircle(rightEye, eyeRadius, fillPaint);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.54),
            width: w * 0.28,
            height: h * 0.22,
          ),
          0.15,
          math.pi - 0.3,
          false,
          strokePaint,
        );
        break;

      case MoodType.sedih:
        canvas.drawCircle(leftEye, eyeRadius, fillPaint);
        canvas.drawCircle(rightEye, eyeRadius, fillPaint);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.68),
            width: w * 0.26,
            height: h * 0.18,
          ),
          math.pi + 0.2,
          math.pi - 0.4,
          false,
          strokePaint,
        );
        final tearPaint = Paint()
          ..color = const Color(0xFFB3E5FC)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(w * 0.72, h * 0.54), w * 0.035, tearPaint);
        break;

      case MoodType.marah:
        canvas.drawLine(
          Offset(w * 0.26, h * 0.32),
          Offset(w * 0.41, h * 0.38),
          strokePaint,
        );
        canvas.drawLine(
          Offset(w * 0.74, h * 0.32),
          Offset(w * 0.59, h * 0.38),
          strokePaint,
        );
        canvas.drawCircle(leftEye, eyeRadius, fillPaint);
        canvas.drawCircle(rightEye, eyeRadius, fillPaint);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.67),
            width: w * 0.26,
            height: h * 0.16,
          ),
          math.pi + 0.2,
          math.pi - 0.4,
          false,
          strokePaint,
        );
        break;

      case MoodType.tenang:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.35, h * 0.44),
            width: w * 0.14,
            height: h * 0.10,
          ),
          0.1,
          math.pi - 0.2,
          false,
          strokePaint,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.65, h * 0.44),
            width: w * 0.14,
            height: h * 0.10,
          ),
          0.1,
          math.pi - 0.2,
          false,
          strokePaint,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.56),
            width: w * 0.22,
            height: h * 0.16,
          ),
          0.2,
          math.pi - 0.4,
          false,
          strokePaint,
        );
        break;

      case MoodType.cemas:
        canvas.drawLine(
          Offset(w * 0.26, h * 0.37),
          Offset(w * 0.41, h * 0.32),
          strokePaint,
        );
        canvas.drawLine(
          Offset(w * 0.74, h * 0.37),
          Offset(w * 0.59, h * 0.32),
          strokePaint,
        );
        canvas.drawCircle(leftEye, eyeRadius, fillPaint);
        canvas.drawCircle(rightEye, eyeRadius, fillPaint);
        final wavePath = Path()
          ..moveTo(w * 0.36, h * 0.62)
          ..quadraticBezierTo(w * 0.43, h * 0.57, w * 0.50, h * 0.62)
          ..quadraticBezierTo(w * 0.57, h * 0.67, w * 0.64, h * 0.62);
        canvas.drawPath(wavePath, strokePaint);
        break;

      case MoodType.bersemangat:
        canvas.drawCircle(leftEye, eyeRadius, fillPaint);
        canvas.drawCircle(rightEye, eyeRadius, fillPaint);
        canvas.drawCircle(Offset(w * 0.5, h * 0.60), w * 0.065, fillPaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MoodFacePainter oldDelegate) {
    return oldDelegate.mood != mood;
  }
}