//
//  AppDelegate.m
//
//  Created by Stas Okunskiy on 10.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//
//


#import "AppDelegate.h"
//#import "UIDevice+Hardware.h"
#import "SettingsManager.h"
#import "Parsed.h"
#import "Show.h"
#import "VideoCallVC.h"

//  @import NetworkExtension;

static BOOL grantedCamera, grantedMicrophone;

@interface AppDelegate (){
    
    DDFileLogger *fileLogger;
    UIImageView *backImagView;
    
    UILocalNotification *incomingNotification;
    NSTimer * timer;
    NSString *ipAdress;
    NSTimer* receivedPushCollectionTimer;
    
    UIBackgroundTaskIdentifier bgTask;
}


@property (nonatomic, strong, readwrite) NSString *voipToken;
@property (nonatomic, strong, readwrite) ImppHelper * impp;
@property (nonatomic, strong, readwrite) Voip *voip;
@property (nonatomic) UIBackgroundTaskIdentifier backgroundTaskID;

@property (nonatomic)NSTimer* engineUnregisterTimer;

@end

@implementation AppDelegate

@synthesize needToReloadContacts;
@synthesize receivedPushCollection;
@synthesize isCallNeededLock;

+ (AppDelegate *) shared {
    AppDelegate *sharedSelf = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    return sharedSelf;
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.

    //NEAppPushManager *manager = NEAppPu
    
    [self initLogHistory];
    

    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    [def setBool:true forKey:kEnableConference];
    [def setBool:true forKey:kIsNeedVideo];
    // [def setBool:false forKey:kIsNeedVideo];
    if ([def synchronize]) {
        XLog(@"is need video -> %@", isNeedVideo ? @"YES":@"NO");
    }
    
    XLog(@"\n--------------------\n Application did finish launching \n--------------------\n");
    
    // Lock object for mutex
    isCallNeededLock = [[NSObject alloc] init];
    
    [[DBManager sharedManager] moc];

    if (@available(iOS 10.0, *)) {
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        center.delegate = self;
        [center requestAuthorizationWithOptions:UNAuthorizationOptionAlert
                              completionHandler:^(BOOL granted, NSError * _Nullable error) {
            XLog(@"Request Authorization With Options %@",granted?@"Yes":@"No");
        }];
    } else {
        UIUserNotificationSettings * notificationSettings = [UIUserNotificationSettings settingsForTypes: UIUserNotificationTypeBadge |
                                                             UIUserNotificationTypeSound |
                                                             UIUserNotificationTypeAlert
                                                             categories: nil];
        [application registerUserNotificationSettings: notificationSettings ];

        [application setApplicationIconBadgeNumber:0];
        [application beginReceivingRemoteControlEvents];
        
    }
    
    [self voipRegistration:application didFinishLaunchingWithOptions:launchOptions];

    needToReloadContacts = NO;
   // requiredRegister = NO;
    
    // Callkit
    [self setupCallKit];
    /*
    if (@available(iOS 10.0, *)) {
        [[self.voip callKit] setupWithAppName:@"РТ Телефон"
                           supportsVideo:YES
                 actionNotificationBlock:^(CXCallAction * action, CallActionType actionType) {
                     XLog(@"action - %@ actionType %ld",action ,(long)actionType);
                 }];
    }
    */
    
    [SettingsManager sharedSettingsManager];

//    XLog(@"model -> %@ %@ %@ %@",
//         [[UIDevice currentDevice] model],
//         [[UIDevice currentDevice] localizedModel],
//         [UIDevice currentDevice].debugDescription,
//         [[UIDevice currentDevice] systemName]);
//    
//  // UIDevice *device = [UIDevice currentDevice];
    XLog(@"device-> %@", [Tools shared].systemDeviceName );
    
    
    if ([self.settingsStore hasCredentials]) {
        DDLogDebug(@"\n--------------------\n Credentials exist. Starting engine after application launch \n--------------------\n");
        [self.voip runSip];
    }
    
  //  ipAdress = Tools.shared.getIPAddress;
    
    if (receivedPushCollection == nil) {
        receivedPushCollection = [[NSMutableArray alloc] init];
    }
    
    /*
    [MSAppCenter start:@"b1b85612-e827-424d-9309-8f03ca03d8aa" withServices:@[
      [MSAnalytics class],
      [MSCrashes class]
    ]];
    */
    
    return YES;
}


- (void) setupCallKit {
    if (@available(iOS 10.0, *)) {
           [[Show share] setupWithAppName:@"CloverTel"/*@"РТ Телефон"*/
                     supportsVideo:isNeedVideo
           actionNotificationBlock:^(CXCallAction * action, CallActionType actionType) {
               XLog(@"action - %@ actionType %ld",action ,(long)actionType);
           }];
       }
}

