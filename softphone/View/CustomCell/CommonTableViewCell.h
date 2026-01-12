//
//  CommonTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 27/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CommonTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *detailLabel;
@property (weak, nonatomic) IBOutlet UIImageView *disclosureImageView;

@end
