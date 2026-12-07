import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/birthday_model.dart';
import '../services/card_service.dart';
import '../utils/constants.dart';
import '../widgets/birthday_card_widget.dart';

class CardPreviewScreen extends StatefulWidget {
  const CardPreviewScreen({super.key, required this.birthday});

  final Birthday birthday;

  @override
  State<CardPreviewScreen> createState() => _CardPreviewScreenState();
}

class _CardPreviewScreenState extends State<CardPreviewScreen> {
  final _pageController = PageController();
  final _wishController = TextEditingController(
    text: 'May your year be filled with laughter, love and beautiful moments.',
  );
  final _senderController = TextEditingController();
  final _cardKeys = List.generate(4, (_) => GlobalKey());
  final _cardService = CardService();
  int _selectedTheme = 0;
  bool _isSharing = false;

  @override
  void dispose() {
    _pageController.dispose();
    _wishController.dispose();
    _senderController.dispose();
    super.dispose();
  }

  Future<void> _shareCard() async {
    setState(() => _isSharing = true);
    try {
      final result = await _cardService.captureAndShare(
        repaintBoundaryKey: _cardKeys[_selectedTheme],
        name: widget.birthday.name,
        phoneNumber: widget.birthday.phoneNumber,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(switch (result) {
              ShareResultStatus.success =>
                'Your birthday card was shared successfully!',
              ShareResultStatus.dismissed => 'Sharing was cancelled.',
              ShareResultStatus.unavailable =>
                'The birthday card share sheet was opened.',
            }),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share the card: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Birthday card')),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final previewHeight = (constraints.maxWidth * 1.18).clamp(
            310.0,
            460.0,
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 22),
            child: Column(
              children: [
                SizedBox(
                  height: previewHeight,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: cardThemes.length,
                    onPageChanged: (index) =>
                        setState(() => _selectedTheme = index),
                    itemBuilder: (context, index) => Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: RepaintBoundary(
                          key: _cardKeys[index],
                          child: SizedBox(
                            width: 360,
                            height: 450,
                            child: BirthdayCardWidget(
                              birthday: widget.birthday,
                              theme: cardThemes[index],
                              wish: _wishController.text.trim(),
                              sender: _senderController.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${cardThemes[_selectedTheme].name}  ·  Swipe to change',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _wishController,
                  minLines: 1,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Personal wish',
                    prefixIcon: Icon(Icons.favorite_outline),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _senderController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Your name (optional)',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSharing ? null : _shareCard,
                    icon: _isSharing
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.share_outlined),
                    label: Text(
                      _isSharing ? 'Preparing card…' : 'Send birthday card',
                    ),
                  ),
                ),
                if (widget.birthday.phoneNumber.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(
                      'WhatsApp will open first when available.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
