import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/nav.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/news_repository.dart';
import 'common.dart';
import 'lang_toggle.dart';
import 'search.dart';
import '../core/i18n.dart';

/// (label, route, slug used for the active state)
List<(String, String, String)> navItems(List<NewsCategory> categories) => [
      (tr('होम', 'Home'), '/', 'home'),
      for (final c in categories) (c.label, '/category/${c.slug}', c.slug),
      (tr('वीडियो', 'Videos'), '/videos', 'videos'),
      (tr('शॉर्ट्स', 'Shorts'), '/shorts', 'shorts'),
    ];

/// Every regular page: header, nav, breaking ticker, content, footer.
class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.child, this.activeSlug, this.title});
  final Widget child;
  final String? activeSlug;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Title(
      title: title == null ? tr('मध्य केसरी | हिंदी न्यूज़', 'Madhya Kesari | Hindi News') : tr('$title | मध्य केसरी', '$title | Madhya Kesari'),
      color: AppColors.brand,
      child: Scaffold(
        drawer: Bp.narrow(context) ? AppDrawer(activeSlug: activeSlug) : null,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SiteHeader(activeSlug: activeSlug),
              const BreakingTicker(),
              Contained(child),
              const SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.onDark = false, this.size = 26});
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final suffix = onDark ? '_white' : '';
    return Hoverable(
      onTap: () => goTo(context, '/'),
      builder: (_) => Semantics(
        label: tr('मध्य केसरी', 'Madhya Kesari'),
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
          Image.asset('assets/brand/pen$suffix.png', height: size * 1.9, filterQuality: FilterQuality.medium),
          SizedBox(width: size * 0.3),
          Image.asset('assets/brand/wordmark$suffix.png', height: size * 1.05, filterQuality: FilterQuality.medium),
        ]),
      ),
    );
  }
}

class SiteHeader extends StatelessWidget {
  const SiteHeader({super.key, this.activeSlug});
  final String? activeSlug;

  @override
  Widget build(BuildContext context) {
    final narrow = Bp.narrow(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!narrow)
          Container(
            color: AppColors.maroon,
            height: 34,
            child: Contained(Row(children: [
              Text(hindiDate(DateTime.now(), weekday: true),
                  style: AppText.meta(color: Colors.white70)),
              const Spacer(),
              const LangToggle(onDark: true),
              const SizedBox(width: 6),
              for (final (icon, tip) in const [
                (Icons.facebook, 'Facebook'),
                (Icons.camera_alt_outlined, 'Instagram'),
                (Icons.alternate_email, 'X'),
                (Icons.smart_display_outlined, 'YouTube'),
              ])
                Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Tooltip(
                      message: tip,
                      child: Icon(icon, size: 16, color: Colors.white70)),
                ),
            ])),
          ),
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(vertical: narrow ? 8 : 18),
          child: Contained(Row(children: [
            if (narrow)
              IconButton(
                tooltip: tr('मेन्यू', 'Menu'),
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            Logo(size: narrow ? 22 : 30),
            const Spacer(),
            if (!narrow) ...[
              Text(tr('मध्य भारत और देश-दुनिया की खबरें', 'News from central India and the world'),
                  style: AppText.meta()),
              const SizedBox(width: 12),
            ],
            if (narrow) ...[const LangToggle(), const SizedBox(width: 4)],
            IconButton(
              tooltip: tr('खोजें', 'Search'),
              icon: const Icon(Icons.search),
              onPressed: () =>
                  showSearch(context: context, delegate: ArticleSearch()),
            ),
          ])),
        ),
        NavBar(activeSlug: activeSlug),
      ],
    );
  }
}

