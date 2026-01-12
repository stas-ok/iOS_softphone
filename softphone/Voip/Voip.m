//
//  Voip.m
//  softphone
//
//  Created by Stas Okunskiy on 13.08.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "Voip.h"
#import "Show.h"

API_AVAILABLE(ios(10.0))
@interface Voip (){
    BOOL isNeadQuery;
    BOOL requiredRegister;

}

@property (nonatomic, strong) NSMutableSet * statusObservers;
@property (nonatomic, strong) AVAudioPlayer * audioPlayer;
@property (nonatomic) BOOL isVideoSupport;
@property (nonatomic) enum SipRegistrationStatus statusSip;
@property (nonatomic, strong) NSString *cabinetUrl;
@property (nonatomic, strong) NSArray *codecsArray;

//@property (nonatomic, strong, readwrite) CallKitManager *callKit API_AVAILABLE(ios(10.0));
// @property (nonatomic)BOOL isCall;

@end

@implementation Voip

@synthesize callDict;

- (instancetype)init {
    self = [super init];
    if (!self) {
        return nil;
    }else{
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onAccountDidChange:) name:kNotificationAccountStatusDidChange object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onVideoActionOpen:) name:NotificationUserInfoVideoOpen object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onVideoActionClose:) name:NotificationUserInfoVideoClose  object:nil];
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(callManagerState:) name:kCallChangedNotification object:nil];
    
        
        return self;
    }
}

- (NSMutableArray *)statusCalls{
    if (!_statusCalls) {
        _statusCalls = [NSMutableArray new];
    }
    return _statusCalls;
}

//- (CallKitManager *) callKit API_AVAILABLE(ios(10.0)){
//    return  [CallKitManager sharedInstance];
//    
////    if (!_isCall) {
////        _callKit = [CallKitManager new];
////        [self didCall];
////    }
////    return _callKit;
//}



- (NSString *) instance_id {
    NSString * _instance_id = nil;
    _instance_id = [[NSUserDefaults standardUserDefaults] objectForKey: @"instance-id"];
    if( !_instance_id)
    {
        uuid_t uuid;
        char uuid_str[40];
        uuid_generate(uuid);
        uuid_unparse(uuid, uuid_str);
        _instance_id = [NSString stringWithFormat:@"<urn:uuid:%s>", uuid_str ];
        if(_instance_id)
        {
            /* save in nonvolatile memory */
            [[NSUserDefaults standardUserDefaults] setObject: _instance_id forKey: @"instance-id"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
    return _instance_id;
}

- (void) playSoundAuthorization:(NSString *)resource{
    if (!self.isCall){
        NSURL * url = [[NSBundle mainBundle] URLForResource:resource withExtension:@"wav"];
                NSError * error = nil;
                self.audioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
                self.audioPlayer.numberOfLoops = 0;
                [self.audioPlayer prepareToPlay];
                [self.audioPlayer play];
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
    }
        
        [Tools.shared setPlayConnect:NO];
}

- (BOOL) runSip {
    
    if ([SettingsManager.sharedSettingsManager hasCredentials]) {
        
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onNotificationServerContacts:)
                                                     name:kDownloadServerContact
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onSubscriptionsStart:)
                                                     name:kSubscriptionsStart
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onLocalContactsStart:)
                                                     name:kLocalContactsStart
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(accountStatusProblem:)
                                                     name:kNotificationAccountStatusProblem
                                                   object:nil];
        
        NSMutableDictionary *dic = [NSMutableDictionary new];
        // Primary settings
        [dic setObject:[SettingsManager.sharedSettingsManager AccountSipLogin] forKey:kAccountSipLogin];
        [dic setObject:[SettingsManager.sharedSettingsManager AccountSipDomain] forKey:kAccountSipDomain];
        [dic setObject:[SettingsManager.sharedSettingsManager AccountSipPassword] forKey:kAccountSipPassword];
        [dic setObject:[SettingsManager.sharedSettingsManager AccountSipPort] forKey:kAccountSipPort];
        [dic setObject:[SettingsManager.sharedSettingsManager AccountSipTransport] forKey:kAccountSipTransport];
        [dic setObject:[SettingsManager.sharedSettingsManager AccountSipExpiry] forKey:kAccountSipExpiry];
        [dic setObject:[self instance_id] forKey:@"instance-id"];
        
        // Additional settings
        // Incoming calls: Music, vibration, ringtone
        [dic setObject:[SettingsManager.sharedSettingsManager getIncomingCallsFlagMusicString] forKey:kIncomingCallsFlagMusic];
        [dic setObject:[SettingsManager.sharedSettingsManager getIncomingCallsFlagVibrationString] forKey:kIncomingCallsFlagVibration];
        [dic setObject:[SettingsManager.sharedSettingsManager IncomingCallsRingtone] forKey:kIncomingCallsRingtone];
        // Video quality: bitrate wlan, bitrate 3g/4g, bitrate adaptation(?), h.263 (BOOL)
        [dic setObject:[SettingsManager.sharedSettingsManager VideoBitrateWLAN] forKey:kVideoBitrateWLAN];
        [dic setObject:[SettingsManager.sharedSettingsManager VideoBitrate3G] forKey:kVideoBitrate3G];
        [dic setObject:[SettingsManager.sharedSettingsManager getVideoCodecH263String] forKey:kVideoCodecH263];

        [[Tools shared] setPlayConnect:YES];
        [[Sip instance] startSipWithAccount:dic];
        
        [[Sip instance] usedCodecsDefault:^(NSArray *array) {
            self->_codecsArray = array;
            NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
            [def setBool:true forKey:@"isDefaultSetings"];
            if ([def synchronize]) {
                [self setupCodec];
            }
        }];
        
        [self callManager];
        
        [[Sip instance] logChangeBlock:^(NSString *log) {
//#if DEBUG
            DDLogDebug(@"%@", log);
//#endif
        }];
        
        [[AFNetworkReachabilityManager sharedManager] setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
            DDLogDebug(@"Network reachability: %@", AFStringFromNetworkReachabilityStatus(status));
            
            if (status == AFNetworkReachabilityStatusNotReachable) {
                // we're offline, yay
                self->requiredRegister = YES;
            }
            else {
                if (self->requiredRegister) {
                    self->requiredRegister = NO;
                    // send register request
                    [[Sip instance] registerSipAccount:true handler:^(NSError *error) {
                        if (error) {
                            DDLogDebug(@"Register request failed on network change observation");
                        }
                        else {
//                            if (Sip.instance.isVoipActive && self.voip.statusSip != SipRegistrationOnline) {
//                                if (self.settingsStore.hasCredentials) {
//                                    [self.voip runSip];
//                                }else{
//                                    DDLogDebug(@"Null account data");
//                                }
//                            }
                        }
                    }];
                }
            }
        }];

    
        return YES;
    }
    return NO;
}

