import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/theme.dart';
import '../core/i18n.dart';

/// Network image with a neutral placeholder and error state.
class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.aspect = 16 / 9, this.radius = 6});
  final String? url; // null = article has no image yet
  final double? aspect; // null = fill parent
  final double radius;

  @override
  Widget build(BuildContext context) {
    // No photo (or it failed to load): show the Madhya Kesari logo instead.
    final placeholder = Container(
      color: const Color(0xFFF7F3F0),
      alignment: Alignment.center,
      child: FractionallySizedBox(
        heightFactor: 0.62,
        child: Image.asset('assets/brand/logo_full.png', fit: BoxFit.contain, filterQuality: FilterQuality.medium),
      ),
    );
    Widget img = url == null || url!.isEmpty
        ? placeholder
        : Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (c, child, p) =>
          p == null ? child : Container(color: AppColors.line),
      errorBuilder: (c, e, s) => placeholder,
    );
    if (aspect != null) img = AspectRatio(aspectRatio: aspect!, child: img);
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}

/// Tap + hover + pointer cursor, for web-style links.
class Hoverable extends StatefulWidget {
  const Hoverable({super.key, required this.builder, this.onTap});
  final Widget Function(bool hovered) builder;
  final VoidCallback? onTap;

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: widget.builder(_hovered),
      ),
    );
  }
}

/// Centers content at the site's max width with side gutters.
class Contained extends StatelessWidget {
  const Contained(this.child, {super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Bp.narrow(context) ? 16 : 24),
          child: child,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.moreRoute, this.dark = false});
  final String title;
  final String? moreRoute;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(color: dark ? Colors.white24 : AppColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.brand, width: 3)),
            ),
            child: Text(title,
                style: AppText.headline(22,
                    color: dark ? Colors.white : AppColors.ink)),
          ),
          const Spacer(),
          if (moreRoute != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: TextButton(
                onPressed: () => Navigator.pushNamed(context, moreRoute!),
                child: Text(tr('और पढ़ें', 'More'),
                    style: AppText.label(
                        color: dark ? Colors.white70 : AppColors.brand)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Wrap-based grid: item heights follow content, columns follow width.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 240,
    this.spacing = 20,
    this.maxColumns = 4,
  });
  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, cons) {
      final w = cons.maxWidth;
      final cols = ((w + spacing) / (minItemWidth + spacing))
          .floor()
          .clamp(1, maxColumns)
          .toInt();
      final itemW = ((w - spacing * (cols - 1)) / cols).floorToDouble();
      return Wrap(
        spacing: spacing,
        runSpacing: spacing + 8,
        children: [for (final c in children) SizedBox(width: itemW, child: c)],
      );
    });
  }
}

/// Main column + 320px sidebar on wide screens; stacked otherwise.
class MainWithSidebar extends StatelessWidget {
  const MainWithSidebar({super.key, required this.main, required this.sidebar});
  final Widget main;
  final Widget sidebar;

  @override
  Widget build(BuildContext context) {
    if (Bp.wide(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: main),
          const SizedBox(width: 36),
          SizedBox(width: 320, child: sidebar),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [main, const SizedBox(height: 40), sidebar],
    );
  }
}

class Breadcrumb extends StatelessWidget {
  const Breadcrumb(this.items, {super.key});
  final List<(String, String?)> items; // (label, route or null)

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
          Hoverable(
            onTap: items[i].$2 == null
                ? null
                : () => Navigator.pushNamed(context, items[i].$2!),
            builder: (h) => Text(
              items[i].$1,
              style: AppText.meta(
                color: items[i].$2 == null
                    ? AppColors.ink
                    : (h ? AppColors.brand : AppColors.muted),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class CategoryTag extends StatelessWidget {
  const CategoryTag(this.slug, this.name, {super.key});
  final String slug;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: () => Navigator.pushNamed(context, '/category/$slug'),
      builder: (h) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: h ? AppColors.brandDark : AppColors.brand,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(name, style: AppText.label(color: Colors.white)),
      ),
    );
  }
}

/// Pulsing LIVE badge. The one piece of ambient motion on the site.
class LiveBadge extends StatefulWidget {
  const LiveBadge({super.key});

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(3)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        FadeTransition(
          opacity: reduce ? const AlwaysStoppedAnimation(1) : _c,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: AppColors.brand, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 6),
        Text('LIVE', style: AppText.label()),
      ]),
    );
  }
}

class AdSlot extends StatelessWidget {
  const AdSlot({super.key, this.height = 250});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(tr('विज्ञापन', 'Advertisement'), style: AppText.meta()),
        const SizedBox(height: 4),
        Text('300 × ${height.toInt()}',
            style: AppText.label(color: AppColors.muted)),
      ]),
    );
  }
}
