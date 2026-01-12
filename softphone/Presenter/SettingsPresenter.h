//
//  SettingsPresenter.h
//  softphone
//
//  Created by Anton Shavarin on 29/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "EditableDetailTableViewCell.h"
#import "AccountModel.h"
#import <QuartzCore/QuartzCore.h>
#import "SwitcherTableViewCell.h"
#import "CommonTableViewCell.h"
#import "PasswordTableViewCell.h"

@interface SettingsPresenter : NSObject

- (void) showNewMessages: (NSUInteger) count inCell: (UITableViewCell*) cell;
- (void) fillAccountModelWithData: (AccountModel*) model;
- (void) fillSettingsStoreWithAccountModel: (AccountModel*) model;
- (void) setDetailCellStyle: (UITableViewCell*) cell;
- (void) setPasswordCell: (PasswordTableViewCell*) cell;
- (void) setCommonCellStyle: (UITableViewCell*) cell;
- (void) setDisclosureCellStyle: (UITableViewCell*) cell;
- (void) setLoginTopViewStyle: (UIView*) topView andTitleLabel:(UILabel*)titleLabel;
- (void) setLoginButtonStyle: (UIButton*) loginButton;
- (void) presetSwitcherCell: (SwitcherTableViewCell*) cell;
- (void) setSettingsHeaderStyle: (UIView*) view;
- (void) setHeaderBackgroundColor: (UIView*) view;
- (void) changePasswordSecureState: (PasswordTableViewCell*) cell;
- (void) setCellEdges: (UITableViewCell*) cell forTableView: (UITableView*) tableView andIndexPath: (NSIndexPath*) indexPath;

@end
