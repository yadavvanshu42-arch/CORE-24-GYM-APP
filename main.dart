import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Core24GymApp());
}

class Core24GymApp extends StatelessWidget {
  const Core24GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CORE 24 GYM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0B0D),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.redAccent,
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF17171B),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF151519),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class Member {
  String id;
  String name;
  String phone;
  String plan;
  DateTime startDate;
  DateTime expiryDate;
  double fee;
  double paid;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.plan,
    required this.startDate,
    required this.expiryDate,
    required this.fee,
    required this.paid,
  });

  bool get expired => expiryDate.isBefore(DateTime.now());
  double get pending => (fee - paid).clamp(0, double.infinity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'plan': plan,
        'startDate': startDate.toIso8601String(),
        'expiryDate': expiryDate.toIso8601String(),
        'fee': fee,
        'paid': paid,
      };

  factory Member.fromJson(Map<String, dynamic> j) => Member(
        id: j['id'],
        name: j['name'],
        phone: j['phone'],
        plan: j['plan'],
        startDate: DateTime.parse(j['startDate']),
        expiryDate: DateTime.parse(j['expiryDate']),
        fee: (j['fee'] as num).toDouble(),
        paid: (j['paid'] as num).toDouble(),
      );
}

class AppStore {
  static const _key = 'core24_members';

  static Future<List<Member>> loadMembers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => Member.fromJson(e)).toList();
  }

  static Future<void> saveMembers(List<Member> members) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(members.map((e) => e.toJson()).toList()));
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final user = TextEditingController();
  final pass = TextEditingController();

  void login() {
    if (user.text.trim() == 'admin' && pass.text == '1234') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid login. Use admin / 1234')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(Icons.fitness_center, size: 55),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'CORE 24 GYM',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text('GYM MANAGEMENT', style: TextStyle(color: Colors.grey[400])),
                  const SizedBox(height: 40),
                  TextField(
                    controller: user,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: pass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: login,
                      child: const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Demo: admin / 1234', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  List<Member> members = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final data = await AppStore.loadMembers();
    setState(() {
      members = data;
      loading = false;
    });
  }

  Future<void> openAdd([Member? member]) async {
    final result = await Navigator.push<Member>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMemberScreen(member: member),
      ),
    );
    if (result == null) return;
    final existing = members.indexWhere((m) => m.id == result.id);
    setState(() {
      if (existing >= 0) {
        members[existing] = result;
      } else {
        members.add(result);
      }
    });
    await AppStore.saveMembers(members);
  }

  Future<void> deleteMember(Member m) async {
    setState(() => members.removeWhere((x) => x.id == m.id));
    await AppStore.saveMembers(members);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardTab(members: members, onAdd: () => openAdd()),
      MembersTab(
        members: members,
        onAdd: () => openAdd(),
        onEdit: openAdd,
        onDelete: deleteMember,
      ),
      PaymentsTab(members: members, onRefresh: refresh),
      const SettingsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('CORE 24 GYM', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading ? const Center(child: CircularProgressIndicator()) : pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Members'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments), label: 'Fees'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      floatingActionButton: index == 1
          ? FloatingActionButton.extended(
              onPressed: () => openAdd(),
              icon: const Icon(Icons.person_add),
              label: const Text('Add Member'),
            )
          : null,
    );
  }
}

