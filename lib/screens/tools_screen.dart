import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';
import 'package:crypto/crypto.dart' as crypto;
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});
  static const _tools = [
    ['strength', 'قوة كلمة المرور', 'تحليل الطول والتعقيد والإنتروبيا', Icons.password],
    ['gen', 'مولّد كلمات المرور', 'توليد آمن باستخدام Random.secure', Icons.casino_outlined],
    ['caesar', 'شفرة قيصر', 'تشفير وفك بإزاحة ثابتة', Icons.rotate_left],
    ['vigenere', 'شفرة فيجنير', 'تشفير متعدد الأبجديات بكلمة مفتاحية', Icons.vpn_key_outlined],
    ['b64', 'Base64', 'ترميز وفك ترميز النصوص', Icons.code],
    ['hash', 'الهاش', 'MD5 وSHA-1 وSHA-256', Icons.fingerprint],
    ['aes', 'AES-CBC', 'تشفير وفك بكلمة مرور (AES-256)', Icons.lock_outline],
    ['phish', 'محلل روابط التصيّد', 'فحص هيوريستي للروابط المشبوهة', Icons.link_off],
    ['subnet', 'حاسبة الشبكة', 'حساب Network/Broadcast/Hosts', Icons.lan_outlined],
    ['xor', 'XOR', 'تشفير XOR بسيط بصيغة Hex', Icons.shuffle],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أدوات الأمن السيبراني')),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.92,
        ),
        itemCount: _tools.length,
        itemBuilder: (context, i) {
          final t = _tools[i];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ToolPage(id: t[0] as String, title: t[1] as String))),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: C.neon.withOpacity(.12), borderRadius: BorderRadius.circular(12)),
                    child: Icon(t[3] as IconData, color: C.neon, size: 22),
                  ),
                  const Spacer(),
                  Text(t[1] as String, style: const TextStyle(color: C.text, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(t[2] as String, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.muted, fontSize: 10)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ToolPage extends StatelessWidget {
  final String id;
  final String title;
  const ToolPage({super.key, required this.id, required this.title});
  @override
  Widget build(BuildContext context) {
    Widget w;
    switch (id) {
      case 'strength': w = const _Strength(); break;
      case 'gen': w = const _Gen(); break;
      case 'caesar': w = const _Caesar(); break;
      case 'vigenere': w = const _Vigenere(); break;
      case 'b64': w = const _B64(); break;
      case 'hash': w = const _Hash(); break;
      case 'aes': w = const _Aes(); break;
      case 'phish': w = const _Phish(); break;
      case 'subnet': w = const _Subnet(); break;
      default: w = const _Xor();
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: w),
    );
  }
}

InputDecoration _inp(String hint) => InputDecoration(hintText: hint, filled: true, fillColor: C.card2);
Widget _out(String text) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: C.card2, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
      child: SelectableText(text.isEmpty ? '—' : text, style: mono(size: 12)),
    );
void _copy(BuildContext context, String s) {
  Clipboard.setData(ClipboardData(text: s));
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم النسخ')));
}

class _Strength extends StatefulWidget {
  const _Strength();
  @override
  State<_Strength> createState() => _StrengthState();
}
class _StrengthState extends State<_Strength> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final t = _c.text;
    int score = 0;
    if (t.length >= 8) score++;
    if (t.length >= 12) score++;
    if (t.length >= 16) score++;
    if (RegExp(r'[a-z]').hasMatch(t) && RegExp(r'[A-Z]').hasMatch(t)) score++;
    if (RegExp(r'\d').hasMatch(t)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(t)) score++;
    int charset = 0;
    if (RegExp(r'[a-z]').hasMatch(t)) charset += 26;
    if (RegExp(r'[A-Z]').hasMatch(t)) charset += 26;
    if (RegExp(r'\d').hasMatch(t)) charset += 10;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(t)) charset += 33;
    final entropy = t.isEmpty || charset == 0 ? 0.0 : t.length * (log(charset) / ln2);
    final label = score >= 5 ? 'قوية جداً' : score >= 4 ? 'قوية' : score >= 3 ? 'متوسطة' : 'ضعيفة';
    final color = score >= 4 ? C.neon : score == 3 ? C.purple : C.danger;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(controller: _c, onChanged: (_) => setState(() {}), style: const TextStyle(color: C.text), decoration: _inp('اكتب كلمة المرور للتحليل')),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: score / 6, minHeight: 10, backgroundColor: C.card2, color: color),
        ),
        const SizedBox(height: 8),
        Text('$label • إنتروبيا ≈ ${entropy.toStringAsFixed(1)} بت', style: mono(size: 12, color: color)),
        const SizedBox(height: 10),
        const Text('نصائح: استخدم 14 حرفاً أو أكثر، اخلط الحروف والأرقام والرموز، وتجنّب الكلمات الشائعة أو البيانات الشخصية.', style: TextStyle(color: C.muted, fontSize: 12, height: 1.6)),
      ],
    );
  }
}

