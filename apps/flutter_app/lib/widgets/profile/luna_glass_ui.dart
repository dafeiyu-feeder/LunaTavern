import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/models.dart';

/// Metadata for the 6 bundled character portraits in `assets/characters/`.
class BundledPortraitItem {
  final String assetPath;
  final String title;
  final String styleTag;

  const BundledPortraitItem({
    required this.assetPath,
    required this.title,
    required this.styleTag,
  });
}

const List<BundledPortraitItem> kBundledPortraits = [
  BundledPortraitItem(
    assetPath: 'assets/characters/char_shenqinghe.jpg',
    title: '寒竹剑尊',
    styleTag: '古风仙侠',
  ),
  BundledPortraitItem(
    assetPath: 'assets/characters/char_linxi.jpg',
    title: '雨夜赛博',
    styleTag: '近未来科幻',
  ),
  BundledPortraitItem(
    assetPath: 'assets/characters/char_guyan.jpg',
    title: '霓虹总裁',
    styleTag: '都市暗夜',
  ),
  BundledPortraitItem(
    assetPath: 'assets/characters/char_seraphina.jpg',
    title: '绯月公爵',
    styleTag: '哥特奇幻',
  ),
  BundledPortraitItem(
    assetPath: 'assets/characters/char_suxiaonuan.jpg',
    title: '初晴学妹',
    styleTag: '清甜校园',
  ),
  BundledPortraitItem(
    assetPath: 'assets/characters/char_luochen.jpg',
    title: '雾都侦探',
    styleTag: '复古悬疑',
  ),
];

/// Frosted glass container adapted to dark & light [ThemePack] styles.
class LunaGlassCard extends StatelessWidget {
  final Widget child;
  final ThemePack themePack;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool enableBlur;

  const LunaGlassCard({
    super.key,
    required this.child,
    required this.themePack,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 20,
    this.borderColor,
    this.backgroundColor,
    this.onTap,
    this.enableBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themePack.isDark;
    final fill = backgroundColor ??
        (isDark
            ? themePack.bgSurface.withValues(alpha: 0.78)
            : themePack.bgSurface.withValues(alpha: 0.88));
    final stroke = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.10)
            : themePack.accent.withValues(alpha: 0.14));

    Widget cardContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: stroke, width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.28)
                : themePack.accent.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );

    if (enableBlur && themePack.glassBlur > 0) {
      cardContent = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: themePack.glassBlur.clamp(4.0, 24.0),
            sigmaY: themePack.glassBlur.clamp(4.0, 24.0),
          ),
          child: cardContent,
        ),
      );
    }

    if (onTap != null) {
      cardContent = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: cardContent,
        ),
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: cardContent);
    }
    return cardContent;
  }
}

