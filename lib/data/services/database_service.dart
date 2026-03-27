import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final databaseServiceProvider = Provider((ref) => DatabaseService(Supabase.instance.client));

class DatabaseService {
  final SupabaseClient _client;
  DatabaseService(this._client);

  // ==========================================
  // REAL-TIME STREAMS
  // ==========================================

  /// Stream active schemes ordered by display_order
  Stream<List<Map<String, dynamic>>> streamActiveSchemes() {
    return _client
        .from('schemes')
        .stream(primaryKey: ['id'])
        .eq('is_active', true)
        .order('display_order', ascending: true);
  }

  /// Stream enrollments for a specific customer
  Stream<List<Map<String, dynamic>>> streamCustomerEnrollments(String customerId) {
    return _client
        .from('enrollments')
        .stream(primaryKey: ['id'])
        .eq('customer_id', customerId);
  }

  /// Stream latest gold price cache row
  Stream<Map<String, dynamic>?> streamLatestGoldPrice() {
    return _client
        .from('metal_price_cache')
        .stream(primaryKey: ['id'])
        .eq('metal', 'gold')
        .order('fetched_at', ascending: false)
        .limit(1)
        .map((rows) => rows.isNotEmpty ? rows.first : null);
  }

  /// Stream latest silver price cache row
  Stream<Map<String, dynamic>?> streamLatestSilverPrice() {
    return _client
        .from('metal_price_cache')
        .stream(primaryKey: ['id'])
        .eq('metal', 'silver')
        .order('fetched_at', ascending: false)
        .limit(1)
        .map((rows) => rows.isNotEmpty ? rows.first : null);
  }

  /// Stream recent transactions (10 limit) for Admin Dashboard
  Stream<List<Map<String, dynamic>>> streamAllRecentTransactions() {
    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(10);
  }

  /// Stream unread notifications count for customer
  Stream<int> streamUnreadNotificationCount(String customerId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('customer_id', customerId)
        .map((rows) => rows.where((r) => r['is_read'] == false).length);
  }

  // ==========================================
  // CUSTOMER ONE-TIME QUERIES
  // ==========================================

  /// Get recent activity for home/portfolio limits to [limit]
  Future<List<Map<String, dynamic>>> getCustomerRecentTransactions(String customerId, {int limit = 3}) async {
    final res = await _client
        .from('transactions')
        .select('''
          *,
          schemes (name)
        ''')
        .eq('customer_id', customerId)
        .order('created_at', ascending: false)
        .limit(limit);
    return res;
  }
  
  /// Get full transaction history with optional filters
  Future<List<Map<String, dynamic>>> getCustomerTransactionHistory(String customerId, {String? metalFilter}) async {
    var query = _client
        .from('transactions')
        .select('''
          *,
          schemes (name)
        ''')
        .eq('customer_id', customerId);
        
    if (metalFilter != null) {
      query = query.eq('metal_type', metalFilter);
    }
    
    return await query.order('created_at', ascending: false);
  }

  /// Get portfolio total aggregate quickly
  Future<Map<String, dynamic>> getCustomerPortfolioTotals(String customerId) async {
    final result = await _client
        .from('enrollments')
        .select('total_gold_grams, total_silver_grams, total_gross_invested')
        .eq('customer_id', customerId);
    
    double totalGold = 0;
    double totalSilver = 0;
    double totalInvested = 0;
    
    for (var row in result) {
      totalGold += (row['total_gold_grams'] as num?)?.toDouble() ?? 0;
      totalSilver += (row['total_silver_grams'] as num?)?.toDouble() ?? 0;
      totalInvested += (row['total_gross_invested'] as num?)?.toDouble() ?? 0;
    }
    
    return {
      'total_gold': totalGold,
      'total_silver': totalSilver,
      'total_invested': totalInvested,
    };
  }
  
  /// Get current GST Rate
  Future<double> getCurrentGstRate() async {
    final List<dynamic> res = await _client
        .from('gst_settings')
        .select('rate')
        .order('effective_from', ascending: false)
        .limit(1);
    if (res.isNotEmpty) {
      return (res.first['rate'] as num).toDouble();
    }
    return 3.0; // Fallback default
  }

  // ==========================================
  // ADMIN QUERIES & MUTATIONS
  // ==========================================
  
  Future<Map<String, dynamic>> getAdminKpis() async {
    final customerCountRes = await _client.from('profiles').select('id').eq('role', 'customer').eq('is_suspended', false).count(CountOption.exact);
    final activeSchemesRes = await _client.from('schemes').select('id').eq('is_active', true).count(CountOption.exact);
    
    final enrollmentsRes = await _client.from('enrollments').select('total_gross_invested');
    double aum = 0;
    for (var e in enrollmentsRes) {
      aum += (e['total_gross_invested'] as num?)?.toDouble() ?? 0;
    }
    
    // Today's collections
    final today = DateTime.now().toIso8601String().split('T')[0];
    final txRes = await _client.from('transactions').select('gross_amount, transaction_type').gte('created_at', '${today}T00:00:00Z');
    
    double todaysCollections = 0;
    for (var t in txRes) {
      if (t['transaction_type'] == 'investment' || t['transaction_type'] == 'direct_purchase') {
        todaysCollections += (t['gross_amount'] as num?)?.toDouble() ?? 0;
      }
    }
    
    return {
      'total_customers': customerCountRes.count,
      'aum': aum,
      'todays_collections': todaysCollections,
      'active_schemes': activeSchemesRes.count,
    };
  }

  // Admin Scheme Mgmt
  Future<void> createScheme(Map<String, dynamic> schemeData) async {
    await _client.from('schemes').insert({
      ...schemeData,
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<void> updateScheme(String schemeId, Map<String, dynamic> updates) async {
    await _client.from('schemes').update(updates).eq('id', schemeId);
  }

  Future<void> toggleSchemeStatus(String schemeId, bool isActive) async {
    await _client.from('schemes').update({'is_active': isActive}).eq('id', schemeId);
  }
  
  // Admin Customer Mgmt
  Future<List<Map<String, dynamic>>> searchCustomers(String query) async {
    if (query.isEmpty) {
      return await _client.from('profiles').select('*').eq('role', 'customer').order('created_at', ascending: false).limit(50);
    }
    return await _client.from('profiles')
        .select('*')
        .eq('role', 'customer')
        .or('full_name.ilike.%$query%,username.ilike.%$query%,mobile_number.ilike.%$query%')
        .order('created_at', ascending: false);
  }
  
  Future<void> updateCustomerSuspension(String customerId, bool isSuspended) async {
    await _client.from('profiles').update({'is_suspended': isSuspended}).eq('id', customerId);
  }
  
  // Admin GST
  Future<void> updateGstRate(double newRate, String reason) async {
    await _client.from('gst_settings').insert({
      'rate': newRate,
      'reason': reason,
      'changed_by': _client.auth.currentUser?.id,
    });
  }
}
