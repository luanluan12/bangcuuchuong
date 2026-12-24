import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

enum GameResultAction { replay, close }

Future<GameResultAction?> showGameResultDialog(
  BuildContext context, {
  required bool won,
  String? title,
  String? description,
}) =>
    showDialog<GameResultAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameResultDialog(
        won: won,
        title: title,
        description: description,
      ),
    );

class GameResultDialog extends StatelessWidget {
  final bool won;
  final String? title, description;
  const GameResultDialog({
    super.key,
    required this.won,
    this.title,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final accent = won ? const Color(0xff15966e) : const Color(0xff7358b6);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .65, end: 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: .14),
                  ),
                  child: Icon(
                      won ? Icons.emoji_events_rounded : Icons.favorite_rounded,
                      size: 49,
                      color: accent),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                  title ??
                      (won
                          ? L10n.of(context)!.gameWon
                          : L10n.of(context)!.gameNotWon),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.normal,
                      color: accent)),
              const SizedBox(height: 8),
              Text(
                  description ??
                      (won
                          ? L10n.of(context)!.gameWonBody
                          : L10n.of(context)!.gameLostBody),
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: () =>
                        Navigator.pop(context, GameResultAction.replay),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(L10n.of(context)!.playAgain),
                  )),
              TextButton(
                onPressed: () => Navigator.pop(context, GameResultAction.close),
                child: Text(L10n.of(context)!.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
