import 'package:flutter/material.dart';

import '../core/nav.dart';
import '../core/theme.dart';
import '../widgets/layout.dart';
import '../core/i18n.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageShell(title: tr('पेज नहीं मिला', 'Page not found'), child: NotFoundContent());
  }
}

/// The 404 message without the page frame, for use inside other pages
/// (e.g. an article link whose story was removed).
class NotFoundContent extends StatelessWidget {
  const NotFoundContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('404', style: AppText.headline(72, color: AppColors.brand)),
          Text(tr('यह पेज मौजूद नहीं है', 'This page does not exist'), style: AppText.headline(24)),
          const SizedBox(height: 6),
          Text(tr('लिंक बदल गया हो सकता है। होम पेज से ताज़ा खबरें देखें।', 'The link may have changed. See the latest news on the home page.'),
              textAlign: TextAlign.center,
              style: AppText.body(15, color: AppColors.muted)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => goTo(context, '/'),
            child: Text(tr('होम पेज पर जाएं', 'Go to home page')),
          ),
        ]),
      ),
    );
  }
}
