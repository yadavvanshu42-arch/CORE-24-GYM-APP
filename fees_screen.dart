import 'package:flutter/material.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  final member = TextEditingController();
  final amount = TextEditingController();

  @override
  void dispose() {
    member.dispose();
    amount.dispose();
    super.dispose();
  }

  void collect() {
    if (member.text.trim().isEmpty || amount.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter member and amount')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment recorded successfully')),
    );
    member.clear();
    amount.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Collect Fees')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: member,
            decoration: const InputDecoration(
              labelText: 'Member Name / Mobile',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount (₹)',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: collect,
            icon: const Icon(Icons.check),
            label: const Text('Record Payment'),
          ),
        ],
      ),
    );
  }
}
