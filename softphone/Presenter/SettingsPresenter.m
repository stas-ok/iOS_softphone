//
//  SettingsPresenter.m
//  softphone
//
//  Created by Anton Shavarin on 29/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "SettingsPresenter.h"

@implementation SettingsPresenter

- (void) showNewMessages: (NSUInteger) count inCell: (UITableViewCell*) cell {
    NSString * text = nil;
    if( count )
    {
        switch( count % 10)
        {
            default:
            case 0:
            case 5:
            case 6:
            case 7:
            case 8:
            case 9:
                text = [NSString stringWithFormat:@"%@ %lu", NSLocalizedString(@"multiple new messages", "multiple new messages"), (unsigned long)count];
                break;
            case 1:
                text = [NSString stringWithFormat:@"%@", NSLocalizedString(@"single new message", "single new message")];
                break;
            case 2:
            case 3:
            case 4:
                text = [NSString stringWithFormat:@"%@ %lu", NSLocalizedString(@"multiple new messages4", "multiple new messages"), (unsigned long)count];
                break;
        };
    }
    else {
        text = NSLocalizedString(@"No new messages", "No new messages");
    }
    
    cell.detailTextLabel.text = text;
}

- (void) fillAccountModelWithData: (AccountModel*) model {
    model.login = [SettingsManager.sharedSettingsManager AccountSipLogin] ;
    model.domain = [SettingsManager.sharedSettingsManager AccountSipDomain];
    model.password = [SettingsManager.sharedSettingsManager AccountSipPassword];
    model.sipPort = [SettingsManager.sharedSettingsManager AccountSipPort];
    model.sipTransport = [SettingsManager.sharedSettingsManager AccountSipTransport];
    model.sipExpiry = [SettingsManager.sharedSettingsManager AccountSipExpiry];
}

- (void) fillSettingsStoreWithAccountModel: (AccountModel*) model {
    [SettingsManager.sharedSettingsManager saveParameter:kEncryptedAccountSipAccount withValue:model.login];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipDomain withValue:model.domain];
    [SettingsManager.sharedSettingsManager saveParameter:kEncryptedAccountSipPassword withValue:model.password];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipTransport withValue:model.sipTransport];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipPort withValue:model.sipPort];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipExpiry withValue:model.sipExpiry];
    [SettingsManager.sharedSettingsManager saveSettings];
}

