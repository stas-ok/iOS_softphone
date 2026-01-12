//
//  Show.m
//  Svetaphone-ios
//
//  Created by Stas Okunskiy on 10.04.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import "Show.h"
#import "AnimationOperation.h"
#import "LaunchVC.h"
#import "MZFormSheetController.h"
#import "TabBarController.h"
#import "AppDelegate.h"
#import "LaunchVC.h"
#import "MZFormSheetController.h"
#import "AnimationOperation.h"
#import "Parsed.h"
#import "Constants.h"

@interface Show() <CXProviderDelegate>{
    NSUUID *uuid;
    NSInteger callID;
    UIViewController *showController;
    dispatch_semaphore_t animationSem;
    NSOperationQueue * opresentationQueueStage;
    UILocalNotification * localNotification;
}

@property (nonatomic, copy) ActionBlock connectAction;
@property (nonatomic, strong) NSMutableDictionary *account;
@property (nonatomic) dispatch_semaphore_t animationSemaphore;
@property (nonatomic, strong) NSOperationQueue * presentationQueue;

@property (nonatomic, strong) CXProviderConfiguration *configuration;
@property (nonatomic, strong) NSDictionary *callDictionary;
@property (nonatomic, copy) CallKitActionNotificationBlock actionNotificationBlock;
@property (nonatomic, strong) AVAudioPlayer *audioPlayer;
@property (nonatomic)NSTimer* endCallTimer;

@end

#pragma mark - CallKit
@implementation CXTransaction (ADPrivateAdditions)

+ (CXTransaction *)transactionWithActions:(NSArray <CXAction *> *)actions {
CXTransaction *transcation = [[CXTransaction alloc] init];
for (CXAction *action in actions) {
    [transcation addAction:action];
    
        }
return transcation;

    }
 @end

@implementation Show


+ (Show *) share {
    static dispatch_once_t p = 0;
    __strong static id _sharedObject = nil;
    dispatch_once(&p, ^{
        _sharedObject = [[self alloc] init];
    });
    return _sharedObject;
}

- (id) init {
    self = [super init];
    if (self) {

        opresentationQueueStage = [[NSOperationQueue alloc] init];
        [opresentationQueueStage setMaxConcurrentOperationCount:1];
        animationSem = dispatch_semaphore_create(1);
        
        self.presentationQueue = [NSOperationQueue new];
        self.animationSemaphore = dispatch_semaphore_create(1);
        
         self.youCanMakeCall = YES;
    }
    return self;
}

- (nonnull NSDictionary *)callDictory {
    return self.callDict;
}

- (nonnull NSString *)displayName {
    NSString *uri = AppDelegate.shared.voip.callDict[kCallDictionaryCallerRemoteURI];
    if (uri.length) {
        Vcard *v = [DBManager.sharedManager vcardForUri:uri];
        if (v) {
            return v.fullName;
        }
    }
    NSString *callerName = self.callDict[kCallerName];
    if (callerName.length)
        return callerName;
    
    NSString *callerNumber = self.callDict[kCallerNumber];
    return callerNumber;
}

- (nonnull NSString *)phoneNumber {
    NSString *callerNumber = self.callDict[kCallerNumber];
    return  callerNumber;
}

- (UIStoryboard *) storyboard {
    return [UIStoryboard storyboardWithName:@"Main" bundle:nil];
//AppDelegate.shared.window.rootViewController.storyboard;
}

- (NSMutableDictionary *) account{
    if (!_account) {
        _account = [[NSMutableDictionary alloc] init];
    }
    return _account;
}


//WelcomeVC
- (void) goToWelcomeView {
    WelcomePageViewController *welcomeVC = [self.storyboard instantiateViewControllerWithIdentifier:@"WelcomePageViewController"];
//    [AppDelegate.shared.window setRootViewController:welcomeVC];
//    [AppDelegate.shared.window makeKeyAndVisible];
    [[UIApplication sharedApplication].keyWindow setRootViewController:welcomeVC];
}

- (void) goToSoftphone {
    TabBarController *tabVC = [self.storyboard instantiateViewControllerWithIdentifier:@"tabVC"];
//    [AppDelegate.shared.window setRootViewController:tabVC];
//    [AppDelegate.shared.window makeKeyAndVisible];
    [[UIApplication sharedApplication].keyWindow setRootViewController:tabVC];

    
    if ([UIApplication sharedApplication].applicationIconBadgeNumber > 0) {
        tabVC.selectedViewController=[tabVC.viewControllers objectAtIndex:2];
    }
}

- (void) goToLoginView {
    
    
    
#if 1
    // move 4 to constants later
    if ([SettingsManager sharedSettingsManager].WelcomeScreenIndex == 4) {
        if (SettingsManager.sharedSettingsManager.hasCredentials) {
            [self goToSoftphone];
        }
        else {
            UINavigationController* loginNavigationVC = [self.storyboard instantiateViewControllerWithIdentifier:@"loginNavigation"];
                [[UIApplication sharedApplication].keyWindow setRootViewController:loginNavigationVC];

        }
    }
    // go to welcome screen
    else {
        [self goToWelcomeView];
    }
#else
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    if ([def boolForKey:@"isShowStartScreen"]) {
        if (SettingsManager.sharedSettingsManager.hasCredentials) {
            [self goToSoftphone];
        }
        else {
            UINavigationController* loginNavigationVC = [self.storyboard instantiateViewControllerWithIdentifier:@"loginNavigation"];
                [[UIApplication sharedApplication].keyWindow setRootViewController:loginNavigationVC];

        }
    }else{
        [self goToWelcomeView];
    }
    
#endif
    
}

- (void) onIASKAppSettingChanged: (NSNotification *) notification{
    NSString *object = notification.object;
    NSDictionary *dic =notification.userInfo;
    DDLogDebug(@"onIASKAppSettingChanged | %@ | %@",object,dic[object]);
    
    self.account[object] = dic[object];
    self.account[kAccountSipPort] = self.account[kAccountSipPort]?self.account[kAccountSipPort] : @5060;
    self.account[kAccountSipTransport] = self.account[kAccountSipTransport]?self.account[kAccountSipTransport] : @"UDP";
    self.account[kAccountSipExpiry] = self.account[kAccountSipExpiry]?self.account[kAccountSipExpiry] : @600;

}

static BOOL isAddObserver = NO;
- (BOOL) isOnAddObserver {
    return isAddObserver;
}

- (void) hideAccountEditView{
    AnimationOperation * hideOperation = [[AnimationOperation alloc] initWithSemaphore:animationSem];
    hideOperation.name = @"hideAccountEditView";
    __weak AnimationOperation * op = hideOperation;
    hideOperation.animationBlock = ^{
        AppDelegate * appDelegate = (AppDelegate *) [[UIApplication sharedApplication] delegate];
        __weak UIViewController * rootViewController = appDelegate.window.rootViewController;
        if( [rootViewController isKindOfClass:[UINavigationController class] ] &&
           rootViewController.presentedViewController )
        {
            // !!! Check this part
            isAddObserver = NO;

            [rootViewController dismissViewControllerAnimated:isActive completion:^{
                [op onAnimationComplete];
            }];
        }
        else
            [op onAnimationComplete];
    };
    [opresentationQueueStage addOperations:@[hideOperation] waitUntilFinished:NO];
}

/** RootController **/
- (void) showRootController {
//    [self goToSoftphone];
    [self goToLoginView];
}

#pragma mark - Alert
- (void) showAlert:(NSString *)message{
    [self showAlert:message withTitle:NSLocalizedString(@"Warning", @"Warning") buttons:@[@"Ok"]];
}

