import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/widgets/ui/feedback.dart';

extension AsyncValueUiX<T> on AsyncValue<T> {
  bool get isFirstLoad => isLoading && !hasValue;

  Widget when3({
    required Widget Function(T data) data,
    Widget Function(Object error, StackTrace? stack)? error,
    Widget? loading,
  }) {
    return when(
      data: data,
      error: (e, s) => error != null
          ? error(e, s)
          : Center(child: Text(e.toString(), textAlign: TextAlign.center)),
      loading: () =>
          loading ??
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  void showSnackbarOnError(BuildContext context, {String? fallback}) {
    if (hasError) {
      final msg = error?.toString() ?? fallback ?? 'An error occurred';
      AppToast.show(context, msg, type: ToastType.error);
    }
  }
}
