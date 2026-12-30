import 'package:flutter/widgets.dart';

abstract class AppStrings {
  const AppStrings();

  static const teamReasonRequired = (
    en: 'Write the reason for this change (at least 3 characters).',
    ur: 'تبدیلی کی وجہ لکھیں (کم از کم 3 حروف)۔',
  );
  static String teamTransferBodyUr(String name) =>
      'ادارے کی ملکیت $name کو دی جائے گی اور آپ عام منتظم بن جائیں گے۔ یہ عمل واپس نہیں ہو سکتا۔ کیا آپ جاری رکھنا چاہتے ہیں؟';
  static const teamTransferPrompt = (
    en: 'Enter your password and the reason for the transfer.',
    ur: 'اپنا پاس ورڈ اور تبدیلی کی وجہ لکھیں۔',
  );
  static const teamTransferNeedsBoth = (
    en: 'Your password and a reason (at least 3 characters) are required.',
    ur: 'پاس ورڈ اور وجہ (کم از کم 3 حروف) ضروری ہیں۔',
  );
  static const teamTransferDone = (
    en: 'Ownership transferred. You are now a regular manager.',
    ur: 'ملکیت منتقل ہو گئی۔ اب آپ عام منتظم ہیں۔',
  );
  static const teamOwnerFullAccess = (
    en: 'The owner already has full access.',
    ur: 'مالک کو پہلے ہی مکمل رسائی حاصل ہے۔',
  );
  static const teamRoleNeedsNoTasks = (
    en: 'This role needs no extra task access.',
    ur: 'اس کردار کو اضافی کام کی رسائی کی ضرورت نہیں۔',
  );
  static const staffScopeReasonToast = (
    en: 'Write the reason for changing teaching assignments.',
    ur: 'تدریسی تفویض بدلنے کی وجہ لکھیں۔',
  );
  static const staffScopeReasonLabel = (
    en: 'Reason for changing teaching assignments',
    ur: 'تدریسی تفویض بدلنے کی وجہ',
  );
  static const staffReasonMin3 = (
    en: 'Write at least 3 characters.',
    ur: 'کم از کم 3 حروف لکھیں۔',
  );

  static const staffAlreadyOnPlatform = (
    en: 'Is this person already on Nizam ul Madaris?',
    ur: 'کیا یہ شخص پہلے سے نظام المدارس پر موجود ہے؟',
  );
  static const staffSearchHint = (
    en: 'Search by name, phone, email or public ID',
    ur: 'نام، فون، ای میل یا پبلک آئی ڈی سے تلاش کریں',
  );
  static const staffNoResults = (
    en: 'No registered teacher found.',
    ur: 'کوئی رجسٹرڈ استاد نہیں ملا۔',
  );
  static const staffLinkRequestSent = (
    en: 'Request sent. The teacher must approve it in their app.',
    ur: 'درخواست بھیج دی گئی۔ استاد اسے اپنی ایپ میں منظور کریں گے۔',
  );
  static const staffConfirmPersonBodyUr =
      'کیا یہی درست شخص ہے؟ استاد کے منظور کرنے کے بعد ہی ان کا اکاؤنٹ اس ریکارڈ سے جڑے گا۔';
  static const staffNoLoginYet = (en: 'No login yet', ur: 'ابھی لاگ ان نہیں');
  static const staffLinkPending = (
    en: 'Link request pending',
    ur: 'ربط کی درخواست زیرِ التوا',
  );
  static const staffReadOnlyRole = (
    en: 'You can view this section but not change it.',
    ur: 'آپ یہ حصہ دیکھ سکتے ہیں، تبدیل نہیں کر سکتے۔',
  );
  static const staffAssignmentsHelp = (
    en: 'Teaching assignments are the only source of access. "Can teach" subjects give no access.',
    ur: 'رسائی صرف تدریسی تفویض سے ملتی ہے۔ "پڑھا سکتے ہیں" مضامین رسائی نہیں دیتے۔',
  );
  static const staffNoAssignments = (
    en: 'No teaching assignments yet. This person has no access.',
    ur: 'ابھی کوئی تدریسی تفویض نہیں۔ اس شخص کو کوئی رسائی نہیں۔',
  );
  static const staffSaveFirst = (
    en: 'Save the record first, then add teaching assignments.',
    ur: 'پہلے ریکارڈ محفوظ کریں، پھر تدریسی تفویض شامل کریں۔',
  );
  static const staffAllSubjects = (en: 'All subjects', ur: 'تمام مضامین');
  static const staffRemoveAssignmentBodyUr =
      'یہ تفویض ختم ہو جائے گی اور تاریخ کے ساتھ ریکارڈ میں محفوظ رہے گی۔ وجہ لکھنا ضروری ہے۔';
  static const staffEndEmploymentBodyUr =
      'ملازمت ختم ہو جائے گی، تمام تفویضات ختم ہوں گی اور صرف اس مدرسے کی رسائی ختم ہوگی۔ تاریخ محفوظ رہے گی۔ وجہ لکھنا ضروری ہے۔';
  static const staffUnlinkBodyUr =
      'اکاؤنٹ کا ربط ختم ہو جائے گا اور تفویضات ختم ہوں گی۔ ریکارڈ باقی رہے گا۔ وجہ لکھنا ضروری ہے۔';
  static const staffInactiveHint = (
    en: 'Inactive suspends access: assignments stay but grant nothing.',
    ur: 'غیر فعال کرنے سے رسائی معطل ہو جاتی ہے: تفویض رہتی ہے مگر کوئی رسائی نہیں دیتی۔',
  );
  static const staffTrackHint = (
    en: 'Choose the track first: Darjaat are for Madrasa, classes for School.',
    ur: 'پہلے ٹریک منتخب کریں: درجات مدرسہ کے لیے، کلاسز اسکول کے لیے۔',
  );
  static const staffLinkRequestsTitle = (
    en: 'Staff link requests',
    ur: 'عملہ ربط کی درخواستیں',
  );
  static const staffLinkRequestBodyUr =
      'یہ مدرسہ آپ کا اکاؤنٹ اپنے عملے کے ریکارڈ سے جوڑنا چاہتا ہے۔ منظور کرنے پر وہ آپ کا نام اور پروفائل دیکھ سکے گا۔';