- (void) showAlert:(NSString *)message withTitle:(NSString *)title buttons:(NSArray *)buttons {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    for (int i = 0; i < buttons.count; i++) {
        UIAlertAction* defaultAction = [UIAlertAction actionWithTitle:[buttons objectAtIndex:i] style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * action) {
                                                                  DDLogInfo(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",alert.actions ,alert.keyCommands);
                                                                  
                                                              }];
        
        [alert addAction:defaultAction];
    }
    
    UIViewController *vc = AppDelegate.shared.window.rootViewController;
    [vc presentViewController:alert animated:YES completion:^{
        DDLogInfo(@"\n\n Completion show alert \n\n");
    }];
    
}


#pragma - mark Status
// This method isn't called
- (void) showStatusChangeSheet:(UIViewController *) parentController {
    AnimationOperation * showOperation = [[AnimationOperation alloc] initWithSemaphore:self.animationSemaphore];
    showOperation.name = @"showStatusChangeSheet";
    
    UIViewController *vc = [parentController.storyboard instantiateViewControllerWithIdentifier:@"StatusVC"];
    
    __weak AnimationOperation * op = showOperation;
    showOperation.animationBlock = ^{
        MZFormSheetController *formSheet = [[MZFormSheetController alloc] initWithViewController:vc];
        CGFloat portraitTopInset = [[UIScreen mainScreen] bounds].size.height * (150./568.);
        formSheet.transitionStyle = MZFormSheetTransitionStyleSlideFromTop;
        formSheet.shadowRadius = 5.0;
        formSheet.shadowOpacity = 0.1;
        formSheet.transitionStyle = MZFormSheetTransitionStyleBounce;
        formSheet.shouldDismissOnBackgroundViewTap = YES;
        formSheet.view.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.2f];
        
        AnimationOperation * hideOperation = [[AnimationOperation alloc] initWithSemaphore:self.animationSemaphore];
        hideOperation.name = @"hideStatusChangeSheet";
        __weak AnimationOperation * hide_op = hideOperation;
        formSheet.willDismissCompletionHandler = ^(UIViewController *presentedFSViewController)
        {
            [self.presentationQueue addOperations:@[hideOperation] waitUntilFinished:NO];
        };
        formSheet.didDismissCompletionHandler =  ^(UIViewController *presentedFSViewController)
        {
            [hide_op onAnimationComplete];
        };
        
        formSheet.shouldCenterVerticallyWhenKeyboardAppears = YES;
        formSheet.presentedFormSheetSize = CGSizeMake(190,122);
        formSheet.portraitTopInset = portraitTopInset;
        [parentController presentFormSheetController:formSheet
                                            animated:YES
                                   completionHandler:^(MZFormSheetController *formSheetController){
                                       [op onAnimationComplete];
                                   }];
    };
    [self.presentationQueue addOperations:@[showOperation] waitUntilFinished:NO];
    
}

- (void) dismissActiveFormSheetWithClass:(Class)class animated:(BOOL)animated
{
    //[self.presentationQueue cancelAllOperations];
    AnimationOperation * hideOperation = [[AnimationOperation alloc] initWithSemaphore:self.animationSemaphore];
    hideOperation.name = @"dismissActiveFormSheetAnimated";
    __weak AnimationOperation * op = hideOperation;
    hideOperation.animationBlock = ^{
        NSArray * formSheets = [MZFormSheetController formSheetControllersStack];
        BOOL isLocated = NO;
        for( MZFormSheetController * mz in formSheets)
        {
            if( [mz.presentedFSViewController isKindOfClass:class])
            {
                isLocated = YES;
                [mz dismissAnimated:animated
                  completionHandler:^(UIViewController *presentedFSViewController)
                 {
                     [op onAnimationComplete];
                 }];
                break;
            }
        }
        if( isLocated == NO)
            [op onAnimationComplete];
    };
    [self.presentationQueue addOperations:@[hideOperation] waitUntilFinished:NO];
}

- (void) incomingCall:(NSDictionary *)dic { // }:(NSUUID *)uuid{
    self.callDict = dic;
    if (@available(iOS 10.0, *)) {
        uuid = [[Show share] reportIncomingCallWithContact:self completion:^(NSError * error) {
               if (error) {DDLogDebug(@"error callKit %@", error.debugDescription);}
           }];
    }
   
}

- (void) choseStateWithEvent:(int)event CallDictionary:(NSDictionary *)callDictionary{
    
    self.callDict = callDictionary;
    
    switch(event){
        case idle:{
            DDLogDebug(@"Event state is idle");
#if TARGET_IPHONE_SIMULATOR
        
#else

            if (@available(iOS 10.0, *)) {
                // check for SipCallStateDisconnectedfailed & SipCallStateDisconnected
                NSString* uuidString;
                if (uuid) {
                    uuidString = uuid.UUIDString;
                }
                else {
                    uuidString = @"";
                }
                
                NSDictionary* params = @{ @"callUUID":uuidString, @"state":callDictionary[kCallDictionaryDialogState] };
                [[Show share] endCall:params completion:^(NSError * error) {
                    if (error) {
                        DDLogDebug(@"error callKit %@, calls collection contains:", error.debugDescription);
                        for (NSUUID *curUUID in [[Show share] callsUUIDS]) {
                            DDLogDebug(@"%@", [curUUID UUIDString]);
                            
                            // dat epic crutch be here
                            // do not remove
                            if ([error.debugDescription rangeOfString:@"com.apple.CallKit.error.requesttransaction Code=4"].location != NSNotFound) {
                                CXCallEndedReason reason = CXCallEndedReasonRemoteEnded;
                                DDLogDebug(@"Callkit request transaction failed with code 4, trying to manually override call state");
                                [[Show share].provider reportCallWithUUID:curUUID endedAtDate:nil reason:reason];
                            }
                        }
                        
                        // self->uuid = AppDelegate.shared.voip.callKit.uuid;
                        NSUUID *curentUuid = self.callDictory[kCallDictionaryUUID];
                        if (curentUuid) {
                             // dat epic crutch be here
                            // do not remove
                          if ([error.debugDescription rangeOfString:@"com.apple.CallKit.error.requesttransaction Code=4"].location != NSNotFound) {
                                CXCallEndedReason reason = CXCallEndedReasonRemoteEnded;
                                DDLogDebug(@"Callkit request transaction failed with code 4, trying to manually override call state");
                                [[Show share].provider reportCallWithUUID:curentUuid endedAtDate:nil reason:reason];
                            }
                        }
                       
                    }
                    self->uuid = nil;
                }];
            }
#endif
            AnimationOperation * hideInCall = [self hideIncomingCallOperation];
            [opresentationQueueStage addOperations: @[hideInCall] waitUntilFinished:NO];
            
            AnimationOperation * hideAudioCall = [self hideAudioOperation];
            [opresentationQueueStage addOperations: @[hideAudioCall] waitUntilFinished:NO];
            
            AnimationOperation * clear = [self clearCallOperation:callDictionary];
            [opresentationQueueStage addOperations: @[clear] waitUntilFinished:NO];
            
            break;
        }
           
        case incoming:{
            DDLogDebug(@"Event state is incoming");
#if TARGET_IPHONE_SIMULATOR
            if( [[UIApplication sharedApplication] applicationState] == UIApplicationStateBackground ){
                dispatch_async(dispatch_get_main_queue(), ^{
                    [AppDelegate.shared showIncomingNotification:self.callDict];
                    AnimationOperation * incoming = [self showIncomingCallOperation:self.callDict];
                    [self->opresentationQueueStage addOperations: @[incoming] waitUntilFinished:NO];
                });
            }else{
                dispatch_async(dispatch_get_main_queue(), ^{
                    AnimationOperation * incoming = [self showIncomingCallOperation:self.callDict];
                    [self->opresentationQueueStage addOperations: @[incoming] waitUntilFinished:NO];
                });
            }
        
#else
            if (@available(iOS 10.0, *)) {
                [self incomingCall:callDictionary];

//                uuid = [AppDelegate.shared.voip.callKit reportIncomingCallWithContact:self completion:^(NSError * error) {
//                    if (error) {
//                        DDLogDebug(@"error callKit %@", error.debugDescription);
//                    }
//                }];
            }else{
                if( [[UIApplication sharedApplication] applicationState] == UIApplicationStateBackground ){
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [AppDelegate.shared showIncomingNotification:self.callDict];
                        AnimationOperation * incoming = [self showIncomingCallOperation:self.callDict];
                        [self->opresentationQueueStage addOperations: @[incoming] waitUntilFinished:NO];
                    });
                }else{
                    dispatch_async(dispatch_get_main_queue(), ^{
                        AnimationOperation * incoming = [self showIncomingCallOperation:self.callDict];
                        [self->opresentationQueueStage addOperations: @[incoming] waitUntilFinished:NO];
                    });
                }
            }
        
#endif
            break;
    }
        case audio:{
            DDLogDebug(@"Event state is audio");
#if TARGET_IPHONE_SIMULATOR

#else
            if (@available(iOS 10.0, *)) {
                BOOL isIncoming = [[self.callDict objectForKey:kCallDictionaryDirection] isEqualToString:@"incoming"] ? YES :NO;
                if (!uuid && !isIncoming) {
                    uuid = [[Show share] reportOutgoingCallWithContact:self completion:^(NSError * error) {
                        if (error) DDLogDebug(@"error out call : %@", error.localizedDescription);
                    }];
                }
            }
#endif
            /* ensure the capture is stoped when no video call is active */
            dispatch_async(dispatch_get_main_queue(), ^{
                AnimationOperation * hideInCall = [self hideIncomingCallOperation];
                [self->opresentationQueueStage addOperations: @[hideInCall] waitUntilFinished:NO];
                
                AnimationOperation * hide = [self hideVideoOperation];
                [self->opresentationQueueStage addOperations: @[hide] waitUntilFinished:NO];
                
                AnimationOperation * show = [self showAudioOperation:callDictionary];
                [self->opresentationQueueStage addOperations: @[show] waitUntilFinished:NO];
            });
            break;
        }
            
        case video:{
            DDLogDebug(@"Event state is video");
            dispatch_async(dispatch_get_main_queue(), ^{
                AnimationOperation * hideInCall = [self hideIncomingCallOperation];
                [self->opresentationQueueStage addOperations: @[hideInCall] waitUntilFinished:NO];
                
                AnimationOperation * hide = [self hideAudioOperation];
                [self->opresentationQueueStage addOperations: @[hide] waitUntilFinished:NO];
                
                AnimationOperation * show = [self showVideoOperation:callDictionary];
                [self->opresentationQueueStage addOperations: @[ show] waitUntilFinished:NO];
            });
            break;
        }
    }
}

