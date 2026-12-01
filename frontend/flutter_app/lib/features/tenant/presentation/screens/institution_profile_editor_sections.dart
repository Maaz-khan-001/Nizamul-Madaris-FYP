part of 'institution_profile_editor_screen.dart';

class _SyllabusSummary extends StatelessWidget {
  const _SyllabusSummary({
    required this.state,
    required this.isHybrid,
    required this.onRetry,
  });

  final AsyncValue<List<SyllabusDocumentDto>> state;
  final bool isHybrid;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return state.when(
      loading: () => const AppSkeleton(width: double.infinity, height: 112),
      error: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Could not load syllabus summary.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppTextButton(label: 'Retry', onPressed: onRetry),
        ],
      ),
      data: (documents) {
        final madrasaCount = documents
            .where((document) => document.trackType == 'madrasa')
            .length;
        final schoolCount = documents
            .where((document) => document.trackType == 'school')
            .length;
        final dated =
            documents.where((document) => document.createdAt != null).toList()
              ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
        final lastUpdated = dated.isEmpty
            ? 'Not available'
            : _dateLabel(dated.first.createdAt!);
        final summary = isHybrid
            ? '$madrasaCount Madrasa track documents · $schoolCount School track documents. Last updated: $lastUpdated.'
            : '$madrasaCount syllabus documents on file. Last updated: $lastUpdated.';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(summary, style: AppTypography.body),
            const SizedBox(height: AppSpacing.s4),
            Tooltip(
              message:
                  'Syllabus management is available from the dedicated syllabus screen.',
              child: AppOutlineButton(
                label: 'Manage Syllabus',
                urduLabel: 'نصاب منظم کریں',
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                onPressed: () =>
                    context.push(Routes.tenantAcademicsSyllabusFiles),
              ),
            ),
          ],
        );
      },
    );
  }

  static String _dateLabel(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}

class _AboutMadrasaSection extends StatefulWidget {
  const _AboutMadrasaSection({
    required this.canEdit,
    required this.controller,
    required this.characterCount,
    required this.onChanged,
  });

  final bool canEdit;
  final TextEditingController controller;
  final int characterCount;
  final ValueChanged<String> onChanged;

  @override
  State<_AboutMadrasaSection> createState() => _AboutMadrasaSectionState();
}

class _AboutMadrasaSectionState extends State<_AboutMadrasaSection> {
  TextDirection _currentDirection = TextDirection.rtl;

