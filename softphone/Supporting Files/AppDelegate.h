//
//  AppDelegate.h
//
//  Created by Stas Okunskiy on 10.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PushKit/PushKit.h>
#import <AVFoundation/AVFoundation.h>
#import <Intents/Intents.h>
#import <Voip-sdk-ios/Voip_sdk_ios.h>
#import <CoreTelephony/CTTelephonyNetworkInfo.h>
#import <CoreTelephony/CTCarrier.h>
#import <CoreTelephony/CTCallCenter.h>
#import <CoreTelephony/CTCall.h>

#import <Fabric/Fabric.h>
#import <Crashlytics/Crashlytics.h>

#import "Logger.h"
#import "Constants.h"
#import "SettingsManager.h"

#import "ImppHelper.h"
#import "Voip.h"

#import "../Model/ReceivedCall.h"

#import "AFNetworking.h"
#import "AFNetworkReachabilityManager.h"

#import <UserNotifications/UNUserNotificationCenter.h>
#import <UserNotifications/UserNotifications.h>


@import Firebase;

//@import AppCenter;
//@import AppCenterAnalytics;
//@import AppCenterCrashes;


#if DEBUG
#define isSendTest 1
#else
#define isSendTest 0
#endif

@interface AppDelegate : UIResponder <UIApplicationDelegate, PKPushRegistryDelegate, UNUserNotificationCenterDelegate>{

//    @public NSObject *isCallNeededLock;
//    @public NSMutableArray<ReceivedCall*>* receivedPushCollection;
    
}

+ (AppDelegate *) shared;

@property (strong, nonatomic) UIWindow *window;
@property (nonatomic, strong) PKPushRegistry *voipRegistry;
@property (nonatomic, strong, readonly) ImppHelper    * impp;
@property (nonatomic, strong, readonly) Voip *voip;

@property (nonatomic, strong) NSDate *dateRegistr;
@property (nonatomic) BOOL isCall;
@property (nonatomic) BOOL isAccountChangeRequired;
// dirty hack, remove this later
@property BOOL needToReloadContacts;
@property (nonatomic, retain) NSMutableArray<ReceivedCall*>* receivedPushCollection;
@property (nonatomic, retain) NSObject* isCallNeededLock;

- (void) setupCallKit;
- (void) stopBackgraundReanimacia;
- (void) didCall;
- (DDFileLogger *) fileLogger;
- (void) showIncomingNotification:(NSDictionary *)callDictionary ;
- (BOOL) isNeedCall;
- (void) enterBackground;
- (void) restartVoip;
- (void) confirmCall: (NSDictionary*) callDict;
- (void) checkReceivedPushCollectionWithRemoveUri: (NSString*) remoteUri;
- (void) immediatelyNotifyAboutMissedCall: (NSString*) remoteUri;
- (void) engineSleepTimerStop;

@end

