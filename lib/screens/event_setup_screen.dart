import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/event_model.dart';
import '../providers/event_provider.dart';
import '../utils/validators.dart';
import '../utils/helpers.dart';
import '../routes/app_routes.dart';

class EventSetupScreen extends ConsumerStatefulWidget {
  const EventSetupScreen({super.key});

  @override
  ConsumerState<EventSetupScreen> createState() => _EventSetupScreenState();
}

class _EventSetupScreenState extends ConsumerState<EventSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _capacityController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    // Load existing event if editing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final event = ref.read(eventProvider);
      if (event != null) {
        _nameController.text = event.eventName;
        _capacityController.text = event.maxCapacity.toString();
        setState(() {
          _selectedDate = event.dateTime;
          _selectedTime = TimeOfDay.fromDateTime(event.dateTime);
        });
      }
    });
  }

  void _saveEvent() async {
    if (_formKey.currentState!.validate()) {
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final newEvent = EventModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        eventName: _nameController.text.trim(),
        dateTime: dateTime,
        maxCapacity: int.parse(_capacityController.text.trim()),
      );

      await ref.read(eventProvider.notifier).saveEvent(newEvent);
      
      if (mounted) {
        Helpers.showSnackBar(context, 'Event saved successfully!');
        if (ModalRoute.of(context)?.settings.name == AppRoutes.setup) {
           Navigator.pushReplacementNamed(context, AppRoutes.home);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Event Setup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Create New Event', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Event Name', prefixIcon: Icon(Icons.event)),
                    validator: (v) => Validators.requiredField(v, 'Event Name'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                            );
                            if (date != null) setState(() => _selectedDate = date);
                          },
                          icon: const Icon(Icons.calendar_today),
                          label: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime,
                            );
                            if (time != null) setState(() => _selectedTime = time);
                          },
                          icon: const Icon(Icons.access_time),
                          label: Text(_selectedTime.format(context)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _capacityController,
                    decoration: const InputDecoration(labelText: 'Maximum Capacity', prefixIcon: Icon(Icons.people)),
                    keyboardType: TextInputType.number,
                    validator: Validators.validateCapacity,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveEvent,
                    child: const Text('Save Event'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