  void _toggleLanguage() {}

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FeaturedSectionHeader(
            icon: Icons.public_rounded,
            title: 'About Madrasa',
            urduTitle: 'مدرسے کا تعارف',
            subtitle: 'Describe your vision and history',
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              const Expanded(
                child: _InlineFieldLabel(
                  english: 'Description (Urdu)',
                  urdu: 'مختصر تعارف',
                ),
              ),
              InkWell(
                onTap: _toggleLanguage,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6.0,
                    vertical: 2.0,
                  ),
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
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          TextFormField(
            controller: widget.controller,
            readOnly: !widget.canEdit,
            maxLines: 6,
            maxLength: _descriptionUrMaxLength,
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            textDirection: _currentDirection,
            style: AppTypography.urduBody,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceDefault,
              contentPadding: const EdgeInsets.all(AppSpacing.s4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.borderDefault),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.borderDefault),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) return null;
              return AppValidators.minLength(
                trimmed,
                10,
                fieldName: 'About madrasa',
              );
            },
            onChanged: widget.onChanged,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${widget.characterCount} / $_descriptionUrMaxLength CHARACTERS',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdmissionsSection extends StatelessWidget {
  const _AdmissionsSection({
    required this.canEdit,
    required this.settings,
    required this.onAcceptingChanged,
    required this.onLastDateChanged,
    required this.onEntryTestDateChanged,
    required this.onRemoveDocument,
    required this.onAddDocument,
  });

  final bool canEdit;
  final _AdmissionSettings settings;
  final ValueChanged<bool> onAcceptingChanged;
  final ValueChanged<DateTime?> onLastDateChanged;
  final ValueChanged<DateTime?> onEntryTestDateChanged;
  final ValueChanged<String> onRemoveDocument;
  final VoidCallback onAddDocument;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FeaturedSectionHeader(
            icon: Icons.school_outlined,
            title: 'Admissions',
            urduTitle: 'داخلہ',
            subtitle: 'Enrollment portal settings',
            trailing: AppStatusBadge(
              label: settings.acceptingApplications ? 'Open' : 'Closed',
              type: settings.acceptingApplications
                  ? BadgeType.success
                  : BadgeType.inactive,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s2,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Accepting Applications',
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Switch(
                  value: settings.acceptingApplications,
                  onChanged: canEdit ? onAcceptingChanged : null,
                  activeTrackColor: AppColors.primary.withValues(alpha: 0.35),
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppDatePicker(
            label: 'Last Date',
            urduLabel: 'آخری تاریخ',
            value: settings.lastDate,
            onChanged: canEdit ? onLastDateChanged : null,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppDatePicker(
            label: 'Entry Test Date',
            urduLabel: 'انٹری ٹیسٹ کی تاریخ',
            value: settings.entryTestDate,
            onChanged: canEdit ? onEntryTestDateChanged : null,
          ),
          const SizedBox(height: AppSpacing.s4),
          const Text('Required Documents', style: AppTypography.formLabel),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final document in settings.requiredDocuments)
                InputChip(
                  label: Text(document),
                  deleteIcon: canEdit
                      ? const Icon(Icons.close_rounded, size: 16)
                      : null,
                  onDeleted: canEdit ? () => onRemoveDocument(document) : null,
                  backgroundColor: AppColors.primarySubtle,
                  side: BorderSide.none,
                  labelStyle: AppTypography.bodySmall,
                ),
              if (canEdit)
                Material(
                  color: AppColors.primarySubtle,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onAddDocument,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      child: _fieldIcon(Icons.add_rounded),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CampusGallerySection extends StatelessWidget {
  const _CampusGallerySection({
    required this.canEdit,
    required this.photos,
    required this.previewBytes,
    required this.uploading,
    required this.onUpload,
    required this.onDelete,
    required this.onReorder,
  });

  final bool canEdit;
  final List<ProfileDocumentDto> photos;
  final Map<String, Uint8List> previewBytes;
  final bool uploading;
  final VoidCallback onUpload;
  final ValueChanged<String> onDelete;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Campus Gallery', style: AppTypography.h5)),
              Text(
                'کیمپس کی تصاویر',
                style: _primaryUrduTitleStyle.copyWith(fontSize: 16),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = AppSpacing.s3;
              const columns = 3;
              final tileSize =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;

              final tiles = <Widget>[
                if (canEdit)
                  _GalleryUploadTile(
                    size: tileSize,
                    uploading: uploading,
                    onTap: uploading ? null : onUpload,
                  ),
                for (var index = 0; index < photos.length; index++)
                  _GalleryPhotoTile(
                    key: ValueKey(photos[index].id),
                    photo: photos[index],
                    size: tileSize,
                    previewBytes: previewBytes[photos[index].id],
                    onDelete: canEdit ? () => onDelete(photos[index].id) : null,
                    dragIndex: canEdit ? index : null,
                    onAcceptReorder: canEdit ? onReorder : null,
                  ),
              ];

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: tiles,
              );
            },
          ),
          if (canEdit && photos.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s3),
            Center(
              child: Text(
                'DRAG TO REORDER CAMPUS IMAGES',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GalleryUploadTile extends StatelessWidget {
  const _GalleryUploadTile({
    required this.size,
    required this.uploading,
    this.onTap,
  });

  final double size;
  final bool uploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: AppColors.borderDefault,
              style: BorderStyle.solid,
            ),
          ),
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: AppColors.borderDefault,
              radius: AppRadius.lg,
            ),
            child: Center(
              child: uploading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _fieldIcon(Icons.image_outlined),
                        const SizedBox(height: AppSpacing.s1),
                        Text(
                          'UPLOAD',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _GalleryPhotoTile extends StatelessWidget {
  const _GalleryPhotoTile({
    super.key,
    required this.photo,
    required this.size,
    this.previewBytes,
    this.onDelete,
    this.dragIndex,
    this.onAcceptReorder,
  });

  final ProfileDocumentDto photo;
  final double size;
  final Uint8List? previewBytes;
  final VoidCallback? onDelete;
  final int? dragIndex;
  final void Function(int oldIndex, int newIndex)? onAcceptReorder;

  DecorationImage? _photoImage() {
    if (photo.downloadUrl != null && photo.downloadUrl!.isNotEmpty) {
      return DecorationImage(
        image: NetworkImage(photo.downloadUrl!),
        fit: BoxFit.cover,
      );
    }
    if (previewBytes != null) {
      return DecorationImage(
        image: MemoryImage(previewBytes!),
        fit: BoxFit.cover,
      );
    }
    return null;
  }

  Widget _buildPhoto({double opacity = 1}) {
    final image = _photoImage();
    return Opacity(
      opacity: opacity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderDefault),
              image: image,
            ),
            child: image == null
                ? Center(child: _fieldIcon(Icons.image_outlined))
                : null,
          ),
          if (onDelete != null)
            Positioned(
              top: -6,
              right: -6,
              child: Material(
                color: AppColors.error,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onDelete,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.textInverse,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tile = _buildPhoto();
    if (dragIndex == null || onAcceptReorder == null) return tile;

    return LongPressDraggable<int>(
      data: dragIndex,
      feedback: Material(
        color: Colors.transparent,
        child: _buildPhoto(opacity: 0.85),
      ),
      childWhenDragging: _buildPhoto(opacity: 0.35),
      child: DragTarget<int>(
        onAcceptWithDetails: (details) {
          onAcceptReorder!(details.data, dragIndex!);
        },
        builder: (context, candidate, rejected) {
          final highlighted = candidate.isNotEmpty;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: highlighted
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.primary, width: 2),
                  )
                : null,
            child: tile,
          );
        },
      ),
    );
  }
}

class _AddRequiredDocumentDialog extends StatefulWidget {
  const _AddRequiredDocumentDialog();

  @override
  State<_AddRequiredDocumentDialog> createState() =>
      _AddRequiredDocumentDialogState();
}

class _AddRequiredDocumentDialogState
    extends State<_AddRequiredDocumentDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s6,
      ),
      title: Text('Add Document', style: AppTypography.h6),
      content: SizedBox(
        width: 280,
        child: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Document name',
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s3,
      ),
      actions: [
        AppTextButton(label: 'Cancel', onPressed: () => Navigator.pop(context)),
        AppPrimaryButton(label: 'Add', isSmall: true, onPressed: _submit),
      ],
    );
  }
}

