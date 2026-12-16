import 'package:flutter/material.dart';

/// Reusable list states: loading, empty, and error+retry.
class ListStateView<T> extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<T> items;
  final Widget Function(BuildContext, List<T>) builder;
  final VoidCallback? onRetry;
  final String emptyMessage;
  final IconData emptyIcon;

  const ListStateView({
    super.key,
    required this.loading,
    required this.items,
    required this.builder,
    required this.emptyMessage,
    this.error,
    this.onRetry,
    this.emptyIcon = Icons.search_off,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 40, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(error!, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(emptyIcon, size: 40, color: const Color(0xFF486078)),
              const SizedBox(height: 12),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF486078)),
              ),
            ],
          ),
        ),
      );
    }
    return builder(context, items);
  }
}
