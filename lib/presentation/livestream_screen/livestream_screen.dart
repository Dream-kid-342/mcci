import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/app_export.dart';
import '../../widgets/ui.dart';

class LivestreamScreen extends StatefulWidget {
  const LivestreamScreen({super.key, this.onBack, this.onChanged});

  final VoidCallback? onBack;
  final Future<void> Function()? onChanged;

  @override
  State<LivestreamScreen> createState() => _LivestreamScreenState();
}

class _LivestreamScreenState extends State<LivestreamScreen> {
  bool _loading = true;
  LiveConfig _live = const LiveConfig();
  WebViewController? _web;
  bool _webError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final live = await CatalogService.instance.getLiveConfig();
    if (!mounted) return;
    setState(() {
      _live = live;
      _loading = false;
    });
    _setupWeb();
    await widget.onChanged?.call();
  }

  void _setupWeb() {
    final embed = _live.facebookEmbedUrl;
    if (!_live.isLive || embed == null) {
      _web = null;
      return;
    }
    _webError = false;
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onWebResourceError: (_) {
          if (mounted) setState(() => _webError = true);
        },
      ))
      ..loadRequest(Uri.parse(embed));
  }

  Future<void> _openInFacebook() async {
    final url = _live.liveUrl;
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                children: [
                  _player(theme),
                  const SizedBox(height: 12),
                  if (_live.isLive)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_live.title ?? 'Live service',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Streaming from the church Facebook page. If the '
                            'video asks you to log in, tap "Open in Facebook".',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _openInFacebook,
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: const Text('Open in Facebook'),
                          ),
                        ],
                      ),
                    )
                  else
                    _offline(theme),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _player(ThemeData theme) {
    if (!_live.isLive || _web == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.tv_off, color: Colors.white54, size: 44),
                const SizedBox(height: 8),
                Text('Not live right now',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          WebViewWidget(controller: _web!),
          if (_webError)
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white70, size: 40),
                    const SizedBox(height: 8),
                    const Text('Could not load the stream',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(_setupWeb);
                          },
                          child: const Text('Retry'),
                        ),
                        TextButton(
                          onPressed: _openInFacebook,
                          child: const Text('Open in Facebook'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _offline(ThemeData theme) {
    final next = _live.nextService;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Icon(Icons.event_available,
                      color: theme.colorScheme.primary, size: 30),
                  const SizedBox(height: 10),
                  Text('Next service', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    next != null
                        ? DateFormat('EEEE, d MMMM\nh:mm a')
                            .format(next.toLocal())
                        : 'Service times will show here',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const EmptyState(
            icon: Icons.live_tv_outlined,
            title: 'Come back at service time',
            message:
                'When the church goes live, the video plays right here in the app.',
          ),
        ],
      ),
    );
  }
}
