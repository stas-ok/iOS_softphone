//
//  GroupContactTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 04/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GroupContactTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *fullnameLabel;
@property (weak, nonatomic) IBOutlet UIButton *disclosureButton;
@property (weak, nonatomic) IBOutlet UIButton *phoneButton;
@property (weak, nonatomic) IBOutlet UIButton *groupCallButton;


@end

NS_ASSUME_NONNULL_END
