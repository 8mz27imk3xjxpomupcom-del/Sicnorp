import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/call_backend_service.dart';
import '../services/settings_controller.dart';
import '../theme/one_ui_theme.dart';
import '../widgets/one_ui_widgets.dart';

typedef _ProfileData = Map<String, dynamic>;

class SettingsScreen extends StatefulWidget {
  final SettingsController settings;
  final AuthService authService;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.authService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final CallBackendService _backend = CallBackendService();
  Future<_ProfileData>? _profileFuture;

  @override
  void initState() {
    super.initState();
    if (widget.authService.currentUser != null) {
      _profileFuture = _backend.getMyProfile();
    }
  }

  Future<void> _copyValue(
    BuildContext context,
    String value,
    bool isRu, {
    required bool isNumber,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNumber
              ? (isRu ? 'Номер $value скопирован' : 'Number $value copied')
              : (isRu ? 'Почта скопирована' : 'Email copied'),
        ),
      ),
    );
  }

  Widget _buildAccountNumberTile(BuildContext context, bool isRu) {
    final email = widget.authService.currentUser?.email ?? '';

    if (_profileFuture == null) {
      return ListTile(
        leading: const Icon(Icons.badge_outlined),
        title: Text(isRu ? 'Мой аккаунт' : 'My account'),
        subtitle: Text(email.isNotEmpty ? email : '—'),
      );
    }

    return FutureBuilder<_ProfileData>(
      future: _profileFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: Text(isRu ? 'Мой внутренний номер' : 'My internal number'),
            subtitle: const Text('...'),
          );
        }

        final rawMasked = (snap.data?['identifierMasked'] as String?) ?? '';
        final numberMatch = RegExp(r'^\d{7}\b').firstMatch(rawMasked);
        final internalNumber = numberMatch?.group(0);

        if (internalNumber != null) {
          return ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: Text(
              isRu
                  ? 'Мой номер: $internalNumber'
                  : 'My number: $internalNumber',
            ),
            subtitle: Text(
              email.isNotEmpty
                  ? (isRu
                      ? 'Подтверждённая почта: $email'
                      : 'Verified email: $email')
                  : (isRu ? 'Выдан автоматически' : 'Assigned automatically'),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.copy_rounded),
              tooltip: isRu ? 'Скопировать номер' : 'Copy number',
              onPressed: () =>
                  _copyValue(context, internalNumber, isRu, isNumber: true),
            ),
            onTap: () =>
                _copyValue(context, internalNumber, isRu, isNumber: true),
          );
        }

        final fallbackValue = email.isNotEmpty ? email : rawMasked;
        return ListTile(
          leading: const Icon(Icons.badge_outlined),
          title: Text(isRu ? 'Почта аккаунта' : 'Account email'),
          subtitle: Text(fallbackValue.isNotEmpty ? fallbackValue : '—'),
          trailing: email.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: isRu ? 'Скопировать почту' : 'Copy email',
                  onPressed: () =>
                      _copyValue(context, email, isRu, isNumber: false),
                )
              : null,
          onTap: email.isNotEmpty
              ? () => _copyValue(context, email, isRu, isNumber: false)
              : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final isRu = Localizations.localeOf(context).languageCode == 'ru';
        final currentLang = widget.settings.locale?.languageCode ?? 'system';

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              l10n.callSettings,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Ассистент по вызовам
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
                child: Text(
                  l10n.sectionCallAssist,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              OneUiCard(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(l10n.autoConnectOnSicnorp),
                      subtitle: Text(l10n.autoConnectOnSicnorpSub),
                      trailing: OneUiSwitch(
                        value: widget.settings.autoConnectOnFlip,
                        onChanged: (v) async {
                          await widget.settings.setAutoConnectOnFlip(v);
                          await widget.authService.syncAutoConnectSetting(v);
                        },
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: Theme.of(context).dividerColor,
                    ),
                    ListTile(
                      title: Text(l10n.menuOpenKeypad),
                      subtitle: Text(l10n.openToKeypadSub),
                      trailing: OneUiSwitch(
                        value: widget.settings.openToKeypad,
                        onChanged: widget.settings.setOpenToKeypad,
                      ),
                    ),
                  ],
                ),
              ),

              // Язык и тема
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 6),
                child: Text(
                  l10n.sectionAppearance,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              OneUiCard(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(l10n.languageLabel),
                      trailing: DropdownButton<String>(
                        value: currentLang,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(
                            value: 'system',
                            child: Text(l10n.langSystem),
                          ),
                          DropdownMenuItem(
                            value: 'ru',
                            child: Text(l10n.langRu),
                          ),
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(l10n.langEn),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) widget.settings.setLocaleCode(val);
                        },
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: Theme.of(context).dividerColor,
                    ),
                    ListTile(
                      title: Text(l10n.themeLabel),
                      trailing: DropdownButton<ThemeMode>(
                        value: widget.settings.themeMode,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text(l10n.themeDark),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text(l10n.themeLight),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text(l10n.themeSystem),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) widget.settings.setThemeMode(val);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Разрешения и безопасность
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 6),
                child: Text(
                  l10n.sectionBlocking,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              OneUiCard(
                child: ListTile(
                  title: Text(l10n.permissionsTitle),
                  subtitle: Text(l10n.permissionsSub),
                ),
              ),

              // Аккаунт и о приложении
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 6),
                child: Text(
                  l10n.sectionAccount,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              OneUiCard(
                child: Column(
                  children: [
                    _buildAccountNumberTile(context, isRu),
                    Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: Theme.of(context).dividerColor,
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: Text(isRu ? 'О приложении' : 'About app'),
                      subtitle: Text(
                        isRu
                            ? 'Описание, кнопки «Сыклонить» и «Паклонк»'
                            : 'Overview, Sicnorp & Papip buttons',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _AboutAppScreen(),
                          ),
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: Theme.of(context).dividerColor,
                    ),
                    ListTile(
                      title: Text(
                        l10n.signOut,
                        style: const TextStyle(
                          color: OneUiColors.missedOrangeRed,
                        ),
                      ),
                      onTap: () async {
                        await widget.authService.signOut();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AboutAppScreen extends StatelessWidget {
  const _AboutAppScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRu = Localizations.localeOf(context).languageCode == 'ru';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isRu ? 'О приложении' : 'About app',
          style: textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: OneUiColors.callGreen.withValues(alpha: 0.16),
              ),
              child: const Icon(
                Icons.phone_rounded,
                size: 36,
                color: OneUiColors.callGreen,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.aboutPhoneSub,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),

          // Что это за приложение
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
            child: Text(
              isRu ? 'Что это такое' : 'What this app is',
              style: textTheme.bodySmall,
            ),
          ),
          OneUiCard(
            padding: const EdgeInsets.all(18),
            child: Text(
              isRu
                  ? 'Интернет-звонилка (VoIP) в стиле Samsung One UI для голосовых звонков через WebRTC. После входа через Google каждому пользователю автоматически выдаётся уникальный 7-значный внутренний номер, по которому (или по почте) можно находить друг друга и звонить.'
                  : 'A Samsung One UI-styled VoIP dialer for voice calls over WebRTC. After signing in with Google, each user automatically gets a unique 7-digit internal number to find and call each other (by number or email).',
              style: textTheme.bodyMedium,
            ),
          ),

          // Как работают мемные кнопки
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
            child: Text(
              isRu ? 'Как работают особые кнопки' : 'How the special buttons work',
              style: textTheme.bodySmall,
            ),
          ),
          OneUiCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: const Icon(Icons.swap_calls_rounded),
                  title: Text(isRu ? '«Сыклонить» (Sicnorp)' : 'Sicnorp'),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      isRu
                          ? 'Зеркально меняет направление входящего вызова: вы становитесь звонящим, а собеседник — принимающим. Кнопку можно нажимать несколько раз подряд. Если в настройках включено автосоединение при инверсии, разговор начнётся автоматически.'
                          : 'Mirrors and flips the direction of an incoming call: you become the caller and the other person becomes the callee. Can be pressed multiple times in a row. If auto-connect on flip is enabled in settings, the call connects automatically.',
                    ),
                  ),
                ),
                Divider(
                  height: 1,
                  indent: 18,
                  endIndent: 18,
                  color: Theme.of(context).dividerColor,
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: const Icon(Icons.call_missed_rounded),
                  title: Text(isRu ? '«Паклонк» (Papip)' : 'Papip'),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      isRu
                          ? 'Сбрасывает входящий вызов до ответа, но записывает его в журнал вызовов у обоих абонентов как пропущенный длительностью ровно 00:12.'
                          : 'Drops an incoming call before answering, while saving it to both participants’ call logs as a missed call lasting exactly 00:12.',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Дисклеймер про интерпретацию мема
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
            child: Text(
              isRu ? 'Примечание' : 'Note',
              style: textTheme.bodySmall,
            ),
          ),
          OneUiCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.auto_awesome_outlined, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isRu
                        ? 'Это лишь ОДНА из версий интерпретации мема — точная и единственно верная трактовка кнопок «Сыклонить» и «Паклонк» неизвестна.'
                        : 'This is only ONE version of interpreting the meme — the exact meaning and behavior of these buttons are unknown.',
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}