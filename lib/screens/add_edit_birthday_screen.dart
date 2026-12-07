import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/birthday_model.dart';
import '../providers/birthday_provider.dart';

class AddEditBirthdayScreen extends StatefulWidget {
  const AddEditBirthdayScreen({super.key, this.birthday});

  final Birthday? birthday;

  @override
  State<AddEditBirthdayScreen> createState() => _AddEditBirthdayScreenState();
}

class _AddEditBirthdayScreenState extends State<AddEditBirthdayScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;
  late DateTime _dateOfBirth;
  late TimeOfDay _reminderTime;
  bool _isSaving = false;

  bool get _isEditing => widget.birthday != null;

  @override
  void initState() {
    super.initState();
    final birthday = widget.birthday;
    _nameController = TextEditingController(text: birthday?.name ?? '');
    _phoneController = TextEditingController(text: birthday?.phoneNumber ?? '');
    _notesController = TextEditingController(text: birthday?.notes ?? '');
    _dateOfBirth = birthday?.dateOfBirth ?? DateTime(DateTime.now().year, 1, 1);
    final timeParts = (birthday?.reminderTime ?? '09:00').split(':');
    _reminderTime = TimeOfDay(
      hour: int.tryParse(timeParts.first) ?? 9,
      minute: timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth.isAfter(today) ? today : _dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'Choose their birthday',
    );
    if (selected != null) setState(() => _dateOfBirth = selected);
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      helpText: 'Yearly reminder time',
    );
    if (selected != null) setState(() => _reminderTime = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final birthday = Birthday(
      id: widget.birthday?.id,
      name: _nameController.text.trim(),
      dateOfBirth: _dateOfBirth,
      phoneNumber: _phoneController.text.trim(),
      notes: _notesController.text.trim(),
      reminderTime:
          '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}',
    );
    try {
      final provider = context.read<BirthdayProvider>();
      if (_isEditing) {
        await provider.update(birthday);
      } else {
        await provider.add(birthday);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save birthday: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_isEditing ? 'Edit birthday' : 'Add birthday')),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Ali Khan',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter a name.'
                  : null,
            ),
            const SizedBox(height: 16),
            _FormChoiceTile(
              icon: Icons.cake_outlined,
              label: 'Date of birth',
              value: DateFormat('MMMM d, y').format(_dateOfBirth),
              onTap: _chooseDate,
            ),
            const SizedBox(height: 16),
            _FormChoiceTile(
              icon: Icons.notifications_outlined,
              label: 'Yearly reminder',
              value: _reminderTime.format(context),
              onTap: _chooseTime,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number (optional)',
                hintText: '+1 555 123 4567',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                if (phone.isEmpty) return null;
                if (!RegExp(r'^\+?[0-9][0-9\s().-]{5,19}$').hasMatch(phone)) {
                  return 'Enter a valid phone number, including country code.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'A favorite memory or gift idea',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 26),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_isEditing ? 'Save changes' : 'Save birthday'),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _FormChoiceTile extends StatelessWidget {
  const _FormChoiceTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).inputDecorationTheme.fillColor,
    borderRadius: BorderRadius.circular(16),
    child: ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.labelMedium),
      subtitle: Text(value),
      trailing: const Icon(Icons.edit_calendar_outlined),
    ),
  );
}
