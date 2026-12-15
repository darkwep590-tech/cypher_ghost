import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/store.dart';
import '../services/secure_screen.dart';
import '../widgets/credits.dart';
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
    _boot();
  }

  Future<void> _boot() async {
    await Store.I.init();
    await SecureScreen.set(true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: C.card,
                border: Border.all(color: C.neon, width: 2),
                boxShadow: [
                  BoxShadow(color: C.neon.withOpacity(0.35), blurRadius: 24, spreadRadius: 2),
                ],
              ),
              child: const Icon(Icons.shield_outlined, color: C.neon, size: 44),
            ),
            const SizedBox(height: 20),
            Text('CYPHER & GHOST', style: mono(size: 20, spacing: 3)),
            const SizedBox(height: 6),
            Text('علم التشفير والأمن السيبراني', style: mono(size: 12, color: C.muted)),
            const SizedBox(height: 30),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2, color: C.neon),
            ),
            const SizedBox(height: 30),
            const CreditsText(),
          ],
        ),
      ),
    );
  }
}
