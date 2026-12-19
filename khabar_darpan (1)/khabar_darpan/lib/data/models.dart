/// Data shapes returned by the news-api backend (/api/v1/...).

import '../core/i18n.dart';

typedef Json = Map<String, dynamic>;

class NewsCategory {
  final String slug;
  final String name; // Hindi
  final String? nameEn;
  final List<NewsCategory> children;

  const NewsCategory(this.slug, this.name, [this.nameEn, this.children = const []]);

  factory NewsCategory.fromJson(Json j) => NewsCategory(
        j['slug'] as String,
        j['nameHi'] as String,
        j['nameEn'] as String?,
        [for (final c in (j['children'] as List? ?? const [])) NewsCategory.fromJson(c as Json)],
      );

  /// The name in the current interface language (English if the category has one).
  String get label => isEnglish && nameEn != null && nameEn!.isNotEmpty ? nameEn! : name;
}

class Article {
  final int id;
  final String slug;
  final String title;
  final String summary;
  final String categorySlug;
  final String categoryName;
  final String? imageUrl;
  final String? thumbUrl;
  final String? imageCredit;
  final DateTime date;
  final bool isLive;
  final bool isBreaking;

  // Only filled on the article page (GET /articles/{slug}).
  final String bodyHtml;
  final String? authorName;
  final List<String> tags;
  final List<Article> related;

  const Article({
    required this.id,
    required this.slug,
    required this.title,
    required this.summary,
    required this.categorySlug,
    required this.categoryName,
    required this.date,
    this.imageUrl,
    this.thumbUrl,
    this.imageCredit,
    this.isLive = false,
    this.isBreaking = false,
    this.bodyHtml = '',
    this.authorName,
    this.tags = const [],
    this.related = const [],
  });

  factory Article.fromJson(Json j) {
    final category = j['category'] as Json?;
    final image = j['image'] as Json?;
    final author = j['author'] as Json?;
    return Article(
      id: (j['id'] as num).toInt(),
      slug: j['slug'] as String,
      title: j['title'] as String,
      summary: (j['summary'] as String?) ?? '',
      categorySlug: (category?['slug'] as String?) ?? '',
      categoryName: (category?['nameHi'] as String?) ?? '',
      imageUrl: image?['url'] as String?,
      thumbUrl: (image?['thumbUrl'] as String?) ?? image?['url'] as String?,
      imageCredit: image?['credit'] as String?,
      date: parseDate(j['publishedAt']),
      isLive: (j['live'] as bool?) ?? false,
      isBreaking: (j['breaking'] as bool?) ?? false,
      bodyHtml: (j['body'] as String?) ?? '',
      authorName: author?['name'] as String?,
      tags: [for (final t in (j['tags'] as List? ?? const [])) (t as Json)['name'] as String],
      related: [for (final r in (j['related'] as List? ?? const [])) Article.fromJson(r as Json)],
    );
  }

  /// The article body as plain paragraphs. The backend sends HTML from the
  /// admin editor; for rich formatting later, render bodyHtml with flutter_html.
  List<String> get paragraphs => htmlToParagraphs(bodyHtml);
}

class VideoItem {
  final int id;
  final String slug;
  final String title;
  final String description;
  final String? youtubeId;
  final String? thumbUrl;
  final int? durationSec;
  final DateTime date;

  const VideoItem({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.date,
    this.youtubeId,
    this.thumbUrl,
    this.durationSec,
  });

  factory VideoItem.fromJson(Json j) {
    final thumb = j['thumbnail'] as Json?;
    final ytId = youtubeIdFrom(j['youtubeId'] as String?);
    return VideoItem(
      id: (j['id'] as num).toInt(),
      slug: j['slug'] as String,
      title: j['title'] as String,
      description: (j['description'] as String?) ?? '',
      youtubeId: ytId,
      // No thumbnail uploaded? Use YouTube's own thumbnail for the video.
      thumbUrl: (thumb?['url'] as String?) ??
          (ytId == null ? null : 'https://i.ytimg.com/vi/$ytId/hqdefault.jpg'),
      durationSec: (j['durationSec'] as num?)?.toInt(),
      date: parseDate(j['publishedAt']),
    );
  }

  /// 222 seconds -> "03:42"
  String get duration {
    final s = durationSec;
    if (s == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return s >= 3600
        ? '${s ~/ 3600}:${two(s % 3600 ~/ 60)}:${two(s % 60)}'
        : '${two(s ~/ 60)}:${two(s % 60)}';
  }
}

class ShortItem {
  final int id;
  final String title;
  final String? youtubeId; // set = a YouTube Short to play
  final String? imageUrl;
  final String? articleSlug;
  final DateTime date;

