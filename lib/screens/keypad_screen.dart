import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../theme/one_ui_theme.dart';

class KeypadScreen extends StatefulWidget {
  final Future<void> Function(String identifier) onCallPressed;
  final VoidCallback onOpenSettings;
  final VoidCallback onToggleOpenKeypad;
  final bool openToKeypad;

  const KeypadScreen({
    super.key,
    required this.onCallPressed,
    required this.onOpenSettings,
    required this.onToggleOpenKeypad,
    required this.openToKeypad,
  });

  @override
  State<KeypadScreen> createState() => _KeypadScreenState();
}

class _KeypadScreenState extends State<KeypadScreen> {
  final _inputCtrl = TextEditingController();
  bool _emailMode = false;

  static const _keys = [
    ('1', 'oo', ''),
    ('2', 'ABC', 'АБВГ'),
    ('3', 'DEF', 'ДЕЁЖЗ'),
    ('4', 'GHI', 'ИЙКЛ'),
    ('5', 'JKL', 'МНОП'),
    ('6', 'MNO', 'РСТУ'),
    ('7', 'PQRS', 'ФХЦЧ'),
    ('8', 'TUV', 'ШЩЪЫ'),
    ('9', 'WXYZ', 'ЬЭЮЯ'),
    ('*', '', ''),
    ('0', '+', ''),
    ('#', '', ''),
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _appendKey(String ch) {
    HapticFeedback.selectionClick();
    setState(() => _inputCtrl.text += ch);
  }

  void _backspace() {
    if (_inputCtrl.text.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _inputCtrl.text = _inputCtrl.text.substring(0, _inputCtrl.text.length - 1);
    });
  }

  Future<void> _pasteFromClipboard() async {
    final l10n = AppLocalizations.of(context)!;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.clipboardEmpty)),
        );
      }
      return;
    }
    setState(() {
      _inputCtrl.text = text;
      _emailMode = text.contains('@');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : const Color(0xFF121214);

    return SafeArea(
      child: Column(
        children: [
          // Верхняя панель: переключение режима + меню 3 точки
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: _emailMode ? l10n.switchToKeypad : l10n.switchToEmail,
                  onPressed: () => setState(() => _emailMode = !_emailMode),
                  icon: Icon(
                    _emailMode ? Icons.dialpad_rounded : Icons.alternate_email_rounded,
                    color: iconColor,
                    size: 23,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: iconColor, size: 25),
                  onSelected: (val) {
                    if (val == 'settings') widget.onOpenSettings();
                    if (val == 'keypad') widget.onToggleOpenKeypad();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'keypad',
                      child: Row(
                        children: [
                          Text(l10n.menuOpenKeypad),
                          const Spacer(),
                          if (widget.openToKeypad)
                            const Icon(Icons.check_rounded, size: 18, color: OneUiColors.switchActive),
                        ],
                      ),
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

          // Поле отображения номера / email
          Expanded(
            flex: 2,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _emailMode
                    ? TextField(
                        controller: _inputCtrl,
                        autofocus: true,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          hintText: l10n.enterPhoneOrEmail,
                          border: InputBorder.none,
                        ),
                      )
                    : Text(
                        _inputCtrl.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: _inputCtrl.text.length > 13 ? 28 : 36,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 1.0,
                          color: iconColor,
                        ),
                      ),
              ),
            ),
          ),

          // Капсула «Вставить номер из буфера обмена»
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: InkWell(
              onTap: _pasteFromClipboard,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF312A48), Color(0xFF283A35)]
                        : const [Color(0xFFE7E2F7), Color(0xFFDDF0E8)],
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.content_paste_rounded,
                      size: 16,
                      color: isDark ? Colors.white : const Color(0xFF1F1F24),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.pasteFromClipboard,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : const Color(0xFF1F1F24),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Цифровая клавиатура T9 RU/EN
          if (!_emailMode)
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _keys.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.32,
                  ),
                  itemBuilder: (_, idx) {
                    final key = _keys[idx];
                    return InkWell(
                      borderRadius: BorderRadius.circular(40),
                      onTap: () => _appendKey(key.$1),
                      onLongPress: key.$1 == '0' ? () => _appendKey('+') : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            key.$1,
                            style: TextStyle(
                              fontSize: 32,
                              height: 1.0,
                              fontWeight: FontWeight.w400,
                              color: iconColor,
                            ),
                          ),
                          if (key.$2.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              key.$2,
                              style: TextStyle(
                                fontSize: 10.5,
                                letterSpacing: 1.0,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                          if (key.$3.isNotEmpty)
                            Text(
                              key.$3,
                              style: TextStyle(
                                fontSize: 9.5,
                                letterSpacing: 0.6,
                                color: isDark ? Colors.white60 : Colors.black45,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

          // Зелёная кнопка вызова + backspace
          Padding(
            padding: const EdgeInsets.only(bottom: 92, top: 8),
            child: SizedBox(
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      final target = _inputCtrl.text.trim();
                      if (target.isNotEmpty) widget.onCallPressed(target);
                    },
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: OneUiColors.callGreen,
                        boxShadow: [
                          BoxShadow(
                            color: OneUiColors.callGreen.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.call_rounded, color: Colors.white, size: 32),
                    ),
                  ),
                  if (_inputCtrl.text.isNotEmpty)
                    Positioned(
                      right: 52,
                      child: IconButton(
                        onPressed: _backspace,
                        onLongPress: () => setState(() => _inputCtrl.clear()),
                        icon: Icon(Icons.backspace_outlined, color: iconColor, size: 24),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}