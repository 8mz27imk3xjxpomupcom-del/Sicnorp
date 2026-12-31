import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/call_backend_service.dart';
import '../services/settings_controller.dart';
import '../theme/one_ui_theme.dart';
import '../widgets/one_ui_widgets.dart';

typedef _CallLogList = List<CallLogItem>;

class RecentsScreen extends StatefulWidget {
  final CallBackendService backend;
  final SettingsController settings;
  final Future<void> Function(String identifier) onCallIdentifier;
  final VoidCallback onVerifyPressed;
  final VoidCallback onOpenSettings;

  const RecentsScreen({
    super.key,
    required this.backend,
    required this.settings,
    required this.onCallIdentifier,
    required this.onVerifyPressed,
    required this.onOpenSettings,
  });

  @override
  State<RecentsScreen> createState() => _RecentsScreenState();
}

class _RecentsScreenState extends State<RecentsScreen> {
  bool _missedOnly = false;
  bool _searching = false;
  String _query = '';

  String _dateLabel(DateTime dt, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    if (day == today) return l10n.today;
    if (day == today.subtract(const Duration(days: 1))) return l10n.yesterday;
    final locale = Localizations.localeOf(context).languageCode;
    return DateFormat('EEEE, d MMMM', locale).format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : const Color(0xFF121214);

    return CustomScrollView(
      slivers: [
        // Большой сворачивающийся заголовок «Телефон» / «Phone»
        SliverAppBar(
          expandedHeight: 150,
          pinned: true,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          flexibleSpace: FlexibleSpaceBar(
            centerTitle: true,
            titlePadding: const EdgeInsets.only(bottom: 14),
            title: Text(
              l10n.appTitle,
              style: TextStyle(
                color: iconColor,
                fontSize: 28,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        // Панель иконок (фильтр, поиск, 3 точки)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Row(
              children: [
                if (_searching)
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v.toLowerCase()),
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        border: InputBorder.none,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                IconButton(
                  onPressed: () => setState(() => _missedOnly = !_missedOnly),
                  icon: Icon(
                    Icons.filter_list_rounded,
                    color: _missedOnly ? OneUiColors.switchActive : iconColor,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _searching = !_searching;
                    if (!_searching) _query = '';
                  }),
                  icon: Icon(
                    _searching ? Icons.close_rounded : Icons.search_rounded,
                    color: iconColor,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: iconColor),
                  onSelected: (v) {
                    if (v == 'settings') widget.onOpenSettings();
                    if (v == 'clear') widget.backend.clearAllCallLogs();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'clear',
                      child: Text(l10n.menuClearRecents),
                    ),
                    PopupMenuItem(
                      value: 'settings',
                      child: Text(l10n.menuSettings),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Информационная карточка
        if (!widget.settings.spamBannerDismissed)
          SliverToBoxAdapter(
            child: OneUiCard(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.bannerSpamTitle,
                    style: const TextStyle(fontSize: 14.5, height: 1.35),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: widget.settings.dismissSpamBanner,
                        child: Text(l10n.notNow, style: TextStyle(color: iconColor)),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: widget.onVerifyPressed,
                        child: Text(
                          l10n.verifyNow,
                          style: const TextStyle(
                            color: OneUiColors.switchActive,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

        // Сгруппированный список вызовов
        StreamBuilder<_CallLogList>(
          stream: widget.backend.watchCallLogs(missedOnly: _missedOnly),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            var logs = snap.data!;
            if (_query.isNotEmpty) {
              logs = logs
                  .where((e) =>
                      e.peerName.toLowerCase().contains(_query) ||
                      e.peerIdentifier.toLowerCase().contains(_query))
                  .toList();
            }
            if (logs.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    l10n.noRecents,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              );
            }

            // Группировка по датам
            final grouped = <String, _CallLogList>{};
            for (final log in logs) {
              final label = _dateLabel(log.createdAt, l10n);
              grouped.putIfAbsent(label, () => []).add(log);
            }

            final sections = grouped.entries.toList();
            return SliverList.builder(
              itemCount: sections.length + 1,
              itemBuilder: (_, idx) {
                if (idx == sections.length) return const SizedBox(height: 110);
                final entry = sections[idx];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
                      child: Text(
                        entry.key,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 13),
                      ),
                    ),
                    OneUiCard(
                      child: Column(
                        children: List.generate(entry.value.length, (i) {
                          final item = entry.value[i];
                          return Column(
                            children: [
                              _CallLogTile(
                                item: item,
                                l10n: l10n,
                                onTap: () =>
                                    widget.onCallIdentifier(item.peerIdentifier),
                              ),
                              if (i != entry.value.length - 1)
                                Divider(
                                  height: 1,
                                  indent: 52,
                                  endIndent: 18,
                                  color: Theme.of(context).dividerColor,
                                ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _CallLogTile extends StatelessWidget {
  final CallLogItem item;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _CallLogTile({
    required this.item,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (item.direction) {
      'outgoing' => (Icons.call_made_rounded, OneUiColors.outgoingBlue),
      'incoming' => (Icons.call_received_rounded, OneUiColors.incomingBlue),
      _ => (Icons.call_missed_rounded, OneUiColors.missedOrangeRed),
    };

    final timeStr = DateFormat('HH:mm').format(item.createdAt);

    // Для Паклонка отображается статус «Пропущенный» + длительность 00:12
    final subtitleParts = <String>[];
    if (item.isPaklonk) {
      subtitleParts.add('${l10n.missed} ${item.formattedDuration}');
    } else if (item.durationSeconds > 0) {
      subtitleParts.add(item.formattedDuration);
    }
    if (item.isSicnorp) {
      subtitleParts.add(l10n.sicnorpTag);
    }
    if (item.peerIdentifier.isNotEmpty) {
      subtitleParts.add(item.peerIdentifier);
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.peerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitleParts.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitleParts.join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: item.isPaklonk
                            ? OneUiColors.missedOrangeRed
                            : Theme.of(context).textTheme.bodySmall?.color,
                        fontWeight:
                            item.isPaklonk ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 13,
                    color: item.direction == 'missed'
                        ? OneUiColors.missedOrangeRed
                        : Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
                if (item.isPaklonk)
                  Text(
                    item.formattedDuration, // ровно 00:12
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: OneUiColors.missedOrangeRed,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}