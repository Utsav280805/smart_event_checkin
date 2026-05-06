import 'package:flutter/material.dart';

import '../../core/crowd_status.dart';

class CrowdStatusChip extends StatelessWidget {
  const CrowdStatusChip({super.key, required this.status});

  final CrowdStatus status;

  IconData get _icon => switch (status) {
        CrowdStatus.safe => Icons.check_circle_outline_rounded,
        CrowdStatus.moderate => Icons.warning_amber_rounded,
        CrowdStatus.full => Icons.block_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = status.resolveColor(scheme);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: Chip(
        avatar: Icon(_icon, size: 16, color: color),
        label: Text(status.label),
        side: BorderSide(color: color.withValues(alpha: 0.4)),
        backgroundColor: color.withValues(alpha: 0.1),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
