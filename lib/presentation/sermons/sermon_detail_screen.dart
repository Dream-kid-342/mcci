import 'dart:async';
import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:video_player/video_player.dart';

import '../../core/app_export.dart';
import '../notebook/note_editor_screen.dart';

class SermonDetailScreen extends StatefulWidget {
  const SermonDetailScreen({super.key, required this.sermon});
  final Sermon sermon;

  @override
  State<SermonDetailScreen> createState() => _SermonDetailScreenState();
}

class _SermonDetailScreenState extends State<SermonDetailScreen> {
  final _downloads = MediaDownloadService.instance;

  late String _mode; // audio | video
  SermonDownload? _download;
  double? _downloadProgress;
  bool _busySave = false;

  // audio
  AudioPlayer? _audio;
  // video
  VideoPlayerController? _video;
  ChewieController? _chewie;

  Sermon get s => widget.sermon;

  @override
  void initState() {
    super.initState();
    _mode = s.hasVideo && !s.hasAudio ? 'video' : 'audio';
    _init();
  }

  Future<void> _init() async {
    _download = await _downloads.find(s.id, _mode);
    await _prepare();
    if (mounted) setState(() {});
  }

  Future<void> _prepare() async {
    await _disposePlayers();
    final localPath = _download?.path;
    final remote = _mode == 'audio' ? s.audioUrl : s.videoUrl;
    if (localPath == null && (remote == null || remote.isEmpty)) return;

    if (_mode == 'audio') {
      final player = AudioPlayer();
      try {
        final source = localPath != null
            ? AudioSource.file(localPath, tag: _mediaItem())
            : AudioSource.uri(Uri.parse(remote!), tag: _mediaItem());
        await player.setAudioSource(source);
      } catch (e) {
        debugPrint('audio load: $e');
      }
      _audio = player;
    } else {
      final controller = localPath != null
          ? VideoPlayerController.file(File(localPath))
          : VideoPlayerController.networkUrl(Uri.parse(remote!));
      try {
        await controller.initialize();
        _chewie = ChewieController(
          videoPlayerController: controller,
          autoPlay: false,
          allowFullScreen: true,
          aspectRatio: controller.value.aspectRatio == 0
              ? 16 / 9
              : controller.value.aspectRatio,
        );
      } catch (e) {
        debugPrint('video load: $e');
      }
      _video = controller;
    }
  }

  MediaItem _mediaItem() => MediaItem(
        id: '${s.id}:$_mode',
        title: s.title,
        artist: s.speaker ?? 'MCCI',
        artUri: s.thumbnailUrl != null ? Uri.tryParse(s.thumbnailUrl!) : null,
      );

  Future<void> _disposePlayers() async {
    await _audio?.dispose();
    _audio = null;
    _chewie?.dispose();
    _chewie = null;
    await _video?.dispose();
    _video = null;
  }

  @override
  void dispose() {
    _disposePlayers();
    super.dispose();
  }

