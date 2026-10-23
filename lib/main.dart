import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/config/emulator_config.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/services/analytics_service.dart';
import 'core/services/firebase_analytics_service.dart';
import 'core/services/firestore_service.dart';
import 'core/services/messaging_service.dart';
import 'core/utils/app_logger.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/notifications/notifications_cubit.dart';
import 'features/legal/legal_pages.dart';
import 'features/safety/blocked_cubit.dart';
import 'features/follow/follow_cubit.dart';
import 'features/settings/app_lock_gate.dart';
import 'features/settings/locale_cubit.dart';
import 'l10n/app_localizations.dart';
import 'shared/theme/app_theme.dart';
import 'features/settings/theme_cubit.dart';
import 'package:flutter/services.dart';

Locale resolveAppLocale(List<Locale>? locales) {
  final primaryLocale = locales == null || locales.isEmpty
      ? null
      : locales.first;
  return primaryLocale?.languageCode == 'ky'
      ? const Locale('ky')
      : const Locale('ru');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Last-resort handlers: nothing should crash silently or show a raw
  // stack trace; details go to the log (and Crashlytics once enabled).
  FlutterError.onError = (details) {
    AppLogger.error('FlutterError', details.exceptionAsString());
    FlutterError.presentError(details);
    Analytics.fatal(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught', '$error\n$stack');
    Analytics.fatal(error, stack);
    return true;
  };

  await Firebase.initializeApp();
  // Nothing is uploaded from debug builds unless you opt in:
  //   flutter run --dart-define=ANALYTICS_DEBUG=true   (use with DebugView)
  const analyticsInDebug = bool.fromEnvironment('ANALYTICS_DEBUG');
  if (!kDebugMode || analyticsInDebug) {
    Analytics.use(FirebaseAnalyticsService());
  }
  await EmulatorConfig.connectIfEnabled();

  // Dev only: lets Firebase *test phone numbers* sign in on a device without
  // APNs / reCAPTCHA. Real numbers do not work while this is on.
  //   flutter run --dart-define=AUTH_TEST_MODE=true
  const authTestMode = bool.fromEnvironment('AUTH_TEST_MODE');
  AppLogger.page('AUTH_TEST_MODE=$authTestMode');
  if (authTestMode) {
    await FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );
  }
  await initDependencies();

  // Offline persistence is on by default for mobile, but enabled explicitly
  // here so the app's offline-safe requirement is visible in code, not just
  // implicit platform behaviour.
  await sl<FirestoreService>().enableOfflinePersistence();

  AppLogger.page('app start');
  runApp(const KoshunaApp());
}

class KoshunaApp extends StatefulWidget {
  const KoshunaApp({super.key});

  @override
  State<KoshunaApp> createState() => _KoshunaAppState();
}

class _KoshunaAppState extends State<KoshunaApp> {
  late final AuthBloc _authBloc;
  late final GoRouter _router;
  String? _pushUserId;
  bool _initialPushHandled = false;
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final List<StreamSubscription<RemoteMessage>> _pushSubs = [];

  /// Push payload -> in-app route.
  String? _routeFor(RemoteMessage m) {
    final orderId = m.data['orderId'] as String?;
    if (orderId == null || orderId.isEmpty) return null;
    return m.data['type'] == 'chat_message'
        ? '/chat/$orderId'
        : '/order/$orderId';
  }

  void _openFromPush(RemoteMessage m) {
    final route = _routeFor(m);
    Analytics.event(AnalyticsEvents.pushOpened, {'type': m.data['type']});
    if (route != null) _router.push(route);
  }

  Future<void> _setUpPush() async {
    final push = sl<MessagingService>();
    _pushSubs.add(push.onMessageOpenedApp.listen(_openFromPush));
    // App in the foreground: show a banner instead of a system notification.
    _pushSubs.add(
      push.onForegroundMessage.listen((m) {
        final n = m.notification;
        if (n == null) return;
        final ctx = _router.routerDelegate.navigatorKey.currentContext;
        final label = (ctx == null || !ctx.mounted)
            ? 'OK'
            : AppLocalizations.of(ctx)?.open ?? 'OK';
        _messengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text([n.title, n.body].whereType<String>().join('\n')),
            action: SnackBarAction(
              label: label,
              onPressed: () => _openFromPush(m),
            ),
          ),
        );
      }),
    );
  }

  /// Explain first, ask the OS second — and only once.
  Future<void> _askForNotifications(String uid) async {
    final push = sl<MessagingService>();
    try {
      final status = await push.permissionStatus();
      if (status == AuthorizationStatus.notDetermined) {
        final ctx = _router.routerDelegate.navigatorKey.currentContext;
        if (ctx == null || !ctx.mounted) return;
        final l10n = AppLocalizations.of(ctx)!;
        final ok = await showDialog<bool>(
          context: ctx,
          builder: (d) => AlertDialog(
            title: Text(l10n.notifAskTitle),
            content: Text(l10n.notifAskBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: Text(l10n.notifAskLater),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(d, true),
                child: Text(l10n.notifAskEnable),
              ),
            ],
          ),
        );
        if (ok != true) return;
        await push.requestPermission();
      }
      await push.syncTokenForUser(uid);
    } catch (_) {}
  }

  @override
  void dispose() {
    for (final s in _pushSubs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>();
    sl<LocaleCubit>().load();
    sl<ThemeCubit>().load();
    _router = buildAppRouter(_authBloc);
    _setUpPush();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: sl<BlockedCubit>()),
        BlocProvider.value(value: sl<NotificationsCubit>()),
        BlocProvider.value(value: sl<FollowCubit>()),
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider.value(value: sl<ThemeCubit>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          sl<BlockedCubit>().bind(state.user?.id);
          sl<NotificationsCubit>().bind(state.user?.id);
          sl<FollowCubit>().bind(state.user?.id);
          final uid = state.user?.id;
          Analytics.setProfile(
            role: uid == null
                ? null
                : (state.user!.isSellerMode ? 'seller' : 'buyer'),
            language:
                (sl<LocaleCubit>().state ??
                        resolveAppLocale(PlatformDispatcher.instance.locales))
                    .languageCode,
          );
          if (uid == null) {
            Analytics.identify(null);
          } else {
            // Link events to the user only after they accepted the consent.
            ConsentPage.isAccepted(uid).then((ok) {
              if (ok) Analytics.identify(uid);
            });
          }
          if (uid != null && uid != _pushUserId) {
            _pushUserId = uid;
            ConsentPage.isAccepted(uid).then((ok) {
              if (!ok) _router.push('/consent', extra: uid);
            });
            _askForNotifications(uid);
            if (!_initialPushHandled) {
              _initialPushHandled = true;
              sl<MessagingService>().initialMessage.then((m) {
                if (m != null) _openFromPush(m);
              });
            }
          } else if (uid == null) {
            _pushUserId = null;
          }
        },
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => BlocBuilder<LocaleCubit, Locale?>(
            builder: (context, locale) => MaterialApp.router(
              scaffoldMessengerKey: _messengerKey,
              locale: locale,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context)!.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              builder: (context, child) {
                final dark = Theme.of(context).brightness == Brightness.dark;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark,
                  child: AppLockGate(child: child ?? const SizedBox.shrink()),
                );
              },
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              localeListResolutionCallback: (locales, _) =>
                  resolveAppLocale(locales),
              routerConfig: _router,
            ),
          ),
        ),
      ),
    );
  }
}
