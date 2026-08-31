import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class BibleTranslation {
  const BibleTranslation(this.code, this.name, this.language);
  final String code;
  final String name;
  final String language;
  bool get isSwahili => language == 'sw';
}

class BibleBook {
  const BibleBook({
    required this.idx,
    required this.nameEn,
    required this.nameSw,
    required this.testament,
    required this.chapters,
  });
  final int idx;
  final String nameEn;
  final String nameSw;
  final String testament; // OT | NT
  final int chapters;

  String name(bool swahili) => swahili ? nameSw : nameEn;
}

class BibleVerse {
  const BibleVerse(this.book, this.chapter, this.verse, this.text);
  final int book;
  final int chapter;
  final int verse;
  final String text;
}

/// Reads the bundled, normalised 3-translation Bible database. Fully offline.
class BibleService {
  BibleService._();
  static final BibleService instance = BibleService._();

  static const _asset = 'assets/bibles/bibles.db';
  static const _assetStampKey = 'bible_db_asset_bytes';

  Database? _db;
  List<BibleBook>? _books;
  List<BibleTranslation>? _translations;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'bibles.db'));
    final data = await rootBundle.load(_asset);
    final bytes = data.buffer.asUint8List();

    final prefs = await SharedPreferences.getInstance();
    final needsCopy =
        !file.existsSync() || prefs.getInt(_assetStampKey) != bytes.length;
    if (needsCopy) {
      await file.writeAsBytes(bytes, flush: true);
      await prefs.setInt(_assetStampKey, bytes.length);
      if (kDebugMode) debugPrint('Bible DB copied (${bytes.length} bytes)');
    }
    return openDatabase(file.path, readOnly: true);
  }

  Future<List<BibleTranslation>> translations() async {
    if (_translations != null) return _translations!;
    final rows = await (await _database).query('translations');
    _translations = rows
        .map((r) => BibleTranslation(
            r['code'] as String, r['name'] as String, r['language'] as String))
        .toList();
    // Present order: Swahili, NIV, NKV — put Swahili first for a KE church.
    _translations!.sort((a, b) {
      const order = {'SWA': 0, 'NIV': 1, 'NKV': 2};
      return (order[a.code] ?? 9).compareTo(order[b.code] ?? 9);
    });
    return _translations!;
  }

  Future<List<BibleBook>> books() async {
    if (_books != null) return _books!;
    final rows = await (await _database).query('books', orderBy: 'idx');
    _books = rows
        .map((r) => BibleBook(
              idx: r['idx'] as int,
              nameEn: r['name_en'] as String,
              nameSw: r['name_sw'] as String,
              testament: r['testament'] as String,
              chapters: r['chapters'] as int,
            ))
        .toList();
    return _books!;
  }

  Future<List<BibleVerse>> chapter(
      String translation, int book, int chapter) async {
    final rows = await (await _database).query(
      'verses',
      where: 'translation = ? AND book = ? AND chapter = ?',
      whereArgs: [translation, book, chapter],
      orderBy: 'verse',
    );
    return rows
        .map((r) => BibleVerse(r['book'] as int, r['chapter'] as int,
            r['verse'] as int, r['text'] as String))
        .toList();
  }

  Future<List<BibleVerse>> search(String translation, String query,
      {int limit = 200}) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final rows = await (await _database).query(
      'verses',
      where: 'translation = ? AND text LIKE ? ',
      whereArgs: [translation, '%$q%'],
      orderBy: 'book, chapter, verse',
      limit: limit,
    );
    return rows
        .map((r) => BibleVerse(r['book'] as int, r['chapter'] as int,
            r['verse'] as int, r['text'] as String))
        .toList();
  }
}

/// Small persisted reader state (last position + typography).
class BibleReaderPrefs {
  BibleReaderPrefs._(this._p);
  final SharedPreferences _p;

  static Future<BibleReaderPrefs> load() async =>
      BibleReaderPrefs._(await SharedPreferences.getInstance());

  String get primary => _p.getString('bible_primary') ?? 'SWA';
  set primary(String v) => _p.setString('bible_primary', v);

  String? get secondary => _p.getString('bible_secondary');
  set secondary(String? v) => v == null
      ? _p.remove('bible_secondary')
      : _p.setString('bible_secondary', v);

  bool get compare => _p.getBool('bible_compare') ?? false;
  set compare(bool v) => _p.setBool('bible_compare', v);

  int get book => _p.getInt('bible_book') ?? 1;
  set book(int v) => _p.setInt('bible_book', v);

  int get chapter => _p.getInt('bible_chapter') ?? 1;
  set chapter(int v) => _p.setInt('bible_chapter', v);

  double get fontSize => _p.getDouble('bible_font') ?? 17.0;
  set fontSize(double v) => _p.setDouble('bible_font', v);

  bool get keepAwake => _p.getBool('bible_keep_awake') ?? false;
  set keepAwake(bool v) => _p.setBool('bible_keep_awake', v);
}
