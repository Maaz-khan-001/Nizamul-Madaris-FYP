import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../../app/route_guards.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../../student/presentation/widgets/student_avatar.dart';
import '../../data/models/portfolio_dto.dart';
import '../portfolio_feedback.dart';
import '../providers/portfolio_providers.dart';
import '../widgets/darja_progression_timeline.dart';
import '../../../../shared/widgets/form_pickers.dart';

class StudentPortfolioScreen extends ConsumerStatefulWidget {
  const StudentPortfolioScreen({
    super.key,
    required this.studentId,
    this.isOwnView = false,
  });

  final String studentId;
  final bool isOwnView;

  @override
  ConsumerState<StudentPortfolioScreen> createState() =>
      _StudentPortfolioScreenState();
}

class _StudentPortfolioScreenState extends ConsumerState<StudentPortfolioScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _activeTabIndex = 0;
  String? _selectedTrack;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index != _activeTabIndex) {
        setState(() => _activeTabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final portfolioAsync = _selectedTrack == null
        ? (widget.isOwnView
              ? ref.watch(myPortfolioHomeProvider)
              : ref.watch(studentPortfolioHomeProvider(widget.studentId)))
        : (widget.isOwnView
              ? ref.watch(trackedMyPortfolioHomeProvider(_selectedTrack))
              : ref.watch(
                  trackedStudentPortfolioHomeProvider((
                    studentId: widget.studentId,
                    trackType: _selectedTrack,
                  )),
                ));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: portfolioAsync.when(
        loading: () => Column(
          children: [
            _buildHeader(),
            Expanded(
              child: TenantScrollBody(
                child: Column(
                  children: List.generate(
                    4,
                    (_) => const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.s3),
                      child: AppSkeletonCard(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        error: (e, _) {
          final isUnlinked =
              widget.isOwnView && PortfolioLoadFeedback.isUnlinkedOwnRecord(e);
          if (isUnlinked) {
            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      child: AppEmptyState(
                        icon: Icons.person_search_outlined,
                        title:
                            'Student Record Not Linked / طالب علم ریکارڈ منسلک نہیں',
                        subtitle:
                            'Enter the CNIC / B-Form and date of birth saved by your institution to securely connect this account to your record.',
                        actionLabel: 'Link student record / ریکارڈ منسلک کریں',
                        onAction: () => context.go(Routes.studentRecordLink),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          final feedback = PortfolioLoadFeedback.forError(e);
          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: AppErrorState(
                  title: feedback.title,
                  subtitle: feedback.subtitle,
                  onRetry: _retryPortfolio,
                ),
              ),
            ],
          );
        },
        data: (portfolio) {
          final pInfo = portfolio.personalInfo;
          final resolvedStudentId = pInfo.id.isNotEmpty
              ? pInfo.id
              : widget.studentId;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TenantSubpageHeader(
                fallbackRoute: widget.isOwnView
                    ? Routes.studentDashboard
                    : Routes.tenantStudents,
                titleEn: widget.isOwnView
                    ? 'My Portfolio'
                    : '${pInfo.fullName} Portfolio',
                titleUr: widget.isOwnView
                    ? 'میرا پورٹفولیو'
                    : '${pInfo.fullNameUrdu ?? pInfo.fullName} پورٹفولیو',
              ),

              Expanded(
                child: TenantScrollBody(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s2,
                    AppSpacing.s4,
                    AppSpacing.s8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PortfolioHeroCard(
                        personalInfo: pInfo,
                        isOwnView: widget.isOwnView,
                        onEditRecord: () {
                          context.go(
                            Routes.tenantStudentDetail(resolvedStudentId),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (portfolio.availableTracks.length > 1) ...[
                        _PortfolioTrackSelector(
                          selectedTrack: portfolio.selectedTrack,
                          onSelected: (track) {
                            if (track != portfolio.selectedTrack) {
                              setState(() => _selectedTrack = track);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.s4),
                      ],

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            _PortfolioTabPill(
                              index: 0,
                              icon: Icons.dashboard_outlined,
                              selectedIcon: Icons.dashboard_rounded,
                              labelEn: 'Overview',
                              labelUr: 'جائزہ',
                              isSelected: _activeTabIndex == 0,
                              onTap: () {
                                setState(() => _activeTabIndex = 0);
                                _tabController.animateTo(0);
                              },
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _PortfolioTabPill(
                              index: 1,
                              icon: Icons.school_outlined,
                              selectedIcon: Icons.school_rounded,
                              labelEn: 'Academic',
                              labelUr: 'تعلیمی',
                              isSelected: _activeTabIndex == 1,
                              onTap: () {
                                setState(() => _activeTabIndex = 1);
                                _tabController.animateTo(1);
                              },
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _PortfolioTabPill(
                              index: 2,
                              icon: Icons.calendar_today_outlined,
                              selectedIcon: Icons.calendar_month_rounded,
                              labelEn: 'Attendance',
                              labelUr: 'حاضری',
                              isSelected: _activeTabIndex == 2,
                              onTap: () {
                                setState(() => _activeTabIndex = 2);
                                _tabController.animateTo(2);
                              },
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _PortfolioTabPill(
                              index: 3,
                              icon: Icons.account_balance_wallet_outlined,
                              selectedIcon:
                                  Icons.account_balance_wallet_rounded,
                              labelEn: 'Fees',
                              labelUr: 'فیس',
                              isSelected: _activeTabIndex == 3,
                              onTap: () {
                                setState(() => _activeTabIndex = 3);
                                _tabController.animateTo(3);
                              },
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _PortfolioTabPill(
                              index: 4,
                              icon: Icons.emoji_events_outlined,
                              selectedIcon: Icons.emoji_events_rounded,
                              labelEn: 'Conduct',
                              labelUr: 'نظم و ضبط',
                              isSelected: _activeTabIndex == 4,
                              onTap: () {
                                setState(() => _activeTabIndex = 4);
                                _tabController.animateTo(4);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      IndexedStack(
                        index: _activeTabIndex,
                        children: [
                          _OverviewTabView(
                            portfolio: portfolio,
                            isOwnView: widget.isOwnView,
                          ),

                          _AcademicHistoryTabView(
                            studentId: resolvedStudentId,
                            isOwnView: widget.isOwnView,
                            trackType: portfolio.selectedTrack,
                          ),

                          _AttendanceSummaryTabView(
                            attendanceSummary: portfolio.attendanceSummary,
                            isOwnView: widget.isOwnView,
                          ),

                          _FeeStatusTabView(
                            feeSummary: portfolio.feeSummary,
                            canAccessFinance:
                                widget.isOwnView || rbac.canAccessFinance,
                          ),

                          _ConductAchievementsTabView(
                            studentId: resolvedStudentId,
                            isOwnView: widget.isOwnView,
                            canManage:
                                !widget.isOwnView &&
                                (rbac.isOwnerAdmin || rbac.isAcademicManager),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() => TenantSubpageHeader(
    fallbackRoute: widget.isOwnView
        ? Routes.studentDashboard
        : Routes.tenantStudents,
    titleEn: widget.isOwnView ? 'My Portfolio' : 'Student Portfolio',
    titleUr: widget.isOwnView ? 'میرا پورٹفولیو' : 'پورٹفولیو',
  );

  void _retryPortfolio() {}
}

class _PortfolioTrackSelector extends StatelessWidget {
  const _PortfolioTrackSelector({
    required this.selectedTrack,
    required this.onSelected,
  });

  final String selectedTrack;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget option({
      required String track,
      required String label,
      required IconData icon,
    }) {
      final selected = selectedTrack == track;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: '$label track',
          child: InkWell(
            key: ValueKey('portfolio_track_$track'),
            onTap: () => onSelected(track),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s3,
                vertical: AppSpacing.s3,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primarySubtle
                    : AppColors.surfaceDefault,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.borderDefault,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SELECT ACADEMIC TRACK / تعلیمی ٹریک منتخب کریں',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              option(
                track: 'madrasa',
                label: 'Madrasa (مدرسہ)',
                icon: Icons.auto_stories_outlined,
              ),
              const SizedBox(width: AppSpacing.s3),
              option(
                track: 'school',
                label: 'School (اسکول)',
                icon: Icons.school_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Attendance and academic results below are shown only for the selected track.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PortfolioHeroCard extends StatelessWidget {
  const _PortfolioHeroCard({
    required this.personalInfo,
    required this.isOwnView,
    required this.onEditRecord,
  });

  final PersonalInfoSummaryDto personalInfo;
  final bool isOwnView;
  final VoidCallback onEditRecord;

  @override
  Widget build(BuildContext context) {
    final isVerified = personalInfo.isIdentityVerified;
    final isActive = personalInfo.enrollmentStatus == 'active';
    final hasUrduName = personalInfo.fullNameUrdu?.trim().isNotEmpty == true;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primarySubtleBorder.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 6,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  Color(0xFF26A69A),
                  Color(0xFF80CBC4),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          StudentAvatar(
                            fullName: personalInfo.fullName,
                            photoUrl: personalInfo.photoUrl,
                            size: 68,
                          ),
                          if (isVerified)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified,
                                  color: Color(0xFFD4AF37),
                                  size: 20,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  personalInfo.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.h3.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              if (hasUrduName) ...[
                                const SizedBox(width: AppSpacing.s2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s2,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                  child: Text(
                                    personalInfo.fullNameUrdu!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                    style: AppTypography.urduHeading.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),

                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCanvas,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.borderDefault,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.school_outlined,
                                      size: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      personalInfo.currentDarja ??
                                          personalInfo.currentClass ??
                                          'General',
                                      style: AppTypography.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCanvas,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.borderDefault,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.badge_outlined,
                                      size: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Roll ${personalInfo.rollNumber ?? personalInfo.localStudentCode ?? '—'}',
                                      style: AppTypography.caption.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCanvas,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.borderDefault,
                                  ),
                                ),
                                child: Text(
                                  personalInfo.studentType,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.successSubtle
                                      : AppColors.warningSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                  border: Border.all(
                                    color: isActive
                                        ? AppColors.success.withValues(
                                            alpha: 0.3,
                                          )
                                        : AppColors.warning.withValues(
                                            alpha: 0.3,
                                          ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isActive
                                            ? AppColors.success
                                            : AppColors.warning,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      personalInfo.enrollmentStatus
                                          .toUpperCase(),
                                      style: AppTypography.caption.copyWith(
                                        color: isActive
                                            ? AppColors.success
                                            : AppColors.warning,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (!isOwnView) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Container(
                    height: 1,
                    color: AppColors.borderDefault.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: AppSpacing.s3),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 420;

                      final guardianBtn = InkWell(
                        onTap: () {
                          context.push(
                            '${Routes.tenantGuardianContacts}?studentId=${personalInfo.id}',
                          );
                        },
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: AppSpacing.s3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCanvas,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(
                              color: AppColors.primarySubtleBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.contact_phone_outlined,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Guardian Contacts',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'سرپرست رابطہ',
                                textDirection: TextDirection.rtl,
                                style: AppTypography.urduBody.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      final editBtn = InkWell(
                        onTap: onEditRecord,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: AppSpacing.s3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Edit Record',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'ترمیم',
                                textDirection: TextDirection.rtl,
                                style: AppTypography.urduBody.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      if (isNarrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            guardianBtn,
                            const SizedBox(height: AppSpacing.s2),
                            editBtn,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: guardianBtn),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(child: editBtn),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTabView extends StatelessWidget {
  const _OverviewTabView({required this.portfolio, required this.isOwnView});

  final StudentPortfolioHomeDto portfolio;
  final bool isOwnView;

  @override
  Widget build(BuildContext context) {
    final pInfo = portfolio.personalInfo;
    final acad = portfolio.academicSummary;
    final att = portfolio.attendanceSummary;
    final fee = portfolio.feeSummary;
    final disc = portfolio.disciplineSummary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResponsiveCardGrid(
          phoneColumns: 2,
          tabletColumns: 4,
          desktopColumns: 4,
          minItemWidth: 140,
          spacing: AppSpacing.s3,
          runSpacing: AppSpacing.s3,
          children: [
            _StatCard(
              icon: Icons.check_circle_outline,
              iconColor: att.isBelowThreshold
                  ? AppColors.warning
                  : AppColors.success,
              value: '${att.attendancePercentage.toStringAsFixed(0)}%',
              label: 'Attendance',
              sublabel: att.isBelowThreshold ? 'Below 75%' : 'Good',
            ),
            _StatCard(
              icon: Icons.school_outlined,
              iconColor: AppColors.primary,
              value: acad.latestDivision ?? '—',
              label: 'Current Grade',
              sublabel: acad.latestDarja ?? 'Active',
            ),
            _StatCard(
              icon: Icons.payment_outlined,
              iconColor: fee.totalOutstanding > 0
                  ? AppColors.warning
                  : AppColors.success,
              value: fee.feeStatus,
              label: 'Fee Status',
              sublabel: fee.totalOutstanding > 0
                  ? 'PKR ${fee.totalOutstanding.toStringAsFixed(0)} due'
                  : 'Clear',
            ),
            _StatCard(
              icon: Icons.emoji_events_outlined,
              iconColor: const Color(0xFFD4AF37),
              value: '${disc.achievementRecordsCount}',
              label: 'Achievements',
              sublabel: '${disc.disciplineRecordsCount} discipline notes',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s5),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 640;
            final studentDetailsCard = AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'STUDENT DETAILS / معلومات',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  _FactRow(
                    label: 'Admission Date',
                    value: pInfo.admissionDate ?? '—',
                  ),
                  _FactRow(
                    label: 'Date of Birth',
                    value: pInfo.dateOfBirth ?? '—',
                  ),
                  _FactRow(label: 'Student Type', value: pInfo.studentType),
                  _FactRow(
                    label: 'Contact Phone',
                    value: pInfo.contactPhone ?? '—',
                  ),
                  _FactRow(
                    label: 'Account Linked',
                    value: pInfo.platformAccountLinked
                        ? 'Yes / منسلک ہے'
                        : 'No / نہیں',
                  ),
                ],
              ),
            );

            final guardianCard = AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'GUARDIAN / سرپرست',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Icon(
                        Icons.family_restroom_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  _FactRow(
                    label: 'Name / نام',
                    value: pInfo.guardianName ?? '—',
                  ),
                  _FactRow(
                    label: 'Phone / فون',
                    value: pInfo.guardianPhone ?? '—',
                  ),
                  _FactRow(
                    label: 'Relationship / تعلق',
                    value: pInfo.guardianRelationship ?? 'Parent/Guardian',
                  ),
                ],
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: studentDetailsCard),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(child: guardianCard),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                studentDetailsCard,
                const SizedBox(height: AppSpacing.s3),
                guardianCard,
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.s5),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RECENT ACTIVITY / حالیہ سرگرمی',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    'حالیہ سرگرمی',
                    style: AppTypography.urduBody.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              if (portfolio.recentActivities.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                  child: Center(
                    child: Text(
                      'No recent activity recorded for this student yet.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: portfolio.recentActivities.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: AppColors.borderDefault),
                  itemBuilder: (context, index) {
                    final act = portfolio.recentActivities[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s3,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _getActivityIcon(act.eventType),
                            size: 20,
                            color: _getActivityColor(act.eventType),
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  act.title,
                                  style: AppTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  act.description,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            act.timestamp,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'result_submission':
        return Icons.assignment_outlined;
      case 'attendance_marked':
        return Icons.calendar_today_outlined;
      case 'discipline_suspension':
      case 'discipline':
        return Icons.flag_outlined;
      case 'achievement':
        return Icons.star_outline;
      default:
        return Icons.notifications_none_outlined;
    }
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case 'result_submission':
        return AppColors.primary;
      case 'attendance_marked':
        return AppColors.success;
      case 'discipline_suspension':
        return AppColors.error;
      case 'discipline':
        return AppColors.warning;
      case 'achievement':
        return const Color(0xFFD4AF37);
      default:
        return AppColors.textSecondary;
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.sublabel,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String sublabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTypography.h3.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sublabel,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _AcademicHistoryTabView extends ConsumerWidget {
  const _AcademicHistoryTabView({
    required this.studentId,
    required this.isOwnView,
    required this.trackType,
  });

  final String studentId;
  final bool isOwnView;
  final String trackType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = (studentId: studentId, trackType: trackType);
    final historyAsync = trackType == 'madrasa'
        ? ref.watch(studentAcademicHistoryProvider(studentId))
        : ref.watch(trackedStudentAcademicHistoryProvider(request));

    return historyAsync.when(
      loading: () => const AppSkeletonCard(),
      error: (e, _) {
        final feedback = PortfolioLoadFeedback.forError(
          e,
          resourceEn: 'academic history',
          resourceUr: 'تعلیمی ریکارڈ',
        );
        return AppErrorState(
          title: feedback.title,
          subtitle: feedback.subtitle,
          onRetry: () => trackType == 'madrasa'
              ? ref.invalidate(studentAcademicHistoryProvider(studentId))
              : ref.invalidate(trackedStudentAcademicHistoryProvider(request)),
        );
      },
      data: (history) {
        if (history.progression.isEmpty && history.results.isEmpty) {
          return AppEmptyState(
            key: const ValueKey('academics-empty'),
            icon: Icons.school_outlined,
            title: AppStrings.portfolioAcademicsEmpty.en,
            subtitle: AppStrings.portfolioAcademicsEmpty.ur,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (history.progression.isNotEmpty)
              DarjaProgressionTimeline(nodes: history.progression),
            const SizedBox(height: AppSpacing.s4),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'EXAM RESULTS / امتحانی نتائج',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        'نتائج کے ریکارڈز',
                        style: AppTypography.urduBody.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  if (history.results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s4,
                      ),
                      child: Center(
                        child: Text(
                          'No exam results recorded yet. / ابھی کوئی امتحانی نتیجہ درج نہیں ہوا۔',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: history.results.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.s3),
                      itemBuilder: (context, index) {
                        final res = history.results[index];
                        return _AcademicResultCard(
                          result: res,
                          onTap: () =>
                              ResultDetailModal.show(context, result: res),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AcademicResultCard extends StatelessWidget {
  const _AcademicResultCard({required this.result, required this.onTap});

  final StudentAcademicRecordItemDto result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPassed = result.overallPercentage >= 40.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(
              color: isPassed ? AppColors.success : AppColors.error,
              width: 4,
            ),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${result.darjaName} · ${result.examName}',
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${result.madrasaName} · Session ${result.session}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (result.isCorrected) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Corrected on ${result.correctionDate ?? ''}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${result.overallPercentage.toStringAsFixed(1)}%',
                  style: AppTypography.h4.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isPassed ? AppColors.success : AppColors.error,
                  ),
                ),
                Text(
                  result.division,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.s2),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceSummaryTabView extends StatelessWidget {
  const _AttendanceSummaryTabView({
    required this.attendanceSummary,
    required this.isOwnView,
  });

  final PortfolioAttendanceSummaryDto attendanceSummary;
  final bool isOwnView;

  @override
  Widget build(BuildContext context) {
    if (attendanceSummary.totalSessions <= 0) {
      return const AppEmptyState(
        icon: Icons.event_available_outlined,
        title: 'No attendance recorded / ابھی حاضری درج نہیں ہوئی',
        subtitle:
            'Attendance totals and examination eligibility will appear after the first session is recorded. / پہلا سیشن درج ہونے کے بعد حاضری اور امتحان کی اہلیت یہاں نظر آئے گی۔',
      );
    }
    final total = attendanceSummary.totalSessions > 0
        ? attendanceSummary.totalSessions
        : 1;
    final presentPct = ((attendanceSummary.presentCount / total) * 100)
        .toStringAsFixed(0);
    final absentPct = ((attendanceSummary.absentCount / total) * 100)
        .toStringAsFixed(0);
    final leavePct = ((attendanceSummary.leaveCount / total) * 100)
        .toStringAsFixed(0);

    final isBelow = attendanceSummary.isBelowThreshold;
    final rateColor = isBelow
        ? (attendanceSummary.attendancePercentage < 60
              ? AppColors.error
              : AppColors.warning)
        : AppColors.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: rateColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      color: rateColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ATTENDANCE RATE',
                          style: AppTypography.h5.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'موجودہ حاضری',
                          textDirection: TextDirection.rtl,
                          style: AppTypography.urduBody.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 94,
                    height: 94,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: rateColor.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value:
                                (attendanceSummary.attendancePercentage / 100)
                                    .clamp(0.0, 1.0),
                            strokeWidth: 8,
                            backgroundColor: AppColors.surfaceSunken,
                            color: rateColor,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Text(
                          '${attendanceSummary.attendancePercentage.toStringAsFixed(1)}%',
                          style: AppTypography.h3.copyWith(
                            fontWeight: FontWeight.w800,
                            color: rateColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s2,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isBelow
                                ? AppColors.errorSubtle
                                : AppColors.successSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isBelow
                                    ? Icons.warning_amber_rounded
                                    : Icons.verified_rounded,
                                size: 14,
                                color: rateColor,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  isBelow
                                      ? 'Below attendance threshold'
                                      : 'Eligible for examination',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: rateColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        Text(
                          '${attendanceSummary.presentCount} present of ${attendanceSummary.totalSessions} total recorded sessions',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Minimum required: ${attendanceSummary.thresholdPercentage.toStringAsFixed(0)}%',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value:
                                (attendanceSummary.attendancePercentage / 100)
                                    .clamp(0.0, 1.0),
                            minHeight: 5,
                            backgroundColor: AppColors.surfaceSunken,
                            color: rateColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),

        Row(
          children: [
            Expanded(
              child: _AttendanceMetricCard(
                icon: Icons.check_circle_rounded,
                color: AppColors.success,
                value: '${attendanceSummary.presentCount}',
                labelEn: 'Present',
                labelUr: 'حاضر',
                percentage: '$presentPct%',
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: _AttendanceMetricCard(
                icon: Icons.cancel_rounded,
                color: AppColors.error,
                value: '${attendanceSummary.absentCount}',
                labelEn: 'Absent',
                labelUr: 'غیر حاضر',
                percentage: '$absentPct%',
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: _AttendanceMetricCard(
                icon: Icons.event_busy_rounded,
                color: AppColors.warning,
                value: '${attendanceSummary.leaveCount}',
                labelEn: 'Leave',
                labelUr: 'رخصت',
                percentage: '$leavePct%',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),

        Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: AppColors.primarySubtle.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'حاضری کے قواعد',
                      style: AppTypography.urduHeading.copyWith(
                        fontSize: 18,
                        color: AppColors.primary,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'نظام المدارس کے ضوابط کے مطابق، سالانہ امتحانات کی مارک شیٹ اور سند کی تصدیق کے لیے طلباء کی کم از کم 75 فیصد حاضری برقرار رکھنا لازمی ہے۔',
                      style: AppTypography.urduBody.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeeStatusTabView extends StatelessWidget {
  const _FeeStatusTabView({
    required this.feeSummary,
    required this.canAccessFinance,
  });

  final PortfolioFeeSummaryDto feeSummary;
  final bool canAccessFinance;

  @override
  Widget build(BuildContext context) {
    if (!canAccessFinance) {
      return const AppEmptyState(
        icon: Icons.lock_outline_rounded,
        title: 'Fee details restricted / فیس کی تفصیل محدود ہے',
        subtitle:
            'Only the student and authorized finance staff can view this information. / صرف طالب علم اور مجاز فنانس عملہ یہ معلومات دیکھ سکتا ہے۔',
      );
    }

    final paid = feeSummary.totalPaid.isFinite
        ? feeSummary.totalPaid.clamp(0, double.infinity).toDouble()
        : 0.0;
    final pending = feeSummary.totalPending.isFinite
        ? feeSummary.totalPending.clamp(0, double.infinity).toDouble()
        : 0.0;
    final overdue = feeSummary.totalOutstanding.isFinite
        ? feeSummary.totalOutstanding.clamp(0, double.infinity).toDouble()
        : 0.0;
    final totalDue = pending + overdue;

    if (paid == 0 && totalDue == 0) {
      return const AppEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No fee record / فیس کا کوئی ریکارڈ نہیں',
        subtitle:
            'Fee balances and payments will appear after a fee is assigned. / فیس مقرر ہونے کے بعد بقایا اور ادائیگیاں یہاں نظر آئیں گی۔',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: AppColors.success,
                value: _formatPkr(paid),
                label: 'Total Paid',
                sublabel: 'Paid to date',
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: _StatCard(
                icon: Icons.warning_amber_rounded,
                iconColor: totalDue > 0 ? AppColors.error : AppColors.success,
                value: _formatPkr(totalDue),
                label: 'Amount Due',
                sublabel: totalDue > 0 ? 'Pending payment' : 'Clear',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FEE LEDGER / فیس کا حساب',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              _FactRow(label: 'Paid to date', value: _formatPkr(paid)),
              _FactRow(label: 'Pending', value: _formatPkr(pending)),
              _FactRow(label: 'Overdue', value: _formatPkr(overdue)),
            ],
          ),
        ),
      ],
    );
  }
}

String _formatPkr(double amount) =>
    'PKR ${NumberFormat('#,##0', 'en_US').format(amount)}';

class _ConductAchievementsTabView extends ConsumerStatefulWidget {
  const _ConductAchievementsTabView({
    required this.studentId,
    required this.isOwnView,
    required this.canManage,
  });

  final String studentId;
  final bool isOwnView;
  final bool canManage;

  @override
  ConsumerState<_ConductAchievementsTabView> createState() =>
      _ConductAchievementsTabViewState();
}

class _ConductAchievementsTabViewState
    extends ConsumerState<_ConductAchievementsTabView> {
  int _conductSubTab = 0;

  @override
  Widget build(BuildContext context) {
    final discAsync = ref.watch(
      studentDisciplineAchievementsProvider(widget.studentId),
    );

    return discAsync.when(
      loading: () => const AppSkeletonCard(),
      error: (e, _) {
        final feedback = PortfolioLoadFeedback.forError(
          e,
          resourceEn: 'conduct records',
          resourceUr: 'نظم و ضبط کا ریکارڈ',
        );
        return AppErrorState(
          title: feedback.title,
          subtitle: feedback.subtitle,
          onRetry: () => ref.invalidate(
            studentDisciplineAchievementsProvider(widget.studentId),
          ),
        );
      },
      data: (data) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _conductSubTab == 0
                      ? AppPrimaryButton(
                          label:
                              'Discipline (${data.disciplineRecords.length})',
                          onPressed: () => setState(() => _conductSubTab = 0),
                        )
                      : AppOutlineButton(
                          label:
                              'Discipline (${data.disciplineRecords.length})',
                          onPressed: () => setState(() => _conductSubTab = 0),
                        ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: _conductSubTab == 1
                      ? AppPrimaryButton(
                          label:
                              'Achievements (${data.achievementRecords.length})',
                          onPressed: () => setState(() => _conductSubTab = 1),
                        )
                      : AppOutlineButton(
                          label:
                              'Achievements (${data.achievementRecords.length})',
                          onPressed: () => setState(() => _conductSubTab = 1),
                        ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),

            if (_conductSubTab == 0)
              _DisciplineListSection(
                studentId: widget.studentId,
                records: data.disciplineRecords,
                canManage: widget.canManage,
              )
            else
              _AchievementsListSection(
                studentId: widget.studentId,
                records: data.achievementRecords,
                canManage: widget.canManage,
              ),
          ],
        );
      },
    );
  }
}

class _DisciplineListSection extends ConsumerWidget {
  const _DisciplineListSection({
    required this.studentId,
    required this.records,
    required this.canManage,
  });

  final String studentId;
  final List<DisciplineRecordDto> records;
  final bool canManage;

  Color _getCategoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'warning':
        return AppColors.warning;
      case 'misconduct':
      case 'suspension':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(disciplineAchievementsControllerProvider(studentId));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                'DISCIPLINE RECORDS / نظم و ضبط',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (canManage)
                AppPrimaryButton(
                  label: '+ Add Entry',
                  isSmall: true,
                  onPressed: () async {
                    final saved = await AddDisciplineModal.show(
                      context,
                      onSave:
                          ({
                            required category,
                            required date,
                            required description,
                          }) => ctrl.createDiscipline(
                            category: category,
                            date: date,
                            description: description,
                          ),
                    );
                    if (saved == true && context.mounted) {
                      AppToast.show(
                        context,
                        'Discipline entry saved. / نظم و ضبط کا اندراج محفوظ ہو گیا۔',
                        type: ToastType.success,
                      );
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          if (records.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
              child: Center(
                child: Text(
                  'No discipline records. / نظم و ضبط کا کوئی ریکارڈ نہیں۔',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: records.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.s3),
              itemBuilder: (context, index) {
                final rec = records[index];
                final color = _getCategoryColor(rec.category);

                return Container(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(10),
                    border: Border(left: BorderSide(color: color, width: 4)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.flag_outlined, color: color, size: 22),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  rec.category.toUpperCase(),
                                  style: AppTypography.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                                Text(
                                  rec.date,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rec.description,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (rec.createdByName != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Recorded by ${rec.createdByName}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (canManage)
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 18),
                          onSelected: (val) async {
                            if (val == 'delete') {
                              final confirmed = await AppConfirmationDialog.show(
                                context: context,
                                title: 'Delete discipline entry?',
                                description:
                                    'یہ اندراج مستقل طور پر حذف ہو جائے گا۔',
                                confirmLabel: 'Delete',
                                icon: Icons.delete_outline_rounded,
                              );
                              if (confirmed != true || !context.mounted) return;
                              final deleted = await ctrl.deleteDiscipline(
                                rec.id,
                              );
                              if (!context.mounted) return;
                              AppToast.show(
                                context,
                                deleted
                                    ? 'Discipline entry deleted. / نظم و ضبط کا اندراج حذف ہو گیا۔'
                                    : 'Entry could not be deleted. Please try again. / اندراج حذف نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
                                type: deleted
                                    ? ToastType.success
                                    : ToastType.error,
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete Entry'),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _AchievementsListSection extends ConsumerWidget {
  const _AchievementsListSection({
    required this.studentId,
    required this.records,
    required this.canManage,
  });

  final String studentId;
  final List<AchievementRecordDto> records;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(disciplineAchievementsControllerProvider(studentId));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                'ACHIEVEMENTS / کامیابیاں',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (canManage)
                AppPrimaryButton(
                  label: '+ Add Achievement',
                  isSmall: true,
                  onPressed: () async {
                    final saved = await AddAchievementModal.show(
                      context,
                      onSave:
                          ({
                            required title,
                            required date,
                            required description,
                            awardedBy,
                          }) => ctrl.createAchievement(
                            title: title,
                            date: date,
                            description: description,
                            awardedBy: awardedBy,
                          ),
                    );
                    if (saved == true && context.mounted) {
                      AppToast.show(
                        context,
                        'Achievement saved. / کامیابی محفوظ ہو گئی۔',
                        type: ToastType.success,
                      );
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          if (records.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
              child: Center(
                child: Text(
                  'No achievements recorded. / ابھی کوئی کامیابی درج نہیں ہوئی۔',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: records.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.s3),
              itemBuilder: (context, index) {
                final rec = records[index];
                const gold = Color(0xFFD4AF37);

                return Container(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(10),
                    border: const Border(
                      left: BorderSide(color: gold, width: 4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.star, color: gold, size: 22),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    rec.title,
                                    style: AppTypography.body.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  rec.date,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rec.description,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (rec.awardedBy != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Awarded by ${rec.awardedBy}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (canManage)
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 18),
                          onSelected: (val) async {
                            if (val == 'delete') {
                              final confirmed = await AppConfirmationDialog.show(
                                context: context,
                                title: 'Delete achievement?',
                                description:
                                    'یہ کامیابی مستقل طور پر حذف ہو جائے گی۔',
                                confirmLabel: 'Delete',
                                icon: Icons.delete_outline_rounded,
                              );
                              if (confirmed != true || !context.mounted) return;
                              final deleted = await ctrl.deleteAchievement(
                                rec.id,
                              );
                              if (!context.mounted) return;
                              AppToast.show(
                                context,
                                deleted
                                    ? 'Achievement deleted. / کامیابی حذف ہو گئی۔'
                                    : 'Achievement could not be deleted. Please try again. / کامیابی حذف نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
                                type: deleted
                                    ? ToastType.success
                                    : ToastType.error,
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete Entry'),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _PortfolioTabPill extends StatelessWidget {
  const _PortfolioTabPill({
    required this.index,
    required this.icon,
    required this.selectedIcon,
    required this.labelEn,
    required this.labelUr,
    required this.isSelected,
    required this.onTap,
  });

  final int index;
  final IconData icon;
  final IconData selectedIcon;
  final String labelEn;
  final String labelUr;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.borderDefault,
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                size: 16,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                '$labelEn / $labelUr',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendanceMetricCard extends StatelessWidget {
  const _AttendanceMetricCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.labelEn,
    required this.labelUr,
    this.percentage,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String labelEn;
  final String labelUr;
  final String? percentage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              if (percentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    percentage!,
                    style: AppTypography.caption.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            value,
            style: AppTypography.h3.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            labelEn,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
          Text(
            labelUr,
            style: AppTypography.caption.copyWith(
              fontFamily: AppTypography.fontUrdu,
              color: AppColors.textSecondary,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
