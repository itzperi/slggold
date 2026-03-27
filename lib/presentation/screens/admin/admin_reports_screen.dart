import 'package:flutter/material.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Reports & Analytics', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE8E8E8), height: 1)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(color: const Color(0xFFFAFAFA), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE8E8E8))),
              child: const Icon(Icons.bar_chart, size: 48, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text('Detailed Analytics Module', style: TextStyle(fontFamily: 'CormorantGaramond', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 8),
            const Text('Pending integration with charting library\n(e.g., fl_chart or syncfusion)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'DMSans', color: Colors.grey)),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloading historical CSV...')));
              },
              icon: const Icon(Icons.download, color: Color(0xFF795900)),
              label: const Text('Export Global Ledger', style: TextStyle(color: Color(0xFF795900), fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}
