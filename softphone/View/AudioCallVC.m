//
//  AudioCallVC.m
//  pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "AudioCallVC.h"
#import "AppDelegate.h"
#import "Tools.h"
#import "ContactsVC.h"
#import "Parsed.h"

@interface AudioCallVC () {

}

@property (nonatomic, strong) IBOutlet UITextField * textField;
@property (nonatomic, strong) IBOutlet UIButton * bn0;
@property (nonatomic, strong) IBOutlet UIButton * bn1;
@property (nonatomic, strong) IBOutlet UIButton * bn2;
@property (nonatomic, strong) IBOutlet UIButton * bn3;
@property (nonatomic, strong) IBOutlet UIButton * bn4;
@property (nonatomic, strong) IBOutlet UIButton * bn5;
@property (nonatomic, strong) IBOutlet UIButton * bn6;
@property (nonatomic, strong) IBOutlet UIButton * bn7;
@property (nonatomic, strong) IBOutlet UIButton * bn8;
@property (nonatomic, strong) IBOutlet UIButton * bn9;
@property (nonatomic, strong) IBOutlet UIButton * bnStar;
@property (nonatomic, strong) IBOutlet UIButton * bnMesh;
@property (nonatomic, strong) IBOutlet UIButton * bnHangup;
@property (nonatomic, strong) IBOutlet UIButton * bnHide;
@property (nonatomic, strong) AVAudioPlayer * audioPlayer;

- (IBAction)hideView:(id)sender;

@end

@implementation AudioCallVC {
    BOOL last_update_state;
    NSDate *date;
    dispatch_queue_t signalQualityQueue;
    NSObject* mutexLock;
//    SipAccount *account;
}

@synthesize callDictionary;
@synthesize audioTimeLabel = _audioTimeLabel;
@synthesize audioInfoLabel = _audioInfoLabel;

- (void) configureAppearance
{
    self.speakerBtn.layer.borderWidth =
    self.dtmfBtn.layer.borderWidth =
    self.contactsBtn.layer.borderWidth =
    self.micBtn.layer.borderWidth =
    self.videoCallBtn.layer.borderWidth =
    self.messageBtn.layer.borderWidth = .5f;
//    self.bn0.layer.borderWidth =
//    self.bn1.layer.borderWidth =
//    self.bn2.layer.borderWidth =
//    self.bn3.layer.borderWidth =
//    self.bn4.layer.borderWidth =
//    self.bn5.layer.borderWidth =
//    self.bn6.layer.borderWidth =
//    self.bn7.layer.borderWidth =
//    self.bn8.layer.borderWidth =
//    self.bn9.layer.borderWidth =
//    self.bnStar.layer.borderWidth =
//    self.bnMesh.layer.borderWidth = .5f;
    
    self.textField.layer.borderWidth = 1.0f;

    self.speakerBtn.layer.borderColor =
    self.dtmfBtn.layer.borderColor =
    self.contactsBtn.layer.borderColor =
    self.micBtn.layer.borderColor =
    self.videoCallBtn.layer.borderColor =
    self.messageBtn.layer.borderColor = [[StyleApp borderColor] CGColor];
    
    self.bnHangup.layer.cornerRadius =
    self.bnHide.layer.cornerRadius =
    self.endCallBtn.layer.cornerRadius = 5.0f;
    
    //    self.mainView.layer.cornerRadius = 10.f;
    //    self.mainView.layer.borderWidth = .5f;
    //    self.mainView.layer.borderColor = [self.mainView.backgroundColor CGColor];
    //
    //    self.additionalView.layer.cornerRadius = 10.f;
    //    self.additionalView.layer.borderWidth = .5f;
    //    self.additionalView.layer.borderColor = [self.mainView.backgroundColor CGColor];
    
    
        self.textField.layer.borderColor = [[StyleApp borderColor] CGColor];
//        self.bn0.layer.borderColor =
//        self.bn1.layer.borderColor =
//        self.bn2.layer.borderColor =
//        self.bn3.layer.borderColor =
//        self.bn4.layer.borderColor =
//        self.bn5.layer.borderColor =
//        self.bn6.layer.borderColor =
//        self.bn7.layer.borderColor =
//        self.bn8.layer.borderColor =
//        self.bn9.layer.borderColor =
//        self.bnStar.layer.borderColor =
//        self.bnMesh.layer.borderColor = [[StyleApp borderColor] CGColor];

}


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    signalQualityQueue = dispatch_queue_create("ru.rt.softphone.signalQualityQueue", NULL);
    mutexLock = [[NSObject alloc] init];
    [self.timeView setHidden:YES];
    [self.outCallView setHidden:NO];
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(onCallAction:)
                                               name:kCallChangedNotification
                                             object:nil];
    
    
    
    [self.view setBackgroundColor:UIColor.clearColor];
    
    self.audioInfoLabel.text = NSLocalizedString(@"SettingConnection", @"SettingConnection");
    self.audioTitleLabel.text = @"";
    self.audioDetailsLabel.text = @"";
    self.audioTimeLabel.text = @"";
    

    [self configureAppearance];
    [self presetStyle];
    
    if (isNeedVideo) {
        self.videoCallBtn.hidden = NO;
    }else{
        self.videoCallBtn.hidden = YES;
    }
    
    // initial value
    UIImage* image = [UIImage imageNamed:@"Signal_quality_Excellent"];
    [self.signalQualityImageView setImage:image];
}

