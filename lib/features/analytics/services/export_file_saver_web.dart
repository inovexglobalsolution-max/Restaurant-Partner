import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<String?> saveExportFile({
  required String name,
  required Uint8List bytes,
  required String extension,
  required String mimeType,
}) async {
  final cleanName = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
  final fileName = '${cleanName.isEmpty ? 'OXRO_Document' : cleanName}.$extension';
  if (bytes.isEmpty) {
    throw StateError('The generated $extension file is empty.');
  }

  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final objectUrl = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = objectUrl
    ..download = fileName
    ..style.position = 'fixed'
    ..style.left = '-10000px'
    ..style.top = '0'
    ..style.width = '1px'
    ..style.height = '1px'
    ..style.opacity = '0';

  final body = web.document.body;
  if (body == null) {
    web.URL.revokeObjectURL(objectUrl);
    throw StateError('The browser document is not ready to save files.');
  }

  body.append(anchor);
  anchor.click();

  // Keep the anchor and object URL alive long enough for Chrome/Edge to begin
  // streaming the generated PDF before cleaning up the temporary resources.
  Timer(const Duration(seconds: 20), () {
    anchor.remove();
    web.URL.revokeObjectURL(objectUrl);
  });

  // Browsers do not expose the local destination path for a download.
  return fileName;
}
