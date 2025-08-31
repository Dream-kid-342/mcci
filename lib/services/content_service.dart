import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class ContentService {
  static ContentService? _instance;
  static ContentService get instance => _instance ??= ContentService._();
  ContentService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Get published content by type
  Future<List<Map<String, dynamic>>> getContentByType(
      String contentType) async {
    try {
      final response = await _client
          .from('content')
          .select('*, user_profiles!content_author_id_fkey(full_name)')
          .eq('content_type', contentType)
          .eq('status', 'published')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch content: $e');
    }
  }

  // Get all published content
  Future<List<Map<String, dynamic>>> getAllPublishedContent() async {
    try {
      final response = await _client
          .from('content')
          .select('*, user_profiles!content_author_id_fkey(full_name)')
          .eq('status', 'published')
          .order('created_at', ascending: false)
          .limit(20);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch content: $e');
    }
  }

  // Create new content (admin only)
  Future<Map<String, dynamic>> createContent({
    required String title,
    required String content,
    required String contentType,
    String? featuredImageUrl,
    DateTime? publishDate,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('content')
          .insert({
            'title': title,
            'content': content,
            'content_type': contentType,
            'author_id': user.id,
            'featured_image_url': featuredImageUrl,
            'publish_date': publishDate?.toIso8601String(),
            'status': 'published',
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to create content: $e');
    }
  }

  // Update content
  Future<Map<String, dynamic>> updateContent({
    required String id,
    required String title,
    required String content,
    String? featuredImageUrl,
    String? status,
  }) async {
    try {
      final response = await _client
          .from('content')
          .update({
            'title': title,
            'content': content,
            'featured_image_url': featuredImageUrl,
            'status': status,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to update content: $e');
    }
  }

  // Delete content
  Future<void> deleteContent(String id) async {
    try {
      await _client.from('content').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete content: $e');
    }
  }

  // Get content statistics
  Future<Map<String, int>> getContentStats() async {
    try {
      final sermonData = await _client
          .from('content')
          .select('id')
          .eq('content_type', 'sermon')
          .count();

      final devotionalData = await _client
          .from('content')
          .select('id')
          .eq('content_type', 'devotional')
          .count();

      final magazineData = await _client
          .from('content')
          .select('id')
          .eq('content_type', 'magazine')
          .count();

      final announcementData = await _client
          .from('content')
          .select('id')
          .eq('content_type', 'announcement')
          .count();

      return {
        'sermons': sermonData.count,
        'devotionals': devotionalData.count,
        'magazines': magazineData.count,
        'announcements': announcementData.count,
      };
    } catch (e) {
      throw Exception('Failed to fetch content stats: $e');
    }
  }
}
