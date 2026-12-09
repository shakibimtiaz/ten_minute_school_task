import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/image_path.dart';
import '../../../../core/localization/app_locales.dart';
import '../../../../core/style.dart';
import '../../domain/notice.dart';
import '../controllers/notice_view_state.dart';
import '../controllers/notices_controller.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_header.dart';
import '../widgets/notice_skeleton.dart';
import '../widgets/notice_state_view.dart';

/// The single screen: loading, empty, error and the notice list.
class NoticeView extends ConsumerStatefulWidget {
  const NoticeView({super.key});

  @override
  ConsumerState<NoticeView> createState() => _NoticeViewState();
}

class _NoticeViewState extends ConsumerState<NoticeView> {
  NoticesController get _notices =>
      ref.read(noticesControllerProvider.notifier);

  ExpandedNotice get _expanded => ref.read(expandedNoticeProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(noticesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: NoticesTitle(showBadge: feed.hasValue),
        actions: [
          if (feed.hasValue) MarkAllReadButton(onPressed: _markAllRead),
          _MoreMenu(onFailNextLoad: _notices.reload),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppStyle.maxContentWidth,
            ),
            child: switch (feed) {
              AsyncValue(:final value?) => _buildLoaded(value),
              AsyncValue(hasError: true) => _buildError(),
              _ => const NoticeSkeletonList(),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return NoticeStateView(
      illustration: const StateIllustration.image(ImagePath.errorImage),
      title: context.tr('state.error_title'),
      message: context.tr('state.error_subtitle'),
      action: FilledButton(
        onPressed: _notices.reload,
        child: Text(context.tr('state.retry')),
      ),
    );
  }

  Widget _buildLoaded(NoticeFeed feed) {
    if (feed.notices.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: NoticeStateView(
          illustration: const StateIllustration.image(
            ImagePath.noNoticeFoundImage,
          ),
          title: context.tr('state.empty_title'),
          message: context.tr('state.empty_subtitle'),
        ),
      );
    }

    final visible = ref.watch(visibleNoticesProvider);
    final expandedId = ref.watch(expandedNoticeProvider);

    return Column(
      children: [
        const SizedBox(height: AppStyle.xs),
        const NoticeFilterBar(),
        const SizedBox(height: AppStyle.md),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: visible.isEmpty
                ? _buildFilterEmpty()
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppStyle.lg,
                      0,
                      AppStyle.lg,
                      AppStyle.xxl,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppStyle.sm),
                    itemBuilder: (context, index) {
                      final notice = visible[index];
                      return NoticeCard(
                        key: ValueKey(notice.id),
                        notice: notice,
                        now: feed.serverTime,
                        expanded: notice.id == expandedId,
                        onTap: () => _open(notice),
                        onSwipe: () => _toggleRead(notice),
                        onLinkTap: _copyLink,
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterEmpty() {
    final unread = ref.watch(selectedFilterProvider) == NoticeFilter.unread;
    return unread
        ? NoticeStateView(
            illustration: const StateIllustration.icon(Icons.done_all_rounded),
            title: context.tr('state.caught_up_title'),
            message: context.tr('state.caught_up_subtitle'),
          )
        : NoticeStateView(
            illustration: const StateIllustration.image(
              ImagePath.noNoticeFoundImage,
            ),
            title: context.tr('state.category_empty_title'),
            message: context.tr('state.category_empty_subtitle'),
          );
  }

  // Actions -----------------------------------------------------------------

  /// Opens the notice in place and marks it read at once.
  Future<void> _open(Notice notice) async {
    _expanded.toggle(notice.id);
    if (!notice.isRead) await _markRead(notice.id);
  }

  Future<void> _markRead(String id) async {
    final result = await _notices.markRead(id);
    if (result != SaveResult.rolledBack || !mounted) return;
    _expanded.collapse(id);
    _showSnackBar(
      tr('feedback.mark_read_failed'),
      actionLabel: tr('feedback.retry'),
      onAction: () {
        _expanded.toggle(id);
        _markRead(id);
      },
    );
  }

  /// Swipe: flips the read flag, then offers Undo (or Retry on failure).
  Future<void> _toggleRead(Notice notice) async {
    final markRead = !notice.isRead;
    if (!markRead) _expanded.collapse(notice.id);

    final result = markRead
        ? await _notices.markRead(notice.id)
        : await _notices.markUnread(notice.id);
    if (!mounted) return;

    switch (result) {
      case SaveResult.saved:
        _showSnackBar(
          tr(markRead ? 'feedback.marked_read' : 'feedback.marked_unread'),
          actionLabel: tr('feedback.undo'),
          onAction: () => _toggleRead(notice.copyWith(isRead: markRead)),
        );
      case SaveResult.rolledBack:
        _showSnackBar(
          tr(
            markRead
                ? 'feedback.mark_read_failed'
                : 'feedback.mark_unread_failed',
          ),
          actionLabel: tr('feedback.retry'),
          onAction: () => _toggleRead(notice),
        );
      case SaveResult.skipped:
        break;
    }
  }

  Future<void> _markAllRead() async {
    final result = await _notices.markAllRead();
    if (result != SaveResult.rolledBack || !mounted) return;
    _showSnackBar(
      tr('feedback.mark_all_failed'),
      actionLabel: tr('feedback.retry'),
      onAction: _markAllRead,
    );
  }

  Future<void> _refresh() async {
    final ok = await _notices.refresh();
    if (ok || !mounted) return;
    _showSnackBar(
      tr('feedback.refresh_failed'),
      actionLabel: tr('feedback.retry'),
      onAction: _refresh,
    );
  }

  Future<void> _copyLink(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) _showSnackBar(tr('notice.link_copied'));
  }

  void _showSnackBar(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 4),
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(
                  label: actionLabel.toUpperCase(),
                  onPressed: onAction,
                ),
        ),
      );
  }
}

enum _MenuAction { language, failNextLoad, failNextSave }

/// Language switch, plus (in debug builds only) the switches that make the
/// next load or save fail once.
class _MoreMenu extends ConsumerWidget {
  const _MoreMenu({required this.onFailNextLoad});

  final VoidCallback onFailNextLoad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = context.locale == AppLocales.bn;
    return PopupMenuButton<_MenuAction>(
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      onSelected: (action) {
        final switches = ref.read(debugSwitchesProvider);
        switch (action) {
          case _MenuAction.language:
            context.setLocale(isBangla ? AppLocales.en : AppLocales.bn);
          case _MenuAction.failNextLoad:
            // Reload straight away so the error state shows after the
            // skeleton.
            switches.failNextLoad();
            onFailNextLoad();
          case _MenuAction.failNextSave:
            switches.failNextSave();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(tr('debug.save_armed'))));
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _MenuAction.language,
          child: ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(context.tr('language.switch')),
          ),
        ),
        if (kDebugMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _MenuAction.failNextLoad,
            child: ListTile(
              leading: const Icon(Icons.cloud_off_rounded),
              title: Text(context.tr('debug.fail_next_load')),
            ),
          ),
          PopupMenuItem(
            value: _MenuAction.failNextSave,
            child: ListTile(
              leading: const Icon(Icons.sync_problem_rounded),
              title: Text(context.tr('debug.fail_next_save')),
            ),
          ),
        ],
      ],
    );
  }
}
