import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';

// Budget lines instead of shrinking the reader's chosen text size.
int openingLines(BuildContext context) {
  final media = MediaQuery.of(context);
  final height =
      (media.size.height - media.padding.vertical) *
      16 /
      media.textScaler.scale(16);
  if (height < 530) return 2;
  if (height < 685) return 3;
  return 4;
}

/// A compact cover blurb, separate from the actual chat history.
class StoryIntro extends StatelessWidget {
  const StoryIntro({super.key, required this.character, required this.onOpen});

  final LunaCharacter character;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final blurb =
        [
              character.publicIntro,
              character.tagline ?? '',
              character.description,
              character.scenario,
            ]
            .map((text) => text.trim())
            .firstWhere((text) => text.isNotEmpty, orElse: () => '')
            .split('\n')
            .first;
    if (blurb.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: const Color(0xdc0c0e14),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 10, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(
                              Icons.article_rounded,
                              size: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        TextSpan(text: '介绍：$blurb'),
                      ],
                    ),
                    maxLines: openingLines(context) - 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 14.5,
                      fontWeight: FontWeight.normal,
                      height: 1.55,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.open_in_full_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StoryAction extends StatelessWidget {
  const StoryAction({
    super.key,
    required this.icon,
    required this.label,
    this.width = 48,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final double width;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? Colors.white54 : Colors.white;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: width,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(fontSize: 11.5, color: color, height: 1.2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StoryIdentity extends StatelessWidget {
  const StoryIdentity({
    super.key,
    required this.character,
    required this.onOpen,
  });
  final LunaCharacter character;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final details = character.tags.take(2).join(' · ');
    final subtitle = details.isNotEmpty
        ? details
        : character.category ?? character.creator;
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    character.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: Colors.white,
                ),
              ],
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xffe3e6ed),
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
