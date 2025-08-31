import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class LivestreamService {
  static LivestreamService? _instance;
  static LivestreamService get instance => _instance ??= LivestreamService._();
  LivestreamService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Get current livestream
  Future<Map<String, dynamic>?> getCurrentLivestream() async {
    try {
      final response = await _client
          .from('livestreams')
          .select('*, user_profiles!livestreams_created_by_fkey(full_name)')
          .order('created_at', ascending: false)
          .limit(1);

      return response.isNotEmpty ? response.first : null;
    } catch (e) {
      throw Exception('Failed to fetch livestream: $e');
    }
  }

  // Start livestream (admin only)
  Future<Map<String, dynamic>> startLivestream({
    required String title,
    required String streamUrl,
    String? description,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // End any existing live streams first
      await _client.from('livestreams').update({
        'stream_status': 'offline',
        'actual_end': DateTime.now().toIso8601String(),
      }).eq('stream_status', 'live');

      // Create new livestream
      final response = await _client
          .from('livestreams')
          .insert({
            'title': title,
            'description': description,
            'stream_url': streamUrl,
            'stream_status': 'live',
            'actual_start': DateTime.now().toIso8601String(),
            'created_by': user.id,
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to start livestream: $e');
    }
  }

  // Stop livestream
  Future<Map<String, dynamic>> stopLivestream(String id) async {
    try {
      final response = await _client
          .from('livestreams')
          .update({
            'stream_status': 'offline',
            'actual_end': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to stop livestream: $e');
    }
  }

  // Update viewer count (real-time)
  Future<void> updateViewerCount(String id, int viewerCount) async {
    try {
      await _client
          .from('livestreams')
          .update({'viewer_count': viewerCount}).eq('id', id);
    } catch (e) {
      throw Exception('Failed to update viewer count: $e');
    }
  }

  // Subscribe to livestream changes
  RealtimeChannel subscribeLivestreamChanges(
      Function(Map<String, dynamic>) callback) {
    return _client
        .channel('livestreams-changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'livestreams',
          callback: (payload) => callback(payload.newRecord),
        )
        .subscribe();
  }

  // Get livestream statistics
  Future<Map<String, dynamic>> getLivestreamStats() async {
    try {
      final totalData = await _client.from('livestreams').select('id').count();

      final liveData = await _client
          .from('livestreams')
          .select('id')
          .eq('stream_status', 'live')
          .count();

      final scheduledData = await _client
          .from('livestreams')
          .select('id')
          .eq('stream_status', 'scheduled')
          .count();

      // Get average viewer count
      final response = await _client
          .from('livestreams')
          .select('viewer_count')
          .not('viewer_count', 'is', null);

      double avgViewers = 0;
      if (response.isNotEmpty) {
        final totalViewers =
            response.fold<int>(0, (sum, item) => sum + (item['viewer_count'] as int? ?? 0));
        avgViewers = totalViewers / response.length;
      }

      return {
        'total_streams': totalData.count,
        'live_streams': liveData.count,
        'scheduled_streams': scheduledData.count,
        'average_viewers': avgViewers.round(),
      };
    } catch (e) {
      throw Exception('Failed to fetch livestream stats: $e');
    }
  }
}