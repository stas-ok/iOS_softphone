//
//  BasicPresenter.h
//  softphone
//
//  Created by Anton Shavarin on 31/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface BasicPresenter : NSObject

+ (BasicPresenter*) sharedPresenter;

- (NSMutableAttributedString *) attributedStringForDetailsLabelWithSearch: (NSString *) textString withPhoneDictionary: (NSDictionary *) phoneDictionary;
- (void) removePrefixes: (UILabel*) label;

@end

NS_ASSUME_NONNULL_END
