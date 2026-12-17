// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TireHub Driver';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get identifier => 'Mobile or email';

  @override
  String get password => 'Password';

  @override
  String get myTasks => 'My tasks';

  @override
  String get open => 'Open';

  @override
  String get history => 'History';

  @override
  String get noTasks => 'No tasks assigned';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get rejectReason => 'Reason for rejecting';

  @override
  String get start => 'Start';

  @override
  String get arrived => 'I have arrived';

  @override
  String get navigate => 'Navigate';

  @override
  String get call => 'Call customer';

  @override
  String get proofPhoto => 'Delivery proof photo';

  @override
  String get signature => 'Customer signature';

  @override
  String get clear => 'Clear';

  @override
  String get saveSignature => 'Save signature';

  @override
  String get complete => 'Complete';

  @override
  String get failDelivery => 'Delivery failed';

  @override
  String get failReason => 'What went wrong?';

  @override
  String get notes => 'Notes';

  @override
  String cashToCollect(String amount) {
    return 'Cash to collect: $amount';
  }

  @override
  String get items => 'Items';

  @override
  String get beforePhoto => 'Before photo';

  @override
  String get afterPhoto => 'After photo';

  @override
  String get materials => 'Materials used';

  @override
  String get addMaterial => 'Add material';

  @override
  String get itemCode => 'Item code';

  @override
  String get qty => 'Qty';

  @override
  String get extraCharge => 'Additional charge';

  @override
  String get addCharge => 'Add charge (needs approval)';

  @override
  String get description => 'Description';

  @override
  String get amount => 'Amount';

  @override
  String get repairDetails => 'Repair details';

  @override
  String get requestConfirmation => 'Ask customer to confirm';

  @override
  String get customerConfirmed => 'Customer confirmed – complete job';

  @override
  String get collect => 'Mark collected';

  @override
  String get inspect => 'Submit inspection';

  @override
  String get condition => 'Condition';

  @override
  String get inspectionResult => 'Inspection result';

  @override
  String get photo => 'Photo';

  @override
  String get tracking => 'Location sharing';

  @override
  String get trackingOn => 'Sharing location for active task';

  @override
  String get trackingOff => 'Location sharing is off';

  @override
  String pendingPoints(int count) {
    return '$count points waiting to sync';
  }

  @override
  String get locationPermission =>
      'Location permission is required during active tasks.';

  @override
  String get uploaded => 'Uploaded';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get retry => 'Retry';

  @override
  String get genericError => 'Something went wrong';

  @override
  String get language => 'Language';

  @override
  String get chat => 'Chat';

  @override
  String get chatWithCustomer => 'Chat with customer';

  @override
  String get typeMessage => 'Type a message…';

  @override
  String get chatClosed => 'This conversation is closed.';

  @override
  String get supportTeam => 'Dispatch';

  @override
  String get messages => 'Messages';

  @override
  String get noMessages => 'No conversations';

  @override
  String get maintenanceTitle => 'The app is under maintenance';

  @override
  String get selectReason => 'Choose a reason';

  @override
  String get otherReason => 'Details (optional)';

  @override
  String get required => 'Required';

  @override
  String get callDispatch => 'Call dispatch';
}
