import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import '../providers/checkin_provider.dart';
import '../utils/helpers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final checkins = ref.watch(checkinProvider);

    Color statusColor;
    IconData statusIcon;
    switch (dashboard.statusLevel) {
      case 'full':
        statusColor = Colors.red;
        statusIcon = Icons.warning_rounded;
        break;
      case 'moderate':
        statusColor = Colors.orange;
        statusIcon = Icons.info_rounded;
        break;
      default:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle_rounded;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Live Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Banner
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Crowd Status',
                        style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        dashboard.statusText,
                        style: TextStyle(color: statusColor, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '${(dashboard.percentage * 100).toInt()}%',
                    style: TextStyle(color: statusColor, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Circular indicator card
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 180,
                          width: 180,
                          child: CircularProgressIndicator(
                            value: dashboard.percentage,
                            strokeWidth: 18,
                            backgroundColor: Colors.grey.shade200,
                            color: statusColor,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${dashboard.checkedIn}',
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              'of ${dashboard.totalCapacity}',
                              style: const TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Attendance Progress', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Stats Grid
            Row(
              children: [
                Expanded(child: _StatCard(
                  label: 'Total Capacity',
                  value: '${dashboard.totalCapacity}',
                  icon: Icons.people_alt_rounded,
                  color: Colors.blue,
                )),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(
                  label: 'Checked In',
                  value: '${dashboard.checkedIn}',
                  icon: Icons.how_to_reg_rounded,
                  color: Colors.green,
                )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _StatCard(
                  label: 'Remaining',
                  value: '${dashboard.remaining}',
                  icon: Icons.event_seat_rounded,
                  color: Colors.orange,
                )),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(
                  label: 'Fill Rate',
                  value: '${(dashboard.percentage * 100).toInt()}%',
                  icon: Icons.bar_chart_rounded,
                  color: statusColor,
                )),
              ],
            ),
            const SizedBox(height: 24),

            // Recent activity
            if (checkins.isNotEmpty) ...[
              const Text(
                'Recent Check-ins',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...checkins.reversed.take(5).map((c) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: Text(
                      c.participantName[0].toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ),
                  title: Text(c.participantName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(Helpers.formatDateTime(c.checkinTime)),
                  trailing: Icon(
                    c.synced ? Icons.cloud_done : Icons.cloud_off,
                    color: c.synced ? Colors.green : Colors.orange,
                    size: 20,
                  ),
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