/***
[[Sip instance] setCodecPriority:@"opus/48000/2" priority:250];
[[Sip instance] setCodecPriority:@"PCMA/8000/1" priority:209];
[[Sip instance] setCodecPriority:@"G722/16000/1" priority:0];
[[Sip instance] setCodecPriority:@"iLBC/8000/1" priority:0];
[[Sip instance] setCodecPriority:@"PCMU/8000/1" priority:208];
[[Sip instance] setCodecPriority:@"speex/8000/1" priority:0];
[[Sip instance] setCodecPriority:@"speex/16000/1" priority:0];
[[Sip instance] setCodecPriority:@"speex/32000/1" priority:0];
[[Sip instance] setCodecPriority:@"GSM/8000/1" priority:0];
***/

static int priority = 250;
- (void) setupCodec {
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    
    NSMutableArray *enableCodec = [NSMutableArray new];
    NSMutableArray *disableCodec = [NSMutableArray new];
    NSMutableArray *codecsAll = [NSMutableArray new];
    for (NSDictionary *dic in self.codecsArray) {
        BOOL isEnable = [dic[@"isEnable"] boolValue];
        [codecsAll addObject:dic[@"codecIdentifier"]];
        
        if(isEnable){
            [enableCodec addObject:dic[@"codecIdentifier"]];
        }else{
            [disableCodec addObject:dic[@"codecIdentifier"]];
        }
    }
    
#if DEBUG
    if (![def boolForKey:@"isDefaultSetings"]){
        
        for (int i = 0; i<disableCodec.count; i++) {
            [[Sip instance] setCodecPriority:[disableCodec objectAtIndex:i] priority:0];
        }
        for (int i = 1; i< enableCodec.count; i++) {
            [[Sip instance] setCodecPriority:[enableCodec objectAtIndex:i] priority:priority-i];
        }
        
        for (int i = 0; i<codecsAll.count; i++) {
            NSInteger priority =  [[Sip instance] codecPriority:[codecsAll objectAtIndex:i]];
            DDLogInfo(@"\n\n status %@ : %lu /n/n",[codecsAll objectAtIndex:i],(unsigned long)priority);
        }
    }else{
        // NSMutableArray *mac = [NSMutableArray new];
        
        
        [self setCodecsWithDefaultPriorityWithDisableCodec:disableCodec withEnabledCodes:enableCodec withAllCodecs:codecsAll];
    }

#else
    // else if in release mode
    [self setCodecsWithDefaultPriorityWithDisableCodec:disableCodec withEnabledCodes:enableCodec withAllCodecs:codecsAll];

#endif
    [def setObject:enableCodec forKey:@"EnableCodec"];
    [def setObject:disableCodec forKey:@"DisableCodec"];
    
    [def synchronize];
}

