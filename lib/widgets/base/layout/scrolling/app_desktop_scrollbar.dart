import 'package:material_ui/material_ui.dart';
import 'package:sakuramedia/core/platform/app_platform.dart';
import 'package:sakuramedia/theme.dart';

/// 桌面端右侧可交互滚动条：在全局隐藏默认滚动条的前提下，仅在桌面端显式恢复
/// 可见、可拖拽的垂直滚动条。
class AppDesktopScrollbar extends StatefulWidget {
  const AppDesktopScrollbar({
    super.key,
    required ScrollController this.controller,
    required Widget this.child,
    this.enabled = true,
  }) : builder = null;

  const AppDesktopScrollbar.builder({
    super.key,
    required Widget Function(BuildContext context, ScrollController controller)
    this.builder,
    this.controller,
    this.enabled = true,
  }) : child = null;

  final ScrollController? controller;
  final Widget? child;
  final Widget Function(BuildContext context, ScrollController controller)?
  builder;
  final bool enabled;

  @override
  State<AppDesktopScrollbar> createState() => _AppDesktopScrollbarState();
}

class _AppDesktopScrollbarState extends State<AppDesktopScrollbar> {
  ScrollController? _ownedController;

  ScrollController get _effectiveController =>
      widget.controller ?? (_ownedController ??= ScrollController());

  @override
  void didUpdateWidget(covariant AppDesktopScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && _ownedController != null) {
      _ownedController!.dispose();
      _ownedController = null;
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveController = _effectiveController;
    final scrollView =
        widget.child ?? widget.builder!(context, effectiveController);
    final isDesktop =
        widget.enabled &&
        AppPlatformScope.maybeOf(context) != AppPlatform.mobile;
    if (!isDesktop) {
      return scrollView;
    }

    final colors = context.appColors;
    final textPalette = context.appTextPalette;
    final spacing = context.appSpacing;

    return ScrollbarTheme(
      data: ScrollbarTheme.of(context).copyWith(
        thumbVisibility: const WidgetStatePropertyAll<bool>(true),
        trackVisibility: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged),
        ),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.dragged)) {
            return textPalette.secondary;
          }
          if (states.contains(WidgetState.hovered)) {
            return textPalette.tertiary;
          }
          return textPalette.muted.withValues(alpha: 0.45);
        }),
        trackColor: WidgetStatePropertyAll<Color>(colors.divider),
        trackBorderColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        thickness: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return spacing.sm;
          }
          return spacing.xs + spacing.xs / 2;
        }),
        radius: Radius.circular(spacing.xs),
        interactive: true,
      ),
      child: Scrollbar(
        controller: effectiveController,
        thumbVisibility: true,
        interactive: true,
        notificationPredicate: (notification) => notification.depth == 0,
        child: scrollView,
      ),
    );
  }
}
