import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../../../data/services/database_service.dart';

class AdminSchemeListScreen extends ConsumerWidget {
  const AdminSchemeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schemesAsync = ref.watch(activeSchemesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Schemes', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/admin/schemes/create'),
        backgroundColor: const Color(0xFF1E0A3C),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Scheme', style: TextStyle(color: Colors.white, fontFamily: 'DMSans', fontWeight: FontWeight.bold)),
      ),
      body: schemesAsync.when(
        data: (schemes) {
          if (schemes.isEmpty) {
            return const Center(child: Text('No active schemes found.', style: TextStyle(color: Colors.grey)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: schemes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final scheme = schemes[index];
              final isActive = scheme['is_active'] == true;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                  boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 4, offset: Offset(0, 2))],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.local_offer, color: isActive ? Colors.green : Colors.grey),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(scheme['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold))),
                                Switch(
                                  value: isActive,
                                  activeColor: const Color(0xFFC8860A),
                                  onChanged: (val) async {
                                    await ref.read(databaseServiceProvider).toggleSchemeStatus(scheme['id'], val);
                                  },
                                )
                              ],
                            ),
                            Text('${scheme['duration_months']} Months â€¢ Min â‚¹${scheme['min_amount']}', style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
