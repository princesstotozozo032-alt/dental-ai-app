import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

enum AppScreen { home, upload, loading, result }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dental AI Analyzer',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: Colors.white,
          ),
          headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.white70,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Colors.white70,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Colors.white60,
          ),
        ),
      ),
      home: const DentalAIApp(),
    );
  }
}

class DentalAIApp extends StatefulWidget {
  const DentalAIApp({super.key});

  @override
  State<DentalAIApp> createState() => _DentalAIAppState();
}

class _DentalAIAppState extends State<DentalAIApp> {
  AppScreen _screen = AppScreen.home;
  bool _imageSelected = false;

  void _goToUpload() {
    setState(() {
      _screen = AppScreen.upload;
      _imageSelected = false;
    });
  }

  void _selectImage() {
    setState(() {
      _imageSelected = true;
    });
  }

  void _startAnalysis() {
    setState(() {
      _screen = AppScreen.loading;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _screen = AppScreen.result;
      });
    });
  }

  void _tryAgain() {
    setState(() {
      _screen = AppScreen.upload;
      _imageSelected = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundCanvas(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                child: _buildCurrentScreen(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen(BuildContext context) {
    switch (_screen) {
      case AppScreen.home:
        return HomeScreen(onStart: _goToUpload);
      case AppScreen.upload:
        return UploadScreen(
          imageSelected: _imageSelected,
          onCameraTap: _selectImage,
          onGalleryTap: _selectImage,
          onAnalyzeTap: _startAnalysis,
        );
      case AppScreen.loading:
        return const LoadingScreen();
      case AppScreen.result:
        return ResultScreen(onTryAgain: _tryAgain);
    }
  }
}

class BackgroundCanvas extends StatelessWidget {
  const BackgroundCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF101F3C), Color(0xFF0F254F), Color(0xFF04121F)],
            ),
          ),
        ),
        Positioned(
          left: -80,
          top: -60,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.cyan.withOpacity(0.28), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          right: -60,
          top: 100,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.purple.withOpacity(0.22), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          left: 30,
          bottom: -40,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.blue.withOpacity(0.16), Colors.transparent],
              ),
            ),
          ),
        ),
        const Positioned(
          right: 20,
          bottom: 100,
          child: FloatingOrbit(),
        ),
      ],
    );
  }
}

class FloatingOrbit extends StatefulWidget {
  const FloatingOrbit({super.key});

  @override
  State<FloatingOrbit> createState() => _FloatingOrbitState();
}