// Hold
- (void) pauseCall {
    NSError *error = nil;
    BOOL onHold = [Sip.instance.callDict[@"Hold"] boolValue];
    NSString* contactName = Sip.instance.callDict[kCallDictionaryRemoteURI];
    if ([self isOnPhoneCall] && !onHold) {
       // NSError *error =nil;
        NSInteger callID = [Sip.instance.callDict[kCallDictionaryCallID] integerValue];
        [[Sip instance] toggleHold:callID isError:&error];
        if (error) {
            DDLogError(@"error pauseCall: %@",error.localizedDescription);
        }else{
            UILocalNotification * notification = [UILocalNotification new];
            notification.alertBody = [NSString stringWithFormat:@"%@ %@ %@",
                                      NSLocalizedString(@"TalkOnHold1", @"Talk with"),
                                      contactName,
                                      NSLocalizedString(@"TalkOnHold2", @"On hold")];
            notification.repeatInterval = NSCalendarUnitSecond;
            [[UIApplication sharedApplication] presentLocalNotificationNow: notification];
        }
    }
}

-(bool)isOnPhoneCall {
    /*
     Returns YES if the user is currently on a phone call
     */
    BOOL isiPhoneCall;
    CTCallCenter *callCenter = [[CTCallCenter alloc] init] ;
    for (CTCall *call in callCenter.currentCalls)  {
        if (call.callState == CTCallStateConnected ||
            call.callState == CTCallStateIncoming) {
            isiPhoneCall = YES;
            DDLogInfo(@"\n\r networkInfo is phone call  ? %@ \n\r", isiPhoneCall?@"Yes":@"No");
            return YES;
        }
    }
    isiPhoneCall = NO;
    DDLogInfo(@"\n\r networkInfo is phone call  ? %@ \n\r", isiPhoneCall?@"Yes":@"No");
    return NO;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    XLog(@"\n--------------------\n Application will resign active \n--------------------\n");
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    
    // missed calls checker timer
    if (receivedPushCollectionTimer == nil) {
        XLog(@"Starting push collection timer");
        receivedPushCollectionTimer = [NSTimer scheduledTimerWithTimeInterval:20.0
                                                                       target:self
                                                                     selector:@selector(checkReceivedPushCollection)
                                                                     userInfo:nil
                                                                      repeats:YES];
    }
    
#if 1
    if(![Sip instance].isActiveCall){
        backImagView = [[UIImageView alloc] initWithFrame:self.window.rootViewController.view.frame];
        backImagView.backgroundColor = [StyleApp navigationColor];//[UIColor colorWithPatternImage:background];
        backImagView.image = [UIImage imageNamed:@"LImage"];
        [backImagView  setContentMode:UIViewContentModeCenter];
        [self.window addSubview:backImagView];
    }
#endif
    
     if (!is_iOS_10){
        BOOL isActiveCall = [Sip instance].isActiveCall;
        BOOL onHold = [Sip.instance.callDict[@"Hold"] boolValue];
        NSError * error = nil;
        if (isActiveCall && onHold) {
            NSInteger callID = [Sip.instance.callDict[kCallDictionaryCallID] integerValue];
            [[Sip instance] toggleHold:callID isError:&error];
            if (error) {
                DDLogError(@"error %@", error.localizedDescription);
            }
        }
    }

    // Engine sleep timer activates here
    [self engineSleepTimerStop];
//    if (_engineUnregisterTimer != nil) {
//        if ([_engineUnregisterTimer isValid]) {
//            [_engineUnregisterTimer invalidate];
//        }
//        _engineUnregisterTimer = nil;
//    }
    
    _engineUnregisterTimer = [NSTimer scheduledTimerWithTimeInterval:30.0
                                                             target:self
                                                           selector:@selector(unregisterEngine)
                                                           userInfo:nil
                                                            repeats:NO];
    
}

- (void) engineSleepTimerStop{
    if (_engineUnregisterTimer != nil) {
        if ([_engineUnregisterTimer isValid]) {
            [_engineUnregisterTimer invalidate];
        }
        _engineUnregisterTimer = nil;
    }
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    XLog(@"\n--------------------\n Application did enter background \n--------------------\n");
    
#if 0
    bgTask = [application beginBackgroundTaskWithName:@"RTTask" expirationHandler:^{
        // Clean up any unfinished task business by marking where you
        // stopped or ending the task outright.
        [application endBackgroundTask:self->bgTask];
        self->bgTask = UIBackgroundTaskInvalid;
    }];

    // Start the long-running task and return immediately.
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{

        // Do the work associated with the task, preferably in chunks.

        [application endBackgroundTask:self->bgTask];
        self->bgTask = UIBackgroundTaskInvalid;
    });
