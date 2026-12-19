import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import '../widgets/async_view.dart';
import '../widgets/common.dart';
import '../widgets/youtube_player.dart';
import '../core/i18n.dart';

/// Full-screen vertical feed (GET /api/v1/shorts). Swipe/drag, mouse wheel,
/// arrow keys or the up/down buttons move between stories. Esc closes.
/// Over a playing YouTube Short, swipes go to YouTube, so use the buttons.
/// initialId is the short's id, so /shorts/3 opens on that card.
class ShortsScreen extends StatelessWidget {
  const ShortsScreen({super.key, this.initialId});
  final String? initialId;

  @override
  Widget build(BuildContext context) {
    return Title(
      title: tr('शॉर्ट्स | मध्य केसरी', 'Shorts | Madhya Kesari'),
      color: AppColors.brand,
      child: Scaffold(
        backgroundColor: AppColors.maroon,
        body: SafeArea(
          child: Stack(children: [
            Positioned.fill(
              child: AsyncView<List<ShortItem>>(
                load: repo.shorts,
                dark: true,
                builder: (context, shorts) => shorts.isEmpty
                    ? Center(
                        child: Text(tr('अभी कोई शॉर्ट नहीं है।', 'No shorts yet.'),
                            style: AppText.body(16, color: Colors.white70)))
                    : _ShortsFeed(shorts: shorts, initialId: initialId),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: IconButton(
                tooltip: tr('बंद करें', 'Close'),
                style: IconButton.styleFrom(backgroundColor: Colors.white24),
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => _closeShorts(context),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

void _closeShorts(BuildContext context) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
  } else {
    nav.pushNamedAndRemoveUntil('/', (_) => false);
  }
}

class _ShortsFeed extends StatefulWidget {
  const _ShortsFeed({required this.shorts, this.initialId});
  final List<ShortItem> shorts;
  final String? initialId;

  @override
  State<_ShortsFeed> createState() => _ShortsFeedState();
}

class _ShortsFeedState extends State<_ShortsFeed> {
  List<ShortItem> get _shorts => widget.shorts;
  final Set<int> _liked = {};
  late final PageController _pc;
  late int _index;

  @override
  void initState() {
    super.initState();
    final i = _shorts.indexWhere((s) => s.id.toString() == widget.initialId);
    _index = i < 0 ? 0 : i;
    _pc = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final n = (_index + delta).clamp(0, _shorts.length - 1).toInt();
    _pc.animateToPage(n,
        duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final wide = !Bp.narrow(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _go(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.escape): () => _closeShorts(context),
      },
      child: Focus(
        autofocus: true,
        child: Stack(children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: PageView.builder(
                controller: _pc,
                scrollDirection: Axis.vertical,
                itemCount: _shorts.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (c, i) {
                  final a = _shorts[i];
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: wide ? 16 : 0),
                    child: _ShortPage(
                      a: a,
                      active: i == _index, // only the visible Short plays
                      rounded: wide,
                      showNav: !wide, // phones get up/down buttons under the video
                      onPrev: i > 0 ? () => _go(-1) : null,
                      onNext: i < _shorts.length - 1 ? () => _go(1) : null,
                      liked: _liked.contains(a.id),
                      onLike: () => setState(() =>
                          _liked.contains(a.id) ? _liked.remove(a.id) : _liked.add(a.id)),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: 20,
            child: Text('${_index + 1} / ${_shorts.length}',
                style: AppText.label(color: Colors.white70)),
          ),
          if (wide)
            Positioned(
              right: 24,
              top: 0,
              bottom: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _navBtn(Icons.keyboard_arrow_up, tr('पिछली', 'Previous'),
                      _index > 0 ? () => _go(-1) : null),
                  const SizedBox(height: 12),
                  _navBtn(Icons.keyboard_arrow_down, tr('अगली', 'Next'),
                      _index < _shorts.length - 1 ? () => _go(1) : null),
                ],
              ),
            ),
        ]),
      ),
    );
  }

  Widget _navBtn(IconData icon, String tip, VoidCallback? onTap) => IconButton(
        tooltip: tip,
        iconSize: 30,
        style: IconButton.styleFrom(
          backgroundColor: Colors.white24,
          disabledBackgroundColor: Colors.white10,
        ),
        icon: Icon(icon, color: onTap == null ? Colors.white30 : Colors.white),
        onPressed: onTap,
      );
}

/// One card in the feed. A YouTube Short plays the video; anything else shows
/// a picture with the headline on top.
class _ShortPage extends StatelessWidget {
  const _ShortPage({
    required this.a,
    required this.active,
    required this.rounded,
    required this.showNav,
    required this.onPrev,
    required this.onNext,
    required this.liked,
    required this.onLike,
  });
  final ShortItem a;
  final bool active;
  final bool rounded;
  final bool showNav;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final bool liked;
  final VoidCallback onLike;

  void _share(BuildContext context) {
    final path = a.articleSlug != null ? '/article/${a.articleSlug}' : '/shorts/${a.id}';
    Clipboard.setData(ClipboardData(text: '${Uri.base.origin}$path'));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(tr('लिंक कॉपी हो गया', 'Link copied'))));
  }

  @override
  Widget build(BuildContext context) {
    return a.youtubeId != null ? _video(context) : _card(context);
  }

  /// YouTube Short. Nothing clickable sits on top of the video, because
  /// clicks over an embedded YouTube player go to YouTube, not to the app.
  /// So the title and buttons live in a bar underneath it.
  Widget _video(BuildContext context) {
    IconButton btn(IconData icon, String tip, VoidCallback? onTap, {Color color = Colors.white}) =>
        IconButton(
          tooltip: tip,
          onPressed: onTap,
          icon: Icon(icon, color: onTap == null ? Colors.white30 : color),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(rounded ? 16 : 0),
      child: ColoredBox(
        color: Colors.black,
        child: Column(children: [
          const SizedBox(height: 56), // room for the close button and counter
          Expanded(
            child: active
                ? YouTubeEmbed(videoId: a.youtubeId!)
                : Stack(fit: StackFit.expand, children: [
                    NetImage(a.imageUrl, aspect: null, radius: 0),
                    const Center(
                        child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 64)),
                  ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(a.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.headline(17, color: Colors.white)),
                    if (a.articleSlug != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.white70, padding: EdgeInsets.zero),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/article/${a.articleSlug}'),
                        icon: const Icon(Icons.article_outlined, size: 16),
                        label: Text(tr('पूरी खबर पढ़ें', 'Read full story'),
                            style: AppText.label(color: Colors.white70)),
                      ),
                  ],
                ),
              ),
              btn(liked ? Icons.favorite : Icons.favorite_border,
                  liked ? tr('पसंद किया', 'Liked') : tr('पसंद करें', 'Like'), onLike,
                  color: liked ? const Color(0xFFFF4D67) : Colors.white),
              btn(Icons.share_outlined, tr('शेयर करें', 'Share'), () => _share(context)),
              if (showNav) ...[
                btn(Icons.keyboard_arrow_up, tr('पिछली', 'Previous'), onPrev),
                btn(Icons.keyboard_arrow_down, tr('अगली', 'Next'), onNext),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  /// Picture + headline card (a short with no YouTube video).
  Widget _card(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(rounded ? 16 : 0),
      child: Stack(fit: StackFit.expand, children: [
        NetImage(a.imageUrl, aspect: null, radius: 0),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x55000000), Colors.transparent, Color(0xEE000000)],
              stops: [0, 0.35, 1],
            ),
          ),
        ),
        Positioned(
          left: 18,
          right: 76,
          bottom: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(a.title,
                  style: AppText.headline(23,
                      color: Colors.white, weight: FontWeight.w800)),
              if (a.articleSlug != null) ...[
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink),
                  onPressed: () =>
                      Navigator.pushNamed(context, '/article/${a.articleSlug}'),
                  icon: const Icon(Icons.article_outlined, size: 18),
                  label: Text(tr('पूरी खबर पढ़ें', 'Read full story'), style: AppText.label(color: AppColors.ink)),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 12,
          bottom: 34,
          child: Column(children: [
            _Action(
              icon: liked ? Icons.favorite : Icons.favorite_border,
              color: liked ? const Color(0xFFFF4D67) : Colors.white,
              label: liked ? tr('पसंद किया', 'Liked') : tr('पसंद करें', 'Like'),
              onTap: onLike,
            ),
            const SizedBox(height: 18),
            _Action(
              icon: Icons.share_outlined,
              color: Colors.white,
              label: tr('शेयर करें', 'Share'),
              onTap: () => _share(context),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      IconButton(
        tooltip: label,
        style: IconButton.styleFrom(backgroundColor: Colors.white24),
        icon: Icon(icon, color: color),
        onPressed: onTap,
      ),
      Text(label, style: AppText.meta(color: Colors.white70)),
    ]);
  }
}
