import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/webrtc_call_service.dart';
import '../theme/one_ui_theme.dart';
import '../widgets/meme_call_buttons.dart';

class CallScreen extends StatelessWidget {
  final WebRtcCallService callService;
  const CallScreen({super.key, required this.callService});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: callService,
      builder: (context, _) {
        final session = callService.currentSession;
        final uid = callService.myUid;
        if (session == null || uid == null) return const SizedBox.shrink();

        final isLogicalCaller = session.isLogicalCaller(uid);
        final showIncomingControls = session.isRinging && !isLogicalCaller;
        final isInverted = session.flipCount > 0;
        final peerName = session.peerNameFor(uid);
        final peerId = session.peerIdentifierFor(uid);

        final statusText = switch ((session.status, isLogicalCaller, isInverted)) {
          ('paklonk', _, _) => '${l10n.paklonkTag} • ${l10n.missed} 00:12',
          ('declined', _, _) => l10n.btnDecline,
          ('missed', _, _) => l10n.missed,
          ('ended', _, _) => callService.formattedTimer,
          ('active', _, _) || ('inverted_active', _, _) => callService.isConnected
              ? callService.formattedTimer
              : l10n.connecting,
          ('inverted_ringing', false, _) => l10n.invertedIncomingCall,
          ('inverted_ringing', true, _) => l10n.invertedOutgoingCall,
          ('ringing', false, _) => l10n.incomingCall,
          _ => l10n.outgoingCall,
        };

        return Scaffold(
          body: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? (isInverted
                        ? const [Color(0xFF1A0F33), Color(0xFF0A0A0D), Color(0xFF050507)]
                        : const [Color(0xFF111C28), Color(0xFF08080A), Color(0xFF000000)])
                    : const [Color(0xFFE6EDF8), Color(0xFFF3F3F8), Color(0xFFFFFFFF)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  children: [
                    // Статус и бейдж Sicnorp
                    if (isInverted)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: const Color(0xFF6B2FFF).withValues(alpha: 0.25),
                          border: Border.all(color: const Color(0xFF9C6BFF)),
                        ),
                        child: Text(
                          '${l10n.sicnorpTag} ×${session.flipCount}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    Text(
                      statusText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Аватар звонящего
                    Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? Colors.white10 : Colors.black12,
                        border: Border.all(
                          color: isInverted
                              ? const Color(0xFF9C6BFF)
                              : OneUiColors.callGreen.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        peerName.isEmpty ? '?' : peerName[0].toUpperCase(),
                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      peerName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 29),
                    ),
                    if (peerId.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(peerId, style: Theme.of(context).textTheme.bodySmall),
                    ],
                    const Spacer(),

                    // Входящий звонок: 4 улучшенные ромбовидные кнопки со скринов
                    if (showIncomingControls)
                      MemeCallDiamond(
                        declineLabel: l10n.btnDecline,
                        acceptLabel: l10n.btnAccept,
                        sicnorpLabel: l10n.btnSicnorp,
                        papipLabel: l10n.btnPapip,
                        onDecline: callService.declineCall,
                        onAccept: callService.acceptCall,
                        onSicnorp: callService.sicnorpCall,
                        onPapip: callService.paklonkCall,
                      )
                    else if (session.isTerminal)
                      FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        onPressed: callService.clearSession,
                        child: Text(l10n.cancel),
                      )
                    else ...[
                      // Активный / Исходящий экран (в стиле One UI)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(34),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _ActiveActionButton(
                                  icon: callService.isSpeakerOn
                                      ? Icons.volume_up_rounded
                                      : Icons.volume_down_rounded,
                                  label: l10n.speaker,
                                  active: callService.isSpeakerOn,
                                  onTap: callService.toggleSpeaker,
                                ),
                                _ActiveActionButton(
                                  icon: callService.isMuted
                                      ? Icons.mic_off_rounded
                                      : Icons.mic_rounded,
                                  label: l10n.mute,
                                  active: callService.isMuted,
                                  onTap: callService.toggleMute,
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            GestureDetector(
                              onTap: callService.hangUp,
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFE93026),
                                ),
                                child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 32),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActiveActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ActiveActionButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? Colors.white
                  : (isDark ? Colors.white12 : Colors.black12),
            ),
            child: Icon(
              icon,
              size: 26,
              color: active
                  ? Colors.black
                  : (isDark ? Colors.white : Colors.black87),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12.5)),
        ],
      ),
    );
  }
}