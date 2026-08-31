import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/app_export.dart';
import '../notebook/note_editor_screen.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  final _svc = BibleService.instance;

  BibleReaderPrefs? _prefs;
  List<BibleBook> _books = [];
  List<BibleTranslation> _translations = [];

  late String _primary;
  String? _secondary;
  bool _compare = false;
  int _book = 1;
  int _chapter = 1;
  double _fontSize = 17;

  bool _ready = false;

  BibleBook get _currentBook =>
      _books.firstWhere((b) => b.idx == _book, orElse: () => _books.first);
  bool get _swahiliNames => _translations
      .firstWhere((t) => t.code == _primary,
          orElse: () => const BibleTranslation('NIV', 'NIV', 'en'))
      .isSwahili;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final prefs = await BibleReaderPrefs.load();
    final books = await _svc.books();
    final translations = await _svc.translations();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _books = books;
      _translations = translations;
      _primary = prefs.primary;
      _secondary = prefs.secondary ??
          translations
              .firstWhere((t) => t.code != prefs.primary,
                  orElse: () => translations.first)
              .code;
      _compare = prefs.compare;
      _book = prefs.book.clamp(1, 66);
      _chapter = prefs.chapter;
      _fontSize = prefs.fontSize;
      _ready = true;
    });
    if (prefs.keepAwake) WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  void _persist() {
    final p = _prefs;
    if (p == null) return;
    p
      ..primary = _primary
      ..secondary = _secondary
      ..compare = _compare
      ..book = _book
      ..chapter = _chapter
      ..fontSize = _fontSize;
  }

  void _setChapter(int book, int chapter) {
    setState(() {
      _book = book;
      _chapter = chapter;
    });
    _persist();
  }

  void _nextChapter() {
    final b = _currentBook;
    if (_chapter < b.chapters) {
      _setChapter(_book, _chapter + 1);
    } else if (_book < 66) {
      _setChapter(_book + 1, 1);
    }
  }

  void _prevChapter() {
    if (_chapter > 1) {
      _setChapter(_book, _chapter - 1);
    } else if (_book > 1) {
      final prev = _books.firstWhere((x) => x.idx == _book - 1);
      _setChapter(prev.idx, prev.chapters);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final title = '${_currentBook.name(_swahiliNames)} $_chapter';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 12,
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: _openNavigator,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                    child: Text(title,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium)),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Compare versions',
            icon: Icon(
                _compare ? Icons.splitscreen : Icons.splitscreen_outlined,
                color: _compare ? theme.colorScheme.primary : null),
            onPressed: () {
              setState(() => _compare = !_compare);
              _persist();
            },
          ),
          IconButton(
            tooltip: 'Reading options',
            icon: const Icon(Icons.text_fields),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          _versionBar(theme),
          Expanded(
            child: _compare && _secondary != null
                ? Column(
                    children: [
                      Expanded(
                        child: _ChapterView(
                          key: ValueKey('a_${_primary}_${_book}_$_chapter'),
                          translation: _primary,
                          book: _book,
                          chapter: _chapter,
                          bookName: _currentBook.name(_swahiliNames),
                          fontSize: _fontSize,
                          onAddNote: _addNote,
                        ),
                      ),
                      Divider(height: 1, color: theme.colorScheme.outline),
                      Expanded(
                        child: _ChapterView(
                          key: ValueKey('b_${_secondary}_${_book}_$_chapter'),
                          translation: _secondary!,
                          book: _book,
                          chapter: _chapter,
                          bookName: _currentBook.name(_swahiliNames),
                          fontSize: _fontSize,
                          onAddNote: _addNote,
                        ),
                      ),
                    ],
                  )
                : _ChapterView(
                    key: ValueKey('s_${_primary}_${_book}_$_chapter'),
                    translation: _primary,
                    book: _book,
                    chapter: _chapter,
                    bookName: _currentBook.name(_swahiliNames),
                    fontSize: _fontSize,
                    onAddNote: _addNote,
                  ),
          ),
          _pager(theme),
        ],
      ),
    );
  }

  Widget _versionBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(
            bottom: BorderSide(color: theme.colorScheme.outline, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(child: _versionDropdown(theme, isPrimary: true)),
          if (_compare) ...[
            const SizedBox(width: 8),
            const Icon(Icons.swap_vert, size: 18),
            const SizedBox(width: 8),
            Expanded(child: _versionDropdown(theme, isPrimary: false)),
          ],
        ],
      ),
    );
  }

  Widget _versionDropdown(ThemeData theme, {required bool isPrimary}) {
    final value = isPrimary ? _primary : _secondary;
    return DropdownButtonFormField<String>(
      initialValue: value,
      isDense: true,
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: _translations
          .map((t) => DropdownMenuItem(
              value: t.code,
              child: Text('${t.code} · ${t.name}',
                  overflow: TextOverflow.ellipsis)))
          .toList(),
      onChanged: (v) {
        if (v == null) return;
        setState(() {
          if (isPrimary) {
            _primary = v;
            if (_secondary == v) {
              _secondary = _translations
                  .firstWhere((t) => t.code != v,
                      orElse: () => _translations.first)
                  .code;
            }
          } else {
            _secondary = v;
          }
        });
        _persist();
      },
    );
  }

  Widget _pager(ThemeData theme) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
              top: BorderSide(color: theme.colorScheme.outline, width: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton.icon(
                onPressed: (_book == 1 && _chapter == 1) ? null : _prevChapter,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Previous'),
              ),
            ),
            Container(width: 1, height: 24, color: theme.colorScheme.outline),
            Expanded(
              child: TextButton(
                onPressed: (_book == 66 && _chapter == _currentBook.chapters)
                    ? null
                    : _nextChapter,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Text('Next'), Icon(Icons.chevron_right)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addNote(int verse, String text) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => NoteEditorScreen(
        initialScriptureRef:
            '${_currentBook.name(_swahiliNames)} $_chapter:$verse',
        initialTitle: '${_currentBook.name(_swahiliNames)} $_chapter:$verse',
      ),
    ));
  }

  Future<void> _openNavigator() async {
    final result = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BookChapterPicker(
        books: _books,
        swahili: _swahiliNames,
        currentBook: _book,
        currentChapter: _chapter,
      ),
    );
    if (result != null) _setChapter(result[0], result[1]);
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reading options',
                  style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.text_decrease),
                  Expanded(
                    child: Slider(
                      value: _fontSize,
                      min: 13,
                      max: 28,
                      divisions: 15,
                      label: _fontSize.round().toString(),
                      onChanged: (v) => setSheet(() => _fontSize = v),
                      onChangeEnd: (v) {
                        setState(() => _fontSize = v);
                        _persist();
                      },
                    ),
                  ),
                  const Icon(Icons.text_increase),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Keep screen on while reading'),
                value: _prefs?.keepAwake ?? false,
                onChanged: (v) {
                  setSheet(() => _prefs?.keepAwake = v);
                  v ? WakelockPlus.enable() : WakelockPlus.disable();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterView extends StatefulWidget {
  const _ChapterView({
    super.key,
    required this.translation,
    required this.book,
    required this.chapter,
    required this.bookName,
    required this.fontSize,
    required this.onAddNote,
  });

  final String translation;
  final int book;
  final int chapter;
  final String bookName;
  final double fontSize;
  final void Function(int verse, String text) onAddNote;

  @override
  State<_ChapterView> createState() => _ChapterViewState();
}

class _ChapterViewState extends State<_ChapterView> {
  late Future<List<BibleVerse>> _future;

  String get translation => widget.translation;
  int get book => widget.book;
  int get chapter => widget.chapter;
  String get bookName => widget.bookName;
  double get fontSize => widget.fontSize;
  void Function(int, String) get onAddNote => widget.onAddNote;

  @override
  void initState() {
    super.initState();
    _future = BibleService.instance.chapter(translation, book, chapter);
  }

  @override
  void didUpdateWidget(_ChapterView old) {
    super.didUpdateWidget(old);
    if (old.translation != translation ||
        old.book != book ||
        old.chapter != chapter) {
      _future = BibleService.instance.chapter(translation, book, chapter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<BibleVerse>>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final verses = snapshot.data!;
        if (verses.isEmpty) {
          return Center(
            child: Text('This chapter is not in $translation.',
                style: theme.textTheme.bodyMedium),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          itemCount: verses.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('$bookName $chapter · $translation',
                    style: theme.textTheme.labelMedium),
              );
            }
            final v = verses[i - 1];
            return InkWell(
              onTap: () => _verseActions(context, v),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: RichText(
                  text: TextSpan(
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: fontSize,
                      height: 1.6,
                      color: theme.colorScheme.onSurface,
                    ),
                    children: [
                      TextSpan(
                        text: '${v.verse}  ',
                        style: TextStyle(
                          fontFeatures: const [FontFeature.superscripts()],
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      TextSpan(text: v.text),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _verseActions(BuildContext context, BibleVerse v) {
    final ref = '$bookName $chapter:${v.verse}';
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(ref, style: Theme.of(context).textTheme.titleSmall),
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy'),
              onTap: () {
                Clipboard.setData(
                    ClipboardData(text: '"${v.text}" — $ref ($translation)'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                Share.share('"${v.text}" — $ref ($translation)');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Add to notebook'),
              onTap: () {
                Navigator.pop(context);
                onAddNote(v.verse, v.text);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BookChapterPicker extends StatefulWidget {
  const _BookChapterPicker({
    required this.books,
    required this.swahili,
    required this.currentBook,
    required this.currentChapter,
  });
  final List<BibleBook> books;
  final bool swahili;
  final int currentBook;
  final int currentChapter;

  @override
  State<_BookChapterPicker> createState() => _BookChapterPickerState();
}

class _BookChapterPickerState extends State<_BookChapterPicker> {
  int? _pickedBook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final books = widget.books;
    if (_pickedBook == null) {
      final ot = books.where((b) => b.testament == 'OT').toList();
      final nt = books.where((b) => b.testament == 'NT').toList();
      return DefaultTabController(
        length: 2,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                    color: theme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(2)),
              ),
              const TabBar(tabs: [
                Tab(text: 'Old Testament'),
                Tab(text: 'New Testament')
              ]),
              Expanded(
                child: TabBarView(
                  children: [_bookGrid(ot), _bookGrid(nt)],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final book = books.firstWhere((b) => b.idx == _pickedBook);
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        children: [
          ListTile(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => _pickedBook = null),
            ),
            title: Text(book.name(widget.swahili),
                style: theme.textTheme.titleMedium),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: book.chapters,
              itemBuilder: (_, i) {
                final ch = i + 1;
                final selected = book.idx == widget.currentBook &&
                    ch == widget.currentChapter;
                return Material(
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.pop(context, [book.idx, ch]),
                    child: Center(
                      child: Text('$ch',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color:
                                selected ? theme.colorScheme.onPrimary : null,
                          )),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookGrid(List<BibleBook> books) {
    final theme = Theme.of(context);
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 3.4,
      ),
      itemCount: books.length,
      itemBuilder: (_, i) {
        final b = books[i];
        return Material(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _pickedBook = b.idx),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(b.name(widget.swahili),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium),
              ),
            ),
          ),
        );
      },
    );
  }
}
