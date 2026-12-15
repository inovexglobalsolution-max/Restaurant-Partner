import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'verification_models.dart';

abstract interface class VerificationRepository {
  Future<VerificationDraft?> loadDraft();

  Future<void> saveDraft(VerificationDraft draft);

  Future<void> clearDraft();

  Future<VerificationSubmission?> submission();

  Future<VerificationSubmission> submit(VerificationDraft draft);

  Future<int> loadWizardStep();

  Future<void> saveWizardStep(int step);

  Future<void> clearWizardStep();
}

class LocalVerificationRepository implements VerificationRepository {
  const LocalVerificationRepository();

  static const String _draftKey = 'verification_draft';
  static const String _submissionKey = 'verification_submission';
  static const String _wizardStepKey = 'verification_wizard_step';

  @override
  Future<VerificationDraft?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return VerificationDraft.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> saveDraft(VerificationDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(draft.toJson()));
  }

  @override
  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }

  @override
  Future<VerificationSubmission?> submission() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_submissionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return VerificationSubmission.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveSubmission(VerificationSubmission submission) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_submissionKey, jsonEncode(submission.toJson()));
  }

  @override
  Future<VerificationSubmission> submit(VerificationDraft draft) async {
    final submission = VerificationSubmission(
      draft: draft,
      submittedAt: DateTime.now(),
      status: VerificationStatus.pending,
    );
    await saveSubmission(submission);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
    await prefs.remove(_wizardStepKey);
    return submission;
  }

  @override
  Future<int> loadWizardStep() async {
    final prefs = await SharedPreferences.getInstance();
    final step = prefs.getInt(_wizardStepKey) ?? 0;
    if (step < 0) return 0;
    if (step > 6) return 6;
    return step;
  }

  @override
  Future<void> saveWizardStep(int step) async {
    final prefs = await SharedPreferences.getInstance();
    final clamped = step.clamp(0, 6);
    await prefs.setInt(_wizardStepKey, clamped);
  }

  @override
  Future<void> clearWizardStep() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_wizardStepKey);
  }
}
