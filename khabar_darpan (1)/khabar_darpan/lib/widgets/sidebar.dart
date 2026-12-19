import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/news_repository.dart';
import 'async_view.dart';
import 'cards.dart';
import 'common.dart';
import '../core/i18n.dart';

/// "Latest" + "Most read" column. The home page passes lists it already has;
/// other pages leave them null and the sidebar fetches its own.
class NewsSidebar extends StatelessWidget {
  const NewsSidebar({super.key, this.excludeSlug, this.latest, this.trending});

  final String? excludeSlug;
  final List<Article>? latest;
  final List<Article>? trending;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tr('लेटेस्ट न्यूज़', 'Latest news')),
        _list(latest, () => repo.latest(size: 7), (items) => Column(children: [
              for (final a in _without(items).take(6))
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ArticleCard(a, style: CardStyle.horizontal),
                ),
            ])),
        const SizedBox(height: 20),
        SectionHeader(tr('सबसे ज़्यादा पढ़ी गईं', 'Most read')),
        _list(trending, () => repo.trending(size: 6), (items) {
          final list = _without(items).take(5).toList();
          return Column(children: [
            for (var i = 0; i < list.length; i++)
              ArticleCard(list[i], style: CardStyle.numbered, number: i + 1),
          ]);
        }),
        const SizedBox(height: 28),
        const AdSlot(),
      ],
    );
  }

  Iterable<Article> _without(List<Article> items) =>
      items.where((a) => a.slug != excludeSlug);

  Widget _list(List<Article>? preloaded, Future<List<Article>> Function() load,
      Widget Function(List<Article>) build) {
    if (preloaded != null) return build(preloaded);
    return AsyncView<List<Article>>(
      load: load,
      minHeight: 160,
      builder: (context, items) => build(items),
    );
  }
}
