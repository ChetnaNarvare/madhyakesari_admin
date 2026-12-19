import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'models.dart';

/// The one place screens get data from. Each method maps to a backend endpoint.
/// Results are kept for 60 seconds so going back and forth between pages
/// doesn't refetch everything.
class NewsRepository {
  NewsRepository(this._api);

  final ApiClient _api;
  final Map<String, (DateTime, Future<dynamic>)> _cache = {};
  static const _ttl = Duration(seconds: 15);

  /// Nav categories. Starts with a built-in list so the menu shows instantly,
  /// then is replaced by the backend's list once it loads.
  final ValueNotifier<List<NewsCategory>> categories = ValueNotifier(_fallbackCategories);

  Future<void> loadCategories() async {
    try {
      final data = await _api.get('/api/v1/categories') as List;
      final list = [for (final c in data) NewsCategory.fromJson(c as Json)];
      if (list.isNotEmpty) categories.value = list;
    } catch (_) {
      // Keep the built-in list; pages will show their own error with a retry button.
    }
  }

  /// Category name in the current interface language.
  String categoryName(String slug) => categoryLabel(slug, slug);

  /// Like categoryName, with a fallback (e.g. the Hindi name that came with an article).
  String categoryLabel(String slug, String fallback) {
    for (final c in categories.value) {
      if (c.slug == slug) return c.label;
      for (final child in c.children) {
        if (child.slug == slug) return child.label;
      }
    }
    return fallback;
  }

  Future<HomeData> home() async =>
      HomeData.fromJson(await _cached('home', () => _api.get('/api/v1/home')) as Json);

  Future<List<Article>> latest({int size = 10}) async => _articleList(
      await _cached('latest:$size', () => _api.get('/api/v1/articles/latest', {'size': '$size'})));

  Future<List<Article>> trending({int size = 5}) async => _articleList(
      await _cached('trending:$size', () => _api.get('/api/v1/articles/trending', {'size': '$size'})));

  Future<List<Article>> breaking({int size = 6}) async => _articleList(
      await _cached('breaking:$size', () => _api.get('/api/v1/breaking', {'size': '$size'})));

  Future<PagedArticles> categoryArticles(String slug, {int page = 0, int size = 20}) async =>
      PagedArticles.fromJson(await _cached(
          'cat:$slug:$page:$size',
          () => _api.get('/api/v1/categories/${Uri.encodeComponent(slug)}/articles',
              {'page': '$page', 'size': '$size'})) as Json);

  Future<Article> article(String slug) async => Article.fromJson(await _cached(
      'article:$slug', () => _api.get('/api/v1/articles/${Uri.encodeComponent(slug)}')) as Json);

  /// Counts one view. Failures are ignored; a missed view isn't worth an error.
  Future<void> recordView(String slug) async {
    try {
      await _api.post('/api/v1/articles/${Uri.encodeComponent(slug)}/view');
    } catch (_) {}
  }

  Future<List<Article>> search(String query) async {
    final q = query.trim();
    final data = await _cached('search:$q', () => _api.get('/api/v1/search', {'q': q, 'size': '30'}));
    return _articleList((data as Json)['items']);
  }

  Future<List<VideoItem>> videos({int size = 24}) async {
    final data = await _cached('videos:$size', () => _api.get('/api/v1/videos', {'size': '$size'}));
    return [for (final v in (data as Json)['items'] as List) VideoItem.fromJson(v as Json)];
  }

  Future<VideoItem> video(String slug) async => VideoItem.fromJson(await _cached(
      'video:$slug', () => _api.get('/api/v1/videos/${Uri.encodeComponent(slug)}')) as Json);

  Future<List<ShortItem>> shorts() async {
    final data = await _cached('shorts', () => _api.get('/api/v1/shorts', {'size': '30'}));
    return [for (final s in data as List) ShortItem.fromJson(s as Json)];
  }

  // ---------- internals ----------

  Future<dynamic> _cached(String key, Future<dynamic> Function() load) {
    final hit = _cache[key];
    if (hit != null && DateTime.now().difference(hit.$1) < _ttl) return hit.$2;
    final future = load();
    _cache[key] = (DateTime.now(), future);
    // Don't keep failures: the next attempt (e.g. the retry button) refetches.
    future.then((_) {}, onError: (Object _) {
      _cache.remove(key);
    });
    return future;
  }

  static List<Article> _articleList(dynamic data) =>
      [for (final a in data as List) Article.fromJson(a as Json)];

  static const _fallbackCategories = <NewsCategory>[
    NewsCategory('india', 'भारत', 'India'),
    NewsCategory('madhya-pradesh', 'मध्य प्रदेश', 'Madhya Pradesh'),
    NewsCategory('chhattisgarh', 'छत्तीसगढ़', 'Chhattisgarh'),
    NewsCategory('sports', 'खेल', 'Sports'),
    NewsCategory('entertainment', 'मनोरंजन', 'Entertainment'),
    NewsCategory('world', 'विदेश', 'World'),
    NewsCategory('religion', 'धर्म', 'Religion'),
    NewsCategory('lifestyle', 'लाइफस्टाइल', 'Lifestyle'),
    NewsCategory('utility', 'यूटिलिटी', 'Utility'),
  ];
}

/// Shared instance used by all screens.
final repo = NewsRepository(ApiClient());
