import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'localization/app_localizations.dart';
import 'app/app_router.dart';
import 'theme/app_theme.dart';
import 'core/config/env_config.dart';

const bool _devicePreviewOn =
    kDebugMode && bool.fromEnvironment('DEVICE_PREVIEW');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initFirebaseIfSupported();
  await EnvConfig.loadOverride();
  const app = ProviderScope(child: NizamUlMadarisApp());
  runApp(_devicePreviewOn ? DevicePreview(builder: (context) => app) : app);
}

Future<void> _initFirebaseIfSupported() async {
  if (kIsWeb) return;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError {}
}

class NizamUlMadarisApp extends ConsumerWidget {
  const NizamUlMadarisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Nizam ul Madaris',
      debugShowCheckedModeBanner: false,

      locale: _devicePreviewOn ? DevicePreview.locale(context) : null,
      builder: (context, child) {
        final app = child ?? const SizedBox.shrink();
        return _devicePreviewOn ? DevicePreview.appBuilder(context, app) : app;
      },

      theme: AppTheme.light,
      darkTheme: AppTheme.light,
      themeMode: ThemeMode.light,
      themeAnimationDuration: Duration.zero,

      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizationsDelegate.supportedLocales,

      routerConfig: router,
    );
  }
}
