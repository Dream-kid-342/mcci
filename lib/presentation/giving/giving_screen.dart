import 'package:flutter/material.dart';

import '../../main.dart' show ProfileScope;
import '../../widgets/ui.dart';

class GivingScreen extends StatefulWidget {
  const GivingScreen({super.key});

  @override
  State<GivingScreen> createState() => _GivingScreenState();
}

class _GivingScreenState extends State<GivingScreen> {
  static const paybill = '2221118';
  static const _accounts = {'Offering': 'MCCI#O', 'Tithe': 'MCCI#T'};

  String _type = 'Offering';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final account = _accounts[_type]!;
    final givingName = ProfileScope.of(context).profile.givingName.trim();

    return Scaffold(
      appBar:
          AppBar(title: const Text('Give'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Give through M-Pesa', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Use Lipa na M-Pesa · Pay Bill. Your giving goes straight to the '
            'church account — the app does not process or store any payment.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          CopyField(
              label: 'Business number (Paybill)', value: paybill, big: true),
          const SizedBox(height: 12),
          Text('What are you giving?', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: _accounts.keys
                .map((k) => ButtonSegment(value: k, label: Text(k)))
                .toList(),
            selected: {_type},
            onSelectionChanged: (v) => setState(() => _type = v.first),
          ),
          const SizedBox(height: 12),
          CopyField(label: 'Account number', value: account),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Step by step', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  ..._steps(account).asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Text('${e.key + 1}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.primary)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(e.value,
                                    style: theme.textTheme.bodyMedium),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Giving name'),
            subtitle: Text(givingName.isEmpty
                ? 'Optional — a name to remember when giving'
                : givingName),
            trailing: const Icon(Icons.chevron_right),
            onTap: _editGivingName,
          ),
        ],
      ),
    );
  }

  List<String> _steps(String account) => [
        'Open M-Pesa and choose Lipa na M-Pesa.',
        'Select Pay Bill.',
        'Enter Business Number $paybill.',
        'Enter Account Number $account.',
        'Enter the amount you wish to give.',
        'Enter your M-Pesa PIN and confirm.',
        'Keep the confirmation SMS as your record.',
      ];

  Future<void> _editGivingName() async {
    final service = ProfileScope.of(context);
    final controller = TextEditingController(text: service.profile.givingName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Giving name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. John Mwangi'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (name != null) await service.save(givingName: name);
  }
}
