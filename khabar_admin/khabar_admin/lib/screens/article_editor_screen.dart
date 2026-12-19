import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import '../widgets/rich_editor.dart';
import 'shell.dart' show openAdminSection;
import '../core/i18n.dart';

/// Write or edit one article: headline, slug, summary, body, photo, category,
/// author, Breaking/Live/Pinned, publish time, tags and SEO.
/// Pops with `true` if anything was saved, so the list refreshes.
class ArticleEditorScreen extends StatefulWidget {
  const ArticleEditorScreen({super.key, this.articleId});
  final int? articleId;

  @override
  State<ArticleEditorScreen> createState() => _ArticleEditorScreenState();
}

class _ArticleEditorScreenState extends State<ArticleEditorScreen> {
  final _title = TextEditingController();
  final _slug = TextEditingController();
  final _summary = TextEditingController();
  String _bodyHtml = ''; // story body as HTML, from the rich-text editor
  String _editorSeed = ''; // what the editor starts with (set once per load)
  final _tags = TextEditingController();
  final _seoTitle = TextEditingController();
  final _seoDesc = TextEditingController();
  final _keywords = TextEditingController();

  int? _id;
  Status _status = Status.DRAFT;
  int? _categoryId;
  int? _authorId;
  MediaItem? _image;
  DateTime? _publishAt;
  bool _breaking = false;
  bool _live = false;
  bool _featured = false;
  int _priority = 0; // 0-10, higher shows first on home and category pages

  List<CategoryRow> _categories = [];
  List<AuthorOption> _authors = [];
  bool _loading = true;
  Object? _loadError;
  bool _saving = false;
  bool _savedSomething = false;
  bool _slugTouched = false;

  @override
  void initState() {
    super.initState();
    _id = widget.articleId;
    _title.addListener(_suggestSlug);
    _load();
  }

