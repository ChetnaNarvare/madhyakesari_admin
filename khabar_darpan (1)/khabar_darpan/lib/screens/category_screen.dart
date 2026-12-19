import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import '../widgets/async_view.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/sidebar.dart';
import 'not_found_screen.dart';
import '../core/i18n.dart';

/// Category listing (GET /api/v1/categories/{slug}/articles), 20 stories at a
/// time with a "load more" button. A state page also includes its cities.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.slug});
  final String slug;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  static const _pageSize = 20;

  final List<Article> _items = [];
  int _page = 0;
  bool _hasMore = false;
  bool _loading = true;
  bool _notFound = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage(0);
  }

  Future<void> _loadPage(int page) async {
    // The very first load starts in the loading state already.
    if (page > 0 || _error != null) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final result = await repo.categoryArticles(widget.slug, page: page, size: _pageSize);
      if (!mounted) return;
      setState(() {
        _items.addAll(result.items);
        _page = result.page;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _notFound = e.isNotFound;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = tr('कुछ गड़बड़ हो गई। फिर कोशिश करें।', 'Something went wrong. Please try again.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_notFound) return const NotFoundScreen();

    return ValueListenableBuilder<List<NewsCategory>>(
      valueListenable: repo.categories,
      builder: (context, _, __) {
        final name = repo.categoryName(widget.slug);
        return PageShell(
          activeSlug: widget.slug,
          title: name,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Breadcrumb([(tr('होम', 'Home'), '/'), (name, null)]),
              const SizedBox(height: 8),
              Text(name,
                  style: AppText.headline(Bp.narrow(context) ? 32 : 44,
                      weight: FontWeight.w800)),
              Text(tr('$name की ताज़ा और बड़ी खबरें', 'Latest and top news from $name'),
                  style: AppText.body(15, color: AppColors.muted)),
              const SizedBox(height: 24),
              MainWithSidebar(main: _main(), sidebar: const NewsSidebar()),
            ],
          ),
        );
      },
    );
  }

  Widget _main() {
    // First load: spinner or error with retry.
    if (_items.isEmpty) {
      if (_loading) {
        return const SizedBox(
            height: 320,
            child: Center(child: CircularProgressIndicator(color: AppColors.brand)));
      }
      if (_error != null) {
        return ErrorPanel(message: _error!, onRetry: () => _loadPage(0));
      }
      return EmptyState(tr('इस श्रेणी में अभी कोई खबर नहीं है।', 'No news in this category yet.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArticleCard(_items.first, style: CardStyle.lead),
        const SizedBox(height: 32),
        ResponsiveGrid(
          minItemWidth: 220,
          maxColumns: 3,
          children: [
            for (final a in _items.skip(1)) ArticleCard(a, showCategory: false),
          ],
        ),
        const SizedBox(height: 32),
        if (_error != null)
          ErrorPanel(message: _error!, onRetry: () => _loadPage(_page + 1), minHeight: 0)
        else if (_hasMore)
          Center(
            child: OutlinedButton(
              onPressed: _loading ? null : () => _loadPage(_page + 1),
              child: _loading
                  ? const SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(tr('और खबरें लोड करें', 'Load more stories')),
            ),
          ),
      ],
    );
  }
}
