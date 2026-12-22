// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تاير هب - السائق';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get identifier => 'رقم الموبايل أو البريد';

  @override
  String get password => 'كلمة المرور';

  @override
  String get myTasks => 'مهامي';

  @override
  String get open => 'الحالية';

  @override
  String get history => 'السابقة';

  @override
  String get noTasks => 'لا توجد مهام';

  @override
  String get accept => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get rejectReason => 'سبب الرفض';

  @override
  String get start => 'ابدأ';

  @override
  String get arrived => 'وصلت';

  @override
  String get navigate => 'الملاحة';

  @override
  String get call => 'اتصال بالعميل';

  @override
  String get proofPhoto => 'صورة إثبات التسليم';

  @override
  String get signature => 'توقيع العميل';

  @override
  String get clear => 'مسح';

  @override
  String get saveSignature => 'حفظ التوقيع';

  @override
  String get complete => 'إنهاء';

  @override
  String get failDelivery => 'تعذر التسليم';

  @override
  String get failReason => 'ما المشكلة؟';

  @override
  String get notes => 'ملاحظات';

  @override
  String cashToCollect(String amount) {
    return 'المبلغ المطلوب تحصيله: $amount';
  }

  @override
  String get items => 'الأصناف';

  @override
  String get beforePhoto => 'صورة قبل';

  @override
  String get afterPhoto => 'صورة بعد';

  @override
  String get materials => 'المواد المستخدمة';

  @override
  String get addMaterial => 'إضافة مادة';

  @override
  String get itemCode => 'كود الصنف';

  @override
  String get qty => 'الكمية';

  @override
  String get extraCharge => 'رسوم إضافية';

  @override
  String get addCharge => 'إضافة رسوم (تحتاج موافقة)';

  @override
  String get description => 'الوصف';

  @override
  String get amount => 'المبلغ';

  @override
  String get repairDetails => 'تفاصيل الإصلاح';

  @override
  String get requestConfirmation => 'اطلب تأكيد العميل';

  @override
  String get customerConfirmed => 'أكد العميل – إنهاء المهمة';

  @override
  String get collect => 'تم الاستلام';

  @override
  String get inspect => 'إرسال الفحص';

  @override
  String get condition => 'الحالة';

  @override
  String get inspectionResult => 'نتيجة الفحص';

  @override
  String get photo => 'صورة';

  @override
  String get tracking => 'مشاركة الموقع';

  @override
  String get trackingOn => 'تتم مشاركة الموقع للمهمة الحالية';

  @override
  String get trackingOff => 'مشاركة الموقع متوقفة';

  @override
  String pendingPoints(int count) {
    return '$count نقطة في انتظار المزامنة';
  }

  @override
  String get locationPermission => 'إذن الموقع مطلوب أثناء المهام النشطة.';

  @override
  String get uploaded => 'تم الرفع';

  @override
  String get done => 'تم';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get genericError => 'حدث خطأ ما';

  @override
  String get language => 'اللغة';

  @override
  String get chat => 'المحادثة';

  @override
  String get chatWithCustomer => 'محادثة العميل';

  @override
  String get typeMessage => 'اكتب رسالة…';

  @override
  String get chatClosed => 'تم إغلاق هذه المحادثة.';

  @override
  String get supportTeam => 'الإدارة';

  @override
  String get messages => 'الرسائل';

  @override
  String get noMessages => 'لا توجد محادثات';

  @override
  String get maintenanceTitle => 'التطبيق تحت الصيانة';

  @override
  String get selectReason => 'اختر السبب';

  @override
  String get otherReason => 'تفاصيل (اختياري)';

  @override
  String get required => 'مطلوب';

  @override
  String get callDispatch => 'اتصل بالإدارة';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get tasks => 'المهام';

  @override
  String get account => 'الحساب';

  @override
  String get loginHint => 'توصيلاتك ومهامك اليوم';

  @override
  String get noTasksHint => 'تظهر المهام الجديدة هنا. اسحب للأسفل للتحديث.';

  @override
  String get noHistory => 'لا توجد مهام منتهية';

  @override
  String get stepAccepted => 'مقبول';

  @override
  String get stepOnTheWay => 'في الطريق';

  @override
  String get stepArrived => 'وصلت';

  @override
  String get stepDelivered => 'تم التوصيل';

  @override
  String get stepWorking => 'جارٍ العمل';

  @override
  String get stepStarted => 'بدأت';

  @override
  String get stepCollected => 'تم الاستلام';

  @override
  String get stepDone => 'انتهت';

  @override
  String get startTrip => 'ابدأ الرحلة';

  @override
  String get startJob => 'ابدأ العمل';

  @override
  String get completeDelivery => 'إتمام التوصيل';

  @override
  String get callShort => 'اتصال';

  @override
  String get chatShort => 'محادثة';

  @override
  String get beforeYouFinish => 'قبل الإنهاء';

  @override
  String get tapToAdd => 'اضغط للإضافة';

  @override
  String get added => 'تمت الإضافة';

  @override
  String get missingTitle => 'لم تتم إضافته بعد';

  @override
  String get missingBody => 'أضفها أولًا. إذا أضفتها من قبل يمكنك المتابعة.';

  @override
  String get goBack => 'رجوع';

  @override
  String get continueAnyway => 'متابعة';

  @override
  String get cashTitle => 'تحصيل نقدي';

  @override
  String cashQuestion(String amount) {
    return 'هل حصّلت $amount نقدًا؟';
  }

  @override
  String get notYet => 'ليس بعد';

  @override
  String get yesCollected => 'نعم، تم التحصيل';

  @override
  String get jobRecord => 'سجل العمل';

  @override
  String get jobDetails => 'تفاصيل العمل';

  @override
  String get signHere => 'اطلب من العميل التوقيع في المساحة البيضاء';

  @override
  String get chooseReason => 'اختر سببًا أو اكتبه';

  @override
  String get serverAddress => 'عنوان الخادم';

  @override
  String get serverHelp => 'أدخل العنوان الذي أعطاك إياه مسؤول TireHub.';

  @override
  String get serverConnect => 'اتصال';

  @override
  String get serverInvalid =>
      'أدخل عنوان موقع يبدأ بـ https، مثل https://erp.example.com';

  @override
  String get serverNotFound =>
      'لم يرد أي موقع TireHub على هذا العنوان. تحقق من كتابته ومن اتصالك بالإنترنت.';

  @override
  String get serverReset => 'استخدام العنوان الأصلي';
}
