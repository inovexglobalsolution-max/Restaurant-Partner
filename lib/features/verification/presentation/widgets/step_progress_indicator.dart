import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({
    super.key,
    required this.currentStep,
    required this.labels,
  });

  final int currentStep;
  final List<String> labels;

  int get _total => labels.length;

  @override
  Widget build(BuildContext context) {
    final percent = ((currentStep + 1) / _total * 100).round();
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A2140),
        border: Border(bottom: BorderSide(color: Color(0x1AFFFFFF))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 720) {
            return _WideStepper(
              currentStep: currentStep,
              labels: labels,
              percent: percent,
            );
          }
          return _CompactIndicator(
            currentStep: currentStep,
            label: labels[currentStep],
            total: _total,
            percent: percent,
          );
        },
      ),
    );
  }
}

class _CompactIndicator extends StatelessWidget {
  const _CompactIndicator({
    required this.currentStep,
    required this.label,
    required this.total,
    required this.percent,
  });

  final int currentStep;
  final String label;
  final int total;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: OxroColors.orangeGradient,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'STEP ${currentStep + 1} OF $total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '$percent%',
              style: const TextStyle(
                color: OxroColors.orangeLight,
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (currentStep + 1) / total),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: const Color(0x1AFFFFFF),
              valueColor: const AlwaysStoppedAnimation(OxroColors.orange),
            ),
          ),
        ),
      ],
    );
  }
}

class _WideStepper extends StatelessWidget {
  const _WideStepper({
    required this.currentStep,
    required this.labels,
    required this.percent,
  });

  final int currentStep;
  final List<String> labels;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          _StepDot(
            index: i,
            label: labels[i],
            state: i < currentStep
                ? _DotState.done
                : i == currentStep
                ? _DotState.current
                : _DotState.upcoming,
          ),
          if (i < labels.length - 1) Expanded(child: _Connector(filled: i < currentStep)),
        ],
        const SizedBox(width: 14),
        SizedBox(
          width: 46,
          child: Text(
            '$percent%',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: OxroColors.orangeLight,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

enum _DotState { done, current, upcoming }

class _StepDot extends StatelessWidget {
  const _StepDot({required this.index, required this.label, required this.state});

  final int index;
  final String label;
  final _DotState state;

  @override
  Widget build(BuildContext context) {
    final done = state == _DotState.done;
    final current = state == _DotState.current;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: current ? 34 : 28,
          height: current ? 34 : 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: done || current ? OxroColors.orangeGradient : null,
            color: done || current ? null : const Color(0x141F2E4C),
            border: Border.all(
              color: done || current ? Colors.transparent : const Color(0x26FFFFFF),
              width: 1.4,
            ),
            boxShadow: current
                ? const [
                    BoxShadow(
                      color: Color(0x66FF6A00),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
              : Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: current ? Colors.white : const Color(0xFF8FA9CC),
                    fontSize: current ? 13.5 : 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 72,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: current
                  ? Colors.white
                  : done
                  ? const Color(0xFFE8DCC9)
                  : const Color(0xFF7288A6),
              fontSize: 9,
              fontWeight: current ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: filled ? 1 : 0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 3,
            backgroundColor: const Color(0x1AFFFFFF),
            valueColor: const AlwaysStoppedAnimation(OxroColors.orange),
          ),
        ),
      ),
    );
  }
}
