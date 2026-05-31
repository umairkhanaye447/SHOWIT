import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:showit/presentation/modules/main/main_controller.dart';

class HomeFeedReelsTabs extends StatefulWidget {
  const HomeFeedReelsTabs({super.key, required this.pageController});

  final PageController pageController;

  @override
  State<HomeFeedReelsTabs> createState() => _HomeFeedReelsTabsState();
}

class _HomeFeedReelsTabsState extends State<HomeFeedReelsTabs> {
  @override
  void initState() {
    super.initState();
    widget.pageController.addListener(_onPageTick);
  }

  @override
  void didUpdateWidget(HomeFeedReelsTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageController != widget.pageController) {
      oldWidget.pageController.removeListener(_onPageTick);
      widget.pageController.addListener(_onPageTick);
    }
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_onPageTick);
    super.dispose();
  }

  void _onPageTick() {
    if (mounted) {
      setState(() {});
      final mainController = Get.find<MainController>();
      final page = widget.pageController.page ?? 0;
      final rounded = page.round();
      if (mainController.currentHomeSubTab.value != rounded) {
        mainController.currentHomeSubTab.value = rounded;
      }
    }
  }

  double _pageValue() {
    final c = widget.pageController;
    if (c.hasClients) {
      final p = c.page;
      if (p != null) {
        return p.clamp(0.0, 1.0);
      }
    }
    return 0.0;
  }

  Future<void> _goToPage(int index) async {
    final c = widget.pageController;
    if (!c.hasClients) return;
    await c.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return _SegmentedTabs(
          page: _pageValue(),
          theme: theme,
          maxWidth: constraints.maxWidth,
          onSegmentTap: (int index) {
            final mainController = Get.find<MainController>();
            HapticFeedback.selectionClick();
            mainController.currentHomeSubTab.value = index;
            _goToPage(index);
          },
        );
      },
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({
    required this.page,
    required this.theme,
    required this.maxWidth,
    required this.onSegmentTap,
  });

  final double page;
  final ThemeData theme;
  final double maxWidth;
  final ValueChanged<int> onSegmentTap;

  static const _innerW = 190.0;
  static const _innerH = 32.0;
  static const _trackPad = 3.0;
  static const _outerR = 22.0;
  static const _trackR = 20.0;
  static const _thumbR = 16.0;
  static const _shellOpacTop = 0.34;
  static const _shellOpacEnd = 0.26;
  static const _trackOnGlass = 0.18;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final labelScale = textScale > 1.1 ? 1.1 : textScale;

    final innerW = math.min(_innerW, maxWidth.isFinite ? maxWidth : _innerW);
    const innerH = _innerH;
    final segmentW = innerW / 2.0;
    final thumbLeft = page * segmentW;

    final track = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: _trackOnGlass);
    const thumb = Colors.white;
    final labelHint = Colors.white.withValues(alpha: 0.88);
    final primary = theme.colorScheme.primary;

    final shellGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.black.withValues(alpha: _shellOpacTop),
        Colors.black.withValues(alpha: _shellOpacEnd),
      ],
    );

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_outerR + 0.5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_outerR + 0.5),
            gradient: shellGradient,
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.45),
              width: 0.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_trackPad),
            child: SizedBox(
              width: innerW,
              height: innerH,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_trackR - _trackPad),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(color: track),
                      child: const SizedBox.expand(),
                    ),
                    Positioned(
                      left: thumbLeft,
                      top: 0,
                      bottom: 0,
                      width: segmentW,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: thumb,
                          borderRadius: BorderRadius.circular(_thumbR),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: segmentW,
                          child: _TabLabel(
                            label: 'Feed',
                            t: 1.0 - page,
                            labelScale: labelScale,
                            selectedColor: primary,
                            unselectedColor: labelHint,
                            accent: primary,
                            onTap: () => onSegmentTap(0),
                          ),
                        ),
                        SizedBox(
                          width: segmentW,
                          child: _TabLabel(
                            label: 'Reels',
                            t: page,
                            labelScale: labelScale,
                            selectedColor: primary,
                            unselectedColor: labelHint,
                            accent: primary,
                            onTap: () => onSegmentTap(1),
                          ),
                        ),
                      ],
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

class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.label,
    required this.t,
    required this.labelScale,
    required this.selectedColor,
    required this.unselectedColor,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final double t;
  final double labelScale;
  final Color selectedColor;
  final Color unselectedColor;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = t.clamp(0.0, 1.0);
    final color = Color.lerp(unselectedColor, selectedColor, tt)!;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: accent.withValues(alpha: 0.12),
        highlightColor: accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(_SegmentedTabs._thumbR),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            style: TextStyle(
              fontSize: 12.5 * labelScale,
              fontWeight: FontWeight.lerp(
                FontWeight.w500,
                FontWeight.w800,
                tt,
              )!,
              letterSpacing: 0.2,
              color: color,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