#endif
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(0.5f * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
                       if (self->backImagView) {
                           [self->backImagView removeFromSuperview];
                       }
                   });
    
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    XLog(@"\n--------------------\n Application will enter foreground \n--------------------\n");
    
    // disable push collection timer
    if (receivedPushCollectionTimer != nil) {
        if (receivedPushCollectionTimer.isValid) {
            @synchronized (receivedPushCollection) {
                [self checkReceivedPushCollection];
                [receivedPushCollectionTimer invalidate];
                receivedPushCollectionTimer = nil;
                XLog(@"Invalidating push collection timer");
            }
        }
    }
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    XLog(@"\n--------------------\n Application did become active \n--------------------\n");
    
    if (_engineUnregisterTimer != nil) {
        if ([_engineUnregisterTimer isValid]) {
            [_engineUnregisterTimer invalidate];
            _engineUnregisterTimer = nil;
        }
    }
    
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    if (backImagView) {
        [backImagView removeFromSuperview];
    }
    
    if (!is_iOS_10){
        BOOL onHold = [Sip.instance.callDict[@"Hold"] boolValue];
        
        if (onHold && ![self isOnPhoneCall]) {
            [self pauseCall];
        }
    }

    // [self stopBackgraundReanimacia];
}

- (void) stopBackgraundReanimacia{

}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    XLog(@"\n--------------------\n Application will terminate \n--------------------\n");
    [[Sip instance] terminate:^(NSError *error) {
        if (error == nil) {
            XLog(@"\n--------------------\n Engine terminated, restarting engine now. \n--------------------\n");
        }
    }];
}


static NSString *callToUri = @"";
static bool needVideo = NO;
- (BOOL) isNeedCall {
    if (callToUri.length) {
        [self setIsCall:true];
        return YES;
    }else{
        return NO;
    }
}

- (void) didCall {
    [[Sip instance] audio];
    [self.voip makeCall:callToUri withVideo:needVideo];
    needVideo = NO;
    callToUri = @"";
}

- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^)(NSArray<id<UIUserActivityRestoring>> * _Nullable))restorationHandler{

    XLog(@"\n--------------------\n Application will continue user activity \n--------------------\n");
    if (@available(iOS 10.0, *)) {
        INInteraction *interaction = userActivity.interaction;
        INPerson *contact = nil;
        if ( [Sip instance].isActiveCall) {
            if (@available(iOS 10.0, *)) {
                if ([interaction.intent isKindOfClass:[INStartVideoCallIntent class]]) {
                    
                    int state = [Sip.instance.callDict[kCallDictionaryState] intValue];
                    if (state == 5){
                        [[Sip instance] onVideoClick];
                    }
                }
            }
        }else{
            if (@available(iOS 10.0, *)) {
                if ([interaction.intent isKindOfClass:[INStartVideoCallIntent class]]) {
                    XLog(@"\n\n Video call from user activity  \n\n");
                    INStartVideoCallIntent *startVideoCallIntent = (INStartVideoCallIntent *)interaction.intent;
                    contact = startVideoCallIntent.contacts[0];
                    needVideo = YES;
                }else{
                    XLog(@"\n\n Audio call from user activity  \n\n");
                    INStartAudioCallIntent *startAudioCallIntent = (INStartAudioCallIntent *)interaction.intent;
                    contact = startAudioCallIntent.contacts[0];
                    needVideo = NO;
                }
                INPersonHandle *personHandle = contact.personHandle;
                NSString *phoneNumber = personHandle.value;
                
                XLog(@"PhoneNumber:%@ at user activity",phoneNumber);
                Parsed *p = [Parsed new];
                NSString *schema = [p parsedUriFoType:phoneNumber];
                if ([schema isEqualToString:kSchemeSip]) {
                    callToUri = phoneNumber;
                }else{
                    callToUri = [Tools.shared scannerTel:phoneNumber];
                }
                
                if (callToUri != nil && ![callToUri isEqualToString: @""]) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        @synchronized (self->isCallNeededLock) {
                            
                            BOOL isCallNeeded = self.isNeedCall;
                            enum SipRegistrationStatus sipStatus = [self.voip statusSip];
                            if (isCallNeeded && sipStatus == SipRegistrationOnline){
                                XLog(@"Continue user activity: A call is needed, executing now");
                                [self didCall];
                            }
                            else {
                                XLog(@"Continue user activity: Call needed is %@, sip status is %u", isCallNeeded ? @"YES": @"NO", sipStatus);
                            }
                        }
                    });
                }
            }
        }
    }
    return YES;
}

- (BOOL) application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options{
    callToUri = url.absoluteString;
    needVideo = NO;
    return YES;
}

- (void) enterBackground {
    XLog(@"\n--------------------\n Application entered background. Sending unregister request now \n--------------------\n");
    [self unregisterEngine];
}

