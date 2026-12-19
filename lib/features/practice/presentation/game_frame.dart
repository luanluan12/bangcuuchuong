import 'package:flutter/material.dart';
import '../../../core/widgets/game_motion.dart';

class GameFrame extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color accent, background;
  final Widget child;
  final List<Widget> actions;
  final bool celebrate;
  const GameFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.background,
    required this.child,
    this.actions = const [],
    this.celebrate = false,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: background,
    body: Stack(children: [SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: Alignment.centerLeft, child: BounceBackButton()),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(icon, color: accent, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: TextStyle(fontSize: 20,
                                fontWeight: FontWeight.w900, color: accent)),
                            Text(subtitle, style: const TextStyle(fontSize: 14,
                                fontWeight: FontWeight.w700, color: Color(0xff193442))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                child,
                if (actions.isNotEmpty) Wrap(children: actions),
              ],
            ),
          ),
        ),
      ),
    ), CompletionCelebration(active: celebrate)]),
  );
}

class GameCard extends StatelessWidget {
  final Widget child;
  const GameCard({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xffdce9e5)),
    ),
    child: child,
  );
}
