import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/store.dart';
import '../services/secure_screen.dart';
import '../widgets/credits.dart';
import '../widgets/darkweb_bg.dart';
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
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(child: DarkWebBg()),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xAA000000), Color(0x66000000), Color(0xCC000000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 98,
                  height: 98,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0A0E1A),
                    border: Border.all(color: const Color(0xFFFF2A4D), width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x55FF2A4D), blurRadius: 30, spreadRadius: 3)],
                  ),
                  child: const Icon(Icons.lock_outline, color: Color(0xFF00E5A0), size: 48),
                ),
                const SizedBox(height: 18),
                Text('CYPHER & GHOST', style: mono(size: 22, color: C.text, spacing: 3)),
                const SizedBox(height: 6),
                Text('علم التشفير والأمن السيبراني', style: mono(size: 12, color: C.muted)),
                const SizedBox(height: 26),
                const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFFF2A4D))),
                const SizedBox(height: 12),
                Text('جاري التحميل... يرجى الانتظار', style: TextStyle(color: C.text.withOpacity(.85), fontSize: 13)),
                const SizedBox(height: 24),
                Text('تم تصميم هذا التطبيق بواسطة Cypher&Ghost', style: TextStyle(color: C.muted, fontSize: 11)),
                const SizedBox(height: 8),
                const CreditsText(compact: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