- (void) onCallAction:(NSNotification *) notif {
    DDLogDebug(@"\n\n\n onCallAction | %@ \n\n\n \n",notif);

    dispatch_async(dispatch_get_main_queue(), ^{
        self.callDictionary = notif.object;
        [self updateCall];
    });
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(onNetworkChannelQuality:)
                                               name:kNetworkChannelQuality
                                             object:nil];
    
    if (is_iPad){
        [self.speakerBtn setSelected:YES];
    }
   
}

- (void) viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    [[UIDevice currentDevice] setProximityMonitoringEnabled:YES];
    [self updateCall];

}

- (void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
}

- (void) viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    
    [[UIDevice currentDevice] setProximityMonitoringEnabled: NO];
    [[NSNotificationCenter defaultCenter] removeObserver: self];
    
    //_call = nil;
    date = nil;
    if (_timer.isValid)
        [_timer invalidate];
    
   self.timer = nil;
}

- (void) presetStyle {
    
    self.dialerView.layer.cornerRadius = 10;
    
    self.textField.layer.cornerRadius = 8;
    self.textField.textColor = [UIColor blackColor];
    
    [self.audioInfoLabel setTextColor:StyleApp.defaultTextColor];
    [self.audioTitleLabel setTextColor:StyleApp.defaultTextColor];
    [self.audioDetailsLabel setTextColor:StyleApp.defaultTextColor];
    [self.audioTimeLabel setTextColor:StyleApp.defaultTextColor];
    [self.audioCallView setBackgroundColor:StyleApp.navigationColor];
    [self.warningLabel setTextColor:StyleApp.defaultTextColor];
    [self.dialerView setBackgroundColor:StyleApp.navigationColor];
    // dialer view buttons
    // rewrite this to something more elegant later
    [self.bn0 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn1 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn2 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn3 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn4 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn5 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn6 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn7 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn8 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bn9 setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bnMesh setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.bnStar setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
}

- (void) updateCall {
    
    self.callDictionary = AppDelegate.shared.voip.callDict;
    DDLogDebug(@"\n\n\n updateCall | %@ \n\n\n \n",self.callDictionary);

    NSString *callState = [self.callDictionary objectForKey:kCallDictionaryDirection];

    self.micBtn.selected = [self.callDictionary[@"Mic"] boolValue];
    int state = [self.callDictionary[kCallDictionaryState] intValue];
    
    Parsed *parsed = [Parsed new];
    if ([parsed parsedCallDictionary:self.callDictionary]) {
        if (parsed.incoming) {
            self.audioInfoLabel.text = NSLocalizedString(@"Incoming call", @"Incoming call");
            if (state == 5){
                [self.timeView setHidden:NO];
                [self.outCallView setHidden:YES];
            }else{
                [self.outCallView setHidden:YES];
            }
        }else{
            self.audioInfoLabel.text = NSLocalizedString(@"OutgoingCall", @"OutgoingCall");
            if (state == 5 || state == 6){
                [self.timeView setHidden:NO];
                [self.outCallView setHidden:YES];
            }else{
                self.audioInfoLabel.text = NSLocalizedString(@"CallStatusRinging", @"CallStatusRinging");
                [self.outCallView setHidden:NO];
            }
        }
        self.audioTitleLabel.text = parsed.displayName;
        self.audioDetailsLabel.text = parsed.displayAddress;
    }
    
    callState = [self.callDictionary objectForKey:kCallDictionaryDialogState];
    if (self.timer == nil && [callState isEqualToString:@"SipCallStateConnected"] ) {
        self.audioInfoLabel.text = NSLocalizedString(@"Conversation", @"Conversation");
        [self.timeView setHidden:NO];
        [self.outCallView setHidden:YES];
            self.timer =  [NSTimer scheduledTimerWithTimeInterval:1
                                                           target:self
                                                         selector:@selector(onTimer:)
                                                         userInfo:nil
                                                          repeats:YES];

            [self onTimer:self.timer ];
    }
}

- (void) onTimer: (NSTimer *) theTimer  {
    [self.outCallView setHidden:YES];
    NSDate *startTime = [self.callDictionary objectForKey:kCallDictionaryConnectTime];
    if(!startTime){
        NSAssert(startTime, @"Must know the time of connection");
    }

    if(startTime){
        [self.timeView setHidden:false];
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
                self.audioTimeLabel.text = intervalString;
        }
    }else{
        DDLogDebug(@"\n\n\n NO start time \n\n\n ");
    }
    
    // Handle signal quality here
}

