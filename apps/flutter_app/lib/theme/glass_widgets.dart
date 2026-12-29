import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/theme_pack.dart';
import 'luna_theme.dart';

/// Frosted-glass container obeying [ThemePack.glassBlur] and theme surface colors.
class GlassCard extends StatelessWidget {
  final Widget child;
  final ThemePack themePack;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? color;
  final Color? borderColor;
  final double? blur;
  final double borderWidth;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GlassCard({
    super.key,
    required this.child,
    required this.themePack,
    this.padding,
    this.margin,
    this.borderRadius,
    this.color,
    this.borderColor,
    this.blur,
    this.borderWidth = 1.0,
    this.boxShadow,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(themePack.bubbleRadius.clamp(10.0, 28.0));
    final sigma = (blur ?? themePack.glassBlur).clamp(0.0, 28.0);
    final fillColor = color ?? LunaTheme.glassFillColor(themePack);
    final strokeColor = borderColor ?? LunaTheme.glassBorderColor(themePack);

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: radius,
        border: borderWidth > 0 ? Border.all(color: strokeColor, width: borderWidth) : null,
        boxShadow: boxShadow,
      ),
      child: child,
    );

    if (onTap != null || onLongPress != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          splashColor: themePack.accent.withValues(alpha: 0.14),
          highlightColor: themePack.accent.withValues(alpha: 0.08),
          child: content,
        ),
      );
    }

    Widget clipped = ClipRRect(
      borderRadius: radius,
      child: sigma > 0.5
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: content,
            )
          : content,
    );

    if (margin != null) {
      clipped = Padding(padding: margin!, child: clipped);
    }
    return clipped;
  }
}

