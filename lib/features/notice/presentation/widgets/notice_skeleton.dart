import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/style.dart';

/// Pulsing placeholders shown while the first load is running.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.count = 6});

  final int count;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppStyle.skeletonPulse,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('state.loading'),
      liveRegion: true,
      excludeSemantics: true,
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 1).animate(_pulse),
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppStyle.lg),
          itemCount: widget.count,
          separatorBuilder: (_, _) => const SizedBox(height: AppStyle.lg),
          itemBuilder: (_, _) => const _SkeletonTile(),
        ),
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _Bone(width: AppStyle.iconTile, height: AppStyle.iconTile),
        SizedBox(width: AppStyle.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bone(height: AppStyle.md),
              SizedBox(height: AppStyle.sm),
              FractionallySizedBox(
                widthFactor: 0.5,
                child: _Bone(height: AppStyle.md - AppStyle.xxs),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.style.skeleton,
        borderRadius: BorderRadius.circular(AppStyle.radiusSm),
      ),
    );
  }
}