- (void) setCodecsWithDefaultPriorityWithDisableCodec: (NSMutableArray*) disableCodec
                                     withEnabledCodes: (NSMutableArray*) enableCodec
                                        withAllCodecs: (NSMutableArray*) codecsAll
{
    for (int i = 0; i<disableCodec.count; i++) {
        [[Sip instance]  setCodecPriority:[disableCodec objectAtIndex:i] priority:0];
    }
    
    //for (int i = (int)enableCodec.count; i>enableCodec.count; i--) {
    for (int i = 0; enableCodec.count > i; i++) {

        NSString *codec = [enableCodec objectAtIndex:i];
        if ([codec isEqualToString:@"opus/48000/2"]) {
            [[Sip instance]  setCodecPriority:codec priority:priority];
        }else{
            [[Sip instance]  setCodecPriority:codec priority:priority - i];
        }
    }
    
    for (int i = 0; i<codecsAll.count; i++) {
        NSInteger priority =  [[Sip instance] codecPriority:[codecsAll objectAtIndex:i]];
        DDLogInfo(@"/n/n status %@ : %lu /n/n",[codecsAll objectAtIndex:i],(unsigned long)priority);
    }
}

- (void) onAccountDidChange:(NSNotification *)notif{
    DDLogDebug(@"\n\n onAccountDidChange\n\n");
    NSDictionary *dic = notif.object;
    int status = [dic[kAccountDictionaryIsAuthorized] intValue];
    self.statusSip = status;
    
    switch (status) {
        case SipRegistrationOffline:
            
            break;
        case SipRegistrationOnline:{
            if ([Tools.shared isPlayConnect]){
                [[Tools shared] setPlayConnect:false];
                [self playSoundAuthorization:@"authorization"];
            }
            
            @synchronized ([AppDelegate shared].isCallNeededLock) { //[[AppDelegate shared] isCallNeededLock]) {
                
                if ([[AppDelegate shared] isNeedCall]) {
                    BOOL isCallNeeded = [[AppDelegate shared] isNeedCall];
                    enum SipRegistrationStatus sipStatus = [self statusSip];
                    if (isCallNeeded){
                        DDLogDebug(@"On Account Did Change: A call is needed, executing now");
                        [[AppDelegate shared] didCall];
                    }
                    else {
                        DDLogDebug(@"On Account Did Change: Call needed is %@, sip status is %u", isCallNeeded ? @"YES": @"NO", sipStatus);
                    }
                }
            }
        }break;
        case SipRegistrationDND:
            
            break;
        case SipRegistrationTalking:
            
            break;
    }
    
    [[AppDelegate shared] setDateRegistr:[NSDate date]];
}

- (void) onNotificationServerContacts:(NSNotification *)notif{
    NSDictionary *dict = notif.object;
    DDLogDebug(@"Download contact data: %@",dict);
    NSString *contactUrl = dict[@"Contacts-Url"];
    
    // If no contacts-url, load local contacts
    NSNumber* noContactsUrl = dict[@"NoContactsUrl"];
    if (noContactsUrl != nil) {
        if ([noContactsUrl boolValue] == NO) {
            [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
            return;
        }
    }
    
    [SettingsManager sharedSettingsManager].pushNotificationUrl = [[WebServiceHelper sharedHelper] getUrlDomainFromString: contactUrl];
    [[SettingsManager sharedSettingsManager] saveSettings];
    if(contactUrl != nil && contactUrl.length >0){
        isNeadQuery = false;
        [self disposeStartupObservers];
        dispatch_queue_t request_queue = dispatch_queue_create("ru.rt.softphone.QueryServerContact", NULL);
        dispatch_async(request_queue, ^{
            WebServiceManager *webServiceManager = [[WebServiceManager alloc] init];
            [webServiceManager getListOfContacts:dict];
        });
        
        NSString *cabinetUrl = dict[@"Cabinet-Url"];
        if (cabinetUrl.length>0){
            [self setCabinetUrl:cabinetUrl];
        }
    }
}

- (void) accountStatusProblem :(NSNotification *)notif{
    DDLogDebug(@"Exception in account status problem: %@", notif);
    
    [self disposeStartupObservers];
    [SettingsManager sharedSettingsManager].loginErrorCode = notif;
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
}

- (void) onLocalContactsStart: (NSNotification*) notification {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kLocalContactsStart object:nil];
    DBManager* dbManager = [DBManager sharedManager];
    [dbManager getLocalContactsFromPhone];
}

