import 'package:flutter/material.dart';

import '../../core/reminder_service.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/toggle_switch.dart';

/// Settings toggle for the daily reminder.
class ReminderRow extends StatefulWidget {
  const ReminderRow({super.key, this.load = ReminderService.load});

  final Future<ReminderService> Function() load;

  @override
  State<ReminderRow> createState() => _ReminderRowState();
}

class _ReminderRowState extends State<ReminderRow> {
  ReminderService? _service;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.load().then((s) {
      if (mounted) setState(() => _service = s);
    });
  }

  Future<void> _set(bool value) async {
    final service = _service;
    if (service == null || _busy) return;
    _busy = true;
    var on = false;
    try {
      on = await service.setEnabled(value);
    } on Exception catch (e) {
      debugPrint('Reminder toggle failed: $e');
    }
    _busy = false;
    if (!mounted) return;
    setState(() {});
    if (value && !on) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Allow notifications in system settings to use this.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => SettingsRow(
    icon: const Icon(Icons.notifications_outlined),
    title: 'Daily reminder',
    subtitle: 'A nudge at 6 pm for the daily challenge',
    trailing: ToggleSwitch(
      semanticsLabel: 'Daily reminder',
      value: _service?.enabled ?? false,
      onChanged: _set,
    ),
  );
}
