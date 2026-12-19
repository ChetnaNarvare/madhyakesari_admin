import 'dart:js_interop';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../core/theme.dart';

/// Shows an article body written in the admin's rich-text editor.
///
/// Understands what the editor produces: paragraphs, headings, bold, italic,
/// underline, strike-through, text colour and highlight, font size, line
/// height, alignment, links, bullet / numbered lists and quotes.
/// Anything else (scripts, images, iframes) is ignored, so the body can never
/// run code on the site.
class RichBody extends StatelessWidget {
  const RichBody(this.html, {super.key, required this.fontSize, this.insertAfterSecond});

  final String html;
  final double fontSize;

  /// Optional widget placed after the second block (the "Also read" box).
  final Widget? insertAfterSecond;

  @override
  Widget build(BuildContext context) {
    final blocks = parseRichBody(html);
    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      children.add(Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: _blockWidget(blocks[i]),
      ));
      if (i == 1 && insertAfterSecond != null) children.add(insertAfterSecond!);
    }
    if (blocks.length < 2 && insertAfterSecond != null) children.add(insertAfterSecond!);
    return SelectionArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _blockWidget(RichBlock b) {
    final kindStyle = switch (b.kind) {
      BlockKind.h2 => AppText.headline(fontSize * 1.4, weight: FontWeight.w800),
      BlockKind.h3 => AppText.headline(fontSize * 1.22, weight: FontWeight.w700),
      BlockKind.h4 => AppText.headline(fontSize * 1.08, weight: FontWeight.w700),
      BlockKind.quote => AppText.body(fontSize * 1.05).copyWith(fontStyle: FontStyle.italic),
      _ => AppText.body(fontSize),
    };
    final base = b.lineHeight == null ? kindStyle : kindStyle.copyWith(height: b.lineHeight);

    final text = Text.rich(TextSpan(style: base, children: b.spans(base, fontSize)), textAlign: b.align);

    switch (b.kind) {
      case BlockKind.bullet:
      case BlockKind.number:
        return Padding(
          padding: EdgeInsets.only(left: 8.0 + 22.0 * b.depth),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 26,
              child: Text(b.kind == BlockKind.bullet ? '•' : '${b.number}.',
                  style: base.copyWith(fontWeight: FontWeight.w700, color: AppColors.brand)),
            ),
            Expanded(child: text),
          ]),
        );
      case BlockKind.quote:
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.brand, width: 4)),
          ),
          child: text,
        );
      default:
        return text;
    }
  }
}

enum BlockKind { p, h2, h3, h4, bullet, number, quote }

/// Inline formatting in effect for a piece of text.
class _Fmt {
  const _Fmt({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.color,
    this.background,
    this.sizePx,
    this.href,
  });

  final bool bold, italic, underline, strike;
  final Color? color, background;
  final double? sizePx;
  final String? href;

  _Fmt copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strike,
    Color? color,
    Color? background,
    double? sizePx,
    String? href,
  }) =>
      _Fmt(
        bold: bold ?? this.bold,
        italic: italic ?? this.italic,
        underline: underline ?? this.underline,
        strike: strike ?? this.strike,
        color: color ?? this.color,
        background: background ?? this.background,
        sizePx: sizePx ?? this.sizePx,
        href: href ?? this.href,
      );
}

class _Run {
  _Run(this.text, this.fmt);
  String text;
  final _Fmt fmt;
}

class RichBlock {
  RichBlock(this.kind, {this.align = TextAlign.start, this.number = 0, this.depth = 0, this.lineHeight});

  final BlockKind kind;
  TextAlign align;
  final int number;
  final int depth;
  double? lineHeight;
  final List<_Run> _runs = [];

  bool get isEmpty => _runs.every((r) => r.text.trim().isEmpty);

  void add(String text, _Fmt fmt) {
    if (text.isEmpty) return;
    // No leading spaces at the start of a block or after a line break.
    final atLineStart = _runs.isEmpty || _runs.last.text.endsWith('\n');
    if (atLineStart) text = text.trimLeft();
    // Collapse a space that follows a space.
    if (_runs.isNotEmpty && _runs.last.text.endsWith(' ') && text.startsWith(' ')) text = text.substring(1);
    if (text.isEmpty) return;
    _runs.add(_Run(text, fmt));
  }

