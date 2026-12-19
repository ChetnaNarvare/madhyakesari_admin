import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import '../widgets/async_view.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/sidebar.dart';
import '../core/i18n.dart';

/// Home page: one request (GET /api/v1/home) fills every section.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageShell(
      activeSlug: 'home',
      child: AsyncView<HomeData>(
        load: repo.home,
        minHeight: 480,
        builder: (context, data) {
          if (data.lead == null) {
            return EmptyState(tr('अभी कोई खबर प्रकाशित नहीं हुई है।', 'No news has been published yet.'));
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              _Hero(lead: data.lead!, side: data.latest.take(4).toList()),
              if (data.shorts.isNotEmpty) ...[
                const SizedBox(height: 44),
                ShortsStrip(shorts: data.shorts),
              ],
              if (data.videos.isNotEmpty) ...[
                const SizedBox(height: 44),
                VideoBand(videos: data.videos),
              ],
              const SizedBox(height: 44),
              MainWithSidebar(
                main: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, section) in data.sections.indexed) ...[
                      CategoryBlock(section: section, gridStyle: i.isOdd),
                      const SizedBox(height: 44),
                    ],
                  ],
                ),
                sidebar: NewsSidebar(latest: data.latest, trending: data.trending),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.lead, required this.side});
  final Article lead;
  final List<Article> side;

  @override
  Widget build(BuildContext context) {
    final sideList = Column(children: [
      for (final (i, a) in side.indexed) ...[
        if (i > 0) const Divider(height: 28, color: AppColors.line),
        ArticleCard(a, style: CardStyle.horizontal),
      ],
    ]);

    if (Bp.narrow(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ArticleCard(lead, style: CardStyle.lead),
          const SizedBox(height: 24),
          sideList,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: ArticleCard(lead, style: CardStyle.lead)),
        const SizedBox(width: 28),
        Expanded(flex: 2, child: sideList),
      ],
    );
  }
}

class ShortsStrip extends StatelessWidget {
  const ShortsStrip({super.key, required this.shorts});
  final List<ShortItem> shorts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tr('शॉर्ट्स', 'Shorts'), moreRoute: '/shorts'),
        SizedBox(
          height: 336,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: shorts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (c, i) =>
                SizedBox(width: 189, child: ShortCard(shorts[i])),
          ),
        ),
      ],
    );
  }
}

class VideoBand extends StatelessWidget {
  const VideoBand({super.key, required this.videos});
  final List<VideoItem> videos;

  @override
  Widget build(BuildContext context) {
    final narrow = Bp.narrow(context);
    return Container(
      padding: EdgeInsets.all(narrow ? 16 : 28),
      decoration: BoxDecoration(
        color: AppColors.maroon,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(tr('वीडियो', 'Videos'), moreRoute: '/videos', dark: true),
          SizedBox(
            height: 262,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: videos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 18),
              itemBuilder: (c, i) =>
                  SizedBox(width: 290, child: VideoCard(videos[i], dark: true)),
            ),
          ),
        ],
      ),
    );
  }
}

/// One home-page section. Alternates between a "lead + list" layout and a
/// 4-up grid so the page doesn't read as one repeated block.
class CategoryBlock extends StatelessWidget {
  const CategoryBlock({super.key, required this.section, this.gridStyle = false});
  final HomeSection section;
  final bool gridStyle;

  @override
  Widget build(BuildContext context) {
    final items = section.articles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(repo.categoryLabel(section.categorySlug, section.categoryName),
            moreRoute: '/category/${section.categorySlug}'),
        if (gridStyle)
          ResponsiveGrid(
            minItemWidth: 190,
            children: [
              for (final a in items.take(4)) ArticleCard(a, showCategory: false),
            ],
          )
        else
          LayoutBuilder(builder: (context, cons) {
            final lead = ArticleCard(items.first, showCategory: false, large: true);
            final rest = Column(children: [
              for (final (i, a) in items.skip(1).take(4).indexed) ...[
                if (i > 0) const SizedBox(height: 16),
                ArticleCard(a, style: CardStyle.horizontal),
              ],
            ]);
            if (cons.maxWidth < 640) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [lead, const SizedBox(height: 20), rest],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: lead),
                const SizedBox(width: 24),
                Expanded(child: rest),
              ],
            );
          }),
      ],
    );
  }
}
