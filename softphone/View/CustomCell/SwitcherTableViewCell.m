//
//  SwitcherTableViewCell.m
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "SwitcherTableViewCell.h"

@implementation SwitcherTableViewCell

@synthesize labelTitleString, isSwitched;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    [self.switcher setTintColor:StyleApp.greenColor];
    [self.switcher setOnTintColor:StyleApp.greenColor];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setIsSwitched:(BOOL)isSwitched {
    if (isSwitched) {
        [self.switcher setOn:YES animated:YES];
    }
    else {
        [self.switcher setOn:NO animated:YES];
    }
}

- (void)setLabelTitleString:(NSString *)labelTitleString {
    self.labelTitleString = labelTitleString;
}

@end
