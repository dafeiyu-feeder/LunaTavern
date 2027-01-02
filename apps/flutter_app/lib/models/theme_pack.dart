import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';

/// Customizable ThemePack for Otherlane (MaoBox / Xingye dark glass, light glass, or user imported).
class ThemePack {
  final String id;
  final String name;
  final String base; // 'dark' | 'light'
  final String? author;
  final String? description;
  final bool isBuiltin;
  final Map<String, dynamic> tokens;

  const ThemePack({
    required this.id,
    required this.name,
    this.base = 'dark',
    this.author,
    this.description,
    this.isBuiltin = false,
    required this.tokens,
  });

  bool get isDark => base != 'light';

  Color get bgPrimary => _parseColor(tokens['bgPrimary'], isDark ? const Color(0xFF0B0D17) : const Color(0xFFF6F7FB));
  Color get bgSurface => _parseColor(tokens['bgSurface'], isDark ? const Color(0xFF151929) : const Color(0xFFFFFFFF));
  Color get accent => _parseColor(tokens['accent'], const Color(0xFF8B5CF6));
  Color get accentSecondary => _parseColor(tokens['accentSecondary'], const Color(0xFF38BDF8));
  Color get bubbleUser => _parseColor(tokens['bubbleUser'], isDark ? const Color(0xCC6D28D9) : const Color(0xFF7C3AED));
  Color get bubbleChar => _parseColor(tokens['bubbleChar'], isDark ? const Color(0xB8141826) : const Color(0xE6FFFFFF));
  Color get textPrimary => _parseColor(tokens['textPrimary'], isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A));
  Color get textSecondary => _parseColor(tokens['textSecondary'], isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569));
  double get glassBlur => _parseDouble(tokens['glassBlur'], 18.0);
  double get bubbleRadius => _parseDouble(tokens['bubbleRadius'], 18.0);
  double get fontScale => _parseDouble(tokens['fontScale'], 1.0);

  ThemeData toThemeData() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      primary: accent,
      secondary: accentSecondary,
      surface: bgSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgPrimary,
      cardColor: bgSurface,
      dividerColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: (isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
    );
  }

  factory ThemePack.fromJson(Map<String, dynamic> json) {
    return ThemePack(
      id: (json['id'] ?? 'theme_${DateTime.now().millisecondsSinceEpoch}').toString(),
      name: (json['name'] ?? '自定义主题').toString(),
      base: (json['base'] == 'light') ? 'light' : 'dark',
      author: json['author']?.toString(),
      description: json['description']?.toString(),
      isBuiltin: json['isBuiltin'] == true,
      tokens: json['tokens'] is Map ? Map<String, dynamic>.from(json['tokens'] as Map) : const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'base': base,
        if (author != null) 'author': author,
        if (description != null) 'description': description,
        'isBuiltin': isBuiltin,
        'tokens': tokens,
      };
}

const ThemePack kBuiltinDarkTheme = ThemePack(
  id: 'luna-midnight-glass',
  name: '月影星璃 (深色毛玻璃)',
  base: 'dark',
  author: AppBrand.officialCreator,
  description: 'MaoBox/星野灵感深靛暗夜 + 霓虹紫罗兰毛玻璃沉浸主题',
  isBuiltin: true,
  tokens: {
    'bgPrimary': '#0B0D17',
    'bgSurface': '#151929',
    'accent': '#A78BFA',
    'accentSecondary': '#38BDF8',
    'bubbleUser': '#CC6D28D9',
    'bubbleChar': '#BD131726',
    'textPrimary': '#F8FAFC',
    'textSecondary': '#94A3B8',
    'glassBlur': 18.0,
    'bubbleRadius': 20.0,
    'fontScale': 1.0,
  },
);

const ThemePack kBuiltinLightTheme = ThemePack(
  id: 'luna-aurora-light',
  name: '晨雾瓷白 (浅色玻璃)',
  base: 'light',
  author: AppBrand.officialCreator,
  description: '柔和通透的浅色毛玻璃阅读主题，适合日间长剧情体验',
  isBuiltin: true,
  tokens: {
    'bgPrimary': '#F4F6FB',
    'bgSurface': '#FFFFFF',
    'accent': '#7C3AED',
    'accentSecondary': '#0284C7',
    'bubbleUser': '#E67C3AED',
    'bubbleChar': '#EBFFFFFF',
    'textPrimary': '#0F172A',
    'textSecondary': '#475569',
    'glassBlur': 16.0,
    'bubbleRadius': 20.0,
    'fontScale': 1.0,
  },
);

const ThemePack kBuiltinCrimsonTheme = ThemePack(
  id: 'luna-crimson-velvet',
  name: '绯月丝绒 (哥特暗红)',
  base: 'dark',
  author: AppBrand.officialCreator,
  description: '深酒红与玫瑰金点缀的暗黑浪漫哥特主题',
  isBuiltin: true,
  tokens: {
    'bgPrimary': '#12080E',
    'bgSurface': '#1E0F18',
    'accent': '#FB7185',
    'accentSecondary': '#F59E0B',
    'bubbleUser': '#CCBE123C',
    'bubbleChar': '#C41A0D14',
    'textPrimary': '#FFF1F2',
    'textSecondary': '#FDA4AF',
    'glassBlur': 20.0,
    'bubbleRadius': 18.0,
    'fontScale': 1.0,
  },
);

const List<ThemePack> kBuiltinThemes = [
  kBuiltinDarkTheme,
  kBuiltinLightTheme,
  kBuiltinCrimsonTheme,
];

Color _parseColor(Object? raw, Color fallback) {
  if (raw is int) return Color(raw);
  if (raw is String) {
    final cleaned = raw.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
  }
  return fallback;
}

double _parseDouble(Object? raw, double fallback) {
  if (raw is num) return raw.toDouble();
  if (raw is String) return double.tryParse(raw) ?? fallback;
  return fallback;
}