class _Gen extends StatefulWidget {
  const _Gen();
  @override
  State<_Gen> createState() => _GenState();
}
class _GenState extends State<_Gen> {
  double _len = 16;
  bool _up = true, _low = true, _dig = true, _sym = true;
  String _res = '';
  void _make() {
    const up = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const low = 'abcdefghijkmnopqrstuvwxyz';
    const dig = '23456789';
    const sym = '!@#\$%^&*()-_=+[]{}';
    String chars = '';
    if (_up) chars += up;
    if (_low) chars += low;
    if (_dig) chars += dig;
    if (_sym) chars += sym;
    if (chars.isEmpty) chars = low;
    final r = Random.secure();
    _res = List.generate(_len.toInt(), (_) => chars[r.nextInt(chars.length)]).join();
  }
  @override
  Widget build(BuildContext context) {
    if (_res.isEmpty) _make();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الطول: ${_len.toInt()}', style: const TextStyle(color: C.text)),
        Slider(value: _len, min: 8, max: 64, divisions: 56, activeColor: C.neon, onChanged: (v) { setState(() => _len = v); _make(); }),
        SwitchListTile(title: const Text('حروف كبيرة', style: TextStyle(color: C.text)), value: _up, activeColor: C.neon, onChanged: (v) { setState(() => _up = v); _make(); }),
        SwitchListTile(title: const Text('حروف صغيرة', style: TextStyle(color: C.text)), value: _low, activeColor: C.neon, onChanged: (v) { setState(() => _low = v); _make(); }),
        SwitchListTile(title: const Text('أرقام', style: TextStyle(color: C.text)), value: _dig, activeColor: C.neon, onChanged: (v) { setState(() => _dig = v); _make(); }),
        SwitchListTile(title: const Text('رموز', style: TextStyle(color: C.text)), value: _sym, activeColor: C.neon, onChanged: (v) { setState(() => _sym = v); _make(); }),
        _out(_res),
        const SizedBox(height: 10),
        Row(children: [
          FilledButton.icon(onPressed: () => setState(_make), icon: const Icon(Icons.refresh), label: const Text('توليد')),
          const SizedBox(width: 10),
          OutlinedButton.icon(onPressed: () => _copy(context, _res), icon: const Icon(Icons.copy), label: const Text('نسخ')),
        ]),
      ],
    );
  }
}

class _Caesar extends StatefulWidget {
  const _Caesar();
  @override
  State<_Caesar> createState() => _CaesarState();
}
class _CaesarState extends State<_Caesar> {
  final _t = TextEditingController();
  final _s = TextEditingController(text: '3');
  String _outText = '';
  String _run(bool enc) {
    final shift = (int.tryParse(_s.text) ?? 3) % 26;
    final k = enc ? shift : 26 - shift;
    final sb = StringBuffer();
    for (final r in _t.text.runes) {
      if (r >= 65 && r <= 90) {
        sb.writeCharCode(65 + (r - 65 + k) % 26);
      } else if (r >= 97 && r <= 122) {
        sb.writeCharCode(97 + (r - 97 + k) % 26);
      } else {
        sb.writeCharCode(r);
      }
    }
    return sb.toString();
  }
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, style: const TextStyle(color: C.text), maxLines: 3, decoration: _inp('النص')),
      const SizedBox(height: 10),
      TextField(controller: _s, keyboardType: TextInputType.number, style: const TextStyle(color: C.text), decoration: _inp('الإزاحة (مثال 3)')),
      const SizedBox(height: 10),
      Row(children: [
        FilledButton(onPressed: () => setState(() => _outText = _run(true)), child: const Text('تشفير')),
        const SizedBox(width: 10),
        OutlinedButton(onPressed: () => setState(() => _outText = _run(false)), child: const Text('فك')),
      ]),
      _out(_outText),
      const SizedBox(height: 8),
      const Text('ملاحظة: تعمل على الحروف الإنجليزية فقط، النصوص العربية تبقى كما هي.', style: TextStyle(color: C.muted, fontSize: 11)),
    ]);
  }
}

