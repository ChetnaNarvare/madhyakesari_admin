import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../core/i18n.dart';

// ---------- messages ----------

void showError(BuildContext context, Object error) {
  final msg = error is ApiException ? error.message : tr('कुछ गड़बड़ हो गई: $error', 'Something went wrong: $error');
  ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.brandDark, behavior: SnackBarBehavior.floating));
}

void showOk(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.green, behavior: SnackBarBehavior.floating));
}

Future<bool> confirm(BuildContext context,
    {required String title, required String message, String? yes}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title, style: AppText.headline(20)),
      content: Text(message, style: AppText.body(15)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('रद्द करें', 'Cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
          onPressed: () => Navigator.pop(c, true),
          child: Text(yes ?? tr('हां, हटाएं', 'Yes, delete')),
        ),
      ],
    ),
  );
  return result ?? false;
}

// ---------- layout ----------

/// Page title + subtitle + optional action button, like "Manage Articles / + Add New".
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.action});
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        spacing: 12,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: AppText.headline(28, weight: FontWeight.w800)),
            if (subtitle != null) Text(subtitle!, style: AppText.meta()),
          ]),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// White rounded box with an optional small heading, used for editor sections.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, this.icon, required this.child, this.dark = false});
  final String? title;
  final IconData? icon;
  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dark ? AppColors.maroon : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dark ? AppColors.maroon : AppColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null) ...[
          Row(children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: dark ? Colors.white70 : AppColors.brand),
              const SizedBox(width: 8),
            ],
            Text(title!.toUpperCase(),
                style: AppText.label(color: dark ? Colors.white70 : AppColors.muted)
                    .copyWith(fontSize: 12.5, letterSpacing: 0.8)),
          ]),
          const SizedBox(height: 14),
        ],
        child,
      ]),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.hint, this.dark = false});
  final String text;
  final String? hint;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Row(children: [
        Text(text, style: AppText.label(color: dark ? Colors.white : AppColors.ink).copyWith(fontSize: 13.5)),
        if (hint != null) ...[
          const SizedBox(width: 8),
          Flexible(
              child: Text(hint!,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.meta(color: dark ? Colors.white54 : AppColors.muted))),
        ],
      ]),
    );
  }
}

// ---------- states ----------

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator(color: AppColors.brand)),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_outlined, size: 40, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(error is ApiException ? (error as ApiException).message : '$error',
              textAlign: TextAlign.center, style: AppText.body(15)),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(tr('फिर से कोशिश करें', 'Try again'))),
        ]),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(48),
        child: Center(
            child: Text(message, textAlign: TextAlign.center, style: AppText.body(15, color: AppColors.muted))),
      );
}

// ---------- badges & images ----------

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final Status status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      Status.PUBLISHED => AppColors.green,
      Status.SCHEDULED => AppColors.blue,
      Status.IN_REVIEW => AppColors.amber,
      Status.ARCHIVED => AppColors.muted,
      Status.DRAFT => const Color(0xFF8A8F98),
    };
    return Pill(status.label, color);
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, this.color, {super.key});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: AppText.label(color: color).copyWith(fontSize: 12)),
    );
  }
}

class ImageThumb extends StatelessWidget {
  const ImageThumb(this.url, {super.key, this.width = 96, this.height = 64, this.icon = Icons.image_outlined});
  final String? url;
  final double width;
  final double height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.paper,
      alignment: Alignment.center,
      child: Icon(icon, color: AppColors.muted, size: 22),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url == null
          ? placeholder
          : Image.network(url!,
              width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
    );
  }
}

// ---------- inputs ----------

/// Picks a date and time; null = "not set". Shows e.g. "29 नवंबर 2026, 6:30 PM".
class DateTimeField extends StatelessWidget {
  DateTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.emptyText,
    this.dark = false,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? emptyText; // null = "Now (immediately)"
  final bool dark;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final start = value ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
    if (time == null) return;
    onChanged(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : AppColors.ink;
    return Row(children: [
      Expanded(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: fg,
            side: BorderSide(color: dark ? Colors.white24 : AppColors.line),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            alignment: Alignment.centerLeft,
          ),
          onPressed: () => _pick(context),
          icon: const Icon(Icons.event, size: 18),
          label: Text(value == null ? (emptyText ?? tr('अभी (तुरंत)', 'Now (immediately)')) : hindiDateTime(value!),
              overflow: TextOverflow.ellipsis),
        ),
      ),
      if (value != null)
        IconButton(
          tooltip: tr('तारीख हटाएं', 'Clear date'),
          onPressed: () => onChanged(null),
          icon: Icon(Icons.close, color: dark ? Colors.white70 : AppColors.muted),
        ),
    ]);
  }
}

