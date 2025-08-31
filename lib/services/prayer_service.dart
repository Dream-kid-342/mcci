import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class PrayerService {
  static PrayerService? _instance;
  static PrayerService get instance => _instance ??= PrayerService._();
  PrayerService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Get user's prayer requests
  Future<List<Map<String, dynamic>>> getUserPrayerRequests() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('prayer_requests')
          .select('*')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch prayer requests: $e');
    }
  }

  // Get all prayer requests (for admin)
  Future<List<Map<String, dynamic>>> getAllPrayerRequests({int limit = 50}) async {
    try {
      final response = await _client
          .from('prayer_requests')
          .select('*, user_profiles!prayer_requests_user_id_fkey(full_name)')
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch prayer requests: $e');
    }
  }

  // Create a new prayer request
  Future<Map<String, dynamic>> createPrayerRequest({
    required String title,
    required String description,
    bool isAnonymous = false,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('prayer_requests')
          .insert({
            'user_id': user.id,
            'title': title,
            'description': description,
            'is_anonymous': isAnonymous,
            'status': 'active',
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to create prayer request: $e');
    }
  }

  // Update prayer request status
  Future<Map<String, dynamic>> updatePrayerRequestStatus({
    required String requestId,
    required String status,
  }) async {
    try {
      final response = await _client
          .from('prayer_requests')
          .update({
            'status': status,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', requestId)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to update prayer request: $e');
    }
  }

  // Add prayer count (when someone prays for a request)
  Future<void> addPrayerCount(String requestId) async {
    try {
      await _client.rpc('increment_prayer_count', params: {'request_id': requestId});
    } catch (e) {
      throw Exception('Failed to add prayer count: $e');
    }
  }

  // Get prayer request statistics
  Future<Map<String, dynamic>> getPrayerStats() async {
    try {
      final totalRequests = await _client.from('prayer_requests').select('id').count();
      final activeRequests = await _client
          .from('prayer_requests')
          .select('id')
          .eq('status', 'active')
          .count();
      final answeredRequests = await _client
          .from('prayer_requests')
          .select('id')
          .eq('status', 'answered')
          .count();

      return {
        'total_requests': totalRequests.count,
        'active_requests': activeRequests.count,
        'answered_requests': answeredRequests.count,
      };
    } catch (e) {
      throw Exception('Failed to fetch prayer stats: $e');
    }
  }
}
