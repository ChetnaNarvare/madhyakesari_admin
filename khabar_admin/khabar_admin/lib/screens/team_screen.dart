import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import 'shell.dart';
import '../core/i18n.dart';

/// "Manage Team": staff accounts and roles (admins only).
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  late Future<List<UserRow>> _future = _load();

  Future<List<UserRow>> _load() async {
    final data = await api.get('/api/admin/users') as List;
    return [for (final u in data) UserRow.fromJson(u as Json)];
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _edit([UserRow? u]) async {
    final saved = await showDialog<bool>(context: context, builder: (_) => _UserDialog(existing: u));
    if (saved == true && mounted) {
      showOk(context, u == null ? tr('सदस्य जुड़ गया', 'Member added') : tr('सदस्य सेव हो गया', 'Member saved'));
      _reload();
    }
  }

  Future<void> _delete(UserRow u) async {
    final ok = await confirm(context, title: tr('सदस्य हटाएं?', 'Delete member?'), message: tr('${u.name} (${u.email}) का खाता हट जाएगा।', 'The account of ${u.name} (${u.email}) will be deleted.'));
    if (!ok || !mounted) return;
    try {
      await api.delete('/api/admin/users/${u.id}');
      if (!mounted) return;
      showOk(context, tr('सदस्य हटा दिया गया', 'Member deleted'));
      _reload();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = session.user!;
    return PageBody(children: [
      PageHeader(
        title: tr('टीम', 'Team'),
        subtitle: tr('स्टाफ़ खाते और भूमिकाएं', 'Staff accounts and roles'),
        action: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
          onPressed: () => _edit(),
          icon: const Icon(Icons.person_add_alt),
          label: Text(tr('नया सदस्य', 'New member')),
        ),
      ),
      FutureBuilder<List<UserRow>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) return ErrorView(error: snap.error!, onRetry: _reload);
          final users = snap.data!;
          return Column(children: [
            for (final u in users)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: u.active ? AppColors.brand : AppColors.line,
                      child: Text(u.name.characters.first, style: AppText.label(color: Colors.white)),
                    ),
                    title: Row(children: [
                      Flexible(child: Text(u.name, overflow: TextOverflow.ellipsis, style: AppText.headline(16.5))),
                      if (u.id == me.id) ...[const SizedBox(width: 8), Pill(tr('आप', 'You'), AppColors.blue)],
                    ]),
                    subtitle: Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text(u.email, style: AppText.meta()),
                      Pill(u.role.label, u.role == Role.ADMIN ? AppColors.brand : AppColors.maroon),
                      Pill(u.active ? tr('सक्रिय', 'Active') : tr('बंद', 'Inactive'), u.active ? AppColors.green : AppColors.muted),
                      Text(tr('${u.articleCount} खबरें', '${u.articleCount} stories'), style: AppText.meta()),
                    ]),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(tooltip: tr('बदलें', 'Edit'), icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(u)),
                      if (u.id != me.id)
                        IconButton(
                            tooltip: tr('हटाएं', 'Delete'),
                            icon: const Icon(Icons.delete_outline, color: AppColors.brand),
                            onPressed: () => _delete(u)),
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

class _UserDialog extends StatefulWidget {
  const _UserDialog({this.existing});
  final UserRow? existing;

  @override
  State<_UserDialog> createState() => _UserDialogState();
}

class _UserDialogState extends State<_UserDialog> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _email = TextEditingController(text: widget.existing?.email ?? '');
  final _password = TextEditingController();
  late Role _role = widget.existing?.role ?? Role.REPORTER;
  late bool _active = widget.existing?.active ?? true;
  bool _hide = true;
  bool _saving = false;

  bool get _isNew => widget.existing == null;

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty) {
      showError(context, tr('नाम और ईमेल ज़रूरी हैं।', 'Name and email are required.'));
      return;
    }
    if (_isNew && _password.text.length < 8) {
      showError(context, tr('पासवर्ड कम से कम 8 अक्षरों का हो।', 'Password must be at least 8 characters.'));
      return;
    }
    final body = {
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'password': _password.text.isEmpty ? null : _password.text,
      'role': _role.name,
      'active': _active,
    };
    setState(() => _saving = true);
    try {
      if (_isNew) {
        await api.post('/api/admin/users', body);
      } else {
        await api.put('/api/admin/users/${widget.existing!.id}', body);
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
      title: Text(_isNew ? tr('नया सदस्य', 'New member') : tr('सदस्य बदलें', 'Edit member'), style: AppText.headline(22)),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(controller: _name, decoration: InputDecoration(labelText: tr('नाम *', 'Name *'))),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: tr('ईमेल * (इसी से लॉगिन होगा)', 'Email * (used to log in)')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: _hide,
              decoration: InputDecoration(
                labelText: _isNew ? tr('पासवर्ड *', 'Password *') : tr('नया पासवर्ड', 'New password'),
                helperText: _isNew ? tr('कम से कम 8 अक्षर', 'At least 8 characters') : tr('खाली छोड़ें तो पुराना पासवर्ड रहेगा', 'Leave empty to keep the current password'),
                suffixIcon: IconButton(
                  icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(tr('भूमिका', 'Role'), style: AppText.label()),
            for (final r in Role.values)
              RadioListTile<Role>(
                contentPadding: EdgeInsets.zero,
                value: r,
                groupValue: _role,
                onChanged: (v) => setState(() => _role = v ?? _role),
                title: Text(r.label),
                subtitle: Text(r.description, style: AppText.meta()),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('खाता सक्रिय', 'Account active')),
              subtitle: Text(tr('बंद करने पर यह व्यक्ति लॉगिन नहीं कर पाएगा', 'When off, this person can\'t log in')),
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