  @override
  void dispose() {
    for (final c in [_title, _slug, _summary, _tags, _seoTitle, _seoDesc, _keywords]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final cats = await api.get('/api/admin/categories') as List;
      final authors = await api.get('/api/admin/users/authors') as List;
      _categories = sortedTree([for (final c in cats) CategoryRow.fromJson(c as Json)]);
      _authors = [for (final a in authors) AuthorOption.fromJson(a as Json)];
      if (_id != null) {
        _fill(ArticleDetail.fromJson(await api.get('/api/admin/articles/$_id') as Json));
        _editorSeed = _bodyHtml;
      } else {
        _authorId = session.user!.id;
      }
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = e;
        });
      }
    }
  }

  void _fill(ArticleDetail a) {
    _id = a.id;
    _title.text = a.title;
    _slug.text = a.slug;
    _slugTouched = true;
    _summary.text = a.summary;
    _bodyHtml = a.body;
    _tags.text = a.tags.join(', ');
    _seoTitle.text = a.seoTitle;
    _seoDesc.text = a.seoDescription;
    _keywords.text = a.focusKeywords;
    _status = a.status;
    _categoryId = a.categoryId;
    _authorId = a.authorId;
    _image = a.image;
    _publishAt = a.status == Status.SCHEDULED || a.status == Status.PUBLISHED ? a.publishedAt : null;
    _breaking = a.breaking;
    _live = a.live;
    _featured = a.featured;
    _priority = a.priority.clamp(0, 10);
  }

  /// Fills the slug from an English headline until the user edits the slug themselves.
  void _suggestSlug() {
    if (_slugTouched) return;
    final s = slugify(_title.text);
    if (s != _slug.text) _slug.text = s;
  }

  bool get _canPublish => session.user!.canPublish;

  // ---------- saving ----------

  /// target: DRAFT, IN_REVIEW, PUBLISHED (with a future date = scheduled) or ARCHIVED.
  Future<void> _save(Status target) async {
    if (_title.text.trim().isEmpty) {
      showError(context, tr('शीर्षक लिखें।', 'Write a title.'));
      return;
    }
    if (_categoryId == null) {
      showError(context, tr('श्रेणी चुनें।', 'Choose a category.'));
      return;
    }
    final body = <String, Object?>{
      'title': _title.text.trim(),
      'slug': _slug.text.trim(),
      'summary': _summary.text.trim(),
      'body': _bodyHtml,
      'categoryId': _categoryId,
      'authorId': _canPublish ? _authorId : null,
      'imageId': _image?.id,
      'status': target.name,
      'publishedAt': target == Status.PUBLISHED ? isoOrNull(_publishAt) : null,
      'live': _live,
      'breaking': _breaking,
      'featured': _featured,
      'seoTitle': _seoTitle.text.trim(),
      'seoDescription': _seoDesc.text.trim(),
      'focusKeywords': _keywords.text.trim(),
      'priority': _priority,
      'tags': _tags.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
    };

    setState(() => _saving = true);
    try {
      final data = _id == null
          ? await api.post('/api/admin/articles', body)
          : await api.put('/api/admin/articles/$_id', body);
      final saved = ArticleDetail.fromJson(data as Json);
      if (!mounted) return;
      setState(() {
        _fill(saved);
        _savedSomething = true;
      });
      showOk(context, switch (saved.status) {
        Status.PUBLISHED => tr('खबर प्रकाशित हो गई ✓', 'Story published ✓'),
        Status.SCHEDULED => tr('खबर ${hindiDateTime(saved.publishedAt!)} पर प्रकाशित होगी', 'The story will be published on ${hindiDateTime(saved.publishedAt!)}'),
        Status.IN_REVIEW => tr('खबर समीक्षा के लिए भेज दी गई', 'Story sent for review'),
        Status.ARCHIVED => tr('खबर आर्काइव हो गई', 'Story archived'),
        Status.DRAFT => tr('ड्राफ्ट सेव हो गया', 'Draft saved'),
      });
      // After publishing (or scheduling), go back to the Dashboard main page.
      if (saved.status == Status.PUBLISHED || saved.status == Status.SCHEDULED) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        openAdminSection?.call(0);
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: BackButton(onPressed: () => Navigator.pop(context, _savedSomething)),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(_id == null ? tr('नई खबर', 'New story') : tr('खबर बदलें', 'Edit story'), style: AppText.headline(20)),
          if (_id != null) Row(children: [StatusBadge(_status)]),
        ]),
        actions: _loading || _loadError != null ? null : _actions(),
      ),
      body: _loading
          ? const LoadingView()
          : _loadError != null
              ? ErrorView(error: _loadError!, onRetry: _load)
              : LayoutBuilder(builder: (context, c) {
                  final wide = c.maxWidth >= 1000;
                  final main = _mainColumn();
                  final side = _sideColumn();
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(c.maxWidth < 600 ? 14 : 24),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1250),
                        child: wide
                            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Expanded(child: main),
                                const SizedBox(width: 20),
                                SizedBox(width: 360, child: side),
                              ])
                            : Column(children: [main, const SizedBox(height: 16), side]),
                      ),
                    ),
                  );
                }),
    );
  }

  List<Widget> _actions() {
    final scheduled = _publishAt != null && _publishAt!.isAfter(DateTime.now());
    final published = _status == Status.PUBLISHED || _status == Status.SCHEDULED;
    Widget busy(Widget child) => _saving
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)))
        : child;

    return [
      if (!published)
        TextButton.icon(
          onPressed: _saving ? null : () => _save(Status.DRAFT),
          icon: const Icon(Icons.save_outlined),
          label: Text(tr('ड्राफ्ट सेव करें', 'Save draft')),
        ),
      if (published && _canPublish)
        TextButton(
          onPressed: _saving ? null : () => _save(Status.DRAFT),
          child: Text(tr('अप्रकाशित करें', 'Unpublish')),
        ),
      const SizedBox(width: 6),
      busy(_canPublish
          ? FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
              onPressed: () => _save(Status.PUBLISHED),
              icon: Icon(scheduled ? Icons.schedule_send : Icons.publish),
              label: Text(scheduled ? tr('शेड्यूल करें', 'Schedule') : (published ? tr('अपडेट करें', 'Update') : tr('प्रकाशित करें', 'Publish'))),
            )
          : FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
              onPressed: () => _save(Status.IN_REVIEW),
              icon: const Icon(Icons.send),
              label: Text(tr('समीक्षा के लिए भेजें', 'Send for review')),
            )),
      const SizedBox(width: 16),
    ];
  }

  Widget _mainColumn() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _title,
            maxLines: null,
            maxLength: 300,
            style: AppText.headline(26, weight: FontWeight.w800),
            decoration: InputDecoration(
              labelText: 'Headline *',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              hintText: 'यहाँ हेडिंग लिखिए',
              hintStyle: AppText.headline(26, weight: FontWeight.w600, color: const Color(0xFFB9B2AC)),
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _slug,
            onChanged: (_) => _slugTouched = true,
            decoration: InputDecoration(
              prefixText: 'SLUG:  ',
              hintText: 'e.g. congress-mp-questions-pm-modi-temple-visit',
              helperText: 'Web address in English, e.g. madhyakesari.com/article/congress-mp-questions-pm-modi-temple-visit. Leave empty to create it automatically.',
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _summary,
            minLines: 2,
            maxLines: 4,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: tr('सारांश', 'Summary'),
              hintText: 'यहाँ समाचार का सार लिखें',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              alignLabelWithHint: true,
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tr('पूरी खबर', 'Full story'),
        icon: Icons.notes,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          RichTextEditor(
            initialHtml: _editorSeed,
            placeholder: 'यहाँ पूरा समाचार लिखो',
            onChanged: (html) => _bodyHtml = html,
          ),
        ]),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tr('SEO सेटिंग्स', 'SEO settings'),
        icon: Icons.travel_explore,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _seoTitle,
            maxLength: 300,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: tr('मेटा टाइटल', 'Meta title'),
              helperText: tr('55–60 अक्षर अच्छे रहते हैं · अभी ${_seoTitle.text.length}', '55–60 characters works best · now ${_seoTitle.text.length}'),
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _seoDesc,
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: tr('मेटा डिस्क्रिप्शन', 'Meta description'),
              helperText: tr('150–160 अक्षर अच्छे रहते हैं · अभी ${_seoDesc.text.length}', '150–160 characters works best · now ${_seoDesc.text.length}'),
              counterText: '',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _keywords,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: tr('फ़ोकस कीवर्ड', 'Focus keywords'),
              hintText: 'madhyakesari, hindi news, latest news',
              counterText: '',
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _sideColumn() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionCard(
        title: tr('स्थिति और समय', 'Status and timing'),
        icon: Icons.tune,
        dark: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (_canPublish) ...[
            _toggle(tr('ब्रेकिंग न्यूज़', 'Breaking news'), Icons.local_fire_department, _breaking, (v) => setState(() => _breaking = v)),
            _toggle('LIVE', Icons.sensors, _live, (v) => setState(() => _live = v)),
            _toggle(tr('होम पेज पर पिन (लीड खबर)', 'Pin to home page (lead story)'), Icons.push_pin_outlined, _featured,
                (v) => setState(() => _featured = v)),
            const Divider(color: Colors.white24, height: 24),
            FieldLabel(tr('प्रकाशन समय', 'Publish time'), hint: tr('आगे की तारीख = शेड्यूल', 'future date = scheduled'), dark: true),
            DateTimeField(value: _publishAt, dark: true, onChanged: (v) => setState(() => _publishAt = v)),
          ] else
            Text(tr('रिपोर्टर के रूप में आप खबर "समीक्षा के लिए भेजें"। एडिटर उसे प्रकाशित करेंगे।', 'As a reporter, use "Send for review". An editor will publish it.'),
                style: AppText.body(14, color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Order / Priority',
        icon: Icons.low_priority,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DropdownButtonFormField<int>(
            value: _priority,
            decoration: const InputDecoration(labelText: 'Priority (0–10)'),
            items: [
              for (var i = 0; i <= 10; i++)
                DropdownMenuItem(value: i, child: Text(i == 0 ? '0 · Normal' : (i == 10 ? '10 · Highest' : '$i'))),
            ],
            onChanged: (v) => setState(() => _priority = v ?? 0),
          ),
          const SizedBox(height: 8),
          Text('Higher number shows first on the home page and category pages. Same number = newest first.',
              style: AppText.meta()),
        ]),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tr('श्रेणी और लेखक', 'Category and author'),
        icon: Icons.folder_outlined,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DropdownButtonFormField<int>(
            value: _categories.any((c) => c.id == _categoryId) ? _categoryId : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr('श्रेणी *', 'Category *')),
            items: [
              for (final c in _categories)
                DropdownMenuItem(
                  value: c.id,
                  child: Text(c.parentId == null ? c.label : '     ${c.label}',
                      style: c.active ? null : const TextStyle(color: AppColors.muted)),
                ),
            ],
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          if (_canPublish) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: _authors.any((a) => a.id == _authorId) ? _authorId : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: tr('लेखक', 'Author')),
              items: [for (final a in _authors) DropdownMenuItem(value: a.id, child: Text(a.name))],
              onChanged: (v) => setState(() => _authorId = v),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tr('मुख्य फ़ोटो', 'Main photo'),
        icon: Icons.image_outlined,
        child: ImageUploadField(
          value: _image,
          suggestedAlt: _title.text.trim(),
          onChanged: (m) => setState(() => _image = m),
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tr('टैग', 'Tags'),
        icon: Icons.sell_outlined,
        child: TextField(
          controller: _tags,
          decoration: InputDecoration(
            helperText: tr('कॉमा (,) से अलग करें', 'Separate with commas (,)'),
          ),
        ),
      ),
    ]);
  }

  Widget _toggle(String label, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.brand,
      secondary: Icon(icon, color: Colors.white70, size: 20),
      title: Text(label, style: AppText.label(color: Colors.white)),
    );
  }
}
