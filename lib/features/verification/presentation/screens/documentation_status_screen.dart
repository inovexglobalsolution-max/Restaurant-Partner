import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/verification_models.dart';
import '../../data/verification_repository.dart';
import '../../data/api_verification_repository.dart';
import '../widgets/status_pill.dart';
import 'documentation_verification_screen.dart';

class DocumentationStatusScreen extends StatefulWidget {
  const DocumentationStatusScreen({super.key, this.submission, this.repository});
  final VerificationRepository? repository;

  final VerificationSubmission? submission;

  @override
  State<DocumentationStatusScreen> createState() =>
      _DocumentationStatusScreenState();
}

class _DocumentationStatusScreenState extends State<DocumentationStatusScreen> {
  VerificationSubmission? _submission;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _submission = widget.submission;
    if (_submission != null) {
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final repo = widget.repository ?? const ApiVerificationRepository();
    final submission = await repo.submission();
    if (!mounted) return;
    setState(() {
      _submission = submission;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final submission = _submission;
    return Scaffold(
      backgroundColor: const Color(0xFF051D47),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: OxroColors.orange),
              )
            : submission == null
            ? _NotSubmitted(
                onStart: () => replaceScreen(
                  context,
                  const DocumentationVerificationScreen(),
                ),
              )
            : _Details(
                submission: submission,
                onEdit: () => replaceScreen(
                  context,
                  const DocumentationVerificationScreen(),
                ),
              ),
      ),
    );
  }
}

class _NotSubmitted extends StatelessWidget {
  const _NotSubmitted({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, minHeight: 0),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0x1FFF6A00),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  size: 46,
                  color: OxroColors.orangeLight,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Not Submitted Yet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Submit your restaurant documents to get verified and start accepting orders.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFA9BDD6),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: OxroColors.orangeGradient,
                  ),
                  child: FilledButton(
                    onPressed: onStart,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size.fromHeight(56),
                    ),
                    child: const Text('Start Documentation Verification'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.submission, required this.onEdit});

  final VerificationSubmission submission;
  final VoidCallback onEdit;

  String _mask(String value) {
    if (value.length <= 4) return '••••';
    return '${'•' * (value.length - 4)}${value.substring(value.length - 4)}';
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final d = submission.draft;
    final status = submission.status;
    final approved = status == VerificationStatus.approved;
    final canEdit =
        status == VerificationStatus.rejected ||
        status == VerificationStatus.resubmissionRequired ||
        status == VerificationStatus.notSubmitted;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'Documentation Status',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StatusPill(status: status),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: approved
                    ? const Color(0x2216A34A)
                    : const Color(0x1FFF6A00),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: approved
                      ? const Color(0x4D4ADE80)
                      : const Color(0x40FF6A00),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    approved
                        ? Icons.verified_rounded
                        : Icons.hourglass_top_rounded,
                    size: 52,
                    color: approved
                        ? const Color(0xFF4ADE80)
                        : OxroColors.orangeLight,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    approved
                        ? 'Documentation Verified Successfully'
                        : 'Your documents are currently under review',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: approved ? const Color(0xFF4ADE80) : Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFA9BDD6),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                  if (submission.remarks != null &&
                      submission.remarks!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x1A000000),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Reviewer note: ${submission.remarks}',
                        style: const TextStyle(
                          color: Color(0xFFFFE4D0),
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Submission Details',
              style: TextStyle(
                color: Color(0xFFE8DCC9),
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            _infoRow('Restaurant Name', d.restaurantName),
            _infoRow('Submitted On', _formatDate(submission.submittedAt)),
            _infoRow('Owner', d.ownerName),
            _infoRow('Contact', d.contact),
            _infoRow('Email', d.email),
            _infoRow('GSTIN', d.gstNumber),
            _infoRow('FSSAI No', d.fssaiNumber),
            _infoRow('PAN', d.panNumber),
            _infoRow('Account', _mask(d.accountNumber)),
            const SizedBox(height: 16),
            const Text(
              'Submitted Documents',
              style: TextStyle(
                color: Color(0xFFE8DCC9),
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in d.documents.entries)
              if (entry.value != null)
                _docRow(
                  entry.value!.fileName,
                  _formatSize(entry.value!.sizeBytes),
                ),
            const SizedBox(height: 22),
            if (canEdit)
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: OxroColors.orangeGradient,
                  ),
                  child: FilledButton(
                    onPressed: onEdit,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size.fromHeight(56),
                    ),
                    child: const Text('Update Documents'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF8FA9CC),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                color: Color(0xFFF7F1E8),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _docRow(String name, String size) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(
            Icons.description_outlined,
            size: 18,
            color: OxroColors.orangeLight,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFF7F1E8),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            size,
            style: const TextStyle(
              color: Color(0xFF8FA9CC),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
