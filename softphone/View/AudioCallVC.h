//
//  AudioCallVC.h
//  swig-pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>


@interface AudioCallVC : UIViewController

@property (nonatomic, copy) NSDictionary * callDictionary;
@property (nonatomic, strong) NSTimer * timer;
@property (nonatomic, strong) NSTimer * signalQualityTimer;
@property (weak, nonatomic) IBOutlet UIView *timeView;
@property (weak, nonatomic) IBOutlet UIImageView *outCallView;
@property (weak, nonatomic) IBOutlet UILabel *audioInfoLabel;
@property (weak, nonatomic) IBOutlet UILabel *audioTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *audioDetailsLabel;
@property (weak, nonatomic) IBOutlet UILabel *audioTimeLabel;

@property (weak, nonatomic) IBOutlet UIButton *endCallBtn;
@property (weak, nonatomic) IBOutlet UIButton *speakerBtn;
@property (weak, nonatomic) IBOutlet UIButton *micBtn;
@property (weak, nonatomic) IBOutlet UIButton *dtmfBtn;
@property (weak, nonatomic) IBOutlet UIButton *videoCallBtn;
@property (weak, nonatomic) IBOutlet UIButton *contactsBtn;
@property (weak, nonatomic) IBOutlet UIButton *messageBtn;
@property (weak, nonatomic) IBOutlet UIView *dialerView;
@property (weak, nonatomic) IBOutlet UIView *warningView;
@property (weak, nonatomic) IBOutlet UIView *audioCallView;
@property (weak, nonatomic) IBOutlet UILabel *warningLabel;

- (IBAction)onEndCall:(id)sender;
- (IBAction)onSpeakerButtonTap:(id)sender;
- (IBAction)onMicrophoneButtonTap:(id)sender;
- (IBAction)onVideoButtonTap:(id)sender;
- (IBAction)onDtmfClik:(id)sender;
- (IBAction)onContactClik:(id)sender;
- (IBAction)onMessageClik:(id)sender;
@property (weak, nonatomic) IBOutlet UIImageView *signalQualityImageView;
@property (weak, nonatomic) IBOutlet UILabel *mosLabel;
@property (weak, nonatomic) IBOutlet UILabel *rFactorLabel;

@end