  void lineBreak() {
    if (_runs.isEmpty) return;
    _runs.add(_Run('\n', const _Fmt()));
  }

  List<InlineSpan> spans(TextStyle base, double bodySize) {
    // Drop trailing spaces / line breaks.
    while (_runs.isNotEmpty && _runs.last.text.trim().isEmpty) {
      _runs.removeLast();
    }
    if (_runs.isNotEmpty) _runs.last.text = _runs.last.text.trimRight();

    return [
      for (final r in _runs)
        TextSpan(
          text: r.text,
          style: _style(r.fmt, base, bodySize),
          recognizer: r.fmt.href == null ? null : (TapGestureRecognizer()..onTap = () => _open(r.fmt.href!)),
          mouseCursor: r.fmt.href == null ? null : SystemMouseCursors.click,
        ),
    ];
  }

  TextStyle _style(_Fmt f, TextStyle base, double bodySize) {
    final decorations = <TextDecoration>[
      if (f.underline || f.href != null) TextDecoration.underline,
      if (f.strike) TextDecoration.lineThrough,
    ];
    double? size;
    if (f.sizePx != null) {
      // Editor sizes are for a 16px body; scale them to this screen's body size.
      size = (f.sizePx! * bodySize / 16).clamp(11.0, 64.0);
    }
    return TextStyle(
      fontWeight: f.bold ? FontWeight.w700 : null,
      fontStyle: f.italic ? FontStyle.italic : null,
      decoration: decorations.isEmpty ? null : TextDecoration.combine(decorations),
      color: f.color ?? (f.href != null ? AppColors.brand : null),
      backgroundColor: f.background,
      fontSize: size,
    );
  }
}

void _open(String href) {
  final url = href.trim();
  final lower = url.toLowerCase();
  // Only real web / mail / phone links; never javascript: and the like.
  if (!(lower.startsWith('http://') ||
      lower.startsWith('https://') ||
      lower.startsWith('mailto:') ||
      lower.startsWith('tel:') ||
      lower.startsWith('/'))) {
    return;
  }
  web.window.open(url, '_blank');
}

