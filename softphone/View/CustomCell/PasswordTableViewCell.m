//
//  PasswordTableViewCell.m
//  softphone
//
//  Created by Anton Shavarin on 09/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "PasswordTableViewCell.h"

@implementation PasswordTableViewCell

@synthesize isPasswordShown;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.detailTextField.secureTextEntry = YES;
    isPasswordShown = NO;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    // Configure the view for the selected state
}

@end
