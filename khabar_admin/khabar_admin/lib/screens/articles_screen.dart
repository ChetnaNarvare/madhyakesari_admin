import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import 'article_editor_screen.dart';
import 'shell.dart';
import '../core/i18n.dart';

/// "Manage Articles": search, filter by status/category, edit, delete.
class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  final _search = TextEditingController();
  String _status = 'ALL';
  int? _categoryId;
  bool _mine = false;

  List<CategoryRow> _categories = [];
  final List<ArticleRow> _items = [];
  int _page = 0;
  bool _hasMore = false;
  int _total = 0;
  bool _loading = true;
  Object? _error;

  Map<String, String> get _statuses => {
        'ALL': tr('सभी', 'All'),
        'PUBLISHED': Status.PUBLISHED.label,
        'SCHEDULED': Status.SCHEDULED.label,
        'IN_REVIEW': Status.IN_REVIEW.label,
        'DRAFT': Status.DRAFT.label,
        'ARCHIVED': Status.ARCHIVED.label,
      };

  @override
  void initState() {
    super.initState();
    // Reporters only see their own stories by default.
    _mine = !session.user!.canPublish;
    _loadCategories();
    _load(reset: true);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await api.get('/api/admin/categories') as List;
      if (mounted) setState(() => _categories = sortedTree([for (final c in data) CategoryRow.fromJson(c as Json)]));
    } catch (_) {}
  }

  Future<void> _load({required bool reset}) async {
    final page = reset ? 0 : _page + 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await api.get('/api/admin/articles', {
        'status': _status,
        'page': '$page',
        'size': '20',
        if (_search.text.trim().isNotEmpty) 'q': _search.text.trim(),
        if (_categoryId != null) 'categoryId': '$_categoryId',
        if (_mine) 'mine': 'true',
      }) as Json;
      final result = PageResult.fromJson(data, ArticleRow.fromJson);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(result.items);
        _page = result.page;
        _hasMore = result.hasMore;
        _total = result.totalItems;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  Future<void> _open({int? id}) async {
    final changed = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => ArticleEditorScreen(articleId: id)));
    if (changed == true && mounted) _load(reset: true);
  }

  Future<void> _delete(ArticleRow a) async {
    final ok = await confirm(context,
        title: tr('खबर हटाएं?', 'Delete story?'), message: tr('"${a.title}" हमेशा के लिए हट जाएगी। यह वापस नहीं होगा।', '"${a.title}" will be deleted permanently. This cannot be undone.'));
    if (!ok || !mounted) return;
    try {
      await api.delete('/api/admin/articles/${a.id}');
      if (!mounted) return;
      showOk(context, tr('खबर हटा दी गई', 'Story deleted'));
      _load(reset: true);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = session.user!;
    return PageBody(children: [
      PageHeader(
        title: tr('खबरें', 'Stories'),
        subtitle: tr('कुल $_total खबरें', '$_total stories in total'),
        action: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
          onPressed: () => _open(),
          icon: const Icon(Icons.add),
          label: Text(tr('नई खबर', 'New story')),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 280,
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: tr('शीर्षक या slug खोजें', 'Search title or slug'),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                      tooltip: tr('खोजें', 'Search'), icon: const Icon(Icons.arrow_forward), onPressed: () => _load(reset: true)),
                ),
                onSubmitted: (_) => _load(reset: true),
              ),
            ),
            SizedBox(
              width: 170,
              child: DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(labelText: tr('स्थिति', 'Status')),
                items: [
                  for (final e in _statuses.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) {
                  setState(() => _status = v ?? 'ALL');
                  _load(reset: true);
                },
              ),
            ),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<int?>(
                value: _categoryId,
                isExpanded: true,
                decoration: InputDecoration(labelText: tr('श्रेणी', 'Category')),
                items: [
                  DropdownMenuItem<int?>(value: null, child: Text(tr('सभी श्रेणियां', 'All categories'))),
                  for (final c in _categories)
                    DropdownMenuItem<int?>(
                        value: c.id, child: Text(c.parentId == null ? c.label : '   ${c.label}')),
                ],
                onChanged: (v) {
                  setState(() => _categoryId = v);
                  _load(reset: true);
                },
              ),
            ),
            FilterChip(
              label: Text(tr('सिर्फ़ मेरी खबरें', 'Only my stories')),
              selected: _mine,
              onSelected: (v) {
                setState(() => _mine = v);
                _load(reset: true);
              },
            ),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      if (_items.isEmpty && _loading)
        const LoadingView()
      else if (_items.isEmpty && _error != null)
        ErrorView(error: _error!, onRetry: () => _load(reset: true))
      else if (_items.isEmpty)
        EmptyView(tr('कोई खबर नहीं मिली। फ़िल्टर बदलें या "नई खबर" से शुरू करें।', 'No stories found. Change the filters or start with "New story".'))
      else ...[
        for (final a in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ArticleTile(
              a: a,
              onEdit: () => _open(id: a.id),
              onDelete: user.canPublish ? () => _delete(a) : null,
            ),
          ),
        if (_error != null) ErrorView(error: _error!, onRetry: () => _load(reset: false)),
        if (_hasMore)
          Center(
            child: OutlinedButton(
              onPressed: _loading ? null : () => _load(reset: false),
              child: Text(_loading ? tr('लोड हो रहा है…', 'Loading…') : tr('और खबरें लोड करें', 'Load more stories')),
            ),
          ),
      ],
    ]);
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({required this.a, required this.onEdit, this.onDelete});
  final ArticleRow a;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final date = a.publishedAt ?? a.updatedAt;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ImageThumb(a.thumbUrl, width: 110, height: 74),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.headline(17)),
                const SizedBox(height: 2),
                Text('/${a.slug}', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: AppText.meta(color: AppColors.blue)),
                const SizedBox(height: 6),
                Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  StatusBadge(a.status),
                  if (a.breaking) Pill(tr('ब्रेकिंग', 'Breaking'), AppColors.brand),
                  if (a.live) const Pill('LIVE', AppColors.brand),
                  if (a.featured) Pill(tr('होम पर पिन', 'Pinned to home'), AppColors.blue),
                  _meta(Icons.folder_outlined, a.categoryName),
                  if (a.authorName != null) _meta(Icons.person_outline, a.authorName!),
                  if (date != null) _meta(Icons.event, hindiDateTime(date)),
                  _meta(Icons.visibility_outlined, compactNumber(a.viewCount)),
                ]),
              ]),
            ),
            Column(children: [
              IconButton(tooltip: tr('बदलें', 'Edit'), icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
              if (onDelete != null)
                IconButton(
                    tooltip: tr('हटाएं', 'Delete'),
                    icon: const Icon(Icons.delete_outline, color: AppColors.brand),
                    onPressed: onDelete),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.muted),
        const SizedBox(width: 3),
        Text(text, style: AppText.meta()),
      ]);
}