- (void) unregisterEngine {
    if (!self.voip.isCall && ![[Sip instance] isActiveCall]){
        XLog(@"isActiveCall false");
#if 1
        [[Sip instance] registerSipAccount:false handler:^(NSError *error) {
            if (error) {
                DDLogInfo(@"Error Unregister sip account");
            }
        }];
#endif
    }else{
        XLog(@"isActiveCall true");
    }
}

#pragma mark - Setup logs
- (DDFileLogger *) fileLogger{
    return fileLogger;
}

- (void) initLogHistory {
    /** Add log history **/
    XLog(@"\n--------------------\n Initialising log history \n--------------------\n");
   // [DDLog addLogger:[DDTTYLogger sharedInstance]]; // TTY = Xcode console
    [DDLog addLogger:[DDASLLogger sharedInstance]]; // ASL = Apple System Logs
    
    fileLogger = [[DDFileLogger alloc] init]; // File Logger
    fileLogger.rollingFrequency = 60 * 60 * 24; // 24 hour rolling
    fileLogger.logFileManager.maximumNumberOfLogFiles = 7;
    [DDLog addLogger:fileLogger];
    
    /****/
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    NSInteger version = [[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleVersion"] integerValue];
    NSUInteger defVersion = [def integerForKey:kDefVersion];
    if (defVersion != version) {
        [def setInteger:version forKey:kDefVersion];
        [def setObject:[NSDate date] forKey:kDateDefVersion];
        [def synchronize];
    }
    
#if DEBUG
    [self logUser];
    [[NSUserDefaults standardUserDefaults] setBool:true forKey:@"isDebug"];
    [[NSUserDefaults standardUserDefaults] synchronize];
#else
    [self logUser];
    [[NSUserDefaults standardUserDefaults] setBool:false forKey:@"isDebug"];
    [[NSUserDefaults standardUserDefaults] synchronize];
#endif
    
    [FIRApp configure];
    
    [self checkVideoCam];
    
}

- (void) logUser {
    
    // Override point for customization after application launch.
    [Fabric with:@[[Crashlytics class]]];
    
     // TODO: Use the current user's information
    if ([self.settingsStore hasCredentials]){
        NSString *accound = [self.settingsStore AccountSipLogin];
        NSString *sipUri = [NSString stringWithFormat:@"%@@%@",[self.settingsStore AccountSipLogin],
                            [self.settingsStore AccountSipDomain]];
        NSString *displayName = [self.settingsStore AccountSipLogin];


        [CrashlyticsKit setUserIdentifier:accound];
        [CrashlyticsKit setUserEmail:sipUri];
        [CrashlyticsKit setUserName:displayName];
    }
}

#pragma mark -  Settings store
- (SettingsManager *) settingsStore {
    return [SettingsManager sharedSettingsManager];
}



#pragma mark - Orientation
- (UIInterfaceOrientationMask)application:(UIApplication *)application supportedInterfaceOrientationsForWindow:(UIWindow *)window{
    if ([self.window.rootViewController.presentedViewController isKindOfClass:[VideoCallVC class]]){
        VideoCallVC *videoCallViewController = (VideoCallVC *) self.window.rootViewController.presentedViewController;
        // TODO: Fix UI for video view later
        if (videoCallViewController.isVideoPresented){
            return UIInterfaceOrientationMaskAll;
        }else{
            return UIInterfaceOrientationMaskPortrait;
        }
       // return UIInterfaceOrientationMaskPortrait;
    }else if ([self.window.rootViewController.presentedViewController isKindOfClass:[UIImagePickerController class]]){
        
        return UIInterfaceOrientationMaskAll;
        
    }else if ([self.window.rootViewController isKindOfClass:[UISplitViewController class]]){
        return UIInterfaceOrientationMaskPortrait;
//        return UIInterfaceOrientationMaskAll;
        //return UIInterfaceOrientationMaskLandscape;
        
    } else{
        
#if 0
        if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPhone) {
            return UIInterfaceOrientationMaskPortrait;
        }else{
            return UIInterfaceOrientationMaskLandscape;
        }
#else
        return UIInterfaceOrientationMaskPortrait;
#endif
    }
}

#pragma mark - Voip
- (Voip *) voip{
    if (!_voip) {
        _voip = [Voip new];
    }
    return _voip;
}

- (void) restartVoip {
    XLog(@"\n--------------------\n Terminating engine. \n--------------------\n");
    [[Sip instance] terminate:^(NSError *error) {
        if (error == nil) {
            XLog(@"\n--------------------\n Engine terminated, restarting engine now. \n--------------------\n");
            [[self voip] runSip];
            self->needToReloadContacts = YES;
        }
    }];
}

#pragma mark - ImppHelper
- (ImppHelper *) impp{
    if (!_impp) 
        _impp = [ImppHelper new];
    return _impp;
}

#pragma mark - Local Notification
- (void) showIncomingNotification:(NSDictionary *)callDictionary {
    XLog(@"\n--------------------\n Received notification \n--------------------\n");
    incomingNotification = [UILocalNotification new];
    NSString * contactName = nil;
    Parsed *pasedCall = [[Parsed alloc] init];
    if ([pasedCall parsedCallDictionary:callDictionary]) {
        
        NSString *uri = pasedCall.uri;
        NumberType * number = [DBManager.sharedManager numberForUri: uri];
        if( number)
            contactName = number.contact.fullName;
        
        if(!contactName) contactName = uri;
       // incomingNotification.userInfo   = callDictionary;
        incomingNotification.alertAction = NSLocalizedString(@"Answer the call", @"Anser the call from alert");
        incomingNotification.alertBody  = [ NSString stringWithFormat:@"%@: %@" ,NSLocalizedString(@"Incoming call", @"Incoming call "), contactName];
        //localNotification.soundName  = @"messagesent.wav";//Users/stas/Work/Developer/IOS/softphone/softphone/Supporting Files/SoundEffects/messagesent.wav
        incomingNotification.repeatInterval = NSCalendarUnitSecond;
        incomingNotification.hasAction = YES;
        
        /// incomingNotification.applicationIconBadgeNumber = [[UIApplication sharedApplication] applicationIconBadgeNumber] + 1;
        [[UIApplication sharedApplication] presentLocalNotificationNow: incomingNotification];
    }
}

- (void) cancelNotification{
    
    if (incomingNotification != nil){
        [[UIApplication sharedApplication] cancelAllLocalNotifications];
        incomingNotification = nil;
    }
}

- (void) reanimaciaMessage:(NSString *)message {
    if (@available(iOS 10.0, *)) {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        
        content.title = [NSString localizedUserNotificationStringForKey:@"Reanimacia" arguments:nil];
        content.body = [NSString localizedUserNotificationStringForKey:[NSString stringWithFormat:@"%@ - %f", message,
                                                                        [[UIApplication sharedApplication] backgroundTimeRemaining]] arguments:nil];
        content.sound = [UNNotificationSound defaultSound];
        content.userInfo = @{@"type":@"reanimacia"};
        // 4. update application icon badge number
        // content.badge = [NSNumber numberWithInteger:([UIApplication sharedApplication].applicationIconBadgeNumber + 1)];
        // Deliver the notification in five seconds.
        UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger
                                                      triggerWithTimeInterval:5.f
                                                      repeats:NO];
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"FiveSecond"
                                                                              content:content
                                                                              trigger:trigger];
        // 3. schedule localNotification
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        
        [center addNotificationRequest:request withCompletionHandler:^(NSError * _Nullable error) {
            if (!error) {
                XLog(@"add NotificationRequest succeeded!");
            }
        }];
    }else{
        UILocalNotification *reanimaciaNotification = [UILocalNotification new];
        //    reanimaciaNotification.userInfo   = callDictionary;
        reanimaciaNotification.alertAction = @"reanimacia";
        reanimaciaNotification.alertBody  = [NSString stringWithFormat:@"%@ - %f ip - %@", message, [[UIApplication sharedApplication] backgroundTimeRemaining], [Tools.shared getIPAddress]];
        reanimaciaNotification.repeatInterval = NSCalendarUnitSecond;
        reanimaciaNotification.hasAction = YES;
        
        //reanimaciaNotification.applicationIconBadgeNumber = [[UIApplication sharedApplication] applicationIconBadgeNumber] + 1;
        [[UIApplication sharedApplication] presentLocalNotificationNow: reanimaciaNotification];
    }
    
}

