import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import 'shell.dart';
import '../core/i18n.dart';

/// "Manage Shorts": YouTube Shorts (and optional linked stories) for the शॉर्ट्स feed.
class ShortsScreen extends StatefulWidget {
  const ShortsScreen({super.key});

  @override
  State<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends State<ShortsScreen> {
  late Future<List<ShortRow>> _future = _load();

  Future<List<ShortRow>> _load() async {
    final data = await api.get('/api/admin/shorts') as List;
    return [for (final s in data) ShortRow.fromJson(s as Json)];
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _edit([ShortRow? s]) async {
    final saved = await showDialog<bool>(context: context, builder: (_) => _ShortDialog(existing: s));
    if (saved == true && mounted) {
      showOk(context, s == null ? tr('शॉर्ट जुड़ गया', 'Short added') : tr('शॉर्ट सेव हो गया', 'Short saved'));
      _reload();
    }
  }

  Future<void> _delete(ShortRow s) async {
    final ok = await confirm(context, title: tr('शॉर्ट हटाएं?', 'Delete short?'), message: tr('"${s.title}" फ़ीड से हट जाएगा।', '"${s.title}" will be removed from the feed.'));
    if (!ok || !mounted) return;
    try {
      await api.delete('/api/admin/shorts/${s.id}');
      if (!mounted) return;
      showOk(context, tr('शॉर्ट हटा दिया गया', 'Short deleted'));
      _reload();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(children: [
      PageHeader(
        title: tr('शॉर्ट्स', 'Shorts'),
        subtitle: tr('छोटा क्रम नंबर = फ़ीड में पहले', 'Lower order number = earlier in the feed'),
        action: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
          onPressed: () => _edit(),
          icon: const Icon(Icons.add),
          label: Text(tr('नया शॉर्ट', 'New short')),
        ),
      ),
      FutureBuilder<List<ShortRow>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) return ErrorView(error: snap.error!, onRetry: _reload);
          final items = snap.data!;
          if (items.isEmpty) return EmptyView(tr('अभी कोई शॉर्ट नहीं है। "नया शॉर्ट" से YouTube Shorts लिंक जोड़ें।', 'No shorts yet. Use "New short" to add a YouTube Shorts link.'));
          return Wrap(spacing: 14, runSpacing: 14, children: [
            for (final s in items)
              SizedBox(
                width: 200,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    AspectRatio(
                      aspectRatio: 9 / 12,
                      child: ImageThumb(
                        s.youtubeId != null ? youtubeThumb(s.youtubeId!) : s.imageUrl,
                        width: 200,
                        height: 267,
                        icon: Icons.slow_motion_video,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.headline(15)),
                        const SizedBox(height: 4),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          StatusBadge(s.status),
                          Pill(tr('क्रम ${s.sortOrder}', 'Order ${s.sortOrder}'), AppColors.muted),
                        ]),
                        if (s.expiresAt != null)
                          Text(tr('समाप्त: ${hindiDate(s.expiresAt!)}', 'Ends: ${hindiDate(s.expiresAt!)}'), style: AppText.meta()),
                      ]),
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      IconButton(tooltip: tr('बदलें', 'Edit'), icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(s)),
                      IconButton(
                          tooltip: tr('हटाएं', 'Delete'),
                          icon: const Icon(Icons.delete_outline, color: AppColors.brand),
                          onPressed: () => _delete(s)),
                    ]),
                  ]),
                ),
              ),
          ]);
        },
      ),
    ]);
  }
}

class _ShortDialog extends StatefulWidget {
  const _ShortDialog({this.existing});
  final ShortRow? existing;

  @override
  State<_ShortDialog> createState() => _ShortDialogState();
}

