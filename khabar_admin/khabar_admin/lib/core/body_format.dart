/// The article editor uses simple text with a few markers; the backend stores HTML.
///
///   ## उपशीर्षक      -> <h2>
///   - सूची का बिंदु    -> <ul><li>
///   > उद्धरण          -> <blockquote>
///   **मोटा**         -> <strong>
///   any other line   -> <p>
///
/// Every non-empty line is its own paragraph, so text pasted from WhatsApp or Word keeps its paragraphs.

String bodyToHtml(String text) {
  final out = StringBuffer();
  var inList = false;
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final isItem = line.startsWith('- ') || line.startsWith('• ');
    if (isItem && !inList) {
      out.write('<ul>');
      inList = true;
    } else if (!isItem && inList) {
      out.write('</ul>');
      inList = false;
    }
    if (isItem) {
      out.write('<li>${_inline(line.substring(2).trim())}</li>');
    } else if (line.startsWith('## ')) {
      out.write('<h2>${_inline(line.substring(3).trim())}</h2>');
    } else if (line.startsWith('> ')) {
      out.write('<blockquote>${_inline(line.substring(2).trim())}</blockquote>');
    } else {
      out.write('<p>${_inline(line)}</p>');
    }
  }
  if (inList) out.write('</ul>');
  return out.toString();
}

String htmlToBody(String html) {
  if (html.trim().isEmpty) return '';
  var s = html
      .replaceAll(RegExp(r'<h[1-6][^>]*>', caseSensitive: false), '\n## ')
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n- ')
      .replaceAll(RegExp(r'<blockquote[^>]*>', caseSensitive: false), '\n> ')
      .replaceAll(RegExp(r'</?(strong|b)>', caseSensitive: false), '**')
      .replaceAll(RegExp(r'<br\s*/?>|</p>|</h[1-6]>|</li>|</blockquote>|<p[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  s = s
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
  return s
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && l != '##' && l != '-' && l != '>')
      .join('\n\n');
}

String _inline(String text) {
  final escaped = text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
  return escaped.replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => '<strong>${m[1]}</strong>');
}

int wordCount(String text) =>
    text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty && w != '##' && w != '-' && w != '>').length;
