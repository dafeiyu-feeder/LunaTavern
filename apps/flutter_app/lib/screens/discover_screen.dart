import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../plugins/plugins.dart';
import '../state/app_state.dart';
import '../theme/glass_widgets.dart';
import '../theme/luna_theme.dart';

/// Flagship MaoBox / Xingye Discover screen with:
/// - Default 星野风双列瀑布流 (`MasonryGridView.count`)
/// - 1-tap toggle to 猫箱风全屏上下滑刷角色 (`PageView.builder(vertical)`) with inline quick-chat input
/// - Category filter chips, search toggle, quick "+ 导入V2卡" shortcut, and plugin `discoverCard` slots.
class DiscoverScreen extends StatefulWidget {
  final void Function(String characterId, {String? initialMessage}) onOpenCharacterChat;
  final VoidCallback? onJumpToCreate;

  const DiscoverScreen({
    super.key,
    required this.onOpenCharacterChat,
    this.onJumpToCreate,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _maoboxPageController = PageController();
  bool _searchVisible = false;
  bool _importingCard = false;

  @override
  void dispose() {
    _searchController.dispose();
    _maoboxPageController.dispose();
    super.dispose();
  }

  Future<void> _importV2Card() async {
    if (_importingCard) return;
    setState(() => _importingCard = true);
    final state = context.read<AppState>();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final ext = (file.extension ?? '').toLowerCase();
      Uint8List? bytes = file.bytes;
      if (bytes == null && file.path != null) {
        bytes = await File(file.path!).readAsBytes();
      }
      if (bytes == null) {
        throw Exception('无法读取所选文件内容');
      }

      LunaCharacter imported;
      if (ext == 'png') {
        imported = await state.importCharacterPngBytes(bytes);
      } else {
        final raw = utf8.decode(bytes);
        imported = await state.importCharacterJson(raw);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已导入角色卡「${imported.name}」'),
          action: SnackBarAction(
            label: '开始对话',
            onPressed: () => widget.onOpenCharacterChat(imported.id),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入角色卡失败：$e')),
      );
    } finally {
      if (mounted) setState(() => _importingCard = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pack = state.activeTheme;
    final isMaobox = state.discoverViewMode == 'maobox';
    final chars = state.filteredCharacters;
    final discoverSlots = state.getSlots(PluginSlotName.discoverCard);

    if (isMaobox) {
      return _buildMaoboxFeed(context, state, pack, chars);
    }
    return _buildXingyeMasonry(context, state, pack, chars, discoverSlots);
  }

  // =========================================================================
  // Mode 1: 星野风双列瀑布流 (Xingye Masonry Feed)
  // =========================================================================

  Widget _buildXingyeMasonry(
    BuildContext context,
    AppState state,
    ThemePack pack,
    List<LunaCharacter> chars,
    List<PluginSlotRegistration> discoverSlots,
  ) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(gradient: LunaTheme.backgroundAmbientGradient(pack)),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // Floating Header + Search + Category Chips
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      // Brand Title
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LunaTheme.accentGradient(pack),
                          boxShadow: [
                            BoxShadow(
                              color: pack.accent.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/branding/icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.nightlight_round,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'LunaTavern',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                            color: pack.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Dual View Switcher Pill
                      _ViewModeTogglePill(
                        isMaobox: false,
                        themePack: pack,
                        onSwitch: (mode) {
                          HapticFeedback.selectionClick();
                          state.setDiscoverViewMode(mode);
                        },
                      ),
                      const SizedBox(width: 8),
                      // Search Toggle
                      _HeaderCircleButton(
                        icon: _searchVisible ? Icons.close_rounded : Icons.search_rounded,
                        themePack: pack,
                        tooltip: '搜索角色',
                        onTap: () {
                          setState(() {
                            _searchVisible = !_searchVisible;
                            if (!_searchVisible) {
                              _searchController.clear();
                              state.setDiscoverQuery('');
                            }
                          });
                        },
                      ),
                    ],
                  ),

                  // Expandable Search Bar
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 220),
                    crossFadeState:
                        _searchVisible ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextField(
                        controller: _searchController,
                        onChanged: state.setDiscoverQuery,
                        decoration: InputDecoration(
                          hintText: '搜索角色名、标签、世界观设定...',
                          prefixIcon: Icon(Icons.search_rounded, color: pack.textSecondary, size: 20),
                          suffixIcon: state.discoverQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    state.setDiscoverQuery('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Category Filter Chips + "+ 导入V2卡" Shortcut
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        ...state.allCategories.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CategoryPill(
                              label: cat,
                              selected: state.discoverCategory == cat,
                              themePack: pack,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setDiscoverCategory(cat);
                              },
                            ),
                          ),
                        ),
                        // Quick Import V2 Card Chip
                        CategoryPill(
                          label: _importingCard ? '导入中...' : '+ 导入V2卡',
                          icon: Icons.file_upload_outlined,
                          selected: false,
                          themePack: pack,
                          onTap: _importV2Card,
                        ),
                      ],
                    ),
                  ),