- (void) isMissedCall {
        if ([self.callDict[kCallDictionaryDirection] isEqualToString:@"incoming"]) {
            if([self.callDict[kCallDictionaryDialogState] isEqualToString:@"failed"]){
                if (@available(iOS 10.0, *)) {
                    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
                    [center requestAuthorizationWithOptions:(UNAuthorizationOptionBadge | UNAuthorizationOptionSound | UNAuthorizationOptionAlert)
                                          completionHandler:^(BOOL granted, NSError * _Nullable error) {
                                              if (!error) {
                                                  NSLog(@"request authorization succeeded!");
                                                  [self showMissed];
                                              }
                                          }];
                }else{
                    [self showMissed];
                }
            }
        }
}

- (void) showMissed{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(3 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
                       [[NSNotificationCenter defaultCenter] postNotificationName:kShowHistory object:@NO];
                   });
    
    NSString * contactName = nil;
        Parsed *pasedCall = [[Parsed alloc] init];
    
        if (@available(iOS 10.0, *)) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if ([pasedCall parsedCallDictionary:self.callDict]) {
                    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
                    content.title = [NSString localizedUserNotificationStringForKey:NSLocalizedString(@"Missed call", @"Missed call") arguments:nil];
                    content.body = [NSString localizedUserNotificationStringForKey:[NSString stringWithFormat:@"от %@", pasedCall.displayName] arguments:nil];
                    content.sound = [UNNotificationSound defaultSound];
                    content.userInfo = @{@"type":@"missed"};
                    // 4. update application icon badge number
                    content.badge = [NSNumber numberWithInteger:([UIApplication sharedApplication].applicationIconBadgeNumber + 1)];
                    // Deliver the notification in five seconds.
                    UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger
                                                                  triggerWithTimeInterval:1.0f
                                                                  repeats:NO];
                    UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"Second"
                                                                                          content:content
                                                                                          trigger:trigger];
                    /// 3. schedule localNotification
                    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];

                    [center addNotificationRequest:request withCompletionHandler:^(NSError * _Nullable error) {
                        if (!error) {
                            NSLog(@"add NotificationRequest succeeded!");
                        }
                    }];

                }
            });
        } else {
            if( [[UIApplication sharedApplication] applicationState] == UIApplicationStateBackground ){
                localNotification = [UILocalNotification new];
                if ([pasedCall parsedCallDictionary:self.callDict]) {
                    NSString *uri = pasedCall.uri;
                    NumberType * number = [DBManager.sharedManager numberForUri: uri];
                    if( number)
                        contactName = number.contact.fullName;

                    if(!contactName) contactName = uri;
                    localNotification.userInfo    = @{@"type":@"missed"};
                    localNotification.alertAction = NSLocalizedString(@"Answer the call", @"Anser the call from alert");
                    localNotification.alertBody  = [ NSString stringWithFormat:@"%@: %@",NSLocalizedString(@"Missed call", @"Missed call"), contactName ];
                    localNotification.soundName  = @"messagesent.wav";
                    localNotification.repeatInterval = NSCalendarUnitSecond;
                    localNotification.hasAction = YES;

                    localNotification.applicationIconBadgeNumber = [[UIApplication sharedApplication] applicationIconBadgeNumber] + 1;
                    [[UIApplication sharedApplication] presentLocalNotificationNow: localNotification];
                }
            }
        }
    
}


- (void) checkNeedDismissViewController {
    if ([AppDelegate shared].window.rootViewController.presentedViewController){
        [[AppDelegate shared].window.rootViewController.presentedViewController dismissViewControllerAnimated:NO completion:nil];
    }
}

- (AnimationOperation *) showIncomingCallOperation:(NSDictionary *) call {
    __weak Show *selfw = self;
    
    __weak AppDelegate * weakApp = AppDelegate.shared;
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore:animationSem];
    operation.name = @"showIncomingCallSheet";
    
    self.incomingCallVC = (IncomingCallVC *)
    [self.storyboard instantiateViewControllerWithIdentifier:@"IncomingCallVC"];
     self.incomingCallVC.callDictionary = call;
    __weak AnimationOperation * op = operation;
    operation.animationBlock = ^{
        CGFloat portraitTopInset = [[UIScreen mainScreen] bounds].size.height * (100./568.);
        MZFormSheetController *formSheet = [[MZFormSheetController alloc] initWithViewController:selfw.incomingCallVC];
        formSheet.transitionStyle = MZFormSheetTransitionStyleSlideFromTop;
        formSheet.shadowRadius = 5.0;
        formSheet.shadowOpacity = 0.1;
        formSheet.transitionStyle = MZFormSheetTransitionStyleBounce;
        formSheet.shouldDismissOnBackgroundViewTap = NO;
        formSheet.shouldMoveToTopWhenKeyboardAppears = YES;
        formSheet.presentedFormSheetSize = CGSizeMake(270,200);
        formSheet.portraitTopInset = portraitTopInset;
        formSheet.view.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.2f];
        [weakApp.window.rootViewController presentFormSheetController:formSheet
                                                             animated:YES
                                                    completionHandler:^(MZFormSheetController *formSheetController){
                                                        [op onAnimationComplete];
                                                    }];
    };
    return operation;
}

