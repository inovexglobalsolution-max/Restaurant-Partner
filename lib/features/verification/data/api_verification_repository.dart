import 'dart:convert';
import 'dart:io';

import '../../../app/api/partner_api.dart';
import 'verification_models.dart';
import 'verification_repository.dart';

class ApiVerificationRepository implements VerificationRepository {
  const ApiVerificationRepository({LocalVerificationRepository? local})
      : _local = local ?? const LocalVerificationRepository();

  final LocalVerificationRepository _local;
  static bool lastSubmitWasOffline = false;

  @override
  Future<VerificationDraft?> loadDraft() => _local.loadDraft();

  @override
  Future<void> saveDraft(VerificationDraft draft) => _local.saveDraft(draft);

  @override
  Future<void> clearDraft() => _local.clearDraft();

  @override
  Future<int> loadWizardStep() => _local.loadWizardStep();

  @override
  Future<void> saveWizardStep(int step) => _local.saveWizardStep(step);

  @override
  Future<void> clearWizardStep() => _local.clearWizardStep();

  @override
  Future<VerificationSubmission?> submission() async {
    try {
      final res = await PartnerApi.get('/partner/v1/verification');
      final raw = res.body['submission'];
      if (raw is Map<String, dynamic>) {
        final sub = VerificationSubmission.fromJson(raw);
        await _local.saveSubmission(sub);
        return sub;
      }
      if (raw is Map) {
        final sub = VerificationSubmission.fromJson(Map<String, dynamic>.from(raw));
        await _local.saveSubmission(sub);
        return sub;
      }
      return await _local.submission();
    } catch (_) {
      return await _local.submission();
    }
  }

  @override
  Future<VerificationSubmission> submit(VerificationDraft draft) async {
    try {
      final documents = <String, dynamic>{};
      for (final entry in draft.documents.entries) {
        final doc = entry.value;
        if (doc == null) continue;
        final file = File(doc.path);
        if (!await file.exists()) {
          throw PartnerApiException(
            'MISSING_FILE',
            'Missing document file. Please re-upload ${entry.key}.',
          );
        }
        final bytes = await file.readAsBytes();
        documents[entry.key] = {
          'fileName': doc.fileName,
          'mime': doc.mime,
          'base64': base64Encode(bytes),
        };
      }
      final res = await PartnerApi.post('/partner/v1/verification', {
        'draft': draft.toJson(),
        'documents': documents,
      });
      final raw = res.body['submission'];
      VerificationSubmission sub;
      if (raw is Map<String, dynamic>) {
        sub = VerificationSubmission.fromJson(raw);
      } else if (raw is Map) {
        sub = VerificationSubmission.fromJson(Map<String, dynamic>.from(raw));
      } else {
        sub = VerificationSubmission(
          draft: draft,
          submittedAt: DateTime.now().toUtc(),
          status: VerificationStatus.pending,
        );
      }
      await _local.saveSubmission(sub);
      await _local.clearDraft();
      lastSubmitWasOffline = false;
      return sub;
    } catch (_) {
      final sub = await _local.submit(draft);
      lastSubmitWasOffline = true;
      return sub;
    }
  }
}
