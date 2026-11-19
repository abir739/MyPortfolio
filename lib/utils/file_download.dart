// Picks the right implementation: a real browser download on web,
// and a no-op (returns false) on other platforms.
export 'file_download_stub.dart'
    if (dart.library.js_interop) 'file_download_web.dart';
