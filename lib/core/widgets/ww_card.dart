import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Carte de base avec bordure subtile et fond surface
class WwCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Gradient? gradient;
  final double radius;
  final Border? border;

  const WwCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.gradient,
    this.radius = 20,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppTheme.surface1) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: const Color(0xFF1A2E42), width: 1),
      ),
      child: child,
    );
  }
}

/// Badge coloré avec icône
class WwBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const WwBadge({super.key, required this.icon, required this.color, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}

/// Titre de section avec ligne décorative
class WwSectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const WwSectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 18, decoration: BoxDecoration(
          gradient: AppTheme.gradientAccent,
          borderRadius: BorderRadius.circular(2),
        )),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2,
        ))),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Bouton gradient plein
class WwGradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Gradient gradient;
  final EdgeInsetsGeometry padding;

  const WwGradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.gradient = AppTheme.gradientAccent,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedOpacity(
        opacity: onPressed == null ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accent.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
