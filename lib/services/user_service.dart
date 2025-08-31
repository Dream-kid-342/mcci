import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class UserService {
  static UserService? _instance;
  static UserService get instance => _instance ??= UserService._();
  UserService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      final response = await _client
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .single();

      return response;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Update user profile
  Future<Map<String, dynamic>> updateUserProfile({
    required String fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('user_profiles')
          .update({
            'full_name': fullName,
            'phone': phone,
            'avatar_url': avatarUrl,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Get user statistics for admin
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final totalUsers = await _client.from('user_profiles').select('id').count();
      final activeUsers = await _client
          .from('user_profiles')
          .select('id')
          .eq('is_active', true)
          .count();
      final blockedUsers = await _client
          .from('user_profiles')
          .select('id')
          .eq('is_active', false)
          .count();

      return {
        'total_users': totalUsers.count,
        'active_users': activeUsers.count,
        'blocked_users': blockedUsers.count,
      };
    } catch (e) {
      throw Exception('Failed to fetch user stats: $e');
    }
  }

  // Get all users for admin
  Future<List<Map<String, dynamic>>> getAllUsers({int limit = 50}) async {
    try {
      final response = await _client
          .from('user_profiles')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final response = await _client
          .from('user_profiles')
          .select('id')
          .eq('email', email)
          .count();

      return response.count > 0;
    } catch (e) {
      return false;
    }
  }

  // Check if phone exists
  Future<bool> phoneExists(String phone) async {
    try {
      final response = await _client
          .from('user_profiles')
          .select('id')
          .eq('phone', phone)
          .count();

      return response.count > 0;
    } catch (e) {
      return false;
    }
  }
}