  const ShortItem({
    required this.id,
    required this.title,
    required this.date,
    this.youtubeId,
    this.imageUrl,
    this.articleSlug,
  });

  factory ShortItem.fromJson(Json j) {
    final ytId = youtubeIdFrom(j['youtubeId'] as String?);
    return ShortItem(
      id: (j['id'] as num).toInt(),
      title: j['title'] as String,
      youtubeId: ytId,
      // No picture uploaded? Use YouTube's thumbnail for the Short.
      imageUrl: ((j['image'] as Json?)?['url'] as String?) ??
          (ytId == null ? null : 'https://i.ytimg.com/vi/$ytId/hqdefault.jpg'),
      articleSlug: j['articleSlug'] as String?,
      date: parseDate(j['publishedAt']),
    );
  }
}

class PagedArticles {
  final List<Article> items;
  final int page;
  final int totalPages;
  final int totalItems;

  const PagedArticles(this.items, this.page, this.totalPages, this.totalItems);

  factory PagedArticles.fromJson(Json j) => PagedArticles(
        [for (final a in j['items'] as List) Article.fromJson(a as Json)],
        (j['page'] as num).toInt(),
        (j['totalPages'] as num).toInt(),
        (j['totalItems'] as num).toInt(),
      );

  bool get hasMore => page + 1 < totalPages;
}

class HomeSection {
  final String categorySlug;
  final String categoryName;
  final List<Article> articles;

  const HomeSection(this.categorySlug, this.categoryName, this.articles);

  factory HomeSection.fromJson(Json j) {
    final c = j['category'] as Json;
    return HomeSection(
      c['slug'] as String,
      c['nameHi'] as String,
      [for (final a in j['articles'] as List) Article.fromJson(a as Json)],
    );
  }
}

class HomeData {
  final Article? lead;
  final List<Article> latest;
  final List<Article> breaking;
  final List<Article> trending;
  final List<ShortItem> shorts;
  final List<VideoItem> videos;
  final List<HomeSection> sections;

  const HomeData({
    required this.lead,
    required this.latest,
    required this.breaking,
    required this.trending,
    required this.shorts,
    required this.videos,
    required this.sections,
  });

  factory HomeData.fromJson(Json j) {
    List<Article> list(String key) =>
        [for (final a in (j[key] as List? ?? const [])) Article.fromJson(a as Json)];
    final lead = j['lead'] as Json?;
    return HomeData(
      lead: lead == null ? null : Article.fromJson(lead),
      latest: list('latest'),
      breaking: list('breaking'),
      trending: list('trending'),
      shorts: [for (final s in (j['shorts'] as List? ?? const [])) ShortItem.fromJson(s as Json)],
      videos: [for (final v in (j['videos'] as List? ?? const [])) VideoItem.fromJson(v as Json)],
      sections: [for (final s in (j['sections'] as List? ?? const [])) HomeSection.fromJson(s as Json)],
    );
  }
}

// ---------- helpers ----------

/// Accepts a bare YouTube ID ("AbCdEfGhIjK") or a full link
/// (youtube.com/watch?v=..., youtu.be/..., /shorts/..., /embed/...).
String? youtubeIdFrom(String? value) {
  if (value == null) return null;
  final v = value.trim();
  if (RegExp(r'^[\w-]{11}$').hasMatch(v)) return v;
  final m = RegExp(r'(?:v=|youtu\.be/|embed/|shorts/|live/)([\w-]{11})').firstMatch(v);
  return m?.group(1);
}

DateTime parseDate(dynamic value) =>
    value is String ? (DateTime.tryParse(value)?.toLocal() ?? DateTime.now()) : DateTime.now();

/// Very small HTML -> paragraphs converter for article bodies.
List<String> htmlToParagraphs(String html) {
  final withBreaks = html.replaceAll(
      RegExp(r'</p>|<br\s*/?>|</h[1-6]>|</li>|</blockquote>', caseSensitive: false), '\n');
  final text = withBreaks.replaceAll(RegExp(r'<[^>]+>'), '');
  return text
      .split('\n')
      .map((s) => s
          .replaceAll('&nbsp;', ' ')
          .replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'")
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&amp;', '&')
          .trim())
      .where((s) => s.isNotEmpty)
      .toList();
}
