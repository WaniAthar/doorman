import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/models/labeled_example.dart';
import '../../../data/pipeline/onboarding_samples.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_avatar.dart';
import '../../persona/views/persona_screen.dart';
import '../view_models/onboarding_view_model.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: context.select((OnboardingViewModel vm) => vm.introAccepted)
          ? const _Swipe()
          : const _PrivacyIntro(),
    ),
  );
}

/// What leaves the phone, shown before anything is collected.
class _PrivacyIntro extends StatelessWidget {
  const _PrivacyIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget point(IconData icon, String text) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(text, style: muted),
    );
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text('Before we start', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 16),
          point(
            Icons.cloud_upload_outlined,
            'The text of notifications from apps you choose is sent to OpenRouter, '
            'which asks a decision model whether each one is worth a ping.',
          ),
          point(
            Icons.lock_outline,
            'Banking, payment and OTP notifications are never logged or sent anywhere.',
          ),
          point(
            Icons.history,
            'Nothing is lost: every decision is kept on this phone and you can review it.',
          ),
          point(
            Icons.style_outlined,
            'Next, swipe through ${onboardingSamples.length} sample notifications so Doorman learns your taste.',
          ),
          const Spacer(),
          FilledButton(
            onPressed: context.read<OnboardingViewModel>().acceptIntro,
            child: const Text('Got it, start'),
          ),
        ],
      ),
    );
  }
}

class _Swipe extends StatefulWidget {
  const _Swipe();

  @override
  State<_Swipe> createState() => _SwipeState();
}

class _SwipeState extends State<_Swipe> {
  final _controller = CardSwiperController();

  static final _answers = {
    CardSwiperDirection.right: SwipeAnswer.worth,
    CardSwiperDirection.left: SwipeAnswer.notWorth,
    CardSwiperDirection.top: SwipeAnswer.never,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<OnboardingViewModel>().finish();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PersonaScreen.generate(firstRun: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final verdicts = theme.extension<VerdictColors>()!;
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Teach it your taste', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 4),
          Text('Would you want to be interrupted for this?', style: muted),
          const SizedBox(height: 20),
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: LinearProgressIndicator(value: vm.answered / vm.total),
              ),
              Text('${vm.answered} / ${vm.total}', style: muted),
            ],
          ),
          Expanded(
            child: CardSwiper(
              controller: _controller,
              cardsCount: onboardingSamples.length,
              isLoop: false,
              numberOfCardsDisplayed: 2,
              backCardOffset: const Offset(0, 24),
              padding: const EdgeInsets.symmetric(vertical: 24),
              allowedSwipeDirection: const AllowedSwipeDirection.only(
                left: true,
                right: true,
                up: true,
              ),
              onSwipe: (prev, current, dir) {
                final a = _answers[dir];
                if (a == null) return false;
                vm.answer(prev, a);
                if (current == null) _finish();
                return true;
              },
              onUndo: (_, current, _) {
                vm.undo(current);
                return true;
              },
              cardBuilder: (context, i, h, v) => _SampleCard(i, h, v),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 28,
            children: [
              IconButton.filled(
                tooltip: 'Undo',
                onPressed: vm.answered == 0 ? null : _controller.undo,
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerHigh,
                  foregroundColor: scheme.onSurface,
                  fixedSize: const Size.square(48),
                ),
                icon: const Icon(Icons.undo),
              ),
              IconButton.outlined(
                tooltip: 'Not worth it',
                onPressed: () => _controller.swipe(CardSwiperDirection.left),
                style: IconButton.styleFrom(
                  foregroundColor: verdicts.dismiss,
                  side: BorderSide(color: verdicts.dismiss, width: 2),
                  fixedSize: const Size.square(68),
                ),
                icon: const Icon(Icons.close, size: 32),
              ),
              IconButton.filled(
                tooltip: 'Worth a ping',
                onPressed: () => _controller.swipe(CardSwiperDirection.right),
                style: IconButton.styleFrom(
                  backgroundColor: verdicts.show,
                  foregroundColor: scheme.onPrimary,
                  fixedSize: const Size.square(68),
                ),
                icon: const Icon(Icons.check, size: 32),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Swipe right = worth a ping · left = not worth it\nup = never show this kind',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A sample rendered like an Android 12+ notification in the shade.
class _SampleCard extends StatelessWidget {
  const _SampleCard(this.index, this.h, this.v);

  final int index;

  /// Drag offsets from flutter_card_swiper, -100..100.
  final int h;
  final int v;

  @override
  Widget build(BuildContext context) {
    final (app, title, body) = onboardingSamples[index];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final verdicts = theme.extension<VerdictColors>()!;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final up = v < 0 && v.abs() > h.abs();
    final (stamp, color, strength) = up
        ? ('NEVER', verdicts.dismiss, v.abs())
        : h >= 0
        ? ('WORTH IT', verdicts.show, h)
        : ('NOT WORTH IT', verdicts.dismiss, h.abs());
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Opacity(
          opacity: (strength / 60).clamp(0, 1).toDouble(),
          child: Transform.rotate(
            angle: -0.06,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: color, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                child: Text(
                  stamp,
                  style: theme.textTheme.headlineSmall?.copyWith(color: color),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          color: scheme.surfaceContainerHigh,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                AppAvatar(appName: app, size: 40, circle: true),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: app,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                            TextSpan(
                              text: ' · now',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (body.isNotEmpty)
                        Text(
                          body,
                          style: muted,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.expand_more,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Keeps the notification a little above centre, where the shade would put it.
        const SizedBox(height: 60),
      ],
    );
  }
}
