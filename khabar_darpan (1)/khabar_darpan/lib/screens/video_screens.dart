import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import '../widgets/async_view.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/sidebar.dart';
import '../widgets/youtube_player.dart';
import 'not_found_screen.dart';
import '../core/i18n.dart';

/// Video grid (GET /api/v1/videos).
class VideoListScreen extends StatelessWidget {
  const VideoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageShell(
      activeSlug: 'videos',
      title: tr('वीडियो', 'Videos'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Breadcrumb([(tr('होम', 'Home'), '/'), (tr('वीडियो', 'Videos'), null)]),
          const SizedBox(height: 8),
          Text(tr('वीडियो', 'Videos'),
              style: AppText.headline(Bp.narrow(context) ? 32 : 44,
                  weight: FontWeight.w800)),
          const SizedBox(height: 24),
          AsyncView<List<VideoItem>>(
            load: repo.videos,
            builder: (context, videos) => videos.isEmpty
                ? EmptyState(tr('अभी कोई वीडियो नहीं है।', 'No videos yet.'))
                : ResponsiveGrid(
                    minItemWidth: 260,
                    children: [for (final v in videos) VideoCard(v)],
                  ),
          ),
        ],
      ),
    );
  }
}

/// One video (GET /api/v1/videos/{slug}). The router's "id" holds the slug.
class VideoDetailScreen extends StatelessWidget {
  const VideoDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    return PageShell(
      activeSlug: 'videos',
      child: AsyncView<VideoItem>(
        load: () => repo.video(id),
        minHeight: 480,
        notFound: const NotFoundContent(),
        builder: (context, v) => Title(
          title: tr('${v.title} | मध्य केसरी', '${v.title} | Madhya Kesari'),
          color: AppColors.brand,
          child: _VideoBody(v),
        ),
      ),
    );
  }
}

class _VideoBody extends StatefulWidget {
  const _VideoBody(this.v);
  final VideoItem v;

  @override
  State<_VideoBody> createState() => _VideoBodyState();
}

class _VideoBodyState extends State<_VideoBody> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final narrow = Bp.narrow(context);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: MainWithSidebar(
        main: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb([(tr('होम', 'Home'), '/'), (tr('वीडियो', 'Videos'), '/videos'), (tr('देखें', 'Watch'), null)]),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: !_playing
                    ? _poster(v.thumbUrl)
                    : v.youtubeId != null
                        ? YouTubeEmbed(videoId: v.youtubeId!)
                        : const _NoVideoYet(),
              ),
            ),
            const SizedBox(height: 18),
            Text(v.title,
                style: AppText.headline(narrow ? 24 : 32, weight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
                v.duration.isEmpty
                    ? hindiDate(v.date)
                    : tr('${hindiDate(v.date)}, अवधि ${v.duration}', '${hindiDate(v.date)}, duration ${v.duration}'),
                style: AppText.meta()),
            if (v.description.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(v.description, style: AppText.body(17)),
            ],
            const SizedBox(height: 40),
            SectionHeader(tr('और वीडियो', 'More videos'), moreRoute: '/videos'),
            AsyncView<List<VideoItem>>(
              load: repo.videos,
              minHeight: 160,
              builder: (context, all) => ResponsiveGrid(
                minItemWidth: 200,
                maxColumns: 3,
                children: [
                  for (final o in all.where((x) => x.slug != v.slug).take(3)) VideoCard(o),
                ],
              ),
            ),
          ],
        ),
        sidebar: const NewsSidebar(),
      ),
    );
  }

  Widget _poster(String? thumb) {
    return Stack(fit: StackFit.expand, children: [
      NetImage(thumb, aspect: null, radius: 0),
      Container(color: Colors.black38),
      Center(
        child: Material(
          color: AppColors.brand,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => setState(() => _playing = true),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 46),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// Shown when a video has no YouTube ID in the database yet.
class _NoVideoYet extends StatelessWidget {
  const _NoVideoYet();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.smart_display_outlined, color: Colors.white54, size: 48),
        const SizedBox(height: 12),
        Text(tr('इस वीडियो का YouTube लिंक अभी नहीं जोड़ा गया है।', 'This video\'s YouTube link hasn\'t been added yet.'),
            textAlign: TextAlign.center,
            style: AppText.body(15, color: Colors.white70)),
      ]),
    );
  }
}
