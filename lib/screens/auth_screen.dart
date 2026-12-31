import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../theme/one_ui_theme.dart';
import '../widgets/one_ui_widgets.dart';

class AuthScreen extends StatefulWidget {
  final AuthService authService;
  const AuthScreen({super.key, required this.authService});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.authService.signInWithGoogle();
    } catch (e) {
      if (!mounted) return;
      final isRu = Localizations.localeOf(context).languageCode == 'ru';
      final raw = e.toString().replaceAll(RegExp(r'\[.*?\]\s*'), '');
      final isDevError = raw.contains('ApiException: 10') ||
          raw.contains('sign_in_failed');
      setState(() {
        _error = isDevError
            ? (isRu
                ? 'Ошибка настройки Google Sign-In (код 10). Проверьте SHA-1 в Firebase Console и обновите google-services.json.'
                : 'Google Sign-In config error (code 10). Check SHA-1 in Firebase Console and update google-services.json.')
            : raw;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRu = Localizations.localeOf(context).languageCode == 'ru';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
          children: [
            const SizedBox(height: 48),
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: OneUiColors.callGreen.withValues(alpha: 0.16),
                ),
                child: const Icon(
                  Icons.phone_rounded,
                  size: 38,
                  color: OneUiColors.callGreen,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.appTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 10),
            Text(
              isRu
                  ? 'Войдите через Google, чтобы получить\nуникальный внутренний номер для звонков.'
                  : 'Sign in with Google to get\na unique internal calling number.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            OneUiCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor:
                            isDark ? const Color(0xFF131314) : Colors.white,
                        foregroundColor:
                            isDark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF8E918F)
                              : const Color(0xFF747775),
                          width: 1,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _loading ? null : _signInWithGoogle,
                      child: _loading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: isDark
                                    ? const Color(0xFFE3E3E3)
                                    : const Color(0xFF1F1F1F),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const _GoogleLogo(size: 20),
                                const SizedBox(width: 12),
                                Text(
                                  isRu
                                      ? 'Войти через Google'
                                      : 'Sign in with Google',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: OneUiColors.missedOrangeRed,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final stroke = size.width * 0.19;
    final radius = size.width * 0.39;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: radius);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Красная дуга (верх)
    canvas.drawArc(rect, -145 * math.pi / 180, 105 * math.pi / 180, false,
        arcPaint(const Color(0xFFEA4335)));
    // Жёлтая дуга (лево)
    canvas.drawArc(rect, 145 * math.pi / 180, 72 * math.pi / 180, false,
        arcPaint(const Color(0xFFFBBC05)));
    // Зелёная дуга (низ)
    canvas.drawArc(rect, 40 * math.pi / 180, 107 * math.pi / 180, false,
        arcPaint(const Color(0xFF34A853)));
    // Синяя дуга (право-низ)
    canvas.drawArc(rect, -3 * math.pi / 180, 45 * math.pi / 180, false,
        arcPaint(const Color(0xFF4285F4)));
    // Синяя горизонтальная черта
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + radius + stroke * 0.48, cy),
      arcPaint(const Color(0xFF4285F4)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}