import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/common.dart';
import 'article_editor_screen.dart';
import 'shell.dart';
import '../core/i18n.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.goTo});
  final void Function(int) goTo;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardData> _future = _load();

  Future<DashboardData> _load() async =>
      DashboardData.fromJson(await api.get('/api/admin/dashboard') as Json);

  Future<void> _newArticle() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ArticleEditorScreen()));
    if (mounted) setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final user = session.user!;
    return PageBody(children: [
      PageHeader(
        title: tr('नमस्ते, ${user.name}', 'Hello, ${user.name}'),
        subtitle: tr('डैशबोर्ड · ${hindiDate(DateTime.now())}', 'Dashboard · ${hindiDate(DateTime.now())}'),
        action: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
          onPressed: _newArticle,
          icon: const Icon(Icons.edit_note),
          label: Text(tr('नई खबर लिखें', 'Write a new story')),
        ),
      ),
      FutureBuilder<DashboardData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) {
            return ErrorView(error: snap.error!, onRetry: () => setState(() => _future = _load()));
          }
          final d = snap.data!;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 14, runSpacing: 14, children: [
              _Stat(tr('लाइव खबरें', 'Live stories'), d.published, Icons.public, AppColors.green),
              _Stat(tr('आज प्रकाशित', 'Published today'), d.publishedToday, Icons.today, AppColors.brand),
              _Stat(tr('समीक्षा में', 'In review'), d.inReview, Icons.rate_review_outlined, AppColors.amber),
              _Stat(tr('ड्राफ्ट', 'Drafts'), d.drafts, Icons.edit_note, AppColors.muted),
              _Stat(tr('शेड्यूल', 'Scheduled'), d.scheduled, Icons.schedule, AppColors.blue),
              _Stat(tr('कुल व्यूज़', 'Total views'), d.totalViews, Icons.visibility_outlined, AppColors.maroon, compact: true),
              _Stat(tr('वीडियो', 'Videos'), d.videos, Icons.smart_display_outlined, AppColors.brandDark),
              _Stat(tr('शॉर्ट्स', 'Shorts'), d.shorts, Icons.slow_motion_video, AppColors.brandDark),
            ]),
            const SizedBox(height: 24),
            LayoutBuilder(builder: (context, c) {
              final top = _ArticleList(tr('सबसे ज़्यादा पढ़ी गईं', 'Most read'), d.topArticles, showViews: true);
              final recent = _ArticleList(tr('हाल में बदली गईं', 'Recently edited'), d.recent);
              if (c.maxWidth < 800) return Column(children: [top, const SizedBox(height: 16), recent]);
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: top),
                const SizedBox(width: 16),
                Expanded(child: recent),
              ]);
            }),
          ]);
        },
      ),
    ]);
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.icon, this.color, {this.compact = false});
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(compact ? compactNumber(value) : '$value', style: AppText.headline(26, weight: FontWeight.w800)),
                Text(label, style: AppText.meta()),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ArticleList extends StatelessWidget {
  const _ArticleList(this.title, this.items, {this.showViews = false});
  final String title;
  final List<ArticleRow> items;
  final bool showViews;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      child: items.isEmpty
          ? Padding(padding: const EdgeInsets.all(12), child: Text(tr('अभी कुछ नहीं', 'Nothing yet'), style: AppText.meta()))
          : Column(children: [
              for (final a in items)
                InkWell(
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => ArticleEditorScreen(articleId: a.id))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      ImageThumb(a.thumbUrl, width: 64, height: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(a.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.headline(15)),
                          Text(
                              showViews
                                  ? tr('${compactNumber(a.viewCount)} व्यूज़ · ${a.categoryName}', '${compactNumber(a.viewCount)} views · ${a.categoryName}')
                                  : '${a.status.label} · ${a.updatedAt == null ? '' : hindiDateTime(a.updatedAt!)}',
                              style: AppText.meta()),
                        ]),
                      ),
                    ]),
                  ),
                ),
            ]),
    );
  }
}
