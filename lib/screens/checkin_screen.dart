import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/checkin_provider.dart';
import '../providers/dashboard_provider.dart';
import '../utils/helpers.dart';

/// Note: mobile_scanner does not support Flutter Web.
/// On web, we use manual ID entry only. QR scanning works on Android/iOS.
class CheckinScreen extends ConsumerStatefulWidget {
  const CheckinScreen({super.key});

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen> {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isProcessing = false;
  String? _lastResult;
  bool _lastWasSuccess = false;

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _handleCheckin() async {
    final id = _idController.text.trim();
    final name = _nameController.text.trim();

    if (id.isEmpty) {
      Helpers.showSnackBar(context, 'Please enter a Participant ID', isError: true);
      return;
    }

    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _lastResult = null;
    });

    // Check capacity
    final dashboard = ref.read(dashboardProvider);
    if (dashboard.totalCapacity > 0 && dashboard.percentage >= 1.0) {
      setState(() {
        _lastResult = '🚫 Event is at full capacity!';
        _lastWasSuccess = false;
        _isProcessing = false;
      });
      Helpers.showSnackBar(context, 'Event is at full capacity!', isError: true);
      return;
    }

    final participantName = name.isEmpty ? 'Participant $id' : name;
    final error = await ref.read(checkinProvider.notifier).processCheckin(id, participantName);

    if (mounted) {
      if (error != null) {
        setState(() {
          _lastResult = '⚠️ $error';
          _lastWasSuccess = false;
        });
        Helpers.showSnackBar(context, error, isError: true);
      } else {
        setState(() {
          _lastResult = '✅ Successfully checked in: $participantName';
          _lastWasSuccess = true;
        });
        Helpers.showSnackBar(context, 'Checked in: $participantName');
        _idController.clear();
        _nameController.clear();
      }
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Participant Check-in')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // QR Scanner placeholder (Web does not support camera scanning)
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.qr_code_scanner, size: 80, color: Colors.white30),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.colorScheme.secondary, width: 3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'QR Scanning available on Android/iOS',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Manual Entry Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Manual Entry',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _idController,
                      decoration: const InputDecoration(
                        labelText: 'Participant ID *',
                        hintText: 'e.g. P001, 12345',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Participant Name (optional)',
                        hintText: 'e.g. Alice Smith',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleCheckin(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isProcessing ? null : _handleCheckin,
                        icon: _isProcessing
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.how_to_reg),
                        label: Text(_isProcessing ? 'Processing...' : 'Check In'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Result feedback card
            if (_lastResult != null) ...[
              const SizedBox(height: 20),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _lastWasSuccess ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _lastWasSuccess ? Colors.green.shade300 : Colors.red.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _lastWasSuccess ? Icons.check_circle : Icons.error_outline,
                      color: _lastWasSuccess ? Colors.green : Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _lastResult!,
                        style: TextStyle(
                          color: _lastWasSuccess ? Colors.green.shade800 : Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),
            // Quick test IDs hint
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 18),
                        SizedBox(width: 8),
                        Text('Demo IDs for testing:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['12345', '67890', 'P001', 'P002', 'ADMIN'].map((id) =>
                        ActionChip(
                          label: Text(id),
                          onPressed: () => _idController.text = id,
                          backgroundColor: Colors.blue.shade100,
                        ),
                      ).toList(),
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