  static const studentFatherName = (en: "Father's name", ur: 'والد کا نام');
  static const studentFatherRequired = (
    en: "Father's name is required",
    ur: 'والد کا نام ضروری ہے',
  );
  static const studentGender = (en: 'Gender', ur: 'جنس');
  static const studentGenderMale = (en: 'Male', ur: 'مرد');
  static const studentGenderFemale = (en: 'Female', ur: 'عورت');
  static const studentGenderNotSet = (en: 'Not set', ur: 'درج نہیں');
  static const studentBoarder = (en: 'Boarder', ur: 'رہائشی طالب علم');
  static const studentBoarderNote = (en: 'Boarder note', ur: 'رہائش کا نوٹ');
  static const studentDuplicateTitle = (
    en: 'Possible duplicate',
    ur: 'ممکنہ تکرار',
  );
  static const studentDuplicateBodyUr =
      'اسی نام اور والد کے نام کا طالب علم پہلے سے موجود ہے۔ اگر یہ ایک نیا طالب علم ہے تو بہرحال محفوظ کریں۔';
  static const studentSaveAnyway = (
    en: 'Save anyway',
    ur: 'پھر بھی محفوظ کریں',
  );
  static const studentDetailsMissing = (
    en: 'Details missing',
    ur: 'تفصیلات نامکمل',
  );
  static const studentOptionalIdentityHelp = (
    en: 'Optional. CNIC for 18+, B-Form for under 18.',
    ur: 'اختیاری۔ 18 سال سے زائد کے لیے شناختی کارڈ، کم عمر کے لیے ب فارم۔',
  );

  static const lifecycleTitle = (
    en: 'Student status history',
    ur: 'طالب علم کی حیثیت کی تاریخ',
  );
  static const lifecycleEmpty = (
    en: 'No status changes yet.',
    ur: 'ابھی کوئی تبدیلی درج نہیں۔',
  );
  static const lifecycleWithdraw = (en: 'Withdraw', ur: 'اخراج');
  static const lifecycleGraduate = (en: 'Graduate', ur: 'فراغت');
  static const lifecycleReadmit = (en: 'Re-admit', ur: 'دوبارہ داخلہ');
  static const lifecycleWithdrawTitle = (
    en: 'Withdraw student?',
    ur: 'طالب علم کو خارج کریں؟',
  );
  static const lifecycleGraduateTitle = (
    en: 'Mark as graduated?',
    ur: 'فارغ التحصیل قرار دیں؟',
  );
  static const lifecycleReadmitTitle = (
    en: 'Re-admit student?',
    ur: 'دوبارہ داخلہ دیں؟',
  );
  static const lifecycleWithdrawBodyUr =
      'آخری دن کے بعد طالب علم حاضری اور فہرستوں سے ہٹ جائے گا۔ پرانا ریکارڈ محفوظ رہے گا۔';
  static const lifecycleGraduateBodyUr =
      'طالب علم فارغ التحصیل شمار ہو گا اور فعال فہرستوں سے ہٹ جائے گا۔ ریکارڈ محفوظ رہے گا۔';
  static const lifecycleReadmitBodyUr =
      'طالب علم دوبارہ فعال ہو جائے گا۔ نیا درجہ یا کلاس منتخب کریں۔ پرانی تاریخیں نہیں بدلیں گی۔';
  static const lifecycleLastDay = (en: 'Last day', ur: 'آخری دن');
  static const lifecycleEffectiveDate = (
    en: 'Effective date',
    ur: 'مؤثر تاریخ',
  );
  static const lifecycleReasonLabel = (en: 'Reason', ur: 'وجہ');
  static const lifecycleReasonOptional = (
    en: 'Reason (optional)',
    ur: 'وجہ (اختیاری)',
  );
  static const lifecycleReasonNeeded = (
    en: 'Write the reason (at least 3 characters).',
    ur: 'وجہ لکھیں (کم از کم 3 حروف)۔',
  );
  static const lifecycleDone = (
    en: 'Student status updated.',
    ur: 'طالب علم کی حیثیت بدل گئی۔',
  );
  static const lifecycleKindAdmitted = (en: 'Admitted', ur: 'داخلہ');
  static const lifecycleKindWithdrawn = (en: 'Withdrawn', ur: 'اخراج');
  static const lifecycleKindGraduated = (en: 'Graduated', ur: 'فراغت');
  static const lifecycleKindReadmitted = (
    en: 'Re-admitted',
    ur: 'دوبارہ داخلہ',
  );
  static const lifecycleKindOther = (en: 'Changed', ur: 'تبدیلی');

