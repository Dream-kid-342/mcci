import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class ChatService {
  static ChatService? _instance;
  static ChatService get instance => _instance ??= ChatService._();
  ChatService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Get chat messages for a livestream
  Future<List<Map<String, dynamic>>> getChatMessages(String livestreamId) async {
    try {
      final response = await _client
          .from('chat_messages')
          .select('*, user_profiles!chat_messages_user_id_fkey(full_name, avatar_url)')
          .eq('livestream_id', livestreamId)
          .order('created_at', ascending: true)
          .limit(100);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch chat messages: $e');
    }
  }

  // Send a chat message
  Future<Map<String, dynamic>> sendMessage({
    required String livestreamId,
    required String content,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('chat_messages')
          .insert({
            'livestream_id': livestreamId,
            'user_id': user.id,
            'content': content,
          })
          .select('*, user_profiles!chat_messages_user_id_fkey(full_name, avatar_url)')
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Subscribe to chat messages for real-time updates
  RealtimeChannel subscribeToChat(String livestreamId, Function(Map<String, dynamic>) callback) {
    return _client
        .channel('chat-$livestreamId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'livestream_id',
            value: livestreamId,
          ),
          callback: (payload) => callback(payload.newRecord),
        )
        .subscribe();
  }

  // Get chat statistics
  Future<Map<String, dynamic>> getChatStats(String livestreamId) async {
    try {
      final totalMessages = await _client
          .from('chat_messages')
          .select('id')
          .eq('livestream_id', livestreamId)
          .count();

      final uniqueUsers = await _client
          .from('chat_messages')
          .select('user_id')
          .eq('livestream_id', livestreamId);

      final uniqueUserCount = uniqueUsers.map((msg) => msg['user_id']).toSet().length;

      return {
        'total_messages': totalMessages.count,
        'unique_users': uniqueUserCount,
      };
    } catch (e) {
      throw Exception('Failed to fetch chat stats: $e');
    }
  }
}
