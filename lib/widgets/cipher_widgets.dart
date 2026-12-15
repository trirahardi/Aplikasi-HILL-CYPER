import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clean architectural surface container with crisp 1px border and restrained elevation.
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 14,
    this.borderColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? p.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? p.border, width: 1),
        boxShadow: isLight
            ? const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

/// Minimal geometric "[H]." matrix brand emblem matching the app launcher icon.
class AppBrandMark extends StatelessWidget {
  final double size;

  const AppBrandMark({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.primaryActionBg,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: CustomPaint(
        painter: _MatrixHMarkPainter(
          foreground: p.primaryActionFg,
          accent: p.accent,
        ),
      ),
    );
  }
}

class _MatrixHMarkPainter extends CustomPainter {
  final Color foreground;
  final Color accent;

  const _MatrixHMarkPainter({
    required this.foreground,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fgPaint = Paint()
      ..color = foreground
      ..style = PaintingStyle.fill;

    final accentPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;

    final stroke = w * 0.062;
    final top = h * 0.24;
    final bottom = h * 0.76;
    final bHeight = bottom - top;
    final arm = w * 0.11;

    // Left bracket '['
    final leftX = w * 0.18;
    canvas.drawRect(Rect.fromLTWH(leftX, top, stroke, bHeight), fgPaint);
    canvas.drawRect(Rect.fromLTWH(leftX, top, arm, stroke), fgPaint);
    canvas.drawRect(
      Rect.fromLTWH(leftX, bottom - stroke, arm, stroke),
      fgPaint,
    );

    // Right bracket ']'
    final rightX = w * 0.74;
    canvas.drawRect(
      Rect.fromLTWH(rightX - stroke, top, stroke, bHeight),
      fgPaint,
    );
    canvas.drawRect(Rect.fromLTWH(rightX - arm, top, arm, stroke), fgPaint);
    canvas.drawRect(
      Rect.fromLTWH(rightX - arm, bottom - stroke, arm, stroke),
      fgPaint,
    );

    // Centered geometric 'H'
    final hTop = h * 0.32;
    final hBottom = h * 0.68;
    final hStroke = w * 0.082;
    final hLeft = w * 0.34;
    final hRight = w * 0.58 - hStroke;
    canvas.drawRect(
      Rect.fromLTWH(hLeft, hTop, hStroke, hBottom - hTop),
      fgPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(hRight, hTop, hStroke, hBottom - hTop),
      fgPaint,
    );
    final barY = (hTop + hBottom) / 2 - (hStroke * 0.45);
    canvas.drawRect(
      Rect.fromLTWH(hLeft, barY, (hRight + hStroke) - hLeft, hStroke * 0.9),
      fgPaint,
    );

    // Precision cobalt square accent at bottom-right
    final dotSize = w * 0.075;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.785, bottom - dotSize, dotSize, dotSize),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MatrixHMarkPainter oldDelegate) {
    return oldDelegate.foreground != foreground || oldDelegate.accent != accent;
  }
}

/// High-contrast solid primary action button.
class PrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const PrimaryActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onPressed != null;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 140),
      opacity: enabled ? 1.0 : 0.42,
      child: Material(
        color: enabled ? p.primaryActionBg : p.surfaceRecessed,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: enabled ? null : Border.all(color: p.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18,
                    color: enabled ? p.primaryActionFg : p.textMuted,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                    color: enabled ? p.primaryActionFg : p.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle mathematical square brackets `[ ... ]` wrapping either an editable
/// matrix grid or a read-only numeric matrix.
class MatrixBrackets extends StatelessWidget {
  final Widget child;
  final Color? bracketColor;
  final double bracketWidth;
  final double strokeWidth;
  final double spacing;

  const MatrixBrackets({
    super.key,
    required this.child,
    this.bracketColor,
    this.bracketWidth = 7,
    this.strokeWidth = 1.6,
    this.spacing = 10,
  });

  @override
  Widget build(BuildContext context) {
    final color = bracketColor ?? context.palette.borderStrong;
    return IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BracketEdge(
            isLeft: true,
            color: color,
            width: bracketWidth,
            strokeWidth: strokeWidth,
          ),
          SizedBox(width: spacing),
          Flexible(child: child),
          SizedBox(width: spacing),
          _BracketEdge(
            isLeft: false,
            color: color,
            width: bracketWidth,
            strokeWidth: strokeWidth,
          ),
        ],
      ),
    );
  }
}

class _BracketEdge extends StatelessWidget {
  final bool isLeft;
  final Color color;
  final double width;
  final double strokeWidth;

  const _BracketEdge({
    required this.isLeft,
    required this.color,
    required this.width,
    required this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: color, width: strokeWidth);
    return Container(
      width: width,
      decoration: BoxDecoration(
        border: Border(
          top: side,
          bottom: side,
          left: isLeft ? side : BorderSide.none,
          right: isLeft ? BorderSide.none : side,
        ),
      ),
    );
  }
}

/// Renders a 2x2 or 3x3 integer matrix inside clean mathematical brackets.
class MatrixDisplay extends StatelessWidget {
  final List<List<int>> matrix;
  final String? title;
  final Color? accentColor;

  const MatrixDisplay({
    super.key,
    required this.matrix,
    this.title,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final n = matrix.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: p.surfaceRecessed,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.border),
          ),
          child: MatrixBrackets(
            bracketColor: accentColor ?? p.borderStrong,
            bracketWidth: 6,
            spacing: 8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(n, (r) {
                return Padding(
                  padding: EdgeInsets.only(bottom: r == n - 1 ? 0 : 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(n, (c) {
                      return SizedBox(
                        width: 36,
                        child: Text(
                          '${matrix[r][c]}',
                          textAlign: TextAlign.center,
                          style: AppTheme.mono.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}
