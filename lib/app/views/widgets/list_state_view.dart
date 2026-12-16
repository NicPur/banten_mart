import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
      final skeleton = ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const Card(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                _SkeletonBlock(width: 56, height: 56),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonBlock(width: 132, height: 12),
                      SizedBox(height: 8),
                      _SkeletonBlock(width: 88, height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return Semantics(
        label: 'Memuat daftar',
        liveRegion: true,
        child: MediaQuery.disableAnimationsOf(context)
            ? skeleton
            : skeleton
                  .animate(onPlay: (animation) => animation.repeat())
                  .shimmer(duration: 950.ms, color: Colors.white70),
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

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFE1EDF7),
      borderRadius: BorderRadius.circular(8),
    ),
  );
}