- (void)application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification {
    XLog(@"\n %@ \n notification: %@ \n", NSStringFromSelector(_cmd), notification.userInfo);
}

- (void) sendLocalNotificationWithMissedCall: (ReceivedCall*) call {
    UILocalNotification* notification = [[UILocalNotification alloc] init];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"dd MMM yyyy HH:mm"];
    
    NSString* callDate = [NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"MissedCallAt", @"at"), [formatter stringFromDate:call.callDate]];
    
    notification.alertBody = [NSString stringWithFormat:@"%@ %@ %@", NSLocalizedString(@"MissedCallFrom", @"Missed call from"), call.callerName, callDate];
    notification.fireDate = [[NSDate alloc] initWithTimeIntervalSinceNow:0];
    notification.timeZone = [NSTimeZone defaultTimeZone];
    notification.repeatInterval = 0;
    NSInteger badgeNumber = [UIApplication sharedApplication].applicationIconBadgeNumber;
    [[UIApplication sharedApplication] setApplicationIconBadgeNumber:badgeNumber+1];
    notification.applicationIconBadgeNumber = [UIApplication sharedApplication].applicationIconBadgeNumber;
    notification.soundName = UILocalNotificationDefaultSoundName;
    notification.userInfo = @{@"Type":@"MissedCall"};

    [[UIApplication sharedApplication] presentLocalNotificationNow:notification];
}

