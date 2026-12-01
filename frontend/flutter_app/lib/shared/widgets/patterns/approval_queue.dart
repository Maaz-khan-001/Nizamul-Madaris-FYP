import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';
import '../ui/buttons.dart';
import '../ui/inputs.dart';

class AppApprovalQueue<T> extends StatefulWidget {
  const AppApprovalQueue({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.detailBuilder,
    required this.onApprove,
    required this.onReject,
    required this.onRequestChanges,
    this.isLoading = false,
  });

  final List<T> items;
  final Widget Function(BuildContext, T, bool selected) itemBuilder;
  final Widget Function(BuildContext, T) detailBuilder;
  final void Function(T item) onApprove;
  final void Function(T item, String reason) onReject;
  final void Function(T item, String reason) onRequestChanges;
  final bool isLoading;

  @override
  State<AppApprovalQueue<T>> createState() => _AppApprovalQueueState<T>();
}

class _AppApprovalQueueState<T> extends State<AppApprovalQueue<T>> {
  T? _selected;
  _DecisionMode? _decisionMode;
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final selected = _selected;
    if (selected == null) return;
    final reason = _reasonCtrl.text.trim();
    switch (_decisionMode) {
      case _DecisionMode.reject:
        widget.onReject(selected, reason);
      case _DecisionMode.requestChanges:
        widget.onRequestChanges(selected, reason);
      case null:
        break;
    }
    setState(() => _decisionMode = null);
    _reasonCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 320,
            child: _QueueList<T>(
              items: widget.items,
              selectedItem: _selected,
              itemBuilder: widget.itemBuilder,
              isLoading: widget.isLoading,
              onSelect: (item) => setState(() {
                _selected = item;
                _decisionMode = null;
                _reasonCtrl.clear();
              }),
            ),
          ),
          const VerticalDivider(width: 1, color: AppColors.borderDefault),

          Expanded(
            child: _selected == null
                ? const Center(
                    child: Text(
                      'Select an item to review',
                      style: AppTypography.body,
                    ),
                  )
                : _DetailPanel<T>(
                    item: _selected as T,
                    detailBuilder: widget.detailBuilder,
                    decisionMode: _decisionMode,
                    reasonCtrl: _reasonCtrl,
                    onApprove: () => widget.onApprove(_selected as T),
                    onReject: () =>
                        setState(() => _decisionMode = _DecisionMode.reject),
                    onRequestChanges: () => setState(
                      () => _decisionMode = _DecisionMode.requestChanges,
                    ),
                    onSubmitDecision: _submit,
                    onCancelDecision: () =>
                        setState(() => _decisionMode = null),
                  ),
          ),
        ],
      );
    }

    return _QueueList<T>(
      items: widget.items,
      selectedItem: _selected,
      itemBuilder: widget.itemBuilder,
      isLoading: widget.isLoading,
      onSelect: (item) => setState(() => _selected = item),
    );
  }
}

enum _DecisionMode { reject, requestChanges }

class _QueueList<T> extends StatelessWidget {
  const _QueueList({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.itemBuilder,
    required this.onSelect,
    this.isLoading = false,
  });

  final List<T> items;
  final T? selectedItem;
  final Widget Function(BuildContext, T, bool) itemBuilder;
  final ValueChanged<T> onSelect;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primary,
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.s4),
      itemCount: items.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.s3),
      itemBuilder: (ctx, i) => GestureDetector(
        onTap: () => onSelect(items[i]),
        child: itemBuilder(ctx, items[i], items[i] == selectedItem),
      ),
    );
  }
}

class _DetailPanel<T> extends StatelessWidget {
  const _DetailPanel({
    super.key,
    required this.item,
    required this.detailBuilder,
    required this.decisionMode,
    required this.reasonCtrl,
    required this.onApprove,
    required this.onReject,
    required this.onRequestChanges,
    required this.onSubmitDecision,
    required this.onCancelDecision,
  });

  final T item;
  final Widget Function(BuildContext, T) detailBuilder;
  final _DecisionMode? decisionMode;
  final TextEditingController reasonCtrl;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onRequestChanges;
  final VoidCallback onSubmitDecision;
  final VoidCallback onCancelDecision;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s6),
            child: detailBuilder(context, item),
          ),
        ),
        const Divider(height: 1, color: AppColors.borderDefault),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (decisionMode != null) ...[
                AppTextField(
                  label: decisionMode == _DecisionMode.reject
                      ? 'Rejection reason'
                      : 'Changes requested',
                  hint: 'Enter reason…',
                  controller: reasonCtrl,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.s3),
                Row(
                  children: [
                    AppOutlineButton(
                      label: 'Cancel',
                      onPressed: onCancelDecision,
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: AppDangerButton(
                        label: decisionMode == _DecisionMode.reject
                            ? 'Confirm Reject'
                            : 'Send Request',
                        onPressed: onSubmitDecision,
                      ),
                    ),
                  ],
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Approve',
                        onPressed: onApprove,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),

                    Expanded(
                      child: AppDangerButton(
                        label: 'Reject',
                        onPressed: onReject,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),

                    Expanded(
                      child: AppOutlineButton(
                        label: 'Request Changes',
                        onPressed: onRequestChanges,
                        isSmall: true,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