- (void) onSubscriptionsStart :(NSNotification *)notification {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kSubscriptionsStart object:nil];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[AppDelegate shared].impp createSubscribtion];
    });
}

// Use this method to dispose observers to both successful & unsuccessful login
- (void) disposeStartupObservers {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kNotificationAccountStatusProblem object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kDownloadServerContact object:nil];
}

- (void) makeCall:(NSString *)uri withVideo:(BOOL)isVideo{
    if (uri.length) {
        [[Sip instance] makeCall:uri withVideo:isVideo];
        NSDictionary *dic = @{kCallDictionaryCallerRemoteURI:uri};
        [self switchStateWithEvent:audioCall CallDictionary:dic];
    }else{
        [self showAlertWarning:NSLocalizedString(@"IncorrectNumberInfo", @"IncorrectNumberInfo")];
    }
}

- (void) showAlertWarning:(NSString *)message {
    
    UIAlertController *alertController = [UIAlertController
                                          alertControllerWithTitle:NSLocalizedString(@"Warning", @"Warning")
                                          message:message
                                          preferredStyle:UIAlertControllerStyleAlert];
    
    
    UIAlertAction *cancelAction = [UIAlertAction
                                   actionWithTitle:NSLocalizedString(@"ok", @"ok")
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction *action){
                                       NSLog(@"Cancel action");
                                   }];
    
    [alertController addAction:cancelAction];
    
    [AppDelegate.shared.window.rootViewController presentViewController:alertController
                                                               animated:YES
                                                             completion:nil];
    
}

- (void) onVideoActionOpen:(NSNotification *)notif{
    NSLog(@"\n\n  file voip : video notification \n %@ \n", notif);
    dispatch_async(dispatch_get_main_queue(), ^{
        isShowVideoWindows = true;
        [self switchStateWithEvent:videoCall CallDictionary:self.callDict];
    });
}

static BOOL isShowVideoWindows = false;
- (BOOL) isShowVideoWindows{
    return isShowVideoWindows;
}

- (void) onVideoActionClose:(NSNotification *)notif{
    NSLog(@"\n\n  file voip : video notification \n %@ \n", notif);
    dispatch_async(dispatch_get_main_queue(), ^{
        isShowVideoWindows = false;
        [self switchStateWithEvent:audioCall CallDictionary:self.callDict];
    });
}


- (void) answerCall:(NSDictionary *)dic {
    
    NSInteger callID = [dic[kCallDictionaryCallID] integerValue];
    [Sip.instance answerCall:callID handler:^(NSError *error) {
        if (error)
            DDLogDebug(@"\n\n Error -> %@", error);
        else{
            DDLogDebug(@"\n\n answer -> %ld", (long)callID);
//             if (@available(iOS 10.0, *))
//                 self.callKit.isAnswerCall = false;
        }
    }];
}

- (void) endCall:(NSDictionary *)dic {
    DDLogDebug(@"Call Manager %@", [NSThread isMainThread] ? @"YES" : @"NO");

    NSInteger callID = [dic[kCallDictionaryCallID] integerValue];
    NSError *error = nil;
    [[Sip instance] hangup:callID error:&error];
    if (error){
        DDLogDebug(@"\n\n Error end call-> %@", error);
        NSString *callIDKey = [NSString stringWithFormat:@"%ld", (long)callID];
        if (@available(iOS 10.0, *))
            [[Show share].callsUUIDSDic removeObjectForKey:callIDKey];
        XLog(@"\n\n End call ok \n\n");
    }
    else{
         NSString *callIDKey = [NSString stringWithFormat:@"%ld", (long)callID];
        if (@available(iOS 10.0, *))
            [[Show share].callsUUIDSDic removeObjectForKey:callIDKey];
        XLog(@"\n\n End call ok \n\n");
    }
}

