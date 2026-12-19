import 'package:flutter/material.dart';

import '../core/i18n.dart';
import '../core/theme.dart';

/// "हिं | EN" switch shown in the top-right corner.
class LangToggle extends StatelessWidget {
  const LangToggle({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLang>(
      valueListenable: lang,
      builder: (context, current, _) {
        Widget option(AppLang value, String label, String tip) {
          final selected = current == value;
          return Tooltip(
            message: tip,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => lang.set(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: selected ? AppColors.brand : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(label,
                    style: AppText.label(
                        color: selected ? Colors.white : (onDark ? Colors.white70 : AppColors.ink))),
              ),
            ),
          );
        }

        return Semantics(
          label: 'Language / भाषा',
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: onDark ? Colors.white30 : AppColors.line),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              option(AppLang.hi, 'हिं', 'हिंदी'),
              option(AppLang.en, 'EN', 'English'),
            ]),
          ),
        );
      },
    );
  }
}
