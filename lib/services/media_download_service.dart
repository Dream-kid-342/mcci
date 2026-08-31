import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'local_store.dart';

class DownloadProgress {
  const DownloadProgress(this.received, this.total);
  final int received;
  final int total;
  double? get fraction => total > 0 ? received / total : null;
}

class SermonDownload {
  SermonDownload({
    required this.id,
    required this.title,
    required this.speaker,
    required this.kind,
    required this.path,
    required this.sourceUrl,
    required this.bytes,
    required this.downloadedAt,
  });

  final String id;
  final String title;
  final String? speaker;
  final String kind; // audio | video
  final String path;
  final String sourceUrl;
  final int bytes;
  final DateTime downloadedAt;

  File get file => File(path);
  bool get exists => file.existsSync();

  factory SermonDownload.fromRow(Map<String, Object?> r) => SermonDownload(
        id: r['id'] as String,
        title: r['title'] as String,
        speaker: r['speaker'] as String?,
        kind: r['kind'] as String,
        path: r['path'] as String,
        sourceUrl: r['source_url'] as String,
        bytes: (r['bytes'] as int?) ?? 0,
        downloadedAt: DateTime.fromMillisecondsSinceEpoch(
            (r['downloaded_at'] as int?) ?? 0),
      );
}

/// Owns offline sermon downloads:
///  * [download] streams a file into the app's private storage for in-app
///    offline playback (this is the storage-saving path — download once).
///  * [saveToPhone] hands the file to the OS so it lands in the phone's
///    public Music / Movies folder.
class MediaDownloadService {
  MediaDownloadService._();
  static final MediaDownloadService instance = MediaDownloadService._();

  final Dio _dio = Dio();
  final Map<String, CancelToken> _active = {};

  String _key(String sermonId, String kind) => '$sermonId::$kind';

  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'sermons'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<List<SermonDownload>> all() async {
    final rows = await LocalStore.instance
        .query('downloads', orderBy: 'downloaded_at DESC');
    return rows.map(SermonDownload.fromRow).toList();
  }

  Future<SermonDownload?> find(String sermonId, String kind) async {
    final rows = await LocalStore.instance
        .query('downloads', where: 'id = ?', whereArgs: [_key(sermonId, kind)]);
    if (rows.isEmpty) return null;
    final d = SermonDownload.fromRow(rows.first);
    return d.exists ? d : null;
  }

  bool isDownloading(String sermonId, String kind) =>
      _active.containsKey(_key(sermonId, kind));

  void cancel(String sermonId, String kind) {
    _active.remove(_key(sermonId, kind))?.cancel('cancelled');
  }

  Future<SermonDownload> download({
    required String sermonId,
    required String title,
    String? speaker,
    required String kind, // audio | video
    required String url,
    void Function(DownloadProgress)? onProgress,
  }) async {
    final existing = await find(sermonId, kind);
    if (existing != null) return existing;

    final dir = await _dir();
    final ext = _extFor(url, kind);
    final dest = p.join(dir.path, '${_key(sermonId, kind).hashCode}$ext');
    final token = CancelToken();
    _active[_key(sermonId, kind)] = token;
    try {
      await _dio.download(
        url,
        dest,
        cancelToken: token,
        onReceiveProgress: (r, t) => onProgress?.call(DownloadProgress(r, t)),
        options:
            Options(headers: {HttpHeaders.acceptEncodingHeader: 'identity'}),
      );
      final bytes = File(dest).existsSync() ? File(dest).lengthSync() : 0;
      final record = SermonDownload(
        id: _key(sermonId, kind),
        title: title,
        speaker: speaker,
        kind: kind,
        path: dest,
        sourceUrl: url,
        bytes: bytes,
        downloadedAt: DateTime.now(),
      );
      await LocalStore.instance.upsert('downloads', {
        'id': record.id,
        'title': title,
        'speaker': speaker,
        'kind': kind,
        'path': dest,
        'source_url': url,
        'bytes': bytes,
        'downloaded_at': record.downloadedAt.millisecondsSinceEpoch,
      });
      return record;
    } finally {
      _active.remove(_key(sermonId, kind));
    }
  }

  Future<void> deleteDownload(String sermonId, String kind) async {
    final d = await find(sermonId, kind);
    try {
      if (d != null && d.exists) d.file.deleteSync();
    } catch (e) {
      if (kDebugMode) debugPrint('deleteDownload: $e');
    }
    await LocalStore.instance.deleteById('downloads', _key(sermonId, kind));
  }

  /// Saves directly into the phone's public Downloads/Music folder.
  Future<String?> saveToPhone({
    required String url,
    required String fileName,
    void Function(double percent)? onProgress,
  }) async {
    final completer = Completer<String?>();
    FileDownloader.downloadFile(
      url: url,
      name: fileName,
      onProgress: (name, progress) => onProgress?.call(progress),
      onDownloadCompleted: (path) =>
          completer.isCompleted ? null : completer.complete(path),
      onDownloadError: (error) =>
          completer.isCompleted ? null : completer.completeError(error),
    );
    return completer.future;
  }

  String _extFor(String url, String kind) {
    final fromUrl = p.extension(Uri.parse(url).path);
    if (fromUrl.isNotEmpty && fromUrl.length <= 5) return fromUrl;
    return kind == 'audio' ? '.mp3' : '.mp4';
  }
}
