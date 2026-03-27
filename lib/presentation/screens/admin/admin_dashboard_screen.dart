import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/database_provider.dart';
import '../../../../data/services/database_service.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final _currencyFmt = NumberFormat.compactCurrency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2);
  
  Map<String, dynamic>? _kpis;

  @override
  void initState() {
    super.initState();
    _loadKpis();
  }

  Future<void> _loadKpis() async {
    final db = ref.read(databaseServiceProvider);
    final kpis = await db.getAdminKpis();
    if (mounted) setState(() => _kpis = kpis);
  }

  @override
  Widget build(BuildContext context) {
    final recentTxAsync = ref.watch(adminRecentTransactionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Admin Console', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings, color: Colors.grey),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadKpis,
        color: const Color(0xFF1E0A3C),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildKpiGrid(),
              const SizedBox(height: 32),
              
              // Live Ticker Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('LIVE TRANSACTION TICKER', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        children: [
                          Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          const Text('LIVE', style: TextStyle(fontFamily: 'DMMono', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Live Ticker List
              recentTxAsync.when(
                data: (txs) {
                  if (txs.isEmpty) {
                    return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No recent transactions')));
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: txs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final tx = txs[index];
                      final isDebit = tx['transaction_type'] == 'investment' || tx['transaction_type'] == 'direct_purchase';
                      final color = isDebit ? const Color(0xFF2E7D32) : const Color(0xFFC8860A);
                      final prefix = isDebit ? '+' : '-';
                      final date = DateTime.parse(tx['created_at']).toLocal();

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE8E8E8)),
                        ),
                        child: Row(
                          children: [
                            Container(width: 4, height: 40, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tx['id'].toString().substring(0, 8).toUpperCase(), style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, fontWeight: FontWeight.bold)),
                                  Text(DateFormat('hh:mm:ss a').format(date), style: const TextStyle(fontFamily: 'DMMono', fontSize: 10, color: Colors.grey)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('$prefix${NumberFormat.currency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2).format(tx['gross_amount']).replaceAll('.00', '')}', style: TextStyle(fontFamily: 'DMMono', fontSize: 14, fontWeight: FontWeight.bold, color: color)),
                                Text('${tx['grams_purchased']}g ${tx['metal_type']}', style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, color: Colors.grey)),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('Error: $e')),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiGrid() {
    if (_kpis == null) {
      return const SizedBox(height: 180, child: Center(child: CircularProgressIndicator()));
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildKpiCard('Total AUM', _currencyFmt.format(_kpis!['aum']), Icons.account_balance, const Color(0xFF1E0A3C), Colors.white),
        _buildKpiCard('Today\'s Trxn', _currencyFmt.format(_kpis!['todays_collections']), Icons.trending_up, const Color(0xFFFAFAFA), const Color(0xFF1A1C1C)),
        _buildKpiCard('Active Users', _kpis!['total_customers'].toString(), Icons.people_outline, const Color(0xFFFAFAFA), const Color(0xFF1A1C1C)),
        _buildKpiCard('Active Schemes', _kpis!['active_schemes'].toString(), Icons.local_offer_outlined, const Color(0xFFFAFAFA), const Color(0xFF1A1C1C)),
      ],
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color bgColor, Color fgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: bgColor == const Color(0xFFFAFAFA) ? Border.all(color: const Color(0xFFE8E8E8)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: fgColor.withValues(alpha: 0.7), letterSpacing: 0.5)),
              Icon(icon, color: fgColor.withValues(alpha: 0.5), size: 16),
            ],
          ),
          Text(value, style: TextStyle(fontFamily: 'DMMono', fontSize: 24, fontWeight: FontWeight.bold, color: fgColor, letterSpacing: -0.5)),
        ],
      ),
    );
  }
}
