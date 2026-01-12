//
//  DialerVC.h
//
//
//  Created by Stas Okunskiy on 24.08.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MessageUI/MessageUI.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreData/CoreData.h>
#import "FetchedResultsManager.h"
#import "TextFieldTint.h"
#import "CommonTableViewCell.h"
#import "HistoryPresenter.h"
#import "TabBarController.h"

@interface DialerVC : UIViewController <UITextFieldDelegate,
UITableViewDelegate,
UITableViewDataSource,
MFMailComposeViewControllerDelegate>

-(void) setTextFieldValue: (NSString *) text;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *bottomViewHeight;
@property double oldBottomViewConstraint;
@property (strong, nonatomic) IBOutlet UIView *mainView;
@property (weak, nonatomic) IBOutlet UILabel *plusLabel;
@property Vcard* activeVCard;
- (IBAction)videoCallButtonTap:(UIButton *)sender;
- (IBAction)audioCallButtonTap:(UIButton *)sender;


@end
