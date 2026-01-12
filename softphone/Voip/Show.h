//
//  Show.h
//  Svetaphone-ios
//
//  Created by Stas Okunskiy on 10.04.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import "AppDelegate.h"
#import "AnimationOperation.h"
#import "Voip.h"
#import "IncomingCallVC.h"
#import "AudioCallVC.h"
//#import "AudioConfCallVC.h"
#import "VideoCallVC.h"
#import "LoginViewController.h"
#import "WelcomePageViewController.h"

#import <Foundation/Foundation.h>
#import <CallKit/CallKit.h>
#import <CallKit/CXCall.h>
#import <CallKit/CXCallObserver.h>

#import <Contacts/Contacts.h>
#import <Foundation/Foundation.h>

//typedef NS_ENUM(NSInteger, CallActionTypeCallKit) {
//    CallKitActionTypeStart,
//    CallKitActionTypeEnd,
//    CallKitActionTypeAnswer,
//    CallKitActionTypeMute,
//    CallKitActionTypeHeld
//};
//
//typedef NS_ENUM(NSInteger, CallStateCallKit) {
//    CallKitStatePending,
//    CallKitStateConnecting,
//    CallKitStateConnected,
//    CallKitStateEnded,
//    CallKitStateEndedWithFailure,
//    CallKitStateEndedUnanswered
//};

typedef NS_ENUM(NSInteger, CallActionType) {
    CallActionTypeStart,
    CallActionTypeEnd,
    CallActionTypeAnswer,
    CallActionTypeMute,
    CallActionTypeHeld
};

typedef NS_ENUM(NSInteger, CallState) {
    CallStatePending,
    CallStateConnecting,
    CallStateConnected,
    CallStateEnded,
    CallStateEndedWithFailure,
    CallStateEndedUnanswered
};

typedef void(^CallKitManagerCompletion)(NSError * error);
API_AVAILABLE(ios(10.0))
typedef void(^CallKitActionNotificationBlock)(CXCallAction * action, CallActionType actionType);

@protocol CallProtocol <NSObject>

- (NSDictionary *)callDictory;
- (NSString *)displayName;
- (NSString *)phoneNumber;

@end



typedef void(^CallKitManagerCompletion)(NSError * error);
API_AVAILABLE(ios(10.0))
typedef void(^CallKitActionNotificationBlock)(CXCallAction * action, CallActionType actionType);


/*--- CallKitManager---*/

typedef void(^ActionBlock)(void);
typedef void(^ActionBlockIsIgnored)(BOOL isIgnored);

@interface Show : NSObject <CallProtocol, CXCallObserverDelegate>

@property (nonatomic)BOOL youCanMakeCall;
@property (strong, nonatomic) NSDictionary   *callDict;
@property (nonatomic, strong) IncomingCallVC *incomingCallVC;
// @property (nonatomic, strong) AudioConfCallVC *audioCallVC;



@property (nonatomic, strong) AudioCallVC *audioCallVC;
@property (nonatomic, strong) VideoCallVC *videoCallVC;

#pragma CallKit
@property (nonatomic, strong) NSUUID *uuid;
@property (nonatomic, strong) NSMutableArray *callsUUIDS;
@property (nonatomic, strong) dispatch_queue_t completionQueue; // Default to mainQueue
@property (nonatomic, strong) CXCallObserver *callObserver;
@property (nonatomic, strong) CXProvider *provider;
@property (nonatomic, strong) CXCallController *callController;
@property (nonatomic, strong) NSMutableDictionary *callsUUIDSDic;

@property (nonatomic) BOOL isAnswerCall;
@property (nonatomic) BOOL isEndCall;


+ (Show *) share ;

- (void) goToWelcomeView;
- (void) goToSoftphone;
- (void) showRootController;
- (void) showStatusChange;
- (void) hideAccountEditView;
- (BOOL) isOnAddObserver;



#pragma mark - Alert
- (void) showAlert:(NSString *)message;
- (void) showAlert:(NSString *)message withTitle:(NSString *)title buttons:(NSArray *)buttons;

#pragma mark - All Call Operation
- (void) incomingCall:(NSDictionary *)dic;

- (AnimationOperation *) clearCallOperation:(NSDictionary *)callDic;
- (AnimationOperation *) hideVideoOperation;
- (AnimationOperation *) hideAudioOperation;
- (AnimationOperation *) hideIncomingCallOperation;
- (AnimationOperation *) showIncomingCallOperation:(NSDictionary *)callcallDic;
- (AnimationOperation *) showVideoOperation:(NSDictionary *)callDic;
- (AnimationOperation *) showAudioOperation:(NSDictionary *)callDic;

- (void) choseStateWithEvent:(int)event CallDictionary:(NSDictionary *)callDic;


// @end




//API_AVAILABLE(ios(10.0))
//@interface CallKitManager : NSObject <CXCallObserverDelegate>



// + (CallKitManager *) sharedInstance;

- (void) terminate;
- (void) removeTimerCallEnd;

- (void)setupWithAppName:(NSString *)appName supportsVideo:(BOOL)supportsVideo actionNotificationBlock:(CallKitActionNotificationBlock)actionNotificationBlock;

- (NSUUID *) reportIncomingCall:(NSString *)from; // to:(NSUUID *)uuid ;
- (NSUUID *)reportIncomingCallWithContact:(id<CallProtocol>)contact completion:(CallKitManagerCompletion)completion;
- (NSUUID *)reportOutgoingCallWithContact:(id<CallProtocol>)contact completion:(CallKitManagerCompletion)completion;

- (void) updateCall:(NSUUID *)callUUID state:(CallState)state;

- (void)mute:(BOOL)mute callUUID:(NSUUID *)callUUID completion:(CallKitManagerCompletion)completion;
- (void)hold:(BOOL)hold callUUID:(NSUUID *)callUUID completion:(CallKitManagerCompletion)completion;
- (void)endCall:(NSDictionary*) params completion:(CallKitManagerCompletion)completion;

@end
// NS_ASSUME_NONNULL_END
