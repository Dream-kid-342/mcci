import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Sermon {
  const Sermon({
    required this.id,
    required this.title,
    this.speaker,
    this.servedOn,
    this.scripture,
    this.description,
    this.audioUrl,
    this.videoUrl,
    this.thumbnailUrl,
    this.durationLabel,
  });

  final String id;
  final String title;
  final String? speaker;
  final DateTime? servedOn;
  final String? scripture;
  final String? description;
  final String? audioUrl;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String? durationLabel;

  bool get hasAudio => (audioUrl ?? '').trim().isNotEmpty;
  bool get hasVideo => (videoUrl ?? '').trim().isNotEmpty;

  factory Sermon.fromMap(Map<String, dynamic> m) => Sermon(
        id: m['id'].toString(),
        title: (m['title'] ?? 'Untitled') as String,
        speaker: m['speaker'] as String?,
        servedOn: m['served_on'] == null
            ? null
            : DateTime.tryParse(m['served_on'].toString()),
        scripture: m['scripture'] as String?,
        description: m['description'] as String?,
        audioUrl: m['audio_url'] as String?,
        videoUrl: m['video_url'] as String?,
        thumbnailUrl: m['thumbnail_url'] as String?,
        durationLabel: m['duration_label'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'speaker': speaker,
        'served_on': servedOn?.toIso8601String().split('T').first,
        'scripture': scripture,
        'description': description,
        'audio_url': audioUrl,
        'video_url': videoUrl,
        'thumbnail_url': thumbnailUrl,
        'duration_label': durationLabel,
      };
}

class LiveConfig {
  const LiveConfig({
    this.liveUrl,
    this.status = 'offline',
    this.title,
    this.nextService,
  });

  final String? liveUrl;
  final String status; // offline | live | scheduled
  final String? title;
  final DateTime? nextService;

  bool get isLive => status == 'live' && (liveUrl ?? '').trim().isNotEmpty;

  /// Facebook video plugin embed URL for an in-app WebView.
  String? get facebookEmbedUrl {
    final url = liveUrl?.trim();
    if (url == null || url.isEmpty) return null;
    final encoded = Uri.encodeComponent(url);
    return 'https://www.facebook.com/plugins/video.php?href=$encoded'
        '&show_text=false&autoplay=true&mute=false&width=1280';
  }

  factory LiveConfig.fromMap(Map<String, dynamic> m) => LiveConfig(
        liveUrl: m['live_url'] as String?,
        status: (m['live_status'] ?? 'offline') as String,
        title: m['live_title'] as String?,
        nextService: m['next_service'] == null
            ? null
            : DateTime.tryParse(m['next_service'].toString()),
      );

  Map<String, dynamic> toMap() => {
        'live_url': liveUrl,
        'live_status': status,
        'live_title': title,
        'next_service': nextService?.toIso8601String(),
      };
}

/// Reads the thin cloud catalog (sermons + live config), caching every
/// response to a local file so the app still works fully offline. Admin
/// writes go through SECURITY DEFINER RPCs gated by a shared admin key.
class CatalogService {
  CatalogService._();
  static final CatalogService instance = CatalogService._();

  SupabaseClient get _sb => Supabase.instance.client;

  Future<File> _cacheFile(String name) async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, 'catalog_$name.json'));
  }

  Future<T> _readCache<T>(
      String name, T Function(dynamic) parse, T fallback) async {
    try {
      final f = await _cacheFile(name);
      if (f.existsSync()) return parse(jsonDecode(await f.readAsString()));
    } catch (e) {
      if (kDebugMode) debugPrint('catalog cache read $name: $e');
    }
    return fallback;
  }

  Future<void> _writeCache(String name, Object? data) async {
    try {
      final f = await _cacheFile(name);
      await f.writeAsString(jsonEncode(data));
    } catch (e) {
      if (kDebugMode) debugPrint('catalog cache write $name: $e');
    }
  }

  // ---- reads -----------------------------------------------------------
  Future<List<Sermon>> getSermons({bool preferCache = false}) async {
    if (!preferCache) {
      try {
        final rows = await _sb
            .from('sermons')
            .select()
            .order('served_on', ascending: false)
            .order('created_at', ascending: false);
        final list = List<Map<String, dynamic>>.from(rows);
        await _writeCache('sermons', list);
        return list.map(Sermon.fromMap).toList();
      } catch (e) {
        if (kDebugMode) debugPrint('getSermons online failed: $e');
      }
    }
    return _readCache<List<Sermon>>(
      'sermons',
      (d) => (d as List)
          .map((e) => Sermon.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      const [],
    );
  }

  Future<LiveConfig> getLiveConfig() async {
    try {
      final row =
          await _sb.from('app_config').select().eq('id', 1).maybeSingle();
      if (row != null) {
        await _writeCache('live', row);
        return LiveConfig.fromMap(Map<String, dynamic>.from(row));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('getLiveConfig online failed: $e');
    }
    return _readCache<LiveConfig>(
      'live',
      (d) => LiveConfig.fromMap(Map<String, dynamic>.from(d as Map)),
      const LiveConfig(),
    );
  }

  // ---- admin writes (require the shared admin key) --------------------
  Future<Sermon> upsertSermon(Sermon sermon, String adminKey) async {
    final row = await _sb.rpc('admin_upsert_sermon', params: {
      'p': sermon.toMap()..removeWhere((k, v) => v == null),
      'key': adminKey,
    });
    return Sermon.fromMap(Map<String, dynamic>.from(row as Map));
  }

  Future<void> deleteSermon(String id, String adminKey) => _sb
      .rpc('admin_delete_sermon', params: {'sermon_id': id, 'key': adminKey});

  Future<LiveConfig> setLive(LiveConfig config, String adminKey) async {
    final row = await _sb.rpc('admin_set_live', params: {
      'p': config.toMap()..removeWhere((k, v) => v == null),
      'key': adminKey,
    });
    return LiveConfig.fromMap(Map<String, dynamic>.from(row as Map));
  }
}