class _Vigenere extends StatefulWidget {
  const _Vigenere();
  @override
  State<_Vigenere> createState() => _VigenereState();
}
class _VigenereState extends State<_Vigenere> {
  final _t = TextEditingController();
  final _k = TextEditingController(text: 'KEY');
  String _outText = '';
  String _run(bool enc) {
    final key = _k.text.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    if (key.isEmpty) return 'المفتاح يجب أن يحتوي حروفاً إنجليزية';
    final sb = StringBuffer();
    int j = 0;
    for (final r in _t.text.runes) {
      if (r >= 65 && r <= 90 || r >= 97 && r <= 122) {
        final base = r >= 97 ? 97 : 65;
        final shift = key.codeUnitAt(j % key.length) - 65;
        final k = enc ? shift : (26 - shift) % 26;
        sb.writeCharCode(base + ((r - base + k) % 26));
        j++;
      } else {
        sb.writeCharCode(r);
      }
    }
    return sb.toString();
  }
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, style: const TextStyle(color: C.text), maxLines: 3, decoration: _inp('النص')),
      const SizedBox(height: 10),
      TextField(controller: _k, style: const TextStyle(color: C.text), decoration: _inp('الكلمة المفتاحية (حروف إنجليزية)')),
      const SizedBox(height: 10),
      Row(children: [
        FilledButton(onPressed: () => setState(() => _outText = _run(true)), child: const Text('تشفير')),
        const SizedBox(width: 10),
        OutlinedButton(onPressed: () => setState(() => _outText = _run(false)), child: const Text('فك')),
      ]),
      _out(_outText),
    ]);
  }
}

class _B64 extends StatefulWidget {
  const _B64();
  @override
  State<_B64> createState() => _B64State();
}
class _B64State extends State<_B64> {
  final _t = TextEditingController();
  String _outText = '';
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, style: const TextStyle(color: C.text), maxLines: 3, decoration: _inp('النص')),
      const SizedBox(height: 10),
      Row(children: [
        FilledButton(onPressed: () => setState(() => _outText = base64Encode(utf8.encode(_t.text))), child: const Text('ترميز')),
        const SizedBox(width: 10),
        OutlinedButton(onPressed: () {
          try {
            setState(() => _outText = utf8.decode(base64Decode(_t.text.trim())));
          } catch (_) {
            setState(() => _outText = 'خطأ: النص ليس Base64 صالحاً');
          }
        }, child: const Text('فك')),
      ]),
      _out(_outText),
    ]);
  }
}

class _Hash extends StatefulWidget {
  const _Hash();
  @override
  State<_Hash> createState() => _HashState();
}
class _HashState extends State<_Hash> {
  final _t = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final b = utf8.encode(_t.text);
    final md5 = crypto.md5.convert(b).toString();
    final sha1 = crypto.sha1.convert(b).toString();
    final sha256 = crypto.sha256.convert(b).toString();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, onChanged: (_) => setState(() {}), style: const TextStyle(color: C.text), maxLines: 3, decoration: _inp('النص')),
      _out('MD5:\n$md5\n\nSHA-1:\n$sha1\n\nSHA-256:\n$sha256'),
      const SizedBox(height: 8),
      const Text('لأغراض تعليمية: MD5/SHA-1 مكسوران للتصادم، استخدم SHA-256 أو أفضل.', style: TextStyle(color: C.muted, fontSize: 11)),
    ]);
  }
}

