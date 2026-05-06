import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/checkin_provider.dart';
import '../utils/helpers.dart';

class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final checkins = ref.watch(checkinProvider.notifier).searchCheckins(_searchQuery);
    // Note: ref.watch on notifier methods doesn't magically rebuild unless state changes,
    // so we watch the state and then filter.
    final allCheckins = ref.watch(checkinProvider);
    
    final filteredCheckins = _searchQuery.isEmpty 
        ? allCheckins 
        : allCheckins.where((c) => 
            c.participantName.toLowerCase().contains(_searchQuery.toLowerCase()) || 
            c.participantId.toLowerCase().contains(_searchQuery.toLowerCase())
          ).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in Logs')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search by Name or ID',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: filteredCheckins.isEmpty
                ? const Center(child: Text('No records found.'))
                : ListView.builder(
                    itemCount: filteredCheckins.length,
                    itemBuilder: (context, index) {
                      final checkin = filteredCheckins[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            child: Text(checkin.participantName[0].toUpperCase()),
                          ),
                          title: Text(checkin.participantName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('ID: ${checkin.participantId}\nTime: ${Helpers.formatDateTime(checkin.checkinTime)}'),
                          isThreeLine: true,
                          trailing: Chip(
                            label: Text(checkin.synced ? 'Synced' : 'Offline Saved'),
                            backgroundColor: checkin.synced ? Colors.green.shade100 : Colors.orange.shade100,
                            labelStyle: TextStyle(
                              color: checkin.synced ? Colors.green.shade800 : Colors.orange.shade800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
