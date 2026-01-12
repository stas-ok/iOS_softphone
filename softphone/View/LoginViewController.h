//
//  LoginViewController.h
//  softphone
//
//  Created by Anton Shavarin on 31/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "EditableDetailTableViewCell.h"
#import "SettingsPresenter.h"
#import "AlertViewPresenter.h"
#import "SettingsAdapter.h"
#import "AccountModel.h"
#import "Show.h"
#import "SelectableItemTableViewController.h"
#import "TransportProtocolEnum.h"
#import "CommonTableViewCell.h"
#import "PasswordTableViewCell.h"
#import "TablePresenter.h"

@interface LoginViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIGestureRecognizerDelegate>

@property AccountModel* accountModel;

@property (weak, nonatomic) IBOutlet UIView *mainView;
@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UIView *bottomView;

@property UITextField *currentTextField;

@property (nonatomic) SettingsPresenter* settingsPresenter;

@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet UIButton *buttonLogin;
- (IBAction)loginButtonTapped:(UIButton *)sender;

@property (weak, nonatomic) IBOutlet UIView *bottomContainerSubview;
@property (weak, nonatomic) IBOutlet UILabel *informationAboutPresenceLabel;
@property (weak, nonatomic) IBOutlet UISwitch *informationAboutPresenceSwitch;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableViewWidthConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftTableViewOffsetConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightTableViewOffsetConstraint;

@end
