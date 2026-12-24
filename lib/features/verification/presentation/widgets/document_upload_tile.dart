import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/verification_models.dart';

abstract interface class DocumentPicker {
  Future<VerificationDocument?> pick({
    required String key,
    required bool imagesOnly,
    ImageSource? source,
  });
}

class SystemDocumentPicker implements DocumentPicker {
  const SystemDocumentPicker({this.maxBytes = 5 * 1024 * 1024});

  final int maxBytes;

  @override
  Future<VerificationDocument?> pick({
    required String key,
    required bool imagesOnly,
    ImageSource? source,
  }) async {
    if (imagesOnly) {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source ?? ImageSource.gallery);
      if (picked == null) return null;
      final file = File(picked.path);
      if (!await file.exists()) return null;
      final size = await file.length();
      if (size > maxBytes) {
        throw DocumentTooLargeException(size, maxBytes);
      }
      return VerificationDocument(
        key: key,
        fileName: picked.name,
        path: picked.path,
        sizeBytes: size,
        mime: _mimeFor(picked.name),
      );
    }
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    final path = file.path;
    if (path == null) return null;
    if (file.size > maxBytes) {
      throw DocumentTooLargeException(file.size, maxBytes);
    }
    return VerificationDocument(
      key: key,
      fileName: file.name,
      path: path,
      sizeBytes: file.size,
      mime: _mimeFor(file.name),
    );
  }

  static String _mimeFor(String name) {
    final ext = name.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'application/octet-stream';
    }
  }
}

class DocumentTooLargeException implements Exception {
  const DocumentTooLargeException(this.sizeBytes, this.maxBytes);

  final int sizeBytes;
  final int maxBytes;
}

bool isImageDocument(VerificationDocument doc) {
  final mime = doc.mime.toLowerCase();
  return mime.startsWith('image/');
}

class DocumentUploadTile extends StatelessWidget {
  const DocumentUploadTile({
    super.key,
    required this.label,
    required this.docKey,
    required this.document,
    required this.onChanged,
    this.required = true,
    this.imagesOnly = true,
    this.allowMultiple = false,
    this.picker,
  });

  final String label;
  final String docKey;
  final VerificationDocument? document;
  final ValueChanged<VerificationDocument?> onChanged;
  final bool required;
  final bool imagesOnly;
  final bool allowMultiple;
  final DocumentPicker? picker;

  Future<void> _pick(BuildContext context) async {
    var source = ImageSource.gallery;
    if (imagesOnly) {
      final choice = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: const Color(0xFF10294C),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        builder: (sheetContext) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: OxroColors.orangeLight,
                ),
                title: const Text(
                  'Take a Photo',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: OxroColors.orangeLight,
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (choice == null) return;
      source = choice;
    }
    if (!context.mounted) return;
    try {
      final picked = await (picker ?? const SystemDocumentPicker()).pick(
        key: docKey,
        imagesOnly: imagesOnly && !allowMultiple,
        source: source,
      );
      if (picked != null) onChanged(picked);
    } on DocumentTooLargeException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'File too large — ${(e.sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB (max 5 MB)',
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not pick the file. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = document;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFE8DCC9),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 6),
            if (required)
              const Text(
                '*',
                style: TextStyle(
                  color: OxroColors.orangeLight,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              )
            else
              const Text(
                '(Optional)',
                style: TextStyle(
                  color: Color(0xFF8FA9CC),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x0FFFFFFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0x59FF6A00),
                style: BorderStyle.solid,
                width: 1.2,
              ),
            ),
            child: doc == null
                ? const _EmptyPicker()
                : _DocumentPreview(
                    document: doc,
                    onRemove: () => onChanged(null),
                  ),
          ),
        ),
      ],
    );
  }
}

class _EmptyPicker extends StatelessWidget {
  const _EmptyPicker();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Icon(
            Icons.add_a_photo_outlined,
            color: OxroColors.orangeLight,
            size: 30,
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap to upload — JPG, PNG',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE8DCC9),
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Max 5 MB',
            style: TextStyle(
              color: Color(0xFF8FA9CC),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({required this.document, required this.onRemove});

  final VerificationDocument document;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isImage = isImageDocument(document);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 64,
            height: 64,
            child: isImage
                ? Image.file(
                    File(document.path),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const _FileIcon(),
                  )
                : const _FileIcon(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                document.fileName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${(document.sizeBytes / 1024).toStringAsFixed(0)} KB  ·  ${document.mime.split('/').last.toUpperCase()}',
                style: const TextStyle(
                  color: Color(0xFF8FA9CC),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.close_rounded,
            color: Color(0xFFE8DCC9),
            size: 20,
          ),
          onPressed: onRemove,
          tooltip: 'Remove file',
        ),
      ],
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF132748),
      child: const Icon(
        Icons.picture_as_pdf_outlined,
        color: OxroColors.orangeLight,
        size: 30,
      ),
    );
  }
}
