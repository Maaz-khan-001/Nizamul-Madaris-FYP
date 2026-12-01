import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/location_reference.dart';
import '../../../../core/utils/platform_file_image_provider.dart';
import '../../../../core/utils/validators.dart';
import '../../../../services/rbac/rbac_helper.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/module2_dto.dart';
import '../module2_feedback.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_layout.dart';
import '../widgets/tenant_record_card.dart';

part 'staff_jobs_staff_list.dart';
part 'staff_jobs_staff_editor.dart';
part 'staff_jobs_staff_sections.dart';
part 'staff_jobs_postings.dart';
part 'staff_jobs_applications.dart';