/// Ambient gradient backdrop for screens matching dark/light ThemePack.
class LunaAmbientScaffold extends StatelessWidget {
  final ThemePack themePack;
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  const LunaAmbientScaffold({
    super.key,
    required this.themePack,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themePack.isDark;
    return Scaffold(
      backgroundColor: themePack.bgPrimary,
      extendBodyBehindAppBar: false,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          Positioned(
            top: -110,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      themePack.accent.withValues(alpha: isDark ? 0.22 : 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      themePack.accentSecondary.withValues(alpha: isDark ? 0.16 : 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }
}

/// Sleek section header with glowing accent pill indicator.
class LunaSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final ThemePack themePack;
  final Widget? trailing;

  const LunaSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.themePack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [themePack.accent, themePack.accentSecondary],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15 * themePack.fontScale,
                  fontWeight: FontWeight.w700,
                  color: themePack.textPrimary,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12 * themePack.fontScale,
                    color: themePack.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Compact pill badge for tags, status, and capabilities.
class LunaBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final double fontSize;

  const LunaBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.36), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gradient primary CTA button with built-in loading indicator.
class LunaGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final ThemePack themePack;
  final double height;

  const LunaGradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.loading = false,
    required this.themePack,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled ? 1.0 : 0.55,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onPressed : null,
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: [themePack.accent, themePack.accentSecondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: themePack.accent.withValues(alpha: 0.32),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Smart image widget supporting asset paths, local files, URLs, and fallback monogram.
class LunaPortraitImage extends StatelessWidget {
  final String? path;
  final String fallbackName;
  final ThemePack themePack;
  final BoxFit fit;
  final double? width;
  final double? height;

  const LunaPortraitImage({
    super.key,
    required this.path,
    required this.fallbackName,
    required this.themePack,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = path?.trim() ?? '';
    if (trimmed.isEmpty) {
      return _buildFallback();
    }
    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }
    final file = File(trimmed);
    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    final initial = fallbackName.trim().isNotEmpty ? fallbackName.trim().substring(0, 1) : '月';
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themePack.accent.withValues(alpha: 0.72),
            themePack.accentSecondary.withValues(alpha: 0.55),
          ],
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Consistent frosted-glass [InputDecoration] matching [ThemePack].
InputDecoration lunaInputDecoration(
  ThemePack themePack, {
  String? labelText,
  String? hintText,
  String? helperText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  bool dense = false,
}) {
  final isDark = themePack.isDark;
  final fill = isDark
      ? Colors.white.withValues(alpha: 0.05)
      : Colors.black.withValues(alpha: 0.035);
  final borderColor = isDark
      ? Colors.white.withValues(alpha: 0.12)
      : Colors.black.withValues(alpha: 0.12);

  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    isDense: dense,
    filled: true,
    fillColor: fill,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    labelStyle: TextStyle(color: themePack.textSecondary, fontSize: 13),
    hintStyle: TextStyle(color: themePack.textSecondary.withValues(alpha: 0.6), fontSize: 13),
    helperStyle: TextStyle(color: themePack.textSecondary, fontSize: 11),
    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: dense ? 10 : 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: borderColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: themePack.accent, width: 1.4),
    ),
  );
}

/// Shows a clean floating SnackBar toast.
void showLunaSnack(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
}

/// Writes UTF-8 text into a temporary file and invokes native system share sheet.
Future<void> shareTextAsFile({
  required String filename,
  required String content,
  String? subject,
  String? mimeType,
}) async {
  final dir = await getTemporaryDirectory();
  final safeName = filename.replaceAll(RegExp(r'[^\w\.\-\u4e00-\u9fa5]'), '_');
  final file = File('${dir.path}/$safeName');
  await file.writeAsString(content, flush: true);
  await Share.shareXFiles(
    [XFile(file.path, mimeType: mimeType)],
    subject: subject ?? safeName,
  );
}

/// Writes binary bytes into a temporary file and invokes native system share sheet.
Future<void> shareBytesAsFile({
  required String filename,
  required Uint8List bytes,
  String? subject,
  String? mimeType,
}) async {
  final dir = await getTemporaryDirectory();
  final safeName = filename.replaceAll(RegExp(r'[^\w\.\-\u4e00-\u9fa5]'), '_');
  final file = File('${dir.path}/$safeName');
  await file.writeAsBytes(bytes, flush: true);
  await Share.shareXFiles(
    [XFile(file.path, mimeType: mimeType)],
    subject: subject ?? safeName,
  );
}

/// Loads raw bytes for a character's avatar and converts JPG/WEBP to PNG bytes when possible
/// so exported SillyTavern V2 PNG character cards preserve the actual portrait image.
Future<Uint8List?> loadAvatarAsPngBytes(String? avatarPath) async {
  final trimmed = avatarPath?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  Uint8List? raw;
  try {
    if (trimmed.startsWith('assets/')) {
      final data = await rootBundle.load(trimmed);
      raw = data.buffer.asUint8List();
    } else if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      final file = File(trimmed);
      if (await file.exists()) {
        raw = await file.readAsBytes();
      }
    }
  } catch (_) {
    return null;
  }
  if (raw == null || raw.isEmpty) return null;

  // Already a PNG? Return directly.
  if (raw.length >= 8 &&
      raw[0] == 0x89 &&
      raw[1] == 0x50 &&
      raw[2] == 0x4E &&
      raw[3] == 0x47) {
    return raw;
  }

  // Decode via Flutter codec and re-encode as PNG so the portrait survives export.
  try {
    final codec = await instantiateImageCodec(raw);
    final frame = await codec.getNextFrame();
    final pngData = await frame.image.toByteData(format: ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();
    return pngData?.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}

/// Formats a [Color] to `#AARRGGBB` hex string compatible with [ThemePack].
String colorToHex(Color color) {
  final a = (color.a * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final r = (color.r * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final g = (color.g * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final b = (color.b * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${(a + r + g + b).toUpperCase()}';
}
