import 'package:flutter/material.dart';

import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/game_motion.dart';

class GameFrame extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color accent, background;
  final Widget child;
  final List<Widget> actions;
  final bool celebrate;
  final double horizontalPadding;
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
    this.horizontalPadding = 18,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        backgroundColor: background,
        body: Stack(children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                      horizontalPadding, 10, horizontalPadding, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              Color.lerp(Colors.white, accent, .10)!
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border:
                              Border.all(color: accent.withValues(alpha: .18)),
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
                                  Text(title,
                                      style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.normal,
                                          color: accent)),
                                  Text(subtitle,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.normal,
                                          color: Color(0xff193442))),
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
          ),
          CompletionCelebration(active: celebrate)
        ]),
      );
}

class GameCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const GameCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xffdce9e5)),
        ),
        child: child,
      );
}
