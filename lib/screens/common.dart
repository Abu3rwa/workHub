import 'package:material_ui/material_ui.dart';

import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';

/// Gives every screen the app controller and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads the controller without listening (for button handlers).
  static AppController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

/// True when the phone asks for no animations.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// The design's motion, or none when animations are off.
Duration motion(BuildContext context) =>
    reduceMotion(context) ? Duration.zero : TeachHopeDesign.motion;

/// A colored header with a rounded bottom edge, as in Class Day.
class RoundHeader extends StatelessWidget {
  const RoundHeader({
    super.key,
    required this.color,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 28),
  });

  final Color color;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    // Headers are always a light color, so their text is always Ink, also
    // in dark mode.
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(TeachHopeDesign.headerRadius),
        ),
      ),
      child: Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.apply(
            bodyColor: TeachHopeColors.ink,
            displayColor: TeachHopeColors.ink,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// True when the app is showing its dark theme.
bool isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Quiet text (sources, times, labels) that stays readable in both themes.
Color mutedText(BuildContext context) =>
    isDark(context) ? TeachHopeColors.lavender : TeachHopeColors.mutedInk;

/// The page color behind cards and bars.
Color pageColor(BuildContext context) =>
    isDark(context) ? TeachHopeColors.plumDeep : TeachHopeColors.white;

/// Thin divider lines.
Color lineColor(BuildContext context) =>
    isDark(context) ? const Color(0xFF3A2C78) : TeachHopeColors.line;

/// A round white button with a drawn icon, at least 48 x 48.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background = TeachHopeColors.white,
    this.foreground = TeachHopeColors.ink,
  });

  final THIcon icon;
  final String label;
  final VoidCallback onPressed;

  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: TeachHopeDesign.minTouchTarget,
            child: Center(child: THIconView(icon, color: foreground)),
          ),
        ),
      ),
    );
  }
}

/// A full-round main button.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Plum with white text in light mode, Sun with Ink text in dark mode.
  final Color? background;
  final Color? foreground;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor:
              background ??
              (isDark(context) ? TeachHopeColors.sun : TeachHopeColors.plum),
          foregroundColor:
              foreground ??
              (isDark(context) ? TeachHopeColors.ink : TeachHopeColors.white),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: TeachHopeFonts.body,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// The round tick used for classes. When ticked, a small sun rises behind it.
class ClassTick extends StatelessWidget {
  const ClassTick({super.key, required this.done, this.size = 30});

  final bool done;
  final double size;

  @override
  Widget build(BuildContext context) {
    final duration = motion(context);
    return SizedBox(
      width: size + 12,
      height: size + 12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: done ? 1 : 0),
            duration: duration,
            curve: TeachHopeDesign.motionCurve,
            builder: (context, t, _) => Transform.translate(
              offset: Offset(0, (1 - t) * 10),
              child: Opacity(
                opacity: t,
                child: Container(
                  width: size + 10,
                  height: size + 10,
                  decoration: const BoxDecoration(
                    color: TeachHopeColors.sun,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: duration,
            curve: TeachHopeDesign.motionCurve,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? TeachHopeColors.plum : TeachHopeColors.white,
              border: Border.all(
                color: done ? TeachHopeColors.plum : TeachHopeColors.ring,
                width: 2.5,
              ),
            ),
            child: done
                ? const Center(
                    child: THIconView(
                      THIcon.check,
                      size: 17,
                      color: TeachHopeColors.sun,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

/// Shows a short message at the bottom of the screen.
void showNote(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        backgroundColor: TeachHopeColors.plum,
      ),
    );
}