/// Turns editor HTML into blocks. Plain text (no tags) becomes one paragraph per line.
List<RichBlock> parseRichBody(String html) {
  var source = html.trim();
  if (source.isEmpty) return [];
  if (!source.contains('<')) {
    source = source
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .map((l) => '<p>${l.replaceAll('&', '&amp;').replaceAll('<', '&lt;')}</p>')
        .join();
  }

  final doc = web.DOMParser().parseFromString(source.toJS, 'text/html');
  final body = doc.body;
  if (body == null) return [];

  final out = <RichBlock>[];
  RichBlock? current;

  void finish() {
    final c = current;
    if (c != null && !c.isEmpty) out.add(c);
    current = null;
  }

  RichBlock ensure(BlockKind kind, TextAlign align, double? lineHeight) =>
      current ??= RichBlock(kind, align: align, lineHeight: lineHeight);

  void walk(web.Node node, _Fmt fmt, BlockKind kind, TextAlign align, double? lineHeight, int depth) {
    final children = node.childNodes;
    for (var i = 0; i < children.length; i++) {
      final child = children.item(i);
      if (child == null) continue;

      if (child.nodeType == web.Node.TEXT_NODE) {
        final raw = child.textContent ?? '';
        final text = raw.replaceAll(' ', ' ').replaceAll(RegExp(r'\s+'), ' ');
        if (text.trim().isEmpty && current == null) continue;
        ensure(kind, align, lineHeight).add(text, fmt);
        continue;
      }
      if (child.nodeType != web.Node.ELEMENT_NODE) continue;

      final el = child as web.Element;
      final tag = el.tagName.toLowerCase();
      final style = _parseStyle(el.getAttribute('style'));
      final myAlign = _align(style['text-align'] ?? el.getAttribute('align')) ?? align;
      final myLineHeight = _lineHeight(style['line-height']) ?? lineHeight;
      final myFmt = _inlineFmt(tag, style, el, fmt);

      switch (tag) {
        case 'script':
        case 'style':
        case 'iframe':
        case 'object':
        case 'embed':
        case 'img':
        case 'video':
        case 'audio':
        case 'svg':
        case 'head':
        case 'title':
          continue;
        case 'br':
          current?.lineBreak();
          continue;
        case 'hr':
          finish();
          continue;
        case 'h1':
        case 'h2':
        case 'h3':
        case 'h4':
        case 'h5':
        case 'h6':
          finish();
          final k = switch (tag) { 'h1' || 'h2' => BlockKind.h2, 'h3' => BlockKind.h3, _ => BlockKind.h4 };
          current = RichBlock(k, align: myAlign, lineHeight: myLineHeight);
          walk(el, myFmt, k, myAlign, myLineHeight, depth);
          finish();
          continue;
        case 'blockquote':
          finish();
          walk(el, myFmt, BlockKind.quote, myAlign, myLineHeight, depth);
          finish();
          continue;
        case 'ul':
        case 'ol':
          finish();
          var n = 0;
          final items = el.childNodes;
          for (var j = 0; j < items.length; j++) {
            final item = items.item(j);
            if (item == null || item.nodeType != web.Node.ELEMENT_NODE) continue;
            final li = item as web.Element;
            if (li.tagName.toLowerCase() != 'li') {
              walk(li, myFmt, kind, myAlign, myLineHeight, depth + 1);
              finish();
              continue;
            }
            n++;
            final liStyle = _parseStyle(li.getAttribute('style'));
            final liAlign = _align(liStyle['text-align']) ?? myAlign;
            current = RichBlock(tag == 'ol' ? BlockKind.number : BlockKind.bullet,
                align: liAlign, number: n, depth: depth, lineHeight: myLineHeight);
            walk(li, _inlineFmt('li', liStyle, li, myFmt), tag == 'ol' ? BlockKind.number : BlockKind.bullet, liAlign,
                myLineHeight, depth + 1);
            finish();
          }
          continue;
        case 'p':
        case 'div':
        case 'section':
        case 'article':
        case 'header':
        case 'footer':
        case 'pre':
        case 'table':
        case 'tr':
          // A paragraph inside a quote stays a quote; inside a list item it stays in the item.
          final inItem = kind == BlockKind.bullet || kind == BlockKind.number;
          if (inItem && current != null) {
            current!.lineBreak();
            walk(el, myFmt, kind, myAlign, myLineHeight, depth);
            continue;
          }
          finish();
          final k = kind == BlockKind.quote ? BlockKind.quote : BlockKind.p;
          current = RichBlock(k, align: myAlign, lineHeight: myLineHeight);
          walk(el, myFmt, k, myAlign, myLineHeight, depth);
          finish();
          continue;
        default:
          // Inline element (b, strong, i, em, u, s, a, span, font, ...).
          if (current == null && (myAlign != align || myLineHeight != lineHeight)) {
            current = RichBlock(kind, align: myAlign, lineHeight: myLineHeight);
          }
          walk(el, myFmt, kind, myAlign, myLineHeight, depth);
      }
    }
  }

  walk(body, const _Fmt(), BlockKind.p, TextAlign.start, null, 0);
  finish();
  return out;
}

