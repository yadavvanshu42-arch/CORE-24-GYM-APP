import 'package:flutter/material.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final fees = TextEditingController();
  String plan = 'Monthly';

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    fees.dispose();
    super.dispose();
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Member saved successfully')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Member')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Member Name'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter member name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile Number'),
              validator: (v) =>
                  v == null || v.length < 10 ? 'Enter valid mobile number' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: plan,
              decoration: const InputDecoration(labelText: 'Membership Plan'),
              items: const [
                DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                DropdownMenuItem(value: 'Quarterly', child: Text('Quarterly')),
                DropdownMenuItem(value: 'Half Yearly', child: Text('Half Yearly')),
                DropdownMenuItem(value: 'Yearly', child: Text('Yearly')),
              ],
              onChanged: (v) => setState(() => plan = v ?? 'Monthly'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: fees,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Fees Amount (₹)'),
              validator: (v) =>
                  v == null || double.tryParse(v) == null ? 'Enter fees' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: save,
              icon: const Icon(Icons.save),
              label: const Text('Save Member'),
            ),
          ],
        ),
      ),
    );
  }
}
