//
//  ConstactsPresenter.h
//  softphone
//
//  Created by Anton Shavarin on 25/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import "TagType.h"
#import "ContactTableViewCell.h"
#import "GroupContactTableViewCell.h"
#import "BasicPresenter.h"

@interface ContactsPresenter : NSObject

+ (ContactsPresenter*) sharedPresenter;

- (UIView*) presetContactsHeaderView: (GroupContactTableViewCell*) cell ShouldDislosureBeSelected: (BOOL) shouldDislosureBeSelected AllowsSectionTap: (BOOL) allowsSectionTap IsATC: (BOOL) isATC GroupType: (GroupType*) groupType andTag: (NSInteger) tag;

- (void) setDetailsCell: (UITableViewCell*) cell;
- (void) setContactCell: (ContactTableViewCell*) cell withVcard:(Vcard*) vcard;
- (void) setContactCell: (ContactTableViewCell*) cell withVcard:(Vcard*) vcard WithSearchString: (NSString*) searchString;
- (void) setCardProfileCellStyle: (UITableViewCell*) cell;
- (void) setSwitcherStyle: (UISwitch*) switchButton;
- (void) setHeaderBackgroundColor: (UIView*) view;

@end