  static const attendanceCorrectionReason = (
    en: 'Reason for the change',
    ur: 'تبدیلی کی وجہ',
  );
  static const attendanceReasonRequired = (
    en: 'Write a reason for the change.',
    ur: 'تبدیلی کی وجہ لکھیں۔',
  );
  static const attendanceSavedCount = (en: 'saved', ur: 'محفوظ');
  static const attendanceMonthLocked = (
    en: 'This month is locked',
    ur: 'یہ مہینہ بند ہو چکا ہے',
  );
  static const attendanceMonthLockedHint = (
    en: 'Only the owner can change it, with a reason.',
    ur: 'صرف مالک وجہ کے ساتھ اسے بدل سکتا ہے۔',
  );
  static const attendanceFutureDate = (
    en: 'A future day cannot be marked.',
    ur: 'آنے والے دن کی حاضری نہیں لگائی جا سکتی۔',
  );
  static const attendanceNewlyBelow = (
    en: 'Newly below',
    ur: 'نئے کم حاضری والے',
  );

  static const feeReceiptNo = (en: 'Receipt No.', ur: 'رسید نمبر');
  static const feeFatherName = (en: "Father's name", ur: 'والد کا نام');
  static const feeMadrasaName = (en: 'Institution', ur: 'ادارہ');
  static const feeTrackScope = (
    en: 'Madrasa, School or Combined',
    ur: 'مدرسہ، اسکول یا مشترکہ',
  );

  static const financeVoidGuidance = (
    en: 'The record is never deleted. A reversing entry is added and the original stays for the audit trail.',
    ur: 'ریکارڈ کبھی حذف نہیں ہوتا۔ ایک الٹا اندراج شامل ہو جاتا ہے اور اصل ریکارڈ آڈٹ کے لیے محفوظ رہتا ہے۔',
  );
  static const financeReasonMin3 = (
    en: 'Write the reason (at least 3 characters).',
    ur: 'وجہ لکھیں (کم از کم 3 حروف)۔',
  );
  static const financeThisMonth = (en: 'This month', ur: 'اس ماہ');
  static const financeLastMonth = (en: 'Last month', ur: 'پچھلا ماہ');
  static const financeThisQuarter = (en: 'This quarter', ur: 'اس سہ ماہی');
  static const financeLastQuarter = (en: 'Last quarter', ur: 'پچھلی سہ ماہی');
  static const financeThisYear = (en: 'This year', ur: 'اس سال');
  static const financeLastYear = (en: 'Last year', ur: 'پچھلا سال');
  static const financeLast30Days = (en: 'Last 30 days', ur: 'پچھلے 30 دن');
  static const financeAllTime = (en: 'All time', ur: 'تمام وقت');
  static const financeClosingBalance = (
    en: 'Closing balance',
    ur: 'اختتامی بیلنس',
  );
  static const financeOpeningBalance = (
    en: 'Opening balance',
    ur: 'ابتدائی بیلنس',
  );
  static const financeIncomeByCategory = (
    en: 'Income by category',
    ur: 'زمرے کے لحاظ سے آمدنی',
  );
  static const financeManualEntries = (
    en: 'Entries recorded by hand',
    ur: 'ہاتھ سے درج کردہ اندراجات',
  );
  static const financeFeeIncomeNote = (
    en: 'Fee payments are listed in Fee Collection, not here.',
    ur: 'فیس کی ادائیگیاں فیس وصولی میں نظر آتی ہیں، یہاں نہیں۔',
  );
  static const financeEntries = (en: 'entries', ur: 'اندراجات');
  static const financePeriodClosed = (
    en: 'This month is closed. Record it in the current month.',
    ur: 'یہ مہینہ بند ہو چکا ہے۔ اسے موجودہ مہینے میں درج کریں۔',
  );
  static const financeTrackRequired = (
    en: 'Choose Madrasa or School.',
    ur: 'مدرسہ یا اسکول منتخب کریں۔',
  );
  static const financeShare = (en: 'Share', ur: 'شیئر');

  static const sonOf = (en: 'son of', ur: 'ولد');
  static const daughterOf = (en: 'daughter of', ur: 'بنت');
  static const childOf = (en: 'child of', ur: 'والد');

