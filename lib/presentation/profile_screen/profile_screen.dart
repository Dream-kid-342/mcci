import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_export.dart';
import '../../main.dart' show ProfileScope;
import '../../widgets/ui.dart';
import '../notebook/notebook_screen.dart';
import '../prayer_journal/prayer_journal_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _downloads = 0;
  int _notes = 0;

  @override
  void initState() {
    super.initState();
    _counts();
  }

  Future<void> _counts() async {
    final d = await MediaDownloadService.instance.all();
    final n = await LocalStore.instance.query('notes');
    if (mounted) {
      setState(() {
        _downloads = d.length;
        _notes = n.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = ProfileScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          _header(theme, service),
          const SizedBox(height: 8),
          _group(theme, 'My content', [
            _tile(theme, Icons.download_done_outlined, 'Downloads',
                '$_downloads offline ${_downloads == 1 ? 'file' : 'files'}',
                onTap: _showDownloads),
            _tile(theme, Icons.edit_note_outlined, 'Notebook',
                '$_notes ${_notes == 1 ? 'note' : 'notes'}', onTap: () {
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotebookScreen()));
            }),
            _tile(theme, Icons.favorite_border, 'Prayer journal', null,
                onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const PrayerJournalScreen()));
            }),
          ]),
          _group(theme, 'Preferences', [
            _themeTile(theme),
          ]),
          _group(theme, 'About', [
            _tile(theme, Icons.call_outlined, 'Contact the church',
                'Call the church office', onTap: () async {
              final uri = Uri.parse('tel:+254700000000');
              if (await canLaunchUrl(uri)) launchUrl(uri);
            }),
            _tile(
                theme, Icons.info_outline, 'App version', 'MCCI Connect 1.0.0'),
            _tile(theme, Icons.shield_outlined, 'Your data',
                'Everything you create stays on this phone',
                onTap: _privacyDialog),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _header(ThemeData theme, ProfileService service) {
    final profile = service.profile;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          Stack(
            children: [
              Avatar(
                name: profile.name,
                radius: 42,
                imageProvider:
                    profile.photo != null ? FileImage(profile.photo!) : null,
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Material(
                  color: theme.colorScheme.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _pickPhoto(service),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(Icons.camera_alt,
                          size: 15, color: theme.colorScheme.onPrimary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(profile.name.isEmpty ? 'Add your name' : profile.name,
              style: theme.textTheme.titleLarge),
          if (profile.phone.isNotEmpty || profile.email.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              [profile.phone, profile.email]
                  .where((e) => e.isNotEmpty)
                  .join('  ·  '),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _editProfile(service),
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Edit profile'),
          ),
        ],
      ),
    );
  }

  Widget _group(ThemeData theme, String title, List<Widget> tiles) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(title, style: theme.textTheme.labelMedium),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(children: tiles),
          ),
        ],
      );

  Widget _tile(ThemeData theme, IconData icon, String title, String? subtitle,
          {VoidCallback? onTap}) =>
      ListTile(
        leading: Icon(icon),
        title: Text(title, style: theme.textTheme.titleSmall),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing:
            onTap == null ? null : const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      );

  Widget _themeTile(ThemeData theme) {
    final controller = AppScope.of(context);
    final label = switch (controller.mode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'Match device',
    };
    return ListTile(
      leading: const Icon(Icons.brightness_6_outlined),
      title: Text('Appearance', style: theme.textTheme.titleSmall),
      subtitle: Text(label),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () async {
        final picked = await showModalBottomSheet<ThemeMode>(
          context: context,
          builder: (_) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final m in ThemeMode.values)
                ListTile(
                  leading: Icon(controller.mode == m
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked),
                  title: Text(switch (m) {
                    ThemeMode.light => 'Light',
                    ThemeMode.dark => 'Dark',
                    ThemeMode.system => 'Match device',
                  }),
                  onTap: () => Navigator.pop(context, m),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
        if (picked != null) controller.setMode(picked);
      },
    );
  }

  Future<void> _pickPhoto(ProfileService service) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (file != null) await service.setPhoto(file.path);
  }

  Future<void> _editProfile(ProfileService service) async {
    final p = service.profile;
    final name = TextEditingController(text: p.name);
    final phone = TextEditingController(text: p.phone);
    final email = TextEditingController(text: p.email);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit profile', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name')),
            const SizedBox(height: 10),
            TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone')),
            const SizedBox(height: 10),
            TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration:
                    const InputDecoration(labelText: 'Email (optional)')),
            const SizedBox(height: 14),
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
            if (p.photoPath != null)
              TextButton(
                onPressed: () {
                  service.clearPhoto();
                  Navigator.pop(ctx, false);
                },
                child: const Text('Remove photo'),
              ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await service.save(
        name: name.text.trim(),
        phone: phone.text.trim(),
        email: email.text.trim(),
      );
    }
  }

  Future<void> _showDownloads() async {
    final items = await MediaDownloadService.instance.all();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            Text('Offline downloads',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No downloads yet.'),
              ),
            ...items.map((d) => ListTile(
                  leading: Icon(d.kind == 'audio'
                      ? Icons.headphones
                      : Icons.play_circle_outline),
                  title: Text(d.title),
                  subtitle: Text(
                      '${d.kind} · ${(d.bytes / 1e6).toStringAsFixed(1)} MB'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final parts = d.id.split('::');
                      await MediaDownloadService.instance
                          .deleteDownload(parts.first, parts.last);
                      if (ctx.mounted) Navigator.pop(ctx);
                      _counts();
                    },
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _privacyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your data'),
        content: const Text(
          'MCCI Connect keeps your profile, notes, prayer journal, Bible '
          'highlights and downloaded sermons on this phone only. Nothing '
          'personal is uploaded to any server. The app only downloads the '
          'public list of sermon links and the current livestream link.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Got it')),
        ],
      ),
    );
  }
}
