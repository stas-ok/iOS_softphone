//
//  IncomingCallVC.m
//  swig-pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "IncomingCallVC.h"
#import "AppDelegate.h"
#import "StyleApp.h"
#import "Parsed.h"

static NSString * const kCallDictionaryKeyPath = @"callDictionary";
@interface IncomingCallVC (){

}


@end

@implementation IncomingCallVC
@synthesize buttonHangup;
@synthesize buttonAudio;
@synthesize buttonVideo;
@synthesize labelDetail;
@synthesize labelContact;
@synthesize callDictionary;


- (void) configureAppearance
{
    self.view.layer.borderWidth = 1.0f;
    self.view.layer.borderColor = [self.view.backgroundColor CGColor];
    
    self.buttonHangup.layer.borderWidth =
    self.buttonAudio.layer.borderWidth =
    self.buttonVideo.layer.borderWidth = .5f;
    
    self.buttonHangup.layer.borderColor =
    self.buttonAudio.layer.borderColor =
    self.buttonVideo.layer.borderColor = [[StyleApp borderColor] CGColor];
    
}


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.labelContact.text = @"";
    self.labelDetail.text = @"";
    [self configureAppearance];
    
    
    // Do any additional setup after loading the view.
   // [self addObserver:self forKeyPath:kCallDictionaryKeyPath options:NSKeyValueObservingOptionInitial|NSKeyValueObservingOptionNew context:nil];
    
}

- (void) viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self updateViewWithCallDictionary];
    

}

- (void) viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];

}

- (void) dealloc {
    //[self removeObserver:self forKeyPath:kCallDictionaryKeyPath];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    if ( [keyPath isEqualToString:kCallDictionaryKeyPath] ){
        [self updateViewWithCallDictionary];
        [self.view setNeedsDisplay];
    } else {
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
}

- (void) didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


- (void) updateViewWithCallDictionary {
    DDLogDebug(@"\n\n Incoming self.callDictionary: %@ \n\n",self.callDictionary);

    Parsed *parsed = [Parsed new];
    if ([parsed parsedCallDictionary:self.callDictionary]) {
        self.labelContact.text = parsed.displayName;
        self.labelDetail.text = parsed.displayAddress;
        
#if 1
        if( !parsed.hashStreamVideo ){
            self.buttonVideo.hidden = YES;
            CGSize viewSize = self.view.bounds.size;
            CGRect frameAudioButton = self.buttonAudio.frame;
            CGRect frameHangupButton = self.buttonHangup.frame;
            
            frameAudioButton.origin.x = 0;
            frameHangupButton.origin.x =
            frameAudioButton.size.width =
            frameHangupButton.size.width = viewSize.width/2;
            
            self.buttonAudio.frame = frameAudioButton;
            self.buttonHangup.frame = frameHangupButton;
        }
        else {
            self.buttonVideo.hidden = NO;
            CGSize viewSize = self.view.bounds.size;
            CGRect frameVideoButton = self.buttonVideo.frame;
            CGRect frameAudioButton = self.buttonAudio.frame;
            CGRect frameHangupButton = self.buttonHangup.frame;
            
            frameVideoButton.size.width =
            frameAudioButton.size.width =
            frameHangupButton.size.width = viewSize.width/3;
            
            frameVideoButton.origin.x = 0;
            frameAudioButton.origin.x = frameVideoButton.size.width;
            frameHangupButton.origin.x = frameAudioButton.origin.x + frameAudioButton.size.width;
            
            self.buttonVideo.frame = frameVideoButton;
            self.buttonAudio.frame = frameAudioButton;
            self.buttonHangup.frame = frameHangupButton;
        }
#endif
    }
}

- (IBAction)onClick:(id)sender    {
    NSInteger callID = [self.callDictionary[kCallDictionaryCallID] integerValue];

    if( sender == self.buttonVideo)  {
        [[Sip instance] answerVideoCall:^(NSError *error) {
            if (error)
                DDLogDebug(@" answerVideoCall error %@", error.localizedDescription);
        }];
    }
    else if( sender == self.buttonAudio){
        [Sip.instance answerCall:callID handler:^(NSError *error) {
            if (error)
                DDLogDebug(@"\n\n Error -> %@", error);
            else{
                DDLogDebug(@"\n\n answer -> %ld", (long)callID);
            }
        }];
    }
    else if( sender == self.buttonHangup){
        NSError *error = nil;
           [[Sip instance] hangup:callID error:&error];
           if (error)
               DDLogDebug(@"\n\n Error -> %@", error);
           else{
               DDLogDebug(@"\n\n hangup -> %ld", (long)callID);
           }
    }
}

@end