/////////////////////////////////////////////////////////////////////////////////////////////
// R-Factor: A value derived from metrics such as latency, jitter, and packet loss per ITU‑T Recommendation G.107, the R-Factor value helps you quickly assess the quality-of-experience for VoIP calls on your network. Typical scores range from 50 (bad) to 90 (excellent).
// MOS: A value are derived from the R-Factor per ITU‑T Recommendation G.10 which measures VoIP call quality. PacketShaper measures MOS using a scale of 10-50. To convert to a standard MOS score (which uses a scale of 1-5), divide the PacketShaper MOS value by 10.
/////////////////////////////////////////////////////////////////////////////////////////////
- (void) onNetworkChannelQuality:(NSNotification *)notif{
   // DDLogDebug(@"\n\n onNetworkChannelQuality | %@ \n\n\n \n",notif);
    
    NSDictionary *dict = notif.object;
    NSString *quality = dict[@"Quality"];
    UIImage *image;
    
    if ([quality isEqualToString:@"Excellent"]) {
        image = [UIImage imageNamed:@"Signal_quality_Excellent"];
        self.mosLabel.textColor = StyleApp.greenColor;
        self.rFactorLabel.textColor = StyleApp.greenColor;
    }else if ([quality isEqualToString:@"Good"]){
        image = [UIImage imageNamed:@"Signal_quality_Good"];
        self.mosLabel.textColor = StyleApp.yellowColorApp;
        self.rFactorLabel.textColor = StyleApp.yellowColorApp;
    }else if ([quality isEqualToString:@"Moderate"]){
        self.mosLabel.textColor = StyleApp.yellowColorApp;
        self.rFactorLabel.textColor = StyleApp.yellowColorApp;
        image = [UIImage imageNamed:@"Signal_quality_Moderate"];
    }else if ([quality isEqualToString:@"Poor"]){
        self.mosLabel.textColor = StyleApp.redColorApp;
        self.rFactorLabel.textColor = StyleApp.redColorApp;
        image = [UIImage imageNamed:@"Signal_quality_Poor"];
    }else if ([quality isEqualToString:@"Bad"]){
        self.mosLabel.textColor = StyleApp.redColorApp;
        self.rFactorLabel.textColor = StyleApp.redColorApp;
        
        image = [UIImage imageNamed:@"Signal_quality_Bad"];
    }
    
    if (isDebug) {
        float mosFloat = [dict[@"MOS"] floatValue];
        float rFactorFloat = [dict[@"R-factor"] floatValue];
        self.mosLabel.text = [NSString stringWithFormat:@"Mos: %.02f", mosFloat];
        self.rFactorLabel.text = [NSString stringWithFormat:@"R-factor: %.02f", rFactorFloat];
        
        if (self.callDictionary){
            UILabel *codecLabel = [[UILabel alloc] initWithFrame:CGRectMake(100, 0, 100, 40)];
            codecLabel.text = self.callDictionary[@"CallDictionaryAudioCodec"];
            codecLabel.textColor = [UIColor whiteColor];
            codecLabel.shadowColor = [UIColor redColor];
            codecLabel.shadowOffset = CGSizeMake(0.5f, 0.5f);
            [self.view addSubview:codecLabel];
        }
    }
    
    [self.signalQualityImageView setImage:image];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


- (IBAction)onEndCall:(id)sender {

   // [[Sip instance] hangup:&error];
    NSError * error = nil;
       NSInteger callID = [self.callDictionary[kCallDictionaryCallID] integerValue];
       [[Sip instance] hangup:callID error:&error];
       
       
    if (error)
        DDLogDebug(@"\n\n Error -> %@", error);
    else{
        [self.endCallBtn setAlpha:0.5f];
    }
}

- (IBAction)onSpeakerButtonTap:(id)sender {
    [[Sip instance] toggleSpeaker:^(AudioControllerOutputs output, NSError *error) {
        if (error)
            NSLog(@"\n\n Error -> %@", error.localizedDescription);
        else {
            // self.speakerBtn.selected = !self.speakerBtn.selected;
            switch (output) {
                case AudioControllerOutputSpeaker:
                    self.speakerBtn.selected = YES;
                    break;
                    
                default:
                    self.speakerBtn.selected = NO;
                    break;
            }
        }
    }];
}

- (IBAction)onMicrophoneButtonTap:(id)sender {
    UIButton *button = (UIButton *)sender;
    [[Sip instance] toggleMute:^(BOOL event, NSError *error) {
        if (error)
            NSLog(@"\n\n Error -> %@", error.localizedDescription);
        else
            button.selected = !self.micBtn.selected;
    }];
}

- (IBAction)onVideoButtonTap:(id)sender {
    NSString *schema = self.callDictionary[kCallDictionaryScheme];
    NSString *callState = self.callDictionary[kCallDictionaryDialogState];
    if ([schema isEqualToString:kSchemeTel]) {
        self.warningView.hidden = NO;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                     (int64_t)(7 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
                           self.warningView.hidden = YES;
                       });
    }else{
        if ([callState isEqualToString:@"SipCallStateConnected"]){
            [[Sip instance] onVideoClick];
            self.videoCallBtn.selected = true;
        }
    }
}


