import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import 'empty_state.dart';

/// Renders an [AsyncValue] list with loading, error and empty states.
class AsyncItemList<T> extends StatelessWidget {
  const AsyncItemList({
    super.key,
    required this.value,
    required this.emptyIcon,
    required this.emptyMessage,
    required this.itemBuilder,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  final AsyncValue<List<T>> value;
  final IconData emptyIcon;
  final String emptyMessage;
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// List padding; use extra bottom space when a floating button overlaps.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('$error')),
      data: (items) {
        if (items.isEmpty) {
          return EmptyState(icon: emptyIcon, message: emptyMessage);
        }
        return ListView.separated(
          padding: padding,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => itemBuilder(context, items[index]),
        );
      },
    );
  }
}