class _Aes extends StatefulWidget {
  const _Aes();
  @override
  State<_Aes> createState() => _AesState();
}
class _AesState extends State<_Aes> {
  final _t = TextEditingController();
  final _p = TextEditingController();
  String _outText = '';
  enc.Key _key() => enc.Key(Uint8List.fromList(crypto.sha256.convert(utf8.encode(_p.text)).bytes));
  void _enc() {
    try {
      final iv = enc.IV.fromSecureRandom(16);
      final e = enc.Encrypter(enc.AES(_key(), mode: enc.AESMode.cbc));
      final c = e.encrypt(_t.text, iv: iv);
      setState(() => _outText = '${iv.base64}:${c.base64}');
    } catch (e) {
      setState(() => _outText = 'خطأ: $e');
    }
  }
  void _dec() {
    try {
      final parts = _t.text.trim().split(':');
      if (parts.length != 2) throw 'صيغة غير صحيحة (iv:cipher)';
      final e = enc.Encrypter(enc.AES(_key(), mode: enc.AESMode.cbc));
      final p = e.decrypt64(parts[1], iv: enc.IV.fromBase64(parts[0]));
      setState(() => _outText = p);
    } catch (e) {
      setState(() => _outText = 'خطأ: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, style: const TextStyle(color: C.text), maxLines: 3, decoration: _inp('النص أو الناتج iv:cipher')),
      const SizedBox(height: 10),
      TextField(controller: _p, style: const TextStyle(color: C.text), decoration: _inp('كلمة المرور (تشتق مفتاح AES-256)')),
      const SizedBox(height: 10),
      Row(children: [
        FilledButton(onPressed: _enc, child: const Text('تشفير')),
        const SizedBox(width: 10),
        OutlinedButton(onPressed: _dec, child: const Text('فك')),
      ]),
      _out(_outText),
    ]);
  }
}

class _Phish extends StatefulWidget {
  const _Phish();
  @override
  State<_Phish> createState() => _PhishState();
}
class _PhishState extends State<_Phish> {
  final _t = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final u = _t.text.trim().toLowerCase();
    final findings = <String>[];
    int risk = 0;
    if (u.isNotEmpty) {
      if (!u.startsWith('https://')) { findings.add('لا يستخدم HTTPS'); risk += 15; }
      if (RegExp(r'https?://\d{1,3}(\.\d{1,3}){3}').hasMatch(u)) { findings.add('يستخدم عنوان IP بدلاً من نطاق'); risk += 30; }
      if (u.contains('@')) { findings.add('يحتوي على @ داخل الرابط (تضليل)'); risk += 25; }
      if (u.contains('xn--')) { findings.add('يحتوي Punycode (نطاق مشابه)'); risk += 25; }
      const shorteners = ['bit.ly', 't.co', 'tinyurl.com', 'goo.gl', 'is.gd', 'cutt.ly', 'rb.gy'];
      for (final s in shorteners) { if (u.contains(s)) { findings.add('مختصر رابط: $s'); risk += 20; break; } }
      const words = ['login', 'verify', 'secure', 'update', 'account', 'bank', 'wallet', 'free', 'bonus', 'password', 'signin'];
      for (final w in words) { if (u.contains(w)) { findings.add('كلمة مشبوهة: $w'); risk += 8; } }
      if (u.length > 75) { findings.add('رابط طويل جداً'); risk += 10; }
      if (RegExp(r'-{2,}').hasMatch(u)) { findings.add('شرطات متكررة في النطاق'); risk += 10; }
    }
    if (risk > 100) risk = 100;
    final color = risk >= 60 ? C.danger : risk >= 30 ? C.purple : C.neon;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, onChanged: (_) => setState(() {}), style: const TextStyle(color: C.text), decoration: _inp('https://example.com/login')),
      const SizedBox(height: 14),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: risk / 100, minHeight: 10, backgroundColor: C.card2, color: color)),
      const SizedBox(height: 8),
      Text('مستوى الخطر: $risk%', style: mono(size: 12, color: color)),
      const SizedBox(height: 10),
      if (u.isEmpty) const Text('أدخل رابطاً للتحليل.', style: TextStyle(color: C.muted, fontSize: 12))
      else if (findings.isEmpty) const Text('لم تظهر مؤشرات مشبوهة. يبقى التحقق اليدوي ضرورياً.', style: TextStyle(color: C.muted, fontSize: 12))
      else ...findings.map((f) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [const Icon(Icons.warning_amber_rounded, color: C.danger, size: 16), const SizedBox(width: 6), Expanded(child: Text(f, style: const TextStyle(color: C.text, fontSize: 12)))]))),
    ]);
  }
}

