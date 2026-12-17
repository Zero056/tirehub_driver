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
}
