import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(milliseconds:
                  MediaQuery.disableAnimationsOf(context) ? 0 : 600),
              curve: Curves.easeOutCubic,
              builder: (_, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 16 * (1 - value)), child: child,
                ),
              ),
              child: const Column(
                children: [
                  PosyanduMark(size: 88),
                  SizedBox(height: 22),
                  Text('PosyanduKu', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800,
                          letterSpacing: -1.2, color: AppTheme.white)),
                  SizedBox(height: 8),
                  Text('Jadwal kegiatan posyandu', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: AppTheme.aqua)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