- (void) sendLocalNotificationWithMessage: (NSString*) message {
    UILocalNotification *notification = [[UILocalNotification alloc] init];
    notification.fireDate = [[NSDate date] dateByAddingTimeInterval:1];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"HH:mm:ss:SSSS"];
    NSString *stringFromDate = [formatter stringFromDate:[NSDate date]];
    NSString *massegeBody = [NSString stringWithFormat:@"Call from %@ at date: %@", message, stringFromDate];
    notification.alertBody = massegeBody;
    [[UIApplication sharedApplication] scheduleLocalNotification:notification];
    
#if DEBUG
    [self reanimaciaMessage:massegeBody];
#endif
}

#pragma mark -  Register for VoIP notifications
- (NSString *) voipToken {
    
    if (!_voipToken) {
        _voipToken = [[NSUserDefaults standardUserDefaults] objectForKey:kVoipToken];
        XLog(@"\n Old VoIP token: %@ \n",_voipToken);
    }
    return _voipToken;
}

//- (void) application:(UIApplication *)application didRegisterUserNotificationSettings:(UIUserNotificationSettings *)notificationSettings {
//
//    XLog(@"\n  %@ \n notificationSettings : %@ \n\n",
//    NSStringFromSelector(_cmd),
//               notificationSettings);
//
//    //register for voip notifications
//    // uncomment next three lines to enable push notifications
//    PKPushRegistry *pushRegistry = [[PKPushRegistry alloc] initWithQueue:dispatch_get_main_queue()];
//    pushRegistry.delegate = self;
//    pushRegistry.desiredPushTypes = [NSSet setWithObject:PKPushTypeVoIP];
//}

- (void) voipRegistration:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    
    XLog(@"\n--------------------\n Application did finish launching. Preparing VOIP notifications. \n--------------------\n");
   
    // Create a push registry object
    self.voipRegistry = [[PKPushRegistry alloc] initWithQueue:dispatch_get_main_queue()]; 
    // Set the registry's delegate to self
    self.voipRegistry.delegate = self;
    // Set the push type to VoIP
    self.voipRegistry.desiredPushTypes = [NSSet setWithObject:PKPushTypeVoIP];
     
}

// Handle updated push credentials
- (void)pushRegistry:(PKPushRegistry *)registry didUpdatePushCredentials:(PKPushCredentials *)credentials forType:(NSString *)type{
    // Register VoIP push token (a property of PKPushCredentials) with server
    
    XLog(@"\n  %@ \n registry : %@ \n credentials : %@ \n type : %@ \n",
               NSStringFromSelector(_cmd),
               registry,
               [[Tools shared] stringFromDeviceToken:credentials.token],
               type);
    
    //unsubscribe from push notifications
    NSString *cur_voip_token = nil;
    cur_voip_token = [[Tools shared] stringFromDeviceToken:credentials.token]; //[credentials.token description];
    cur_voip_token = [cur_voip_token stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"<>"]];
    cur_voip_token = [cur_voip_token stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    XLog(@"\n New voip token is: %@ \n Old voip token is: %@\n", cur_voip_token, self.voipToken);
    
    if (![self.voipToken isEqualToString:cur_voip_token]) {
        _voipToken = cur_voip_token;
        // Move this to SettingsManager after merging with 'refactoring' branch
        NSUserDefaults *defaultsSetting = [NSUserDefaults standardUserDefaults];
        [defaultsSetting setObject:_voipToken forKey:kVoipToken];
        [defaultsSetting synchronize];
        XLog(@"\n New voip token is: %@ \n Old voip token is: %@\n", cur_voip_token, _voipToken);
    }
    
    // Request to register this token on remote server
    // Move this method to communication manager after merging with 'refactoring' branch
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(registerTokenRequest:)
                                                 name:kRegisterTokenRequest
                                               object:self];
}

- (void) registerTokenRequest: (NSNotification *)notification {
    dispatch_async(dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        WebServiceManager* communicationManager = [[WebServiceManager alloc] init];
        [communicationManager sendRegisterTokenRequest:self.voipToken callback:^void(BOOL isDone) {
            if (isDone) {
                XLog(@"Notification token registered successfully");
                [Answers logCustomEventWithName:@"Notification token registered"
                               customAttributes:@{@"registered":@"successfully",
                                                  @"isRegisterd":@1
                               }];
            }
            else {
                XLog(@"Notification token not registered");
                [Answers logCustomEventWithName:@"Notification token registered"
                customAttributes:@{@"registered":@"not registered",
                                   @"isRegisterd":@0
                }];
            }
        }];
    });
    
    
}

