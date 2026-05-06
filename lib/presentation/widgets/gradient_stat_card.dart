import 'package:flutter/material.dart';

class GradientStatCard extends StatelessWidget {
  const GradientStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.gradient,
    this.icon = Icons.insights_outlined,
    this.progress,
  });

  final String title;
  final String value;
  final String subtitle;
  final Gradient gradient;
  final IconData icon;

  /// Optional 0.0–1.0 progress to show a bar at the bottom.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    const onGradient = Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon,
                      color: onGradient.withValues(alpha: 0.95), size: 22),
                ),
                const Spacer(),
                Text(
                  title.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: onGradient.withValues(alpha: 0.75),
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              builder: (context, t, child) => Opacity(opacity: t, child: child),
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: onGradient,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: onGradient.withValues(alpha: 0.85),
                  ),
            ),
            if (progress != null) ...[
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: v,
                    minHeight: 5,
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
