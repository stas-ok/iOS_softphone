//
//  VideoCallVC.m
//
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "VideoCallVC.h"
#import "AppDelegate.h"

@interface VideoCallVC () {
    NSDate *date;
    VideoCallVC *this;
}

@property (nonatomic, weak) NSTimer * timer;
@property (nonatomic, strong)UIView *video;
@property (nonatomic, strong)UIView *preview;

@end

@implementation VideoCallVC

#define DegreesToRadians(x) ((x) * M_PI / 180.0)


- (void) videoPreviewDelegate:(UIView *)videoPreview{
    XLog(@" previewRect: x = %f  y = %f  w = %f  h = %f",
               videoPreview.frame.origin.x,
               videoPreview.frame.origin.y,
               videoPreview.frame.size.width,
               videoPreview.frame.size.height);
    
    
    XLog(@" previewRect 1: x = %f  y = %f  w = %f  h = %f",
               self.videoPreview.frame.origin.x,
               self.videoPreview.frame.origin.y,
               self.videoPreview.frame.size.width,
               self.videoPreview.frame.size.height);
    
    //videoPreview.bounds = self.preview.frame;
    self.preview = videoPreview;
    if (![self.preview isDescendantOfView:self.videoPreview]){
        [self.videoPreview addSubview:self.preview];
    }
    
    self.videoPreviewBtn.frame = self.preview.frame;
    self.preview.hidden = !self.videoPreviewBtn.selected;
    
    //CGRect frame = self.videoPreviewBtn.frame;
   // self.preview.frame = self.videoPreview.frame;
   // [self.preview setContentMode:UIViewContentModeScaleAspectFill];
}

- (UIView *) setFrameVideoView:(UIView *)view {
    
    CGRect bounds = view.bounds;
    /* Resize it to fit width */
#if 1
    if (is_iPhone) {
        bounds = CGRectMake(0, 0, self.videoView.bounds.size.width +
                           self.videoView.bounds.size.width/4,
                           (self.videoView.bounds.size.height *
                            1.0* self.videoView.bounds.size.width /
                            self.videoView.bounds.size.width));
    }else{
        bounds = CGRectMake(0, 0, self.videoView.bounds.size.width,
                          self.videoView.bounds.size.height *
                              (1.0* self.videoView.bounds.size.width /
                            self.videoView.bounds.size.width));
    }
#else
    bounds = CGRectMake(0, 0, self.videoView.bounds.size.width,
                        self.videoView.bounds.size.height *
                        (1.0f * self.videoView.bounds.size.width /
                         self.videoView.bounds.size.width));
#endif
    
    view.bounds = bounds;
    /* Center it horizontally */
    view.center = CGPointMake(self.videoView.bounds.size.width/2.0,
                              self.videoView.bounds.size.height/2.0);
    return view;
}

- (void) videoViewDelegate:(UIView *)videoView{
    NSLog(@"VideoView %@", [NSThread isMainThread] ? @"YES" : @"NO");

    DDLogDebug(@"VideoView delegate rect: x = %f  y = %f  w = %f  h = %f",
               videoView.frame.origin.x,
               videoView.frame.origin.y,
               videoView.frame.size.width,
               videoView.frame.size.height);
    
   // self.video = videoView;
     self.video = [self setFrameVideoView:videoView];
    if (![self.video isDescendantOfView:self.videoView]){
        [self.videoView addSubview:self.video];
        
        // check this
        // [self.video setContentMode:UIViewContentModeScaleAspectFill];
    }
    
    DDLogDebug(@"VideoView frame is %f:%f, main view frame was: %f:%f",
               self.video.frame.size.height,
               self.video.frame.size.width,
               self.videoView.frame.size.height,
               self.videoView.frame.size.width);
}


