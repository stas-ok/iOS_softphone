//
//  Constants.m
//  swig-pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "Constants.h"

//#define current_acc pjsua_acc_get_default()
//
//#define KEEP_ALIVE_INTERVAL 600
//#define needBackgroundMode 0

#define TimeInterval 30.0f
#define START_RESUSCITATION 100.0f
#define RESUSCITATION_CRITICAL 50.0f

CGFloat const defaultTableRowHeight = 54.0f;

NSString * const kIsNeedVideo = @"IsNeedVideo";


NSString * const kNotificationRegistrationRequired = @"NotificationRegistrationRequired";
NSString * const kNotificationSubscriptionsLimitReached = @"NotificationSubscriptionsLimitReached";


NSString * const kLaunch = @"Lanch";
NSString * const kSynkContacts = @"SynkContacts";

NSString * const kLocationCity = @"LocationCity";
NSString * const kLocalContactType = @"LocalContactType";
NSString * const kServerContactType = @"ServerContactType";
NSString * const kDomainCustomersType = @"DomainCustomers";

NSString * const kMissedCall = @"MissedCall";


NSString * const kDisableTariffReq = @"disableTariffReq";
NSString * const kHasTafficInRent = @"hasTafficInRent";
NSString * const kGracePeriod = @"GracePeriod";
NSString * const kHasAdminLock = @"hasAdminLock";
NSString * const kHasBalanceLock = @"hasBalanceLock";
NSString * const kDefVersion = @"DefVersion";
NSString * const kDateDefVersion = @"DateDefVersion";
NSString * const kOnHistoryUpdate = @"OnHistoryUpdate";
NSString * const kMessageDictionaryImpp = @"MessageDictionaryImpp";
NSString * const kMessageDictionaryStatus = @"MessageDictionaryStatus";
NSString * const kMessageDictionaryReason = @"MessageDictionaryReason";
NSString * const kMessageDictionaryDate = @"MessageDictionaryDate";
NSString * const kMessageDictionaryText = @"MessageDictionaryText";
NSString * const kMessageDictionaryID = @"MessageDictionaryID";
NSString * const kDownloadServerContact = @"DownloadServerContact";
NSString * const kLocalContactsStart = @"LocalContactsStart";
NSString * const kSubscriptionsStart = @"SubscriptionsStart";

NSString *const kVoipToken = @"VoipToken";

NSString * const kImppURIsKeyPath        = @"imppURIs";
NSString * const kMyURIKeyPath           = @"myURI";
NSString * const kImppContactsKeyPath    = @"imppContacts";
NSString * const kOnlineContactsKeyPath  = @"onlineContacts";



//
NSString * const kStatusKeyPath = @"statusSip";

NSString * const kContactsQueryDidCompleteNotificationWithError = @"ContactsQueryDidCompleteNotificationWithError";
NSString * const kNotificationPresenceStatusChanged = @"NotificationPresenceStatusChanged";
NSString * const kNotificationImppContactsChanged   = @"NotificationImppContactsChanged";
NSString * const kNotificationOnlineContactsChanged = @"NotificationOnlineContactsChanged";


NSString * const kConversationTypeEntityName = @"ConversationType";


NSString * const kStartingVoipEngine = @"StartingVoipEngine";
NSString * const kUpdateContact = @"UpdateContact";
NSString * const kNotificationAccountSave = @"NotificationAccountSave";
NSString * const kNotificationAccountDelete = @"NotificationAccountDelete";

NSString * const kContactsDidChangeNotification = @"ContactsDidChangeNotification";
NSString * const kContactPresenceDidChangeNotification = @"ContactPresenceDidChangeNotification";
NSString * const kConversationsDidChangeNotification = @"ConversationsDidChangeNotification";
NSString * const kRegisterTokenRequest = @"RegisterTokenRequest";

NSString * const kHistoryDictonaryUri           = @"HistoryDictonaryUri";
NSString * const kHistoryDictionaryTime         = @"HistoryDictionaryTime";
NSString * const kHistoryDictionaryDuration     = @"HistoryDictionaryDuration";
NSString * const kHistoryDictionaryType         = @"HistoryDictionaryType";

NSString * const kHistoryTypeIn = @"HistoryTypeIn";
NSString * const kHistoryTypeOut = @"HistoryTypeOut";
NSString * const kHistoryTypeMissed = @"HistoryTypeMissed";
NSString * const kHistoryTypeFailed = @"HistoryTypeOutFailed";


NSString * const kNumPadClose = @"NumPadClose";
NSString * const kShowAlert = @"ShowAlert";
NSString * const kShowAlertEndMin = @"ShowAlertEndMin";
NSString * const kShowAlertNoConnect = @"ShowAlertNoConnect";

// settings defaults values
NSString* const kAccountSipPortDefault = @"5060";
NSString* const kAccountSipExpiryDefault = @"600";

// Settings
NSString* const kDefaultVideoQuality =  @"384";
NSString* const kDefaultBitrateWLAN = @"512";
NSString * const kVideoBitrateWLAN = @"videoBitrateWLAN";
NSString * const kVideoBitrate3G = @"videoBitrate3G";
NSString * const kVideoBitrateDynamic = @"videoBitrateDynamic";
NSString * const kPushNotificationUrl = @"pushNotificationUrl";
NSString * const kVideoCodecH264 = @"videoCodecH264";
NSString * const kVideoCodecH263 = @"videoCodecH263";
NSString * const kVideoCodecVP8 = @"videoCodecVP8";
NSString * const kVideo30Fps = @"video30Fps";
NSString * const kWelcomeScreenIndex = @"WelcomeScreenIndex";
NSString * const kEnableLog = @"EnableLog";
NSString * const kUseTestPushEnvironment = @"useTestPushEnvironment";

NSString * const kAdvancedFlagEchoCancelation = @"AdvancedFlagEchoCancelation";
NSString * const kAdvancedFlagICE          = @"AdvancedFlagICE";

NSString * const kAdvancedFlagTURN         = @"AdvancedFlagTURN";
NSString * const kAdvancedTextTURNServer   = @"AdvancedTextTURNServer";
NSString * const kAdvancedTextTURNUsername = @"AdvancedTextTURNUsername";
NSString * const kAdvancedTextTURNPassword = @"AdvancedTextTURNPassword";
NSString * const kAdvancedFlagProximitySensor = @"AdvancedFlagProximitySensor";


NSString * const kFlagAllowCellularData = @"FlagAllowCellularData";


NSString * const kIncomingCallsFlagMusic = @"IncomingCallsFlagMusic";
NSString * const kIncomingCallsFlagVibration = @"IncomingCallsFlagVibration";
NSString * const kIncomingCallsRingtone = @"IncomingCallsRingtone";
NSString * const kRingtone1 = @"ringtone1";
NSString * const kRingtone2 = @"ringtone2";
NSString * const kIncomingCallsFlagMissedCalls = @"IncomingCallsFlagMissedCalls";


NSString * const kMessagesRingtone = @"MessagesRingtone";
NSString * const kMessagesFlagVibration = @"MessagesFlagVibration";
NSString * const kMessagesFlagMusic = @"MessagesFlagMusic";

NSString* const kDefaultAccountSipTransport = @"UDP";

NSString* const kDeviceID = @"DeviceID";
NSString* const kIsEncryptionUsed = @"isEncryptionUsed";
NSString* const kEncryptedAccountSipAccount = @"encryptedAccountSipAccount";
NSString* const kEncryptedAccountSipPassword = @"encryptedAccountSipPassword";

@implementation Constants

@end
