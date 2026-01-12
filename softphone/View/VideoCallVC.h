//
//  VideoCallVC.h
//  swig-pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AddressBook/AddressBook.h>
#import <AudioToolbox/AudioToolbox.h>
#import <OpenGLES/EAGL.h>
#import <OpenGLES/EAGLDrawable.h>
#import <OpenGLES/EAGLIOSurface.h>
#import <QuartzCore/CAAnimation.h>
#import <QuartzCore/QuartzCore.h>
#import <UserNotifications/UserNotifications.h>
//#import "UIDevice+Hardware.h"

@class VideoView;

@interface VideoCallVC : UIViewController<UIGestureRecognizerDelegate, VideoeEndpointDelegate> {
    UITapGestureRecognizer *singleFingerTap;
    BOOL videoHidden;
}

@property (nonatomic, strong) NSDictionary *callDictionary;
@property (nonatomic) UIDeviceOrientation orientation;
@property (nonatomic)BOOL isVideoPresented;

@property(nonatomic, strong) IBOutlet UIView *videoView;
@property(nonatomic, strong) IBOutlet UIView *videoPreview;

@property (weak, nonatomic) IBOutlet UIButton *micBtn;
@property (weak, nonatomic) IBOutlet UIButton *speak;
@property (weak, nonatomic) IBOutlet UIButton *videoPreviewBtn;
@property (weak, nonatomic) IBOutlet UIButton *stopVideoBtn;

@property(nonatomic, strong) IBOutlet UIView *videoGroup;

@property(nonatomic, strong) IBOutlet UIButton *videoCameraSwitch;
@property (weak, nonatomic) IBOutlet UILabel *durationLabel;
@property(nonatomic, strong) IBOutlet UIActivityIndicatorView *videoWaiting;

@property (weak, nonatomic) IBOutlet UIButton *endCall;


- (IBAction)onPreviewButtonTap:(id)sender;
- (IBAction)onMicrophoneMuteButtonTap:(id)sender;
- (IBAction)onSpeakButtonTap:(id)sender;

- (IBAction)onCameraSwitchButtonTap:(id)sender;
- (IBAction)onEndCall:(id)sender;
- (IBAction)onStopVideo:(id)sender;

@property (weak, nonatomic) IBOutlet UIImageView *videoQualityImageView;

@end
