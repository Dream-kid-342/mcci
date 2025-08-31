import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

class DonationService {
  static DonationService? _instance;
  static DonationService get instance => _instance ??= DonationService._();
  DonationService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  // Get user's donations
  Future<List<Map<String, dynamic>>> getUserDonations() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('donations')
          .select()
          .eq('donor_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch donations: $e');
    }
  }

  // Record new donation
  Future<Map<String, dynamic>> recordDonation({
    required double amount,
    required String donationType,
    required String paymentMethod,
    String? transactionId,
    String? notes,
    bool isAnonymous = false,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client
          .from('donations')
          .insert({
            'donor_id': user.id,
            'amount': amount,
            'donation_type': donationType,
            'payment_method': paymentMethod,
            'transaction_id': transactionId,
            'notes': notes,
            'is_anonymous': isAnonymous,
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to record donation: $e');
    }
  }

  // Get donation statistics for admin
  Future<Map<String, dynamic>> getDonationStats() async {
    try {
      // Get total donations by type
      final titheData = await _client
          .from('donations')
          .select('amount')
          .eq('donation_type', 'Tithe');

      final offeringData = await _client
          .from('donations')
          .select('amount')
          .eq('donation_type', 'Offering');

      final developmentData = await _client
          .from('donations')
          .select('amount')
          .eq('donation_type', 'Development');

      // Calculate totals
      double titheTotal =
          titheData.fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));
      double offeringTotal =
          offeringData.fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));
      double developmentTotal = developmentData.fold(
          0.0, (sum, item) => sum + (item['amount'] ?? 0.0));

      // Get today's donations
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);

      final todayData = await _client
          .from('donations')
          .select('amount')
          .gte('created_at', todayStart.toIso8601String());

      double todayTotal =
          todayData.fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));

      // Get total donor count
      final donorData =
          await _client.from('donations').select('donor_id').count();

      return {
        'tithe_amount': titheTotal,
        'offering_amount': offeringTotal,
        'development_amount': developmentTotal,
        'total_amount': titheTotal + offeringTotal + developmentTotal,
        'today_donations': todayTotal,
        'total_donors': donorData.count,
      };
    } catch (e) {
      throw Exception('Failed to fetch donation stats: $e');
    }
  }

  // Get all donations for admin
  Future<List<Map<String, dynamic>>> getAllDonations({int limit = 50}) async {
    try {
      final response = await _client
          .from('donations')
          .select('*, user_profiles!donations_donor_id_fkey(full_name, email)')
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch all donations: $e');
    }
  }

  // Get donation trends (last 7 days)
  Future<List<Map<String, dynamic>>> getDonationTrends() async {
    try {
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));

      final response = await _client
          .from('donations')
          .select('amount, donation_type, created_at')
          .gte('created_at', sevenDaysAgo.toIso8601String())
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch donation trends: $e');
    }
  }
}
