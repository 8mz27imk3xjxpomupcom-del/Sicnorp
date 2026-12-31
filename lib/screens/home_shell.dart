import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/call_backend_service.dart';
import '../services/push_service.dart';
import '../services/settings_controller.dart';
import '../services/webrtc_call_service.dart';
import '../widgets/one_ui_widgets.dart';
import 'call_screen.dart';
import 'contacts_screen.dart';
import 'keypad_screen.dart';
import 'recents_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  final SettingsController settings;
  final AuthService authService;

  const HomeShell({
    super.key,
    required this.settings,
    required this.authService,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _backend = CallBackendService();
  final _callService = WebRtcCallService();
  late int _tabIndex;
  String _myName = 'User';

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.settings.openToKeypad ? 0 : 1;
    _loadProfileAndPush();
  }

  Future<void> _loadProfileAndPush() async {
    await widget.authService.syncFcmToken();
    final profile = await _backend.getMyProfile();
    if (mounted) {
      setState(() {
        _myName = (profile['displayName'] as String?) ??
            widget.authService.currentUser?.displayName ??
            'User';
      });
    }
    await PushService.init(
      onIncomingCallId: (callId) {
        _callService.attachIncomingCall(callId);
      },
      onTokenRefresh: (_) => widget.authService.syncFcmToken(),
    );
  }

  Future<void> _startCall(String identifier) async {
    final l10n = AppLocalizations.of(context)!;
    final entry = await _backend.lookupByIdentifier(identifier);
    if (!mounted) return;
    if (entry == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.userNotFound)));
      return;
    }
    if (entry.uid == widget.authService.currentUser?.uid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.cannotCallSelf)));
      return;
    }
    try {
      await _callService.startOutgoingCall(
        callee: entry,
        autoConnectOnFlip: widget.settings.autoConnectOnFlip,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          authService: widget.authService,
        ),
      ),
    );
  }

  Future<void> _sendVerification() async {
    final l10n = AppLocalizations.of(context)!;
    await widget.authService.sendVerificationEmail();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.verificationSent)),
      );
    }
  }

  @override
  void dispose() {
    _callService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: _callService,
      builder: (context, _) {
        if (_callService.currentSession != null) {
          return CallScreen(callService: _callService);
        }

        final pages = [
          KeypadScreen(
            onCallPressed: _startCall,
            onOpenSettings: _openSettings,
            openToKeypad: widget.settings.openToKeypad,
            onToggleOpenKeypad: () =>
                widget.settings.setOpenToKeypad(!widget.settings.openToKeypad),
          ),
          RecentsScreen(
            backend: _backend,
            settings: widget.settings,
            onCallIdentifier: _startCall,
            onVerifyPressed: _sendVerification,
            onOpenSettings: _openSettings,
          ),
          ContactsScreen(
            backend: _backend,
            settings: widget.settings,
            myName: _myName,
            myEmail: widget.authService.currentUser?.email ?? '',
            onCallIdentifier: _startCall,
            onOpenSettings: _openSettings,
          ),
        ];

        return Scaffold(
          body: Stack(
            children: [
              IndexedStack(index: _tabIndex, children: pages),
              Align(
                alignment: Alignment.bottomCenter,
                child: OneUiBottomPillNav(
                  currentIndex: _tabIndex,
                  onChanged: (idx) => setState(() => _tabIndex = idx),
                  keypadLabel: l10n.tabKeypad,
                  recentsLabel: l10n.tabRecents,
                  contactsLabel: l10n.tabContacts,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}