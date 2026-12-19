import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/i18n.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'data/news_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // clean URLs: /category/sports instead of /#/category/sports
  await lang.load(); // reader's saved हिंदी / English choice
  repo.loadCategories(); // nav menu updates itself when this finishes
  runApp(const NewsApp());
}

/// Lets mouse users drag horizontal lists and the shorts feed on web.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'मध्य केसरी',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scrollBehavior: AppScrollBehavior(),
      initialRoute: '/',
      onGenerateRoute: AppRouter.generate,
      onGenerateInitialRoutes: (name) =>
          [AppRouter.generate(RouteSettings(name: name))],
    );
  }
}