static VideoCallVC * this;
- (void) viewDidLoad {
    [super viewDidLoad];
    // is presented must be set here, otherwise video will always be shown after first accept
    this = self;
    self.isVideoPresented = false;
    [self.videoWaiting startAnimating];
    self.videoPreviewBtn.backgroundColor = [UIColor clearColor];
    self.videoPreviewBtn.layer.borderColor = UIColor.grayColor.CGColor;
    self.videoPreviewBtn.layer.borderWidth = 1;
    
//    [[Sip instance] setTransmitVideo:true];
   
    
//    if (Sip.instance.isVideoCall)
//        [self.videoPreviewBtn setSelected:true];
//    else
//        [self.videoPreviewBtn setSelected:true];
//
    
    
    self.videoPreviewBtn.selected = Sip.instance.isTransmitVideo;

    // TODO: Fix UI for video view later
//    [[UIDevice currentDevice] beginGeneratingDeviceOrientationNotifications];
//    [[NSNotificationCenter defaultCenter]
//     addObserver:self selector:@selector(orientationChanged:)
//     name:UIDeviceOrientationDidChangeNotification
//     object:[UIDevice currentDevice]];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    NSString * callState = [self.callDictionary objectForKey:kCallDictionaryDialogState];
    if (self.timer == nil && [callState isEqualToString:@"SipCallStateConnected"] ) {
        _timer =  [NSTimer scheduledTimerWithTimeInterval:1
                                                   target:self
                                                 selector:@selector(onTimer:)
                                                 userInfo:nil
                                                  repeats:YES];
        
        [self onTimer:self.timer];
    }
}

