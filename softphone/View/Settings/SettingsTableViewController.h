//
//  SettingsTableViewController.h
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//
#import <Voip-sdk-ios/Constants-voip.h>

#import <UIKit/UIKit.h>
#import "StatusChangeButton.h"
#import "AccountModel.h"
#import "SettingsPresenter.h"
#import "TablePresenter.h"

@interface SettingsTableViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet StatusChangeButton *buttonStatusChange;
@property (weak, nonatomic) IBOutlet UILabel *labelVoiceMail;
@property (weak, nonatomic) IBOutlet UILabel *labelVoiceMailSubtitle;
@property (weak, nonatomic) IBOutlet UILabel *labelAccount;
@property (weak, nonatomic) IBOutlet UILabel *labelAccountSubtitle;
@property (weak, nonatomic) IBOutlet UILabel *labelIncomingCalls;
@property (weak, nonatomic) IBOutlet UILabel *labelVideoQuality;
@property (weak, nonatomic) IBOutlet UILabel *labelAdvancedSettings;
@property (weak, nonatomic) IBOutlet UILabel *labelAbout;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableViewWidthConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftTableViewOffsetConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightTableViewOffsetConstraint;

@end
