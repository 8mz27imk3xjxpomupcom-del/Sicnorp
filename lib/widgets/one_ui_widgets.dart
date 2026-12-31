import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/one_ui_theme.dart';

class OneUiCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const OneUiCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? OneUiColors.darkCard : OneUiColors.lightCard,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class OneUiNotificationDot extends StatelessWidget {
  const OneUiNotificationDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: OneUiColors.notificationDot,
        shape: BoxShape.circle,
      ),
    );
  }
}

class OneUiBottomPillNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final String keypadLabel;
  final String recentsLabel;
  final String contactsLabel;

  const OneUiBottomPillNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.keypadLabel,
    required this.recentsLabel,
    required this.contactsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      (icon: Icons.dialpad_rounded, label: keypadLabel),
      (icon: Icons.phone_callback_rounded, label: recentsLabel),
      (icon: Icons.person_rounded, label: contactsLabel),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12, left: 28, right: 28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 64,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: isDark ? OneUiColors.darkNavPill : OneUiColors.lightNavPill,
                borderRadius: BorderRadius.circular(36),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(items.length, (idx) {
                  final active = currentIndex == idx;
                  final color = active
                      ? (isDark ? Colors.white : const Color(0xFF121214))
                      : (isDark ? Colors.white70 : Colors.black54);
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: active
                              ? (isDark ? OneUiColors.darkNavActive : OneUiColors.lightNavActive)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(items[idx].icon, size: 22, color: color),
                            const SizedBox(height: 2),
                            Text(
                              items[idx].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OneUiSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const OneUiSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 27,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value
              ? OneUiColors.switchActive
              : (isDark ? const Color(0xFF4F4F55) : const Color(0xFFC6C6CC)),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 21,
            height: 21,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}