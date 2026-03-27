import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/database_service.dart';

class AdminCreateSchemeScreen extends ConsumerStatefulWidget {
  const AdminCreateSchemeScreen({super.key});

  @override
  ConsumerState<AdminCreateSchemeScreen> createState() => _AdminCreateSchemeScreenState();
}

class _AdminCreateSchemeScreenState extends ConsumerState<AdminCreateSchemeScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _name = '';
  String _desc = '';
  double _minAmt = 1000;
  int _months = 11;
  String _bonus = '';
  String _metal = 'gold';
  bool _isFeatured = false;
  
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    
    try {
      final db = ref.read(databaseServiceProvider);
      await db.createScheme({
        'name': _name,
        'description': _desc,
        'min_amount': _minAmt,
        'duration_months': _months,
        'bonus_description': _bonus.isEmpty ? null : _bonus,
        'metal_type': _metal,
        'is_featured': _isFeatured,
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scheme created successfully!')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('New Scheme', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Scheme Name'),
              TextFormField(
                decoration: _inputDeco(),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 20),
              
              _buildLabel('Description'),
              TextFormField(
                decoration: _inputDeco(),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _desc = v!,
              ),
              const SizedBox(height: 20),
              
              Row(
                children: [
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         _buildLabel('Min. Amount (â‚¹)'),
                         TextFormField(
                            decoration: _inputDeco(),
                            keyboardType: TextInputType.number,
                            initialValue: '1000',
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                            onSaved: (v) => _minAmt = double.parse(v!),
                          ),
                       ],
                     ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         _buildLabel('Duration (Months)'),
                         TextFormField(
                            decoration: _inputDeco(),
                            keyboardType: TextInputType.number,
                            initialValue: '11',
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                            onSaved: (v) => _months = int.parse(v!),
                          ),
                       ],
                     ),
                   ),
                ],
              ),
              const SizedBox(height: 20),
              
              _buildLabel('Bonus Description (Optional)'),
              TextFormField(
                decoration: _inputDeco(hint: 'e.g. 50% discount on making charges'),
                onSaved: (v) => _bonus = v ?? '',
              ),
              const SizedBox(height: 20),
              
              _buildLabel('Metal Type'),
              DropdownButtonFormField<String>(
                value: _metal,
                decoration: _inputDeco(),
                items: const [
                  DropdownMenuItem(value: 'gold', child: Text('Gold')),
                  DropdownMenuItem(value: 'silver', child: Text('Silver')),
                  DropdownMenuItem(value: 'combo', child: Text('Combo')),
                ],
                onChanged: (v) => setState(() => _metal = v!),
              ),
              const SizedBox(height: 20),
              
              SwitchListTile(
                title: const Text('Feature this scheme?', style: TextStyle(fontFamily: 'DMSans', fontWeight: FontWeight.bold)),
                subtitle: const Text('Displays a "RECOMMENDED" badge'),
                activeColor: const Color(0xFFC8860A),
                value: _isFeatured,
                onChanged: (v) => setState(() => _isFeatured = v),
                contentPadding: EdgeInsets.zero,
              ),
              
              const SizedBox(height: 48),
              
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E0A3C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Create Scheme', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4F4634))),
    );
  }

  InputDecoration _inputDeco({String? hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD4A017))),
    );
  }
}
