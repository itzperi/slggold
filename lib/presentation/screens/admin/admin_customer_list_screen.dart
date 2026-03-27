import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/database_service.dart';

class AdminCustomerListScreen extends ConsumerStatefulWidget {
  const AdminCustomerListScreen({super.key});

  @override
  ConsumerState<AdminCustomerListScreen> createState() => _AdminCustomerListScreenState();
}

class _AdminCustomerListScreenState extends ConsumerState<AdminCustomerListScreen> {
  String _searchQuery = '';
  
  // Throttle search if needed, simple approach here
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Customers', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, ID, or phone',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFFAFAFA),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFC8860A))),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(databaseServiceProvider).searchCustomers(_searchQuery),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF1E0A3C)));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          final customers = snapshot.data ?? [];
          if (customers.isEmpty) {
            return const Center(child: Text('No customers found.'));
          }
          
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: customers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final c = customers[index];
              final isSuspended = c['is_suspended'] == true;
              
              return ListTile(
                onTap: () => context.go('/admin/customers/${c['id']}'),
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: isSuspended ? Colors.red.withValues(alpha: 0.3) : const Color(0xFFE8E8E8)),
                ),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFFAFAFA),
                  child: Text(c['full_name'] != null ? c['full_name'][0].toUpperCase() : '?', style: const TextStyle(color: Color(0xFF795900), fontWeight: FontWeight.bold)),
                ),
                title: Text(c['full_name'] ?? 'Unknown', style: const TextStyle(fontFamily: 'DMSans', fontWeight: FontWeight.bold)),
                subtitle: Text(c['mobile_number'] ?? 'No phone', style: const TextStyle(fontFamily: 'DMMono', fontSize: 12, color: Colors.grey)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSuspended)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                        child: const Text('SUSPENDED', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
                      ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
