import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../widgets/brand.dart';
import 'articles_screen.dart';
import 'categories_screen.dart';
import 'dashboard_screen.dart';
import 'shorts_screen.dart';
import 'team_screen.dart';
import 'videos_screen.dart';
import '../core/i18n.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.build, {this.editorsOnly = false, this.adminOnly = false});
  final String label;
  final IconData icon;
  final Widget Function(void Function(int) goTo) build;
  final bool editorsOnly;
  final bool adminOnly;
}

/// Sidebar (wide screens) or drawer (phones) + the selected section.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

/// Lets other screens (e.g. the story editor after Publish) open a section, 0 = Dashboard.
void Function(int section)? openAdminSection;

class _AdminShellState extends State<AdminShell> {
  int _index = 0;
  int _visit = 0; // bumps so a section reloads even if it is already open

  List<_NavItem> _items(AdminUser user) => [
        _NavItem(tr('डैशबोर्ड', 'Dashboard'), Icons.dashboard_outlined, (goTo) => DashboardScreen(goTo: goTo)),
        _NavItem(tr('खबरें', 'Stories'), Icons.article_outlined, (_) => const ArticlesScreen()),
        _NavItem(tr('श्रेणियां', 'Categories'), Icons.folder_outlined, (_) => const CategoriesScreen(), editorsOnly: true),
        _NavItem(tr('वीडियो', 'Videos'), Icons.smart_display_outlined, (_) => const VideosScreen(), editorsOnly: true),
        _NavItem(tr('शॉर्ट्स', 'Shorts'), Icons.slow_motion_video, (_) => const ShortsScreen(), editorsOnly: true),
        _NavItem(tr('टीम', 'Team'), Icons.group_outlined, (_) => const TeamScreen(), adminOnly: true),
      ].where((i) => (!i.adminOnly || user.isAdmin) && (!i.editorsOnly || user.canPublish)).toList();

  @override
  Widget build(BuildContext context) {
    final user = session.user!;
    final items = _items(user);
    if (_index >= items.length) _index = 0;
    final wide = MediaQuery.sizeOf(context).width >= 900;

    void goTo(int i) => setState(() {
          _index = i.clamp(0, items.length - 1);
          _visit++;
        });
    openAdminSection = goTo;

    final content = KeyedSubtree(
      key: ValueKey('$_index-$_visit'), // fresh data each time a section is opened
      child: items[_index].build(goTo),
    );

    if (wide) {
      return Scaffold(
        body: Row(children: [
          SizedBox(width: 250, child: _Sidebar(items: items, index: _index, onSelect: goTo, user: user)),
          Expanded(child: content),
        ]),
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        title: const BrandLogo(size: 20, onDark: true),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.maroon,
        child: Builder(
          builder: (ctx) => _Sidebar(
            items: items,
            index: _index,
            user: user,
            onSelect: (i) {
              Navigator.pop(ctx);
              goTo(i);
            },
          ),
        ),
      ),
      body: content,
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.items, required this.index, required this.onSelect, required this.user});
  final List<_NavItem> items;
  final int index;
  final ValueChanged<int> onSelect;
  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.maroon,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 24),
          const Center(child: BrandLogo(size: 24, onDark: true)),
          const SizedBox(height: 4),
          Center(
              child: Text(tr('एडमिन पैनल', 'Admin panel'),
                  style: AppText.meta(color: Colors.white54).copyWith(letterSpacing: 2))),
          const SizedBox(height: 24),
          for (final (i, item) in items.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Material(
                color: i == index ? AppColors.brand : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(children: [
                      Icon(item.icon, color: Colors.white, size: 20),
                      const SizedBox(width: 12),
                      Text(item.label,
                          style: AppText.label(color: Colors.white).copyWith(fontSize: 15.5)),
                    ]),
                  ),
                ),
              ),
            ),
          const Spacer(),
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: AppColors.brand,
                child: Text(user.name.characters.first, style: AppText.label(color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user.name,
                      overflow: TextOverflow.ellipsis, style: AppText.label(color: Colors.white)),
                  Text(user.role.label, style: AppText.meta(color: Colors.white60)),
                ]),
              ),
              IconButton(
                tooltip: tr('लॉगआउट', 'Log out'),
                icon: const Icon(Icons.logout, color: Colors.white70),
                onPressed: () => session.logout(),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Standard scrollable page body with consistent padding and max width.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(narrow ? 16 : 28),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
  }
}