- (BOOL)shouldAutorotate {
    return NO;
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    [[Sip instance] setDelegate:self];
    
    [[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    [[UIDevice currentDevice] setProximityMonitoringEnabled:NO];
    
//    if (![Sip instance].isTransmitVideo) {
//        self.videoPreviewBtn.selected = false;
//        [[Sip instance] onClikPreview:self.videoPreviewBtn];
//    }
//    else{
//        [[Sip instance] stopVideo];
//    }
    
    if (!isActive) {
        [self onStopVideo:self.stopVideoBtn];
    }
    
    [[Sip instance] toggleSpeaker:^(AudioControllerOutputs output, NSError *error) {
        if (!error) {
            switch (output) {
                case AudioControllerOutputSpeaker:
                    self.speak.selected = YES;
                    break;
                    
                default:
                    self.speak.selected = NO;
                    break;
            }
        }
        else {
            self.speak.selected = NO;
        }
    }];
}

// TODO: Fix UI for video view later
//- (void) orientationChanged:(NSNotification *)note
//{
//    UIDevice * device = note.object;
//    switch(device.orientation)
//    {
//        case UIDeviceOrientationPortrait: {
//            /* start special animation */
//            self.videoPreview.transform = CGAffineTransformMakeRotation(DegreesToRadians(0));
//            break;
//        }
//
//         case UIDeviceOrientationLandscapeRight: {
//            /* start special animation */
//            self.videoPreview.transform = CGAffineTransformMakeRotation(DegreesToRadians(90));
//            self.videoPreview.frame = CGRectMake(0, 0, self.videoPreview.frame.size.width, self.videoPreview.frame.size.height);
//            break;
//        }
//
//        case UIDeviceOrientationLandscapeLeft: {
//            self.videoPreview.transform = CGAffineTransformMakeRotation(DegreesToRadians(270));
//            self.videoPreview.frame = CGRectMake(0, 0, self.videoPreview.frame.size.width, self.videoPreview.frame.size.height);
//            break;
//        }
//
//        default:
//            break;
//    };
//}

- (void) onTimer: (NSTimer *) theTimer {
    
    NSDate *startTime = [self.callDictionary objectForKey:kCallDictionaryConnectTime];
    if(!startTime){
        NSAssert(startTime, @"Must know the time of connection");
    }
    if(startTime){
        NSTimeInterval duration = -[startTime timeIntervalSinceNow];
        if(duration){
            NSInteger hours = (NSInteger)floor( duration/3600.f);
            double remainder = duration - (hours*3600);
            NSInteger minutes = (NSInteger) floor( remainder/60.0f);
            NSInteger seconds = (NSInteger) round( remainder - (minutes*60));
            NSString * intervalString = @"";
            if( hours )
                intervalString = [ intervalString stringByAppendingFormat:@"%02ld:%02ld", (long)hours , (long)minutes];
            else
                intervalString = [ intervalString stringByAppendingFormat:@"%02ld:%02ld",  (long)seconds == 60 ? (long)minutes + 1 :
                                  (long)minutes, (long)seconds == 60 ? 00 : (long)seconds];
            
            self.durationLabel.text = intervalString;
        }
    }
}



- (void) viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [[NSNotificationCenter defaultCenter] removeObserver: self];
    [[UIApplication sharedApplication] setIdleTimerDisabled:false];
    [[UIDevice currentDevice] setProximityMonitoringEnabled:FALSE];
    if (_preview) {
        [_preview removeFromSuperview];
    }
}

- (void) viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    NSError * error = nil;
    AVAudioSession * session = [AVAudioSession sharedInstance];
    if(![session overrideOutputAudioPort:AVAudioSessionPortOverrideNone error: &error]){
        NSLog(@"Failed to override audio port");
        [self.speak setSelected:true];
    }else{
        [self.speak setSelected:false];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)onEndCall:(id)sender {
//    [[Sip instance] hangup:&error];
    NSError * error = nil;
       NSInteger callID = [self.callDictionary[kCallDictionaryCallID] integerValue];
       [[Sip instance] hangup:callID error:&error];
       
       
    if (error)
        DDLogDebug(@"\n\n Error -> %@", error);

}

- (IBAction)onStopVideo:(id)sender {
    
    NSError * error = nil;
    AVAudioSession * session = [AVAudioSession sharedInstance];
    if(![session overrideOutputAudioPort:AVAudioSessionPortOverrideNone error: &error]){
        NSLog(@"Failed to override audio port");
        [self.speak setSelected:true];
    }else{
        [self.speak setSelected:false];
    }
    
    [[Sip instance] stopVideo];

}

- (IBAction) onPreviewButtonTap:(id)sender {
    UIButton *btn = (UIButton *) sender;
    [[Sip instance] onClikPreview:sender];
    if (self.videoPreviewBtn.isSelected) {
        self.preview.hidden = false;
    }else{
        self.preview.hidden = true;
    }
    self.videoPreviewBtn.selected = !btn.selected;
}

- (IBAction)onMicrophoneMuteButtonTap:(id)sender {
    UIButton *btn = (UIButton *)sender;
    [[Sip instance] toggleMute:^(BOOL event, NSError *error) {
        self.micBtn.selected = !btn.selected;
    }];
    
}

- (IBAction)onSpeakButtonTap:(id)sender {
    
    [[Sip instance] toggleSpeaker:^(AudioControllerOutputs output, NSError *error) {
        if (error){
            NSLog(@"\n\n Error -> %@", error.localizedDescription);
            //            self.speak.selected = !button.selected;
        }else{
            switch (output) {
                case AudioControllerOutputSpeaker:
                    self.speak.selected = YES;
                    break;
                    
                default:
                    self.speak.selected = NO;
                    break;
            }
        }
    }];

 /*
    if (button.isSelected) {
        NSError * error = nil;
        AVAudioSession * session = [AVAudioSession sharedInstance];
        if(![session overrideOutputAudioPort:AVAudioSessionPortOverrideNone error: &error]){
            NSLog(@"Failed to override audio port");
            self.speak.selected = YES;
        }
        self.speak.selected = NO;
        
    }else{
        NSError * error = nil;
        AVAudioSession * session = [AVAudioSession sharedInstance];
        if(![session overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error: &error]){
            NSLog(@"Failed to override audio port");
            self.speak.selected = NO;
        }
        
        self.speak.selected = YES;
        
    }
  */
}

static int device = 1;
- (IBAction)onCameraSwitchButtonTap:(id)sender {
    DDLogDebug(@"\n\n device cap : %d\n\n", device);
    if (!self.videoPreviewBtn.selected) {
        return;
    }
    _videoCameraSwitch = (UIButton *) sender;
    if (_videoCameraSwitch ) {
        [[Sip instance] onCameraSwitch:sender];
        _videoCameraSwitch.selected = !_videoCameraSwitch.selected;

    }
}



@end

