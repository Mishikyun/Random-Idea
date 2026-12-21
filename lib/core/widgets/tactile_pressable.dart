import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';

/// Accessible pressable primitive meeting WCAG 2.2 AA (>= 44x44 logical px),
/// visible high-contrast focus ring without layout shift, 0.97 press scale,
/// and reduced-motion support.
class TactilePressable extends StatefulWidget {
  const TactilePressable({
    super.key,
    required this.onPressed,
    required this.child,
    this.semanticLabel,
    this.selected,
    this.checked,
    this.expanded,
    this.borderRadius = AppSpacing.radiusMd,
    this.backgroundColor,
    this.side,
    this.focusNode,
    this.autofocus = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.s4,
      vertical: AppSpacing.s3,
    ),
    this.minHeight = AppSpacing.minTouchTarget,
    this.minWidth = AppSpacing.minTouchTarget,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final String? semanticLabel;
  final bool? selected;
  final bool? checked;
  final bool? expanded;
  final double borderRadius;
  final Color? backgroundColor;
  final BorderSide? side;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final double minWidth;

  @override
  State<TactilePressable> createState() => _TactilePressableState();
}

class _TactilePressableState extends State<TactilePressable> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final motion = context.appMotion;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onPressed != null;

    final scale =
        (!disableAnimations && _pressed && enabled) ? motion.pressScale : 1.0;

    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      side: _focused
          ? BorderSide(color: colors.accentPrimaryOn, width: 2)
          : (widget.side ?? BorderSide.none),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      checked: widget.checked,
      expanded: widget.expanded,
      label: widget.semanticLabel,
      child: DecoratedBox(
        decoration: _focused
            ? BoxDecoration(
                borderRadius:
                    BorderRadius.circular(widget.borderRadius + 2),
                border: Border.all(color: colors.textPrimary, width: 2),
              )
            : const BoxDecoration(),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.55,
            child: AnimatedScale(
              scale: scale,
              duration:
                  disableAnimations ? Duration.zero : motion.pressDuration,
              curve: motion.easeOutCurve,
              child: Material(
                color: widget.backgroundColor ?? Colors.transparent,
                shape: shape,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minWidth,
                    minHeight: widget.minHeight,
                  ),
                  child: InkWell(
                    focusNode: widget.focusNode,
                    autofocus: widget.autofocus,
                    customBorder: shape,
                    splashFactory:
                        disableAnimations ? NoSplash.splashFactory : null,
                    onTap: widget.onPressed,
                    onFocusChange: (value) {
                      if (mounted) {
                        setState(() => _focused = value);
                      }
                    },
                    onHighlightChanged: (value) {
                      if (mounted) {
                        setState(() => _pressed = value);
                      }
                    },
                    child: Padding(
                      padding: widget.padding,
                      child: ExcludeSemantics(
                        excluding: widget.semanticLabel != null,
                        child: Center(widthFactor: 1, child: widget.child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