  static const studentLinkTitle = (
    en: 'Link a student account',
    ur: 'طالب علم کا اکاؤنٹ منسلک کریں',
  );
  static const studentLinkHelp = (
    en: 'Search by the ID, phone or email of a registered student account. The account owner must approve.',
    ur: 'رجسٹرڈ اکاؤنٹ کی آئی ڈی، فون یا ای میل سے تلاش کریں۔ اکاؤنٹ کے مالک کی منظوری ضروری ہے۔',
  );
  static const studentLinkSearchHint = (
    en: 'ID, phone or email',
    ur: 'آئی ڈی، فون یا ای میل',
  );
  static const studentLinkNoResults = (
    en: 'No account found.',
    ur: 'کوئی اکاؤنٹ نہیں ملا۔',
  );
  static const studentLinkAlready = (
    en: 'Already linked in your madrasa',
    ur: 'پہلے سے منسلک',
  );
  static const studentLinkSend = (
    en: 'Send link request',
    ur: 'درخواست بھیجیں',
  );
  static const studentLinkConfirmTitle = (
    en: 'Is this the correct person?',
    ur: 'کیا یہ درست شخص ہے؟',
  );
  static const studentLinkConfirmBodyUr =
      'یہ اکاؤنٹ اس طالب علم کے ریکارڈ سے تب ہی جڑے گا جب اکاؤنٹ کا مالک اپنی ایپ میں منظور کرے گا۔';
  static const studentLinkSent = (
    en: 'Request sent. The account owner must approve it in their app.',
    ur: 'درخواست بھیج دی گئی۔ اکاؤنٹ کا مالک اسے اپنی ایپ میں منظور کرے گا۔',
  );
  static const studentLinkWaiting = (
    en: 'Link request waiting',
    ur: 'درخواست انتظار میں',
  );
  static const studentLinkLinked = (en: 'Account linked', ur: 'اکاؤنٹ منسلک');
  static const studentLinkCancel = (
    en: 'Cancel request',
    ur: 'درخواست منسوخ کریں',
  );
  static const studentLinkCancelled = (
    en: 'Request cancelled.',
    ur: 'درخواست منسوخ ہو گئی۔',
  );

  static const myLinkTitle = (
    en: 'Record link requests',
    ur: 'ریکارڈ منسلک کرنے کی درخواستیں',
  );
  static const myLinkEmpty = (
    en: 'No requests are waiting.',
    ur: 'کوئی درخواست انتظار میں نہیں۔',
  );
  static const myLinkBodyUr =
      'ایک مدرسہ آپ کے اکاؤنٹ کو اپنے طالب علم ریکارڈ سے جوڑنا چاہتا ہے۔ منظور کرنے پر وہ ریکارڈ آپ کے پورٹ فولیو میں نظر آئے گا۔';
  static const myLinkApprove = (en: 'Approve', ur: 'منظور کریں');
  static const myLinkDecline = (en: 'Decline', ur: 'مسترد کریں');
  static const myLinkApproveTitle = (
    en: 'Approve this request?',
    ur: 'درخواست منظور کریں؟',
  );
  static const myLinkDeclineTitle = (
    en: 'Decline this request?',
    ur: 'درخواست مسترد کریں؟',
  );
  static const myLinkApproveBodyUr =
      'منظوری کے بعد مدرسہ اس ریکارڈ کو آپ کے اکاؤنٹ سے منسلک دیکھے گا اور ریکارڈ آپ کے پورٹ فولیو میں آئے گا۔';
  static const myLinkDeclineBodyUr =
      'مدرسے کو بتایا جائے گا کہ آپ نے درخواست مسترد کی۔ کچھ منسلک نہیں ہو گا۔';
  static const myLinkApproved = (
    en: 'Linked. Your record is now in your portfolio.',
    ur: 'منسلک ہو گیا۔ ریکارڈ اب آپ کے پورٹ فولیو میں ہے۔',
  );
  static const myLinkDeclined = (
    en: 'Request declined.',
    ur: 'درخواست مسترد کر دی گئی۔',
  );
  static const myLinkStudentRecord = (
    en: 'Student record',
    ur: 'طالب علم ریکارڈ',
  );

  static const guardianConsentTitle = (
    en: 'May we send messages to this phone?',
    ur: 'کیا اس فون پر پیغامات بھیجنے کی اجازت ہے؟',
  );
  static const guardianConsentYes = (en: 'Yes, allowed', ur: 'ہاں، اجازت ہے');
  static const guardianConsentNo = (
    en: 'No, do not send',
    ur: 'نہیں، نہ بھیجیں',
  );
  static const guardianConsentRequired = (
    en: 'Choose yes or no for messages to this phone.',
    ur: 'اس فون پر پیغامات کی اجازت ہاں یا نہیں منتخب کریں۔',
  );
  static const guardianConsentNotRecorded = (
    en: 'Consent not recorded',
    ur: 'اجازت درج نہیں',
  );
  static const guardianConsentAllowed = (
    en: 'Messages allowed',
    ur: 'پیغامات کی اجازت ہے',
  );
  static const guardianConsentBlocked = (
    en: 'Messages not allowed',
    ur: 'پیغامات کی اجازت نہیں',
  );
  static const guardianConsentHistory = (
    en: 'Consent history',
    ur: 'اجازت کی تاریخ',
  );
  static const guardianConsentWithdrawn = (en: 'withdrawn', ur: 'واپس لی گئی');
  static const guardianSiblingsTitle = (
    en: 'This phone is also saved for:',
    ur: 'یہی فون ان طلبہ کے لیے بھی درج ہے:',
  );
  static const guardianSiblingsNote = (
    en: 'One SMS is sent per phone, not one per child.',
    ur: 'ایک فون پر ایک ہی پیغام جائے گا، ہر بچے کا الگ نہیں۔',
  );
  static const guardianLimitReached = (
    en: 'A student can have up to 4 guardians.',
    ur: 'ایک طالب علم کے زیادہ سے زیادہ 4 سرپرست ہو سکتے ہیں۔',
  );
  static const guardianFilterTrack = (en: 'Section', ur: 'شعبہ');
  static const guardianFilterDarja = (en: 'Darja', ur: 'درجہ');
  static const guardianFilterClass = (
    en: 'Class and section',
    ur: 'کلاس اور سیکشن',
  );
  static const guardianFilterAllDarja = (en: 'All darja', ur: 'تمام درجات');
  static const guardianFilterAllClasses = (
    en: 'All classes',
    ur: 'تمام کلاسیں',
  );
  static const guardianFilterClear = (en: 'Clear filters', ur: 'فلٹر ہٹائیں');
  static const guardianNoStudentsForFilter = (
    en: 'No students match this filter.',
    ur: 'اس فلٹر میں کوئی طالب علم نہیں۔',
  );