class DashboardTab extends StatelessWidget {
  final List<Member> members;
  final VoidCallback onAdd;
  const DashboardTab({super.key, required this.members, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final active = members.where((m) => !m.expired).length;
    final expired = members.where((m) => m.expired).length;
    final pending = members.fold<double>(0, (s, m) => s + m.pending);
    final collected = members.fold<double>(0, (s, m) => s + m.paid);

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
              style: TextStyle(color: Colors.grey[500])),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              StatCard(title: 'Total Members', value: '${members.length}', icon: Icons.people),
              StatCard(title: 'Active', value: '$active', icon: Icons.verified),
              StatCard(title: 'Expired', value: '$expired', icon: Icons.event_busy),
              StatCard(title: 'Pending', value: '₹${pending.toStringAsFixed(0)}', icon: Icons.warning_amber),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.currency_rupee)),
              title: const Text('Total Collected'),
              subtitle: const Text('All recorded member payments'),
              trailing: Text('₹${collected.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.person_add),
            label: const Text('ADD NEW MEMBER'),
          ),
          const SizedBox(height: 24),
          const Text('Recent Members', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (members.isEmpty)
            const EmptyState(text: 'No members added yet.')
          else
            ...members.reversed.take(5).map((m) => MemberTile(member: m)),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const StatCard({super.key, required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Colors.redAccent),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            Text(title, style: TextStyle(color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }
}

class MembersTab extends StatefulWidget {
  final List<Member> members;
  final VoidCallback onAdd;
  final Future<void> Function(Member) onEdit;
  final Future<void> Function(Member) onDelete;
  const MembersTab({
    super.key,
    required this.members,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final list = widget.members.where((m) =>
        m.name.toLowerCase().contains(query.toLowerCase()) ||
        m.phone.contains(query)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
              hintText: 'Search name or phone',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(text: 'No matching members.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final m = list[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(m.name.isEmpty ? '?' : m.name[0].toUpperCase()),
                        ),
                        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${m.phone}\n${m.plan} • Expires ${DateFormat('dd MMM yyyy').format(m.expiryDate)}'),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == 'edit') await widget.onEdit(m);
                            if (v == 'delete') {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Delete member?'),
                                  content: Text('Remove ${m.name} from the app?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
                                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE')),
                                  ],
                                ),
                              );
                              if (ok == true) await widget.onDelete(m);
                            }
                            setState(() {});
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(value: 'delete', child: Text('Delete')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class MemberTile extends StatelessWidget {
  final Member member;
  const MemberTile({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(member.name[0].toUpperCase())),
        title: Text(member.name),
        subtitle: Text(member.plan),
        trailing: Text(
          member.expired ? 'EXPIRED' : 'ACTIVE',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: member.expired ? Colors.orange : Colors.greenAccent,
          ),
        ),
      ),
    );
  }
}

class AddMemberScreen extends StatefulWidget {
  final Member? member;
  const AddMemberScreen({super.key, this.member});
  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final fee = TextEditingController();
  final paid = TextEditingController();
  String plan = 'Monthly';
  DateTime start = DateTime.now();
  DateTime expiry = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    if (m != null) {
      name.text = m.name;
      phone.text = m.phone;
      fee.text = m.fee.toStringAsFixed(0);
      paid.text = m.paid.toStringAsFixed(0);
      plan = m.plan;
      start = m.startDate;
      expiry = m.expiryDate;
    }
  }

  Future<void> pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: isStart ? start : expiry,
    );
    if (picked != null) {
      setState(() {
        if (isStart) start = picked;
        else expiry = picked;
      });
    }
  }

  void save() {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name and phone are required.')));
      return;
    }
    final m = Member(
      id: widget.member?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.text.trim(),
      phone: phone.text.trim(),
      plan: plan,
      startDate: start,
      expiryDate: expiry,
      fee: double.tryParse(fee.text) ?? 0,
      paid: double.tryParse(paid.text) ?? 0,
    );
    Navigator.pop(context, m);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.member == null ? 'Add Member' : 'Edit Member')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 12),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone Number')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: plan,
            decoration: const InputDecoration(labelText: 'Membership Plan'),
            items: const ['Monthly', 'Quarterly', 'Half-Yearly', 'Yearly']
                .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                .toList(),
            onChanged: (v) => setState(() => plan = v!),
          ),
          const SizedBox(height: 12),
          TextField(controller: fee, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Fee (₹)')),
          const SizedBox(height: 12),
          TextField(controller: paid, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Paid Amount (₹)')),
          const SizedBox(height: 16),
          DateButton(label: 'Start Date', date: start, onTap: () => pickDate(true)),
          const SizedBox(height: 10),
          DateButton(label: 'Expiry Date', date: expiry, onTap: () => pickDate(false)),
          const SizedBox(height: 28),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: save,
              icon: const Icon(Icons.save),
              label: const Text('SAVE MEMBER'),
            ),
          ),
        ],
      ),
    );
  }
}

class DateButton extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const DateButton({super.key, required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.calendar_month),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text('$label: ${DateFormat('dd MMM yyyy').format(date)}'),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.all(16),
        alignment: Alignment.centerLeft,
      ),
    );
  }
}

class PaymentsTab extends StatelessWidget {
  final List<Member> members;
  final Future<void> Function() onRefresh;
  const PaymentsTab({super.key, required this.members, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final pending = members.where((m) => m.pending > 0).toList();
    final total = members.fold<double>(0, (s, m) => s + m.paid);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Fees & Payments', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            title: const Text('Total Collected'),
            trailing: Text('₹${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 18),
        const Text('Pending Payments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          const EmptyState(text: 'No pending payments 🎉')
        else
          ...pending.map((m) => Card(
                child: ListTile(
                  title: Text(m.name),
                  subtitle: Text('Total ₹${m.fee.toStringAsFixed(0)} • Paid ₹${m.paid.toStringAsFixed(0)}'),
                  trailing: Text('₹${m.pending.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              )),
      ],
    );
  }
}

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Settings', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: const [
              ListTile(
                leading: Icon(Icons.fitness_center),
                title: Text('CORE 24 GYM'),
                subtitle: Text('Gym Management App'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                trailing: Text('1.0.0'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'This starter stores data locally on the device. '
          'For multi-device sync, online backups and staff accounts, connect a cloud backend.',
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(36),
      child: Center(child: Text(text, style: TextStyle(color: Colors.grey[500]))),
    );
  }
}
