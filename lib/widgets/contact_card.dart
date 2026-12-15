import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

const String kTelegramUser = 'https://t.me/Ciipherrrr';
const String kTelegramChannel = 'https://t.me/shakwkwh';

Future<void> openExternal(BuildContext context, String url) async {
  try {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط')));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط')));
    }
  }
}

class ContactCard extends StatelessWidget {
  final bool light;
  const ContactCard({super.key, this.light = false});

  @override
  Widget build(BuildContext context) {
    final fg = light ? const Color(0xFF1A1A1A) : C.text;
    final sub = light ? Colors.black54 : C.muted;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: light ? Colors.white : C.card2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.neon.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.alternate_email, size: 16, color: C.neon),
              const SizedBox(width: 6),
              Text('تواصل مع Cypher & Ghost', style: TextStyle(color: fg, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text('للأسئلة والملاحظات ومتابعة المحتوى:', style: TextStyle(color: sub, fontSize: 12)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openExternal(context, kTelegramUser),
                  icon: const Icon(Icons.send, size: 16),
                  label: const Text('حساب تيليجرام', style: TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.neon,
                    side: BorderSide(color: C.neon.withOpacity(0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openExternal(context, kTelegramChannel),
                  icon: const Icon(Icons.public, size: 16),
                  label: const Text('القناة', style: TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.neon,
                    side: BorderSide(color: C.neon.withOpacity(0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
