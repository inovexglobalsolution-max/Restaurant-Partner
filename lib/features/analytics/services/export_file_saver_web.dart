import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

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

  final blob = html.Blob(<Object>[bytes], mimeType);
  final objectUrl = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: objectUrl)
    ..download = fileName
    ..style.position = 'fixed'
    ..style.left = '-10000px'
    ..style.top = '0'
    ..style.width = '1px'
    ..style.height = '1px'
    ..style.opacity = '0';

  final body = html.document.body;
  if (body == null) {
    html.Url.revokeObjectUrl(objectUrl);
    throw StateError('The browser document is not ready to save files.');
  }

  body.append(anchor);
  anchor.click();

  // Keep the anchor and object URL alive long enough for Chrome/Edge to begin
  // streaming the generated PDF before cleaning up the temporary resources.
  Timer(const Duration(seconds: 20), () {
    anchor.remove();
    html.Url.revokeObjectUrl(objectUrl);
  });

  // Browsers do not expose the local destination path for a download.
  return fileName;
}
