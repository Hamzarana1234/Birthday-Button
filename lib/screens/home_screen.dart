import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/birthday_model.dart';
import '../providers/birthday_provider.dart';
import '../utils/constants.dart';
import '../services/notification_service.dart';
import '../widgets/birthday_tile.dart';
import '../widgets/empty_state.dart';
import 'add_edit_birthday_screen.dart';
import 'all_birthdays_screen.dart';
import 'card_preview_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  Future<void> _openForm(BuildContext context, [Birthday? birthday]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditBirthdayScreen(birthday: birthday),
      ),
    );
  }

  void _openCard(BuildContext context, Birthday birthday) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardPreviewScreen(birthday: birthday),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Birthday Reminder',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      actions: [
        IconButton(
          tooltip: 'All birthdays',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AllBirthdaysScreen()),
          ),
          icon: const Icon(Icons.people_alt_outlined),
        ),
      ],
    ),
    body: Consumer<BirthdayProvider>(
      builder: (context, provider, _) {
        final birthdays = provider.birthdays;
        return RefreshIndicator(
          onRefresh: provider.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  pageGutter,
                  8,
                  pageGutter,
                  14,
                ),
                sliver: SliverToBoxAdapter(
                  child: _WelcomeBanner(
                    todayCount: provider.todaysBirthdays.length,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: pageGutter),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    onChanged: provider.setQuery,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: 'Search birthdays',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
              ),
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(pageGutter, 10, pageGutter, 0),
                sliver: SliverToBoxAdapter(child: _ExactAlarmNotice()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  pageGutter,
                  10,
                  pageGutter,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: _NotificationErrorNotice(
                    error: provider.notificationError,
                    onRetry: provider.load,
                  ),
                ),
              ),
              if (birthdays.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    title: provider.query.isEmpty
                        ? 'No birthdays yet'
                        : 'No matches found',
                    message: provider.query.isEmpty
                        ? 'Add someone special and we’ll help you remember their day.'
                        : 'Try a different name or add a new birthday.',
                    icon: provider.query.isEmpty
                        ? Icons.cake_outlined
                        : Icons.search_off,
                  ),
                )
              else ...[
                if (provider.todaysBirthdays.isNotEmpty &&
                    provider.query.isEmpty) ...[
                  const SliverToBoxAdapter(
                    child: _SectionTitle(title: 'Celebrating today 🎉'),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: pageGutter),
                    sliver: SliverList.builder(
                      itemCount: provider.todaysBirthdays.length,
                      itemBuilder: (context, index) {
                        final birthday = provider.todaysBirthdays[index];
                        return BirthdayTile(
                          birthday: birthday,
                          onTap: () => _openForm(context, birthday),
                          onSendCard: () => _openCard(context, birthday),
                        );
                      },
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: _SectionTitle(
                    title: provider.query.isNotEmpty
                        ? 'Search results'
                        : 'Coming up',
                    action: provider.query.isEmpty
                        ? TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AllBirthdaysScreen(),
                              ),
                            ),
                            child: const Text('See all'),
                          )
                        : null,
                  ),
                ),
                if (provider.query.isEmpty &&
                    provider.upcomingBirthdays.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 4, 20, 32),
                      child: Text('No more birthdays coming up soon.'),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      pageGutter,
                      0,
                      pageGutter,
                      100,
                    ),
                    sliver: SliverList.builder(
                      itemCount: provider.query.isEmpty
                          ? provider.upcomingBirthdays.length
                          : birthdays.length,
                      itemBuilder: (context, index) {
                        final birthday = provider.query.isEmpty
                            ? provider.upcomingBirthdays[index]
                            : birthdays[index];
                        if (provider.query.isEmpty &&
                            provider.todaysBirthdays.contains(birthday)) {
                          return const SizedBox.shrink();
                        }
                        return BirthdayTile(
                          birthday: birthday,
                          onTap: () => _openForm(context, birthday),
                          onSendCard: () => _openCard(context, birthday),
                        );
                      },
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(context),
      icon: const Icon(Icons.add),
      label: const Text('Add birthday'),
    ),
  );
}

class _ExactAlarmNotice extends StatefulWidget {
  const _ExactAlarmNotice();

  @override
  State<_ExactAlarmNotice> createState() => _ExactAlarmNoticeState();
}

class _ExactAlarmNoticeState extends State<_ExactAlarmNotice> {
  late Future<bool> _permission;

  @override
  void initState() {
    super.initState();
    _permission = NotificationService.instance.canScheduleExactAlarms();
  }

  Future<void> _enable() async {
    try {
      final granted = await NotificationService.instance
          .requestExactAlarmPermission();
      if (mounted) setState(() => _permission = Future.value(granted));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open alarm settings: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _permission,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Text('Exact alarm permission status: ${snapshot.error}');
      }
      if (!snapshot.hasData || snapshot.data!) {
        return const SizedBox.shrink();
      }
      return Card(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        child: ListTile(
          leading: const Icon(Icons.alarm),
          title: const Text('Enable precise reminders'),
          subtitle: const Text(
            'Android may delay birthdays without exact alarm access.',
          ),
          trailing: TextButton(onPressed: _enable, child: const Text('Enable')),
        ),
      );
    },
  );
}

class _NotificationErrorNotice extends StatelessWidget {
  const _NotificationErrorNotice({required this.error, required this.onRetry});

  final Object? error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    if (error == null) return const SizedBox.shrink();
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Birthday reminders could not be scheduled.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onRetry, child: const Text('Retry')),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.todayCount});

  final int todayCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFB34383), Color(0xFF8655BD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                todayCount == 0
                    ? 'Make every birthday count'
                    : '$todayCount celebration${todayCount == 1 ? '' : 's'} today!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Remember the people who make life brighter.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.celebration, color: Colors.white, size: 37),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(pageGutter, 17, pageGutter, 9),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        ?action,
      ],
    ),
  );
}
