import 'package:flutter/material.dart';

/// Reusable animated capacity / occupancy progress bar.
class EventCapacityBar extends StatelessWidget {
  const EventCapacityBar({
    super.key,
    required this.checkedIn,
    required this.capacity,
    this.showLabel = true,
  });

  final int checkedIn;
  final int capacity;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = capacity <= 0 ? 0.0 : (checkedIn / capacity).clamp(0.0, 1.0);
    final pct = (ratio * 100).round();
    final Color barColor;
    if (ratio >= 0.95) {
      barColor = const Color(0xFFC62828);
    } else if (ratio >= 0.70) {
      barColor = const Color(0xFFF9A825);
    } else {
      barColor = const Color(0xFF2E7D32);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel && capacity > 0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$checkedIn / $capacity checked in',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                '$pct%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: barColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        if (capacity > 0)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: barColor,
                backgroundColor: barColor.withValues(alpha: 0.15),
              ),
            ),
          ),
      ],
    );
  }
}
