import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../l10n/generated/app_localizations.dart';

/// Shared back control with a short arrow bounce before navigating.
class BounceBackButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool transparent;
  const BounceBackButton({super.key, this.onPressed, this.transparent = false});
  @override
  State<BounceBackButton> createState() => _BounceBackButtonState();
}

class _BounceBackButtonState extends State<BounceBackButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));
  bool busy = false;
  Future<void> press() async {
    if (busy) return;
    busy = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      try {
        await motion.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    if (widget.onPressed != null) {
      widget.onPressed!();
    } else {
      await Navigator.of(context).maybePop();
    }
    if (mounted) busy = false;
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: L10n.of(context)!.back,
        child: Material(
          color: widget.transparent ? Colors.transparent : Colors.white,
          shape: const CircleBorder(),
          elevation: widget.transparent ? 0 : 5,
          shadowColor: const Color(0x33000000),
          child: IconButton(
            constraints: const BoxConstraints.tightFor(width: 56, height: 56),
            tooltip: L10n.of(context)!.back,
            onPressed: press,
            icon: AnimatedBuilder(
                animation: motion,
                builder: (_, child) {
                  final dx = -5 * math.sin(motion.value * math.pi);
                  return Transform.translate(
                      offset: Offset(dx, 0), child: child);
                },
                child: const Icon(Icons.reply_rounded,
                    size: 29, color: Color(0xff707477))),
          ),
        ),
      );
}

/// Plays a quick scale pulse whenever a cell becomes correct.
class CorrectPulse extends StatefulWidget {
  final bool correct;
  final Widget child;
  const CorrectPulse({super.key, required this.correct, required this.child});
  @override
  State<CorrectPulse> createState() => _CorrectPulseState();
}

class _CorrectPulseState extends State<CorrectPulse>
    with SingleTickerProviderStateMixin {
  bool initialized = false;
  late final AnimationController controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 350));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      initialized = true;
      if (widget.correct && !MediaQuery.disableAnimationsOf(context))
        controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CorrectPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.correct &&
        !oldWidget.correct &&
        !MediaQuery.disableAnimationsOf(context)) {
      controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        child: widget.child,
        builder: (_, child) => Transform.scale(
            scale: 1 + .14 * math.sin(controller.value * math.pi),
            child: child),
      );
}

/// Non-interactive, one-shot celebration overlay. Place inside a Stack.
class CompletionCelebration extends StatefulWidget {
  final bool active;
  const CompletionCelebration({super.key, required this.active});
  @override
  State<CompletionCelebration> createState() => _CompletionCelebrationState();
}

class _CompletionCelebrationState extends State<CompletionCelebration>
    with SingleTickerProviderStateMixin {
  bool initialized = false;
  late final AnimationController controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300))
    ..addStatusListener((_) {
      if (mounted) setState(() {});
    });
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      initialized = true;
      if (widget.active && !MediaQuery.disableAnimationsOf(context))
        controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CompletionCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        !oldWidget.active &&
        !MediaQuery.disableAnimationsOf(context)) {
      controller.forward(from: 0);
    } else if (!widget.active && oldWidget.active) {
      controller.reset();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active || !controller.isAnimating)
      return const SizedBox.shrink();
    return Positioned.fill(
        child: IgnorePointer(
            child: AnimatedBuilder(
      animation: controller,
      builder: (_, __) =>
          CustomPaint(painter: _ConfettiPainter(controller.value)),
    )));
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xffffb52e),
      Color(0xff27b48c),
      Color(0xff8869e8),
      Color(0xfff27995),
      Color(0xff3d94e8)
    ];
    final random = math.Random(42);
    final paint = Paint();
    for (int i = 0; i < 48; i++) {
      final x = random.nextDouble() * size.width;
      final delay = random.nextDouble() * .25;
      final t = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final y = -20 + t * (size.height + 45);
      canvas.save();
      canvas.translate(x + math.sin(t * 8 + i) * 22, y);
      canvas.rotate(t * 7 + i);
      paint.color =
          colors[i % colors.length].withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(-3, -5, 6, 10), const Radius.circular(2)),
          paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
