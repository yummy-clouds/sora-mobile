import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Reusable Warm Neobrutalist card with crisp espresso border and hard offset shadow.
class BrutalCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;
  final double radius;
  final List<BoxShadow> shadow;
  final VoidCallback? onTap;

  const BrutalCard({
    super.key,
    required this.child,
    this.color = AppTheme.surfaceColor,
    this.padding,
    this.margin,
    this.borderWidth = AppTheme.borderWidth,
    this.radius = AppTheme.radiusCard,
    this.shadow = AppTheme.shadowSm,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return Container(
      margin: margin,
      decoration: AppTheme.brutalBox(
        color: color,
        radius: radius,
        borderWidth: borderWidth,
        boxShadow: shadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                splashColor: AppTheme.secondaryColor.withValues(alpha: 0.35),
                highlightColor: AppTheme.softColor.withValues(alpha: 0.5),
                child: content,
              ),
            )
          : content,
    );
  }
}

/// Reusable badge following design.md moderate 6px border radius.
class BrutalBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final bool bordered;

  const BrutalBadge({
    super.key,
    required this.label,
    this.backgroundColor = AppTheme.softColor,
    this.foregroundColor = AppTheme.foregroundColor,
    this.icon,
    this.bordered = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
        border: bordered
            ? Border.all(color: AppTheme.borderColor, width: 1.5)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: foregroundColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Preserves the company logo (lib/assets/logo.jpg) aspect ratio & cream surface.
class SoraLogoMark extends StatelessWidget {
  final double size;
  final bool bordered;

  const SoraLogoMark({
    super.key,
    this.size = 34,
    this.bordered = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: bordered
            ? Border.all(color: AppTheme.borderColor, width: 2)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'lib/assets/logo.jpg',
        fit: BoxFit.contain,
        semanticLabel: 'Sora logo',
      ),
    );
  }
}