  static const portfolioAcademicsEmpty = (
    en: 'No academic results have been recorded for this student yet.',
    ur: 'اس طالب علم کے تعلیمی نتائج ابھی درج نہیں ہوئے۔',
  );
  static const portfolioConductEmpty = (
    en: 'No conduct or achievement entries yet.',
    ur: 'ابھی کوئی کردار یا کامیابی درج نہیں۔',
  );

  static const teamTransferTitle = (
    en: 'Transfer ownership',
    ur: 'ملکیت منتقل کریں',
  );
  static const teamTransferContinue = (en: 'Continue', ur: 'جاری رکھیں');
  static const teamTransferConfirmTitle = (
    en: 'Confirm transfer',
    ur: 'منتقلی کی تصدیق',
  );
  static const teamYourPassword = (en: 'Your password', ur: 'آپ کا پاس ورڈ');
  static const teamReason = (en: 'Reason', ur: 'وجہ');
  static const teamCancel = (en: 'Cancel', ur: 'منسوخ کریں');
  static const applicantProfileTitle = (
    en: 'Applicant Profile',
    ur: 'درخواست دہندہ کی معلومات',
  );
  static const applicantPlatformId = (
    en: 'Platform ID',
    ur: 'پلیٹ فارم آئی ڈی',
  );
  static const applicantMaslak = (en: 'Maslak', ur: 'مسلک');
  static const applicantLocation = (en: 'Location', ur: 'مقام');
  static const applicantExperience = (en: 'Experience', ur: 'تجربہ');
  static const applicantQualifications = (
    en: 'Qualifications',
    ur: 'تعلیمی قابلیت',
  );
  static const applicantSubjects = (en: 'Subjects', ur: 'مضامین');
  static const applicantAbout = (en: 'About', ur: 'تعارف');
  static String applicantYears(int years) => '$years years';
  static String applicantYearsUr(int years) => '$years سال';

  static const receiptSaved = (
    en: 'Receipt PDF saved.',
    ur: 'رسید پی ڈی ایف محفوظ ہو گئی۔',
  );

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings) ??
      const EnglishAppStrings();

  String get appName;
  String get loginTitle;
  String get loginSubtitle;
  String get emailLabel;
  String get passwordLabel;
  String get forgotPassword;
  String get loginButton;
  String get registerTitle;
  String get registerButton;
  String get verifyButton;
  String get logoutButton;

  String get save;
  String get cancel;
  String get confirm;
  String get delete;
  String get edit;
  String get back;
  String get next;
  String get submit;
  String get retry;
  String get loading;
  String get search;
  String get filter;
  String get noResults;
  String get error;
  String get success;

  String get fieldRequired;
  String get invalidEmail;
  String get passwordTooShort;

  String get dashboard;
  String get profile;
  String get notifications;
  String get settings;
}

class EnglishAppStrings extends AppStrings {
  const EnglishAppStrings();

  @override
  String get appName => 'Nizam ul Madaris';
  @override
  String get loginTitle => 'Welcome back';
  @override
  String get loginSubtitle => 'Sign in to your account';
  @override
  String get emailLabel => 'Email address';
  @override
  String get passwordLabel => 'Password';
  @override
  String get forgotPassword => 'Forgot password?';
  @override
  String get loginButton => 'Sign in';
  @override
  String get registerTitle => 'Create account';
  @override
  String get registerButton => 'Create account';
  @override
  String get verifyButton => 'Verify';
  @override
  String get logoutButton => 'Sign out';

  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get confirm => 'Confirm';
  @override
  String get delete => 'Delete';
  @override
  String get edit => 'Edit';
  @override
  String get back => 'Back';
  @override
  String get next => 'Next';
  @override
  String get submit => 'Submit';
  @override
  String get retry => 'Retry';
  @override
  String get loading => 'Loading…';
  @override
  String get search => 'Search';
  @override
  String get filter => 'Filter';
  @override
  String get noResults => 'No results found';
  @override
  String get error => 'Something went wrong';
  @override
  String get success => 'Done';

