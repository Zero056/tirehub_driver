import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../l10n_ext/locale_controller.dart';
import '../l10n_ext/server_labels.dart';
import '../network/api_client.dart';
import '../theme/app_theme.dart';

extension L10nX on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this)!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Localised text for a fixed server value such as an order status.
  String label(Object? serverValue) => serverLabel(serverValue, Localizations.localeOf(this).languageCode);
}

String money(num? amount, String? currency, BuildContext context) {
  if (amount == null) return '—';
  final locale = Localizations.localeOf(context).toLanguageTag();
  final digits = amount == amount.roundToDouble() ? 0 : 2;
  final value = NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: digits).format(amount);
  return (currency ?? '').isEmpty ? value : '$currency $value';
}

/// "Sat, 19 Dec" from a server date; empty when missing or unreadable.
String shortDate(Object? value, BuildContext context) {
  final d = DateTime.tryParse('${value ?? ''}');
  return d == null ? '' : DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag()).format(d);
}

/// Keeps data such as "26 King Fahd Road" or "1 × SAR 620" in its own reading order inside Arabic text.
String isolate(Object? value) => '\u2068${value ?? ''}\u2069';

String errorText(Object error, BuildContext context) =>
    error is ApiException ? error.message : context.t.genericError;

/// Renders loading / error (with retry) / data for an [AsyncValue].
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.builder, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => value.when(
        data: builder,
        loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
        error: (e, _) => ErrorView(message: errorText(e, context), onRetry: onRetry),
      );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, required this.background, required this.foreground, this.action});
  final IconData icon;
  final String message;
  final Color background, foreground;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: background, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: foreground),
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: context.text.titleMedium),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ]),
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _Message(
        icon: Icons.error_outline_rounded,
        message: message,
        background: context.colors.errorContainer,
        foreground: context.colors.onErrorContainer,
        action: onRetry == null ? null : OutlinedButton(onPressed: onRetry, child: Text(context.t.retry)),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon = Icons.inbox_outlined, this.action});
  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => _Message(
        icon: icon,
        message: message,
        background: context.colors.surfaceContainerHigh,
        foreground: context.colors.onSurfaceVariant,
        action: action,
      );
}

void showSnack(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 4),
      persist: false,
      action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction!),
    ));
}

/// Runs [action], showing API errors as a snackbar. Returns true on success.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) showSnack(context, errorText(e, context));
    return false;
  }
}

/// Asks before an action that cannot be undone.
Future<bool> confirmDialog(BuildContext context, {required String title, String? body, required String confirm, required String cancel, bool danger = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancel)),
          FilledButton(
            style: danger ? FilledButton.styleFrom(backgroundColor: c.colors.error, foregroundColor: c.colors.onError) : null,
            onPressed: () => Navigator.pop(c, true),
            child: Text(confirm),
          ),
        ],
      ),
    ) ??
    false;

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (status) {
      'Cancelled' || 'Failed' || 'Rejected' => (c.errorContainer, c.onErrorContainer),
      'Delivered' || 'Completed' || 'Closed' || 'Credited' || 'Paid' => (c.tertiaryContainer, c.onTertiaryContainer),
      'Pending' || 'Pending Payment' || 'Unpaid' || 'Assigned' || 'Requested' => (c.secondaryContainer, c.onSecondaryContainer),
      _ => (c.primaryContainer, c.onPrimaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(context.label(status), style: context.text.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w700)),
    );
  }
}

/// A titled block of content on a white panel.
class Panel extends StatelessWidget {
  const Panel({super.key, this.title, required this.child, this.padding = const EdgeInsets.all(16)});
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null) SectionTitle(title!),
        Card(child: Padding(padding: padding, child: child)),
      ]);
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.padding = const EdgeInsets.fromLTRB(4, 24, 4, 10)});
  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(padding: padding, child: Text(text, style: context.text.titleMedium));
}

/// Fixed area at the bottom of a page for the main action, always within thumb reach.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          border: Border(top: BorderSide(color: context.colors.outlineVariant)),
        ),
        child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: child)),
      );
}