                  // Plugin `discoverCard` slots (if any plugin contributes cards)
                  if (discoverSlots.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...discoverSlots.map(
                      (slot) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          themePack: pack,
                          blur: 14,
                          borderRadius: BorderRadius.circular(18),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          onTap: () {
                            state.pluginManager.events.emit('plugin.slot.invoked', {
                              'slotId': slot.id,
                              'pluginId': slot.pluginId,
                              'actionId': slot.actionId,
                              'payload': slot.payload,
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('已打开插件模块：${slot.title}')),
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(11),
                                  gradient: LunaTheme.accentGradient(pack),
                                ),
                                child: Icon(
                                  resolvePluginSlotIcon(slot.icon, fallback: Icons.explore_rounded),
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      slot.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: pack.textPrimary,
                                      ),
                                    ),
                                    if (slot.description != null && slot.description!.isNotEmpty)
                                      Text(
                                        slot.description!,
                                        style: TextStyle(fontSize: 12, color: pack.textSecondary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, color: pack.textSecondary),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Empty State or Staggered Masonry Grid
          if (chars.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_outlined, size: 46, color: pack.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        '当前筛选下没有匹配的角色',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: pack.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '试试切换分类，或导入一张 SillyTavern V2 角色卡',
                        style: TextStyle(fontSize: 12.5, color: pack.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              _searchController.clear();
                              state.setDiscoverCategory('全部');
                              state.setDiscoverQuery('');
                            },
                            child: const Text('重置筛选'),
                          ),
                          FilledButton.icon(
                            onPressed: widget.onJumpToCreate ?? _importV2Card,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('去创建角色'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(14, 4, 14, bottomPadding + 104),
              sliver: SliverMasonryGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childCount: chars.length,
                itemBuilder: (context, index) {
                  final char = chars[index];
                  // Staggered Xingye aspect ratios so columns feel organic and fluid
                  const aspectRatios = [0.62, 0.72, 0.68, 0.60, 0.74, 0.65];
                  final aspect = aspectRatios[index % aspectRatios.length];
                  return _XingyeCharacterCard(
                    character: char,
                    aspectRatio: aspect,
                    themePack: pack,
                    onTap: () => widget.onOpenCharacterChat(char.id),
                    onLongPress: () => _showCharacterCardMenu(context, state, char, pack),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // =========================================================================
  // Mode 2: 猫箱风全屏上下滑刷角色 (MaoBox Vertical Full-Screen Feed)
  // =========================================================================

  Widget _buildMaoboxFeed(
    BuildContext context,
    AppState state,
    ThemePack pack,
    List<LunaCharacter> chars,
  ) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (chars.isEmpty)
          Container(
            decoration: BoxDecoration(gradient: LunaTheme.backgroundAmbientGradient(pack)),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('当前分类下暂无角色', style: TextStyle(color: pack.textPrimary, fontSize: 16)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      state.setDiscoverCategory('全部');
                      state.setDiscoverQuery('');
                    },
                    child: const Text('查看全部角色'),
                  ),
                ],
              ),
            ),
          )
        else
          PageView.builder(
            controller: _maoboxPageController,
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            itemCount: chars.length,
            itemBuilder: (context, index) {
              final char = chars[index];
              return _MaoboxFullScreenCard(
                key: ValueKey('maobox_${char.id}'),
                character: char,
                themePack: pack,
                userName: state.activePersona.name,
                onOpenChat: ({String? initialMessage}) =>
                    widget.onOpenCharacterChat(char.id, initialMessage: initialMessage),
                onTogglePin: () {
                  HapticFeedback.lightImpact();
                  state.togglePinCharacter(char.id);
                },
              );
            },
          ),

        // Floating Translucent Header Overlay on top of Full-Screen Portrait
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.62),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '沉浸漫游',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.5,
                          fontWeight: FontWeight.w800,
                          shadows: [Shadow(color: Color(0xAA000000), blurRadius: 8)],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ViewModeTogglePill(
                      isMaobox: true,
                      themePack: pack,
                      forceDarkSurface: true,
                      onSwitch: (mode) {
                        HapticFeedback.selectionClick();
                        state.setDiscoverViewMode(mode);
                      },
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.file_upload_outlined,
                      size: 36,
                      iconSize: 18,
                      tooltip: '导入 V2 角色卡',
                      onPressed: _importV2Card,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: state.allCategories.map((cat) {
                      final sel = state.discoverCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            state.setDiscoverCategory(cat);
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  gradient: sel ? LunaTheme.accentGradient(pack) : null,
                                  color: sel ? null : Colors.black.withValues(alpha: 0.36),
                                  border: Border.all(
                                    color: sel
                                        ? Colors.white.withValues(alpha: 0.4)
                                        : Colors.white.withValues(alpha: 0.16),
                                  ),
                                ),
                                child: Text(
                                  cat,
                                  style: TextStyle(
                                    fontSize: 12.2,
                                    color: Colors.white.withValues(alpha: sel ? 1.0 : 0.85),
                                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showCharacterCardMenu(
    BuildContext context,
    AppState state,
    LunaCharacter char,
    ThemePack pack,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: pack.bgSurface.withValues(alpha: 0.94),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: pack.textSecondary.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.chat_bubble_outline_rounded, color: pack.accent),
                    title: Text('进入与 ${char.name} 的对话'),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onOpenCharacterChat(char.id);
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      char.pinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
                      color: pack.accentSecondary,
                    ),
                    title: Text(char.pinned ? '取消置顶' : '置顶该角色'),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await state.togglePinCharacter(char.id);
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.add_comment_outlined, color: pack.textPrimary),
                    title: const Text('开启全新篇章'),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await state.createNewSession(char.id);
                      widget.onOpenCharacterChat(char.id);
                    },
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

class _XingyeCharacterCard extends StatelessWidget {
  final LunaCharacter character;
  final double aspectRatio;
  final ThemePack themePack;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _XingyeCharacterCard({
    required this.character,
    required this.aspectRatio,
    required this.themePack,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final charAccent =
        LunaTheme.parseHexColor(character.extensions['luna_theme_accent']) ?? themePack.accent;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: themePack.isDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : Colors.black.withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: themePack.isDark ? 0.34 : 0.14),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed vertical portrait
                PortraitImage(
                  source: character.displayCover,
                  fallbackLabel: character.name,
                  heroTag: 'char_portrait_${character.id}',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.22),
                  accentColor: charAccent,
                ),

                // Bottom dark cinematic gradient overlay
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.42, 0.72, 1.0],
                      colors: [
                        Color(0x22000000),
                        Color(0x00000000),
                        Color(0xAA0A0D18),
                        Color(0xF0080A14),
                      ],
                    ),
                  ),
                ),

