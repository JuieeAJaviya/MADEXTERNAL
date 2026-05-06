import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);

    Color statusColor;
    switch (dashboard.statusLevel) {
      case 'full':
        statusColor = Theme.of(context).colorScheme.error;
        break;
      case 'moderate':
        statusColor = Colors.orange;
        break;
      case 'safe':
      default:
        statusColor = Theme.of(context).colorScheme.primary;
        break;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Live Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 200,
                          width: 200,
                          child: CircularProgressIndicator(
                            value: dashboard.percentage,
                            strokeWidth: 16,
                            backgroundColor: Colors.grey.shade200,
                            color: statusColor,
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '${(dashboard.percentage * 100).toInt()}%',
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              dashboard.statusText,
                              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(label: 'Total Capacity', value: '${dashboard.totalCapacity}', icon: Icons.people),
                        _StatItem(label: 'Checked In', value: '${dashboard.checkedIn}', icon: Icons.how_to_reg),
                        _StatItem(label: 'Remaining', value: '${dashboard.remaining}', icon: Icons.chair),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Colors.grey.shade600),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}