/// Photo picker + uploader. Asks for alt text and credit, uploads, returns the MediaItem.
class ImageUploadField extends StatefulWidget {
  const ImageUploadField({super.key, required this.value, required this.onChanged, this.suggestedAlt = ''});
  final MediaItem? value;
  final ValueChanged<MediaItem?> onChanged;
  final String suggestedAlt;

  @override
  State<ImageUploadField> createState() => _ImageUploadFieldState();
}

class _ImageUploadFieldState extends State<ImageUploadField> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      if (mounted) showError(context, tr('फ़ोटो पढ़ी नहीं जा सकी। दूसरी फ़ोटो चुनें।', 'Couldn\'t read the photo. Choose another one.'));
      return;
    }
    if (bytes.length > 10 * 1024 * 1024) {
      if (mounted) showError(context, tr('फ़ोटो 10 MB से बड़ी है। छोटी फ़ोटो चुनें।', 'The photo is larger than 10 MB. Choose a smaller one.'));
      return;
    }
    if (!mounted) return;
    final details = await _askDetails();
    if (details == null) return;

    setState(() => _uploading = true);
    try {
      final data = await api.upload('/api/admin/media', bytes, file.name, {
        if (details.$1.isNotEmpty) 'alt': details.$1,
        if (details.$2.isNotEmpty) 'credit': details.$2,
      }) as Json;
      widget.onChanged(MediaItem.fromJson(data));
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// (alt text, credit) or null if cancelled.
  Future<(String, String)?> _askDetails() {
    final alt = TextEditingController(text: widget.suggestedAlt);
    final credit = TextEditingController();
    return showDialog<(String, String)>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('फ़ोटो की जानकारी', 'Photo details'), style: AppText.headline(20)),
        content: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FieldLabel('Alt text', hint: tr('फ़ोटो में क्या है (Google और दृष्टिबाधित पाठकों के लिए)', 'What\'s in the photo (for Google and blind readers)')),
            TextField(controller: alt, maxLength: 200),
            FieldLabel(tr('फ़ोटो क्रेडिट', 'Photo credit'), hint: tr('जैसे: फ़ाइल फ़ोटो, PTI', 'e.g. File photo, PTI')),
            TextField(controller: credit, maxLength: 100),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('रद्द करें', 'Cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(c, (alt.text.trim(), credit.text.trim())),
              child: Text(tr('अपलोड करें', 'Upload'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            color: AppColors.paper,
            child: _uploading
                ? const Center(child: CircularProgressIndicator(color: AppColors.brand))
                : v == null
                    // No photo chosen: the story uses the Madhya Kesari logo.
                    ? InkWell(
                        onTap: _pickAndUpload,
                        child: Container(
                          color: const Color(0xFFF7F3F0),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(18),
                          child: Image.asset('assets/brand/logo_full.png', fit: BoxFit.contain),
                        ),
                      )
                    : Image.network(v.url, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined))),
          ),
        ),
      ),
      if (v == null && !_uploading) ...[
        const SizedBox(height: 8),
        Text('Default photo: Madhya Kesari logo. Choose a photo to replace it (JPG / PNG, up to 10 MB).',
            style: AppText.meta()),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
              onPressed: _pickAndUpload,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: const Text('Choose photo')),
        ),
      ],
      if (v != null) ...[
        const SizedBox(height: 8),
        if (v.alt != null) Text('Alt: ${v.alt}', style: AppText.meta(), maxLines: 2),
        Row(children: [
          TextButton.icon(
              onPressed: _uploading ? null : _pickAndUpload,
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: Text(tr('बदलें', 'Edit'))),
          TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppColors.brand),
              onPressed: _uploading ? null : () => widget.onChanged(null),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(tr('हटाएं', 'Delete'))),
        ]),
      ],
    ]);
  }
}
