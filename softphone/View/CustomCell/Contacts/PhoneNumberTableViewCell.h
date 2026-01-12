//
//  PhoneNumberTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 19/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PhoneNumberTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIButton *videoCallButton;
@property (weak, nonatomic) IBOutlet UIButton *audioCallButton;
@property (weak, nonatomic) IBOutlet UIView *separatorView;
@property (weak, nonatomic) IBOutlet UILabel *titleNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *detailNumberLabel;

@property (nonatomic, strong) NSString* linkedUri;

@end

NS_ASSUME_NONNULL_END
