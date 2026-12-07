import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/config/demo_config.dart';
import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../dashboard/presentation/screens/home_dashboard_screen.dart';
import '../../data/verification_models.dart';
import '../../data/verification_repository.dart';
import '../steps/address_step.dart';
import '../steps/bank_step.dart';
import '../steps/legal_docs_step.dart';
import '../steps/owner_step.dart';
import '../steps/photos_step.dart';
import '../steps/restaurant_step.dart';
import '../steps/review_step.dart';
import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';
import '../widgets/step_progress_indicator.dart';
import '../wizard/wizard_controller.dart';
import 'documentation_status_screen.dart';

class DocumentationVerificationScreen extends StatefulWidget {
  const DocumentationVerificationScreen({
    super.key,
    VerificationRepository? repository,
    this._picker,
  }) : _repository = repository ?? const LocalVerificationRepository();

  final VerificationRepository _repository;
  final DocumentPicker? _picker;

  @override
  State<DocumentationVerificationScreen> createState() =>
      _DocumentationVerificationScreenState();
}

class _DocumentationVerificationScreenState
    extends State<DocumentationVerificationScreen> {
  static const List<String> stepLabels = [
    'Restaurant',
    'Owner',
    'Photos',
    'Documents',
    'Bank',
    'Address',
    'Review',
  ];

  late final VerificationWizardController _wiz;
  final List<GlobalKey<FormState>> _stepKeys =
      List.generate(7, (_) => GlobalKey<FormState>());

  int _step = 0;
  bool _submitting = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _wiz = VerificationWizardController(onChanged: () => setState(() {}));
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final draft = await widget._repository.loadDraft();
    final step = await widget._repository.loadWizardStep();
    if (!mounted) return;
    setState(() {
      _wiz.fillFrom(draft ?? VerificationDraft());
      _step = step;
      _loaded = true;
    });
  }

  Future<void> _saveProgress() async {
    await widget._repository.saveDraft(_wiz.readDraft());
    await widget._repository.saveWizardStep(_step);
  }

  String? _stepTitle(int step) => switch (step) {
    0 => 'STEP 1 OF 7',
    1 => 'STEP 2 OF 7',
    2 => 'STEP 3 OF 7',
    3 => 'STEP 4 OF 7',
    4 => 'STEP 5 OF 7',
    5 => 'STEP 6 OF 7',
    _ => 'STEP 7 OF 7',
  };

  Future<void> _next() async {
    if (!kDemoSkipVerificationValidation) {
      final key = _stepKeys[_step];
      final form = key.currentState;
      if (form != null && !form.validate()) return;

      if (_step == 3) {
        final missing = _wiz.missingDocumentsFor({
          'gst_cert',
          'fssai_cert',
          'registration_cert',
          'pan_doc',
        });
        if (missing.isNotEmpty) {
          _showSnack('Upload missing documents:\n- ${missing.join('\n- ')}');
          return;
        }
      }
    }

    await _saveProgress();
    if (!mounted) return;
    setState(() => _step = (_step + 1).clamp(0, stepLabels.length - 1));
    await widget._repository.saveWizardStep(_step);
  }

  Future<void> _back() async {
    if (_step == 0) {
      await _saveProgress();
      if (!mounted) return;
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _step -= 1);
    await widget._repository.saveWizardStep(_step);
  }

  Future<void> _goToStep(int step) async {
    setState(() => _step = step);
    await widget._repository.saveWizardStep(_step);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!kDemoSkipVerificationValidation) {
      final summary = _wiz.reviewSummary();
      final firstIncomplete = summary.indexWhere((s) => !s.complete);
      if (firstIncomplete != -1) {
        setState(() => _step = firstIncomplete);
        _showSnack(
          'Please complete ${summary[firstIncomplete].title} first — '
          '${summary[firstIncomplete].issues.length} item(s) missing.',
        );
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      final submission = await widget._repository.submit(_wiz.readDraft());
      if (!mounted) return;
      replaceAllWith(
        context,
        kDemoSubmitToDashboard
            ? const HomeDashboardScreen()
            : DocumentationStatusScreen(submission: submission),
      );
    } catch (_) {
      if (!mounted) return;
      _showSnack('Could not submit. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _wiz.dispose();
    super.dispose();
  }

  Widget _stepBody(double width) {
    final picker = widget._picker;
    switch (_step) {
      case 0:
        return RestaurantStep(wiz: _wiz, width: width, formKey: _stepKeys[0]);
      case 1:
        return OwnerStep(
          wiz: _wiz,
          width: width,
          formKey: _stepKeys[1],
          picker: picker,
        );
      case 2:
        return PhotosStep(wiz: _wiz, width: width, picker: picker);
      case 3:
        return LegalDocsStep(
          wiz: _wiz,
          width: width,
          formKey: _stepKeys[3],
          picker: picker,
        );
      case 4:
        return BankStep(
          wiz: _wiz,
          width: width,
          formKey: _stepKeys[4],
          picker: picker,
        );
      case 5:
        return AddressStep(
          wiz: _wiz,
          width: width,
          formKey: _stepKeys[5],
          picker: picker,
        );
      default:
        return ReviewStep(wiz: _wiz, onEditStep: _goToStep);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        backgroundColor: Color(0xFF051D47),
        body: Center(
          child: CircularProgressIndicator(color: OxroColors.orange),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF051D47),
      body: PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) unawaited(_saveProgress());
        },
        child: Column(
          children: [
            VerificationHeader(
              onBack: () => unawaited(_back()),
              stepLabel: _stepTitle(_step),
            ),
            StepProgressIndicator(currentStep: _step, labels: stepLabels),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth > 900
                      ? 900.0
                      : constraints.maxWidth;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            final slide = Tween<Offset>(
                              begin: const Offset(0.06, 0),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: slide,
                                child: child,
                              ),
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey<int>(_step),
                            child: _stepBody(width),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            _BottomBar(
              isFirst: _step == 0,
              isReview: _step == stepLabels.length - 1,
              submitting: _submitting,
              onBack: () => unawaited(_back()),
              onNext: () => unawaited(_next()),
              onSubmit: () => unawaited(_submit()),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.isFirst,
    required this.isReview,
    required this.submitting,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
  });

  final bool isFirst;
  final bool isReview;
  final bool submitting;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A2140),
        border: Border(top: BorderSide(color: Color(0x1AFFFFFF))),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 18,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              if (!isFirst) ...[
                Expanded(
                  flex: 3,
                  child: OutlinedButton(
                    onPressed: submitting ? null : onBack,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0x33FFFFFF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_rounded, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'BACK',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: isFirst ? 1 : 5,
                child: _GradientButton(
                  label: isReview ? 'SUBMIT FOR VERIFICATION' : 'NEXT',
                  icon: isReview
                      ? Icons.verified_rounded
                      : Icons.arrow_forward_rounded,
                  loading: submitting,
                  onPressed: submitting ? null : (isReview ? onSubmit : onNext),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.icon,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: OxroColors.orangeGradient,
        boxShadow: const [
          BoxShadow(
            color: Color(0x59FF6A00),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, size: 19),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              fontSize: 13.5,
            ),
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }
}