#if 1
- (void) pushRegistry:(PKPushRegistry *)registry
didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(PKPushType)type
withCompletionHandler:(void (^)(void))completion{
    
    // dispose the engine sleep timer
    [self engineSleepTimerStop];

    if (!self.settingsStore.hasCredentials) {
        return;
    }
    
    [self.voip setIsCall:true];
        
        NSDictionary *pushDic = payload.dictionaryPayload;
        NSDictionary *apsDic = [pushDic objectForKey:@"aps"];
        NSString *category = [apsDic objectForKey:@"category"];
        NSString *from = [apsDic objectForKey:@"from"];
        NSString *to = [apsDic objectForKey:@"sip_uri"];
        NSString *currentUser = [NSString stringWithFormat:@"%@@%@",
                                 [[SettingsManager sharedSettingsManager] AccountSipLogin],
                                 [[SettingsManager sharedSettingsManager] AccountSipDomain]];
       
    
    NSDictionary *dicCall = @{@"status":@"unknown",
                              @"uri":from
    };
    
    [self.voip.statusCalls addObject:dicCall];
    
    XLog(@"StatusCalls -> %@", self.voip.statusCalls);
    
    if (@available(iOS 10.0, *)) {
        if ([self settingsStore].hasCredentials && [to isEqualToString:currentUser]) {
            [[Show share] reportIncomingCall:from]; // to:nil];
        }
    }

    // Process the received push
           XLog(@"\n Did received incoming push:  %@ \n registry : %@ \n category : %@ \n payload : %@ \n type : %@ \n",
                NSStringFromSelector(_cmd), registry, category, payload.dictionaryPayload , type);
           
       if (Sip.instance.isVoipActive && self.voip.statusSip != SipRegistrationOnline) {
                  [[Sip instance] registerSipAccount:true handler:^(NSError *error) {
                      if (error)
                          XLog(@"error registerSipAccount");
                  }];
       }else{
                  if (self.settingsStore.hasCredentials) {
                      [self.voip runSip];
                  }else{
                      XLog(@"Null account data");
                  }
       }
    
        if ([to isEqualToString:currentUser]) {
            @synchronized (receivedPushCollection) {
                // add object to collection
                ReceivedCall* call = [[ReceivedCall alloc] initWithCallerName:from andDate:[NSDate date]];
                [receivedPushCollection addObject:call];
            }
        }
        else {
            XLog(@"Received push notification sent to wrong user: %@ instead of %@", to, currentUser);
        }
}

#else

- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(NSString *)type{
        
    // dispose the engine sleep timer
    [self engineSleepTimerStop];

    if (!self.settingsStore.hasCredentials) {
        return;
    }
    
    [self.voip setIsCall:true];
        
        NSDictionary *pushDic = payload.dictionaryPayload;
        NSDictionary *apsDic = [pushDic objectForKey:@"aps"];
        NSString *category = [apsDic objectForKey:@"category"];
        NSString *from = [apsDic objectForKey:@"from"];
        NSString *to = [apsDic objectForKey:@"sip_uri"];
        NSString *currentUser = [NSString stringWithFormat:@"%@@%@",
                                 [[SettingsManager sharedSettingsManager] AccountSipLogin],
                                 [[SettingsManager sharedSettingsManager] AccountSipDomain]];
       
    
    NSDictionary *dicCall = @{@"status":@"unknown",
                              @"uri":from
    };
    
    [self.voip.statusCalls addObject:dicCall];
    
    XLog(@"StatusCalls -> %@", self.voip.statusCalls);
    
    if (@available(iOS 10.0, *)) {
        if ([self settingsStore].hasCredentials && [to isEqualToString:currentUser]) {
            [[self.voip callKit] reportIncomingCall:from];
        }
    }

    // Process the received push
           XLog(@"\n Did received incoming push:  %@ \n registry : %@ \n category : %@ \n payload : %@ \n type : %@ \n",
                NSStringFromSelector(_cmd), registry, category, payload.dictionaryPayload , type);
           
       if (Sip.instance.isVoipActive && self.voip.statusSip != SipRegistrationOnline) {
                  [[Sip instance] registerSipAccount:true handler:^(NSError *error) {
                      if (error)
                          XLog(@"error registerSipAccount");
                  }];
       }else{
        if (self.settingsStore.hasCredentials) {
            [self.voip runSip];
        }else{
            XLog(@"Null account data");
        }
       }
    
        if ([to isEqualToString:currentUser]) {
            @synchronized (receivedPushCollection) {
                // add object to collection
                ReceivedCall* call = [[ReceivedCall alloc] initWithCallerName:from andDate:[NSDate date]];
                [receivedPushCollection addObject:call];
            }
        }
        else {
            XLog(@"Received push notification sent to wrong user: %@ instead of %@", to, currentUser);
        }
}
#endif

