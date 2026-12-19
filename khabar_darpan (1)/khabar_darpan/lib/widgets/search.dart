import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import 'async_view.dart';
import '../core/i18n.dart';

/// Search box. Type, press Enter, results come from GET /api/v1/search.
class ArticleSearch extends SearchDelegate<void> {
  ArticleSearch() : super(searchFieldLabel: tr('खबरें खोजें', 'Search news'));

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
              tooltip: tr('साफ़ करें', 'Clear'),
              icon: const Icon(Icons.close),
              onPressed: () => query = ''),
      ];

  @override
  Widget buildLeading(BuildContext context) =>
      BackButton(onPressed: () => close(context, null));

  @override
  Widget buildSuggestions(BuildContext context) =>
      _hint(tr('कोई शब्द लिखें और Enter दबाएं, जैसे "इंदौर" या "क्रिकेट"।', 'Type a word and press Enter, e.g. "Indore" or "cricket".'));

  @override
  Widget buildResults(BuildContext context) {
    final q = query.trim();
    if (q.length < 2) return _hint(tr('कम से कम 2 अक्षर लिखें।', 'Type at least 2 characters.'));

    return AsyncView<List<Article>>(
      key: ValueKey(q), // new search term = new request
      load: () => repo.search(q),
      builder: (context, items) {
        if (items.isEmpty) {
          return _hint(tr('"$q" से जुड़ी कोई खबर नहीं मिली। दूसरा शब्द आज़माएं।', 'No news found for "$q". Try another word.'));
        }
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (c, i) => ListTile(
            title: Text(items[i].title, style: AppText.headline(16)),
            subtitle: Text(repo.categoryLabel(items[i].categorySlug, items[i].categoryName), style: AppText.label()),
            onTap: () {
              final nav = Navigator.of(context);
              close(context, null);
              nav.pushNamed('/article/${items[i].slug}');
            },
          ),
        );
      },
    );
  }

  Widget _hint(String text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text, textAlign: TextAlign.center, style: AppText.body(16)),
        ),
      );
}
