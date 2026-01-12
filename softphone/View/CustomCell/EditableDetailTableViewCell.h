//
//  EditableDetailTableViewCell.h
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

IB_DESIGNABLE
@interface EditableDetailTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *labelTitle;
@property (weak, nonatomic) IBOutlet UITextField *textFieldDetail;

@property IBInspectable (nonatomic) NSString* titleString;
@property IBInspectable (nonatomic) NSString* detailString;

@end