/// Circular translucent glass action button ideal for full-bleed portrait overlays.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final Color? fillColor;
  final bool active;
  final Color? activeColor;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 40,
    this.iconSize = 20,
    this.iconColor,
    this.fillColor,
    this.active = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = activeColor ?? Theme.of(context).colorScheme.primary;
    final bg = active
        ? accent.withValues(alpha: 0.34)
        : (fillColor ?? Colors.black.withValues(alpha: 0.36));
    final border = active
        ? accent.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.18);

    Widget btn = ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: bg,
          shape: CircleBorder(side: BorderSide(color: border, width: 1)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: iconSize,
                color: iconColor ?? (active ? Colors.white : Colors.white.withValues(alpha: 0.94)),
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      btn = Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

/// Sleek frosted pill chip for categories & filters.
class CategoryPill extends StatelessWidget {
  final String label;
  final bool selected;
  final ThemePack themePack;
  final VoidCallback onTap;
  final IconData? icon;

  const CategoryPill({
    super.key,
    required this.label,
    required this.selected,
    required this.themePack,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themePack.isDark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: selected ? LunaTheme.accentGradient(themePack) : null,
          color: selected
              ? null
              : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.055)),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.28)
                : LunaTheme.glassBorderColor(themePack),
            width: 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: themePack.accent.withValues(alpha: 0.32),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : themePack.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13 * themePack.fontScale.clamp(0.9, 1.2),
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : themePack.textPrimary.withValues(alpha: 0.85),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seamless multi-source portrait renderer supporting:
/// - bundled `assets/...`
/// - local files (`/path/...` or `file://...`)
/// - inline `data:image/...;base64,...`
/// - remote `http(s)://...`
/// - graceful stylized gradient fallback with character monogram.
class PortraitImage extends StatelessWidget {
  final String source;
  final String fallbackLabel;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final String? heroTag;
  final double? width;
  final double? height;
  final Color? accentColor;

  const PortraitImage({
    super.key,
    required this.source,
    this.fallbackLabel = 'L',
    this.fit = BoxFit.cover,
    this.alignment = const Alignment(0, -0.25),
    this.borderRadius,
    this.heroTag,
    this.width,
    this.height,
    this.accentColor,
  });

  static final Map<String, Uint8List> _dataUriCache = {};

  @override
  Widget build(BuildContext context) {
    Widget img = _buildImageCore();

    if (width != null || height != null) {
      img = SizedBox(width: width, height: height, child: img);
    }

    if (borderRadius != null) {
      img = ClipRRect(borderRadius: borderRadius!, child: img);
    }

    if (heroTag != null && heroTag!.isNotEmpty) {
      img = Hero(
        tag: heroTag!,
        flightShuttleBuilder: (_, animation, _, _, toHeroContext) {
          return FadeTransition(
            opacity: animation.drive(Tween<double>(begin: 0.88, end: 1.0)),
            child: toHeroContext.widget,
          );
        },
        child: img,
      );
    }

    return img;
  }

  Widget _buildImageCore() {
    final trimmed = source.trim();
    if (trimmed.isEmpty) {
      return _buildFallback();
    }

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    if (trimmed.startsWith('data:image/')) {
      final bytes = _decodeDataUri(trimmed);
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: fit,
          alignment: alignment,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      }
      return _buildFallback();
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Stack(
            fit: StackFit.expand,
            children: [
              _buildFallback(showMonogram: false),
              Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          );
        },
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    final filePath = trimmed.startsWith('file://') ? trimmed.substring(7) : trimmed;
    final file = File(filePath);
    return Image.file(
      file,
      fit: fit,
      alignment: alignment,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Uint8List? _decodeDataUri(String uri) {
    final cached = _dataUriCache[uri];
    if (cached != null) return cached;
    try {
      final comma = uri.indexOf(',');
      if (comma < 0) return null;
      final bytes = base64Decode(uri.substring(comma + 1));
      if (_dataUriCache.length > 32) {
        _dataUriCache.remove(_dataUriCache.keys.first);
      }
      _dataUriCache[uri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Widget _buildFallback({bool showMonogram = true}) {
    final hash = fallbackLabel.codeUnits.fold<int>(0, (acc, c) => acc * 31 + c);
    final palettes = <List<Color>>[
      const [Color(0xFF1E1B4B), Color(0xFF4C1D95), Color(0xFF0F172A)],
      const [Color(0xFF0F172A), Color(0xFF155E75), Color(0xFF1E1B4B)],
      const [Color(0xFF2E1025), Color(0xFF881337), Color(0xFF140A12)],
      const [Color(0xFF172554), Color(0xFF3730A3), Color(0xFF0B1120)],
      const [Color(0xFF1F2937), Color(0xFF6D28D9), Color(0xFF111827)],
    ];
    final colors = accentColor != null
        ? [
            Color.lerp(const Color(0xFF0F172A), accentColor, 0.35)!,
            Color.lerp(const Color(0xFF1E1B4B), accentColor, 0.55)!,
            const Color(0xFF0B0D17),
          ]
        : palettes[hash.abs() % palettes.length];
    final initial = fallbackLabel.trim().isNotEmpty ? fallbackLabel.trim().characters.first : '月';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: showMonogram
          ? Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

/// Maps string icon names from [PluginSlotRegistration] to Material icons.
IconData resolvePluginSlotIcon(String? iconName, {IconData fallback = Icons.extension_rounded}) {
  switch (iconName?.trim().toLowerCase()) {
    case 'auto_stories':
    case 'book':
    case 'memory':
      return Icons.auto_stories_rounded;
    case 'auto_awesome':
    case 'sparkle':
    case 'sparkles':
      return Icons.auto_awesome_rounded;
    case 'psychology':
    case 'think':
      return Icons.psychology_rounded;
    case 'bolt':
    case 'flash':
    case 'quick':
      return Icons.bolt_rounded;
    case 'tune':
    case 'settings':
      return Icons.tune_rounded;
    case 'star':
    case 'favorite':
      return Icons.star_rounded;
    case 'chat':
    case 'forum':
      return Icons.forum_rounded;
    case 'bookmark':
      return Icons.bookmark_rounded;
    case 'translate':
      return Icons.translate_rounded;
    case 'code':
    case 'html':
      return Icons.code_rounded;
    case 'palette':
    case 'theme':
      return Icons.palette_rounded;
    case 'explore':
    case 'discover':
      return Icons.explore_rounded;
    default:
      return fallback;
  }
}