- (AnimationOperation *) hideIncomingCallOperation {
     __weak Show *selfw = self;
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore:animationSem];
    operation.name = @"dismissActiveFormSheetAnimated";
    __weak AnimationOperation * op = operation;
    operation.animationBlock = ^{
        if (selfw.incomingCallVC) {
            [selfw.incomingCallVC dismissFormSheetControllerAnimated:YES completionHandler:^(UIViewController *presentedFSViewController)
             {
                 self->_incomingCallVC = nil;
                 [op onAnimationComplete];
             }];
        }else{
            [op onAnimationComplete];
        }
    };
    return operation;
}

// static BOOL isPlayConnect = NO;
- (AnimationOperation *) showAudioOperation:(NSDictionary *)callDic {
    
    __weak Show *selfw = self;
    selfw.youCanMakeCall = NO;
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore: animationSem];
    operation.name = @"ShowAudioViewController";
    __weak AnimationOperation * op = operation;
    
    operation.animationBlock = ^{
        
        if(!selfw.audioCallVC){
            DDLogDebug(@"call managment animation start");
            
            
            selfw.audioCallVC = (AudioCallVC *)
            [selfw.storyboard instantiateViewControllerWithIdentifier:@"AudioCallVC"];
            self.audioCallVC.callDictionary = callDic;
            CGRect viewBounds = selfw.audioCallVC.view.bounds;
            
            MZFormSheetController *formSheet = [[MZFormSheetController alloc] initWithViewController:self.audioCallVC];
            formSheet.transitionStyle = MZFormSheetTransitionStyleSlideFromTop;
            formSheet.shadowRadius = 5.0;
            formSheet.shadowOpacity = 0.1;
            formSheet.transitionStyle = MZFormSheetTransitionStyleBounce;
            formSheet.shouldDismissOnBackgroundViewTap = NO;
            formSheet.shouldMoveToTopWhenKeyboardAppears = YES;
            formSheet.presentedFormSheetSize = viewBounds.size;
            formSheet.portraitTopInset = 0;
            formSheet.view.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.2f];
            [[AppDelegate shared].window.rootViewController presentFormSheetController:formSheet
                                                                              animated:isActive
                                                                     completionHandler:^(MZFormSheetController *formSheetController){
                                                                         [op onAnimationComplete];
                                                                         
                                                                         DDLogDebug(@"call managment animation complete");
                                                                     }];
        }else{
            [op onAnimationComplete];
        }
    };
    return operation;
}

- (AnimationOperation *) showVideoOperation:(NSDictionary *)callDic {
    __weak Show *selfw = self;
    __weak AppDelegate * weakApp = [AppDelegate shared];
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore:animationSem];
    operation.name = @"ShowVideoViewController";
    __weak AnimationOperation * op = operation;
    
    selfw.youCanMakeCall = NO;
    operation.animationBlock = ^{
        
        if(!self.videoCallVC){
            self.videoCallVC = [self.storyboard instantiateViewControllerWithIdentifier:@"VideoCallVC"];
            DDLogInfo(@"\n\r to VideoCallViewController \n %@ \n\r", callDic);
            
            [VideoCallVC attemptRotationToDeviceOrientation]; /* Add this line */
            self.videoCallVC.isVideoPresented = false;
            self.videoCallVC.callDictionary = callDic;

#if 0
            [weakApp.window.rootViewController presentViewController:selfw.videoCallVC
                                                            animated:isActive
                                                          completion:^{
                                                              [op onAnimationComplete];
                                                          }];
#else
            
           
            CGSize size = [[UIScreen mainScreen] bounds].size;
            enum modelDevice device = [[Tools shared] isiPhone];
            if (device == iPhoneX | device == iPhoneX_1) {
                size.height = size.height - 35;
            }
            
            MZFormSheetController *formSheet = [[MZFormSheetController alloc] initWithViewController:self.videoCallVC];
            formSheet.transitionStyle = MZFormSheetTransitionStyleSlideFromBottom;
            formSheet.shadowRadius = 0.0f;
            formSheet.shadowOpacity = 0.1f;
            formSheet.shouldDismissOnBackgroundViewTap = NO;
            formSheet.shouldMoveToTopWhenKeyboardAppears = YES;
            formSheet.presentedFormSheetSize = size;
            formSheet.portraitTopInset = - 20; //- 45;
            [weakApp.window.rootViewController presentFormSheetController:formSheet
                                                                 animated:isActive
            completionHandler:^(MZFormSheetController *formSheetController){
                [op onAnimationComplete];
                
                DDLogDebug(@"call managment animation complete");
            }];
           
#endif
        }else [op onAnimationComplete];
    };
    return operation;
}




static BOOL isDidClik;
- (AnimationOperation *) hideAudioOperation {
     __weak Show *selfw = self;
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore:animationSem];
    operation.name = @"dismissActiveFormSheetAnimated";
    __weak AnimationOperation * op = operation;
    operation.animationBlock = ^{
        if (selfw.audioCallVC) {
            isDidClik = selfw.audioCallVC.videoCallBtn.selected;
            [selfw.audioCallVC dismissFormSheetControllerAnimated:YES
                                           completionHandler:^(UIViewController *presentedFSViewController){
                                               selfw.audioCallVC = nil;
                                               [op onAnimationComplete];
                                           }];
        }else{
            selfw.audioCallVC = nil;
            [op onAnimationComplete];
        }
    
    };
    return operation;
}


- (AnimationOperation *) hideVideoOperation {
    
   // __weak Show *selfw = self;
   // __weak AppDelegate * weakApp = [AppDelegate shared];
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore: animationSem];
    __weak AnimationOperation * op = operation;
    operation.name = @"HideVideoViewController";
    operation.animationBlock = ^{
        
        if(self.videoCallVC){
#if 0
            
            [weakApp.window.rootViewController dismissViewControllerAnimated:isActive
                                                                  completion:^{
                                                                     self.videoCallVC = nil;
                                                                      [op onAnimationComplete];
                                                                  }];
#else
    [self.videoCallVC dismissFormSheetControllerAnimated:isActive
                                       completionHandler:^(UIViewController *presentedFSViewController){
        self.videoCallVC = nil;
        [op onAnimationComplete];
    }];
#endif
        } else {
            self.videoCallVC = nil;
            [op onAnimationComplete];
        }
    };
    
    return operation;
}

- (AVAudioPlayer *) soundPlayer:(NSString *)name {
    AVAudioPlayer *_disconnectedSoundPlayer;
    if (!_disconnectedSoundPlayer) {
       
        NSURL *disconnectedSound = [[NSBundle mainBundle] URLForResource:name withExtension:@"wav"];
        NSAssert(disconnectedSound, @"No sound available");
        NSError *error;
        _disconnectedSoundPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:disconnectedSound error:&error];
        _disconnectedSoundPlayer.volume = 0.5f;
        [_disconnectedSoundPlayer prepareToPlay];
    }
    return _disconnectedSoundPlayer;
}

