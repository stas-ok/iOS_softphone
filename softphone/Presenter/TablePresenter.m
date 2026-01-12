//
//  TablePresenter.m
//  softphone
//
//  Created by Anton Shavarin on 19/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "TablePresenter.h"

@implementation TablePresenter

+ (TablePresenter*) sharedPresenter {
    static TablePresenter *sharedPresenter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedPresenter = [[TablePresenter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedPresenter;
}

- (void) removeBottomWhiteLine: (UITableView*) tableView {
    tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
}

- (void)presetTableViewConstraints:(NSLayoutConstraint *)widthConstraint LeftOffset:(NSLayoutConstraint *)leftOffsetConstraint RightOffset:(NSLayoutConstraint *)rightOffsetConstraint {
    widthConstraint.constant = -40;
    leftOffsetConstraint.constant = 20;
    rightOffsetConstraint.constant = 20;
}

@end
