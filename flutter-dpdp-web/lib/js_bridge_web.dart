import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

String? readLocal(String key) => web.window.localStorage.getItem(key);

void writeLocal(String key, String value) {
  web.window.localStorage.setItem(key, value);
}

String originBase() {
  final loc = web.window.location;
  return '${loc.protocol}//${loc.host}';
}

void downloadBytes(String filename, List<int> bytes, String mime) {
  final data = Uint8List.fromList(bytes);
  final blob = web.Blob(
    [data.toJS].toJS,
    web.BlobPropertyBag(type: mime),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

void downloadText(String filename, String text, String mime) {
  downloadBytes(filename, text.codeUnits, mime);
}

void openUrl(String url) {
  web.window.open(url, '_blank');
}
