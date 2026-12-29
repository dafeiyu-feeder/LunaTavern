import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/theme_pack.dart';
import '../state/app_state.dart';
import '../theme/luna_theme.dart';
import 'chat_screen.dart';
import 'create_studio_screen.dart';
import 'discover_screen.dart';
import 'messages_screen.dart';
import 'profile_center_screen.dart';

/// Main 4-tab floating frosted-glass navigation shell (`发现`, `消息`, `创建`, `我的`).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  Future<void> _openCharacterChat(
    String characterId, {
    String? sessionId,
    String? initialMessage,
  }) async {
    final result = await Navigator.of(context).push<String>(
      PageRouteBuilder<String>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => ChatScreen(
          characterId: characterId,
          sessionId: sessionId,
          initialMessage: initialMessage,
        ),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );

    if (result == 'open_profile' && mounted) {
      setState(() => _currentIndex = 3);
    }
  }

  void _switchTab(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pack = state.activeTheme;
    final isMaoboxDiscover = _currentIndex == 0 && state.discoverViewMode == 'maobox';
    final sessionCount = state.sessions.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isMaoboxDiscover
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
            )
          : LunaTheme.systemOverlayStyle(pack),
      child: Scaffold(
        extendBody: true,
        resizeToAvoidBottomInset: false,
        backgroundColor: pack.bgPrimary,
        body: IndexedStack(
          index: _currentIndex,
          children: [
            DiscoverScreen(
              onOpenCharacterChat: (id, {initialMessage}) =>
                  _openCharacterChat(id, initialMessage: initialMessage),
              onJumpToCreate: () => _switchTab(2),
            ),
            MessagesScreen(
              onOpenChat: (id, {sessionId}) =>
                  _openCharacterChat(id, sessionId: sessionId),
              onJumpToDiscover: () => _switchTab(0),
            ),
            CreateStudioScreen(onOpenCharacterChat: _openCharacterChat),
            ProfileCenterScreen(onOpenCharacterChat: _openCharacterChat),
          ],
        ),
        bottomNavigationBar: _FloatingGlassNavBar(
          currentIndex: _currentIndex,
          themePack: pack,
          forceDarkGlass: isMaoboxDiscover,
          messageCount: sessionCount,
          onSelect: _switchTab,
        ),
      ),
    );
  }
}

class _FloatingGlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ThemePack themePack;
  final bool forceDarkGlass;
  final int messageCount;
  final ValueChanged<int> onSelect;

  const _FloatingGlassNavBar({
    required this.currentIndex,
    required this.themePack,
    required this.forceDarkGlass,
    required this.messageCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final darkGlass = forceDarkGlass || themePack.isDark;
    final fillColor = darkGlass
        ? const Color(0xBD101322)
        : Colors.white.withValues(alpha: 0.86);
    final borderColor = darkGlass
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.black.withValues(alpha: 0.08);

    const items = [
      (Icons.explore_outlined, Icons.explore_rounded, '发现'),
      (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, '消息'),
      (Icons.auto_awesome_outlined, Icons.auto_awesome_rounded, '创建'),
      (Icons.person_outline_rounded, Icons.person_rounded, '我的'),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, bottomPadding + 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: themePack.glassBlur.clamp(12.0, 24.0),
            sigmaY: themePack.glassBlur.clamp(12.0, 24.0),
          ),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: darkGlass ? 0.36 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (i) {
                final (iconOff, iconOn, label) = items[i];
                final selected = i == currentIndex;
                final inactiveColor = darkGlass
                    ? Colors.white.withValues(alpha: 0.56)
                    : themePack.textSecondary.withValues(alpha: 0.78);

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: selected
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  themePack.accent.withValues(alpha: 0.28),
                                  themePack.accentSecondary.withValues(alpha: 0.18),
                                ],
                              )
                            : null,
                        border: selected
                            ? Border.all(color: themePack.accent.withValues(alpha: 0.45))
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                selected ? iconOn : iconOff,
                                size: 22,
                                color: selected
                                    ? (darkGlass ? Colors.white : themePack.accent)
                                    : inactiveColor,
                              ),
                              if (i == 1 && messageCount > 0)
                                Positioned(
                                  right: -8,
                                  top: -4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: themePack.accent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      messageCount > 99 ? '99+' : '$messageCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 10.8,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? (darkGlass ? Colors.white : themePack.accent)
                                  : inactiveColor,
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
    );
  }
}