- (void) callManager {
    DDLogDebug(@"Call Manager %@", [NSThread isMainThread] ? @"YES" : @"NO");
    
    
    [[Sip instance] setIncomingCall:^(NSInteger accountID, NSDictionary *callDictionary) {
       if (@available(iOS 10.0, *))
           [[Show share] removeTimerCallEnd];
        
        self.isCall = true;
        NSMutableDictionary *mutDic = [[NSMutableDictionary alloc] initWithDictionary:callDictionary];
        if (@available(iOS 10.0, *)) {
//            if (!self.callKit.uuid){
//                [self callKit].uuid = [NSUUID UUID];
//            }
            
            NSString *callIDKey = [NSString stringWithFormat:@"%ld", (long)[mutDic[kCallDictionaryCallID] integerValue]];
            NSUUID *cUUID = [[Show share].callsUUIDSDic objectForKey:callIDKey];
//            if (!cUUID) {
//                cUUID = [NSUUID UUID];
//                [Show share].uuid = cUUID;
//                [Show share].callsUUIDSDic setObject:cUUID forKey:callIDKey];
//            }else{
//                [self callKit].uuid = cUUID;
//            }
            
            mutDic[kCallDictionaryUUID] = cUUID; //[[Show share] uuid];
            self.callDict = mutDic;

        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [[AppDelegate shared] engineSleepTimerStop];
            
            if (@available(iOS 10.0, *)) {
                if ([Show share].isAnswerCall) {
                    if ([Sip instance].getAllCall.count >= 1){
                        [[Show share] incomingCall:self.callDict];
                    }else{
                        [self answerCall:self.callDict];
                    }
                }else if ([Show share].isEndCall){
                    [self endCall:self.callDict];
                }else{
                    [self switchStateWithEvent:incomingCall CallDictionary:self.callDict];
                }
            }

        });
        DDLogDebug(@"\n\n Incoming call accountID: %ld \n callDictionary: %@ \n\n", (long)accountID, callDictionary);
    }];
    
    [[Sip instance] setCallStateChange:^(NSInteger accountID, NSDictionary *callDictionary) {
        
        [[AppDelegate shared] engineSleepTimerStop];

        self.isCall = true;
        NSMutableDictionary *mutDic = [[NSMutableDictionary alloc] initWithDictionary:callDictionary];
        if (@available(iOS 10.0, *)) {
//            if (!self.callKit.uuid){
//                [self callKit].uuid = [NSUUID UUID];
//            }
            NSString *callIDKey = [NSString stringWithFormat:@"%ld", (long)[mutDic[kCallDictionaryCallID] integerValue]];
            NSUUID *cUUID = [[Show share].callsUUIDSDic objectForKey:callIDKey];
            if (!cUUID) {
                cUUID = [NSUUID UUID];
                //[[Show share].uuid = cUUID;
                XLog(@"\n\n No UUID.........!!!!!! \n add UUID .......\n");
                [[Show share].callsUUIDSDic setObject:cUUID forKey:callIDKey];
            }else{
                //[[Show share].uuid = cUUID;
                XLog(@"\n\n No UUID.........!!!!!! \n\n");
            }
                 mutDic[kCallDictionaryUUID] = cUUID; //[self.callKit uuid];
        }
        
            self.callDict = mutDic;
            if (self.callDict) {
                self.isVideoSupport = [[self->callDict objectForKey:kCallDictionaryHasVideo] boolValue];
                BOOL isIncoming = [[self->callDict objectForKey:kCallDictionaryDirection] isEqualToString:@"incoming"] ? YES :NO;
                int state = [[self->callDict objectForKey:kCallDictionaryState] intValue];
                switch (state) {
                    case SipCallStateReady:{
                        DDLogDebug(@"\n\n Voip SipCallStateReady \n\n");
                        if (!isIncoming ){
                            [self switchStateWithEvent:audioCall CallDictionary:self->callDict];
                        }
                        [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self->callDict];
                        
                    }break;
                    case SipCallStateIncoming:{
                        DDLogDebug(@"\n\n Voip SipCallStateIncoming \n\n");
                        
                        // [self switchStateWithEvent:incomingCall CallDictionary:self.callDict];
                        [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self.callDict];
                        
                    }break;
                    case SipCallStateCalling:{
                        DDLogDebug(@"\n\n Voip SipCallStateCalling \n\n");
                        
                        if (!isIncoming){
                            [self switchStateWithEvent:audioCall CallDictionary:self->callDict];
                        }

                        
                        [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self->callDict];
                        
                    }break;
                    case SipCallStateEarly:{
                        DDLogDebug(@"\n\n Voip SipCallStateEarly \n\n");
                        [[AFNetworkReachabilityManager sharedManager] stopMonitoring];

                        if (!isIncoming)
                            [self switchStateWithEvent:audioCall CallDictionary:self->callDict];
                        
                        [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self->callDict];
                        
                    }break;
                    case SipCallStateConnecting:{
                        DDLogDebug(@"\n\n Voip SipCallStateConnecting \n\n");
                        
                        [AppDelegate.shared confirmCall:self->callDict];
                        [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self->callDict];
                        
                    }break;
                    case SipCallStateConnected:{
                        DDLogDebug(@"\n\n Voip SipCallStateConnected \n\n");
                        
                        BOOL userDidHangUp = [self->callDict[@"DidHangUp"] boolValue];
                        BOOL hashStreamVideo = [self->callDict[@"HasStreamVideo"] boolValue];
                        
                        if (!userDidHangUp) {
                            if ((self.isVideoSupport || hashStreamVideo) && isShowVideoWindows) {
                                [self switchStateWithEvent:videoCall CallDictionary:self->callDict];
                            }else{
                                [self switchStateWithEvent:audioCall CallDictionary:self->callDict];
                            }
                        }
                        
                        [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self->callDict];
                        
                    }break;
                    case SipCallStateDisconnected:{
                        DDLogDebug(@"\n\n Voip SipCallStateDisconnected \n\n");

                        isShowVideoWindows = false;

                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                                     (int64_t)(1 * NSEC_PER_SEC)),
                                       dispatch_get_main_queue(), ^{
                            if ([Sip.instance getAllCall].count /* <= 1 */) {
                                DDLogDebug(@"\n\n\n call exist active \n\n\n");
                            }else{
                                DDLogDebug(@"\n\n\n call hangup close \n\n\n");
                                [self switchStateWithEvent:clearCall CallDictionary:self.callDict];
                                [[AFNetworkReachabilityManager sharedManager] startMonitoring];
                            }
                            [[NSNotificationCenter defaultCenter] postNotificationName:kCallChangedNotification object:self->callDict];
                        });
                        
                        // [self.statusCalls removeAllObjects];
                        self.isCall = false;
                        
                    }break;
                }
            }
        
        DDLogDebug(@"\n\n accountID: %ld \n callDictionary: %@ \n\n", (long)accountID,self.callDict);

    }];
}


