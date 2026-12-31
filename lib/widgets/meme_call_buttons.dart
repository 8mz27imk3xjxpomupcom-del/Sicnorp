import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum MemeHandsetStyle {
  decline,  // Горизонтальная трубка дугой вверх (сброс)
  accept,   // Стандартная трубка под углом (принять)
  sicnorp,  // Зеркально отражённая трубка вправо-вверх (инверсия)
  papip,    // Перевёрнутая трубка «улыбка» вниз (00:12)
}

class MemeCallDiamond extends StatefulWidget {
  final String declineLabel;
  final String acceptLabel;
  final String sicnorpLabel;
  final String papipLabel;
  final VoidCallback onDecline;
  final VoidCallback onAccept;
  final VoidCallback onSicnorp;
  final VoidCallback onPapip;

  const MemeCallDiamond({
    super.key,
    required this.declineLabel,
    required this.acceptLabel,
    required this.sicnorpLabel,
    required this.papipLabel,
    required this.onDecline,
    required this.onAccept,
    required this.onSicnorp,
    required this.onPapip,
  });

  @override
  State<MemeCallDiamond> createState() => _MemeCallDiamondState();
}

class _MemeCallDiamondState extends State<MemeCallDiamond>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (context, _) {
        final pulse = Curves.easeInOut.transform(_pulseCtrl.value);
        return SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TOP: Decline / Отклонить
              _UpgradedCallButton(
                label: widget.declineLabel,
                style: MemeHandsetStyle.decline,
                gradientTop: const Color(0xFFFF633E),
                gradientBottom: const Color(0xFFD91E00),
                glowColor: const Color(0xFFFF3B14),
                glowStrength: 0.24,
                iconShadowOpacity: 0.22,
                onTap: () {
                  HapticFeedback.heavyImpact();
                  widget.onDecline();
                },
              ),
              const SizedBox(height: 12),
              // MIDDLE: Accept / Принять  +  Sicnorp / Сыклонить
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _UpgradedCallButton(
                    label: widget.acceptLabel,
                    style: MemeHandsetStyle.accept,
                    gradientTop: const Color(0xFF4CFF6A),
                    gradientBottom: const Color(0xFF00B323),
                    glowColor: const Color(0xFF00E630),
                    glowStrength: 0.25 + (pulse * 0.20),
                    pulseScale: 1.0 + (pulse * 0.03),
                    iconShadowOpacity: 0.22,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      widget.onAccept();
                    },
                  ),
                  _UpgradedCallButton(
                    label: widget.sicnorpLabel,
                    style: MemeHandsetStyle.sicnorp,
                    gradientTop: const Color(0xFF9A5EFF),
                    gradientBottom: const Color(0xFF4200D4),
                    glowColor: const Color(0xFF7B2CFF),
                    glowStrength: 0.30 + (pulse * 0.14),
                    iconShadowOpacity: 0.25,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      widget.onSicnorp();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // BOTTOM: Papip / Паклонк (с фирменной тёплой золотой аурой)
              _UpgradedCallButton(
                label: widget.papipLabel,
                style: MemeHandsetStyle.papip,
                gradientTop: const Color(0xFFFFFA65),
                gradientBottom: const Color(0xFFF5B200),
                glowColor: const Color(0xFFFFD900),
                glowStrength: 0.42 + (pulse * 0.22),
                pulseScale: 1.0 + (pulse * 0.025),
                iconShadowOpacity: 0.36,
                onTap: () {
                  HapticFeedback.heavyImpact();
                  widget.onPapip();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UpgradedCallButton extends StatefulWidget {
  final String label;
  final MemeHandsetStyle style;
  final Color gradientTop;
  final Color gradientBottom;
  final Color glowColor;
  final double glowStrength;
  final double pulseScale;
  final double iconShadowOpacity;
  final VoidCallback onTap;

  const _UpgradedCallButton({
    required this.label,
    required this.style,
    required this.gradientTop,
    required this.gradientBottom,
    required this.glowColor,
    required this.glowStrength,
    required this.iconShadowOpacity,
    required this.onTap,
    this.pulseScale = 1.0,
  });

  @override
  State<_UpgradedCallButton> createState() => _UpgradedCallButtonState();
}

class _UpgradedCallButtonState extends State<_UpgradedCallButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = _pressed ? 0.90 : widget.pulseScale;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutBack,
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.28, -0.36),
                  radius: 1.08,
                  colors: [widget.gradientTop, widget.gradientBottom],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.42),
                  width: 1.25,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.glowColor.withValues(alpha: widget.glowStrength),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Верхний стеклянный блик
                  Positioned(
                    top: 5,
                    child: Container(
                      width: 50,
                      height: 22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.32),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Тень под трубкой для контраста (критично для жёлтой Papip)
                  Transform.translate(
                    offset: const Offset(0, 1.8),
                    child: CustomPaint(
                      size: const Size(44, 44),
                      painter: _MemeHandsetPainter(
                        style: widget.style,
                        color: Colors.black.withValues(alpha: widget.iconShadowOpacity),
                        showFlipAccent: false,
                      ),
                    ),
                  ),
                  // Основная белая иконка
                  CustomPaint(
                    size: const Size(44, 44),
                    painter: _MemeHandsetPainter(
                      style: widget.style,
                      color: Colors.white,
                      showFlipAccent: widget.style == MemeHandsetStyle.sicnorp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: isDark ? Colors.white : const Color(0xFF141418),
              shadows: isDark
                  ? [
                      Shadow(
                        color: widget.glowColor.withValues(alpha: 0.38),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemeHandsetPainter extends CustomPainter {
  final MemeHandsetStyle style;
  final Color color;
  final bool showFlipAccent;

  _MemeHandsetPainter({
    required this.style,
    required this.color,
    required this.showFlipAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    switch (style) {
      case MemeHandsetStyle.accept:
        // Стандартный угол (принять)
        break;
      case MemeHandsetStyle.decline:
        // Горизонтальная трубка дугой вниз (сброс)
        canvas.rotate(math.pi * 0.75);
        break;
      case MemeHandsetStyle.sicnorp:
        // Зеркальное отражение (иконка как на скриншотах Sicnorp/Сыклонить)
        canvas.scale(-1, 1);
        break;
      case MemeHandsetStyle.papip:
        // Перевёрнутая «улыбка» (иконка как на скриншотах Papip/Паклонк)
        canvas.rotate(-math.pi * 0.25);
        break;
    }

    // Силуэт классической трубки Samsung/Material
    final s = size.width / 44.0;
    final path = Path()
      ..moveTo(-12.5 * s, -11.5 * s)
      ..quadraticBezierTo(-14.5 * s, -11.0 * s, -14.2 * s, -8.2 * s)
      ..cubicTo(-13.8 * s, 1.5 * s, -1.5 * s, 13.8 * s, 8.2 * s, 14.2 * s)
      ..quadraticBezierTo(11.0 * s, 14.5 * s, 11.5 * s, 12.5 * s)
      ..lineTo(13.2 * s, 7.6 * s)
      ..quadraticBezierTo(13.7 * s, 5.5 * s, 11.8 * s, 4.7 * s)
      ..lineTo(7.4 * s, 2.8 * s)
      ..quadraticBezierTo(5.6 * s, 2.0 * s, 4.3 * s, 3.4 * s)
      ..lineTo(2.4 * s, 5.3 * s)
      ..cubicTo(-1.0 * s, 3.6 * s, -3.6 * s, 1.0 * s, -5.3 * s, -2.4 * s)
      ..lineTo(-3.4 * s, -4.3 * s)
      ..quadraticBezierTo(-2.0 * s, -5.6 * s, -2.8 * s, -7.4 * s)
      ..lineTo(-4.7 * s, -11.8 * s)
      ..quadraticBezierTo(-5.5 * s, -13.7 * s, -7.6 * s, -13.2 * s)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();

    // Тонкая дуга-акцент разворота на Sicnorp
    if (showFlipAccent) {
      final arcPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(size.width * 0.5, size.height * 0.5), radius: 18),
        -math.pi * 0.88,
        math.pi * 0.42,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MemeHandsetPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.color != color ||
      oldDelegate.showFlipAccent != showFlipAccent;
}