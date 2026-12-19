import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import 'shell.dart';
import '../core/i18n.dart';

/// "Manage Categories": sections like मध्य प्रदेश and city sub-sections like भोपाल.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<CategoryRow>> _future = _load();

  Future<List<CategoryRow>> _load() async {
    final data = await api.get('/api/admin/categories') as List;
    return sortedTree([for (final c in data) CategoryRow.fromJson(c as Json)]);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _edit(List<CategoryRow> all, [CategoryRow? c]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _CategoryDialog(existing: c, parents: all.where((x) => x.parentId == null && x.id != c?.id).toList()),
    );
    if (saved == true && mounted) {
      showOk(context, c == null ? tr('श्रेणी बन गई', 'Category created') : tr('श्रेणी सेव हो गई', 'Category saved'));
      _reload();
    }
  }

  Future<void> _delete(CategoryRow c) async {
    final ok = await confirm(context, title: tr('श्रेणी हटाएं?', 'Delete category?'), message: tr('"${c.nameHi}" हटा दी जाएगी।', '"${c.nameHi}" will be deleted.'));
    if (!ok || !mounted) return;
    try {
      await api.delete('/api/admin/categories/${c.id}');
      if (!mounted) return;
      showOk(context, tr('श्रेणी हटा दी गई', 'Category deleted'));
      _reload();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CategoryRow>>(
      future: _future,
      builder: (context, snap) {
        final all = snap.data ?? const <CategoryRow>[];
        return PageBody(children: [
          PageHeader(
            title: tr('श्रेणियां', 'Categories'),
            subtitle: tr('मेन्यू और होम पेज के सेक्शन', 'Menu and home page sections'),
            action: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
              onPressed: snap.hasData ? () => _edit(all) : null,
              icon: const Icon(Icons.add),
              label: Text(tr('नई श्रेणी', 'New category')),
            ),
          ),
          if (snap.connectionState != ConnectionState.done)
            const LoadingView()
          else if (snap.hasError)
            ErrorView(error: snap.error!, onRetry: _reload)
          else if (all.isEmpty)
            EmptyView(tr('अभी कोई श्रेणी नहीं है।', 'No categories yet.'))
          else
            for (final c in all)
              Padding(
                padding: EdgeInsets.only(bottom: 8, left: c.parentId == null ? 0 : 32),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Icon(c.parentId == null ? Icons.folder : Icons.subdirectory_arrow_right,
                        color: c.active ? AppColors.brand : AppColors.muted),
                    title: Text('${c.nameHi}${c.nameEn == null ? '' : '  ·  ${c.nameEn}'}',
                        style: AppText.headline(16.5, color: c.active ? AppColors.ink : AppColors.muted)),
                    subtitle: Wrap(spacing: 10, runSpacing: 4, children: [
                      Text('/category/${c.slug}', style: AppText.meta(color: AppColors.blue)),
                      Text(tr('${c.articleCount} खबरें', '${c.articleCount} stories'), style: AppText.meta()),
                      if (c.parentId == null) Text(c.showInNav ? tr('मेन्यू में', 'In menu') : tr('मेन्यू में नहीं', 'Not in menu'), style: AppText.meta()),
                      if (!c.active) Pill(tr('बंद', 'Inactive'), AppColors.muted),
                    ]),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(tooltip: tr('बदलें', 'Edit'), icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(all, c)),
                      if (session.user!.isAdmin)
                        IconButton(
                            tooltip: tr('हटाएं', 'Delete'),
                            icon: const Icon(Icons.delete_outline, color: AppColors.brand),
                            onPressed: () => _delete(c)),
                    ]),
                  ),
                ),
              ),
        ]);
      },
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.existing, required this.parents});
  final CategoryRow? existing;
  final List<CategoryRow> parents;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final _nameHi = TextEditingController(text: widget.existing?.nameHi ?? '');
  late final _nameEn = TextEditingController(text: widget.existing?.nameEn ?? '');
  late final _slug = TextEditingController(text: widget.existing?.slug ?? '');
  late final _order = TextEditingController(text: '${widget.existing?.sortOrder ?? 0}');
  late int? _parentId = widget.existing?.parentId;
  late bool _showInNav = widget.existing?.showInNav ?? true;
  late bool _active = widget.existing?.active ?? true;
  late bool _slugTouched = widget.existing != null;
  bool _saving = false;

  Future<void> _save() async {
    if (_nameHi.text.trim().isEmpty || _slug.text.trim().isEmpty) {
      showError(context, tr('हिंदी नाम और slug ज़रूरी हैं।', 'Hindi name and slug are required.'));
      return;
    }
    final body = {
      'nameHi': _nameHi.text.trim(),
      'nameEn': _nameEn.text.trim(),
      'slug': slugify(_slug.text),
      'parentId': _parentId,
      'sortOrder': int.tryParse(_order.text.trim()) ?? 0,
      'showInNav': _showInNav,
      'active': _active,
    };
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await api.post('/api/admin/categories', body);
      } else {
        await api.put('/api/admin/categories/${widget.existing!.id}', body);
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
    return AlertDialog(
      title: Text(widget.existing == null ? tr('नई श्रेणी', 'New category') : tr('श्रेणी बदलें', 'Edit category'), style: AppText.headline(22)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(controller: _nameHi, decoration: InputDecoration(labelText: tr('हिंदी नाम *', 'Hindi name *'), hintText: 'मध्य प्रदेश')),
            const SizedBox(height: 12),
            TextField(
              controller: _nameEn,
              decoration: const InputDecoration(labelText: 'English name', hintText: 'Madhya Pradesh'),
              onChanged: (v) {
                if (!_slugTouched) _slug.text = slugify(v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _slug,
              onChanged: (_) => _slugTouched = true,
              decoration: InputDecoration(
                  labelText: 'Slug *', hintText: 'madhya-pradesh', helperText: tr('वेब पता: /category/<slug>', 'Web address: /category/<slug>')),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              value: _parentId,
              isExpanded: true,
              decoration: InputDecoration(labelText: tr('किसके अंदर (शहर के लिए राज्य चुनें)', 'Parent (for a city, choose its state)')),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(tr('— मुख्य श्रेणी —', '— Top-level category —'))),
                for (final p in widget.parents) DropdownMenuItem<int?>(value: p.id, child: Text(p.nameHi)),
              ],
              onChanged: (v) => setState(() => _parentId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _order,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: tr('क्रम', 'Order'), helperText: tr('छोटा नंबर = मेन्यू में पहले', 'Lower number = earlier in the menu')),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('मेन्यू में दिखाएं', 'Show in menu')),
              value: _showInNav,
              onChanged: (v) => setState(() => _showInNav = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('चालू (Active)', 'Active')),
              subtitle: Text(tr('बंद करने पर यह साइट पर नहीं दिखेगी', 'When off, it won\'t appear on the site')),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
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