class _ShortDialogState extends State<_ShortDialog> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _youtube = TextEditingController(text: widget.existing?.youtubeId ?? '');
  late final _order = TextEditingController(text: '${widget.existing?.sortOrder ?? 0}');
  late int? _articleId = widget.existing?.articleId;
  late bool _published = widget.existing == null || widget.existing!.status != Status.DRAFT;
  late DateTime? _expiresAt = widget.existing?.expiresAt;
  List<ArticleRow> _articles = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  /// Recent published stories, for the optional "read full story" link.
  Future<void> _loadArticles() async {
    try {
      final data = await api.get('/api/admin/articles', {'status': 'PUBLISHED', 'size': '50'}) as Json;
      if (mounted) setState(() => _articles = PageResult.fromJson(data, ArticleRow.fromJson).items);
    } catch (_) {}
  }

  Future<void> _save() async {
    final id = youtubeIdFrom(_youtube.text);
    if (_title.text.trim().isEmpty) {
      showError(context, tr('शीर्षक लिखें।', 'Write a title.'));
      return;
    }
    if (_youtube.text.trim().isNotEmpty && id == null) {
      showError(context, tr('YouTube Shorts लिंक सही नहीं है।', 'The YouTube Shorts link is not valid.'));
      return;
    }
    if (id == null && _articleId == null) {
      showError(context, tr('YouTube Shorts लिंक डालें या कोई खबर जोड़ें।', 'Add a YouTube Shorts link or link a story.'));
      return;
    }
    final body = {
      'title': _title.text.trim(),
      'youtube': id,
      'articleId': _articleId,
      'sortOrder': int.tryParse(_order.text.trim()) ?? 0,
      'status': _published ? 'PUBLISHED' : 'DRAFT',
      'expiresAt': isoOrNull(_expiresAt),
    };
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await api.post('/api/admin/shorts', body);
      } else {
        await api.put('/api/admin/shorts/${widget.existing!.id}', body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = youtubeIdFrom(_youtube.text);
    final articleKnown = _articleId == null || _articles.any((a) => a.id == _articleId);
    return AlertDialog(
      title: Text(widget.existing == null ? tr('नया शॉर्ट', 'New short') : tr('शॉर्ट बदलें', 'Edit short'), style: AppText.headline(22)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(
              controller: _youtube,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: tr('YouTube Shorts लिंक', 'YouTube Shorts link'),
                hintText: 'https://www.youtube.com/shorts/...',
              ),
            ),
            if (id != null) ...[
              const SizedBox(height: 10),
              Center(child: ImageThumb(youtubeThumb(id), width: 160, height: 200, icon: Icons.slow_motion_video)),
            ],
            const SizedBox(height: 12),
            TextField(controller: _title, decoration: InputDecoration(labelText: tr('शीर्षक *', 'Title *'))),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              value: articleKnown ? _articleId : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: tr('जुड़ी हुई खबर (वैकल्पिक)', 'Linked story (optional)'),
                helperText: !articleKnown
                    ? tr('अभी: ', 'Now: ') + (widget.existing?.articleTitle ?? '')
                    : tr('"पूरी खबर पढ़ें" बटन के लिए', 'For the "Read full story" button'),
              ),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(tr('— कोई नहीं —', '— None —'))),
                for (final a in _articles)
                  DropdownMenuItem<int?>(value: a.id, child: Text(a.title, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _articleId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _order,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: tr('क्रम', 'Order'), helperText: tr('छोटा नंबर = फ़ीड में पहले', 'Lower number = earlier in the feed')),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('फ़ीड में दिखाएं (प्रकाशित)', 'Show in feed (published)')),
              value: _published,
              onChanged: (v) => setState(() => _published = v),
            ),
            FieldLabel(tr('कब तक दिखे', 'Show until'), hint: tr('खाली = हमेशा', 'empty = always')),
            DateTimeField(
                value: _expiresAt, emptyText: tr('हमेशा', 'Always'), onChanged: (v) => setState(() => _expiresAt = v)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('रद्द करें', 'Cancel'))),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? tr('सेव हो रहा है…', 'Saving…') : tr('सेव करें', 'Save'))),
      ],
    );
  }
}
