//
//  Constants.h
//  swig-pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <Voip-sdk-ios/Voip_sdk_ios.h>

extern NSString * const kIsIpv6;

#define enableSaund 1
//#define isIpv6 [[NSUserDefaults standardUserDefaults] boolForKey:kIsIpv6]
#define isTcp 1
#define isSvetets 1

#define isNeedVideo [[NSUserDefaults standardUserDefaults] boolForKey:kIsNeedVideo]

#define needAuthorizationData 1
#define isDebug [[NSUserDefaults standardUserDefaults] boolForKey:@"isDebug"]
#define IS_OS_8_OR_LATER ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0)
#define is_iOS_9_or_later ([[[UIDevice currentDevice] systemVersion] floatValue] >= 9.0)
//([[[UIDevice currentDevice] systemVersion] floatValue] >= 10.0)
#define is_iOS_10 ([[[UIDevice currentDevice] systemVersion] floatValue] >= 10.0)

#define is_iPad (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
#define is_iPhone (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPhone)
#define isActive ([[UIApplication sharedApplication] applicationState] == UIApplicationStateActive)
#define isInactive ([[UIApplication sharedApplication] applicationState] == UIApplicationStateInactive)
#define isBackground ([[UIApplication sharedApplication] applicationState] == UIApplicationStateBackground)

#define XLog(fmt, ...) DDLogDebug((@"%s (%d) " fmt), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__);


extern NSString * const kIsNeedVideo;

extern CGFloat const defaultTableRowHeight;

extern NSString * const kStatusKeyPath;

extern NSString * const kCallKey;
extern NSString * const kNetworkStatus;
extern NSString * const kCommercialChange;

extern NSString * const kNotificationCallAccept;
extern NSString * const kCardTransferURL;
extern NSString * const kSynkContacts;
extern NSString * const kLocationCity;
extern NSString * const kLocalContactType;
extern NSString * const kServerContactType;
extern NSString * const kDomainCustomersType;

extern NSString * const kWithEvent;
extern NSString * const kMissedCall;
extern NSString * const kDisableTariffReq;
extern NSString * const kHasTafficInRent;
extern NSString * const kGoToCommerce;
extern NSString * const kGracePeriod;
extern NSString * const kHasAdminLockMessage;
extern NSString * const kHasBalanceLockMessage;
extern NSString * const kDefVersion;
extern NSString * const kDateDefVersion;
extern NSString * const kOnHistoryUpdate;

extern NSString * const kMessageDictionaryImpp;
extern NSString * const kMessageDictionaryStatus;
extern NSString * const kMessageDictionaryReason;
extern NSString * const kMessageDictionaryDate;
extern NSString * const kMessageDictionaryText;
extern NSString * const kMessageDictionaryID;
extern NSString * const kShowRootController;

extern NSString *const kVoipToken;
extern NSString * const kSubscriptionsStart;
extern NSString * const kLocalContactsStart;

extern NSString * const kImppURIsKeyPath;
extern NSString * const kMyURIKeyPath ;
extern NSString * const kImppContactsKeyPath;
extern NSString * const kOnlineContactsKeyPath;
extern NSString * const kNotificationPresenceStatusChanged;
extern NSString * const kNotificationImppContactsChanged;
extern NSString * const kNotificationOnlineContactsChanged;

extern NSString * const kConversationTypeEntityName;

extern NSString * const kContactsDidChangeNotification;
extern NSString * const kContactPresenceDidChangeNotification;
extern NSString * const kConversationsDidChangeNotification;

extern NSString * const kStartingVoipEngine;
extern NSString * const kUpdateContact;
extern NSString * const kContactsQueryDidCompleteNotificationWithError;
extern NSString * const kNotificationAccountSave;
extern NSString * const kNotificationAccountDelete;
extern NSString * const kContactsDidChangeNotification ;
extern NSString * const kConversationsDidChangeNotification;

extern NSString * const kHistoryDictonaryUri;
extern NSString * const kHistoryDictionaryTime;
extern NSString * const kHistoryDictionaryDuration;
extern NSString * const kHistoryDictionaryType;

extern NSString * const kHistoryTypeIn;
extern NSString * const kHistoryTypeOut;
extern NSString * const kHistoryTypeMissed;
extern NSString * const kHistoryTypeFailed;

extern NSString * const kFavoriteType;
extern NSString * const kFamily;
extern NSString * const kFavoriteCotigoria;
extern NSString * const kNotificationContextStackSave;
extern NSString * const kNotificationContexContactSave;
extern NSString * const kRegisterTokenRequest;


extern NSString * const kNumPadClose;
extern NSString * const kShowAlert;
extern NSString * const kShowAlertEndMin;
extern NSString * const kShowAlertNoConnect;
extern NSString * const kShowHistory;

// default values for settings
extern NSString* const kAccountSipPortDefault;
extern NSString* const kAccountSipExpiryDefault;

extern NSString* const kDefaultVideoQuality;
extern NSString* const kDefaultBitrateWLAN;

/* advanced settings */
extern NSString * const kAdvancedFlagEchoCancelation;
extern NSString * const kAdvancedFlagICE;
extern NSString * const kAdvancedFlagTURN;
extern NSString * const kAdvancedTextTURNServer;
extern NSString * const kAdvancedTextTURNUsername;
extern NSString * const kAdvancedTextTURNPassword;
extern NSString * const kAdvancedFlagProximitySensor;

extern NSString * const kVideoBitrateWLAN;
extern NSString * const kVideoBitrate3G;
extern NSString * const kVideoBitrateDynamic;
extern NSString * const kPushNotificationUrl;
extern NSString * const kVideoCodecH264;
extern NSString * const kVideoCodecH263;
extern NSString * const kVideoCodecVP8;
extern NSString * const kVideo30Fps;
extern NSString * const kWelcomeScreenIndex;
extern NSString * const kEnableLog;
extern NSString * const kUseTestPushEnvironment;

extern NSString * const kIncomingCallsRingtone;
extern NSString * const kIncomingCallsFlagMusic;
extern NSString * const kIncomingCallsFlagVibration;
extern NSString * const kIncomingCallsFlagMissedCalls;

extern NSString * const kMessagesRingtone;
extern NSString * const kRingtone1;
extern NSString * const kRingtone2;
extern NSString * const kMessagesFlagVibration;
extern NSString * const kMessagesFlagMusic;

extern NSString* const kDefaultAccountSipTransport;

extern NSString* const kDeviceID;
extern NSString* const kIsEncryptionUsed;
extern NSString* const kEncryptedAccountSipAccount;
extern NSString* const kEncryptedAccountSipPassword;

@interface Constants : NSObject

@end
