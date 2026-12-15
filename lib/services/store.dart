import 'dart:convert';
import 'dart:math';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models.dart';

class Store extends ChangeNotifier {
  Store._();
  static final Store I = Store._();

  Database? _db;
  enc.Key? _key;
  bool _inited = false;

  Map<String, dynamic> _state = {
    'progress': <String, dynamic>{},
    'results': <dynamic>[],
    'bookmarks': <dynamic>[],
    'settings': <String, dynamic>{},
  };

  bool get inited => _inited;

  Future<void> init() async {
    if (_inited) return;
    try {
      final path = p.join(await getDatabasesPath(), 'cypher_ghost.db');
      _db = await openDatabase(
        path,
        version: 1,
        onCreate: (db, v) async {
          await db.execute('CREATE TABLE kv (k TEXT PRIMARY KEY, v TEXT NOT NULL)');
        },
      );
      _key = await _loadKey();
      final rows = await _db!.query('kv', where: 'k = ?', whereArgs: ['state']);
      if (rows.isNotEmpty) {
        final raw = rows.first['v'] as String?;
        if (raw != null) {
          final dec = _decrypt(raw);
          if (dec != null) {
            final decoded = jsonDecode(dec);
            if (decoded is Map) {
              _state = Map<String, dynamic>.from(decoded);
            }
          }
        }
      }
    } catch (_) {}
    _normalize();
    _inited = true;
    notifyListeners();
  }

  Future<enc.Key> _loadKey() async {
    try {
      final secure = FlutterSecureStorage(
        aOptions: const AndroidOptions(encryptedSharedPreferences: true),
      );
      var v = await secure.read(key: 'cg_key_v1');
      if (v == null) {
        final rnd = Random.secure();
        final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
        v = base64Encode(bytes);
        await secure.write(key: 'cg_key_v1', value: v);
      }
      return enc.Key.fromBase64(v);
    } catch (_) {
      final s = 'CypherGhostKey_2025_32bytes__'.padRight(32, '0').substring(0, 32);
      return enc.Key.fromUtf8(s);
    }
  }

  String _encrypt(String plain) {
    final iv = enc.IV.fromSecureRandom(16);
    final e = enc.Encrypter(enc.AES(_key!, mode: enc.AESMode.cbc));
    final encrypted = e.encrypt(plain, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  String? _decrypt(String data) {
    try {
      final parts = data.split(':');
      if (parts.length != 2 || _key == null) return null;
      final e = enc.Encrypter(enc.AES(_key!, mode: enc.AESMode.cbc));
      return e.decrypt64(parts[1], iv: enc.IV.fromBase64(parts[0]));
    } catch (_) {
      return null;
    }
  }

  void _normalize() {
    if (_state['progress'] is! Map) _state['progress'] = <String, dynamic>{};
    if (_state['results'] is! List) _state['results'] = <dynamic>[];
    if (_state['bookmarks'] is! List) _state['bookmarks'] = <dynamic>[];
    if (_state['settings'] is! Map) _state['settings'] = <String, dynamic>{};
  }

  Future<void> _persist() async {
    if (_db == null || _key == null) return;
    try {
      final encStr = _encrypt(jsonEncode(_state));
      await _db!.insert(
        'kv',
        {'k': 'state', 'v': encStr},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  Map<String, dynamic> _progressMap() {
    final raw = _state['progress'];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    final m = <String, dynamic>{};
    _state['progress'] = m;
    return m;
  }

  Map<String, dynamic> _lessonMap(String bookId, String lessonId, {bool create = false}) {
    final progress = _progressMap();
    Map<String, dynamic> bookMap;
    final rb = progress[bookId];
    if (rb is Map) {
      bookMap = Map<String, dynamic>.from(rb);
    } else {
      if (!create) return <String, dynamic>{};
      bookMap = <String, dynamic>{};
    }

    Map<String, dynamic> lessonMap;
    final rl = bookMap[lessonId];
    if (rl is Map) {
      lessonMap = Map<String, dynamic>.from(rl);
    } else {
      if (!create) return <String, dynamic>{};
      lessonMap = <String, dynamic>{};
    }

    if (create) {
      bookMap[lessonId] = lessonMap;
      progress[bookId] = bookMap;
      _state['progress'] = progress;
    }
    return lessonMap;
  }

  int pageOf(String bookId, String lessonId) {
    final m = _lessonMap(bookId, lessonId);
    return (m['page'] as num?)?.toInt() ?? 0;
  }

  bool isDone(String bookId, String lessonId) {
    final m = _lessonMap(bookId, lessonId);
    return m['done'] == true;
  }

  void savePage(String bookId, String lessonId, int page) {
    final m = _lessonMap(bookId, lessonId, create: true);
    m['page'] = page;
    m['updated'] = DateTime.now().millisecondsSinceEpoch;
    _persist();
  }

  void markDone(String bookId, String lessonId) {
    final m = _lessonMap(bookId, lessonId, create: true);
    m['done'] = true;
    m['updated'] = DateTime.now().millisecondsSinceEpoch;
    _persist();
    notifyListeners();
  }

  int doneCount(Book book) => book.lessons.where((l) => isDone(book.id, l.id)).length;

  double bookProgress(Book book) =>
      book.lessons.isEmpty ? 0 : doneCount(book) / book.lessons.length;

  Lesson? lastLesson(Book book) {
    final progress = _progressMap();
    final rb = progress[book.id];
    if (rb is! Map) return null;
    Lesson? best;
    var bestT = 0;
    for (final l in book.lessons) {
      final rl = rb[l.id];
      if (rl is Map) {
        final t = (rl['updated'] as num?)?.toInt() ?? 0;
        if (t > bestT) {
          bestT = t;
          best = l;
        }
      }
    }
    return best;
  }

  List<dynamic> get results => List<dynamic>.from(_state['results'] as List);

  List<String> get bookmarks =>
      (_state['bookmarks'] as List).map((e) => e.toString()).toList();

  void addResult(String bookId, String? lessonId, int score, int total) {
    final list = List<dynamic>.from(_state['results'] as List);
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    list.insert(0, {
      'book': bookId,
      'lesson': lessonId,
      'score': score,
      'total': total,
      'percent': percent,
      'date': DateTime.now().toIso8601String(),
    });
    if (list.length > 100) list.removeRange(100, list.length);
    _state['results'] = list;
    _persist();
    notifyListeners();
  }

  bool isBookmarked(String bookId, String lessonId) =>
      (_state['bookmarks'] as List).contains('$bookId::$lessonId');

  void toggleBookmark(String bookId, String lessonId) {
    final list = List<dynamic>.from(_state['bookmarks'] as List);
    final key = '$bookId::$lessonId';
    if (list.contains(key)) {
      list.remove(key);
    } else {
      list.add(key);
    }
    _state['bookmarks'] = list;
    _persist();
    notifyListeners();
  }

  bool get lightReading => (_state['settings'] as Map)['light'] == true;

  bool get timerEnabled => (_state['settings'] as Map)['timer'] == true;

  void setTimerEnabled(bool v) {
    final s = Map<String, dynamic>.from(_state['settings'] as Map);
    s['timer'] = v;
    _state['settings'] = s;
    _persist();
    notifyListeners();
  }

  void setLightReading(bool v) {
    final s = Map<String, dynamic>.from(_state['settings'] as Map);
    s['light'] = v;
    _state['settings'] = s;
    _persist();
    notifyListeners();
  }
}
