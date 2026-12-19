import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Interface language: Hindi (default) or English.
/// Only menus, buttons and messages change; news content stays as written.
enum AppLang { hi, en }

class LangController extends ValueNotifier<AppLang> {
  LangController() : super(AppLang.hi);

  static const _key = 'app_lang';

  /// Reads the reader's saved choice (call once before runApp).
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = prefs.getString(_key) == 'en' ? AppLang.en : AppLang.hi;
    } catch (_) {
      // No saved choice: stay on Hindi.
    }
  }

  Future<void> set(AppLang lang) async {
    if (lang == value) return;
    value = lang;
    _rebuildAll();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, lang.name);
    } catch (_) {}
  }

  void toggle() => set(value == AppLang.hi ? AppLang.en : AppLang.hi);

  /// Redraws every screen so all labels switch at once, without losing
  /// what's on screen (open pages, half-written forms).
  static void _rebuildAll() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
  }
}

/// The app-wide language setting.
final lang = LangController();

bool get isEnglish => lang.value == AppLang.en;

/// Picks the label for the current language: tr('खबरें', 'News').
String tr(String hi, String en) => isEnglish ? en : hi;
