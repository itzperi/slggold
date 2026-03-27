import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/registration_provider.dart';
import '../../../../data/services/database_service.dart';

class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  final _currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2);
  final _gramFmt = NumberFormat('###,##0.000', 'en_US');
  
  Set<String> _expandedCards = {};

  void _toggleCard(String id) {
    setState(() {
      if (_expandedCards.contains(id)) {
        _expandedCards.remove(id);
      } else {
        _expandedCards.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);
    final enrollmentsAsync = ref.watch(customerEnrollmentsProvider);
    final goldPriceAsync = ref.watch(liveGoldPriceProvider);
    final silverPriceAsync = ref.watch(liveSilverPriceProvider);
    final unreadCountAsync = ref.watch(unreadNotificationsCountProvider);

    final goldPrice = (goldPriceAsync.value?['price_per_gram_inr'] as num?)?.toDouble() ?? 0.0;
    final silverPrice = (silverPriceAsync.value?['price_per_gram_inr'] as num?)?.toDouble() ?? 0.0;
    
    double totalGoldGrams = 0;
    double totalSilverGrams = 0;
    double totalInvested = 0;
    
    if (enrollmentsAsync.value != null) {
      for (var e in enrollmentsAsync.value!) {
        totalGoldGrams += (e['total_gold_grams'] as num?)?.toDouble() ?? 0.0;
        totalSilverGrams += (e['total_silver_grams'] as num?)?.toDouble() ?? 0.0;
        totalInvested += (e['total_gross_invested'] as num?)?.toDouble() ?? 0.0;
      }
    }
    
    final currentPortfolioValue = (totalGoldGrams * goldPrice) + (totalSilverGrams * silverPrice);
    
    // Calculate simple change pct based on gross invested vs current value
    double changePct = 0;
    if (totalInvested > 0) {
      changePct = ((currentPortfolioValue - totalInvested) / totalInvested) * 100;
    }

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
                border: Border.all(color: const Color(0xFFC8860A).withValues(alpha: 0.3)),
                color: const Color(0xFFEEEEEE),
              ),
              child: const Icon(Icons.person, color: Colors.grey),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Good Morning, ${profile?['full_name']?.split(' ').first ?? 'User'} ðŸ‘‹',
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
              isLabelVisible: (unreadCountAsync.value ?? 0) > 0,
              label: Text('${unreadCountAsync.value ?? 0}'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroHeader(currentPortfolioValue, totalGoldGrams, totalSilverGrams, changePct),
            const SizedBox(height: 32),
            _buildMySchemesSection(enrollmentsAsync, goldPrice, silverPrice),
            const SizedBox(height: 32),
            _buildRecentActivitySection(profile?['id']),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(double totalValue, double goldGrams, double silverGrams, double changePct) {
    return Container(
      height: 240,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        image: DecorationImage(
          image: const AssetImage('assets/images/mesh_bg.png'), // placeholder assuming user has one, if not it just falls back to solid
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.white.withValues(alpha: 0.8), BlendMode.lighten),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: Alignment.center,
      child: Container(
        width: double.infinity,
        height: 170,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF795900).withValues(alpha: 0.2)),
          boxShadow: const [BoxShadow(color: Color(0x0F795900), blurRadius: 32, offset: Offset(0, 12))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TOTAL PORTFOLIO VALUE', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2.0, color: Color(0xB3795900))),
                const SizedBox(height: 4),
                Text(_currencyFmt.format(totalValue), style: const TextStyle(fontFamily: 'DMMono', fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C), letterSpacing: -1.0)),
              ],
            ),
            Container(
              padding: const EdgeInsets.only(top: 16),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: const Color(0xFF795900).withValues(alpha: 0.1)))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildMiniStat(const Color(0xFFF5C842), '${_gramFmt.format(goldGrams)}g'),
                      const SizedBox(width: 16),
                      _buildMiniStat(const Color(0xFFD6D3D1), '${_gramFmt.format(silverGrams)}g'),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(changePct >= 0 ? Icons.trending_up : Icons.trending_down, size: 14, color: changePct >= 0 ? const Color(0xFF1B5E20) : Colors.red),
                      const SizedBox(width: 4),
                      Text('${changePct >= 0 ? '+' : ''}${changePct.toStringAsFixed(1)}%', style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: changePct >= 0 ? const Color(0xFF1B5E20) : Colors.red)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(Color dotColor, String text) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontFamily: 'DMMono', fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildMySchemesSection(AsyncValue<List<Map<String, dynamic>>> enrollmentsAsync, double goldPrice, double silverPrice) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text('My Schemes', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4F4634))),
        ),
        const SizedBox(height: 24),
        enrollmentsAsync.when(
          data: (enrollments) {
            if (enrollments.isEmpty) {
              return const Padding(padding: EdgeInsets.symmetric(horizontal: 24), child: Text('You are not enrolled in any schemes yet.'));
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: enrollments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final e = enrollments[index];
                final isExpanded = _expandedCards.contains(e['id']);
                return _buildEnrollmentCard(e, isExpanded, goldPrice, silverPrice);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
        ),
      ],
    );
  }

  Widget _buildEnrollmentCard(Map<String, dynamic> enrollment, bool isExpanded, double goldPrice, double silverPrice) {
    // In a real app we would join schemes table on stream, assuming the DB service joined it or we fetch separately.
    // For this UI mockup, we'll try to use the raw stream data, or fallback names.
    final schemeName = enrollment['schemes']?['name'] ?? 'Gold Savings Plan'; 
    final monthly = _currencyFmt.format((enrollment['monthly_amount'] as num).toDouble()).replaceAll('.00', '');
    final monthsPaid = enrollment['months_paid'] ?? 0;
    final totalMonths = 12; // Ideally from scheme relation
    
    final progressPct = (monthsPaid / totalMonths).clamp(0.0, 1.0);
    final isGold = true; // infer from total_gold_grams > 0 or scheme data
    
    final grams = (enrollment['total_gold_grams'] as num?)?.toDouble() ?? 0.0;
    final currentValue = grams * goldPrice;
    final invested = (enrollment['total_gross_invested'] as num?)?.toDouble() ?? 0.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF795900).withValues(alpha: 0.05)),
        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Header Row
          InkWell(
            onTap: () => _toggleCard(enrollment['id']),
            borderRadius: isExpanded ? const BorderRadius.vertical(top: Radius.circular(20)) : BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFDFA0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.payments_outlined, color: Color(0xFF795900)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(schemeName, style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                children: [
                                  Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                                  const SizedBox(width: 4),
                                  const Text('ACTIVE', style: TextStyle(fontFamily: 'DMSans', fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green, letterSpacing: 1.0)),
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('$monthly/month â€¢ $monthsPaid of $totalMonths months', style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF4F4634))),
                        
                        if (!isExpanded) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progressPct,
                              backgroundColor: const Color(0xFFE8E8E8),
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC8860A)),
                              minHeight: 4,
                            ),
                          )
                        ]
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more, color: const Color(0xFFD4A017)),
                ],
              ),
            ),
          ),
          
          if (isExpanded) ...[
            // Progress Bar Expanded State
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progressPct,
                      backgroundColor: const Color(0xFFE8E8E8),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC8860A)),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${(progressPct * 100).toInt()}% COMPLETED', style: const TextStyle(fontFamily: 'DMMono', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF795900))),
                      Text('${_currencyFmt.format(invested).replaceAll('.00','')} / ${_currencyFmt.format((enrollment['monthly_amount'] * totalMonths)).replaceAll('.00','')}', style: const TextStyle(fontFamily: 'DMMono', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF4F4634))),
                    ],
                  )
                ],
              ),
            ),
            
            // Stats Row
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF9F9F9),
                border: Border.symmetric(horizontal: BorderSide(color: Color(0xFFE8E8E8))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('GOLD ACC.', style: TextStyle(fontFamily: 'DMSans', fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
                        const SizedBox(height: 4),
                        Text('${_gramFmt.format(grams)}g', style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CURRENT VALUE', style: TextStyle(fontFamily: 'DMSans', fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
                        const SizedBox(height: 4),
                        Text(_currencyFmt.format(currentValue).replaceAll('.00',''), style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('INVESTED', style: TextStyle(fontFamily: 'DMSans', fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
                        const SizedBox(height: 4),
                        Text(_currencyFmt.format(invested).replaceAll('.00',''), style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF795900))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Timeline
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PAYMENT TIMELINE', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 2.0)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(totalMonths, (i) {
                      bool isPaid = i < monthsPaid;
                      bool isBonus = i == 11; // 12th dot (index 11) is bonus
                      return Column(
                        children: [
                          if (isBonus)
                            const Icon(Icons.star, color: Color(0xFF795900), size: 14)
                          else
                            Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                color: isPaid ? const Color(0xFF795900) : const Color(0xFFE8E8E8),
                                shape: BoxShape.circle,
                                boxShadow: isPaid ? [const BoxShadow(color: Color(0x66795900), blurRadius: 4)] : null,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text('M${i+1}', style: TextStyle(fontFamily: 'DMMono', fontSize: 8, fontWeight: FontWeight.bold, color: isPaid ? Colors.black : Colors.grey)),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(onPressed: () {}, child: const Text('Contact Support', style: TextStyle(color: Colors.grey, fontSize: 12))),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFC8860A))),
                        child: const Text('Skip This Month', style: TextStyle(color: Color(0xFF795900), fontSize: 12)),
                      ),
                    ],
                  )
                ],
              ),
            )
          ]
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
                child: const Text('VIEW HISTORY', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF795900), letterSpacing: 1.0)),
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
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8E8E8)),
                        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 4, offset: Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 4)],
                            ),
                            child: Icon(isGold ? Icons.monetization_on : Icons.toll, color: isGold ? const Color(0xFFC8860A) : Colors.grey[700], size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx['schemes']?['name'] ?? 'Manual Purchase', style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold)),
                                Text(DateFormat('MMM dd, yyyy â€¢ hh:mm a').format(date), style: const TextStyle(fontFamily: 'DMMono', fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('$prefix${_currencyFmt.format(tx['gross_amount'])}', style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: color)),
                              const Text('SUCCESS', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green, letterSpacing: 1.0)),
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
