import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../data/services/database_service.dart';

class AdminCustomerDetailScreen extends ConsumerStatefulWidget {
  final String customerId;
  const AdminCustomerDetailScreen({super.key, required this.customerId});

  @override
  ConsumerState<AdminCustomerDetailScreen> createState() => _AdminCustomerDetailScreenState();
}

class _AdminCustomerDetailScreenState extends ConsumerState<AdminCustomerDetailScreen> {
  final _currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: 'â‚¹', decimalDigits: 2);
  final _gramFmt = NumberFormat('###,##0.000', 'en_US');

  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _portfolio;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseServiceProvider);
      
      // Fetch profile
      final profRes = await Supabase.instance.client.from('profiles').select().eq('id', widget.customerId).single();
      _profile = profRes;
      
      // Fetch portfolio
      _portfolio = await db.getCustomerPortfolioTotals(widget.customerId);
      
    } catch (e) {
      debugPrint('Error loading customer details: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleSuspension() async {
    if (_profile == null) return;
    
    final isSuspended = _profile!['is_suspended'] == true;
    final verb = isSuspended ? 'Reinstate' : 'Suspend';
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('$verb Customer?'),
        content: Text(isSuspended 
          ? 'Are you sure you want to restore access for ${_profile!['full_name']}?' 
          : 'Are you sure you want to suspend ${_profile!['full_name']}? They will be immediately logged out and unable to access the app until reinstated.'
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true), 
            child: Text(verb, style: TextStyle(color: isSuspended ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      )
    );
    
    if (confirm != true) return;
    
    setState(() => _isLoading = true);
    await ref.read(databaseServiceProvider).updateCustomerSuspension(widget.customerId, !isSuspended);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_profile == null) {
      return const Scaffold(body: Center(child: Text('Customer not found')));
    }

    final isSuspended = _profile!['is_suspended'] == true;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Customer Profile', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE8E8E8), height: 1)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            // Warning Banner if suspended
            if (isSuspended)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.red.withValues(alpha: 0.1),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.red),
                    SizedBox(width: 12),
                    Expanded(child: Text('This account is currently suspended for policy violations. They cannot login or make payments.', style: TextStyle(fontFamily: 'DMSans', fontSize: 13, color: Colors.red))),
                  ],
                ),
              ),
              
            // Profile Info Header  
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                   Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFC8860A).withValues(alpha: 0.3)),
                      color: const Color(0xFFFAFAFA),
                    ),
                    child: const Icon(Icons.person, color: Colors.grey, size: 40),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_profile!['full_name'], style: const TextStyle(fontFamily: 'DMSans', fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(_profile!['username'], style: const TextStyle(fontFamily: 'DMMono', fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text('Joined ${_profile!['member_since']?.toString().split('-').first ?? '2024'}', style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Color(0xFF795900))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Assets Overview
            if (_portfolio != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PORTFOLIO ASSETS', style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildAssetCard('Total Invested', _currencyFmt.format(_portfolio!['total_invested']).replaceAll('.00', ''), Icons.account_balance_wallet, const Color(0xFF1E0A3C), Colors.white)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildAssetCard('Gold Acc.', '${_gramFmt.format(_portfolio!['total_gold'])}g', Icons.monetization_on, const Color(0xFFFFDFA0), const Color(0xFF1A1C1C))),
                      ],
                    ),
                  ],
                ),
              ),
              
            const SizedBox(height: 32),
            
            // Personal Information
            _buildSectionHeader('PERSONAL & KYC'),
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _buildListTile('Mobile Number', _profile!['mobile_number']),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 24),
                  _buildListTile('Aadhaar Number', _profile!['aadhaar_number'] ?? _profile!['aadhaar_masked'] ?? 'Not set', trailing: Icon(Icons.verified, color: _profile!['kyc_verified'] == true ? Colors.green : Colors.grey, size: 18)),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 24),
                  _buildListTile('DOB & Gender', '${_profile!['dob'] ?? 'N/A'} â€¢ ${_profile!['gender'] ?? 'N/A'}'),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 24),
                  _buildListTile('Nominee', '${_profile!['nominee_name'] ?? 'Not set'} (${_profile!['nominee_relationship'] ?? 'N/A'})'),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Admin Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _toggleSuspension,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: isSuspended ? Colors.green : Colors.red),
                    backgroundColor: isSuspended ? Colors.green.withValues(alpha: 0.05) : Colors.red.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: Icon(isSuspended ? Icons.restore : Icons.block, color: isSuspended ? Colors.green : Colors.red),
                  label: Text(isSuspended ? 'Reinstate Customer' : 'Suspend Customer', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: isSuspended ? Colors.green : Colors.red)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey)),
      ),
    );
  }

  Widget _buildListTile(String title, String subtitle, {Widget? trailing}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      title: Text(title, style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Colors.grey)),
      subtitle: Text(subtitle, style: const TextStyle(fontFamily: 'DMMono', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1C))),
      trailing: trailing,
    );
  }

  Widget _buildAssetCard(String title, String value, IconData icon, Color bgColor, Color fgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fgColor.withValues(alpha: 0.5), size: 20),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, color: fgColor.withValues(alpha: 0.7), letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontFamily: 'DMMono', fontSize: 20, fontWeight: FontWeight.bold, color: fgColor, letterSpacing: -0.5)),
        ],
      ),
    );
  }
}
