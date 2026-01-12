//
//  HistoryRecordTableViewCell.m
//  softphone
//
//  Created by Anton Shavarin on 03/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "HistoryRecordTableViewCell.h"

@implementation HistoryRecordTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.contentView.backgroundColor = StyleApp.editControlColor;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
