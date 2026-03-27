import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/registration_provider.dart';
import '../../../../data/services/database_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2);
  final _gramFmt = NumberFormat('###,##0.000', 'en_US');
  
  Map<String, dynamic>? _portfolioTotals;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPortfolio();
    });
  }

  Future<void> _loadPortfolio() async {
    final profile = ref.read(currentProfileProvider);
    if (profile == null) return;
    
    final db = ref.read(databaseServiceProvider);
    final totals = await db.getCustomerPortfolioTotals(profile['id']);
    if (mounted) {
      setState(() {
        _portfolioTotals = totals;
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);
    final name = profile?['full_name']?.split(' ').first ?? 'User';
    
    final unreadCountAsync = ref.watch(unreadNotificationsCountProvider);
    final unreadCount = unreadCountAsync.value ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 70,
        title: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFF5C842).withValues(alpha: 0.3)),
                color: const Color(0xFFEEEEEE),
              ),
              child: const Icon(Icons.person, color: Colors.grey),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${_getGreeting()}, $name ðŸ‘‹',
                style: const TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF795900),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(unreadCount.toString()),
              backgroundColor: Colors.red,
              child: const Icon(Icons.notifications_outlined, color: Color(0xFF9CA3AF), size: 28),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFFD4A017),
        onRefresh: _loadPortfolio,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildMarketPulseSection(ref),
              const SizedBox(height: 32),
              _buildPortfolioGlance(),
              const SizedBox(height: 32),
              _buildSavingsSchemesSection(ref),
              const SizedBox(height: 32),
              _buildRecentActivitySection(profile?['id']),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMarketPulseSection(WidgetRef ref) {
    final goldPriceAsync = ref.watch(liveGoldPriceProvider);
    final silverPriceAsync = ref.watch(liveSilverPriceProvider);

    DateTime? lastUpdate;
    if (goldPriceAsync.value != null) {
      lastUpdate = DateTime.parse(goldPriceAsync.value!['fetched_at']);
    } else if (silverPriceAsync.value != null) {
      lastUpdate = DateTime.parse(silverPriceAsync.value!['fetched_at']);
    }
    
    String updatedText = 'Connecting...';
    if (lastUpdate != null) {
      updatedText = 'Updated ${DateFormat('h:mm a').format(lastUpdate.toLocal())}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('MARKET PULSE', style: TextStyle(fontFamily: 'DMMono', fontSize: 10, letterSpacing: 2.0, color: Color(0xFF817662))),
                  SizedBox(height: 4),
                  Text('Live Prices', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE8E8E8), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: const BoxDecoration(color: Color(0xFFD4A017), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(updatedText, style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF4F4634))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildPriceCard(true, goldPriceAsync.value)),
              const SizedBox(width: 16),
              Expanded(child: _buildPriceCard(false, silverPriceAsync.value)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(bool isGold, Map<String, dynamic>? data) {
    final gradient = isGold
        ? const LinearGradient(colors: [Color(0xFFF5C842), Color(0xFFC8860A)], begin: Alignment.topLeft, end: Alignment.bottomRight)
        : const LinearGradient(colors: [Color(0xFFC0C0C0), Color(0xFF707070)], begin: Alignment.topLeft, end: Alignment.bottomRight);

    final title = isGold ? 'ðŸŸ¡ GOLD 24K' : 'â¬œ SILVER';
    final priceGram = data != null ? _currencyFmt.format((data['price_per_gram_inr'] as num).toDouble()) : 'â‚¹---';
    final priceOz = data != null ? _currencyFmt.format((data['price_per_troy_oz_inr'] as num).toDouble()).replaceAll('.00', '') : 'â‚¹---';
    
    final changePct = data != null ? (data['change_percent'] as num).toDouble() : 0.0;
    final isUp = changePct >= 0;
    final pctString = '${isUp ? 'â†‘' : 'â†“'} ${changePct.abs()}%';

    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
                child: Text(pctString, style: const TextStyle(fontFamily: 'DMMono', fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(priceGram, style: const TextStyle(fontFamily: 'DMMono', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              const Text('per gram', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, color: Colors.white70)),
            ],
          ),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1)))),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(priceOz, style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, color: Colors.white)),
                const SizedBox(width: 4),
                const Text('/ troy oz', style: TextStyle(fontFamily: 'DMSans', fontSize: 9, letterSpacing: 1.0, color: Colors.white70)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPortfolioGlance() {
    double totalGold = 0;
    double totalSilver = 0;
    if (_portfolioTotals != null) {
      totalGold = _portfolioTotals!['total_gold'];
      totalSilver = _portfolioTotals!['total_silver'];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text('Portfolio Glance', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF795900))),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 64,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              _buildGlanceChip('ðŸ¥‡', '${_gramFmt.format(totalGold)}g', 'TOTAL GOLD'),
              const SizedBox(width: 12),
              _buildGlanceChip('â¬œ', '${_gramFmt.format(totalSilver)}g', 'TOTAL SLVR'),
              const SizedBox(width: 12),
              _buildGlanceChip('ðŸ“…', 'Apr 1', 'NEXT PAYMENT'), // hardcoded next payment for now
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGlanceChip(String emoji, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD3C5AE).withValues(alpha: 0.2)),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value, style: const TextStyle(fontFamily: 'DMMono', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
              Text(label, style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, color: Color(0xFF78716C), letterSpacing: 0.5)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSavingsSchemesSection(WidgetRef ref) {
    final schemesAsync = ref.watch(activeSchemesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('Savings Schemes', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 28, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => context.go('/schemes'),
                child: const Text('SEE ALL â†’', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF795900), letterSpacing: 1.0)),
              )
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: schemesAsync.when(
            data: (schemes) {
              if (schemes.isEmpty) {
                return const Center(child: Text('No active schemes currently.'));
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: schemes.length,
                separatorBuilder: (context, index) => const SizedBox(width: 20),
                itemBuilder: (context, index) {
                  final scheme = schemes[index];
                  return _buildSchemeCard(scheme);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFD4A017))),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _buildSchemeCard(Map<String, dynamic> scheme) {
    final isFeatured = scheme['is_featured'] ?? false;
    final minAmount = _currencyFmt.format((scheme['min_amount'] as num).toDouble()).replaceAll('.00', '');
    
    return Container(
      width: 268,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border(left: BorderSide(color: Color(0xFFC8860A), width: 4)),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Stack(
        children: [
          if (isFeatured)
            Positioned(
              top: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFDFA0),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(8)),
                ),
                child: const Text('MOST POPULAR', style: TextStyle(fontFamily: 'DMSans', fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Color(0xFF261A00))),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scheme['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'CormorantGaramond', fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(minAmount, style: const TextStyle(fontFamily: 'DMMono', fontSize: 14, fontWeight: FontWeight.bold)),
                        const Text(' / mo', style: TextStyle(fontFamily: 'DMMono', fontSize: 10, color: Colors.grey)),
                        Container(margin: const EdgeInsets.symmetric(horizontal: 12), width: 1, height: 16, color: Colors.grey.withValues(alpha: 0.3)),
                        Text('${scheme['duration_months']} MONTHS', style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.w500, color: Colors.grey, letterSpacing: 0.5)),
                      ],
                    ),
                    if (scheme['bonus_description'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('"${scheme['bonus_description']}"', style: const TextStyle(fontFamily: 'DMSans', fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF795900), fontWeight: FontWeight.w500)),
                      ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFF5C842), Color(0xFFC8860A)]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text('Start Investing', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, color: Colors.white, size: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivitySection(String? customerId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('Recent Activity', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => context.go('/transactions'),
                child: const Text('VIEW ALL â†’', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF795900), letterSpacing: 1.0)),
              )
            ],
          ),
          const SizedBox(height: 16),
          if (customerId == null)
            const Center(child: CircularProgressIndicator())
          else
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ref.read(databaseServiceProvider).getCustomerRecentTransactions(customerId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFD4A017)));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: const Center(child: Text('No recent transactions', style: TextStyle(color: Colors.grey))),
                  );
                }

                return Column(
                  children: snapshot.data!.map((tx) {
                    final isGold = tx['metal_type'] == 'gold';
                    final isDebit = tx['transaction_type'] == 'investment' || tx['transaction_type'] == 'direct_purchase';
                    final color = isDebit ? const Color(0xFF1E0A3C) : const Color(0xFF2E7D32); // red / green
                    final prefix = isDebit ? '-' : '+';
                    
                    final date = DateTime.parse(tx['created_at']).toLocal();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: isGold ? const Color(0xFFF5C842).withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(isGold ? Icons.monetization_on : Icons.toll, color: isGold ? const Color(0xFFC8860A) : Colors.grey[700], size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx['schemes']?['name'] ?? 'Manual Purchase', style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold)),
                                Text(DateFormat('MMM dd, yyyy â€¢ hh:mm a').format(date), style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('$prefix${_currencyFmt.format(tx['gross_amount'])}', style: TextStyle(fontFamily: 'DMMono', fontSize: 14, fontWeight: FontWeight.bold, color: color)),
                              Text('${isGold ? 'Gold' : 'Silver'} Credit: ${tx['grams_purchased']}g', style: const TextStyle(fontFamily: 'DMSans', fontSize: 9, color: Colors.grey, letterSpacing: -0.5)),
                            ],
                          )
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}