class _SchoolClassDraft {
  const _SchoolClassDraft({
    required this.name,
    required this.code,
    required this.sortOrder,
    required this.sections,
  });

  final String name;
  final String code;
  final int sortOrder;
  final List<String> sections;
}

class _SchoolClassDialog extends StatefulWidget {
  const _SchoolClassDialog();

  SchoolClassDto? get schoolClass => null;

  @override
  State<_SchoolClassDialog> createState() => _SchoolClassDialogState();
}

class _SchoolClassDialogState extends State<_SchoolClassDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final TextEditingController _sortOrder;
  late final TextEditingController _sections;

  @override
  void initState() {
    super.initState();
    final item = widget.schoolClass;
    _name = TextEditingController(text: item?.displayName ?? '');
    _code = TextEditingController(text: item?.code ?? '');
    _sortOrder = TextEditingController(text: '${item?.sortOrder ?? 0}');
    _sections = TextEditingController(
      text: item?.sections.map((section) => section.name).join(', ') ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _sortOrder.dispose();
    _sections.dispose();
    super.dispose();
  }

  String _suggestCode(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  void _save() {}

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.schoolClass == null ? 'Add School Class' : 'Edit School Class',
    ),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Class name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a class name.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s4),
            TextFormField(
              controller: _code,
              decoration: const InputDecoration(
                labelText: 'Class code (optional)',
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            TextFormField(
              controller: _sortOrder,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Sort order'),
            ),
            const SizedBox(height: AppSpacing.s4),
            TextFormField(
              controller: _sections,
              decoration: const InputDecoration(
                labelText: 'Sections (optional)',
                helperText:
                    'Separate sections with commas, for example A, B, C.',
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save Class')),
    ],
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.urduTitle,
    required this.child,
  });

  final String title;
  final String urduTitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BilingualRow(
            english: title,
            urdu: urduTitle,
            englishStyle: AppTypography.h6,
            urduStyle: _primaryUrduTitleStyle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: AppSpacing.s4),
          Divider(
            height: 1,
            indent: AppSpacing.s2,
            endIndent: AppSpacing.s2,
            color: AppColors.primary.withValues(alpha: 0.35),
          ),
          const SizedBox(height: AppSpacing.s4),
          child,
        ],
      ),
    );
  }
}

