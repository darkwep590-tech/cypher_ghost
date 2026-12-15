import 'package:flutter/material.dart';
import '../theme.dart';

const String kCredit = '░▒▓█  𝗖𝗶𝗽𝗵𝗲𝗿 & 𝗚𝗵𝗼𝘀𝘁  █▓▒░\n'
    '𝕮𝖗𝖞𝖕𝖙𝖔𝖌𝖗𝖆𝖕𝖍𝖞 • 𝕾𝖊𝖈𝖚𝖗𝖎𝖙𝖞\n'
    '🖤 @Ciipherrrr\n'
    '━━━━━━━━━━━━━━━━━━━━━━━━━━━';

class CreditsText extends StatelessWidget {
  final bool compact;
  final bool light;

  const CreditsText({super.key, this.compact = false, this.light = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 4 : 10),
        child: Text(
          kCredit,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: compact ? 9 : 10.5,
            height: 1.55,
            color: light ? Colors.black54 : C.muted,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
