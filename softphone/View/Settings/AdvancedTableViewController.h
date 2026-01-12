//
//  AdvancedTableViewController.h
//  softphone
//
//  Created by Anton Shavarin on 31/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SettingsPresenter.h"
#import "TablePresenter.h"

@interface AdvancedTableViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property SettingsPresenter* settingsPresenter;

@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableViewWidthConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftTableViewOffsetConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightTableViewOffsetConstraint;


@end
