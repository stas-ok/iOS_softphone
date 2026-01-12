//
//  StatusVC.h
//  x-phone
//
//  Created by Stas Okunskiy on 24.08.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface StatusVC : UIViewController <
    UITableViewDelegate,
    UITableViewDataSource
>


@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet UIView *blurView;

@end
