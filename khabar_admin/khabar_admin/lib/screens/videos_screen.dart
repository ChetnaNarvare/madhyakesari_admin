import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import 'shell.dart';
import '../core/i18n.dart';

/// "Manage Videos": YouTube videos for the site's वीडियो section.
class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  late Future<List<VideoRow>> _future = _load();
  List<CategoryRow> _categories = [];

  Future<List<VideoRow>> _load() async {
    final cats = await api.get('/api/admin/categories') as List;
    _categories = sortedTree([for (final c in cats) CategoryRow.fromJson(c as Json)]);
    final data = await api.get('/api/admin/videos', {'size': '100'}) as Json;
    return PageResult.fromJson(data, VideoRow.fromJson).items;
  }

  void _reload() => setState(() => _future = _load());

  bool _importing = false;

  /// Brings in every video and short from the YouTube channel that is not on the site yet.
  Future<void> _importFromYouTube() async {
    setState(() => _importing = true);
    try {
      final res = await api.post('/api/admin/youtube/import', const <String, Object?>{},
          timeout: const Duration(minutes: 5)) as Map<String, dynamic>;
      if (!mounted) return;
      showOk(context, 'YouTube import done: ${res['message']}');
      _reload();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _edit([VideoRow? v]) async {
    final saved = await showDialog<bool>(
        context: context, builder: (_) => _VideoDialog(existing: v, categories: _categories));
    if (saved == true && mounted) {
      showOk(context, v == null ? tr('वीडियो जुड़ गया', 'Video added') : tr('वीडियो सेव हो गया', 'Video saved'));
      _reload();
    }
  }

  Future<void> _delete(VideoRow v) async {
    final ok = await confirm(context, title: tr('वीडियो हटाएं?', 'Delete video?'), message: tr('"${v.title}" साइट से हट जाएगा। (YouTube पर वीडियो बना रहेगा।)', '"${v.title}" will be removed from the site. (It stays on YouTube.)'));
    if (!ok || !mounted) return;
    try {
      await api.delete('/api/admin/videos/${v.id}');
      if (!mounted) return;
      showOk(context, tr('वीडियो हटा दिया गया', 'Video deleted'));
      _reload();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(children: [
      PageHeader(
        title: tr('वीडियो', 'Videos'),
        subtitle: tr('YouTube वीडियो, जो साइट के वीडियो सेक्शन में दिखते हैं', 'YouTube videos shown in the site\'s video section'),
        action: Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(
            onPressed: _importing ? null : _importFromYouTube,
            icon: _importing
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.cloud_download_outlined),
            label: Text(_importing ? 'Importing… (can take a minute)' : 'Import from YouTube'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: Text(tr('नया वीडियो', 'New video')),
          ),
        ]),
      ),
      FutureBuilder<List<VideoRow>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) return ErrorView(error: snap.error!, onRetry: _reload);
          final items = snap.data!;
          if (items.isEmpty) return EmptyView(tr('अभी कोई वीडियो नहीं है। "नया वीडियो" से YouTube लिंक जोड़ें।', 'No videos yet. Use "New video" to add a YouTube link.'));
          return Column(children: [
            for (final v in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      ImageThumb(v.youtubeId == null ? null : youtubeThumb(v.youtubeId!),
                          width: 128, height: 72, icon: Icons.smart_display_outlined),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.headline(16.5)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                            StatusBadge(v.status),
                            if (v.categoryName != null) Text(v.categoryName!, style: AppText.meta()),
                            if (v.publishedAt != null) Text(hindiDateTime(v.publishedAt!), style: AppText.meta()),
                            if (v.youtubeId != null) Text('YouTube: ${v.youtubeId}', style: AppText.meta(color: AppColors.blue)),
                          ]),
                        ]),
                      ),
                      IconButton(tooltip: tr('बदलें', 'Edit'), icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(v)),
                      IconButton(
                          tooltip: tr('हटाएं', 'Delete'),
                          icon: const Icon(Icons.delete_outline, color: AppColors.brand),
                          onPressed: () => _delete(v)),
                    ]),
                  ),
                ),
              ),
          ]);
        },
      ),
    ]);
  }
}

