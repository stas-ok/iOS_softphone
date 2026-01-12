//
//  SelectableItemTableViewController.h
//  softphone
//
//  Created by Anton Shavarin on 29/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SettingsPresenter.h"
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>
#import "AccountModel.h"
#import "AccountTableViewController.h"
#import "LoginViewController.h"

@interface SelectableItemTableViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property AccountModel* passedAccountModel;

@property NSArray* listOfItems;
@property NSUInteger numberOfRows;
@property NSString* type;
@property SettingsPresenter* settingsPresenter;
@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *widthTableViewConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftTableViewOffsetConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightTableViewOffsetConstraint;

@end