- (AnimationOperation *) clearCallOperation:(NSDictionary *)dic {
    __weak Show *selfw= self;
    DDLogDebug(@"\n Clear call operation \n");
    
    if (dic) {
       // Add info about call to database
       [[DBManager sharedManager] addCallHistoryDictionary:dic];
    }
    else {
        DDLogDebug(@"\n Clear call operation dictionray is nil \n");
    }

    [self performSelector:@selector(isMissedCall) withObject:nil afterDelay:1];

   // __weak AppDelegate * weakApp = (AppDelegate *)[[UIApplication sharedApplication] delegate]; //[AppDelegate shared];
    AnimationOperation * operation = [[AnimationOperation alloc] initWithSemaphore:animationSem];
    operation.name = @"HideCallManagementOperation";
    __weak AnimationOperation * op = operation;
    operation.animationBlock = ^{
       
#if 0
        /* hide audio call view */
        if(selfw.audioCallVC != nil || selfw.videoCallVC != nil || selfw.incomingCallVC != nil){

            
            [weakApp.window.rootViewController dismissViewControllerAnimated:isActive /* NO */ completion:^{
                isPlayConnect = NO;
                selfw.audioCallVC = nil;
                selfw.videoCallVC = nil;
                selfw.incomingCallVC = nil;
                
                selfw.youCanMakeCall = YES;
                /* we were in background when the call was terminated. we should shutdown the engine but allow Notification observers to proceed.
                 the is why we terminate it asynchronously */
                if(isBackground){
                    [[AppDelegate shared] enterBackground];
                }else{

                }
                [op onAnimationComplete];
            }];
#else
            
        if (selfw.incomingCallVC != nil){
            [selfw.incomingCallVC dismissFormSheetControllerAnimated:isActive completionHandler:^(UIViewController *presentedFSViewController){
                            self->_incomingCallVC = nil;
                            [op onAnimationComplete];
                        }];
        } else if (selfw.audioCallVC != nil){
            [selfw.audioCallVC dismissFormSheetControllerAnimated:isActive completionHandler:^(UIViewController *presentedFSViewController){
                self.audioCallVC = nil;
                [op onAnimationComplete];
            }];
        } else if (selfw.videoCallVC != nil){
            [selfw.videoCallVC dismissFormSheetControllerAnimated:isActive completionHandler:^(UIViewController *presentedFSViewController){
                self.videoCallVC = nil;
                [op onAnimationComplete];
            }];
#endif
        } else{
            selfw.youCanMakeCall = YES;
            selfw.audioCallVC = nil;
            selfw.videoCallVC = nil;
            selfw.incomingCallVC = nil;
            
            [op onAnimationComplete];
        }
        
        if(isBackground){
            [[AppDelegate shared] enterBackground];
        }
    };
    isDidClik = false;
    return operation;
}


#pragma - mark Status
- (void) showStatusChange{
    // we no longer use status change
//    [self showStatusChangeSheet:AppDelegate.shared.window.rootViewController];
}

// @end


#pragma mark - CallKit


//API_AVAILABLE(ios(10.0))
//@interface CallKitManager() <CXProviderDelegate> {
//
//    NSInteger callID;
//}

//#if (is_iOS_10)


//@end

//@implementation CallKitManager

#pragma mark - CallKit Manager

//+ (CallKitManager *) sharedInstance{
//    // NSLog(@"\n\n\n CallKitManager  %@  \n\n\n  ", NSStringFromSelector(_cmd));
//
//    __strong static id shared = nil;
//    static dispatch_once_t p = 0;
//    dispatch_once(&p, ^{
//        shared = [[CallKitManager alloc] init];
//    });
//    return shared;
//}

- (NSMutableArray *)callsUUIDS {
    if (!_callsUUIDS) {
        _callsUUIDS = [[NSMutableArray alloc] init];
    }
    return _callsUUIDS;
}

- (void) terminate {
    _configuration = nil;
    _provider = nil;
    _callController = nil;
}

#pragma mark - ????

- (void) providerDidReset:(CXProvider *)provider API_AVAILABLE(ios(10.0)){
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    
}

- (void)providerDidBegin:(CXProvider *)provider API_AVAILABLE(ios(10.0)){
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
}

- (NSUUID *) currentUUID{
    return _uuid;
}

- (void) reset{
    _callController = nil;
    _callObserver = nil;
    [self providerDidReset:self.provider];
}

    
    
#pragma mark - Setup CallKit

- (void) setupWithAppName:(NSString *)appName
            supportsVideo:(BOOL)supportsVideo
  actionNotificationBlock:(CallKitActionNotificationBlock)actionNotificationBlock API_AVAILABLE(ios(10.0)){
    NSLog(@"\n\n   %@  \n\n\n callKit ", NSStringFromSelector(_cmd));
    
    self.callsUUIDSDic = [NSMutableDictionary new];
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
  //  BOOL sA = [def boolForKey:@"IncomingCallsFlagMusic"];
    CXProviderConfiguration *configuration = [[CXProviderConfiguration alloc] initWithLocalizedName:appName];
    configuration.supportsVideo = supportsVideo;
    configuration.maximumCallGroups = 3;
    configuration.maximumCallsPerCallGroup = 3;
    configuration.supportedHandleTypes = [NSSet setWithObjects: @(CXHandleTypePhoneNumber), nil];
    
    if ([[def valueForKey:kIncomingCallsFlagMusic] boolValue] == NO) {
        // NSString *ringtone = @"silence.wav";
        NSString *ringtone = @"Ring1.wav";
        
        configuration.ringtoneSound = ringtone;
    }
    else {
        // NSString *ringtone = [def objectForKey:@"IncomingCallsRingtone"];
         NSString *ringtone = @"Ring1";//[def objectForKey:@"IncomingCallsRingtone"];

        configuration.ringtoneSound = [NSString stringWithFormat:@"%@.wav",ringtone];
    }
    
    UIImage *callkitIcon = [UIImage imageNamed:@"EmptyLogo"];
    configuration.iconTemplateImageData = UIImagePNGRepresentation(callkitIcon);
    
    
    self.provider = [[CXProvider alloc] initWithConfiguration:configuration];
   
    //dispatch_queue_t queue = dispatch_queue_create("ru.rt.softphone.call", NULL);
     dispatch_queue_t queue =  dispatch_get_main_queue();
    [self.provider setDelegate:self queue:queue];
    
    _callController = [[CXCallController alloc] initWithQueue:queue];
    
    _callObserver = [CXCallObserver new];
    [_callObserver setDelegate:self queue:queue];
    
    self.actionNotificationBlock = actionNotificationBlock;
}

//static BOOL is
- (void) onCallStatusChange:(NSNotification *)notif {
   NSLog(@"notif -> %@",notif);
}



#pragma mark - CXCallObserverDelegate
//#if is_iOS_10
- (void)callObserver:(CXCallObserver *)callObserver callChanged:(CXCall *)call API_AVAILABLE(ios(10.0)){
    [self callStateValue:call];
}
//#endif

static BOOL isDisconnected = NO;
static BOOL isMainCall = NO;
#pragma mark - Callkit State
- (void) callStateValue:(CXCall *)call API_AVAILABLE(ios(10.0)){
    
//    NSLog(@"%@", [NSThread isMainThread] ? @"YES" : @"NO");
    NSLog(@"hasEnded     %@", call.hasEnded? @"YES":@"NO");
    NSLog(@"isOutgoing   %@", call.isOutgoing? @"YES":@"NO");
    NSLog(@"isOnHold     %@", call.isOnHold? @"YES":@"NO");
    NSLog(@"hasConnected %@", call.hasConnected? @"YES":@"NO");
    
     isMainCall = NO;

    //[self sessionDescript];
    
    // Disconnected
    if (call == nil || call.hasEnded == YES) {
        DDLogDebug(@"CXCallState : Disconnected");
        isShowIncominCall = NO;
        isDisconnected = YES;
        
        
        if ([self isMainCallUUID:call.UUID]){
                [[NSNotificationCenter defaultCenter] removeObserver:self
                                                                name:kCallChangedNotification
                                                              object:nil];
            [self.callsUUIDS removeObject:call.UUID];
            
            // dispose identifiers
            if (self.callsUUIDS.count == 0) {
                DDLogDebug(@"callsUUIDS colletions is empty, reinitialising");
                self.callsUUIDS = [[NSMutableArray alloc] init];
            }
            else {
                DDLogDebug(@"callsUUIDS collection contains %lu elements:", (unsigned long)self.callsUUIDS.count);
                for (NSUUID *uuid in self.callsUUIDS) {
                    DDLogDebug(@"%@", [uuid UUIDString]);
                }
            }
            _uuid = nil;
            
        }else{
            self.callDictionary = [[AppDelegate shared].voip callDict];
            if ([self.callDictionary[@"Hold"] boolValue]) {
                [self hold:NO callUUID:_uuid completion:^(NSError * _Nullable error) {
                    DDLogDebug(@"CXCallState : put on hold with uuid: %@", self.uuid);
                }];
            }
        }
    }
    
    // Dialing
    if (call.isOutgoing == YES && call.hasConnected == NO) {
        NSLog(@"CXCallState : Dialing");
        
    }
    
    // Incoming
    if (call.isOutgoing == NO  && call.hasConnected == NO && call.hasEnded == NO && call != nil) {
        NSLog(@"CXCallState : Incoming");
        isShowIncominCall = YES;
    }
    
    // Connected
    if (call.hasConnected == YES && call.hasEnded == NO) {
        NSLog(@"CXCallState : Connected");
        self.isAnswerCall = true;
        self.isEndCall = false;
        for (NSUUID *curUUID in self.callsUUIDS) {
            if ([curUUID isEqual:call.UUID]){
                isMainCall = YES;
                NSDictionary *dic = [NSDictionary dictionaryWithObject:@NO forKey:@"isCall"];
                [NSNotificationCenter.defaultCenter postNotificationName:@"OnCall" object:dic];
            }
            
        }
    }
}

- (void)setCompletionQueue:(dispatch_queue_t)completionQueue {
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    
    _completionQueue = completionQueue;
    if (self.provider) {
        [self.provider setDelegate:self queue:_completionQueue];
    }
}


static BOOL isNeadTimeEnd = false;

- (NSUUID *) reportIncomingCall:(NSString *)from {// to:(NSUUID *)uuid {
   
    self.isAnswerCall = false;
    self.isEndCall = false;
    
    [AppDelegate shared].voip.isCall = true;
    
    if (@available(iOS 10.0, *)) {
       
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onCallStatusChange:)
                                                     name:kCallChangedNotification
                                                   object:nil];
        self.uuid = [NSUUID UUID];
        [self.callsUUIDS addObject: self.uuid];

      CXHandle *callHandle = [[CXHandle alloc] initWithType:CXHandleTypeGeneric value:from];
      CXCallUpdate *callUpdate = [[CXCallUpdate alloc] init];
      callUpdate.remoteHandle = callHandle;
      callUpdate.supportsDTMF = YES;
      callUpdate.supportsHolding = YES;
      callUpdate.supportsGrouping = YES;
      callUpdate.supportsUngrouping = YES;
      callUpdate.hasVideo = NO;
        
      [self.provider reportNewIncomingCallWithUUID:self.uuid update:callUpdate completion:^(NSError *error) {
          if (error){
             XLog(@"error reportNewIncomingCallWithUUID -> %@", error);
          }
      }];
    }

         [self removeTimerCallEnd];
        
        _endCallTimer = [NSTimer scheduledTimerWithTimeInterval:14.0
                                                        target:self
                                                     selector:@selector(onEndCallTimer)
                                                     userInfo:nil
                                                      repeats:NO];
    
    return  self.uuid;
}

