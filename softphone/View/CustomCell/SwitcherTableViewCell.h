//
//  SwitcherTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

IB_DESIGNABLE
@interface SwitcherTableViewCell : UITableViewCell


@property (weak, nonatomic) IBOutlet UILabel *labelTitle;
@property (weak, nonatomic) IBOutlet UISwitch *switcher;

@property IBInspectable (nonatomic) NSString* labelTitleString;
@property IBInspectable (nonatomic) BOOL isSwitched;
@property (weak, nonatomic) IBOutlet UIImageView *favouritesImageView;

@end