class _FloatingOrbitState extends State<FloatingOrbit> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (int i = 0; i < 3; i++)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final value = (_controller.value + i / 3) % 1;
                  return Transform.rotate(
                    angle: value * 6.28,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 8 + i * 4,
                        height: 8 + i * 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.cyan.withOpacity(0.24),
                              blurRadius: 20,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.18),
              border: Border.all(color: Colors.cyan.withOpacity(0.45), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyan.withOpacity(0.2),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onStart;

  const HomeScreen({required this.onStart, super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('home'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          const AppHeader(
            title: 'Dental AI Analyzer',
            subtitle: 'Smart dental care recommendations built for modern practices.',
          ),
          const SizedBox(height: 28),
          Row(
            children: const [
              Expanded(child: StatsCard(label: 'Accuracy', value: '98.6%')),
              SizedBox(width: 14),
              Expanded(child: StatsCard(label: 'Secure', value: 'HIPAA-ready')),
            ],
          ),
          const SizedBox(height: 20),
          const GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconSection(),
                SizedBox(height: 18),
                Text(
                  'Upload a clear photo of your teeth and receive an instant AI-driven dental review. Designed for premium care teams and startup health workflows.',
                  style: TextStyle(fontSize: 16, height: 1.7, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlowingButton(label: 'Start Analysis', onTap: onStart),
          const SizedBox(height: 24),
          const InfoChips(),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class UploadScreen extends StatelessWidget {
  final bool imageSelected;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final VoidCallback onAnalyzeTap;

  const UploadScreen({
    required this.imageSelected,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.onAnalyzeTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('upload'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          const AppHeader(
            title: 'Upload your dental photo',
            subtitle: 'A premium upload experience with AI-ready insights.',
          ),
          const SizedBox(height: 24),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(title: 'Choose image source'),
                const SizedBox(height: 8),
                const Text(
                  'Use your camera or gallery to capture a diagnostic-quality smile.',
                  style: TextStyle(fontSize: 15, height: 1.6, color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SmallActionButton(
                        label: 'Camera',
                        icon: Icons.camera_alt_rounded,
                        onTap: onCameraTap,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SmallActionButton(
                        label: 'Gallery',
                        icon: Icons.photo_library_rounded,
                        onTap: onGalleryTap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(title: 'Selected image preview'),
                const SizedBox(height: 8),
                const Text(
                  'Preview the capture before analysis. Your upload remains private and secure.',
                  style: TextStyle(fontSize: 15, height: 1.6, color: Colors.white70),
                ),
                const SizedBox(height: 18),
                DashedGlowBorder(
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: Colors.white.withOpacity(0.05),
                      ),
                      child: Center(
                        child: imageSelected
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.image, size: 54, color: Color(0xFF70F4FF)),
                                  SizedBox(height: 14),
                                  Text(
                                    'Image ready for analysis',
                                    style: TextStyle(fontSize: 16, color: Colors.white),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.add_a_photo_rounded, size: 54, color: Color(0xFFB8D7FF)),
                                  SizedBox(height: 14),
                                  Text(
                                    'Tap camera or gallery to upload',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 16, color: Colors.white70),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlowingButton(
            label: 'Analyze Image',
            onTap: imageSelected ? onAnalyzeTap : null,
            disabled: !imageSelected,
          ),
          const SizedBox(height: 28),
          const GlassPanel(
            child: InfoBadge(
              title: 'AI dental assistant',
              message: 'Instantly detects enamel wear, gum health, and alignment patterns.',
              icon: Icons.medical_services,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('loading'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          PulsingOrb(),
          SizedBox(height: 28),
          Text(
            'Analyzing your dental image...',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 12),
          Text(
            'Advanced clinical insights are being prepared for you.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final VoidCallback onTryAgain;

  const ResultScreen({required this.onTryAgain, super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('result'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          const AppHeader(
            title: 'Result overview',
            subtitle: 'Actionable findings from your dental scan.',
          ),
          const SizedBox(height: 24),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SectionTitle(title: 'Dental Analysis Summary'),
                SizedBox(height: 12),
                Text(
                  '• Mild enamel wear detected on the upper front teeth.\n'
                  '• Early signs of gingival inflammation around the lower molars.\n'
                  '• Good alignment overall, with a recommendation for regular cleaning and monitoring.',
                  style: TextStyle(fontSize: 16, height: 1.75, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SectionTitle(title: 'Next step'),
                SizedBox(height: 12),
                Text(
                  'If you have concerns, consult your dentist for a thorough checkup. Continue good oral hygiene and consider follow-up imaging if symptoms persist.',
                  style: TextStyle(fontSize: 16, height: 1.75, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          GlowingButton(label: 'Try Another Photo', onTap: onTryAgain),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AppHeader({required this.title, required this.subtitle, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 10),
        Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}

class StatsCard extends StatelessWidget {
  final String label;
  final String value;

  const StatsCard({required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.cyanAccent)),
          const SizedBox(height: 10),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24, color: Colors.white)),
        ],
      ),
    );
  }
}

class InfoChips extends StatelessWidget {
  const InfoChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        BadgeChip(label: 'AI-driven diagnostics', icon: Icons.smart_toy),
        BadgeChip(label: 'Modern health UX', icon: Icons.health_and_safety),
        BadgeChip(label: 'Data-safe workflow', icon: Icons.shield),
      ],
    );
  }
}

class BadgeChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const BadgeChip({required this.label, required this.icon, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.cyanAccent),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}

class IconSection extends StatelessWidget {
  const IconSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 88,
          width: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF3DD5FF), Color(0xFF7856FF)]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.cyan.withOpacity(0.24), blurRadius: 22, offset: const Offset(0, 12)),
            ],
          ),
          child: const Icon(Icons.medical_services, color: Colors.white, size: 42),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Clinical quality diagnostics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              SizedBox(height: 8),
              Text('Futuristic AI support for dental teams and patient-first care.', style: TextStyle(fontSize: 15, color: Colors.white70, height: 1.6)),
            ],
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white));
  }
}

class SmallActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const SmallActionButton({required this.label, required this.icon, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.cyanAccent),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class InfoBadge extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const InfoBadge({required this.title, required this.message, required this.icon, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.cyanAccent.withOpacity(0.16),
            ),
            child: Icon(icon, color: Colors.cyanAccent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 6),
                Text(message, style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassPanel({required this.child, this.padding = const EdgeInsets.all(20), super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.24),
                blurRadius: 32,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class GlowingButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool disabled;

  const GlowingButton({required this.label, required this.onTap, this.disabled = false, super.key});

  @override
  State<GlowingButton> createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<GlowingButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null && !widget.disabled;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow = 0.25 + (_controller.value * 0.2);
        return Opacity(
          opacity: enabled ? 1 : 0.6,
          child: GestureDetector(
            onTap: enabled ? widget.onTap : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: enabled
                    ? LinearGradient(
                        colors: [Color(0xFF68E2FF), Color(0xFF7D5CFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [Colors.white12, Colors.white10],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color: const Color(0xFF68E2FF).withOpacity(glow),
                          blurRadius: 28,
                          spreadRadius: 1,
                          offset: const Offset(0, 12),
                        ),
                        BoxShadow(
                          color: const Color(0xFF7D5CFF).withOpacity(glow * 0.7),
                          blurRadius: 50,
                          spreadRadius: 4,
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 12),
                        ),
                      ],
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class DashedGlowBorder extends StatelessWidget {
  final Widget child;

  const DashedGlowBorder({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyan.withOpacity(0.18),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
        CustomPaint(
          painter: _DashedBorderPainter(color: Colors.cyanAccent.withOpacity(0.85)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;

  _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 10.0;
    const dashSpace = 8.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    void addDashedLine(Offset p1, Offset p2) {
      final totalLength = (p2 - p1).distance;
      final dashCount = (totalLength / (dashWidth + dashSpace)).floor();
      final direction = (p2 - p1) / totalLength;
      for (int i = 0; i < dashCount; i++) {
        final start = p1 + direction * (i * (dashWidth + dashSpace));
        final end = start + direction * dashWidth;
        path.moveTo(start.dx, start.dy);
        path.lineTo(end.dx, end.dy);
      }
    }

    const radius = 24.0;
    final topLeft = Offset(radius, 0);
    final topRight = Offset(size.width - radius, 0);
    final bottomRight = Offset(size.width, size.height - radius);
    final bottomLeft = Offset(radius, size.height);

    addDashedLine(topLeft, topRight);
    addDashedLine(topRight, bottomRight);
    addDashedLine(bottomRight, bottomLeft);
    addDashedLine(bottomLeft, Offset(0, radius));
    addDashedLine(Offset(0, radius), topLeft);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PulsingOrb extends StatefulWidget {
  const PulsingOrb({super.key});

  @override
  State<PulsingOrb> createState() => _PulsingOrbState();
}

class _PulsingOrbState extends State<PulsingOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow = 0.6 + (_controller.value * 0.4);
        return Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Colors.cyan.withOpacity(0.3 * glow), Colors.transparent],
              stops: const [0.1, 1],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.25 * glow),
                blurRadius: 40,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.15),
                border: Border.all(color: Colors.cyanAccent.withOpacity(0.8), width: 2),
              ),
              child: const Icon(Icons.auto_fix_high_rounded, color: Colors.cyanAccent, size: 36),
            ),
          ),
        );
      },
    );
  }
}
