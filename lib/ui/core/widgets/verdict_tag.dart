import 'package:material_ui/material_ui.dart';

import '../../../data/models/decision.dart';
import '../theme/app_theme.dart';

/// Tinted pill: "Digest · 64%".
class VerdictTag extends StatelessWidget {
  const VerdictTag({super.key, required this.verdict, this.confidence});

  final Verdict verdict;
  final double? confidence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = theme.extension<VerdictColors>()!;
    final (label, color) = switch (verdict) {
      Verdict.observed => ('Observed', theme.colorScheme.onSurfaceVariant),
      Verdict.showNow => ('Shown', v.show),
      Verdict.digest => ('Digest', v.digest),
      Verdict.dismiss => ('Dismissed', v.dismiss),
    };
    final pct = confidence == null ? '' : ' · ${(confidence! * 100).round()}%';
    return Chip(
      label: Text('$label$pct'),
      labelStyle: theme.textTheme.labelLarge?.copyWith(color: color),
      backgroundColor: color.withValues(alpha: 0.16),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