/// Filled button that shows a spinner while [busy].
class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.busy, required this.onPressed, required this.label, this.icon});
  final bool busy;
  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
            : Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 22), const SizedBox(width: 8)],
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ]),
      );
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 20, this.removeAtZero = false});
  final int value, min, max;
  final ValueChanged<int> onChanged;

  /// Show a bin instead of a minus on the step that removes the line.
  final bool removeAtZero;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: context.colors.surfaceContainer, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: Icon(removeAtZero && value == 1 ? Icons.delete_outline : Icons.remove),
          ),
          SizedBox(width: 26, child: Text('$value', textAlign: TextAlign.center, style: context.text.titleMedium)),
          IconButton(onPressed: value < max ? () => onChanged(value + 1) : null, icon: const Icon(Icons.add)),
        ]),
      );
}

class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller, required this.label, this.validator, this.onSubmitted, this.autofillHints});
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final VoidCallback? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        autofillHints: widget.autofillHints,
        validator: widget.validator,
        onFieldSubmitted: widget.onSubmitted == null ? null : (_) => widget.onSubmitted!(),
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: _hidden ? context.t.showPassword : context.t.hidePassword,
            icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      );
}

/// Switches between English and Arabic; the label shows the language you will get.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: color),
      icon: const Icon(Icons.language),
      label: Text(arabic ? 'English' : 'العربية'),
      onPressed: () => ref.read(localeProvider.notifier).set(arabic ? 'en' : 'ar'),
    );
  }
}

/// Progress drawn as a road: the lane markings turn yellow up to the current step.
/// [current] is the index of the last step reached (-1 = none yet).
class RoadProgress extends StatelessWidget {
  const RoadProgress({super.key, required this.steps, required this.current, this.showLabels = true});
  final List<String> steps;
  final int current;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final finished = current >= steps.length - 1;
    final slot = current.clamp(0, steps.length - 1);
    return Semantics(
      label: current < 0 ? steps.first : steps[slot],
      value: '${current + 1}/${steps.length}',
      excludeSemantics: true,
      child: Column(children: [
        SizedBox(
          height: 40,
          child: LayoutBuilder(builder: (context, box) {
            final cell = box.maxWidth / steps.length;
            return Stack(children: [
              Positioned.fill(
                top: 6,
                bottom: 6,
                child: CustomPaint(painter: _RoadPainter(progress: current < 0 ? 0 : (slot + .5) / steps.length, rtl: rtl)),
              ),
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                start: cell * (slot + .5) - 20,
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: finished ? context.colors.tertiary : Road.lane,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.surface, width: 3),
                  ),
                  child: Transform.flip(
                    flipX: rtl && !finished,
                    child: Icon(finished ? Icons.check_rounded : Icons.local_shipping,
                        size: 20, color: finished ? context.colors.onTertiary : Road.ink),
                  ),
                ),
              ),
            ]);
          }),
        ),
        if (showLabels) ...[
          const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, s) in steps.indexed)
              Expanded(
                child: Text(
                  s,
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall?.copyWith(
                    fontWeight: i == slot && current >= 0 ? FontWeight.w800 : FontWeight.w500,
                    color: i <= current ? context.colors.onSurface : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ]),
        ],
      ]),
    );
  }
}

class _RoadPainter extends CustomPainter {
  _RoadPainter({required this.progress, required this.rtl});
  final double progress;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)), Paint()..color = Road.asphalt);
    final y = size.height / 2;
    final paint = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.butt;
    for (var x = 12.0; x < size.width - 12; x += 20) {
      paint.color = x < size.width * progress ? Road.lane : Colors.white.withValues(alpha: .38);
      canvas.drawLine(Offset(x, y), Offset(x + 11, y), paint);
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.progress != progress || old.rtl != rtl;
}

/// The ZeroZoom maker's mark: a navy pill, shown at the end of the sign-in and account screens.
class ZeroZoomMark extends StatelessWidget {
  const ZeroZoomMark({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFF101F3C), borderRadius: BorderRadius.circular(99)),
            child: Image.asset('assets/images/zerozoom.png', width: 92, semanticLabel: 'ZeroZoom'),
          ),
        ),
      );
}
