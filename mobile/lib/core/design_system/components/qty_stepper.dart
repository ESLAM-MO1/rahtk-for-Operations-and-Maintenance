import 'package:flutter/material.dart';

import '../tokens.dart';

final class QtyStepper extends StatelessWidget {
  const QtyStepper({
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 20,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: palette.borderStrong),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Step(
            icon: Icons.remove,
            enabled: value > min,
            palette: palette,
            onTap: () => onChanged(value - 1),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.label.copyWith(color: palette.textPrimary),
            ),
          ),
          _Step(
            icon: Icons.add,
            enabled: value < max,
            palette: palette,
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

final class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.enabled,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final RahtkPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(
          icon,
          size: 16,
          color: enabled ? palette.textSecondary : palette.textDisabled,
        ),
      ),
    );
  }
}
