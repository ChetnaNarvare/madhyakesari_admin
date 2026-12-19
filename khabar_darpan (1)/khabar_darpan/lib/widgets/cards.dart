import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import 'common.dart';

enum CardStyle { lead, vertical, horizontal, numbered }

class ArticleCard extends StatelessWidget {
  const ArticleCard(
    this.a, {
    super.key,
    this.style = CardStyle.vertical,
    this.number,
    this.showCategory = true,
    this.large = false,
  });

  final Article a;
  final CardStyle style;
  final int? number;
  final bool showCategory;
  final bool large; // bigger title + summary (vertical style)

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: () => Navigator.pushNamed(context, '/article/${a.slug}'),
      builder: (h) => switch (style) {
        CardStyle.lead => _lead(context, h),
        CardStyle.vertical => _vertical(h),
        CardStyle.horizontal => _horizontal(h),
        CardStyle.numbered => _numbered(h),
      },
    );
  }

  Color _titleColor(bool h) => h ? AppColors.brand : AppColors.ink;

  Widget _lead(BuildContext context, bool h) {
    final narrow = Bp.narrow(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: narrow ? 4 / 3 : 16 / 10,
        child: Stack(fit: StackFit.expand, children: [
          AnimatedScale(
            scale: h ? 1.03 : 1,
            duration: const Duration(milliseconds: 400),
            child: NetImage(a.imageUrl, aspect: null, radius: 0),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xE6000000)],
                stops: [0.3, 1],
              ),
            ),
          ),
          Positioned(
            left: narrow ? 16 : 28,
            right: narrow ? 16 : 28,
            bottom: narrow ? 16 : 26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  if (a.isLive) ...[const LiveBadge(), const SizedBox(width: 8)],
                  CategoryTag(a.categorySlug, repo.categoryLabel(a.categorySlug, a.categoryName)),
                ]),
                const SizedBox(height: 10),
                Text(a.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline(narrow ? 22 : 32,
                        color: Colors.white, weight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(timeAgo(a.date), style: AppText.meta(color: Colors.white70)),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _vertical(bool h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NetImage(a.imageUrl),
        const SizedBox(height: 10),
        if (showCategory) ...[
          Text(repo.categoryLabel(a.categorySlug, a.categoryName), style: AppText.label()),
          const SizedBox(height: 2),
        ],
        Text(a.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppText.headline(large ? 22 : 17, color: _titleColor(h))),
        if (large) ...[
          const SizedBox(height: 6),
          Text(a.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(14.5, color: AppColors.muted)),
        ],
        const SizedBox(height: 6),
        Text(timeAgo(a.date), style: AppText.meta()),
      ],
    );
  }

  Widget _horizontal(bool h) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 124, child: NetImage(a.thumbUrl, radius: 4)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headline(15.5, color: _titleColor(h))),
              const SizedBox(height: 4),
              Text(timeAgo(a.date), style: AppText.meta()),
            ],
          ),
        ),
      ],
    );
  }

  /// Used for ranked "trending" lists, where the number is the rank.
  Widget _numbered(bool h) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Text('${number ?? 1}',
                style: AppText.headline(28,
                    color: AppColors.brand, weight: FontWeight.w800)),
          ),
          Expanded(
            child: Text(a.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.headline(15.5, color: _titleColor(h))),
          ),
        ],
      ),
    );
  }
}

class VideoCard extends StatelessWidget {
  const VideoCard(this.v, {super.key, this.dark = false});
  final VideoItem v;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: () => Navigator.pushNamed(context, '/video/${v.slug}'),
      builder: (h) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(children: [
            NetImage(v.thumbUrl),
            Positioned.fill(
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: h ? AppColors.brand : Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 32),
                ),
              ),
            ),
            if (v.duration.isNotEmpty)
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                    color: Colors.black87, borderRadius: BorderRadius.circular(3)),
                child: Text(v.duration, style: AppText.meta(color: Colors.white)),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text(v.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.headline(16,
                  color: dark
                      ? (h ? const Color(0xFFFF8A95) : Colors.white)
                      : (h ? AppColors.brand : AppColors.ink))),
          const SizedBox(height: 4),
          Text(timeAgo(v.date),
              style: AppText.meta(color: dark ? Colors.white60 : AppColors.muted)),
        ],
      ),
    );
  }
}

class ShortCard extends StatelessWidget {
  const ShortCard(this.a, {super.key});
  final ShortItem a;

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: () => Navigator.pushNamed(context, '/shorts/${a.id}'),
      builder: (h) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: Stack(fit: StackFit.expand, children: [
            AnimatedScale(
              scale: h ? 1.05 : 1,
              duration: const Duration(milliseconds: 400),
              child: NetImage(a.imageUrl, aspect: null, radius: 0),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE6000000)],
                  stops: [0.45, 1],
                ),
              ),
            ),
            const Positioned(
              top: 10,
              left: 10,
              child: Icon(Icons.play_circle_fill, color: Colors.white, size: 26),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(a.title,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headline(15, color: Colors.white)),
            ),
          ]),
        ),
      ),
    );
  }
}
