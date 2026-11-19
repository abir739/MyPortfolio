import 'package:web/web.dart' as web;

/// Saves [url] to the visitor's device as [fileName] instead of opening it.
/// Works for same-origin URLs (the browser ignores `download` otherwise).
bool downloadFile(String url, String fileName) {
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  return true;
}