  @override
  String get fieldRequired => 'This field is required';
  @override
  String get invalidEmail => 'Enter a valid email address';
  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get dashboard => 'Dashboard';
  @override
  String get profile => 'Profile';
  @override
  String get notifications => 'Notifications';
  @override
  String get settings => 'Settings';
}

class UrduAppStrings extends AppStrings {
  const UrduAppStrings();

  @override
  String get appName => 'نظام المدارس';
  @override
  String get loginTitle => 'خوش آمدید';
  @override
  String get loginSubtitle => 'اپنے اکاؤنٹ میں سائن ان کریں';
  @override
  String get emailLabel => 'ای میل پتہ';
  @override
  String get passwordLabel => 'پاس ورڈ';
  @override
  String get forgotPassword => 'پاس ورڈ بھول گئے؟';
  @override
  String get loginButton => 'سائن ان';
  @override
  String get registerTitle => 'اکاؤنٹ بنائیں';
  @override
  String get registerButton => 'اکاؤنٹ بنائیں';
  @override
  String get verifyButton => 'تصدیق کریں';
  @override
  String get logoutButton => 'سائن آؤٹ';
  @override
  String get save => 'محفوظ کریں';
  @override
  String get cancel => 'منسوخ';
  @override
  String get confirm => 'تصدیق کریں';
  @override
  String get delete => 'حذف کریں';
  @override
  String get edit => 'ترمیم';
  @override
  String get back => 'واپس';
  @override
  String get next => 'اگلا';
  @override
  String get submit => 'جمع کریں';
  @override
  String get retry => 'دوبارہ کوشش';
  @override
  String get loading => 'لوڈ ہو رہا ہے…';
  @override
  String get search => 'تلاش';
  @override
  String get filter => 'فلٹر';
  @override
  String get noResults => 'کوئی نتیجہ نہیں ملا';
  @override
  String get error => 'کچھ غلط ہو گیا';
  @override
  String get success => 'مکمل';
  @override
  String get fieldRequired => 'یہ خانہ ضروری ہے';
  @override
  String get invalidEmail => 'درست ای میل پتہ درج کریں';
  @override
  String get passwordTooShort => 'پاس ورڈ کم از کم ۸ حروف کا ہونا چاہیے';
  @override
  String get dashboard => 'ڈیش بورڈ';
  @override
  String get profile => 'پروفائل';
  @override
  String get notifications => 'اطلاعات';
  @override
  String get settings => 'ترتیبات';
}

typedef BilingualText = ({String en, String ur});

abstract final class AppBilingualStrings {
  static const notifications = (en: 'Notifications', ur: 'اطلاعات');
  static const library = (
    en: 'Digital Library & Resources',
    ur: 'ڈیجیٹل لائبریری اور کتب خانہ',
  );
  static const myUploads = (
    en: 'My Uploaded Documents',
    ur: 'میری اپلوڈ کردہ دستاویزات',
  );
  static const savedResources = (
    en: 'Saved Library',
    ur: 'محفوظ شدہ کتب و مواد',
  );
  static const documentDetails = (
    en: 'Document Details',
    ur: 'دستاویز کی تفصیلات',
  );
  static const notificationPreferences = (
    en: 'Notification Preferences',
    ur: 'اطلاعات کی ترجیحات',
  );
  static const retry = (en: 'Retry', ur: 'دوبارہ کوشش کریں');
  static const clearFilters = (en: 'Clear Filters', ur: 'تمام فلٹرز ختم کریں');
  static const noLibraryResults = (
    en: 'No documents found',
    ur: 'کوئی کتاب یا مواد نہیں ملا',
  );

  static String inline(BilingualText text) => '${text.en} / ${text.ur}';
}

abstract final class AccountSecurityStrings {
  static const cancel = (en: 'Cancel', ur: 'منسوخ');
  static const continueLabel = (en: 'Continue', ur: 'جاری رکھیں');
  static const retry = (en: 'Retry', ur: 'دوبارہ کوشش کریں');
  static const currentPassword = (en: 'Current password', ur: 'موجودہ پاس ورڈ');

