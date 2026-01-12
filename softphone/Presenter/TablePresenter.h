//
//  TablePresenter.h
//  softphone
//
//  Created by Anton Shavarin on 19/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TablePresenter : NSObject

+ (TablePresenter*) sharedPresenter;

- (void) removeBottomWhiteLine: (UITableView*) tableView;

- (void) presetTableViewConstraints:(NSLayoutConstraint*) widthConstraint LeftOffset: (NSLayoutConstraint*) leftOffsetConstraint RightOffset: (NSLayoutConstraint*) rightOffsetConstraint;

@end

NS_ASSUME_NONNULL_END
