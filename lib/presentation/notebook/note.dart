import '../../core/app_export.dart';

/// Note colour palette (index stored in the DB).
const noteColors = <int>[
  0xFF000000, // 0 = default (use theme surface)
  0xFFFFF3BF,
  0xFFD3F9D8,
  0xFFD0EBFF,
  0xFFFFE3E3,
  0xFFF3D9FA,
];

class Note {
  Note({
    required this.id,
    this.title = '',
    this.body = '',
    this.tags = '',
    this.scriptureRef,
    this.color = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  String title;
  String body;
  String tags;
  String? scriptureRef;
  int color;
  final DateTime createdAt;
  DateTime updatedAt;

  int get words =>
      body.trim().isEmpty ? 0 : body.trim().split(RegExp(r'\s+')).length;

  factory Note.fromRow(Map<String, Object?> r) => Note(
        id: r['id'] as String,
        title: (r['title'] ?? '') as String,
        body: (r['body'] ?? '') as String,
        tags: (r['tags'] ?? '') as String,
        scriptureRef: r['scripture_ref'] as String?,
        color: (r['color'] as int?) ?? 0,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch((r['created_at'] as int?) ?? 0),
        updatedAt:
            DateTime.fromMillisecondsSinceEpoch((r['updated_at'] as int?) ?? 0),
      );

  Map<String, Object?> toRow() => {
        'id': id,
        'title': title,
        'body': body,
        'tags': tags,
        'scripture_ref': scriptureRef,
        'color': color,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };
}

class NotesRepo {
  NotesRepo._();
  static final NotesRepo instance = NotesRepo._();

  Future<List<Note>> all() async {
    final rows =
        await LocalStore.instance.query('notes', orderBy: 'updated_at DESC');
    return rows.map(Note.fromRow).toList();
  }

  Future<void> save(Note note) async {
    note.updatedAt = DateTime.now();
    await LocalStore.instance.upsert('notes', note.toRow());
  }

  Future<void> delete(String id) => LocalStore.instance.deleteById('notes', id);
}
