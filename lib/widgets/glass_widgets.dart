import 'package:flutter/material.dart';

import '../theme/cyber_emerald_theme.dart';

/// Full-screen deep navy-emerald background with GPU-cached ambient glow orbs.
class AmbientBackground extends StatelessWidget {
  final Widget child;

  const AmbientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Raster-cached once by GPU; never repaints on scroll or typing.
        const RepaintBoundary(child: _StaticAmbientCanvas()),
        child,
      ],
    );
  }
}

class _StaticAmbientCanvas extends StatelessWidget {
  const _StaticAmbientCanvas();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: CyberEmeraldColors.backgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -90,
            left: -80,
            child: _GlowOrb(
              size: 280,
              color: CyberEmeraldColors.orbEmerald.withValues(alpha: 0.30),
            ),
          ),
          Positioned(
            top: 220,
            right: -100,
            child: _GlowOrb(
              size: 310,
              color: CyberEmeraldColors.orbCyan.withValues(alpha: 0.24),
            ),
          ),
          Positioned(
            bottom: -90,
            left: 20,
            child: _GlowOrb(
              size: 260,
              color: CyberEmeraldColors.orbTeal.withValues(alpha: 0.22),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
            stops: const [0.0, 0.72],
          ),
        ),
      ),
    );
  }
}

/// High-FPS simulated frosted Glassmorphism container (zero BackdropFilter cost).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? fillColor;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.fillColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fillColor,
        gradient: fillColor == null
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xB811263B), // frosted top-left sheen
                  Color(0xA60A192A), // deep translucent glass body
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? CyberEmeraldColors.glassBorder,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33020617),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Primary Emerald-to-Cyan gradient button with clean disabled styling.
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled ? 1.0 : 0.45,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            height: 52,
            decoration: BoxDecoration(
              gradient: enabled ? CyberEmeraldColors.primaryGradient : null,
              color: enabled ? null : CyberEmeraldColors.glassFillStrong,
              borderRadius: BorderRadius.circular(16),
              border: enabled
                  ? null
                  : Border.all(color: CyberEmeraldColors.glassBorder),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: CyberEmeraldColors.emerald.withValues(
                          alpha: 0.25,
                        ),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 20,
                    color: enabled
                        ? CyberEmeraldColors.onPrimary
                        : CyberEmeraldColors.textMuted,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: enabled
                        ? CyberEmeraldColors.onPrimary
                        : CyberEmeraldColors.textMuted,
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
    final color = accentColor ?? CyberEmeraldColors.emeraldLight;
    final n = matrix.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: CyberEmeraldColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: CyberEmeraldColors.glassInnerCell,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CyberEmeraldColors.glassBorder),
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MatrixBracket(isLeft: true, color: color),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(n, (r) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: r == n - 1 ? 0 : 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(n, (c) {
                          return SizedBox(
                            width: 38,
                            child: Text(
                              '${matrix[r][c]}',
                              textAlign: TextAlign.center,
                              style: CyberEmeraldTheme.monoStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: CyberEmeraldColors.textPrimary,
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
                const SizedBox(width: 8),
                _MatrixBracket(isLeft: false, color: color),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MatrixBracket extends StatelessWidget {
  final bool isLeft;
  final Color color;

  const _MatrixBracket({required this.isLeft, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: color, width: 1.8),
          bottom: BorderSide(color: color, width: 1.8),
          left: isLeft ? BorderSide(color: color, width: 1.8) : BorderSide.none,
          right: isLeft
              ? BorderSide.none
              : BorderSide(color: color, width: 1.8),
        ),
      ),
    );
  }
}
