import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/models/decision.dart';
import '../../../data/pipeline/digest_filter.dart';
import '../../core/format.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/verdict_tag.dart';
import '../view_models/digest_view_model.dart';

class DigestScreen extends StatelessWidget {
  const DigestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DigestViewModel>();
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final groups = vm.groups;
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text('Digest', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final f in DigestFilter.values)
                  FilterChip(
                    label: Text(switch (f) {
                      DigestFilter.all => 'All ${vm.total}',
                      DigestFilter.deals => 'Deals',
                      DigestFilter.updates => 'Updates',
                      DigestFilter.dismissed => 'Dismissed',
                    }),
                    selected: vm.filter == f,
                    labelStyle: theme.textTheme.labelLarge?.copyWith(
                      color: vm.filter == f
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    ),
                    onSelected: (_) => vm.setFilter(f),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Text(
                'Nothing here from the last 24 hours.',
                textAlign: TextAlign.center,
                style: muted,
              ),
            ),
          for (final MapEntry(key: app, value: items) in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 12),
              child: Row(
                spacing: 12,
                children: [
                  AppAvatar(appName: app, size: 28),
                  Expanded(child: Text(app, style: theme.textTheme.titleLarge)),
                  Text(_groupCount(items), style: muted),
                ],
              ),
            ),
            for (final d in items) ...[
              _DigestItem(d),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }

  static String _groupCount(List<Decision> items) {
    final held = items.where(
      (d) => d.verdict == Verdict.digest || d.verdict == Verdict.dismiss,
    );
    return held.isEmpty ? '${items.length} logged' : '${held.length} held back';
  }
}

class _DigestItem extends StatelessWidget {
  const _DigestItem(this.d);

  final Decision d;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final e = d.event;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    e.title.isEmpty ? e.body : e.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(clockTime(context, e.postedAt), style: muted),
              ],
            ),
            if (e.title.isNotEmpty && e.body.isNotEmpty)
              Text(
                e.body,
                style: muted,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                VerdictTag(verdict: d.verdict, confidence: d.confidence),
                const Spacer(),
                if (d.verdict == Verdict.dismiss)
                  Text('Not worth a ping', style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