- (void) setDetailCellStyle: (UITableViewCell*) cell {
    [self setSeparatorForCell:cell];
    
    if ([cell isKindOfClass:[EditableDetailTableViewCell class]]) {
        EditableDetailTableViewCell* editableCell = (EditableDetailTableViewCell*)cell;
//        [editableCell.textFieldDetail setFont:[UIFont fontWithName:@"HelveticaNeue-Light" size:18.0f]];
        [editableCell.textFieldDetail setTextColor: StyleApp.defaultTextColor];
        [editableCell.labelTitle setTextColor: StyleApp.secondaryTextColor];
        [editableCell setBackgroundColor:StyleApp.editControlColor];
        editableCell.textFieldDetail.autocorrectionType = UITextAutocorrectionTypeNo;
        editableCell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    else {
//        [cell.detailTextLabel setFont:[UIFont fontWithName:@"HelveticaNeue-Light" size:18.0f]];
        [cell.detailTextLabel setTextColor: StyleApp.defaultTextColor];
        [cell setBackgroundColor:StyleApp.editControlColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
}

- (void) setPasswordCell:(PasswordTableViewCell *)cell {
    [cell.titleLabel setTextColor: StyleApp.secondaryTextColor];
    [cell.detailTextField setTextColor: StyleApp.defaultTextColor];
    [cell setBackgroundColor:StyleApp.editControlColor];
    cell.detailTextField.autocorrectionType = UITextAutocorrectionTypeNo;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
}

- (void) setCommonCellStyle: (UITableViewCell*) cell {
    [cell setBackgroundColor:StyleApp.editControlColor];
    [self setSeparatorForCell:cell];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    if ([cell isKindOfClass:[CommonTableViewCell class]]) {
        CommonTableViewCell* commonCell = (CommonTableViewCell*)cell;
        commonCell.detailLabel.textColor = StyleApp.defaultTextColor;
        commonCell.titleLabel.textColor = StyleApp.secondaryTextColor;
    }
    else {
        cell.detailTextLabel.textColor = StyleApp.defaultTextColor;
        if (cell.detailTextLabel == nil || cell.detailTextLabel.text == nil || [cell.detailTextLabel.text isEqualToString:@""]) {
            cell.textLabel.textColor = StyleApp.defaultTextColor;
        }
        else {
            cell.textLabel.textColor = StyleApp.secondaryTextColor;
        }
    }
}

- (void) setDisclosureCellStyle: (UITableViewCell*) cell {
    [self setSeparatorForCell:cell];
    [cell setBackgroundColor:StyleApp.editControlColor];
    
    // detail is Main ---- Detail
    // both labels should be same color
    [cell.textLabel setTextColor:StyleApp.defaultTextColor];
    [cell.detailTextLabel setTextColor:StyleApp.defaultTextColor];
    
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
}

// private
- (void) setSeparatorForCell: (UITableViewCell*) cell {
    cell.preservesSuperviewLayoutMargins = false;
    cell.separatorInset = UIEdgeInsetsZero;
    cell.layoutMargins = UIEdgeInsetsZero;
}

- (void) setLoginTopViewStyle: (UIView*) topView andTitleLabel:(UILabel*)titleLabel {
    topView.backgroundColor = StyleApp.navigationColor;
    titleLabel.textColor = StyleApp.defaultTextColor;
    [self boldFontForLabel:titleLabel];
}

- (void) setLoginButtonStyle: (UIButton*) loginButton {
    [loginButton setTitleColor:StyleApp.navigationColor forState:UIControlStateNormal];
    loginButton.layer.cornerRadius = 10; // this value vary as per your desire
    loginButton.layer.borderColor = [StyleApp.navigationColor CGColor];
    loginButton.layer.borderWidth = 2.0;
    loginButton.titleLabel.font = [UIFont systemFontOfSize:18];
    loginButton.clipsToBounds = YES;
}


// private
-(void) boldFontForLabel:(UILabel *)label{
    @try {
        UIFont *currentFont = label.font;
        UIFont *newFont = [UIFont fontWithName:[NSString stringWithFormat:@"%@-Bold",currentFont.fontName] size:currentFont.pointSize];
        
        if (newFont != nil) {
            label.font = newFont;
        }
    }
    @catch(NSException* ex) {
        DDLogDebug(@"%@", ex.reason);
    }
}

- (void) presetSwitcherCell:(SwitcherTableViewCell*) cell {
    [self setSeparatorForCell:cell];
    [cell setBackgroundColor:StyleApp.editControlColor];
    [cell.labelTitle setTextColor:StyleApp.defaultTextColor];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
}

- (void)setSettingsHeaderStyle:(UIView *)view {
    UITableViewHeaderFooterView *tableViewHeaderFooterView = (UITableViewHeaderFooterView *)view;
    tableViewHeaderFooterView.textLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:16.0f];
    tableViewHeaderFooterView.textLabel.textColor = StyleApp.defaultTextColor;
    [tableViewHeaderFooterView.textLabel setLayoutMargins:UIEdgeInsetsMake(tableViewHeaderFooterView.textLabel.layoutMargins.top, 0, tableViewHeaderFooterView.textLabel.layoutMargins.bottom, tableViewHeaderFooterView.textLabel.layoutMargins.right)];
    
    [self setHeaderBackgroundColor:view];
}

- (void) setHeaderBackgroundColor: (UIView*) view {
    UITableViewHeaderFooterView *tableViewHeaderFooterView = (UITableViewHeaderFooterView *)view;
    tableViewHeaderFooterView.backgroundView = ({
        UIView * view = [[UIView alloc] initWithFrame:tableViewHeaderFooterView.bounds];
        view.backgroundColor = StyleApp.navigationColor;
        view;
    });
}

- (void)changePasswordSecureState:(PasswordTableViewCell *)cell {
    if (cell.isPasswordShown) {
        [cell.showPasswordButton setImage:[UIImage imageNamed:@"ic_hide_passWhite"] forState:UIControlStateNormal];
    }
    else {
        // this is a starting value
        [cell.showPasswordButton setImage:[UIImage imageNamed:@"ic_show_passWhite"] forState:UIControlStateNormal];
    }
    
    // reverse value
    cell.detailTextField.secureTextEntry =cell.isPasswordShown;
    // change to opposite
    cell.isPasswordShown = !cell.isPasswordShown;
}

- (void)setCellEdges:(UITableViewCell *)cell forTableView:(UITableView *)tableView andIndexPath:(NSIndexPath *)indexPath {
    // first
    if (indexPath.row == 0 && [tableView numberOfRowsInSection:indexPath.section] > 1) {
        UIBezierPath *maskPath = [UIBezierPath
                                  bezierPathWithRoundedRect:cell.bounds
                                  byRoundingCorners:(UIRectCornerTopLeft | UIRectCornerTopRight)
                                  cornerRadii:CGSizeMake(10, 10)
                                  ];

        CAShapeLayer *maskLayer = [CAShapeLayer layer];

        maskLayer.frame = cell.bounds;
        maskLayer.path = maskPath.CGPath;

        cell.layer.mask = maskLayer;
    }
    // last
    else if ([tableView numberOfRowsInSection:indexPath.section] > 1 && indexPath.row == [tableView numberOfRowsInSection:indexPath.section]-1) {
        UIBezierPath *maskPath = [UIBezierPath
                                  bezierPathWithRoundedRect:cell.bounds
                                  byRoundingCorners:(UIRectCornerBottomLeft | UIRectCornerBottomRight)
                                  cornerRadii:CGSizeMake(10, 10)
                                  ];

        CAShapeLayer *maskLayer = [CAShapeLayer layer];

        maskLayer.frame = cell.bounds;
        maskLayer.path = maskPath.CGPath;

        cell.layer.mask = maskLayer;
    }
    // The only cellin section
    else if ([tableView numberOfRowsInSection:indexPath.section] == 1) {
        UIBezierPath *maskPath = [UIBezierPath
                                  bezierPathWithRoundedRect:cell.bounds
                                  byRoundingCorners:(UIRectCornerBottomLeft | UIRectCornerBottomRight | UIRectCornerTopLeft | UIRectCornerTopRight)
                                  cornerRadii:CGSizeMake(10, 10)
                                  ];
        
        CAShapeLayer *maskLayer = [CAShapeLayer layer];
        
        maskLayer.frame = cell.bounds;
        maskLayer.path = maskPath.CGPath;
        
        cell.layer.mask = maskLayer;
    }
}

@end
