import 'package:flutter/material.dart';

import '../../../../core/style.dart';

/// Centred illustration, title, message and optional action. Always
/// scrollable, so pull to refresh works on empty states too.
class NoticeStateView extends StatelessWidget {
  const NoticeStateView({
    super.key,
    required this.illustration,
    required this.title,
    required this.message,
    this.action,
  });

  final Widget illustration;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppStyle.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  illustration,
                  const SizedBox(height: AppStyle.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.textStyles.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppStyle.xs),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.style.mutedText,
                    ),
                  ),
                  if (action case final action?) ...[
                    const SizedBox(height: AppStyle.lg),
                    action,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The round artwork at the top of a state view.
class StateIllustration extends StatelessWidget {
  const StateIllustration.image(String this.asset, {super.key}) : icon = null;

  const StateIllustration.icon(IconData this.icon, {super.key}) : asset = null;

  final String? asset;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    const size = AppStyle.stateIllustration;
    final asset = this.asset;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: asset != null
              // The artwork has a circle on a white square: crop to the circle
              // so it also sits well on the dark background.
              ? Transform.scale(
                  scale: 1.12,
                  child: Image.asset(asset, fit: BoxFit.cover),
                )
              : ColoredBox(
                  color: context.style.tint,
                  child: Icon(
                    icon,
                    size: size / 2.5,
                    color: context.colors.primary,
                  ),
                ),
        ),
      ),
    );
  }
}
