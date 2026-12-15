import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/store.dart';
import '../services/secure_screen.dart';
import '../widgets/credits.dart';
import '../widgets/contact_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _secure = true;

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final light = store.lightReading;
        final fg = light ? const Color(0xFF1A1A1A) : C.text;
        final sub = light ? Colors.black54 : C.muted;
        return Scaffold(
          appBar: AppBar(title: const Text('الإعدادات')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: light ? Colors.white : C.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                ),
                child: SwitchListTile(
                  title: Text('وضع القراءة النهاري', style: TextStyle(color: fg, fontSize: 14)),
                  subtitle: Text('خلفية فاتحة للقراءة الطويلة', style: TextStyle(color: sub, fontSize: 11)),
                  value: light,
                  activeColor: C.neon,
                  onChanged: (v) => store.setLightReading(v),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: light ? Colors.white : C.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                ),
                child: SwitchListTile(
                  title: Text('حماية الشاشة من اللقطات', style: TextStyle(color: fg, fontSize: 14)),
                  subtitle: Text('منع أخذ سكرين شوت داخل التطبيق', style: TextStyle(color: sub, fontSize: 11)),
                  value: _secure,
                  activeColor: C.neon,
                  onChanged: (v) async {
                    setState(() => _secure = v);
                    await SecureScreen.set(v);
                  },
                ),
              ),
              const SizedBox(height: 16),
              ContactCard(light: light),
              const SizedBox(height: 10),
              CreditsText(light: light),
            ],
          ),
        );
      },
    );
  }
}
