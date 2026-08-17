import 'package:flutter/material.dart';
import 'add_member_screen.dart';
import 'members_screen.dart';
import 'fees_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int totalMembers = 0;
  int activeMembers = 0;
  double pendingFees = 0;
  double todayCollection = 0;

  void refreshFromChild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CORE 24 GYM',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => refreshFromChild(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Dashboard',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _StatCard('Total Members', '$totalMembers', Icons.people),
                _StatCard('Active Members', '$activeMembers', Icons.verified),
                _StatCard('Pending Fees', '₹${pendingFees.toStringAsFixed(0)}',
                    Icons.money_off),
                _StatCard('Today Collection',
                    '₹${todayCollection.toStringAsFixed(0)}', Icons.payments),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Quick Actions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.person_add_alt_1,
              title: 'Add New Member',
              subtitle: 'Register a new gym member',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddMemberScreen()),
                );
              },
            ),
            _ActionTile(
              icon: Icons.people_outline,
              title: 'Members',
              subtitle: 'Search and manage members',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MembersScreen()),
              ),
            ),
            _ActionTile(
              icon: Icons.payments,
              title: 'Collect Fees',
              subtitle: 'Record a membership payment',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeesScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard(this.title, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