- (void) onEndCallTimer {
    if ([Sip instance].getAllCall.count  && [Sip instance].isActiveCall) {
        XLog(@" \n\n\n is call true %lu \n\n isNeadTimeEnd -> %@ \n ", (unsigned long)[Sip instance].getAllCall.count, isNeadTimeEnd?@"true":@"false");
    }else{
        XLog(@" \n\n\n  is call false \n\n isNeadTimeEnd -> %@ \n ", isNeadTimeEnd?@"true":@"false");
        if (self.uuid) {
            CXEndCallAction *action = [[CXEndCallAction alloc] initWithCallUUID:self.uuid];
            [self.callController requestTransaction:[CXTransaction transactionWithActions:@[action]] completion:^(NSError *error) {
                if (error){
                   XLog(@"error reportNewIncomingCallWithUUID -> %@", error);
                }else{
                    [AppDelegate shared].voip.isCall = false;
                }
            }];
        }
    }
}

- (void) removeTimerCallEnd{
    
    if (_endCallTimer != nil) {
        if ([_endCallTimer isValid]) {
            [_endCallTimer invalidate];
        }
        _endCallTimer = nil;
    }
}

static BOOL isShowIncominCall = NO;
- (NSUUID *) reportIncomingCallWithContact:(id<CallProtocol>)contact completion:(CallKitManagerCompletion)completion {
    [AppDelegate shared].voip.isCall = true;
    isDisconnected = NO;
    self.isAnswerCall = false;
    self.isEndCall = false;
    
    [self removeTimerCallEnd];
    
    _callDictionary = contact.callDictory;
    NSUUID *cUUID = _callDictionary[kCallDictionaryUUID];
    for (NSUUID *curUUID in self.callsUUIDS) {
        if ([curUUID isEqual:_uuid]){
            NSLog(@"CallKit | UUID сall exist return %@", cUUID);
            return cUUID;
        }
    }
   
    // if (!self.uuid) self.uuid = [NSUUID UUID]; //_uuid;
    if (self.uuid != nil) {
        [self.callsUUIDS addObject:self.uuid];
        NSLog(@"IncomingCall add Object -> %@",self.uuid);
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onCallStatusChange:)
                                                     name:kCallChangedNotification
                                                   object:nil];
        
        isOutgoingCall = NO;
//        if (_callDictionary[kCallDictionaryCallID])
//            callID = [_callDictionary[kCallDictionaryCallID] intValue];

        if (@available(iOS 10.0, *)) {
            CXHandle *callHandle = [[CXHandle alloc] initWithType:CXHandleTypePhoneNumber value:[contact phoneNumber]];
            CXCallUpdate *callUpdate = [[CXCallUpdate alloc] init];
            callUpdate.remoteHandle = callHandle;
            callUpdate.supportsDTMF = YES;
            callUpdate.supportsHolding = YES;
            callUpdate.supportsGrouping = YES;
            callUpdate.supportsUngrouping = YES;
            callUpdate.hasVideo = NO;
            
            NSString *name = contact.displayName;
            callUpdate.localizedCallerName = name;
            [self.provider reportNewIncomingCallWithUUID:self.uuid update:callUpdate completion:completion];
        } else {
            // Fallback on earlier versions
        }
    }
    
    return self.uuid;
}

