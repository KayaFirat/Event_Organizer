import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/event_model.dart';
import '../../providers/event_provider.dart';
import '../widgets/custom_text_field.dart';

class EventFormScreen extends StatefulWidget {
  final EventModel? event;
  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _isRepetitive = false;
  String _repeatType = 'daily';
  List<int> _customDays = [];
  bool _notificationEnabled = true;
  bool _alarmEnabled = false;
  String _alarmOffset = '30min';
  DateTime? _alarmCustomTime;

  bool get _isEditing => widget.event != null;

  static const _dayLabels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
  static const _repeatOptions = ['daily', 'weekly', 'monthly', 'custom'];
  static const _alarmOptions = ['5min', '10min', '30min', 'custom'];

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _selectedDate = e?.dateTime ?? DateTime.now().add(const Duration(hours: 1));
    _selectedTime = TimeOfDay.fromDateTime(e?.dateTime ?? DateTime.now());
    _isRepetitive = e?.isRepetitive ?? false;
    _repeatType = e?.repeatType == 'once'
        ? 'daily'
        : (e?.repeatType ?? 'daily');
    _customDays = List.from(e?.customDays ?? []);
    _notificationEnabled = e?.notificationEnabled ?? true;
    _alarmEnabled = e?.alarmEnabled ?? false;
    _alarmOffset = e?.alarmOffset ?? '30min';
    _alarmCustomTime = e?.alarmCustomTime;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(data: Theme.of(ctx), child: child!),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (t != null) setState(() => _selectedTime = t);
  }

  Future<void> _pickAlarmCustomTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (t != null) {
      setState(
        () => _alarmCustomTime = d.copyWith(hour: t.hour, minute: t.minute),
      );
    }
  }

  DateTime get _combinedDateTime => _selectedDate.copyWith(
    hour: _selectedTime.hour,
    minute: _selectedTime.minute,
    second: 0,
  );

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<EventProvider>();
    final event = EventModel(
      id: widget.event?.id,
      title: _title.text.trim(),
      description: _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      location: _location.text.trim().isEmpty ? null : _location.text.trim(),
      dateTime: _combinedDateTime,
      isRepetitive: _isRepetitive,
      repeatType: _isRepetitive ? _repeatType : 'once',
      customDays: _repeatType == 'custom' ? _customDays : [],
      notificationEnabled: _notificationEnabled,
      alarmEnabled: _alarmEnabled,
      alarmOffset: _alarmOffset,
      alarmCustomTime: _alarmOffset == 'custom' ? _alarmCustomTime : null,
    );
    if (_isEditing) {
      provider.updateEvent(event);
    } else {
      provider.addEvent(event);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Event' : 'New Event'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _submit,
            child: Text(
              _isEditing ? 'Save' : 'Create',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ─── Basic info ───
            CustomTextField(
              label: 'Title',
              controller: _title,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Description (optional)',
              controller: _description,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Location (optional)',
              controller: _location,
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            // ─── Date & time ───
            _SectionLabel('Date & Time'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PickerButton(
                    icon: Icons.calendar_today_outlined,
                    label: DateFormat('MMM d, yyyy').format(_selectedDate),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerButton(
                    icon: Icons.access_time_rounded,
                    label: _selectedTime.format(context),
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ─── Repetition ───
            _SectionLabel('Repetition'),
            const SizedBox(height: 10),
            _SwitchRow(
              label: 'Repetitive event',
              value: _isRepetitive,
              onChanged: (v) => setState(() => _isRepetitive = v),
            ),
            if (_isRepetitive) ...[
              const SizedBox(height: 12),
              _SegmentedRow(
                options: _repeatOptions,
                selected: _repeatType,
                onSelect: (v) => setState(() => _repeatType = v),
              ),
              if (_repeatType == 'custom') ...[
                const SizedBox(height: 12),
                const Text(
                  'Repeat on',
                  style: TextStyle(fontSize: 13, color: Color(0xFF8E8E93)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(7, (i) {
                    final selected = _customDays.contains(i);
                    return GestureDetector(
                      onTap: () => setState(() {
                        selected ? _customDays.remove(i) : _customDays.add(i);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected
                              ? accent.withOpacity(0.2)
                              : const Color(0xFF2C2C2E),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? accent : const Color(0xFF3A3A3C),
                            width: selected ? 1.5 : 0.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _dayLabels[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected ? accent : const Color(0xFF8E8E93),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ],
            const SizedBox(height: 20),

            // ─── Notifications ───
            _SectionLabel('Reminders'),
            const SizedBox(height: 10),
            _SwitchRow(
              label: 'Notification',
              sublabel: '1 day before  ·  30 min before',
              value: _notificationEnabled,
              onChanged: (v) => setState(() => _notificationEnabled = v),
            ),
            const SizedBox(height: 12),
            _SwitchRow(
              label: 'Alarm',
              value: _alarmEnabled,
              onChanged: (v) => setState(() => _alarmEnabled = v),
            ),
            if (_alarmEnabled) ...[
              const SizedBox(height: 12),
              _SegmentedRow(
                options: _alarmOptions,
                selected: _alarmOffset,
                onSelect: (v) => setState(() => _alarmOffset = v),
              ),
              if (_alarmOffset == 'custom') ...[
                const SizedBox(height: 10),
                _PickerButton(
                  icon: Icons.alarm_outlined,
                  label: _alarmCustomTime != null
                      ? DateFormat(
                          'MMM d, yyyy · HH:mm',
                        ).format(_alarmCustomTime!)
                      : 'Pick alarm date & time',
                  onTap: _pickAlarmCustomTime,
                ),
              ],
            ],
            const SizedBox(height: 40),

            // ─── Submit ───
            ElevatedButton(
              onPressed: _submit,
              child: Text(_isEditing ? 'Save changes' : 'Create event'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF636366),
      letterSpacing: 0.5,
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final String? sublabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    this.sublabel,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF1C1C1E),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF2C2C2E), width: 0.5),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 15, color: Colors.white),
              ),
              if (sublabel != null)
                Text(
                  sublabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF636366),
                  ),
                ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

class _SegmentedRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _SegmentedRow({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: options.map((o) {
          final sel = o == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(o),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? accent.withOpacity(0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: sel ? accent : Colors.transparent,
                    width: sel ? 1 : 0,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  o,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: sel ? accent : const Color(0xFF636366),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF3A3A3C), width: 0.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF8E8E93)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
