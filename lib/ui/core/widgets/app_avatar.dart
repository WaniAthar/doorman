import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Rounded-square letter avatar for an app.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.appName,
    this.size = 40,
    this.circle = false,
  });

  final String appName;
  final double size;

  /// Round, like the icon in an Android notification.
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.avatarPalette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette[appName.hashCode.abs() % palette.length],
        borderRadius: BorderRadius.circular(circle ? size / 2 : size * 0.25),
      ),
      child: Text(
        appName.isEmpty ? '?' : appName.characters.first.toUpperCase(),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.surface,
          fontSize: size * 0.4,
        ),
      ),
    );
  }
}
