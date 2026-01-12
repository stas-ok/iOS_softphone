//
//  VideoQualityTableViewController.h
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SwitcherTableViewCell.h"
#import "SelectableItemTableViewController.h"
#import "TablePresenter.h"

@interface VideoQualityTableViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableViewWidthConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftTableViewOffsetConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightTableViewOffsetConstaraint;

@end
