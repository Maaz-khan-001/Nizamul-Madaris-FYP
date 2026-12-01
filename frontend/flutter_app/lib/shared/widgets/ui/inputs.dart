import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../theme/app_theme_tokens.dart';
import 'uploaded_file_card.dart';
import '../../../shared/widgets/form_pickers.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.urduLabel,
    this.hint,
    this.hintStyle,
    this.helperText,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.textDirection,
    this.style,
    this.onChanged,
    this.onFieldSubmitted,
    this.leadingIcon,
    this.trailingIcon,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.focusNode,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onTap,
    this.showLanguageToggle = false,
  });

  final String label;
  final String? urduLabel;
  final String? hint;
  final TextStyle? hintStyle;
  final String? helperText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextDirection? textDirection;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final FocusNode? focusNode;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final VoidCallback? onTap;
  final bool showLanguageToggle;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focusNode;
  String? _error;
  bool _touched = false;
  TextDirection? _currentDirection;

  @override
  void initState() {
    super.initState();
    _currentDirection = widget.textDirection;
    if (_currentDirection == null &&
        widget.showLanguageToggle &&
        RegExp(r'[؀-ۿ]').hasMatch(widget.controller?.text ?? '')) {
      _currentDirection = TextDirection.rtl;
    }
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.textDirection != oldWidget.textDirection &&
        _currentDirection == null) {
      _currentDirection = widget.textDirection;
    }
  }

  void _toggleLanguage() {
    setState(() {
      if (_currentDirection == TextDirection.rtl) {
        _currentDirection = TextDirection.ltr;
      } else {
        _currentDirection = TextDirection.rtl;
      }
    });
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && !_touched) {
      setState(() {
        _touched = true;
        _error = widget.validator?.call(widget.controller?.text);
      });
    }
  }

  void _onChanged(String value) {
    if (_touched) {
      final nextError = widget.validator?.call(value);
      if (nextError != _error) setState(() => _error = nextError);
    }
    widget.onChanged?.call(value);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  Widget _buildLabelHeader(BuildContext context) {
    final label = _LabelRow(label: widget.label, urduLabel: widget.urduLabel);
    if (!widget.showLanguageToggle) return label;

    final languageToggle = InkWell(
      onTap: _toggleLanguage,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
        child: Text(
          _currentDirection == TextDirection.rtl
              ? 'English keyboard'
              : 'اردو کی بورڈ',
          style: AppTypography.urduLabel.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 420 ||
            MediaQuery.textScalerOf(context).scale(16) > 21;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label,
              const SizedBox(height: AppSpacing.s1),
              Align(alignment: Alignment.centerRight, child: languageToggle),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: label),
            languageToggle,
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelHeader(context),
        const SizedBox(height: AppSpacing.s1),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textDirection: _currentDirection ?? widget.textDirection,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          autofocus: widget.autofocus,
          obscureText: widget.obscureText,
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          style:
              (widget.style ??
                      (widget.showLanguageToggle &&
                              _currentDirection == TextDirection.rtl
                          ? AppTypography.urduBody
                          : AppTypography.body))
                  .copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: widget.hintStyle,
            helperText: widget.helperText,
            errorText: _touched ? _error : null,
            prefixIcon: widget.leadingIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                    ),
                    child: IconTheme(
                      data: const IconThemeData(
                        color: AppColors.primary,
                        size: 20,
                      ),
                      child: widget.leadingIcon!,
                    ),
                  )
                : null,
            suffixIcon: widget.trailingIcon,
          ),
          validator: (v) {
            final err = widget.validator?.call(v);
            if (!_touched || err != _error) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _touched = true;
                    _error = err;
                  });
                }
              });
            }
            return err;
          },
          onChanged: _onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
        ),
      ],
    );
  }
}

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.label,
    this.urduLabel,
    this.hint,
    this.helperText,
    this.controller,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.focusNode,
    this.leadingIcon,
  });

  final String label;
  final String? urduLabel;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final Widget? leadingIcon;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      urduLabel: widget.urduLabel,
      hint: widget.hint,
      helperText: widget.helperText,
      controller: widget.controller,
      validator: widget.validator,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      focusNode: widget.focusNode,
      obscureText: _obscure,
      leadingIcon:
          widget.leadingIcon ??
          const Icon(
            Icons.lock_outline_rounded,
            size: 20,
            color: AppColors.textTertiary,
          ),
      trailingIcon: IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.textTertiary,
          size: 20,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    this.urduLabel,
    required this.items,
    this.value,
    this.hint,
    this.onChanged,
    this.validator,
    this.leadingIcon,
  });

  final String label;
  final String? urduLabel;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final String? hint;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final Widget? leadingIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabelRow(label: label, urduLabel: urduLabel),
        const SizedBox(height: AppSpacing.s1),
        DropdownButtonFormField<T>(
          key: ValueKey<T?>(value),
          initialValue: items.any((item) => item.value == value) ? value : null,
          items: items,
          onChanged: onChanged,
          validator: validator,
          isExpanded: true,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w400,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
          dropdownColor: AppColors.surfaceDefault,
          decoration: InputDecoration(
            prefixIcon: leadingIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                    ),
                    child: IconTheme(
                      data: const IconThemeData(
                        color: AppColors.primary,
                        size: 20,
                      ),
                      child: leadingIcon!,
                    ),
                  )
                : null,
          ),
          hint: hint != null
              ? Text(
                  hint!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textTertiary,
                  ),
                )
              : null,
          selectedItemBuilder: (context) => items
              .map(
                (item) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DefaultTextStyle(
                    style: AppTypography.body.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: item.child,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class AppDatePicker extends StatelessWidget {
  const AppDatePicker({
    super.key,
    required this.label,
    this.urduLabel,
    this.value,
    this.hint = 'Select date',
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.validator,
  });

  final String label;
  final String? urduLabel;
  final DateTime? value;
  final String hint;
  final ValueChanged<DateTime>? onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? Function(DateTime?)? validator;

  @override
  Widget build(BuildContext context) {
    final display = value != null
        ? '${value!.day.toString().padLeft(2, '0')}/'
              '${value!.month.toString().padLeft(2, '0')}/'
              '${value!.year}'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabelRow(label: label, urduLabel: urduLabel),
        const SizedBox(height: AppSpacing.s1),
        FormField<DateTime>(
          key: ValueKey<String>('date-${value?.toIso8601String() ?? 'empty'}'),
          initialValue: value,
          validator: validator != null ? (_) => validator!(value) : null,
          builder: (field) {
            return InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: onChanged == null
                  ? null
                  : () async {
                      final first = firstDate ?? DateTime(1900);
                      final last = lastDate ?? DateTime(2100);
                      var initial = value ?? DateTime.now();
                      if (initial.isBefore(first)) initial = first;
                      if (initial.isAfter(last)) initial = last;
                      final picked = await Future<dynamic>.value();
                      if (picked != null) {
                        onChanged!(picked);
                        field.didChange(picked);
                      }
                    },
              child: InputDecorator(
                isEmpty: display == null,
                decoration: InputDecoration(
                  hintText: hint,
                  errorText: field.errorText,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.s3),
                    child: Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                child: Text(
                  display ?? '',
                  style: AppTypography.body.copyWith(
                    color: display == null
                        ? AppColors.textTertiary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class AppSearchableDropdown<T> extends StatelessWidget {
  const AppSearchableDropdown({
    super.key,
    required this.label,
    this.urduLabel,
    required this.items,
    required this.itemLabel,
    this.value,
    this.hint = 'Select…',
    this.onChanged,
    this.enabled = true,
    this.validator,
    this.leadingIcon,
  });

  final String label;
  final String? urduLabel;
  final List<T> items;
  final String Function(T) itemLabel;
  final T? value;
  final String hint;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final String? Function(T?)? validator;
  final Widget? leadingIcon;

  Future<void> _openPicker(BuildContext context) async {
    if (!enabled || onChanged == null) return;
    final selected = await showAppSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _SearchablePickerSheet<T>(
        items: items,
        itemLabel: itemLabel,
        title: label,
      ),
    );
    if (selected != null) {
      onChanged!(selected);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Form.maybeOf(context)?.validate();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = value != null ? itemLabel(value as T) : hint;
    final isPlaceholder = value == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabelRow(label: label, urduLabel: urduLabel),
        const SizedBox(height: AppSpacing.s1),
        GestureDetector(
          onTap: enabled ? () => _openPicker(context) : null,
          child: AbsorbPointer(
            child: TextFormField(
              readOnly: true,
              enabled: enabled,
              validator: validator != null ? (_) => validator!(value) : null,
              decoration: InputDecoration(
                hintText: display,
                hintStyle: AppTypography.body.copyWith(
                  color: isPlaceholder
                      ? AppColors.textTertiary
                      : AppColors.textPrimary,
                ),
                prefixIcon: leadingIcon != null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s3,
                        ),
                        child: IconTheme(
                          data: const IconThemeData(
                            color: AppColors.primary,
                            size: 20,
                          ),
                          child: leadingIcon!,
                        ),
                      )
                    : null,
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchablePickerSheet<T> extends StatefulWidget {
  const _SearchablePickerSheet({
    required this.items,
    required this.itemLabel,
    required this.title,
  });

  final List<T> items;
  final String Function(T) itemLabel;
  final String title;

  @override
  State<_SearchablePickerSheet<T>> createState() =>
      _SearchablePickerSheetState<T>();
}

class _SearchablePickerSheetState<T> extends State<_SearchablePickerSheet<T>> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<T> get _filtered {
    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return widget.items
        .where((item) => widget.itemLabel(item).toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Text(widget.title, style: AppTypography.h6),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search…',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Expanded(
                child: ListView.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) {
                    final item = _filtered[i];
                    return Material(
                      color: AppColors.surfaceDefault,
                      child: ListTile(
                        title: Text(widget.itemLabel(item)),
                        onTap: () => Navigator.of(context).pop(item),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppYearPicker extends StatefulWidget {
  const AppYearPicker({
    super.key,
    required this.label,
    this.urduLabel,
    this.value,
    this.hint = 'Select year',
    this.onChanged,
    this.firstYear = 1800,
    this.lastYear,
    this.validator,
  });

  final String label;
  final String? urduLabel;
  final int? value;
  final String hint;
  final ValueChanged<int>? onChanged;
  final int firstYear;
  final int? lastYear;
  final String? Function(int?)? validator;

  @override
  State<AppYearPicker> createState() => _AppYearPickerState();
}

class _AppYearPickerState extends State<AppYearPicker> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value?.toString() ?? '');
  }

  @override
  void didUpdateWidget(AppYearPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = widget.value?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabelRow(label: widget.label, urduLabel: widget.urduLabel),
        const SizedBox(height: AppSpacing.s1),
        GestureDetector(
          onTap: () async {
            final picked = await Future<dynamic>.value();
            if (picked != null) {
              widget.onChanged?.call(picked.year);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) Form.maybeOf(context)?.validate();
              });
            }
          },
          child: AbsorbPointer(
            child: TextFormField(
              readOnly: true,
              controller: _controller,
              style: AppTypography.body.copyWith(color: AppColors.textPrimary),
              validator: widget.validator != null
                  ? (_) => widget.validator!(widget.value)
                  : null,
              decoration: InputDecoration(
                hintText: widget.hint,
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(AppSpacing.s3),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AppFileUpload extends StatefulWidget {
  const AppFileUpload({
    super.key,
    required this.label,
    this.urduLabel,
    this.allowedExtensions = const ['pdf', 'jpg', 'png'],
    this.maxSizeKb = 5120,
    this.onFileSelected,
    this.onFileRemoved,
  });

  final String label;
  final String? urduLabel;
  final List<String> allowedExtensions;
  final int maxSizeKb;
  final ValueChanged<PlatformFile>? onFileSelected;
  final VoidCallback? onFileRemoved;

  @override
  State<AppFileUpload> createState() => _AppFileUploadState();
}

class _AppFileUploadState extends State<AppFileUpload> {
  PlatformFile? _file;
  String? _error;

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.allowedExtensions,
      withData: true,
    );
    if (result == null) return;
    final file = result.files.single;
    if (file.size > widget.maxSizeKb * 1024) {
      setState(
        () => _error = 'File exceeds ${widget.maxSizeKb ~/ 1024} MB limit',
      );
      return;
    }
    setState(() {
      _file = file;
      _error = null;
    });
    widget.onFileSelected?.call(file);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabelRow(label: widget.label, urduLabel: widget.urduLabel),
        const SizedBox(height: AppSpacing.s1),
        _file == null
            ? _UploadZone(onTap: _pick, extensions: widget.allowedExtensions)
            : UploadedFileCard(
                filename: _file!.name,
                fileSizeBytes: _file!.size,
                onDelete: () {
                  setState(() => _file = null);
                  widget.onFileRemoved?.call();
                },
              ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            _error!,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

class _UploadZone extends StatelessWidget {
  const _UploadZone({required this.onTap, required this.extensions});

  final VoidCallback onTap;
  final List<String> extensions;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s6),
        decoration: BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.borderStrong,
            width: 1.5,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              size: 24,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'Click to upload',
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.s1),
            Wrap(
              spacing: AppSpacing.s2,
              children: extensions
                  .map(
                    (e) => Chip(
                      label: Text(
                        e.toUpperCase(),
                        style: AppTypography.caption,
                      ),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelRow extends StatelessWidget {
  const _LabelRow({required this.label, this.urduLabel});

  final String label;
  final String? urduLabel;

  @override
  Widget build(BuildContext context) {
    if (urduLabel == null) {
      return Text(label, style: AppTypography.formLabel);
    }
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.formLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Text(
            urduLabel!,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