  static const signOutOthersTitle = (
    en: 'Sign out other devices?',
    ur: 'دوسرے آلات سے لاگ آؤٹ کریں؟',
  );
  static const signOutOthersBody = (
    en:
        'Your account will be signed out on every device except this one. '
        'You will need to sign in there again.',
    ur: 'اس آلے کے سوا باقی تمام آلات سے آپ کا اکاؤنٹ لاگ آؤٹ ہو جائے گا۔ وہاں دوبارہ لاگ اِن کرنا ہوگا۔',
  );
  static const signOutOthersAction = (
    en: 'Sign out others',
    ur: 'دوسرے آلات سے لاگ آؤٹ',
  );
  static const noOtherSessions = (
    en: 'There was no other active session.',
    ur: 'کوئی دوسرا فعال سیشن نہیں تھا۔',
  );
  static BilingualText signedOutOthers(int count) => (
    en: '$count other devices were signed out.',
    ur: '$count دوسرے آلات سے لاگ آؤٹ کر دیا گیا ہے۔',
  );
  static const periodWeek = (en: 'This week', ur: 'اس ہفتے');
  static const periodMonth = (en: 'Last 30 days', ur: 'پچھلے 30 دن');
  static const periodHint = (
    en: 'Every sign-in in the last 7 days, including ended sessions.',
    ur: 'پچھلے 7 دنوں کے تمام لاگ اِن، ختم شدہ سیشنز سمیت۔',
  );
  static const sessionsLoadFailed = (
    en: 'Sessions could not be loaded.',
    ur: 'سیشنز لوڈ نہیں ہو سکے۔',
  );
  static const noSessions = (
    en: 'No sessions found in this period.',
    ur: 'اس مدت میں کوئی سیشن نہیں ملا۔',
  );
  static const signOutAllOthers = (
    en: 'Sign out all other devices',
    ur: 'باقی تمام آلات سے لاگ آؤٹ کریں',
  );
  static const revokeTitle = (
    en: 'Sign out of this session?',
    ur: 'اس سیشن سے لاگ آؤٹ کریں؟',
  );
  static const revokeBody = (
    en: 'The person on that device will need to sign in again.',
    ur: 'اس آلے کے صارف کو دوبارہ لاگ اِن کرنا ہوگا۔',
  );
  static const revoke = (en: 'Revoke', ur: 'ختم کریں');
  static const sessionRevoked = (
    en: 'The session has been ended.',
    ur: 'سیشن ختم کر دیا گیا ہے۔',
  );
  static const thisDevice = (en: 'This device', ur: 'یہ آلہ');
  static const statusActive = (en: 'Active', ur: 'فعال');
  static const statusSignedOut = (en: 'Signed out', ur: 'لاگ آؤٹ');
  static const statusRevoked = (en: 'Revoked', ur: 'ختم شدہ');
  static const statusExpired = (en: 'Expired', ur: 'میعاد ختم');
  static const unknownDevice = (en: 'Unknown device', ur: 'نامعلوم آلہ');
  static const unknownDeviceWarning = (
    en: 'Unknown device: if this was not you, end it and change your password.',
    ur: 'نامعلوم آلہ: اگر یہ آپ نہیں تھے تو اسے ختم کریں اور پاس ورڈ تبدیل کریں۔',
  );
  static BilingualText signedIn(String when) =>
      (en: 'Signed in $when', ur: 'لاگ اِن: $when');
  static const activeNow = (en: 'Active now', ur: 'ابھی فعال');
  static BilingualText lastActive(String ago) =>
      (en: 'Last active $ago', ur: 'آخری سرگرمی: $ago');
  static BilingualText ended(String when) =>
      (en: 'Ended $when', ur: 'ختم: $when');
  static BilingualText ip(String address) =>
      (en: 'IP $address', ur: 'IP $address');
  static const logOut = (en: 'Log Out', ur: 'لاگ آؤٹ');
}

abstract final class AcademicStrings {
  static const startDate = (en: 'Start date', ur: 'شروع کی تاریخ');
  static const endDate = (en: 'End date', ur: 'اختتام کی تاریخ');
  static const trackField = (en: 'Track', ur: 'شعبہ');
  static const trackBoth = (en: 'Both', ur: 'دونوں');
  static const current = (en: 'Current', ur: 'موجودہ');
  static const datesInvalid = (
    en: 'The end date cannot be before the start date.',
    ur: 'اختتام کی تاریخ شروع سے پہلے نہیں ہو سکتی۔',
  );
  static const nameRequired = (en: 'Enter a name.', ur: 'نام لکھیں۔');

  static const bandsTitle = (en: 'Grade Bands', ur: 'گریڈ بینڈز');
  static const bandsIntro = (
    en: 'Bands must cover 0% to 100% with no gap and no overlap. Saving makes a new version; announced results keep the version they used.',
    ur: 'بینڈز صفر سے سو فیصد تک بغیر خلا اور بغیر ٹکراؤ کے ہوں۔ محفوظ کرنے سے نیا ورژن بنتا ہے؛ اعلان شدہ نتائج اپنا پرانا ورژن ہی رکھتے ہیں۔',
  );
  static const bandsEmpty = (en: 'No bands yet', ur: 'ابھی کوئی بینڈ نہیں');
  static const loadDefaults = (en: 'Load default bands', ur: 'ڈیفالٹ بینڈز');
  static const addBand = (en: 'Add band', ur: 'بینڈ شامل کریں');
  static const editBand = (en: 'Edit band', ur: 'بینڈ میں ترمیم');
  static const bandName = (en: 'Name', ur: 'نام');
  static const bandNameUrdu = (en: 'Name in Urdu', ur: 'اردو نام');
  static const bandCode = (en: 'Code', ur: 'کوڈ');
  static const minPct = (en: 'From %', ur: 'سے فیصد');
  static const maxPct = (en: 'To %', ur: 'تک فیصد');
  static const bandPoints = (en: 'Points (optional)', ur: 'پوائنٹس (اختیاری)');
  static const bandPassing = (en: 'Counts as pass', ur: 'کامیابی شمار ہو');
  static const saveBands = (en: 'Save new version', ur: 'نیا ورژن محفوظ کریں');
  static const bandsSaved = (
    en: 'Grade bands saved',
    ur: 'گریڈ بینڈز محفوظ ہو گئے',
  );
  static const version = (en: 'Version', ur: 'ورژن');
  static const deleteBandBody = (
    en: 'Remove this band from the scale?',
    ur: 'کیا اس بینڈ کو پیمانے سے ہٹانا ہے؟',
  );
  static const gapCheckFailed = (
    en: 'Bands leave a gap or overlap, or do not cover 0% to 100%.',
    ur: 'بینڈز میں خلا یا ٹکراؤ ہے، یا وہ صفر سے سو فیصد تک نہیں ہیں۔',
  );
  static const madrasaScale = (en: 'Madrasa divisions', ur: 'مدرسہ کے درجات');
  static const schoolScale = (en: 'School grades', ur: 'اسکول کے گریڈ');

