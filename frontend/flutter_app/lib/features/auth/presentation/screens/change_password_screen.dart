import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../widgets/auth_field_icons.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  bool get _hasLength => _newController.text.length >= 8;
  bool get _hasUpper => RegExp(r'[A-Z]').hasMatch(_newController.text);
  bool get _hasNumber => RegExp(r'\d').hasMatch(_newController.text);
  bool get _isDifferent =>
      _newController.text.isNotEmpty &&
      _newController.text != _currentController.text;

  int get _strengthScore {
    return 0;
  }

  bool get _passwordsMatch =>
      _confirmController.text.isNotEmpty &&
      _confirmController.text == _newController.text;

  bool get _isFormValid =>
      _currentController.text.isNotEmpty &&
      _strengthScore == 4 &&
      _passwordsMatch;

  @override
  void initState() {
    super.initState();
    _currentController.addListener(_onInputChanged);
    _newController.addListener(_onInputChanged);
    _confirmController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {}

  Color _getStrengthColor(int score) {
    switch (score) {
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 3:
        return const Color(0xFFEAB308);
      case 4:
        return AppColors.success;
      default:
        return AppColors.borderDefault;
    }
  }

  String _fallbackRoute(BuildContext context) {
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pagePadding = width >= 600 ? AppSpacing.s6 : AppSpacing.s4;

    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      body: Column(
        children: [
          TenantSubpageHeader(
            fallbackRoute: _fallbackRoute(context),
            titleEn: 'Change Password',
            titleUr: 'پاس ورڈ تبدیل کریں',
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(pagePadding),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppCard(
                          floating: true,
                          padding: const EdgeInsets.all(AppSpacing.s5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                controller: _currentController,
                                label: 'Current password',
                                urduLabel: 'موجودہ پاس ورڈ',
                                obscureText: _obscureCurrent,
                                leadingIcon: AuthFieldIcons.password,
                                trailingIcon: IconButton(
                                  icon: Icon(
                                    _obscureCurrent
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 20,
                                    color: AppColors.textTertiary,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureCurrent = !_obscureCurrent,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s4),

                              AppTextField(
                                controller: _newController,
                                label: 'New password',
                                urduLabel: 'نیا پاس ورڈ',
                                hint: 'Enter a strong password',
                                obscureText: _obscureNew,
                                leadingIcon: AuthFieldIcons.security,
                                trailingIcon: IconButton(
                                  icon: Icon(
                                    _obscureNew
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 20,
                                    color: AppColors.textTertiary,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureNew = !_obscureNew,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s3),

                              Row(
                                children: List.generate(4, (index) {
                                  final filled = index < _strengthScore;
                                  return Expanded(
                                    child: Container(
                                      height: 4,
                                      margin: EdgeInsets.only(
                                        right: index < 3 ? 4 : 0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: filled
                                            ? _getStrengthColor(_strengthScore)
                                            : AppColors.borderDefault,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: AppSpacing.s3),

                              Wrap(
                                spacing: AppSpacing.s2,
                                runSpacing: AppSpacing.s2,
                                children: [
                                  _RuleChip(
                                    label: '8+ characters',
                                    met: _hasLength,
                                  ),
                                  _RuleChip(
                                    label: 'Uppercase letter',
                                    met: _hasUpper,
                                  ),
                                  _RuleChip(
                                    label: 'One number',
                                    met: _hasNumber,
                                  ),
                                  _RuleChip(
                                    label: 'Different from current',
                                    met: _isDifferent,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s4),

                              AppTextField(
                                controller: _confirmController,
                                label: 'Confirm new password',
                                urduLabel: 'نئے پاس ورڈ کی تصدیق',
                                hint: 'Re-enter new password',
                                obscureText: _obscureConfirm,
                                leadingIcon: AuthFieldIcons.password,
                                trailingIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 20,
                                    color: AppColors.textTertiary,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                ),
                              ),
                              if (_confirmController.text.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.s2),
                                Row(
                                  children: [
                                    Icon(
                                      _passwordsMatch
                                          ? Icons.check_circle_rounded
                                          : Icons.cancel_rounded,
                                      size: 14,
                                      color: _passwordsMatch
                                          ? AppColors.success
                                          : AppColors.error,
                                    ),
                                    const SizedBox(width: AppSpacing.s1),
                                    Text(
                                      _passwordsMatch
                                          ? 'Passwords match. (پاس ورڈز مطابقت رکھتے ہیں)'
                                          : 'Passwords do not match. (پاس ورڈز مطابقت نہیں رکھتے)',
                                      style: AppTypography.caption.copyWith(
                                        color: _passwordsMatch
                                            ? AppColors.success
                                            : AppColors.error,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: AppSpacing.s5),

                              AppPrimaryButton(
                                label: 'Update password',
                                urduLabel: 'پاس ورڈ محفوظ کریں',
                                isLoading: _isSubmitting,
                                onPressed: _isFormValid ? _handleSubmit : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),

                        Text(
                          'Security activity is audit logged. · حفاظتی سرگرمیاں آڈٹ لاگ میں محفوظ کی جاتی ہیں۔',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: met ? AppColors.successSubtle : AppColors.surfaceCanvas,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: met
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.borderDefault,
        ),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
        runSpacing: 2,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 14,
            color: met ? AppColors.success : AppColors.textTertiary,
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: met ? AppColors.success : AppColors.textSecondary,
              fontWeight: met ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
