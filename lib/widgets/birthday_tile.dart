import 'package:material_ui/material_ui.dart';

import '../models/birthday_model.dart';
import '../utils/date_utils.dart';

class BirthdayTile extends StatelessWidget {
  const BirthdayTile({
    super.key,
    required this.birthday,
    required this.onTap,
    required this.onSendCard,
  });

  final Birthday birthday;
  final VoidCallback onTap;
  final VoidCallback onSendCard;

  @override
  Widget build(BuildContext context) {
    final initials = birthday.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final countdown = birthdayCountdown(birthday);
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Text(initials.isEmpty ? '?' : initials),
        ),
        title: Text(
          birthday.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(formatBirthdayDate(birthday.dateOfBirth)),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                countdown,
                style: TextStyle(
                  color: colorScheme.onSecondaryContainer,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Send birthday card',
              onPressed: onSendCard,
              icon: const Icon(Icons.card_giftcard_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
