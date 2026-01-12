//
//  HistoryPresenter.h
//  softphone
//
//  Created by Anton Shavarin on 03/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import "HistoryRecordTableViewCell.h"
#import "RMPhoneFormat.h"
#import "NSAttributedString+Highlighting.h"
#import "NSDate+Utilities.h"
#import "CommonTableViewCell.h"
#import "BasicPresenter.h"

@interface HistoryPresenter : NSObject

+ (HistoryPresenter*) sharedPresenter;

- (void) fillHistoryCell:(HistoryRecordTableViewCell*) cell WithData: (CallHistoryType*) history;
- (void) fillHistoryCell:(CommonTableViewCell*) cell withVCard: (Vcard*) vcard andSearchString: (NSString*) searchString;

@end

