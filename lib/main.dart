import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'services/auth_service.dart';
import 'services/push_service.dart';
import 'services/settings_controller.dart';
import 'theme/one_ui_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final settings = SettingsController();
  await settings.load();
  final authService = AuthService();

  runApp(OneUiVoipApp(settings: settings, authService: authService));
}

class OneUiVoipApp extends StatelessWidget {
  final SettingsController settings;
  final AuthService authService;

  const OneUiVoipApp({
    super.key,
    required this.settings,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
          theme: OneUiTheme.light(),
          darkTheme: OneUiTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: const [Locale('ru'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _AuthGate(settings: settings, authService: authService),
        );
      },
    );
  }
}

class _AuthGate extends StatefulWidget {
  final SettingsController settings;
  final AuthService authService;

  const _AuthGate({required this.settings, required this.authService});

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  String? _setupUid;
  Future<void>? _setupFuture;
  String? _signingOutUid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: widget.authService.authStateChanges,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final streamUser = snap.data;
        if (streamUser == null) {
          _setupUid = null;
          _setupFuture = null;
          _signingOutUid = null;
          return AuthScreen(authService: widget.authService);
        }

        final user = widget.authService.currentUser ?? streamUser;

        // Если на телефоне осталась старая неподтверждённая email-сессия — сбрасываем её.
        if (!user.emailVerified) {
          if (_signingOutUid != user.uid) {
            _signingOutUid = user.uid;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.authService.signOut();
            });
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (_setupUid != user.uid || _setupFuture == null) {
          _setupUid = user.uid;
          _setupFuture = widget.authService.completeVerifiedSession();
        }

        return FutureBuilder<void>(
          future: _setupFuture,
          builder: (context, setupSnap) {
            if (setupSnap.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (setupSnap.hasError) {
              final isRu = Localizations.localeOf(context).languageCode == 'ru';
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          setupSnap.error
                              .toString()
                              .replaceAll(RegExp(r'\[.*?\]\s*'), ''),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () {
                            setState(() {
                              _setupFuture =
                                  widget.authService.completeVerifiedSession();
                            });
                          },
                          child: Text(isRu ? 'Повторить' : 'Retry'),
                        ),
                        TextButton(
                          onPressed: () => widget.authService.signOut(),
                          child: Text(isRu ? 'Выйти' : 'Sign out'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return HomeShell(
              settings: widget.settings,
              authService: widget.authService,
            );
          },
        );
      },
    );
  }
}