import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kali_app/l10n/app_localizations.dart';
import 'package:kali_app/core/router/app_router.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/widgets/mobile_frame_wrapper.dart';
import 'package:kali_app/core/storage/secure_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize minimal scope to read storage
  final container = ProviderContainer();
  final authRepo = container.read(authRepositoryProvider);
  
  // Read saved preferences
  final savedMode = await authRepo.getMode();
  final initialMode = savedMode == 'light' ? DualMode.light : DualMode.dark;
  
  runApp(UncontrolledProviderScope(
    container: container,
    child: KaliApp(initialMode: initialMode),
  ));
}

class KaliApp extends ConsumerStatefulWidget {
  final DualMode initialMode;
  const KaliApp({super.key, required this.initialMode});
  
  @override
  ConsumerState<KaliApp> createState() => _KaliAppState();
}

class _KaliAppState extends ConsumerState<KaliApp> {
  @override
  void initState() {
    super.initState();
    // Set initial mode from preferences
    WidgetsBinding.instance.addPostFrameCallback((_) {
       ref.read(dualModeProvider.notifier).state = widget.initialMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // We enforce the Stitch Gym Performance Theme (Dark/Orange)
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'KALI',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark, // Enforce dark
      theme: KaliTheme.theme, // Unified Stitch theme
      darkTheme: KaliTheme.theme, // Same theme
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
      ],
      routerConfig: appRouter,
      builder: (context, child) => MobileFrameWrapper(child: child!), // Wrap all screens
    );
  }
}
