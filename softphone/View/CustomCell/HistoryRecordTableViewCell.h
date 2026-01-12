//
//  HistoryRecordTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 03/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

@interface HistoryRecordTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *fullnameRecordLabel;
@property (weak, nonatomic) IBOutlet UILabel *datetimeRecordLabel;
@property (weak, nonatomic) IBOutlet UIButton *infoRecordButton;
@property (weak, nonatomic) IBOutlet UILabel *phoneRecordLabel;
@property (weak, nonatomic) IBOutlet UIImageView *calltypeRecordImageView;


@end
