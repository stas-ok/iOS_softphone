//
//  SettingsStore.h
//  softphone
//
//  Created by Stas Okunskiy
//  Copyright © 2016 Firma «Svetets LTD». All rights reserved.
//

#import "Constants.h"
#import "Logger.h"
#import <Security/Security.h>
#import "SecurityManager.h"

@interface SettingsManager : NSObject {
    
}

// singleton object
+ (instancetype) sharedSettingsManager;

// List of stored properties
@property (nonatomic, copy) NSString* AccountSipLogin;
@property (nonatomic, copy) NSString* AccountSipDomain;
@property (nonatomic, copy) NSString* AccountSipPassword;
@property (nonatomic, copy) NSString* AccountSipPort;
@property (nonatomic, copy) NSString* AccountSipTransport;
@property (nonatomic, copy) NSString* AccountSipExpiry;
@property BOOL IncomingCallsFlagMusic;
- (NSString*) getIncomingCallsFlagMusicString;
@property BOOL IncomingCallsFlagVibration;
- (NSString*) getIncomingCallsFlagVibrationString;
@property (nonatomic, copy) NSString* IncomingCallsRingtone;
@property (nonatomic, copy) NSString* VideoBitrateWLAN;
@property (nonatomic, copy) NSString* VideoBitrate3G;
@property (nonatomic, copy) NSString* pushNotificationUrl;
@property BOOL VideoCodecH263;
@property BOOL VideoBitrateDynamic;

@property BOOL EnableLog;
@property BOOL useTestPushEnvironment;

@property NSInteger WelcomeScreenIndex;

// This property isn't saved, it's lifetime is equal to app lifetime
@property (nonatomic, retain) NSNotification* loginErrorCode;

- (NSString*) getVideoBitrateDynamicString;
- (NSString*) getVideoCodecH263String;

- (NSString *) mainDomain;

- (void) resetToFactoryDefaults;
- (void) resetSettings;
- (void) resetCredentials;
- (BOOL) hasCredentials;

- (BOOL) saveSettings;
- (BOOL) saveParameter:(NSString*)key withValue:(id)value;

- (void) saveDeviceID: (NSString*) token;
- (NSString*) loadDeviceID;

@end