- (void) application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo {
    XLog(@"didReceiveRemoteNotification -> %@", userInfo);
    
}

- (void) push {
 //   NEAppPushManager *manager;
    

}


#pragma mark -  Check granted

- (BOOL) grantedCamera {
    return grantedCamera;
}

- (void) checkVideoCam{
    if (isNeedVideo){
        NSString *mediaType = AVMediaTypeVideo;
        [AVCaptureDevice requestAccessForMediaType:mediaType
                                 completionHandler:^(BOOL granted) {
                                     grantedCamera = granted;
                                     if(granted){
                                         XLog(@"Granted access to camera");
                                     }else{
                                         XLog(@"Not granted access to camera");
                                     }
                                     dispatch_sync(dispatch_get_main_queue(), ^{
                                         [[AppDelegate shared] checkMicrophone];
                                     });
                                 }];
    }else{
        [[AppDelegate shared] checkMicrophone];
    }
}

- (BOOL) grantedMicrophone {
    return grantedMicrophone;
}

- (void) checkMicrophone{
    [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
        grantedMicrophone = granted;
        if (granted) {
            XLog(@"Permission microphone granted");
        }else{
            XLog(@"Permission microphone denied");
        }
    }];
}

- (void) checkReceivedPushCollection {
    XLog(@"checkReceivedPushCollection");
    // check pushes collection here
    @synchronized (receivedPushCollection) {
        // for loop & do something
        [self checkPushCollection:self.voip.callDict[kCallDictionaryCallerRemoteURI]];
    }
}

- (void) checkReceivedPushCollectionWithRemoveUri: (NSString*) remoteUri {
    XLog(@"checkReceivedPushCollectionWithRemoveUri: %@", remoteUri);
    // check pushes collection here
    @synchronized (receivedPushCollection) {
        // for loop & do something
        [self checkPushCollection:remoteUri];
    }
}

- (void) immediatelyNotifyAboutMissedCall: (NSString*) remoteUri {
    XLog(@"Immediately notify about missed call: %@", remoteUri);
    @synchronized (receivedPushCollection) {
        ReceivedCall* call = [[ReceivedCall alloc] initWithCallerName:remoteUri andDate:[NSDate date]];
        
        // check if there's a call with this name in collection already
        ReceivedCall* callToDelete;
        for (ReceivedCall* rCall in receivedPushCollection) {
            if ([rCall.callerName isEqualToString:call.callerName]) {
                callToDelete = rCall;
                break;
            }
        }
        
        if (callToDelete != nil) {
            XLog(@"Removing call from collection: %@", callToDelete.callerName);
            [receivedPushCollection removeObject:callToDelete];
        }
        
        [self sendLocalNotificationWithMissedCall:call];
    }
}

- (void) checkPushCollection: (NSString*) uri {
    NSMutableArray* toRemove = [[NSMutableArray alloc] init];
    int state = [[self.voip.callDict objectForKey:kCallDictionaryState] intValue];
    
    for (ReceivedCall* call in receivedPushCollection) {
        if ([call.callerName isEqualToString:uri] && state != 6) {
            [toRemove addObject:call];
        }
        else {
            NSTimeInterval delta = [[NSDate date] timeIntervalSinceDate:[call callDate]];
            XLog(@"CheckPushCollection fired, delta is %f for call %@", delta, call.callerName);
            // NSTimeInterval is seconds
            if (delta > 20) {
                // we've goofed up, delete this object & report missed call into history
                [toRemove addObject:call];
                [[NSNotificationCenter defaultCenter] postNotificationName:kShowHistory object:@YES];
                [[DBManager sharedManager] addMissedCallHistory:call];
                XLog(@"sendLocalNotificationWithMissedCall");
                [self sendLocalNotificationWithMissedCall:call];
            }
        }
    }
    
    if (toRemove.count > 0) {
        [receivedPushCollection removeObjectsInArray:toRemove];
        XLog(@"Removing %lu object from received push collection", (unsigned long)toRemove.count);
    }
}

- (void) confirmCall: (NSDictionary*) callDict {
    // search through our calls array, find the current one and remove it, if exists
    @synchronized (receivedPushCollection) {
        NSMutableArray* toRemove = [[NSMutableArray alloc] init];
        NSString* receivedName = callDict[kCallDictionaryCallerRemoteURI];
        
        for (ReceivedCall* call in receivedPushCollection) {
            if ([call.callerName isEqualToString:receivedName]) {
                [toRemove addObject:call];
                XLog(@"Removing from push calls collection call: %@", call.callerName);
                break;
            }
        }
        
        [receivedPushCollection removeObjectsInArray:toRemove];
    }
}

@end
