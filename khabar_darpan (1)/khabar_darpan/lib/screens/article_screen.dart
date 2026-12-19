import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import '../widgets/async_view.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/rich_body.dart';
import '../widgets/sidebar.dart';
import 'not_found_screen.dart';
import '../core/i18n.dart';

/// Article page (GET /api/v1/articles/{slug}). The router still calls the
/// parameter "id"; it now holds the article's slug, e.g. "india-1".
class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.id});
  final String id;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  @override
  void initState() {
    super.initState();
    repo.recordView(widget.id); // counts toward "most read"
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      child: AsyncView<Article>(
        load: () => repo.article(widget.id),
        minHeight: 480,
        notFound: const NotFoundContent(),
        builder: (context, a) => Title(
          title: tr('${a.title} | मध्य केसरी', '${a.title} | Madhya Kesari'),
          color: AppColors.brand,
          child: _ArticleBody(a),
        ),
      ),
    );
  }
}

class _ArticleBody extends StatelessWidget {
  const _ArticleBody(this.a);
  final Article a;

  @override
  Widget build(BuildContext context) {
    final related = a.related;
    final narrow = Bp.narrow(context);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: MainWithSidebar(
        main: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb([
              (tr('होम', 'Home'), '/'),
              (repo.categoryLabel(a.categorySlug, a.categoryName), '/category/${a.categorySlug}'),
              (tr('खबर', 'Story'), null),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              if (a.isLive) ...[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.fromBorderSide(BorderSide(color: AppColors.brand)),
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                  ),
                  child: LiveBadge(),
                ),
                const SizedBox(width: 8),
              ],
              CategoryTag(a.categorySlug, repo.categoryLabel(a.categorySlug, a.categoryName)),
            ]),
            const SizedBox(height: 12),
            Text(a.title,
                style: AppText.headline(narrow ? 27 : 38, weight: FontWeight.w800)),
            if (a.summary.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(a.summary,
                  style: AppText.body(narrow ? 16 : 18, color: AppColors.muted)),
            ],
            const SizedBox(height: 18),
            _MetaRow(a),
            ...[
              const SizedBox(height: 18),
              NetImage(a.imageUrl, radius: 8), // no photo = Madhya Kesari logo
              if (a.imageCredit != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(a.imageCredit!, style: AppText.meta()),
                ),
            ],
            const SizedBox(height: 22),
            RichBody(
              a.bodyHtml,
              fontSize: narrow ? 16.5 : 18.5,
              insertAfterSecond: related.isNotEmpty ? _AlsoRead(related.first) : null,
            ),
            if (a.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final t in a.tags)
                  Chip(
                    label: Text('#$t', style: AppText.meta(color: AppColors.ink)),
                    backgroundColor: AppColors.paper,
                    side: const BorderSide(color: AppColors.line),
                  ),
              ]),
            ],
            if (related.isNotEmpty) ...[
              const SizedBox(height: 40),
              SectionHeader(tr('संबंधित खबरें', 'Related stories'), moreRoute: '/category/${a.categorySlug}'),
              ResponsiveGrid(
                minItemWidth: 200,
                maxColumns: 3,
                children: [
                  for (final r in related) ArticleCard(r, showCategory: false),
                ],
              ),
            ],
          ],
        ),
        sidebar: NewsSidebar(excludeSlug: a.slug),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow(this.a);
  final Article a;

  @override
  Widget build(BuildContext context) {
    final author = (a.authorName == null || a.authorName!.isEmpty) ? tr('न्यूज़ डेस्क', 'News Desk') : a.authorName!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.line)),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.brand,
          child: Text(author.characters.first, style: AppText.label(color: Colors.white)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(author, style: AppText.label(color: AppColors.ink)),
            Text('${hindiDate(a.date)}, ${timeAgo(a.date)}', style: AppText.meta()),
          ]),
        ),
        const ShareRow(),
      ]),
    );
  }
}

class ShareRow extends StatelessWidget {
  const ShareRow({super.key});

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: Uri.base.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('लिंक कॉपी हो गया', 'Link copied'))));
  }

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      // Wire these to share URLs (e.g. with url_launcher) in a real build.
      for (final (icon, tip) in [
        (Icons.facebook, tr('Facebook पर शेयर करें', 'Share on Facebook')),
        (Icons.chat_outlined, tr('WhatsApp पर शेयर करें', 'Share on WhatsApp')),
      ])
        IconButton(
          tooltip: tip,
          icon: Icon(icon, size: 20, color: AppColors.muted),
          onPressed: () => _copy(context),
        ),
      IconButton(
        tooltip: tr('लिंक कॉपी करें', 'Copy link'),
        icon: const Icon(Icons.link, size: 20, color: AppColors.muted),
        onPressed: () => _copy(context),
      ),
    ]);
  }
}

class _AlsoRead extends StatelessWidget {
  const _AlsoRead(this.a);
  final Article a;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(left: BorderSide(color: AppColors.brand, width: 4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('यह भी पढ़ें', 'Also read'), style: AppText.label()),
        const SizedBox(height: 4),
        Hoverable(
          onTap: () => Navigator.pushNamed(context, '/article/${a.slug}'),
          builder: (h) => Text(a.title,
              style: AppText.headline(17,
                  color: h ? AppColors.brand : AppColors.ink)),
        ),
      ]),
    );
  }
}