  static const uploadMany = (
    en: 'You can choose several files at once.',
    ur: 'ایک ساتھ کئی فائلیں منتخب کی جا سکتی ہیں۔',
  );
  static const fileTypes = (
    en: 'PDF, Word, PowerPoint, CSV, JPG, PNG. Up to 10 MB each.',
    ur: 'پی ڈی ایف، ورڈ، پاورپوائنٹ، سی ایس وی، جے پی جی، پی این جی۔ ہر فائل زیادہ سے زیادہ ۱۰ ایم بی۔',
  );
  static const resultDocsPurpose = (
    en: 'Scanned official result records (for example Hifz or Nazra). Marks are entered in Results, not here.',
    ur: 'نتائج کے سرکاری سکین شدہ ریکارڈ (مثلاً حفظ یا ناظرہ)۔ نمبر نتائج میں درج ہوتے ہیں، یہاں نہیں۔',
  );
  static const editDocument = (en: 'Edit document', ur: 'دستاویز میں ترمیم');
  static const documentTitle = (en: 'Title', ur: 'عنوان');
  static const save = (en: 'Save', ur: 'محفوظ کریں');
  static const cancel = (en: 'Cancel', ur: 'منسوخ');
  static const edit = (en: 'Edit', ur: 'ترمیم');

  static const oldRecord = (en: 'Old record', ur: 'پرانا ریکارڈ');
  static const oldRecordHint = (
    en: 'Made before the new results system. It is kept as it was and cannot be changed.',
    ur: 'نئے نظام سے پہلے کا ریکارڈ۔ یہ جیسا ہے ویسا ہی رہے گا، اس میں تبدیلی نہیں ہو سکتی۔',
  );
  static const absent = (en: 'Absent', ur: 'غیر حاضر');
  static const absentHint = (
    en: 'Absent counts as 0 and fails that subject.',
    ur: 'غیر حاضر کے نمبر صفر شمار ہوتے ہیں اور اس مضمون میں فیل ہوگا۔',
  );
  static const marksFix = (
    en: 'Some marks are wrong. Fix the cells shown in red.',
    ur: 'کچھ نمبر غلط ہیں۔ سرخ خانے درست کریں۔',
  );
  static const marksRange = (en: 'Between 0 and', ur: 'صفر سے');
  static const marksDecimals = (
    en: 'At most two decimals',
    ur: 'زیادہ سے زیادہ دو اعشاریہ',
  );
  static const marksMissing = (
    en: 'Enter marks or mark absent',
    ur: 'نمبر لکھیں یا غیر حاضر لگائیں',
  );

  static String both(({String en, String ur}) t) => '${t.en} / ${t.ur}';
}

abstract final class ExamStrings {
  static const phaseUpcoming = (en: 'Upcoming', ur: 'آنے والا');
  static const phaseInProgress = (en: 'In progress', ur: 'جاری');
  static const phaseEnded = (en: 'Ended', ur: 'ختم');
  static const notifyNow = (en: 'Notify now', ur: 'ابھی اطلاع دیں');
  static const noticeWaiting = (
    en: 'Small changes are waiting. One notice goes out 15 minutes after the last change.',
    ur: 'چھوٹی تبدیلیاں منتظر ہیں۔ آخری تبدیلی کے ۱۵ منٹ بعد ایک اطلاع جائے گی۔',
  );
  static const noticeSent = (
    en: 'Schedule update sent.',
    ur: 'شیڈول کی اطلاع بھیج دی گئی۔',
  );
  static const nothingWaiting = (
    en: 'Nothing is waiting to be sent.',
    ur: 'بھیجنے کے لیے کچھ منتظر نہیں۔',
  );
  static const publishedAndScheduled = (
    en: 'Timetable published. The exam is now scheduled.',
    ur: 'ٹائم ٹیبل شائع ہو گیا۔ امتحان اب شیڈول ہے۔',
  );
  static const missingBeforePublish = (
    en: 'Before publishing, add:',
    ur: 'شائع کرنے سے پہلے شامل کریں:',
  );
  static const cancelReasonLabel = (en: 'Reason', ur: 'وجہ');
}
