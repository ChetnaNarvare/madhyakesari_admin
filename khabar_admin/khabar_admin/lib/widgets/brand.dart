import 'package:flutter/material.dart';

/// Madhya Kesari logo: pen mark + Hindi wordmark. White version on dark backgrounds.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 24, this.onDark = false});
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final suffix = onDark ? '_white' : '';
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/brand/pen$suffix.png', height: size * 1.9, filterQuality: FilterQuality.medium),
      SizedBox(width: size * 0.3),
      Image.asset('assets/brand/wordmark$suffix.png', height: size * 1.05, filterQuality: FilterQuality.medium),
    ]);
  }
}
