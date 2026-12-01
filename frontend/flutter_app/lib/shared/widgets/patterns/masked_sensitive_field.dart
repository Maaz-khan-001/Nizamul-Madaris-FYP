import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/platform_providers.dart';
import '../../../theme/app_theme_tokens.dart';

class MaskedSensitiveField extends ConsumerWidget {
  const MaskedSensitiveField({
    super.key,
    required this.label,
    required this.maskedValue,
    this.onReveal,
    this.revealPermission = 'identity.cnic.reveal',
  });

  final String label;
  final String maskedValue;
  final Future<String?> Function()? onReveal;
  final String revealPermission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    final canReveal = rbac.hasPermission(revealPermission);

    return _MaskedSensitiveFieldBody(
      label: label,
      maskedValue: maskedValue,
      canReveal: canReveal,
      onReveal: onReveal,
    );
  }
}

class _MaskedSensitiveFieldBody extends StatefulWidget {
  const _MaskedSensitiveFieldBody({
    required this.label,
    required this.maskedValue,
    required this.canReveal,
    this.onReveal,
  });

  final String label;
  final String maskedValue;
  final bool canReveal;
  final Future<String?> Function()? onReveal;

  @override
  State<_MaskedSensitiveFieldBody> createState() =>
      _MaskedSensitiveFieldBodyState();
}

class _MaskedSensitiveFieldBodyState extends State<_MaskedSensitiveFieldBody> {
  String? _revealed;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final display = _revealed ?? widget.maskedValue;

    return Material(
      color: AppColors.surfaceDefault,
      child: ListTile(
        title: Text(widget.label),
        subtitle: Text(display),
        trailing: widget.canReveal && widget.onReveal != null
            ? TextButton(
                onPressed: _loading
                    ? null
                    : () async {
                        setState(() => _loading = true);
                        try {
                          final value = await widget.onReveal!();
                          if (value != null && mounted) {
                            setState(() => _revealed = value);
                          }
                        } finally {
                          if (mounted) setState(() => _loading = false);
                        }
                      },
                child: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Reveal'),
              )
            : null,
      ),
    );
  }
}
