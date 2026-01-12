//
//  BasicPresenter.m
//  softphone
//
//  Created by Anton Shavarin on 31/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "BasicPresenter.h"

@implementation BasicPresenter

+ (BasicPresenter*) sharedPresenter {
    static BasicPresenter *sharedPresenter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedPresenter = [[BasicPresenter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedPresenter;
}

- (NSMutableAttributedString *) attributedStringForDetailsLabelWithSearch: (NSString *) searchString withPhoneDictionary: (NSDictionary *) phoneDictionary
{
    NSString * number    = phoneDictionary[kContactPhoneDictionaryNumber];
    NSString* numberString = [self getRemovedPrefixesString:number];
    NSString * typeLabel = phoneDictionary[kContactPhoneDictionaryLabel];
    NSRange matchingRange = [numberString rangeOfString:searchString options:NSCaseInsensitiveSearch];
    
    NSMutableAttributedString * detail = [[NSMutableAttributedString alloc] initWithString:numberString];
    NSAttributedString * type = [[NSAttributedString alloc] initWithString: [NSString stringWithFormat:@" (%@)",
                                                                             NSLocalizedString(typeLabel, @"Localized type name")]
                                                                attributes:nil];
    [detail beginEditing];
    [detail addAttribute: NSFontAttributeName
                   value:[UIFont fontWithName:@"HelveticaNeue-Bold" size:18.0f]
                   range:matchingRange];
    [detail endEditing];
    [detail appendAttributedString:type];
    return detail;
}

- (void) removePrefixes: (UILabel*) label {
    if ([label.text hasPrefix:@"tel:"]) {
        label.text = [label.text substringFromIndex:[@"tel:" length]];
    }
    
    if ([label.text hasPrefix:@"sip:"]) {
        label.text = [label.text substringFromIndex:[@"sip:" length]];
    }
}

// private
- (NSString*) getRemovedPrefixesString: (NSString*) string {
    NSString* result = string;
    
    if ([string hasPrefix:@"tel:"]) {
        result = [string substringFromIndex:[@"tel:" length]];
    }
    
    if ([string hasPrefix:@"sip:"]) {
        result = [string substringFromIndex:[@"sip:" length]];
    }
    
    return result;
}

@end
