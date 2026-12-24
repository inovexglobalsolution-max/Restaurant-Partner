import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'invoice_file_saver_stub.dart'
    if (dart.library.io) 'invoice_file_saver_io.dart';

enum InvoiceSaveStatus { saved, cancelled, failed }

class InvoiceSaveResult {
  const InvoiceSaveResult(this.status, {this.path});

  final InvoiceSaveStatus status;
  final String? path;
}

class InvoiceFileSaver {
  static Future<InvoiceSaveResult> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: 'Save invoice PDF',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        bytes: bytes,
      );
      if (saved == null) return const InvoiceSaveResult(InvoiceSaveStatus.cancelled);

      final looksLikePath = !saved.startsWith('content:') && (saved.contains(':\\') || saved.contains('/'));
      if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android && looksLikePath) {
        await writeInvoiceBytes(saved, bytes);
      }

      return InvoiceSaveResult(InvoiceSaveStatus.saved, path: saved);
    } catch (_) {
      return const InvoiceSaveResult(InvoiceSaveStatus.failed);
    }
  }
}