  Future<void> _switchMode(String mode) async {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      _downloadProgress = null;
    });
    await _init();
  }

  Future<void> _toggleDownload() async {
    final url = _mode == 'audio' ? s.audioUrl : s.videoUrl;
    if (url == null || url.isEmpty) return;

    if (_download != null) {
      await _downloads.deleteDownload(s.id, _mode);
      setState(() => _download = null);
      await _prepare();
      if (mounted) setState(() {});
      return;
    }
    if (_downloads.isDownloading(s.id, _mode)) {
      _downloads.cancel(s.id, _mode);
      setState(() => _downloadProgress = null);
      return;
    }
    setState(() => _downloadProgress = 0);
    try {
      final rec = await _downloads.download(
        sermonId: s.id,
        title: s.title,
        speaker: s.speaker,
        kind: _mode,
        url: url,
        onProgress: (p) =>
            setState(() => _downloadProgress = p.fraction ?? _downloadProgress),
      );
      setState(() {
        _download = rec;
        _downloadProgress = null;
      });
      await _prepare();
      if (mounted) setState(() {});
      _snack('Saved for offline use');
    } catch (e) {
      setState(() => _downloadProgress = null);
      _snack('Download failed', error: true);
    }
  }

  Future<void> _saveToPhone() async {
    final url = _mode == 'audio' ? s.audioUrl : s.videoUrl;
    if (url == null || url.isEmpty) return;
    setState(() => _busySave = true);
    try {
      final safe = s.title.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
      final ext = _mode == 'audio' ? 'mp3' : 'mp4';
      final path = await _downloads.saveToPhone(
        url: url,
        fileName: '$safe.$ext',
      );
      _snack(path == null ? 'Saved to your device' : 'Saved: $path');
    } catch (e) {
      _snack('Could not save to phone', error: true);
    } finally {
      if (mounted) setState(() => _busySave = false);
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasBoth = s.hasAudio && s.hasVideo;
    final url = _mode == 'audio' ? s.audioUrl : s.videoUrl;

    return Scaffold(
      appBar: AppBar(
          title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            [
              if (s.speaker != null) s.speaker!,
              if (s.servedOn != null)
                DateFormat('EEEE, d MMMM y').format(s.servedOn!),
            ].join('  •  '),
            style: theme.textTheme.bodySmall,
          ),
          if (s.scripture != null) ...[
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.menu_book, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(s.scripture!, style: theme.textTheme.titleSmall),
            ]),
          ],
          const SizedBox(height: 16),

          if (hasBoth)
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'audio',
                    label: Text('Audio'),
                    icon: Icon(Icons.headphones)),
                ButtonSegment(
                    value: 'video',
                    label: Text('Video'),
                    icon: Icon(Icons.play_circle_outline)),
              ],
              selected: {_mode},
              onSelectionChanged: (v) => _switchMode(v.first),
            ),
          const SizedBox(height: 12),

          if (url == null || url.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('No $_mode available for this sermon.',
                    style: theme.textTheme.bodyMedium),
              ),
            )
          else if (_mode == 'audio')
            _AudioPanel(player: _audio)
          else
            _VideoPanel(chewie: _chewie),

          const SizedBox(height: 14),

          // Offline controls
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      (url == null || url.isEmpty) ? null : _toggleDownload,
                  icon: Icon(_download != null
                      ? Icons.delete_outline
                      : _downloadProgress != null
                          ? Icons.close
                          : Icons.download_outlined),
                  label: Text(_download != null
                      ? 'Remove download'
                      : _downloadProgress != null
                          ? 'Cancel (${((_downloadProgress ?? 0) * 100).round()}%)'
                          : 'Download'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (_busySave || url == null || url.isEmpty)
                      ? null
                      : _saveToPhone,
                  icon: _busySave
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save_alt),
                  label: const Text('Save to phone'),
                ),
              ),
            ],
          ),
          if (_downloadProgress != null) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: _downloadProgress),
          ],
          if (_download != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Playing from your phone · ${(_download!.bytes / 1e6).toStringAsFixed(1)} MB',
                style: theme.textTheme.labelSmall,
              ),
            ),

          const SizedBox(height: 18),
          if (s.description != null && s.description!.trim().isNotEmpty) ...[
            Text('About this message', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(s.description!, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
          ],
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => NoteEditorScreen(
                initialScriptureRef: s.scripture,
                initialTitle: s.title,
              ),
            )),
            icon: const Icon(Icons.edit_note),
            label: const Text('Take notes on this sermon'),
          ),
        ],
      ),
    );
  }
}

class _AudioPanel extends StatelessWidget {
  const _AudioPanel({required this.player});
  final AudioPlayer? player;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (player == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: StreamBuilder<PlayerState>(
          stream: player!.playerStateStream,
          builder: (context, snapshot) {
            final playing = snapshot.data?.playing ?? false;
            final processing = snapshot.data?.processingState;
            final loading = processing == ProcessingState.loading ||
                processing == ProcessingState.buffering;
            return Column(
              children: [
                StreamBuilder<Duration>(
                  stream: player!.positionStream,
                  builder: (context, posSnap) {
                    final pos = posSnap.data ?? Duration.zero;
                    final total = player!.duration ?? Duration.zero;
                    final max = total.inMilliseconds.toDouble();
                    return Column(
                      children: [
                        Slider(
                          value: max <= 0
                              ? 0
                              : pos.inMilliseconds
                                  .clamp(0, total.inMilliseconds)
                                  .toDouble(),
                          max: max <= 0 ? 1 : max,
                          onChanged: max <= 0
                              ? null
                              : (v) => player!
                                  .seek(Duration(milliseconds: v.round())),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_fmt(pos), style: theme.textTheme.labelSmall),
                            Text(_fmt(total),
                                style: theme.textTheme.labelSmall),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 30,
                      icon: const Icon(Icons.replay_10),
                      onPressed: () => player!
                          .seek(player!.position - const Duration(seconds: 10)),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      iconSize: 34,
                      icon: loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.5))
                          : Icon(
                              playing ? Icons.pause : Icons.play_arrow_rounded),
                      onPressed: () =>
                          playing ? player!.pause() : player!.play(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      iconSize: 30,
                      icon: const Icon(Icons.forward_30),
                      onPressed: () => player!
                          .seek(player!.position + const Duration(seconds: 30)),
                    ),
                  ],
                ),
                StreamBuilder<double>(
                  stream: player!.speedStream,
                  builder: (context, speedSnap) {
                    final speed = speedSnap.data ?? 1.0;
                    return TextButton(
                      onPressed: () {
                        const speeds = [1.0, 1.25, 1.5, 1.75, 2.0, 0.75];
                        final next =
                            speeds[(speeds.indexOf(speed) + 1) % speeds.length];
                        player!.setSpeed(next);
                      },
                      child: Text('Speed  ${speed}x'),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}

class _VideoPanel extends StatelessWidget {
  const _VideoPanel({required this.chewie});
  final ChewieController? chewie;

  @override
  Widget build(BuildContext context) {
    if (chewie == null) {
      return const Card(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: chewie!.aspectRatio ?? 16 / 9,
        child: Chewie(controller: chewie!),
      ),
    );
  }
}