- (IBAction)onDtmfClik:(id)sender {
    DDLogDebug(@"show dtmf ");
    _textField.text = @"";
    CGRect dialpadRect = self.dialerView.frame;
    CGPoint origin = [self.view convertPoint:CGPointZero fromView:self.speakerBtn];
    CGSize size = self.dialerView.superview.frame.size;
    dialpadRect.origin.y = origin.y;
    dialpadRect.size.height = size.height - dialpadRect.origin.y ;
    if( [[[UIDevice currentDevice] systemVersion] floatValue] >=7) {
        dialpadRect.origin.y -= 40;
        dialpadRect.size.height -= 20;
    }
    [UIView animateWithDuration:0.5f animations:^{
        self.dialerView.frame = dialpadRect;
        self.dialerView.hidden = NO;
    }];
}

- (IBAction)numberDown:(id)sender {
    if ([self.bn0 isEqual:sender]) {
        [self playDtmf:@"0"];
        [self setImputText:@"0"];
    }else if ([self.bn1 isEqual:sender]) {
        [self playDtmf:@"1"];
        [self setImputText:@"1"];
    }else if ([self.bn2 isEqual:sender]) {
        [self playDtmf:@"2"];
        [self setImputText:@"2"];
    }else if ([self.bn3 isEqual:sender]) {
        [self playDtmf:@"3"];
        [self setImputText:@"3"];
    }else if ([self.bn4 isEqual:sender]) {
        [self playDtmf:@"4"];
        [self setImputText:@"4"];
    }else if ([self.bn5 isEqual:sender]) {
        [self playDtmf:@"5"];
        [self setImputText:@"5"];
    }else if ([self.bn6 isEqual:sender]) {
        [self playDtmf:@"6"];
        [self setImputText:@"6"];
    }else if ([self.bn7 isEqual:sender]) {
        [self playDtmf:@"7"];
        [self setImputText:@"7"];
    }else if ([self.bn8 isEqual:sender]) {
        [self playDtmf:@"8"];
        [self setImputText:@"8"];
    }else if ([self.bn9 isEqual:sender]) {
        [self playDtmf:@"9"];
        [self setImputText:@"9"];
    }else if ([self.bnStar isEqual:sender]) {
        [self playDtmf:@"*"];
        [self setImputText:@"*"];
    }else if ([self.bnMesh isEqual:sender]) {
        [self playDtmf:@"#"];
        [self setImputText:@"#"];
    }
}

