import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/services/database_service.dart';
import '../../../providers/registration_provider.dart';

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends ConsumerState<TransactionHistoryScreen> {
  final _currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2);
  final _filterOptions = ['All', 'Gold', 'Silver', 'Schemes'];
  String _selectedFilter = 'All';

  Future<List<Map<String, dynamic>>> _fetchTransactions() async {
    final profile = ref.read(currentProfileProvider);
    if (profile == null) return [];
    
    final db = ref.read(databaseServiceProvider);
    
    String? metalFilter;
    if (_selectedFilter == 'Gold') metalFilter = 'gold';
    if (_selectedFilter == 'Silver') metalFilter = 'silver';
    
    // For "Schemes", we could do a custom logic, but let's keep it simple
    final txs = await db.getCustomerTransactionHistory(profile['id'], metalFilter: metalFilter);
    return txs;
  }

  void _showReceiptBottomSheet(Map<String, dynamic> tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final date = DateTime.parse(tx['created_at']).toLocal();
        final isGold = tx['metal_type'] == 'gold';
        final isDebit = tx['transaction_type'] == 'investment' || tx['transaction_type'] == 'direct_purchase';
        
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 48, height: 4, decoration: BoxDecoration(color: const Color(0xFFE8E8E8), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              // Icon
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: isGold ? const Color(0xFFF5C842).withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(isGold ? Icons.monetization_on : Icons.toll, color: isGold ? const Color(0xFFC8860A) : Colors.grey[700], size: 32),
              ),
              const SizedBox(height: 16),
              const Text('Transaction Successful', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 4),
              Text(_currencyFmt.format(tx['gross_amount']), style: const TextStyle(fontFamily: 'DMMono', fontSize: 36, fontWeight: FontWeight.bold)),
              Text(DateFormat('MMMM dd, yyyy â€¢ hh:mm a').format(date), style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 32),
              
              // Receipt Details
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                ),
                child: Column(
                  children: [
                    _buildReceiptRow('Transaction ID', tx['id'].toString().substring(0, 8).toUpperCase(), isCopyable: true),
                    const Divider(color: Color(0xFFE8E8E8), height: 32),
                    _buildReceiptRow('Type', tx['schemes']?['name'] ?? 'Direct Purchase'),
                    const SizedBox(height: 16),
                    _buildReceiptRow('Metal Rate', '${_currencyFmt.format(tx['metal_price_per_gram'])}/g'),
                    const SizedBox(height: 16),
                    _buildReceiptRow('Quantity', '${tx['grams_purchased']} Grams', highlight: true),
                    const Divider(color: Color(0xFFE8E8E8), height: 32),
                    _buildReceiptRow('Amount', _currencyFmt.format(tx['net_amount'])),
                    const SizedBox(height: 12),
                    _buildReceiptRow('GST (${tx['gst_rate']}%)', _currencyFmt.format(tx['gst_amount'])),
                    const SizedBox(height: 12),
                    _buildReceiptRow('Total Paid', _currencyFmt.format(tx['gross_amount']), isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download, color: Color(0xFF795900)),
                  label: const Text('Download Invoice', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF795900))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFDFA0),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ]
          ),
        );
      }
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isCopyable = false, bool highlight = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, color: Color(0xFF78716C))),
        Row(
          children: [
            Text(value, style: TextStyle(
              fontFamily: 'DMMono', 
              fontSize: 14, 
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: highlight ? const Color(0xFF795900) : const Color(0xFF1A1C1C)
            )),
            if (isCopyable) ...[
              const SizedBox(width: 8),
              const Icon(Icons.copy, size: 14, color: Colors.grey),
            ]
          ],
        )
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
        title: const Text('History', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8))),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final option = _filterOptions[index];
                final isSelected = option == _selectedFilter;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedFilter = option);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1E0A3C) : const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? const Color(0xFF1E0A3C) : const Color(0xFFE8E8E8)),
                    ),
                    child: Text(
                      option,
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : const Color(0xFF4F4634),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFD4A017)));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final txs = snapshot.data ?? [];
          if (txs.isEmpty) {
            return const Center(
              child: Text(
                'No transactions found.',
                style: TextStyle(fontFamily: 'DMSans', fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // Group by Month
          final grouped = <String, List<Map<String, dynamic>>>{};
          for (var tx in txs) {
            final date = DateTime.parse(tx['created_at']).toLocal();
            final monthStr = DateFormat('MMMM yyyy').format(date);
            if (!grouped.containsKey(monthStr)) {
              grouped[monthStr] = [];
            }
            grouped[monthStr]!.add(tx);
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: grouped.keys.length,
            itemBuilder: (context, index) {
              final month = grouped.keys.elementAt(index);
              final monthTxs = grouped[month]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: Text(month.toUpperCase(), style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE8E8E8)),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: monthTxs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE8E8E8)),
                      itemBuilder: (context, txIndex) {
                        final tx = monthTxs[txIndex];
                        final isGold = tx['metal_type'] == 'gold';
                        final date = DateTime.parse(tx['created_at']).toLocal();
                        final isDebit = tx['transaction_type'] == 'investment' || tx['transaction_type'] == 'direct_purchase';
                        final color = isDebit ? const Color(0xFF1E0A3C) : const Color(0xFF2E7D32);
                        final prefix = isDebit ? '-' : '+';

                        return InkWell(
                          onTap: () => _showReceiptBottomSheet(tx),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFAFAFA),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(isGold ? Icons.monetization_on : Icons.toll, color: isGold ? const Color(0xFFC8860A) : Colors.grey[700]),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(tx['schemes']?['name'] ?? 'Gold Purchase', style: const TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold)),
                                      Text('${DateFormat('MMM dd â€¢ hh:mm a').format(date)} | ${tx['grams_purchased']}g', style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('$prefix${_currencyFmt.format(tx['gross_amount']).replaceAll('.00', '')}', style: TextStyle(fontFamily: 'DMMono', fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                                    const Text('SUCCESS', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green, letterSpacing: 1.0)),
                                  ],
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  )
                ],
              );
            },
          );
        },
      ),
    );
  }
}
