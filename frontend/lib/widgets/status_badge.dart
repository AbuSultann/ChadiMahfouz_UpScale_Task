import 'package:flutter/material.dart';

import '../models/lead_status.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final LeadStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(status);
    return Semantics(
      label: 'Status: ${status.displayName}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colors.foreground,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                status.displayName,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _StatusColors _colors(LeadStatus status) => switch (status) {
    LeadStatus.newLead => const _StatusColors(
      background: Color(0xFFEEF2FF),
      border: Color(0xFFC7D2FE),
      foreground: Color(0xFF4338CA),
    ),
    LeadStatus.contacted => const _StatusColors(
      background: Color(0xFFEAF5FF),
      border: Color(0xFFB8DDFC),
      foreground: Color(0xFF1261A6),
    ),
    LeadStatus.qualified => const _StatusColors(
      background: Color(0xFFFFF4E5),
      border: Color(0xFFF6D5A6),
      foreground: Color(0xFF9A5700),
    ),
    LeadStatus.won => const _StatusColors(
      background: Color(0xFFEAF8EF),
      border: Color(0xFFB9E2C7),
      foreground: Color(0xFF1B6E3A),
    ),
    LeadStatus.lost => const _StatusColors(
      background: Color(0xFFFDEEEF),
      border: Color(0xFFF3C3C7),
      foreground: Color(0xFFA22B35),
    ),
  };
}

class _StatusColors {
  const _StatusColors({
    required this.background,
    required this.border,
    required this.foreground,
  });

  final Color background;
  final Color border;
  final Color foreground;
}
