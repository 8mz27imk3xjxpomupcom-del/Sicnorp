import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/call_backend_service.dart';
import '../services/settings_controller.dart';
import '../theme/one_ui_theme.dart';
import '../widgets/one_ui_widgets.dart';

typedef _ContactList = List<ContactItem>;

class ContactsScreen extends StatefulWidget {
  final CallBackendService backend;
  final SettingsController settings;
  final String myName;
  final String myEmail;
  final Future<void> Function(String identifier) onCallIdentifier;
  final VoidCallback onOpenSettings;

  const ContactsScreen({
    super.key,
    required this.backend,
    required this.settings,
    required this.myName,
    required this.myEmail,
    required this.onCallIdentifier,
    required this.onOpenSettings,
  });

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  bool _searching = false;
  String _query = '';

  Future<void> _showAddContactDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.addContactTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l10n.contactNameLabel),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: idCtrl,
                decoration: InputDecoration(labelText: l10n.contactIdentifierLabel),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: const TextStyle(color: OneUiColors.missedOrangeRed, fontSize: 12.5)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () async {
                try {
                  await widget.backend.addContact(
                    displayName: nameCtrl.text,
                    rawIdentifier: idCtrl.text,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  final msg = e.toString().contains('USER_NOT_FOUND')
                      ? l10n.userNotFound
                      : l10n.cannotCallSelf;
                  setLocal(() => error = msg);
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    idCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : const Color(0xFF121214);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 108),
        children: [
          // Верхняя карточка профиля
          if (!widget.settings.profileBannerDismissed) ...[
            OneUiCard(
              padding: const EdgeInsets.fromLTRB(22, 16, 14, 18),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: widget.settings.dismissProfileBanner,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? Colors.white12 : Colors.black12,
                        ),
                        child: Icon(Icons.close_rounded, size: 16, color: iconColor),
                      ),
                    ),
                  ),
                  Text(
                    l10n.bannerProfileTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF333337) : const Color(0xFFE5E5EA),
                      foregroundColor: iconColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: widget.onOpenSettings,
                    child: Text(l10n.add),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: iconColor),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ],

          // Строка иконок: +, Поиск, Меню 3 точки
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                  onPressed: _showAddContactDialog,
                  icon: Icon(Icons.add_rounded, color: iconColor, size: 28),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _searching = !_searching;
                    if (!_searching) _query = '';
                  }),
                  icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded, color: iconColor),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: iconColor),
                  onSelected: (val) {
                    if (val == 'settings') widget.onOpenSettings();
                    if (val == 'id') {
                      Clipboard.setData(ClipboardData(text: widget.myEmail));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(widget.myEmail)),
                      );
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'id', child: Text(l10n.menuQr)),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'settings',
                      child: Text(l10n.menuSettings),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Избранное
          OneUiCard(
            child: ListTile(
              leading: _CircleGlyph(
                icon: Icons.star_rounded,
                isDark: isDark,
              ),
              title: Text(l10n.addFavoriteContacts, style: const TextStyle(fontSize: 16)),
              onTap: _showAddContactDialog,
            ),
          ),

          // Профиль
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
            child: Text(l10n.profile, style: Theme.of(context).textTheme.bodySmall),
          ),
          OneUiCard(
            child: ListTile(
              leading: _LetterAvatar(letter: widget.myName.isEmpty ? 'U' : widget.myName[0]),
              title: Text(widget.myName, style: const TextStyle(fontSize: 17)),
              subtitle: Text(widget.myEmail, style: Theme.of(context).textTheme.bodySmall),
              onTap: widget.onOpenSettings,
            ),
          ),

          // Группы
          OneUiCard(
            child: ListTile(
              leading: _CircleGlyph(icon: Icons.people_rounded, isDark: isDark),
              title: Text(l10n.groups, style: const TextStyle(fontSize: 16)),
              onTap: _showAddContactDialog,
            ),
          ),

          // Алфавитный список контактов
          StreamBuilder<_ContactList>(
            stream: widget.backend.watchContacts(),
            builder: (context, snap) {
              var items = snap.data ?? [];
              if (_query.isNotEmpty) {
                items = items
                    .where((c) =>
                        c.displayName.toLowerCase().contains(_query) ||
                        c.identifier.toLowerCase().contains(_query))
                    .toList();
              }
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(28),
                  child: Center(
                    child: Text(l10n.noContacts,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                );
              }

              final grouped = <String, _ContactList>{};
              for (final c in items) {
                final letter = c.displayName.isNotEmpty ? c.displayName[0].toUpperCase() : '#';
                grouped.putIfAbsent(letter, () => []).add(c);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: grouped.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 14, 24, 4),
                        child: Text(entry.key, style: Theme.of(context).textTheme.bodySmall),
                      ),
                      OneUiCard(
                        child: Column(
                          children: List.generate(entry.value.length, (i) {
                            final c = entry.value[i];
                            return Column(
                              children: [
                                ListTile(
                                  leading: _LetterAvatar(letter: entry.key),
                                  title: Text(c.displayName, style: const TextStyle(fontSize: 16.5)),
                                  subtitle: Text(c.identifier,
                                      style: Theme.of(context).textTheme.bodySmall),
                                  trailing: const Icon(Icons.call_outlined, color: OneUiColors.callGreen),
                                  onTap: () => widget.onCallIdentifier(c.identifier),
                                ),
                                if (i != entry.value.length - 1)
                                  Divider(
                                    height: 1,
                                    indent: 72,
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
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CircleGlyph extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  const _CircleGlyph({required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isDark ? Colors.white24 : Colors.black12),
      ),
      child: Icon(icon, size: 22, color: isDark ? Colors.white70 : Colors.black54),
    );
  }
}

class _LetterAvatar extends StatelessWidget {
  final String letter;
  const _LetterAvatar({required this.letter});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isDark ? Colors.white30 : Colors.black26, width: 1.2),
      ),
      child: Text(
        letter.toUpperCase(),
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white70 : Colors.black87,
        ),
      ),
    );
  }
}