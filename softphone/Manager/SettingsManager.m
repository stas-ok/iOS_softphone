//
//  SettingsStore.m
//  softphone
//
//  Created by Stas Okunskiy
//  Copyright © 2016 Firma «Svetets LTD». All rights reserved.
//

#import "SettingsManager.h"

@interface SettingsManager ()

@end

@implementation SettingsManager

NSURLCredentialStorage* secureStore;
NSString* encryptionKey;
SecurityManager* securityManager;
NSUserDefaults* userDefaults;

+ (instancetype) sharedSettingsManager {
    static SettingsManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [[SettingsManager alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedManager;
}

- (instancetype)init
{
    @try {
        self = [super init];
        securityManager = [[SecurityManager alloc] init];
        NSUUID* uniqueIdentifier = [[UIDevice currentDevice] identifierForVendor];
        NSLog(@"%@", uniqueIdentifier);
        encryptionKey = [NSString stringWithFormat:@"%@", uniqueIdentifier];
        
        userDefaults = [NSUserDefaults standardUserDefaults];
        
        [self loadValuesFromStorage:userDefaults];

        return self;
    }
    @catch(NSException* ex) {
        NSLog(@"%@", ex.reason);
    }
}

- (void) loadValuesFromStorage: (NSUserDefaults*) userDefaults {
    if ([userDefaults objectForKey:kAccountSipDomain]) {
        self.AccountSipDomain = [userDefaults stringForKey:kAccountSipDomain];
    }
    else {
        self.AccountSipDomain = @""; // empty string
    }

    if ([userDefaults objectForKey:kAccountSipPort]) {
        self.AccountSipPort = [userDefaults stringForKey:kAccountSipPort];
    }
    else {
        self.AccountSipPort = kAccountSipPortDefault;
    }
    if ([userDefaults objectForKey:kAccountSipExpiry]) {
        self.AccountSipExpiry = [userDefaults stringForKey:kAccountSipExpiry];
    }
    else {
        self.AccountSipExpiry = kAccountSipExpiryDefault;
    }
    if ([userDefaults objectForKey:kAccountSipTransport]) {
        self.AccountSipTransport = [userDefaults stringForKey:kAccountSipTransport];
    }
    else {
        self.AccountSipTransport = kDefaultAccountSipTransport; // move to const
    }
    if ([userDefaults objectForKey:kIncomingCallsFlagMusic]) {
        self.IncomingCallsFlagMusic = [userDefaults boolForKey:kIncomingCallsFlagMusic];
    }
    else {
        self.IncomingCallsFlagMusic = YES;
    }
    if ([userDefaults objectForKey:kIncomingCallsFlagVibration]) {
        self.IncomingCallsFlagVibration = [userDefaults boolForKey:kIncomingCallsFlagVibration];
    }
    else {
        self.IncomingCallsFlagVibration = YES;
    }
    if ([userDefaults objectForKey:kIncomingCallsRingtone]) {
        self.IncomingCallsRingtone = [userDefaults stringForKey:kIncomingCallsRingtone];
    }
    else {
        self.IncomingCallsRingtone = kRingtone1;
    }
    if ([userDefaults objectForKey:kVideoBitrateWLAN]) {
        self.VideoBitrateWLAN = [userDefaults stringForKey:kVideoBitrateWLAN];
    }
    else {
        self.VideoBitrateWLAN = kDefaultBitrateWLAN;
    }
    if ([userDefaults objectForKey:kVideoBitrate3G]) {
        self.VideoBitrate3G = [userDefaults stringForKey:kVideoBitrate3G];
    }
    else {
        self.VideoBitrate3G = kDefaultVideoQuality;
    }
    if ([userDefaults objectForKey:kPushNotificationUrl]) {
        self.pushNotificationUrl = [userDefaults stringForKey:kPushNotificationUrl];
    }
    else {
        self.pushNotificationUrl = nil;
    }
    if ([userDefaults objectForKey:kVideoCodecH263]) {
        self.VideoCodecH263 = [userDefaults boolForKey:kVideoCodecH263];
    }
    else {
        self.VideoCodecH263 = YES;
    }
    if ([userDefaults objectForKey: kVideoBitrateDynamic]) {
        self.VideoBitrateDynamic = [userDefaults boolForKey:kVideoBitrateDynamic];
    }
    else {
        self.VideoBitrateDynamic = NO;
    }
    if ([userDefaults objectForKey:kUseTestPushEnvironment]) {
        self.useTestPushEnvironment = [userDefaults boolForKey:kUseTestPushEnvironment];
    }
    else {
        self.useTestPushEnvironment = NO;
    }
    if ([userDefaults objectForKey: kWelcomeScreenIndex]) {
        self.WelcomeScreenIndex = [userDefaults integerForKey:kWelcomeScreenIndex];
    }
    else {
        self.WelcomeScreenIndex = 0;
    }
    
    // this is an old password, delete it later
    if ([userDefaults objectForKey: kAccountSipPassword]) {
        self.AccountSipPassword = [userDefaults stringForKey:kAccountSipPassword];
        
        // remove this one, if it's legit, then encrypt & save it later
        [userDefaults removeObjectForKey:kAccountSipPassword];
    }
    
    // login has higher priority
    if ([userDefaults objectForKey:kAccountSipLogin]) {
        self.AccountSipLogin = [userDefaults stringForKey:kAccountSipLogin];
        
        // remove this one, if it's legit, then encrypt & save it later
        [userDefaults removeObjectForKey:kAccountSipLogin];
    }
    
    // old login & password. Have more priority, than previous password
    secureStore = [NSURLCredentialStorage sharedCredentialStorage];
    NSDictionary * credentials = [secureStore credentialsForProtectionSpace: self.protectionSpace];
    NSURLCredential * cred = [credentials.objectEnumerator nextObject];
    
    // YES, check for nil will not work here, use length instead
    if ([cred.user length] > 0 && [cred.password length] > 0) {
        self.AccountSipLogin = cred.user;
        self.AccountSipPassword = cred.password;
    }
    
    // remove values from NSURLCredentialStorage
    // login & password should be stored in keychain instead
    if (cred) {
        [secureStore removeCredential: cred forProtectionSpace: self.protectionSpace];
    }
    
    // Encrypted values. These are the correct ones
    if ([userDefaults objectForKey:kEncryptedAccountSipPassword]) {
        NSData* passwordData = [userDefaults dataForKey:kEncryptedAccountSipPassword];
        NSData* resultPasswordData = [securityManager DecryptStream:passwordData Key:encryptionKey];
        self.AccountSipPassword = [[NSString alloc] initWithData:resultPasswordData encoding:NSUTF8StringEncoding];
    }
    
    if ([userDefaults objectForKey:kEncryptedAccountSipAccount]) {
        NSData* accountData = [userDefaults dataForKey:kEncryptedAccountSipAccount];
        NSData* resultAccountData = [securityManager DecryptStream:accountData Key:encryptionKey];
        self.AccountSipLogin = [[NSString alloc] initWithData:resultAccountData encoding:NSUTF8StringEncoding];
    }
    
    [self saveSettings];
}

- (NSString *) mainDomain {
    NSString * server = self.AccountSipDomain;
    DDLogDebug(@"\n\nserver -> %@ \n\n", server);
    return server;
}

- (NSString *)getIncomingCallsFlagMusicString {
    return [NSString stringWithFormat:@"%@", self.IncomingCallsFlagMusic ? @"YES" : @"NO"];
}

- (NSString *)getIncomingCallsFlagVibrationString {
    return [NSString stringWithFormat:@"%@", self.IncomingCallsFlagVibration ? @"YES" : @"NO"];
}

- (NSString *)getVideoBitrateDynamicString {
    return [NSString stringWithFormat:@"%@", self.VideoBitrateDynamic ? @"YES" : @"NO"];
}

- (NSString*) getVideoCodecH263String {
    return [NSString stringWithFormat:@"%@", self.VideoCodecH263 ? @"YES" : @"NO"];
}

- (NSURLProtectionSpace *) protectionSpace
{
    NSString * domain = self.AccountSipDomain;
    if( !domain.length)
        domain = [[NSBundle mainBundle] objectForInfoDictionaryKey: (NSString *) kCFBundleNameKey ];; //some default domain
    
    NSURLCredentialStorage * store = [NSURLCredentialStorage sharedCredentialStorage];
    for( NSURLProtectionSpace * existing in [store allCredentials])
    {
        if( [existing.host isEqualToString: domain])
        {
            return existing;
        }
    }
    
    return [[NSURLProtectionSpace alloc] initWithHost: domain
                                          port: 5060
                                      protocol: @"sip"
                                         realm: @"RTC CallManager"
                          authenticationMethod: NSURLAuthenticationMethodHTTPDigest];
}

- (BOOL) isCredentialKey: (NSString *) key
{
    /* ignore credentials */
    if([key isEqualToString: kEncryptedAccountSipAccount] ||
       [key isEqualToString: kEncryptedAccountSipPassword])
    {
        return YES;
    }
    return NO;
}

- (BOOL)synchronize
{
    BOOL ok = [[NSUserDefaults standardUserDefaults] synchronize];
    
    return ok;
}

- (void) resetToFactoryDefaults
{
    [self resetSettings];
    [self resetCredentials];
    [self loadValuesFromStorage:[NSUserDefaults standardUserDefaults]];
}

- (void) resetSettings
{
    NSString * domainName = [[NSBundle mainBundle] bundleIdentifier];
    [[NSUserDefaults standardUserDefaults] removePersistentDomainForName: domainName];
}

- (BOOL) saveSettings {
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    
    [userDefaults setObject:self.AccountSipDomain forKey:kAccountSipDomain];
    
    NSMutableData* accountData = (NSMutableData*)[self.AccountSipLogin dataUsingEncoding:NSUTF8StringEncoding];
    if (accountData != nil) {
        [securityManager EncryptStream:&accountData Key:encryptionKey];
        [userDefaults setObject:accountData forKey:kEncryptedAccountSipAccount];
    }
    
    NSMutableData* passwordData = (NSMutableData*)[self.AccountSipPassword dataUsingEncoding:NSUTF8StringEncoding];
    if (passwordData != nil) {
        [securityManager EncryptStream:&passwordData Key:encryptionKey];
        [userDefaults setObject:passwordData forKey:kEncryptedAccountSipPassword];
    }
    
    if (!self.AccountSipPort) {
        self.AccountSipPort = kAccountSipPortDefault;
    }
    
    [userDefaults setObject:self.AccountSipPort forKey:kAccountSipPort];
    
    if (!self.AccountSipTransport) {
        self.AccountSipTransport = kDefaultAccountSipTransport;
    }
    
    [userDefaults setObject:self.AccountSipTransport forKey:kAccountSipTransport];
    
    if (!self.AccountSipExpiry) {
        self.AccountSipExpiry = kAccountSipExpiryDefault;
    }
    
    [userDefaults setObject:self.AccountSipExpiry forKey:kAccountSipExpiry];
    
    [userDefaults setObject:[NSNumber numberWithBool: self.IncomingCallsFlagMusic] forKey:kIncomingCallsFlagMusic];
    [userDefaults setObject:[NSNumber numberWithBool: self.IncomingCallsFlagVibration] forKey:kIncomingCallsFlagVibration];
    [userDefaults setObject:self.IncomingCallsRingtone forKey:kIncomingCallsRingtone];
    [userDefaults setObject:self.VideoBitrateWLAN forKey:kVideoBitrateWLAN];
    [userDefaults setObject:self.VideoBitrate3G forKey:kVideoBitrate3G];
    [userDefaults setObject:self.pushNotificationUrl forKey:kPushNotificationUrl];
    [userDefaults setObject:[NSNumber numberWithBool: self.VideoCodecH263] forKey:kVideoCodecH263];
    [userDefaults setObject:[NSNumber numberWithBool: self.VideoBitrateDynamic] forKey:kVideoBitrateDynamic];
    [userDefaults setObject:[NSNumber numberWithLong:self.WelcomeScreenIndex] forKey:kWelcomeScreenIndex];
    [userDefaults setObject:[NSNumber numberWithBool:self.useTestPushEnvironment] forKey:kUseTestPushEnvironment];
    
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL) saveParameter:(NSString*)key withValue:(id)value {
    NSNumberFormatter *f = [[NSNumberFormatter alloc] init];
    f.numberStyle = NSNumberFormatterDecimalStyle;
    
    if ([key isEqualToString:kEncryptedAccountSipAccount])
        self.AccountSipLogin = value;
    else  if ([key isEqualToString:kAccountSipDomain])
        self.AccountSipDomain = value;
    else  if ([key isEqualToString:kEncryptedAccountSipPassword])
        self.AccountSipPassword = value;
    else  if ([key isEqualToString:kAccountSipPort])
        self.AccountSipPort = value;
    else  if ([key isEqualToString:kAccountSipTransport])
        self.AccountSipTransport = value;
    else  if ([key isEqualToString:kAccountSipExpiry])
        self.AccountSipExpiry = value;
    else if ([key isEqualToString:kIncomingCallsFlagMusic])
        self.IncomingCallsFlagMusic = [self getBoolFromChar:[value intValue]];
    else if ([key isEqualToString:kIncomingCallsFlagVibration])
        self.IncomingCallsFlagVibration = [self getBoolFromChar:[value intValue]];
    else  if ([key isEqualToString:kIncomingCallsRingtone])
        self.IncomingCallsRingtone = value;
    else  if ([key isEqualToString:kVideoBitrateWLAN])
        self.VideoBitrateWLAN = value;
    else  if ([key isEqualToString:kVideoBitrate3G])
        self.VideoBitrate3G = value;
    else if ([key isEqualToString:kPushNotificationUrl])
        self.pushNotificationUrl = value;
    else  if ([key isEqualToString:kVideoCodecH263])
        self.VideoCodecH263 = [self getBoolFromChar:[value intValue]];
    else if ([key isEqualToString:kUseTestPushEnvironment])
        self.useTestPushEnvironment = [self getBoolFromChar:[value intValue]];
    else if ([key isEqualToString:kVideoBitrateDynamic])
        self.VideoBitrateDynamic = [self getBoolFromChar:[value intValue]];
    else if ([key isEqualToString:kWelcomeScreenIndex]) {
        self.WelcomeScreenIndex = [value longValue];
    }
    else {
        return NO;
    }
    
    return YES;
}

- (void) resetCredentials
{
    //clear the keychain
    NSDictionary * credentials = [secureStore credentialsForProtectionSpace: self.protectionSpace];
    NSURLCredential * credential = [credentials.objectEnumerator nextObject];
    
    if( credential)
    {
        [secureStore removeCredential: credential forProtectionSpace: self.protectionSpace];
    }
}


- (BOOL) hasCredentials
{
    NSString * server = self.AccountSipDomain;
    NSString * user = self.AccountSipLogin;
    NSString * password = self.AccountSipPassword;
    if( server.length && user.length && password.length)
        return YES;
    return NO;
}

- (BOOL) getBoolFromChar: (int) c
{
    if(c == 0)
    {
        return NO;
    }
    else
    {
        return YES;
    }
}

- (void) saveDeviceID: (NSString*) token {
    [userDefaults setObject:token forKey:kDeviceID];
    [userDefaults synchronize];
}

- (NSString*) loadDeviceID {
    return [userDefaults objectForKey:kDeviceID];
}

@end
