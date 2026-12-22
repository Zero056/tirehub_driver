import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TireHub Driver'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @identifier.
  ///
  /// In en, this message translates to:
  /// **'Mobile or email'**
  String get identifier;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @myTasks.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get myTasks;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks assigned'**
  String get noTasks;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @rejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejecting'**
  String get rejectReason;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'I have arrived'**
  String get arrived;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call customer'**
  String get call;

  /// No description provided for @proofPhoto.
  ///
  /// In en, this message translates to:
  /// **'Delivery proof photo'**
  String get proofPhoto;

  /// No description provided for @signature.
  ///
  /// In en, this message translates to:
  /// **'Customer signature'**
  String get signature;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @saveSignature.
  ///
  /// In en, this message translates to:
  /// **'Save signature'**
  String get saveSignature;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @failDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery failed'**
  String get failDelivery;

  /// No description provided for @failReason.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get failReason;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @cashToCollect.
  ///
  /// In en, this message translates to:
  /// **'Cash to collect: {amount}'**
  String cashToCollect(String amount);

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @beforePhoto.
  ///
  /// In en, this message translates to:
  /// **'Before photo'**
  String get beforePhoto;

  /// No description provided for @afterPhoto.
  ///
  /// In en, this message translates to:
  /// **'After photo'**
  String get afterPhoto;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'Materials used'**
  String get materials;

  /// No description provided for @addMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get addMaterial;

  /// No description provided for @itemCode.
  ///
  /// In en, this message translates to:
  /// **'Item code'**
  String get itemCode;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @extraCharge.
  ///
  /// In en, this message translates to:
  /// **'Additional charge'**
  String get extraCharge;

  /// No description provided for @addCharge.
  ///
  /// In en, this message translates to:
  /// **'Add charge (needs approval)'**
  String get addCharge;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @repairDetails.
  ///
  /// In en, this message translates to:
  /// **'Repair details'**
  String get repairDetails;

  /// No description provided for @requestConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Ask customer to confirm'**
  String get requestConfirmation;

  /// No description provided for @customerConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Customer confirmed – complete job'**
  String get customerConfirmed;

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Mark collected'**
  String get collect;

  /// No description provided for @inspect.
  ///
  /// In en, this message translates to:
  /// **'Submit inspection'**
  String get inspect;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @inspectionResult.
  ///
  /// In en, this message translates to:
  /// **'Inspection result'**
  String get inspectionResult;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @tracking.
  ///
  /// In en, this message translates to:
  /// **'Location sharing'**
  String get tracking;

  /// No description provided for @trackingOn.
  ///
  /// In en, this message translates to:
  /// **'Sharing location for active task'**
  String get trackingOn;

  /// No description provided for @trackingOff.
  ///
  /// In en, this message translates to:
  /// **'Location sharing is off'**
  String get trackingOff;

  /// No description provided for @pendingPoints.
  ///
  /// In en, this message translates to:
  /// **'{count} points waiting to sync'**
  String pendingPoints(int count);

  /// No description provided for @locationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required during active tasks.'**
  String get locationPermission;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericError;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @chatWithCustomer.
  ///
  /// In en, this message translates to:
  /// **'Chat with customer'**
  String get chatWithCustomer;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get typeMessage;

  /// No description provided for @chatClosed.
  ///
  /// In en, this message translates to:
  /// **'This conversation is closed.'**
  String get chatClosed;

  /// No description provided for @supportTeam.
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get supportTeam;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No conversations'**
  String get noMessages;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'The app is under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @selectReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason'**
  String get selectReason;

  /// No description provided for @otherReason.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get otherReason;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @callDispatch.
  ///
  /// In en, this message translates to:
  /// **'Call dispatch'**
  String get callDispatch;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @loginHint.
  ///
  /// In en, this message translates to:
  /// **'Your deliveries and jobs for today'**
  String get loginHint;

  /// No description provided for @noTasksHint.
  ///
  /// In en, this message translates to:
  /// **'New tasks appear here. Pull down to refresh.'**
  String get noTasksHint;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No finished tasks yet'**
  String get noHistory;

  /// No description provided for @stepAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get stepAccepted;

  /// No description provided for @stepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stepOnTheWay;

  /// No description provided for @stepArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get stepArrived;

  /// No description provided for @stepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stepDelivered;

  /// No description provided for @stepWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get stepWorking;

  /// No description provided for @stepStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get stepStarted;

  /// No description provided for @stepCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get stepCollected;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @startTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTrip;

  /// No description provided for @startJob.
  ///
  /// In en, this message translates to:
  /// **'Start job'**
  String get startJob;

  /// No description provided for @completeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Complete delivery'**
  String get completeDelivery;

  /// No description provided for @callShort.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callShort;

  /// No description provided for @chatShort.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatShort;

  /// No description provided for @beforeYouFinish.
  ///
  /// In en, this message translates to:
  /// **'Before you finish'**
  String get beforeYouFinish;

  /// No description provided for @tapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap to add'**
  String get tapToAdd;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get added;

  /// No description provided for @missingTitle.
  ///
  /// In en, this message translates to:
  /// **'Still to add'**
  String get missingTitle;

  /// No description provided for @missingBody.
  ///
  /// In en, this message translates to:
  /// **'Add these first. If you already added them earlier, you can continue.'**
  String get missingBody;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @continueAnyway.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAnyway;

  /// No description provided for @cashTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect cash'**
  String get cashTitle;

  /// No description provided for @cashQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you collect {amount} in cash?'**
  String cashQuestion(String amount);

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @yesCollected.
  ///
  /// In en, this message translates to:
  /// **'Yes, collected'**
  String get yesCollected;

  /// No description provided for @jobRecord.
  ///
  /// In en, this message translates to:
  /// **'Job record'**
  String get jobRecord;

  /// No description provided for @jobDetails.
  ///
  /// In en, this message translates to:
  /// **'Job details'**
  String get jobDetails;

  /// No description provided for @signHere.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to sign in the white area'**
  String get signHere;

  /// No description provided for @chooseReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason or write one'**
  String get chooseReason;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @serverHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the address your TireHub administrator gave you.'**
  String get serverHelp;

  /// No description provided for @serverConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get serverConnect;

  /// No description provided for @serverInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a site address that starts with https, for example https://erp.example.com'**
  String get serverInvalid;

  /// No description provided for @serverNotFound.
  ///
  /// In en, this message translates to:
  /// **'No TireHub site answered at this address. Check the spelling and your internet connection.'**
  String get serverNotFound;

  /// No description provided for @serverReset.
  ///
  /// In en, this message translates to:
  /// **'Use the original address'**
  String get serverReset;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
