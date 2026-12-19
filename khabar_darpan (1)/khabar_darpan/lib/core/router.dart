import 'package:flutter/material.dart';

import '../screens/article_screen.dart';
import '../screens/category_screen.dart';
import '../screens/home_screen.dart';
import '../screens/not_found_screen.dart';
import '../screens/shorts_screen.dart';
import '../screens/video_screens.dart';

/// URL map:
///   /                     home
///   /category/:slug       category listing
///   /article/:id          article detail
///   /videos               video listing
///   /video/:id            video detail
///   /shorts[/:articleId]  vertical shorts feed
class AppRouter {
  static Route<dynamic> generate(RouteSettings settings) {
    final seg = Uri.parse(settings.name ?? '/')
        .pathSegments
        .where((s) => s.isNotEmpty)
        .toList();

    Widget page;
    if (seg.isEmpty) {
      page = const HomeScreen();
    } else if (seg[0] == 'category' && seg.length > 1) {
      page = CategoryScreen(slug: seg[1]);
    } else if (seg[0] == 'article' && seg.length > 1) {
      page = ArticleScreen(id: seg[1]);
    } else if (seg[0] == 'videos') {
      page = const VideoListScreen();
    } else if (seg[0] == 'video' && seg.length > 1) {
      page = VideoDetailScreen(id: seg[1]);
    } else if (seg[0] == 'shorts') {
      page = ShortsScreen(initialId: seg.length > 1 ? seg[1] : null);
    } else {
      page = const NotFoundScreen();
    }

    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    );
  }
}
