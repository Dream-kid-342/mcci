import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_export.dart';
import 'presentation/main_navigation/main_shell.dart';
import 'widgets/custom_error_widget.dart';

// Supabase project — holds ONLY the public sermon/live catalog (no personal data)
const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://kmpceqqwxjjxfxuuqntd.supabase.co',
);
const _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue:
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImttcGNlcXF3eGpqeGZ4dXVxbnRkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYzNjk4NDMsImV4cCI6MjA3MTk0NTg0M30.hly8Lx3-KnSS9I13QAyZPPLGsGtXBaaKZxxJrdevsS4',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.mcci_connect.app.audio',
    androidNotificationChannelName: 'Sermon playback',
    androidNotificationOngoing: true,
  );

  try {
    // ignore: deprecated_member_use  (anonKey is still the required param in supabase_flutter 2.x)
    await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);
  } catch (e) {
    debugPrint('Supabase init failed (offline is fine): $e');
  }

  // 🚨 CRITICAL: Custom error handling - DO NOT REMOVE
  ErrorWidget.builder =
      (FlutterErrorDetails details) => CustomErrorWidget(errorDetails: details);

  final themeController = await ThemeController.create();
  final profileService = await ProfileService.create();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
      MyApp(themeController: themeController, profileService: profileService));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.themeController,
    required this.profileService,
  });

  final ThemeController themeController;
  final ProfileService profileService;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: themeController,
      child: ProfileScope(
        service: profileService,
        child: AnimatedBuilder(
          animation: themeController,
          builder: (context, _) => Sizer(
            builder: (context, orientation, screenType) => MaterialApp(
              title: 'MCCI Connect',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeController.mode,
              debugShowCheckedModeBanner: false,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.0)),
                child: child!,
              ),
              home: const _SplashGate(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Exposes the shared [ProfileService] to the tree.
class ProfileScope extends InheritedNotifier<ProfileService> {
  const ProfileScope({
    super.key,
    required ProfileService service,
    required super.child,
  }) : super(notifier: service);

  static ProfileService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProfileScope>();
    assert(scope != null, 'ProfileScope missing');
    return scope!.notifier!;
  }
}

/// Warms up the local databases (Bible copy-out, local store) then shows the app.
class _SplashGate extends StatefulWidget {
  const _SplashGate();

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    try {
      await Future.wait([
        BibleService.instance.books(),
        LocalStore.instance.db,
      ]);
    } catch (e) {
      debugPrint('boot warm-up: $e');
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/logo.png', width: 96, height: 96),
            const SizedBox(height: 24),
            Text('MCCI Connect', style: theme.textTheme.titleLarge),
            const SizedBox(height: 20),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.4, color: theme.colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}
