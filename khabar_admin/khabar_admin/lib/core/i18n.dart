import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The admin panel is English only. tr() keeps the Hindi text in the code
/// (handy if Hindi is ever wanted again) but always shows the English one.
enum AppLang { hi, en }

class LangController extends ValueNotifier<AppLang> {
  LangController() : super(AppLang.en);

  static const _key = 'app_lang';

  /// Reads the reader's saved choice (call once before runApp).
  Future<void> load() async {
    value = AppLang.en; // admin panel is English only
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key); // forget any old Hindi choice
    } catch (_) {}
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