- (NSUUID *) reportOutgoingCallWithContact:(id<CallProtocol>)contact completion:(CallKitManagerCompletion)completion {
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    [self removeTimerCallEnd];
    [AppDelegate shared].voip.isCall = true;
    self.isAnswerCall = false;
    self.isEndCall = false;
    
    [self removeTimerCallEnd];

    isDisconnected = NO;
    _callDictionary = [contact callDictory];
    // callID = [_callDictionary[kCallDictionaryCallID] intValue];

    NSUUID *_uuid =  _callDictionary[kCallDictionaryUUID];
    
    for (NSUUID *curUUID in self.callsUUIDS) {
        if ([curUUID isEqual:_uuid]){
             NSLog(@"CallKit | UUID сall exist return");
            return _uuid;
        }
    }
    
    self.uuid = _uuid;
    NSLog(@"OutgoingCall add Object -> %@", _uuid);
    if (!_uuid) {
        return _uuid;
    }
    [self.callsUUIDS addObject:self.uuid];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(onCallStatusChange:)
                                                 name:kCallChangedNotification
                                               object:nil];
    

    if (@available(iOS 10.0, *)) {
        CXHandle *callHandle = [[CXHandle alloc] initWithType:CXHandleTypePhoneNumber value:[contact phoneNumber]];
        CXStartCallAction *action = [[CXStartCallAction alloc] initWithCallUUID:self.uuid handle:callHandle];
//        action.contactIdentifier = self.callDictionary[kCallDictionaryUUID];
        CXTransaction *transaction = [[CXTransaction alloc] initWithAction:action];
        
        [self.callController requestTransaction:transaction completion:^(NSError *error) {
            if (error) {
                NSLog(@"StartCallAction transaction request failed: %@", [error localizedDescription]);
            } else {
                NSLog(@"StartCallAction transaction request successful");
                
                
                CXCallUpdate *callUpdate = [[CXCallUpdate alloc] init];
                callUpdate.remoteHandle = callHandle;
                callUpdate.supportsDTMF = YES;
                callUpdate.supportsHolding = YES;
                callUpdate.supportsGrouping = YES;
                callUpdate.supportsUngrouping = YES;
                callUpdate.hasVideo = NO;
                callUpdate.localizedCallerName = [contact displayName];
                [self.provider reportCallWithUUID:_uuid updated:callUpdate];
                
            }
        }];
    } else {
        // Fallback on earlier versions
    }
    
//    [self.callController requestTransaction:transaction completion:completion];
    
    return self.uuid;
}

- (void)updateCall:(NSUUID *)callUUID state:(CallState)state {
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    
    if (@available(iOS 10.0, *)) {
        switch (state) {
            case CallStateConnecting:
                [self.provider reportOutgoingCallWithUUID:callUUID startedConnectingAtDate:[NSDate date]];
                break;
            case CallStateConnected:
                [self.provider reportOutgoingCallWithUUID:callUUID connectedAtDate:[NSDate date]];
                break;
            case CallStateEnded:
                [self.provider reportCallWithUUID:callUUID endedAtDate:[NSDate date] reason:CXCallEndedReasonRemoteEnded];
                break;
            case CallStateEndedWithFailure:
                [self.provider reportCallWithUUID:callUUID endedAtDate:[NSDate date] reason:CXCallEndedReasonFailed];
                break;
            case CallStateEndedUnanswered:
                [self.provider reportCallWithUUID:callUUID endedAtDate:[NSDate date] reason:CXCallEndedReasonUnanswered];
                break;
            default:
                break;
        }
    } else {
        // Fallback on earlier versions
    }
}

- (void)mute:(BOOL)mute callUUID:(NSUUID *)callUUID completion:(CallKitManagerCompletion)completion {
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    
    if (@available(iOS 10.0, *)) {
        CXSetMutedCallAction *action = [[CXSetMutedCallAction alloc] initWithCallUUID:callUUID muted:mute];//initWithCallUUID:callUUID];
        action.muted = mute;
        
        [self.callController requestTransaction:[CXTransaction transactionWithActions:@[action]] completion:completion];
    } else {
        // Fallback on earlier versions
    }
}

- (void) hold:(BOOL)hold callUUID:(NSUUID *)callUUID completion:(CallKitManagerCompletion)completion {
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    
    if (@available(iOS 10.0, *)) {
        CXSetHeldCallAction *action = [[CXSetHeldCallAction alloc] initWithCallUUID:callUUID onHold:hold];
        action.onHold = hold;
        [self.callController requestTransaction:[CXTransaction transactionWithActions:@[action]] completion:completion];
    }
    
}

- (void) endCall:(NSDictionary*) params completion:(CallKitManagerCompletion)completion {

    BOOL callSuccessState = YES;
    NSString* state = [params valueForKey:@"state"];
    if ([state isEqualToString:@"SipCallStateDisconnectedfailed"]) {
        callSuccessState = NO;
    }
    
    
    // Remove object from collection only, if we received the call
    if (callSuccessState) {
        if ([AppDelegate shared].receivedPushCollection != nil) {
            XLog(@"receivedPushCollection != nil \n ok :)");

            if (_callDictionary[kCallDictionaryCallerRemoteURI]) {
                [[AppDelegate shared] checkReceivedPushCollectionWithRemoveUri:_callDictionary[kCallDictionaryCallerRemoteURI]];
            }else{
                XLog(@"Not -> _callDictionary[kCallDictionaryCallerRemoteURI] \n !!!!!!!!!!!!!!!!!!!!!!!! \n PROBLEM !!! \n\n");
            }
        }else {
            XLog(@"receivedPushCollection == nil \n !!!!!!!!!!!!!!!!!!!!!!!! \n PROBLEM !!! \n\n");
        }
    }
    // else notify about missed call
    else {
        if (_callDictionary[kCallDictionaryCallerRemoteURI]) {
            // move outgoing/incoming states to constants, god dammit
            if ([_callDictionary[kCallDictionaryDirection] isEqualToString:@"incoming"]) {
                [[AppDelegate shared] immediatelyNotifyAboutMissedCall:_callDictionary[kCallDictionaryCallerRemoteURI]];
            }else{
                XLog(@"Not -> [kCallDictionaryDirection isEqualToString:@incoming]");
            }
        }else{
            XLog(@"else notify about missed call Not -> _callDictionary[kCallDictionaryCallerRemoteURI] \n !!!!!!!!!!!!!!!!!!!!!!!! \n PROBLEM !!! \n\n");
        }
    }
    
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    if (@available(iOS 10.0, *)) {
        if (self.uuid){
            
            if (self.callsUUIDS != nil) {
                DDLogDebug(@"Callkit end call for uuid: %@, total number of calls is %lu", self.uuid, (unsigned long)self.callsUUIDS.count);
            }
            else {
                DDLogDebug(@"Callkit end call for uuid: %@, calls collection is nil", self.uuid);
            }
            
            BOOL isUUIDFound = false;
            for (NSUUID *curUUID in self.callsUUIDS) {
                if ([curUUID isEqual:self.uuid]){
                    DDLogDebug(@"Callkit end call found uuid: %@", [curUUID UUIDString]);
                    CXEndCallAction *action = [[CXEndCallAction alloc] initWithCallUUID:self.uuid];
                    [self.callController requestTransaction:[CXTransaction transactionWithActions:@[action]] completion:completion];
                    DDLogDebug(@"Callkit requested transaction for end call");
                    isUUIDFound = true;
                }
            }
            if (!isUUIDFound) {
                DDLogDebug(@"Callkit end call. Unable to find requested uuid");
            }
        }
        else {
            DDLogDebug(@"Callkit end call. Uuid is nil");
        }
    }
    else {
        // Fallback on earlier versions
    }
}



