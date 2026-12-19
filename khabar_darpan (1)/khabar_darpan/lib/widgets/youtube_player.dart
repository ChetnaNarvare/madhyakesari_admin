import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Plays a YouTube video inside the page with YouTube's official embed player.
/// Uses youtube-nocookie.com, YouTube's privacy-enhanced mode.
///
/// Web-only (this app is Flutter Web). Fills whatever size its parent gives it,
/// so wrap it in an AspectRatio(16 / 9).
class YouTubeEmbed extends StatelessWidget {
  const YouTubeEmbed({super.key, required this.videoId, this.autoplay = true});

  final String videoId;
  final bool autoplay;

  static final Set<String> _registered = {};

  @override
  Widget build(BuildContext context) {
    final viewType = 'youtube-embed-$videoId-${autoplay ? 'auto' : 'manual'}';
    if (_registered.add(viewType)) {
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
        final iframe = web.HTMLIFrameElement()
          ..src = 'https://www.youtube-nocookie.com/embed/$videoId'
              '?rel=0&playsinline=1${autoplay ? '&autoplay=1' : ''}'
          ..allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; '
              'gyroscope; picture-in-picture; web-share'
          ..allowFullscreen = true;
        iframe.style
          ..border = 'none'
          ..width = '100%'
          ..height = '100%';
        return iframe;
      });
    }
    return HtmlElementView(viewType: viewType);
  }
}
