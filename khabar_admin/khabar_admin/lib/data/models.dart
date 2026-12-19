/// Data shapes returned by /api/admin on the backend.

import '../core/i18n.dart';

typedef Json = Map<String, dynamic>;

DateTime? _date(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
int _int(dynamic v) => v is num ? v.toInt() : 0;
int? _intOrNull(dynamic v) => v is num ? v.toInt() : null;

/// Send dates to the backend in UTC ISO format.
String? isoOrNull(DateTime? d) => d?.toUtc().toIso8601String();

// ---------- people & roles ----------

enum Role {
  ADMIN('एडमिन', 'Admin', 'सब कुछ: टीम, श्रेणियां, खबरें हटाना', 'Everything: team, categories, deleting stories'),
  EDITOR('एडिटर', 'Editor', 'खबरें प्रकाशित/बदलना, श्रेणियां, वीडियो, शॉर्ट्स',
      'Publish/edit stories, categories, videos, shorts'),
  REPORTER('रिपोर्टर', 'Reporter', 'अपनी खबरें लिखना और समीक्षा के लिए भेजना',
      'Write own stories and send them for review');

  const Role(this._hi, this._en, this._descHi, this._descEn);
  final String _hi;
  final String _en;
  final String _descHi;
  final String _descEn;

  String get label => tr(_hi, _en);
  String get description => tr(_descHi, _descEn);

  static Role parse(String? s) => Role.values.firstWhere((r) => r.name == s, orElse: () => Role.REPORTER);
}

class AdminUser {
  final int id;
  final String name;
  final String email;
  final Role role;

  const AdminUser(this.id, this.name, this.email, this.role);

  factory AdminUser.fromJson(Json j) =>
      AdminUser(_int(j['id']), j['name'] as String, j['email'] as String, Role.parse(j['role'] as String?));

  Json toJson() => {'id': id, 'name': name, 'email': email, 'role': role.name};

  bool get canPublish => role == Role.ADMIN || role == Role.EDITOR;
  bool get isAdmin => role == Role.ADMIN;
}

class UserRow {
  final int id;
  final String name;
  final String email;
  final Role role;
  final bool active;
  final int articleCount;

  const UserRow(this.id, this.name, this.email, this.role, this.active, this.articleCount);

  factory UserRow.fromJson(Json j) => UserRow(_int(j['id']), j['name'] as String, j['email'] as String,
      Role.parse(j['role'] as String?), j['active'] as bool? ?? true, _int(j['articleCount']));
}

class AuthorOption {
  final int id;
  final String name;
  const AuthorOption(this.id, this.name);
  factory AuthorOption.fromJson(Json j) => AuthorOption(_int(j['id']), j['name'] as String);
}

// ---------- status ----------

/// Statuses the admin panel shows. SCHEDULED = published with a future date.
enum Status {
  DRAFT('ड्राफ्ट', 'Draft'),
  IN_REVIEW('समीक्षा में', 'In review'),
  PUBLISHED('प्रकाशित', 'Published'),
  SCHEDULED('शेड्यूल', 'Scheduled'),
  ARCHIVED('आर्काइव', 'Archived');

  const Status(this._hi, this._en);
  final String _hi;
  final String _en;

  String get label => tr(_hi, _en);

  static Status parse(String? s) => Status.values.firstWhere((x) => x.name == s, orElse: () => Status.DRAFT);
}

// ---------- categories ----------

class CategoryRow {
  final int id;
  final String slug;
  final String nameHi;
  final String? nameEn;
  final int? parentId;
  final String? parentName;
  final int sortOrder;
  final bool showInNav;
  final bool active;
  final int articleCount;

  /// Name shown in the (English) admin panel.
  String get label => (nameEn == null || nameEn!.trim().isEmpty) ? nameHi : nameEn!;

  const CategoryRow({
    required this.id,
    required this.slug,
    required this.nameHi,
    this.nameEn,
    this.parentId,
    this.parentName,
    this.sortOrder = 0,
    this.showInNav = true,
    this.active = true,
    this.articleCount = 0,
  });

  factory CategoryRow.fromJson(Json j) => CategoryRow(
        id: _int(j['id']),
        slug: j['slug'] as String,
        nameHi: j['nameHi'] as String,
        nameEn: j['nameEn'] as String?,
        parentId: _intOrNull(j['parentId']),
        parentName: j['parentName'] as String?,
        sortOrder: _int(j['sortOrder']),
        showInNav: j['showInNav'] as bool? ?? true,
        active: j['active'] as bool? ?? true,
        articleCount: _int(j['articleCount']),
      );

  /// "भोपाल (मध्य प्रदेश)" for cities, plain name for top-level sections.
  String get displayName => parentName == null ? nameHi : '$nameHi ($parentName)';
}

/// Top-level sections first, each followed by its cities.
List<CategoryRow> sortedTree(List<CategoryRow> all) {
  final tops = all.where((c) => c.parentId == null).toList();
  return [
    for (final t in tops) ...[t, ...all.where((c) => c.parentId == t.id)],
    ...all.where((c) => c.parentId != null && !tops.any((t) => t.id == c.parentId)),
  ];
}

// ---------- media ----------

class MediaItem {
  final int id;
  final String url;
  final String? thumbUrl;
  final String? alt;
  final String? credit;

  const MediaItem(this.id, this.url, this.thumbUrl, this.alt, this.credit);

  factory MediaItem.fromJson(Json j) => MediaItem(_int(j['id']), j['url'] as String,
      j['thumbUrl'] as String?, j['alt'] as String?, j['credit'] as String?);
}

// ---------- articles ----------

class ArticleRow {
  final int id;
  final String slug;
  final String title;
  final Status status;
  final String categoryName;
  final int? authorId;
  final String? authorName;
  final String? thumbUrl;
  final DateTime? publishedAt;
  final DateTime? updatedAt;
  final int viewCount;
  final bool live;
  final bool breaking;
  final bool featured;

  const ArticleRow({
    required this.id,
    required this.slug,
    required this.title,
    required this.status,
    required this.categoryName,
    this.authorId,
    this.authorName,
    this.thumbUrl,
    this.publishedAt,
    this.updatedAt,
    this.viewCount = 0,
    this.live = false,
    this.breaking = false,
    this.featured = false,
  });

  factory ArticleRow.fromJson(Json j) => ArticleRow(
        id: _int(j['id']),
        slug: j['slug'] as String,
        title: j['title'] as String,
        status: Status.parse(j['status'] as String?),
        categoryName: (j['categoryName'] as String?) ?? '',
        authorId: _intOrNull(j['authorId']),
        authorName: j['authorName'] as String?,
        thumbUrl: j['thumbUrl'] as String?,
        publishedAt: _date(j['publishedAt']),
        updatedAt: _date(j['updatedAt']),
        viewCount: _int(j['viewCount']),
        live: j['live'] as bool? ?? false,
        breaking: j['breaking'] as bool? ?? false,
        featured: j['featured'] as bool? ?? false,
      );
}

class ArticleDetail {
  final int id;
  final String slug;
  final String title;
  final String summary;
  final String body;
  final int categoryId;
  final int? authorId;
  final MediaItem? image;
  final Status status;
  final DateTime? publishedAt;
  final bool live;
  final bool breaking;
  final bool featured;
  final String seoTitle;
  final String seoDescription;
  final String focusKeywords;
  final List<String> tags;
  final int viewCount;
  final int priority;

  const ArticleDetail({
    required this.id,
    required this.slug,
    required this.title,
    required this.summary,
    required this.body,
    required this.categoryId,
    required this.status,
    this.authorId,
    this.image,
    this.publishedAt,
    this.live = false,
    this.breaking = false,
    this.featured = false,
    this.seoTitle = '',
    this.seoDescription = '',
    this.focusKeywords = '',
    this.tags = const [],
    this.viewCount = 0,
    this.priority = 0,
  });

  factory ArticleDetail.fromJson(Json j) => ArticleDetail(
        id: _int(j['id']),
        slug: j['slug'] as String,
        title: j['title'] as String,
        summary: (j['summary'] as String?) ?? '',
        body: (j['body'] as String?) ?? '',
        categoryId: _int(j['categoryId']),
        authorId: _intOrNull(j['authorId']),
        image: j['image'] == null ? null : MediaItem.fromJson(j['image'] as Json),
        status: Status.parse(j['status'] as String?),
        publishedAt: _date(j['publishedAt']),
        live: j['live'] as bool? ?? false,
        breaking: j['breaking'] as bool? ?? false,
        featured: j['featured'] as bool? ?? false,
        seoTitle: (j['seoTitle'] as String?) ?? '',
        seoDescription: (j['seoDescription'] as String?) ?? '',
        focusKeywords: (j['focusKeywords'] as String?) ?? '',
        tags: [for (final t in (j['tags'] as List? ?? const [])) t as String],
        viewCount: _int(j['viewCount']),
        priority: _intOrNull(j['priority']) ?? 0,
      );
}

// ---------- videos & shorts ----------

class VideoRow {
  final int id;
  final String slug;
  final String title;
  final String description;
  final String? youtubeId;
  final int? categoryId;
  final String? categoryName;
  final int? durationSec;
  final Status status;
  final DateTime? publishedAt;

  const VideoRow({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.status,
    this.youtubeId,
    this.categoryId,
    this.categoryName,
    this.durationSec,
    this.publishedAt,
  });

  factory VideoRow.fromJson(Json j) => VideoRow(
        id: _int(j['id']),
        slug: j['slug'] as String,
        title: j['title'] as String,
        description: (j['description'] as String?) ?? '',
        youtubeId: j['youtubeId'] as String?,
        categoryId: _intOrNull(j['categoryId']),
        categoryName: j['categoryName'] as String?,
        durationSec: _intOrNull(j['durationSec']),
        status: Status.parse(j['status'] as String?),
        publishedAt: _date(j['publishedAt']),
      );
}

class ShortRow {
  final int id;
  final String title;
  final String? youtubeId;
  final int? articleId;
  final String? articleTitle;
  final String? imageUrl;
  final int sortOrder;
  final Status status;
  final DateTime? publishedAt;
  final DateTime? expiresAt;

  const ShortRow({
    required this.id,
    required this.title,
    required this.status,
    this.youtubeId,
    this.articleId,
    this.articleTitle,
    this.imageUrl,
    this.sortOrder = 0,
    this.publishedAt,
    this.expiresAt,
  });

  factory ShortRow.fromJson(Json j) => ShortRow(
        id: _int(j['id']),
        title: j['title'] as String,
        youtubeId: j['youtubeId'] as String?,
        articleId: _intOrNull(j['articleId']),
        articleTitle: j['articleTitle'] as String?,
        imageUrl: j['imageUrl'] as String?,
        sortOrder: _int(j['sortOrder']),
        status: Status.parse(j['status'] as String?),
        publishedAt: _date(j['publishedAt']),
        expiresAt: _date(j['expiresAt']),
      );
}

// ---------- lists & dashboard ----------

class PageResult<T> {
  final List<T> items;
  final int page;
  final int totalPages;
  final int totalItems;

  const PageResult(this.items, this.page, this.totalPages, this.totalItems);

  factory PageResult.fromJson(Json j, T Function(Json) item) => PageResult(
        [for (final x in j['items'] as List) item(x as Json)],
        _int(j['page']),
        _int(j['totalPages']),
        _int(j['totalItems']),
      );

  bool get hasMore => page + 1 < totalPages;
}

class DashboardData {
  final int published;
  final int scheduled;
  final int drafts;
  final int inReview;
  final int publishedToday;
  final int videos;
  final int shorts;
  final int users;
  final int totalViews;
  final List<ArticleRow> topArticles;
  final List<ArticleRow> recent;

  const DashboardData({
    required this.published,
    required this.scheduled,
    required this.drafts,
    required this.inReview,
    required this.publishedToday,
    required this.videos,
    required this.shorts,
    required this.users,
    required this.totalViews,
    required this.topArticles,
    required this.recent,
  });

  factory DashboardData.fromJson(Json j) => DashboardData(
        published: _int(j['published']),
        scheduled: _int(j['scheduled']),
        drafts: _int(j['drafts']),
        inReview: _int(j['inReview']),
        publishedToday: _int(j['publishedToday']),
        videos: _int(j['videos']),
        shorts: _int(j['shorts']),
        users: _int(j['users']),
        totalViews: _int(j['totalViews']),
        topArticles: [for (final a in (j['topArticles'] as List? ?? const [])) ArticleRow.fromJson(a as Json)],
        recent: [for (final a in (j['recent'] as List? ?? const [])) ArticleRow.fromJson(a as Json)],
      );
}