class _VideoDialog extends StatefulWidget {
  const _VideoDialog({this.existing, required this.categories});
  final VideoRow? existing;
  final List<CategoryRow> categories;

  @override
  State<_VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<_VideoDialog> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _youtube = TextEditingController(text: widget.existing?.youtubeId ?? '');
  late final _desc = TextEditingController(text: widget.existing?.description ?? '');
  late final _duration = TextEditingController(text: _fmt(widget.existing?.durationSec));
  late int? _categoryId = widget.existing?.categoryId;
  late bool _published = widget.existing == null || widget.existing!.status != Status.DRAFT;
  late DateTime? _publishAt = widget.existing?.status == Status.SCHEDULED ? widget.existing?.publishedAt : null;
  bool _saving = false;

  static String _fmt(int? s) => s == null ? '' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  /// "3:42" -> 222, "222" -> 222, "" -> null.
  static int? _parseDuration(String text) {
    final t = text.trim();
    if (t.isEmpty) return null;
    final parts = t.split(':').map(int.tryParse).toList();
    if (parts.any((p) => p == null)) return null;
    return parts.fold<int>(0, (sum, p) => sum * 60 + p!);
  }

  Future<void> _save() async {
    final id = youtubeIdFrom(_youtube.text);
    if (_title.text.trim().isEmpty) {
      showError(context, tr('शीर्षक लिखें।', 'Write a title.'));
      return;
    }
    if (id == null) {
      showError(context, tr('YouTube लिंक सही नहीं है। वीडियो का पूरा लिंक पेस्ट करें।', 'The YouTube link is not valid. Paste the full video link.'));
      return;
    }
    final body = {
      'title': _title.text.trim(),
      'youtube': id,
      'description': _desc.text.trim(),
      'categoryId': _categoryId,
      'durationSec': _parseDuration(_duration.text),
      'status': _published ? 'PUBLISHED' : 'DRAFT',
      'publishedAt': _published ? isoOrNull(_publishAt) : null,
    };
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await api.post('/api/admin/videos', body);
      } else {
        await api.put('/api/admin/videos/${widget.existing!.id}', body);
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
    return AlertDialog(
      title: Text(widget.existing == null ? tr('नया वीडियो', 'New video') : tr('वीडियो बदलें', 'Edit video'), style: AppText.headline(22)),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(
              controller: _youtube,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: tr('YouTube लिंक *', 'YouTube link *'),
                hintText: 'https://www.youtube.com/watch?v=...',
              ),
            ),
            if (id != null) ...[
              const SizedBox(height: 10),
              ImageThumb(youtubeThumb(id), width: double.infinity, height: 200, icon: Icons.smart_display_outlined),
            ],
            const SizedBox(height: 12),
            TextField(controller: _title, decoration: InputDecoration(labelText: tr('शीर्षक *', 'Title *'))),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(labelText: tr('विवरण', 'Description'), alignLabelWithHint: true),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  value: widget.categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: tr('श्रेणी', 'Category')),
                  items: [
                    DropdownMenuItem<int?>(value: null, child: Text(tr('— कोई नहीं —', '— None —'))),
                    for (final c in widget.categories) DropdownMenuItem<int?>(value: c.id, child: Text(c.displayName)),
                  ],
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _duration,
                  decoration: InputDecoration(labelText: tr('अवधि', 'Duration'), hintText: '3:42'),
                ),
              ),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('साइट पर दिखाएं (प्रकाशित)', 'Show on site (published)')),
              value: _published,
              onChanged: (v) => setState(() => _published = v),
            ),
            if (_published) ...[
              FieldLabel(tr('प्रकाशन समय', 'Publish time'), hint: tr('खाली = अभी', 'empty = now')),
              DateTimeField(value: _publishAt, onChanged: (v) => setState(() => _publishAt = v)),
            ],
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
