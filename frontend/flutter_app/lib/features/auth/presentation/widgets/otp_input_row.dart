import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../theme/app_theme_tokens.dart';

class OtpInputRow extends StatefulWidget {
  const OtpInputRow({
    super.key,
    required this.onCompleted,
    this.onChanged,
    this.error = false,
  });

  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final bool error;

  @override
  State<OtpInputRow> createState() => OtpInputRowState();
}

class OtpInputRowState extends State<OtpInputRow>
    with SingleTickerProviderStateMixin {
  static const _length = 6;

  final _controllers = List.generate(_length, (_) => TextEditingController());
  final _focusNodes = List.generate(_length, (_) => FocusNode());
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didUpdateWidget(OtpInputRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.error && widget.error) {
      _shakeController.forward(from: 0);
    }
  }

  String get value => _controllers.map((c) => c.text).join();

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    widget.onChanged?.call('');
  }

  @override
  void dispose() {
    _shakeController.dispose();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onChanged(int index, String v) {}

  KeyEventResult _onKey(int index, KeyEvent event) {
    throw UnimplementedError();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.error
        ? AppColors.error
        : AppColors.borderDefault;

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final dx = widget.error && t > 0
            ? 8 *
                  (t < 0.5 ? t * 4 : (1 - t) * 4) *
                  (t < 0.25 || (t > 0.5 && t < 0.75) ? 1 : -1)
            : 0.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s2),
            SizedBox(
              width: 44,
              height: 56,
              child: KeyboardListener(
                focusNode: FocusNode(),
                onKeyEvent: (e) => _onKey(i, e),
                child: TextField(
                  controller: _controllers[i],
                  focusNode: _focusNodes[i],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  style: AppTypography.bodyLarge,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide(color: borderColor, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    filled: widget.error,
                    fillColor: widget.error
                        ? AppColors.errorSubtle
                        : AppColors.background,
                  ),
                  onChanged: (v) => _onChanged(i, v),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
