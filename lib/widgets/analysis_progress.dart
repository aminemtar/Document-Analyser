import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import '../l10n/tr_text.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'motion.dart';

/// Shown while an analysis runs. The steps move on every couple of seconds and
/// stay on the last one until the result arrives, so a long wait shows what
/// the app is doing instead of a bare spinner.
class AnalysisProgress extends StatefulWidget {
  const AnalysisProgress({super.key});

  @override
  State<AnalysisProgress> createState() => _AnalysisProgressState();
}

class _AnalysisProgressState extends State<AnalysisProgress> {
  static const _steps = [
    'Reading your document',
    'Finding key details',
    'Checking risks',
    'Looking for dates and amounts',
  ];
  int _active = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (_active < _steps.length - 1 && mounted) setState(() => _active++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.surfaceTint,
          borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        for (var i = 0; i < _steps.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 10),
            child: Row(children: [
              SizedBox(
                  width: 22,
                  height: 22,
                  child: AnimatedSwitcher(
                    duration: Motion.of(context, Motion.fast),
                    child: i < _active
                        ? Icon(Icons.check_circle_rounded,
                            key: ValueKey('done$i'),
                            color: AppColors.success,
                            size: 22)
                        : i == _active
                            ? Padding(
                                key: ValueKey('now$i'),
                                padding: const EdgeInsets.all(3),
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.4, color: blue))
                            : Icon(Icons.circle_outlined,
                                key: ValueKey('todo$i'),
                                color: muted.withValues(alpha: .6),
                                size: 20),
                  )),
              const SizedBox(width: 12),
              Expanded(
                  child: AnimatedDefaultTextStyle(
                      duration: Motion.of(context, Motion.fast),
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              i == _active ? FontWeight.w700 : FontWeight.w600,
                          color: i <= _active ? navy : muted),
                      child: Text(_steps[i]))),
            ]),
          ),
      ]),
    );
  }
}
