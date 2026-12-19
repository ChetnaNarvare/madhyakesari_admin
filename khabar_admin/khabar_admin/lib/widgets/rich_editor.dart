import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

/// Full rich-text editor for the story body (bold, italic, underline, strike,
/// clear formatting, lists, font size, heading/quote, line height, colour,
/// alignment, links, undo/redo).
///
/// It is the Jodit editor running in web/editor.html, shown inside the admin
/// page. The two talk with postMessage: the editor sends the HTML on every
/// change, and we send the saved HTML once it is ready.
class RichTextEditor extends StatefulWidget {
  const RichTextEditor({
    super.key,
    required this.initialHtml,
    required this.onChanged,
    this.placeholder = '',
    this.height = 560,
  });

  final String initialHtml;
  final ValueChanged<String> onChanged;
  final String placeholder;
  final double height;

  @override
  State<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends State<RichTextEditor> {
  static int _counter = 0;

  late final String _id;
  web.HTMLIFrameElement? _frame;
  JSFunction? _listener;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _id = 'mk-editor-${_counter++}-${DateTime.now().microsecondsSinceEpoch}';
    final src = 'editor.html?id=${Uri.encodeQueryComponent(_id)}&ph=${Uri.encodeQueryComponent(widget.placeholder)}';

    ui_web.platformViewRegistry.registerViewFactory(_id, (int viewId) {
      final frame = web.document.createElement('iframe') as web.HTMLIFrameElement;
      frame.src = src;
      frame.style.border = '0';
      frame.style.width = '100%';
      frame.style.height = '100%';
      _frame = frame;
      return frame;
    });

    _listener = _onMessage.toJS;
    web.window.addEventListener('message', _listener);
  }

  void _onMessage(web.Event event) {
    final data = (event as web.MessageEvent).data;
    if (data == null || !data.isA<JSString>()) return;
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode((data as JSString).toDart) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (msg['source'] != 'mk-editor' || msg['id'] != _id) return;

    switch (msg['type']) {
      case 'ready':
        _ready = true;
        _send(widget.initialHtml);
      case 'change':
        widget.onChanged((msg['html'] as String?) ?? '');
      case 'error':
        if (mounted) setState(() => _failed = true);
    }
  }

  void _send(String html) {
    final win = _frame?.contentWindow;
    if (win == null) return;
    final msg = jsonEncode({'source': 'mk-host', 'id': _id, 'type': 'set', 'html': html});
    win.postMessage(msg.toJS, '*'.toJS);
  }

  @override
  void didUpdateWidget(RichTextEditor old) {
    super.didUpdateWidget(old);
    // A different story was loaded into the same editor.
    if (_ready && old.initialHtml != widget.initialHtml) _send(widget.initialHtml);
  }

  @override
  void dispose() {
    final l = _listener;
    if (l != null) web.window.removeEventListener('message', l);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(children: [
        Positioned.fill(child: HtmlElementView(viewType: _id)),
        if (_failed)
          const Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Text('The editor could not load. Check your internet connection and refresh the page.',
                style: TextStyle(color: Color(0xFF9B0C23))),
          ),
      ]),
    );
  }
}
