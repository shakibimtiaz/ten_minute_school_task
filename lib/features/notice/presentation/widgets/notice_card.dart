import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/style.dart';
import '../../domain/notice.dart';
import '../utils/notice_formatters.dart';

/// One notice. Unread notices stand out through three cues that do not rely
/// on colour: a bold title, a "• New" label and full opacity (read ones fade
/// back). Tapping opens the full text in place.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.now,
    required this.expanded,
    required this.onTap,
    required this.onSwipe,
    required this.onLinkTap,
  });

  final Notice notice;
  final DateTime now;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onSwipe;
  final ValueChanged<String> onLinkTap;

  @override
  Widget build(BuildContext context) {
    final language = context.locale.languageCode;
    final unread = !notice.isRead;
    final faded = notice.isRead && !expanded;
    final title = notice.title(language);

    return Semantics(
      button: true,
      expanded: expanded,
      label: context.tr(
        unread ? 'notice.unread_semantics' : 'notice.read_semantics',
      ),
      child: Dismissible(
        key: ValueKey('swipe-${notice.id}'),
        // Swiping toggles the read flag but keeps the card in the list.
        confirmDismiss: (_) async {
          onSwipe();
          return false;
        },
        background: _SwipeBackground(
          markRead: unread,
          alignment: AlignmentDirectional.centerStart,
        ),
        secondaryBackground: _SwipeBackground(
          markRead: unread,
          alignment: AlignmentDirectional.centerEnd,
        ),
        child: AnimatedOpacity(
          opacity: faded ? AppStyle.readOpacity : 1,
          duration: AppStyle.fast,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppStyle.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _CategoryIcon(category: notice.category),
                        const SizedBox(width: AppStyle.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: context.textStyles.titleSmall?.copyWith(
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: AppStyle.xxs),
                              Text(
                                '${relativeTime(context, notice.publishedAt, now)}'
                                ' · ${categoryLabel(notice.category)}',
                                style: context.textStyles.bodySmall?.copyWith(
                                  color: context.style.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: AppStyle.sm),
                          const _NewLabel(),
                        ],
                      ],
                    ),
                    AnimatedSize(
                      duration: AppStyle.fast,
                      alignment: Alignment.topCenter,
                      child: expanded
                          ? _NoticeBody(notice: notice, onLinkTap: onLinkTap)
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeBody extends StatelessWidget {
  const _NoticeBody({required this.notice, required this.onLinkTap});

  final Notice notice;
  final ValueChanged<String> onLinkTap;

  @override
  Widget build(BuildContext context) {
    final link = notice.link;
    return Padding(
      padding: const EdgeInsets.only(
        top: AppStyle.md,
        left: AppStyle.iconTile + AppStyle.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.body(context.locale.languageCode),
            style: context.textStyles.bodyMedium,
          ),
          if (link != null) ...[
            const SizedBox(height: AppStyle.sm),
            ActionChip(
              avatar: Icon(
                Icons.attach_file_rounded,
                size: 18,
                color: context.colors.primary,
              ),
              label: Text(context.tr('notice.attachment')),
              tooltip: link,
              onPressed: () => onLinkTap(link),
            ),
          ],
        ],
      ),
    );
  }
}

class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppStyle.sm,
          height: AppStyle.sm,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppStyle.xs),
        Text(
          context.tr('notice.new'),
          style: context.textStyles.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppStyle.iconTile,
      height: AppStyle.iconTile,
      decoration: BoxDecoration(
        color: context.style.tint,
        borderRadius: BorderRadius.circular(AppStyle.radiusSm),
      ),
      child: Icon(
        switch (category) {
          NoticeCategory.exams => Icons.campaign_outlined,
          NoticeCategory.classes => Icons.videocam_rounded,
          NoticeCategory.general => Icons.description_outlined,
        },
        size: 22,
        color: context.colors.onSurface,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.markRead, required this.alignment});

  final bool markRead;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppStyle.xl),
      decoration: BoxDecoration(
        color: context.style.tint,
        borderRadius: BorderRadius.circular(AppStyle.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            markRead
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            color: color,
          ),
          const SizedBox(width: AppStyle.sm),
          Text(
            context.tr(markRead ? 'swipe.mark_read' : 'swipe.mark_unread'),
            style: context.textStyles.labelLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
