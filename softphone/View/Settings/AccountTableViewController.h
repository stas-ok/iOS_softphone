//
//  AccountTableViewController.h
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "EditableDetailTableViewCell.h"
#import "SettingsPresenter.h"
#import "AccountModel.h"
#import "SelectableItemTableViewController.h"
#import "TransportProtocolEnum.h"
#import "PasswordTableViewCell.h"

@interface AccountTableViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIGestureRecognizerDelegate>

@property (nonatomic) BOOL isEditingEnabled;
@property (nonatomic) SettingsPresenter* settingsPresenter;

@property (nonatomic) AccountModel* oldAccountModel;
@property (nonatomic) AccountModel* currentAccountModel;
@property (nonatomic, strong) id currentFirstResponder;

@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableViewWidthConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftTableViewOffsetConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightTableViewOffsetConstraint;


- (IBAction)buttonEditTapped:(UIButton *)sender;

@end
