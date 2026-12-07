import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/birthday_model.dart';
import '../providers/birthday_provider.dart';
import '../widgets/birthday_tile.dart';
import '../widgets/empty_state.dart';
import 'add_edit_birthday_screen.dart';
import 'card_preview_screen.dart';

class AllBirthdaysScreen extends StatelessWidget {
  const AllBirthdaysScreen({super.key});

  Future<void> _edit(BuildContext context, Birthday birthday) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditBirthdayScreen(birthday: birthday),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, Birthday birthday) async {
    final provider = context.read<BirthdayProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete birthday?'),
        content: Text('Remove ${birthday.name} and their reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    try {
      await provider.delete(birthday);
      return true;
    } catch (error) {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete birthday: $error')),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('All birthdays')),
    body: Consumer<BirthdayProvider>(
      builder: (context, provider, _) {
        final birthdays = provider.birthdays;
        if (birthdays.isEmpty) {
          return const EmptyState(
            title: 'No birthdays saved',
            message: 'Your saved birthdays will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: birthdays.length,
          itemBuilder: (context, index) {
            final birthday = birthdays[index];
            final id = birthday.id ?? index;
            return Dismissible(
              key: ValueKey('birthday-$id'),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _confirmDelete(context, birthday),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.delete_outline, color: Colors.white),
              ),
              child: BirthdayTile(
                birthday: birthday,
                onTap: () => _edit(context, birthday),
                onSendCard: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CardPreviewScreen(birthday: birthday),
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