- (void) setImputText:(NSString *)imput{
    NSString *old = _textField.text;
    self.textField.text = [NSString stringWithFormat:@"%@%@", old, imput];
    [[Sip instance] sendDTMF:imput handler:^(NSError *error) {
        if (error) DDLogDebug(@"DTMF error : %@",error.localizedDescription);
    }];
}



- (void) playDtmf: (NSString *) symbol {
    NSString * fileName = nil;
    if( [symbol isEqualToString:@"0" ]){
        fileName = @"DTMF0";
    } else if ([symbol isEqualToString:@"1"]) {
        fileName = @"DTMF1";
    } else if ([symbol isEqualToString:@"2"]) {
        fileName = @"DTMF2";
    } else if ([symbol isEqualToString:@"3"]) {
        fileName = @"DTMF3";
    } else if ([symbol isEqualToString:@"4"]) {
        fileName = @"DTMF4";
    } else if ([symbol isEqualToString:@"5"]) {
        fileName = @"DTMF5";
    } else if ([symbol isEqualToString:@"6"]) {
        fileName = @"DTMF6";
    } else if ([symbol isEqualToString:@"7"]) {
        fileName = @"DTMF7";
    } else if ([symbol isEqualToString:@"8"]) {
        fileName = @"DTMF8";
    } else if ([symbol isEqualToString:@"9"]) {
        fileName = @"DTMF9";
    } else if ([symbol isEqualToString:@"*"]) {
        fileName = @"DTMFS";
    } else if ([symbol isEqualToString:@"#"]) {
        fileName = @"DTMFH";
    }
    NSURL * url = [[NSBundle mainBundle] URLForResource:fileName withExtension:@"wav"];
    NSError * error = nil;
    self.audioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
    [self.audioPlayer play];
}

- (IBAction)hideView:(id)sender {
    CGRect dialpadRect = self.dialerView.frame;
    dialpadRect.origin.y = self.view.bounds.size.height;
    [UIView animateWithDuration:0.5f animations:^{
        self.dialerView.frame = dialpadRect;
        self.dialerView.hidden = YES;
        
    }];
}

- (IBAction)onContactClik:(id)sender {
    [self showContactsSheet:self];
}

- (void) showContactsSheet: (UIViewController *) parentController{
    ContactsVC * vc = (ContactsVC *) [parentController.storyboard instantiateViewControllerWithIdentifier:@"ContactsVC"];
    vc.inCallMode = YES;
    UINavigationController * newNavController = [[UINavigationController alloc] initWithRootViewController:vc];
    newNavController.navigationBar.backgroundColor = [StyleApp greenColor];
    if( [UINavigationBar instancesRespondToSelector:@selector(barTintColor)])
    {
        newNavController.navigationBar.barTintColor = [StyleApp greenColor];
        newNavController.navigationBar.translucent = NO;
    }
    [parentController presentViewController:newNavController animated:YES completion:nil];
}

- (IBAction)onMessageClik:(id)sender {
}


@end


