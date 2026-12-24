import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

class PracticeResultCard extends StatelessWidget {
  final int correct, total, seconds;
  final String? warning;
  final VoidCallback onHome;
  const PracticeResultCard({
    super.key,
    required this.correct,
    required this.total,
    required this.seconds,
    required this.onHome,
    this.warning,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final accuracy = total == 0 ? 0.0 : correct / total;
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xffd9e9e5)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x18225248),
                    blurRadius: 28,
                    offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: .7, end: 1),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: SizedBox(
                    width: 124,
                    height: 124,
                    child: Stack(alignment: Alignment.center, children: [
                      Container(
                        width: 108,
                        height: 108,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xffffedb3), Color(0xffffcf64)],
                          ),
                        ),
                        child: const Icon(Icons.emoji_events_rounded,
                            size: 58, color: Color(0xffb9690e)),
                      ),
                      Positioned.fill(
                          child: CircularProgressIndicator(
                        value: accuracy,
                        strokeWidth: 5,
                        backgroundColor: const Color(0xffe5eeeb),
                        color: const Color(0xff15966e),
                      )),
                    ]),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.completed,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.normal,
                    color: Color(0xff183a38),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  accuracy == 1 ? l10n.practicePerfect : l10n.practiceFinished,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: Color(0xff546d70), fontSize: 15),
                ),
                const SizedBox(height: 22),
                Row(children: [
                  Expanded(
                      child: _ResultStat(
                    icon: Icons.check_circle_outline_rounded,
                    value: '$correct/$total',
                    label: l10n.correctAnswers,
                    color: const Color(0xff147b5d),
                    background: const Color(0xffe6f5ed),
                  )),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _ResultStat(
                    icon: Icons.track_changes_rounded,
                    value: '${(accuracy * 100).toStringAsFixed(0)}%',
                    label: l10n.accuracy,
                    color: const Color(0xff5e4ba8),
                    background: const Color(0xfff0edfc),
                  )),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _ResultStat(
                    icon: Icons.timer_outlined,
                    value:
                        '${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}',
                    label: l10n.timeLabel,
                    color: const Color(0xffa45e13),
                    background: const Color(0xfffff2dd),
                  )),
                ]),
                if (warning != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                        warning == 'history_save_failed'
                            ? L10n.of(context)!.historySaveFailed
                            : warning!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                const SizedBox(height: 22),
                SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onHome,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xff087b70),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                      ),
                      icon: const Icon(Icons.home_rounded),
                      label: Text(l10n.goHome,
                          style: TextStyle(fontWeight: FontWeight.normal)),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color, background;
  const _ResultStat(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color,
      required this.background});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        decoration: BoxDecoration(
            color: background, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 5),
          FittedBox(
              child: Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: 20,
                      fontWeight: FontWeight.normal))),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontSize: 12)),
        ]),
      );
}