class _TypeSection extends StatelessWidget {
  const _TypeSection({
    required this.canEdit,
    required this.type,
    required this.onTypeChanged,
  });

  final bool canEdit;
  final InstitutionType type;
  final ValueChanged<InstitutionType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _typeTile('صرف مدرسہ', InstitutionType.madrasaOnly),
        const SizedBox(height: AppSpacing.s2),
        _typeTile(
          'Madrasa + School (Hybrid) / مدرسہ + اسکول (ہائبرڈ)',
          InstitutionType.hybrid,
        ),
      ],
    );
  }

  Widget _typeTile(String label, InstitutionType value) {
    final selected = type == value;
    return InkWell(
      onTap: canEdit ? () => onTypeChanged(value) : null,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderDefault,
          ),
          color: selected ? AppColors.primarySubtle : null,
        ),
        child: Text(label, style: AppTypography.body),
      ),
    );
  }
}

class _ProfileChipSelector extends StatelessWidget {
  const _ProfileChipSelector({
    required this.icon,
    required this.titleEn,
    required this.titleUr,
    required this.options,
    required this.selectedIds,
    required this.multiSelect,
    required this.enabled,
    required this.onChanged,
  });

  final IconData icon;
  final String titleEn;
  final String titleUr;
  final List<({String id, String label})> options;
  final Set<String> selectedIds;
  final bool multiSelect;
  final bool enabled;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: AppSpacing.s2),
            Expanded(child: Text(titleEn, style: AppTypography.formLabel)),
          ],
        ),
        Text(
          titleUr,
          style: AppTypography.urduLabel.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: options.map((option) {
            final selected = selectedIds.contains(option.id);
            return FilterChip(
              label: Text(
                option.label,
                style: AppTypography.bodySmall.copyWith(
                  color: selected
                      ? AppColors.textInverse
                      : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              selected: selected,
              backgroundColor: AppColors.surfaceDefault,
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.borderStrong,
              ),
              onSelected: enabled
                  ? (value) {
                      final next = Set<String>.from(selectedIds);
                      if (multiSelect) {
                        if (value) {
                          next.add(option.id);
                        } else {
                          next.remove(option.id);
                        }
                      } else {
                        next
                          ..clear()
                          ..addAll(value ? {option.id} : {});
                      }
                      onChanged(next);
                    }
                  : null,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ProfileEditorSkeleton extends StatelessWidget {
  const _ProfileEditorSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              const AppSkeleton(width: 44, height: 44),
              const SizedBox(width: AppSpacing.s3),
              const Expanded(
                child: AppSkeleton(width: double.infinity, height: 44),
              ),
              const SizedBox(width: AppSpacing.s3),
              const AppSkeleton(width: 112, height: 40),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.s4),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s8),
            itemBuilder: (_, _) =>
                const AppSkeleton(width: double.infinity, height: 220),
          ),
        ),
      ],
    );
  }
}

class _FeaturedSectionHeader extends StatelessWidget {
  const _FeaturedSectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.urduTitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? urduTitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.primarySubtle,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: Text(title, style: AppTypography.h5)),
                  if (urduTitle != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Text(
                      urduTitle!,
                      style: _primaryUrduTitleStyle.copyWith(fontSize: 16),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                    ),
                  ],
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    trailing!,
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InlineFieldLabel extends StatelessWidget {
  const _InlineFieldLabel({required this.english, required this.urdu});

  final String english;
  final String urdu;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(english, style: AppTypography.formLabel)),
        Text(
          urdu,
          style: _primaryUrduLabelStyle,
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}
