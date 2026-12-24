import 'dart:io';
import 'dart:typed_data';

Future<void> writeInvoiceBytes(String path, Uint8List bytes) =>
    File(path).writeAsBytes(bytes, flush: true);