- (void) switchStateWithEvent: (enum event) event CallDictionary:(NSDictionary *)callDictionary {
    struct item{
        enum state last;
        enum event event;
        enum state new;
    }
    tbl[] = {
        { idle, incomingCall, incoming},
        { idle, audioCall, audio},
        { idle, videoCall, video},
        { incoming, audioCall, audio},
        { incoming, videoCall, video},
        { incoming, clearCall, idle},
        { audio, videoCall, video},
        { audio, clearCall, idle},
        { video, audioCall, audio},
        { video, clearCall, idle}
    };
    
    enum state newstate = state;
    for( size_t i = 0; i < sizeof(tbl)/sizeof(*tbl); i++){
        if( state == tbl[i].last && event == tbl[i].event){
            newstate = tbl[i].new;
        }
    }
    if( newstate == state){ // no chnge
        DDLogDebug(@"No chnge EVENT-> %u",event );
        return;
    }
    state = newstate;

    DDLogDebug(@"EVENT-> %u",event );
    
    [[Show share] choseStateWithEvent:event CallDictionary:callDictionary];
}

- (void) addStatusObserver: (id) object{
    if(!self.statusObservers){
        self.statusObservers = [NSMutableSet new];
    }
    [self addObserver:object forKeyPath:kStatusKeyPath options:NSKeyValueObservingOptionInitial|NSKeyValueObservingOptionNew context:(__bridge void *)object];
    [self.statusObservers addObject: object];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context{
    if (context == (__bridge void *)self){
        if( [keyPath isEqualToString:kStatusKeyPath] ){
            NSString * label = nil;
            switch (self.statusSip) {
                case SipRegistrationOffline:
                    label = @"Offline";
                    break;
                case SipRegistrationOnline:
                    label = @"Online";
                    break;
                case SipRegistrationTalking:
                    label = @"Talking";
                    break;
                case SipRegistrationDND:
                    label = @"DND";
                    break;
                default:
                    break;
            }
            if( label){
                
            }
        }
    }
    else {
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
}


@end
