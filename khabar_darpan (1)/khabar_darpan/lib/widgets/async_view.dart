import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/api_client.dart';
import '../core/i18n.dart';

/// Loads data once and shows a spinner, an error with a retry button,
/// or the content. Every screen that talks to the backend uses this.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({
    super.key,
    required this.load,
    required this.builder,
    this.notFound,
    this.minHeight = 260,
    this.dark = false,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  /// Shown instead of the error panel when the backend answers 404.
  final Widget? notFound;
  final double minHeight;
  final bool dark;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  void _retry() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return SizedBox(
            height: widget.minHeight,
            child: Center(
              child: CircularProgressIndicator(
                  color: widget.dark ? Colors.white : AppColors.brand),
            ),
          );
        }
        if (snap.hasError) {
          final err = snap.error;
          if (err is ApiException && err.isNotFound && widget.notFound != null) {
            return widget.notFound!;
          }
          return ErrorPanel(
            message: err is ApiException ? err.message : tr('कुछ गड़बड़ हो गई। फिर कोशिश करें।', 'Something went wrong. Please try again.'),
            onRetry: _retry,
            minHeight: widget.minHeight,
            dark: widget.dark,
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({
    super.key,
    required this.message,
    required this.onRetry,
    this.minHeight = 260,
    this.dark = false,
  });

  final String message;
  final VoidCallback onRetry;
  final double minHeight;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.cloud_off_outlined,
                size: 40, color: dark ? Colors.white54 : AppColors.muted),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: AppText.body(15, color: dark ? Colors.white70 : AppColors.ink)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(tr('फिर से कोशिश करें', 'Try again')),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Friendly empty state, e.g. a category with no stories yet.
class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Text(message,
            textAlign: TextAlign.center,
            style: AppText.body(16, color: AppColors.muted)),
      ),
    );
  }
}