_Fmt _inlineFmt(String tag, Map<String, String> style, web.Element el, _Fmt fmt) {
  var f = fmt;
  switch (tag) {
    case 'b':
    case 'strong':
      f = f.copyWith(bold: true);
    case 'i':
    case 'em':
      f = f.copyWith(italic: true);
    case 'u':
    case 'ins':
      f = f.copyWith(underline: true);
    case 's':
    case 'strike':
    case 'del':
      f = f.copyWith(strike: true);
    case 'a':
      final href = el.getAttribute('href');
      if (href != null && href.trim().isNotEmpty) f = f.copyWith(href: href.trim());
    case 'font':
      final c = _color(el.getAttribute('color'));
      if (c != null) f = f.copyWith(color: c);
  }

  final weight = style['font-weight'];
  if (weight == 'bold' || weight == 'bolder' || (int.tryParse(weight ?? '') ?? 0) >= 600) {
    f = f.copyWith(bold: true);
  }
  if (style['font-style'] == 'italic') f = f.copyWith(italic: true);
  final deco = '${style['text-decoration'] ?? ''} ${style['text-decoration-line'] ?? ''}';
  if (deco.contains('underline')) f = f.copyWith(underline: true);
  if (deco.contains('line-through')) f = f.copyWith(strike: true);
  final color = _color(style['color']);
  if (color != null) f = f.copyWith(color: color);
  final bg = _color(style['background-color'] ?? style['background']);
  if (bg != null) f = f.copyWith(background: bg);
  final size = _sizePx(style['font-size']);
  if (size != null) f = f.copyWith(sizePx: size);
  return f;
}

Map<String, String> _parseStyle(String? css) {
  final out = <String, String>{};
  if (css == null) return out;
  for (final part in css.split(';')) {
    final i = part.indexOf(':');
    if (i <= 0) continue;
    out[part.substring(0, i).trim().toLowerCase()] = part.substring(i + 1).trim().toLowerCase();
  }
  return out;
}

TextAlign? _align(String? v) => switch (v?.trim().toLowerCase()) {
      'center' => TextAlign.center,
      'right' => TextAlign.right,
      'justify' => TextAlign.justify,
      'left' => TextAlign.left,
      _ => null,
    };

double? _lineHeight(String? v) {
  if (v == null) return null;
  final n = double.tryParse(v.replaceAll(RegExp(r'[^0-9.]'), ''));
  if (n == null || n <= 0) return null;
  if (v.endsWith('px')) return null; // pixel line heights don't scale well; keep the default
  if (v.endsWith('%')) return (n / 100).clamp(1.0, 3.0);
  return n.clamp(1.0, 3.0);
}

double? _sizePx(String? v) {
  if (v == null) return null;
  final n = double.tryParse(v.replaceAll(RegExp(r'[^0-9.]'), ''));
  if (n == null || n <= 0) return null;
  if (v.endsWith('pt')) return n * 4 / 3;
  if (v.endsWith('em') || v.endsWith('rem')) return n * 16;
  if (v.endsWith('%')) return n * 16 / 100;
  if (v.endsWith('px')) return n;
  return switch (v) {
    'small' => 13,
    'large' => 20,
    'x-large' => 26,
    'xx-large' => 34,
    _ => null,
  };
}

Color? _color(String? v) {
  if (v == null) return null;
  final s = v.trim().toLowerCase();
  if (s.isEmpty || s == 'inherit' || s == 'transparent' || s == 'initial') return null;
  if (s.startsWith('#')) {
    var hex = s.substring(1);
    if (hex.length == 3) hex = hex.split('').map((c) => '$c$c').join();
    if (hex.length == 6) {
      final n = int.tryParse(hex, radix: 16);
      return n == null ? null : Color(0xFF000000 | n);
    }
    return null;
  }
  final m = RegExp(r'rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*([\d.]+)\s*)?\)').firstMatch(s);
  if (m != null) {
    final a = m.group(4) == null ? 1.0 : (double.tryParse(m.group(4)!) ?? 1.0);
    if (a == 0) return null;
    return Color.fromARGB((a * 255).round().clamp(0, 255), int.parse(m.group(1)!).clamp(0, 255),
        int.parse(m.group(2)!).clamp(0, 255), int.parse(m.group(3)!).clamp(0, 255));
  }
  return const {
    'black': Color(0xFF000000),
    'white': Color(0xFFFFFFFF),
    'red': Color(0xFFFF0000),
    'green': Color(0xFF008000),
    'blue': Color(0xFF0000FF),
    'yellow': Color(0xFFFFFF00),
    'orange': Color(0xFFFFA500),
    'gray': Color(0xFF808080),
    'grey': Color(0xFF808080),
    'purple': Color(0xFF800080),
    'maroon': Color(0xFF800000),
  }[s];
}
