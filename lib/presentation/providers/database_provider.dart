import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/database_service.dart';
import 'registration_provider.dart';

// Live Prices
final liveGoldPriceProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.streamLatestGoldPrice();
});

final liveSilverPriceProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.streamLatestSilverPrice();
});

// Active Schemes Carousel
final activeSchemesProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.streamActiveSchemes();
});

// Customer's Enrollments
final customerEnrollmentsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final profile = ref.watch(currentProfileProvider);
  if (profile == null || profile['id'] == null) return const Stream.empty();
  
  final db = ref.watch(databaseServiceProvider);
  return db.streamCustomerEnrollments(profile['id']);
});

// Unread Notifications Count
final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final profile = ref.watch(currentProfileProvider);
  if (profile == null || profile['id'] == null) return const Stream.empty();
  
  final db = ref.watch(databaseServiceProvider);
  return db.streamUnreadNotificationCount(profile['id']);
});

// Admin Live Ticker (Recent Transactions)
final adminRecentTransactionsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.streamAllRecentTransactions();
});