class _Subnet extends StatefulWidget {
  const _Subnet();
  @override
  State<_Subnet> createState() => _SubnetState();
}
class _SubnetState extends State<_Subnet> {
  final _ip = TextEditingController(text: '192.168.1.10');
  final _cidr = TextEditingController(text: '24');
  String _outText = '';
  String _fmt(int v) => '${(v >> 24) & 255}.${(v >> 16) & 255}.${(v >> 8) & 255}.${v & 255}';
  void _calc() {
    try {
      final parts = _ip.text.trim().split('.');
      if (parts.length != 4) throw 'IP غير صحيح';
      int ip = 0;
      for (final p in parts) {
        final n = int.parse(p);
        if (n < 0 || n > 255) throw 'قيمة خارج المدى';
        ip = (ip << 8) | n;
      }
      final c = int.parse(_cidr.text.trim());
      if (c < 0 || c > 32) throw 'CIDR يجب 0..32';
      final mask = c == 0 ? 0 : (0xFFFFFFFF << (32 - c)) & 0xFFFFFFFF;
      final net = ip & mask;
      final bcast = net | (~mask & 0xFFFFFFFF);
      final hosts = c >= 31 ? (c == 32 ? 1 : 2) : (1 << (32 - c)) - 2;
      setState(() {
        _outText = 'Network: ${_fmt(net)}\nBroadcast: ${_fmt(bcast)}\nMask: ${_fmt(mask)}\nWildcard: ${_fmt(~mask & 0xFFFFFFFF)}\nHosts: $hosts';
      });
    } catch (e) {
      setState(() => _outText = 'خطأ: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _ip, style: const TextStyle(color: C.text), decoration: _inp('عنوان IP')),
      const SizedBox(height: 10),
      TextField(controller: _cidr, keyboardType: TextInputType.number, style: const TextStyle(color: C.text), decoration: _inp('CIDR مثل 24')),
      const SizedBox(height: 10),
      FilledButton(onPressed: _calc, child: const Text('احسب')),
      _out(_outText),
    ]);
  }
}

class _Xor extends StatefulWidget {
  const _Xor();
  @override
  State<_Xor> createState() => _XorState();
}
class _XorState extends State<_Xor> {
  final _t = TextEditingController();
  final _k = TextEditingController(text: 'key');
  String _outText = '';
  List<int> _xor(List<int> data, List<int> key) => List.generate(data.length, (i) => data[i] ^ key[i % key.length]);
  void _enc() {
    if (_k.text.isEmpty) return;
    final bytes = utf8.encode(_t.text);
    final x = _xor(bytes, utf8.encode(_k.text));
    setState(() => _outText = x.map((b) => b.toRadixString(16).padLeft(2, '0')).join());
  }
  void _dec() {
    if (_k.text.isEmpty) return;
    try {
      final hex = _t.text.trim().replaceAll(' ', '');
      if (hex.length.isOdd) throw 'Hex غير صالح';
      final bytes = List.generate(hex.length ~/ 2, (i) => int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16));
      final x = _xor(bytes, utf8.encode(_k.text));
      setState(() => _outText = utf8.decode(x, allowMalformed: true));
    } catch (e) {
      setState(() => _outText = 'خطأ: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: _t, style: const TextStyle(color: C.text), maxLines: 3, decoration: _inp('النص أو Hex')),
      const SizedBox(height: 10),
      TextField(controller: _k, style: const TextStyle(color: C.text), decoration: _inp('المفتاح')),
      const SizedBox(height: 10),
      Row(children: [
        FilledButton(onPressed: _enc, child: const Text('تشفير → Hex')),
        const SizedBox(width: 10),
        OutlinedButton(onPressed: _dec, child: const Text('فك Hex')),
      ]),
      _out(_outText),
    ]);
  }
}
