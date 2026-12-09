import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/style.dart';
import '../controllers/notice_view_state.dart';
import '../utils/notice_formatters.dart';

/// "Notices" plus the unread count badge, which counts down at once when a
/// notice is opened.
class NoticesTitle extends ConsumerWidget {
  const NoticesTitle({super.key, required this.showBadge});

  final bool showBadge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadCountProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            context.tr('notices.title'),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AnimatedSwitcher(
          duration: AppStyle.fast,
          child: showBadge && count > 0
              ? Padding(
                  key: ValueKey(count),
                  padding: const EdgeInsetsDirectional.only(start: AppStyle.sm),
                  child: _CountBadge(count: count),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = localizedNumber(context, count);
    return Semantics(
      label: context.tr('notices.unread_count', args: [label]),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: AppStyle.xl - AppStyle.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.sm - AppStyle.xxs,
          vertical: AppStyle.xxs,
        ),
        decoration: BoxDecoration(
          color: context.colors.error,
          borderRadius: BorderRadius.circular(AppStyle.radiusPill),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.textStyles.labelMedium?.copyWith(
            color: context.colors.onError,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// All / Unread / Exams / Classes / General.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedFilterProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppStyle.lg),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: AppStyle.sm,
          runSpacing: AppStyle.sm,
          children: [
            for (final filter in NoticeFilter.values)
              ChoiceChip(
                label: Text(context.tr(filter.labelKey)),
                selected: filter == selected,
                onSelected: (_) =>
                    ref.read(selectedFilterProvider.notifier).select(filter),
              ),
          ],
        ),
      ),
    );
  }
}

class MarkAllReadButton extends ConsumerWidget {
  const MarkAllReadButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnread = ref.watch(unreadCountProvider) > 0;
    return TextButton(
      onPressed: hasUnread ? onPressed : null,
      child: Text(context.tr('notices.mark_all_read')),
    );
  }
}