class NavBar extends StatelessWidget {
  const NavBar({super.key, this.activeSlug});
  final String? activeSlug;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brand,
      height: 44,
      child: Contained(
        ValueListenableBuilder<List<NewsCategory>>(
          valueListenable: repo.categories,
          builder: (context, cats, _) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final (label, route, slug) in navItems(cats))
              Hoverable(
                onTap: () => goTo(context, route),
                builder: (h) => Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  color: slug == activeSlug
                      ? AppColors.brandDark
                      : (h ? Colors.black12 : Colors.transparent),
                  child: Text(label,
                      style: AppText.headline(15.5,
                          color: Colors.white, weight: FontWeight.w600)),
                ),
              ),
          ]),
        ),
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, this.activeSlug});
  final String? activeSlug;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ValueListenableBuilder<List<NewsCategory>>(
          valueListenable: repo.categories,
          builder: (context, cats, _) => ListView(children: [
          const Padding(padding: EdgeInsets.all(20), child: Logo()),
          for (final (label, route, slug) in navItems(cats))
            ListTile(
              title: Text(label, style: AppText.headline(17, weight: FontWeight.w600)),
              selected: slug == activeSlug,
              selectedColor: AppColors.brand,
              onTap: () {
                final nav = Navigator.of(context);
                nav.pop();
                goToNav(nav, route);
              },
            ),
        ]),
        ),
      ),
    );
  }
}

/// Rotates the breaking headlines (articles marked "breaking" in the backend).
/// Hidden while loading, on error, or when nothing is marked breaking.
class BreakingTicker extends StatefulWidget {
  const BreakingTicker({super.key});

  @override
  State<BreakingTicker> createState() => _BreakingTickerState();
}

class _BreakingTickerState extends State<BreakingTicker> {
  List<Article> _items = const [];
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await repo.breaking();
      if (!mounted || items.isEmpty) return;
      setState(() => _items = items);
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (mounted) setState(() => _i = (_i + 1) % _items.length);
      });
    } catch (_) {
      // No ticker is better than an error bar on every page.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final a = _items[_i];
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Contained(SizedBox(
        height: 42,
        child: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            color: AppColors.brand,
            child: Text(tr('ब्रेकिंग', 'Breaking'), style: AppText.label(color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                          begin: const Offset(0, 0.4), end: Offset.zero)
                      .animate(anim),
                  child: child,
                ),
              ),
              child: Hoverable(
                key: ValueKey(a.id),
                onTap: () => Navigator.pushNamed(context, '/article/${a.slug}'),
                builder: (h) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(a.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.headline(15,
                          color: h ? AppColors.brand : AppColors.ink,
                          weight: FontWeight.w600)),
                ),
              ),
            ),
          ),
        ]),
      )),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 48),
      padding: const EdgeInsets.only(top: 44, bottom: 28),
      color: AppColors.maroon,
      child: Contained(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 56, runSpacing: 32, children: [
            SizedBox(
              width: 320,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Logo(onDark: true),
                const SizedBox(height: 14),
                Text(
                  tr('मध्य प्रदेश और छत्तीसगढ़ की हलचल के साथ देश-दुनिया की बड़ी खबरें, आसान हिंदी में।', 'News from Madhya Pradesh and Chhattisgarh, plus top national and world stories, in simple Hindi.'),
                  style: AppText.body(14, color: Colors.white70),
                ),
              ]),
            ),
            _FooterCol(tr('राज्य', 'States'), [
              for (final s in ['madhya-pradesh', 'chhattisgarh'])
                (repo.categoryName(s), '/category/$s'),
            ]),
            _FooterCol(tr('विषय', 'Topics'), [
              for (final s in ['india', 'sports', 'entertainment', 'world'])
                (repo.categoryName(s), '/category/$s'),
              (tr('वीडियो', 'Videos'), '/videos'),
            ]),
            _FooterCol(tr('जानकारी', 'Information'), [
              (tr('हमारे बारे में', 'About us'), null),
              (tr('डिस्क्लेमर', 'Disclaimer'), null),
              (tr('प्राइवेसी पॉलिसी', 'Privacy policy'), null),
              (tr('संपर्क करें', 'Contact us'), null),
            ]),
          ]),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Text(tr('© 2026 मध्य केसरी. सर्वाधिकार सुरक्षित।', '© 2026 Madhya Kesari. All rights reserved.'),
              style: AppText.meta(color: Colors.white54)),
        ],
      )),
    );
  }
}

class _FooterCol extends StatelessWidget {
  const _FooterCol(this.title, this.links);
  final String title;
  final List<(String, String?)> links;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppText.headline(17, color: Colors.white)),
        const SizedBox(height: 12),
        for (final (label, route) in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Hoverable(
              onTap: route == null ? null : () => goTo(context, route),
              builder: (h) => Text(label,
                  style: AppText.body(14,
                      color: h ? Colors.white : Colors.white60)),
            ),
          ),
      ]),
    );
  }
}
