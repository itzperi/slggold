import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../data/services/database_service.dart';

class AdminGstScreen extends ConsumerStatefulWidget {
  const AdminGstScreen({super.key});

  @override
  ConsumerState<AdminGstScreen> createState() => _AdminGstScreenState();
}

class _AdminGstScreenState extends ConsumerState<AdminGstScreen> {
  final _rateController = TextEditingController();
  final _reasonController = TextEditingController();
  
  bool _isLoading = false;

  Future<void> _updateGst() async {
    final rateStr = _rateController.text;
    final reason = _reasonController.text;
    
    if (rateStr.isEmpty || reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    
    final rate = double.tryParse(rateStr);
    if (rate == null || rate < 0 || rate > 50) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Valid rate is between 0 and 50')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(databaseServiceProvider).updateGstRate(rate, reason);
      _rateController.clear();
      _reasonController.clear();
      if (mounted) {
        setState(() {}); // refresh future builder
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GST Rate Updated Successfully')));
        Navigator.pop(context); // close bottom sheet
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showUpdateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Update Global GST Rate', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('This applies to all FUTURE transactions.', style: TextStyle(fontFamily: 'DMSans', fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 24),
                    
                    const Text('New Rate (%)', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _rateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: 'e.g. 3.0',
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    const Text('Reason for Change', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _reasonController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Govt Policy Update 2024',
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : () {
                          setModalState(() => _isLoading = true);
                          _updateGst().then((_) {
                            if (mounted) setModalState(() => _isLoading = false);
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E0A3C),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Publish Update', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    )
                  ],
                ),
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('GST Settings', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE8E8E8), height: 1)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showUpdateSheet,
        backgroundColor: const Color(0xFF1E0A3C),
        icon: const Icon(Icons.edit, color: Colors.white),
        label: const Text('Update Rate', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<List<dynamic>>(
        // Simple direct query since appending is rare
        future: Supabase.instance.client.from('gst_settings').select().order('effective_from', ascending: false).limit(50),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          
          final history = snapshot.data ?? [];
          if (history.isEmpty) return const Center(child: Text('No GST history found.'));
          
          return ListView.builder(
            padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 100),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              final isCurrent = index == 0;
              final date = DateTime.parse(item['effective_from']).toLocal();

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isCurrent ? const Color(0xFF1E0A3C) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isCurrent ? null : Border.all(color: const Color(0xFFE8E8E8)),
                  boxShadow: isCurrent ? const [BoxShadow(color: Color(0x331E0A3C), blurRadius: 12, offset: Offset(0, 4))] : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: isCurrent ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFFAFAFA),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('${item['rate']}%', style: TextStyle(fontFamily: 'DMMono', fontSize: 16, fontWeight: FontWeight.bold, color: isCurrent ? Colors.white : const Color(0xFF1A1C1C))),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(item['reason'] ?? 'System Update', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: isCurrent ? Colors.white : const Color(0xFF1A1C1C))),
                              ),
                              if (isCurrent)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: const Color(0xFFD4A017), borderRadius: BorderRadius.circular(4)),
                                  child: const Text('ACTIVE', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
                                )
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Effective: ${DateFormat('MMM dd, yyyy â€¢ hh:mm a').format(date)}', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, color: isCurrent ? Colors.white70 : Colors.grey)),
                        ],
                      ),
                    )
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
