//
//  PasswordTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 09/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PasswordTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UITextField *detailTextField;
@property (weak, nonatomic) IBOutlet UIButton *showPasswordButton;

@property BOOL isPasswordShown;

@end

NS_ASSUME_NONNULL_END
