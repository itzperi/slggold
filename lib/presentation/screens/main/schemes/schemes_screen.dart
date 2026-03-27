import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/services/database_service.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/registration_provider.dart';

class SchemesScreen extends ConsumerStatefulWidget {
  const SchemesScreen({super.key});

  @override
  ConsumerState<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends ConsumerState<SchemesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2);
  
  double _gstRate = 3.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadGst();
  }
  
  Future<void> _loadGst() async {
    final db = ref.read(databaseServiceProvider);
    final rate = await db.getCurrentGstRate();
    if (mounted) setState(() => _gstRate = rate);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCalculatorBottomSheet(Map<String, dynamic> scheme, double livePrice) {
    double monthly = (scheme['min_amount'] as num).toDouble();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final months = scheme['duration_months'] as int;
            final totalInvested = monthly * months;
            final gstAmount = monthly * (_gstRate / 100);
            final netMonthly = monthly - gstAmount;
            
            // Assume live price stays exactly same over 11 months for estimation
            final estimatedGrams = (netMonthly / livePrice) * months;

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Color(0xFFFAFAFA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(width: 48, height: 4, decoration: BoxDecoration(color: const Color(0xFFE8E8E8), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 24),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(scheme['name'], style: const TextStyle(fontFamily: 'CormorantGaramond', fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
                          const SizedBox(height: 8),
                          Text(scheme['description'], style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, color: Colors.grey, height: 1.5)),
                          const SizedBox(height: 32),
                          
                          // Input Box
                          const Text('Monthly Investment', style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFD4A017)),
                            ),
                            child: Row(
                              children: [
                                const Text('â‚¹', style: TextStyle(fontFamily: 'DMMono', fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF795900))),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: monthly.toInt().toString(),
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(fontFamily: 'DMMono', fontSize: 24, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(border: InputBorder.none),
                                    onChanged: (val) {
                                      final parsed = double.tryParse(val);
                                      if (parsed != null && parsed > 0) {
                                        setModalState(() => monthly = parsed);
                                      }
                                    },
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Calculation Card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E0A3C),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                _buildCalcRow('Total Duration', '$months Months', isLight: true),
                                const Divider(color: Colors.white24, height: 32),
                                _buildCalcRow('Gross Total (Monthly Ã— 11)', _currencyFmt.format(totalInvested).replaceAll('.00',''), isLight: true),
                                const SizedBox(height: 12),
                                _buildCalcRow('GST Deduction ($_gstRate%)', '-${_currencyFmt.format(gstAmount * months).replaceAll('.00','')}', isLight: true, isRed: true),
                                const Divider(color: Colors.white24, height: 32),
                                _buildCalcRow('Est. Grams Accumulated', '${estimatedGrams.toStringAsFixed(3)}g', isLight: true, highlight: true),
                                const SizedBox(height: 8),
                                const Text('*Based on today\'s flat rate. Actual grams will fluctuate monthly.', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, color: Colors.white54, fontStyle: FontStyle.italic)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Sticky Bottom
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE8E8E8))),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: monthly < (scheme['min_amount'] as num).toDouble() 
                          ? null 
                          : () {
                          // TODO: Complete Enrollment
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enrollment Flow Triggered')));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A1C1C),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Proceed to Enroll', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  )
                ],
              ),
            );
          }
        );
      }
    );
  }

  Widget _buildCalcRow(String label, String value, {bool isLight = false, bool highlight = false, bool isRed = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontFamily: 'DMSans', fontSize: 14, color: isLight ? Colors.white70 : const Color(0xFF78716C))),
        Text(value, style: TextStyle(
          fontFamily: 'DMMono', 
          fontSize: highlight ? 20 : 14, 
          fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
          color: isRed ? Colors.red[300] : (highlight ? const Color(0xFFF5C842) : (isLight ? Colors.white : const Color(0xFF1A1C1C)))
        )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: const Text('Schemes', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8)))),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1A1C1C),
              unselectedLabelColor: const Color(0xFF9CA3AF),
              labelStyle: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold),
              indicatorColor: const Color(0xFFD4A017),
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Available'),
                Tab(text: 'My Active'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAvailableTab(),
          _buildActiveTab(),
        ],
      ),
    );
  }

  Widget _buildAvailableTab() {
    final schemesAsync = ref.watch(activeSchemesProvider);
    final goldPriceAsync = ref.watch(liveGoldPriceProvider);
    final goldPrice = (goldPriceAsync.value?['price_per_gram_inr'] as num?)?.toDouble() ?? 7000.0;

    return schemesAsync.when(
      data: (schemes) {
        if (schemes.isEmpty) {
          return const Center(child: Text('No schemes available to enroll.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: schemes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 24),
          itemBuilder: (context, index) {
            final scheme = schemes[index];
            final minAmount = _currencyFmt.format(scheme['min_amount']).replaceAll('.00', '');

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8E8E8)),
                boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (scheme['is_featured'] == true)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFDFA0),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      alignment: Alignment.center,
                      child: const Text('RECOMMENDED PLAN', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2.0, color: Color(0xFF795900))),
                    ),
                    
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(color: const Color(0xFFFAFAFA), borderRadius: BorderRadius.circular(16)),
                              child: const Icon(Icons.shield_outlined, color: Color(0xFFD4A017), size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(scheme['name'], style: const TextStyle(fontFamily: 'CormorantGaramond', fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
                                  const SizedBox(height: 4),
                                  Text('${scheme['duration_months']} Months Duration', style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('MINIMUM', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
                                  const SizedBox(height: 4),
                                  Text('$minAmount/mo', style: const TextStyle(fontFamily: 'DMMono', fontSize: 16, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 32, color: const Color(0xFFE8E8E8)),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('BENEFIT', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
                                    const SizedBox(height: 4),
                                    Text(scheme['bonus_description'] ?? 'No Bonus', style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => _showCalculatorBottomSheet(scheme, goldPrice),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF1A1C1C)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Calculate & Enroll', style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildActiveTab() {
     final enrollmentsAsync = ref.watch(customerEnrollmentsProvider);
     
     return enrollmentsAsync.when(
       data: (enrollments) {
          if (enrollments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No Active Schemes', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _tabController.animateTo(0),
                    child: const Text('Browse Available Schemes', style: TextStyle(color: Color(0xFF795900))),
                  )
                ],
              ),
            );
          }
          // Just reuse a simple list view referencing the same card from Portfolio 
          // (or a simpler version, Portfolio handles the heavy lifting).
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: enrollments.length,
            itemBuilder: (context, index) {
              final e = enrollments[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC8860A)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium, color: Color(0xFFC8860A), size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e['schemes']?['name'] ?? 'Gold Plan', style: const TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('â‚¹${e['monthly_amount']}/mo â€¢ ${e['months_paid']} of 12 paid', style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const Text('Manage', style: TextStyle(color: Color(0xFFC8860A), fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              );
            },
          );
       },
       loading: () => const Center(child: CircularProgressIndicator()),
       error: (e, st) => Center(child: Text('Error: $e')),
     );
  }
}
