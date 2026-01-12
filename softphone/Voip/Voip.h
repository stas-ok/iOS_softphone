//
//  Voip.h
//  softphone
//
//  Created by Stas Okunskiy on 13.08.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

enum SipRegistrationStatus {
    SipRegistrationOffline,
    SipRegistrationOnline,
    SipRegistrationDND,
    SipRegistrationTalking
};

enum event{
    clearCall,
    audioCall,
    videoCall,
    incomingCall,
};

@interface Voip : NSObject {
    enum state{
        idle,
        audio,
        video,
        incoming
    }state;
}

@property (nonatomic, readonly) enum SipRegistrationStatus statusSip;
@property (nonatomic, strong) NSMutableArray *statusCalls;
@property (nonatomic, strong) NSDictionary *callDict;

// @property (nonatomic, strong) CallKitManager *callKit API_AVAILABLE(ios(10.0));

@property (nonatomic) BOOL isCall;

- (BOOL) runSip;

- (void) addStatusObserver:(id)object;

- (void) makeCall:(NSString *)uri withVideo:(BOOL)isVideo;
- (void) answerCall:(NSDictionary *)dic;
- (void) endCall:(NSDictionary *)dic;

- (void) switchStateWithEvent: (enum event) event CallDictionary:(NSDictionary *)callDictionary;
- (void) setupCodec;

@end
