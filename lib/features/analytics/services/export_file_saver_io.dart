import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<String?> saveExportFile({
  required String name,
  required Uint8List bytes,
  required String extension,
  required String mimeType,
}) async {
  final fileName = '$name.$extension';
  final selectedPath = await FilePicker.platform.saveFile(
    dialogTitle: 'Save OXRO $extension file',
    fileName: fileName,
  );

  if (selectedPath == null || selectedPath.trim().isEmpty) {
    return null;
  }

  final output = File(selectedPath);
  await output.writeAsBytes(bytes, flush: true);
  return output.path;
}