                // Top badges (Category & Pin)
                Positioned(
                  top: 9,
                  left: 9,
                  right: 9,
                  child: Row(
                    children: [
                      if (character.category != null && character.category!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.44),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: charAccent.withValues(alpha: 0.55)),
                              ),
                              child: Text(
                                character.category!,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (character.pinned)
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: charAccent.withValues(alpha: 0.85),
                            boxShadow: [
                              BoxShadow(
                                color: charAccent.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.push_pin_rounded, size: 12, color: Colors.white),
                        ),
                    ],
                  ),
                ),

                // Bottom Character Metadata
                Positioned(
                  left: 11,
                  right: 11,
                  bottom: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              character.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          if (character.extensions['luna_has_status_bar'] == true)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: charAccent.withValues(alpha: 0.26),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: charAccent.withValues(alpha: 0.6)),
                              ),
                              child: const Text(
                                'HUD',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (character.tagline != null && character.tagline!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          character.tagline!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 11.4,
                            height: 1.35,
                          ),
                        ),
                      ],
                      if (character.tags.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: character.tags.take(2).map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#$tag',
                                style: TextStyle(
                                  fontSize: 9.8,
                                  color: Colors.white.withValues(alpha: 0.86),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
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

class _MaoboxFullScreenCard extends StatefulWidget {
  final LunaCharacter character;
  final ThemePack themePack;
  final String userName;
  final void Function({String? initialMessage}) onOpenChat;
  final VoidCallback onTogglePin;

  const _MaoboxFullScreenCard({
    super.key,
    required this.character,
    required this.themePack,
    required this.userName,
    required this.onOpenChat,
    required this.onTogglePin,
  });

  @override
  State<_MaoboxFullScreenCard> createState() => _MaoboxFullScreenCardState();
}

class _MaoboxFullScreenCardState extends State<_MaoboxFullScreenCard> {
  final TextEditingController _quickInputCtrl = TextEditingController();
  bool _showBio = false;

  @override
  void dispose() {
    _quickInputCtrl.dispose();
    super.dispose();
  }

  String _greetingPreview() {
    final raw = widget.character.firstMes
        .replaceAll('{{user}}', widget.userName)
        .replaceAll('{{char}}', widget.character.name)
        .replaceAll(RegExp(r'```[\s\S]*?```'), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (raw.isEmpty) {
      return widget.character.tagline ?? '轻触进入与 ${widget.character.name} 的故事篇章…';
    }
    return raw.length > 130 ? '${raw.substring(0, 130)}…' : raw;
  }

  void _sendQuickChat() {
    final text = _quickInputCtrl.text.trim();
    if (text.isEmpty) {
      widget.onOpenChat();
      return;
    }
    _quickInputCtrl.clear();
    FocusScope.of(context).unfocus();
    widget.onOpenChat(initialMessage: text);
  }

  @override
  Widget build(BuildContext context) {
    final char = widget.character;
    final pack = widget.themePack;
    final charAccent =
        LunaTheme.parseHexColor(char.extensions['luna_theme_accent']) ?? pack.accent;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-Screen Portrait
        GestureDetector(
          onTap: () => widget.onOpenChat(),
          child: PortraitImage(
            source: char.displayCover,
            fallbackLabel: char.name,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.22),
            accentColor: charAccent,
          ),
        ),

        // Cinematic Scrim
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.36, 0.65, 1.0],
                colors: [
                  Color(0x55000000),
                  Color(0x00000000),
                  Color(0xAA080A14),
                  Color(0xF5060811),
                ],
              ),
            ),
          ),
        ),

        // Right-side MaoBox Action Rail
        Positioned(
          right: 14,
          bottom: bottomPadding + 230,
          child: Column(
            children: [
              GlassIconButton(
                icon: char.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                active: char.pinned,
                activeColor: charAccent,
                tooltip: char.pinned ? '已置顶' : '置顶角色',
                onPressed: widget.onTogglePin,
              ),
              const SizedBox(height: 12),
              GlassIconButton(
                icon: _showBio ? Icons.close_fullscreen_rounded : Icons.auto_stories_outlined,
                active: _showBio,
                activeColor: charAccent,
                tooltip: '角色简介',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _showBio = !_showBio);
                },
              ),
              const SizedBox(height: 12),
              GlassIconButton(
                icon: Icons.chat_bubble_rounded,
                active: true,
                activeColor: charAccent,
                tooltip: '进入沉浸对话',
                onPressed: () => widget.onOpenChat(),
              ),
            ],
          ),
        ),

        // Bottom Character Info + Greeting Preview Bubble + Direct Inline Quick-Chat Input
        Positioned(
          left: 16,
          right: 16,
          bottom: (keyboardInset > 0 ? keyboardInset + 14 : bottomPadding + 92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name + Category + Tags
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      char.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        shadows: [Shadow(color: Color(0xAA000000), blurRadius: 10)],
                      ),
                    ),
                  ),
                  if (char.category != null && char.category!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: charAccent.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: charAccent.withValues(alpha: 0.65)),
                      ),
                      child: Text(
                        char.category!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (char.tags.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: char.tags.take(4).map((t) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '#$t',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 10),

              // Expandable Character Bio Card OR Greeting Preview Bubble
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 240),
                crossFadeState: _showBio ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: GestureDetector(
                  onTap: () => widget.onOpenChat(),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.48),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.format_quote_rounded, size: 15, color: charAccent),
                                const SizedBox(width: 5),
                                Text(
                                  '开场白预览 · 轻触进入故事',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: charAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _greetingPreview(),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.2,
                                height: 1.5,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                secondChild: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 168),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: charAccent.withValues(alpha: 0.45)),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '角色档案',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: charAccent,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              char.description.isNotEmpty
                                  ? char.description
                                  : (char.tagline ?? '暂无详细介绍'),
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Direct Inline Quick-Chat Input Bar (opens ChatScreen & sends immediately!)
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 4, 5, 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.56),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _quickInputCtrl,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendQuickChat(),
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            decoration: InputDecoration(
                              isDense: true,
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              hintText: '直接发一句开启与 ${char.name} 的故事…',
                              hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha: 0.55),
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _sendQuickChat,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [charAccent, pack.accentSecondary],
                              ),
                            ),
                            child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ViewModeTogglePill extends StatelessWidget {
  final bool isMaobox;
  final ThemePack themePack;
  final bool forceDarkSurface;
  final ValueChanged<String> onSwitch;

  const _ViewModeTogglePill({
    required this.isMaobox,
    required this.themePack,
    this.forceDarkSurface = false,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    final bg = forceDarkSurface
        ? Colors.black.withValues(alpha: 0.42)
        : (themePack.isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06));
    final border = forceDarkSurface
        ? Colors.white.withValues(alpha: 0.18)
        : LunaTheme.glassBorderColor(themePack);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeSegment(
                icon: Icons.grid_view_rounded,
                label: '瀑布流',
                selected: !isMaobox,
                themePack: themePack,
                forceLightText: forceDarkSurface,
                onTap: () => onSwitch('xingye'),
              ),
              _ModeSegment(
                icon: Icons.amp_stories_rounded,
                label: '沉浸刷',
                selected: isMaobox,
                themePack: themePack,
                forceLightText: forceDarkSurface,
                onTap: () => onSwitch('maobox'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSegment extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final ThemePack themePack;
  final bool forceLightText;
  final VoidCallback onTap;

  const _ModeSegment({
    required this.icon,
    required this.label,
    required this.selected,
    required this.themePack,
    required this.forceLightText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = selected
        ? Colors.white
        : (forceLightText ? Colors.white.withValues(alpha: 0.78) : themePack.textSecondary);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: selected ? LunaTheme.accentGradient(themePack) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.5, color: textColor),
            const SizedBox(width: 3.5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.2,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final ThemePack themePack;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderCircleButton({
    required this.icon,
    required this.themePack,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: themePack.isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
            border: Border.all(color: LunaTheme.glassBorderColor(themePack)),
          ),
          child: Icon(icon, size: 19, color: themePack.textPrimary),
        ),
      ),
    );
  }
}