- (void)provider:(CXProvider *)provider performAnswerCallAction:(nonnull CXAnswerCallAction *)action  API_AVAILABLE(ios(10.0)) {
//    NSLog(@"isMainThread: %@", [NSThread isMainThread] ? @"YES" : @"NO");
//    dispatch_async(dispatch_get_main_queue(), ^{
        [[[Sip instance] audio] audioSessionConfigure:[AVAudioSession sharedInstance]];
//    });
        
    for (NSUUID *curUUID in self.callsUUIDS) {
        if ([curUUID isEqual:action.callUUID]){
            NSLog(@"\n action.UUID: %@ \n callUUID:%@ \n",[action.UUID UUIDString],[action.callUUID UUIDString]);
            
            
            if (!self.isAnswerCall) {
                self.isAnswerCall = true;
                [[AppDelegate shared].voip answerCall:self.callDictionary];
                self.isEndCall = false;
                [self removeTimerCallEnd];
            }
           
            
//             NSInteger callID = [self.callDictionary[kCallDictionaryCallID] integerValue];
//            if ([AppDelegate shared].isMakeAnswerCall) {
//                [Sip.instance answerCall:callID handler:^(NSError *error) {
//                    if (error)
//                        DDLogDebug(@"\n\n Error -> %@", error);
//                    else{
//                        DDLogDebug(@"\n\n answer -> %ld", (long)callID);
//                    }
//                }];
//            }else{
//                XLog(@"\n\n No Answer Call \n\n ");
//                [[AppDelegate shared] setIsMakeAnswerCall:YES];
//
//            }
               
        }
    }
    
    if (self.actionNotificationBlock) {
        self.actionNotificationBlock(action, CallActionTypeAnswer);
    }
    
    [action fulfill];
}



- (void) provider:(CXProvider *)provider performEndCallAction:(nonnull CXEndCallAction *)action API_AVAILABLE(ios(10.0)){
    DDLogDebug(@"isMainThread: %@", [NSThread isMainThread] ? @"YES" : @"NO");
    DDLogDebug(@"\n\n   %@  \n\n  ", NSStringFromSelector(_cmd));
    BOOL isUUIDFound = false;
//    NSDictionary *dic = [[AppDelegate shared].voip.statusCalls firstObject];
//               NSMutableDictionary *mdic = [[NSMutableDictionary alloc] initWithDictionary:dic];
//               [mdic setObject:@"buy" forKey:@"status"];
//               [[AppDelegate shared].voip.statusCalls removeAllObjects];
//               [[AppDelegate shared].voip.statusCalls addObject:mdic];

    for (NSUUID *curUUID in self.callsUUIDS) {
        if ([action.callUUID isEqual:curUUID]){
            callID = [_callDictionary[kCallDictionaryCallID] intValue];
            isUUIDFound = true;
            DDLogDebug(@"performEndCallAction | Found an object -> %@", action.callUUID);
            
            if (!self.isEndCall) {
                self.isEndCall = true;
                self.isAnswerCall = false;
                [[AppDelegate shared].voip endCall:self.callDictionary];
                [self removeTimerCallEnd];

            }
           
            
//            NSInteger callID = [self.callDictionary[kCallDictionaryCallID] integerValue];
//            NSError *error = nil;
//            [[Sip instance] hangup:callID error:&error];
//
//            if (error){
//                DDLogDebug(@"\n\n Error -> %@", error);
//                [action fail];
//            }else{
//                [action fulfill];
//            }
            
            [action fulfill];
        }
    }
    if (!isUUIDFound) {
        DDLogDebug(@"Perform end call action. Requested uuid not found");
    }
    

    if (self.actionNotificationBlock) {
        self.actionNotificationBlock(action, CallActionTypeEnd);
    }
    
}

static NSString *contactIdentifier = nil;
static BOOL isOutgoingCall = NO;
- (void)provider:(CXProvider *)provider performStartCallAction:(nonnull CXStartCallAction *)action API_AVAILABLE(ios(10.0)){
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
//    NSLog(@"isMainThread: %@", [NSThread isMainThread] ? @"YES" : @"NO");
//     dispatch_async(dispatch_get_main_queue(), ^{
         [[[Sip instance] audio] audioSessionConfigure:[AVAudioSession sharedInstance]];
//     });
    if (self.actionNotificationBlock) {
        self.actionNotificationBlock(action, CallActionTypeStart);
    }
    
    [action fulfillWithDateStarted:[NSDate date]];
}


- (void)provider:(CXProvider *)provider performSetMutedCallAction:(nonnull CXSetMutedCallAction *)action API_AVAILABLE(ios(10.0)){
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    for (NSUUID *curUUID in self.callsUUIDS) {
        if ([curUUID isEqual:action.callUUID]){
            NSLog(@"isMainThread: %@", [NSThread isMainThread] ? @"YES" : @"NO");
            dispatch_async(dispatch_get_main_queue(), ^{
                [[Sip instance] toggleMute:^(BOOL event, NSError *error) {
                    if (error)
                        NSLog(@"\n\n Error -> %@", error.localizedDescription);
                }];
            });
        }
    }
                   
    if (self.actionNotificationBlock) {
        self.actionNotificationBlock(action, CallActionTypeMute);
    }
    [action fulfill];
}

- (void)provider:(CXProvider *)provider performSetHeldCallAction:(nonnull CXSetHeldCallAction *)action API_AVAILABLE(ios(10.0)){
    NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    if ([self isMainCallUUID:action.callUUID]){
        NSError *error = nil;
        NSInteger callID = -1;
        // NSDictionary *cdic;
        for (NSDictionary *d in Sip.instance.getAllCall) {
            NSInteger call_c_ID = [d[kCallDictionaryCallID] integerValue];
            NSString *callIDKey = [NSString stringWithFormat:@"%ld", (long)call_c_ID];
            NSUUID *cuuid = [self.callsUUIDSDic objectForKey:callIDKey];
            if ([cuuid isEqual:action.callUUID]) {
                callID = call_c_ID;
            }
        }
        
//        for (NSUUID *cuuid in self.callsUUIDSDic) {
//            if ([cuuid isEqual:action.callUUID]) {
//                callID =
//            }
//        }
    
       if (callID !=-1)[[Sip instance] toggleHold:callID isError:&error];
       if (error) DDLogDebug(@"\n\n %@ \n\n", error.localizedDescription);
        
    }
    
    /*** ***/
        if ([self isMainCallUUID:action.callUUID]){
            callID = [_callDictionary[kCallDictionaryCallID] intValue];
            XLog(@"\n\n\n call uuid %@  \n\n\n  ", action.callUUID.UUIDString);
        }else{
            XLog(@"\n\n\n   call no uuid %@  \n\n\n  ", action.callUUID.UUIDString);
        }
       
    if (self.actionNotificationBlock) {
        self.actionNotificationBlock(action, CallActionTypeHeld);
    }
    [action fulfill];
}

/*** DTMF ***/
- (void) provider:(CXProvider *)provider performPlayDTMFCallAction:(CXPlayDTMFCallAction *)action API_AVAILABLE(ios(10.0)){
    
    NSLog(@"performPlayDTMFCallAction: %@",action.digits);
        [[Sip instance] sendDTMF:action.digits handler:^(NSError *error) {
            if (error) NSLog(@"error %@", error.localizedDescription);
        }];
}


- (void)provider:(CXProvider *)provider performSetGroupCallAction:(CXSetGroupCallAction *)action API_AVAILABLE(ios(10.0)){
    NSLog(@"performSetGroupCallAction: %@",action.UUID);

}

/*** Audio ***/
- (void)provider:(CXProvider *)provider didActivateAudioSession:(AVAudioSession *)audioSession API_AVAILABLE(ios(10.0)){
    NSLog(@"provider:didActivateAudioSession: %@ ",provider.configuration.localizedName);
    [[[Sip instance] audio] activateAudioSession:audioSession];
}

- (void) provider:(CXProvider *)provider didDeactivateAudioSession:(AVAudioSession *)audioSession API_AVAILABLE(ios(10.0)){
    NSLog(@"provider:didDeactivateAudioSession: %@",provider.configuration.localizedName);
    [[[Sip instance] audio] deactivateAudioSession:audioSession];
}

- (BOOL) isMainCallUUID:(NSUUID *)uuid {
    for (NSUUID *curUUID in self.callsUUIDS) {
        if ([curUUID isEqual:uuid]){
            return YES;
        }
    }
    return NO;
}

@end
    

