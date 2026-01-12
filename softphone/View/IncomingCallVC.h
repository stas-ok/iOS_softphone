//
//  IncomingCallVC.h
//  swig-pjsip
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "StyleApp.h"
#import "Parsed.h"

@interface IncomingCallVC : UIViewController

@property (nonatomic, weak) IBOutlet UIButton * buttonHangup;
@property (nonatomic, weak) IBOutlet UIButton * buttonAudio;
@property (nonatomic, weak) IBOutlet UIButton * buttonVideo;
@property (nonatomic, weak) IBOutlet UILabel  * labelDetail;
@property (nonatomic, weak) IBOutlet UILabel  * labelContact;
@property (nonatomic, copy) NSDictionary * callDictionary;
- (IBAction)onClick:(id)sender;

@end
