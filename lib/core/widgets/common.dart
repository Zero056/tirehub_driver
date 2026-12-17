import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../network/api_client.dart';

extension L10nX on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this)!;
}

String money(num? amount, String? currency, BuildContext context) {
  if (amount == null) return '—';
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.currency(locale: locale, name: currency ?? '', decimalDigits: 2).format(amount);
}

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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(message: errorText(e, context), onRetry: onRetry),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onRetry, child: Text(context.t.retry)),
            ],
          ]),
        ),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon = Icons.inbox_outlined});
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text(message),
        ]),
      );
}

void showSnack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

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

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      'Cancelled' || 'Failed' || 'Rejected' => scheme.error,
      'Delivered' || 'Completed' || 'Closed' || 'Credited' => Colors.green.shade700,
      _ => scheme.primary,
    };
    return Chip(
      label: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      side: BorderSide(color: color.withValues(alpha: .4)),
      visualDensity: VisualDensity.compact,
    );
  }
}
