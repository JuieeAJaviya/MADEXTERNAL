import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/checkin_provider.dart';
import '../providers/dashboard_provider.dart';
import '../services/qr_service.dart';
import '../services/participant_service.dart';
import '../utils/helpers.dart';

class CheckinScreen extends ConsumerStatefulWidget {
  const CheckinScreen({super.key});

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen> {
  final _idController = TextEditingController();
  bool _isProcessing = false;

  void _handleCheckin(String id) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final dashboard = ref.read(dashboardProvider);
    if (dashboard.percentage >= 1.0) {
      Helpers.showSnackBar(context, 'Error: Event is at full capacity!', isError: true);
      setState(() => _isProcessing = false);
      return;
    }

    final participant = await ParticipantService.validateParticipant(id);
    if (participant == null) {
      if (mounted) Helpers.showSnackBar(context, 'Invalid Participant ID', isError: true);
      setState(() => _isProcessing = false);
      return;
    }

    final error = await ref.read(checkinProvider.notifier).processCheckin(participant.id, participant.name);
    
    if (mounted) {
      if (error != null) {
        Helpers.showSnackBar(context, error, isError: true);
      } else {
        Helpers.showSnackBar(context, 'Successfully checked in: ${participant.name}');
        _idController.clear();
      }
    }
    
    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check-in')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                MobileScanner(
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    if (barcodes.isNotEmpty && !_isProcessing) {
                      final rawValue = barcodes.first.rawValue;
                      if (rawValue != null) {
                        final id = QrService.extractParticipantId(rawValue);
                        if (id != null) _handleCheckin(id);
                      }
                    }
                  },
                ),
                Center(
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).colorScheme.secondary, width: 4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (_isProcessing)
                  Container(
                    color: Colors.black54,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Or enter ID manually:'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _idController,
                          decoration: const InputDecoration(
                            labelText: 'Participant ID',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _isProcessing ? null : () => _handleCheckin(_idController.text.trim()),
                        child: const Text('Check-in'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
