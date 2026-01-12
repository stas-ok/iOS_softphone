//
//  Vcard.m
//  alle-ios
//
//  Created by Stas Okunskiy on 26.08.16.
//  Copyright © 2016 Stas Okunskiy "Svetets". All rights reserved.
//

#import "Vcard.h"
#import "NumberType.h"
#import "AppDelegate.h"
#import "Parsed.h"

NSString *const kVcardEntityName = @"Vcard";
NSString * const kVcardKindGroup = @"group";
NSString * const kVcardKindIndividual = @"individual";

NSString * const kVcardComplexTypeEntityName  = @"Vcard";

NSString * const kDomainContactType = @"Домен";
NSString * const kCommonContactType = @"ОбщаяАдреснаяКнига";
NSString * const kPersonalContactType = @"ЛичнаяАдреснаяКнига";
NSString * const kMobileContactType = @"ЛокальныеКонтакты";
NSString * const kTemporaryContactType = @"Неизвестные контакты";

NSString * const kContactPhoneDictionaryNumber = @"number";
NSString * const kContactPhoneDictionaryLabel = @"label";

@implementation Vcard
- (NSArray *) categoryTypes{
    return [self.categories componentsSeparatedByString:@" "];
}



- (NSSet *) phones {
    NSMutableSet * set = [NSMutableSet new ];
    for(NumberType * number in [self.tels allObjects])
    {
        if([number.uri hasPrefix:kSchemeSip])
            continue;
        NSDictionary * dict = @{kContactPhoneDictionaryNumber: number.uri,
                                kContactPhoneDictionaryLabel : number.type};
        [set addObject:dict];
    }
    return set;
}


- (NSSet *) sip {
    NSMutableSet * set = [NSMutableSet new ];
    for(NumberType * number in [self.tels allObjects]){
        if([number.uri hasPrefix:kSchemeSip] == NO)
            continue;
        NSDictionary * dict = @{kContactPhoneDictionaryNumber: number.uri,
                                kContactPhoneDictionaryLabel : number.type};
        [set addObject:dict];
    }
    return set;
}

- (NSDictionary *) phoneDictionaryForSearchString: (NSString *) searchString{

    NSDictionary * result = nil;
    for( NumberType * tel in self.tels){
        ParsedUri * parsed = [tel.uri parseUri];
        result = @{ kContactPhoneDictionaryNumber: tel.uri,
                    kContactPhoneDictionaryLabel: tel.type };
        if( [parsed.scheme isEqualToString:@"tel"] ){
            NSUInteger index = 0;
            if( [parsed.number length] >= 10)
                index = [parsed.number length] - 10;
            NSString * number = [parsed.number substringFromIndex: index];
            if( [number rangeOfString:searchString].location != NSNotFound){
                break;
            }
        }
        NSString * digits = [parsed.username strippedDigits];
        if( [digits length] >= 10){
            NSUInteger index = digits.length - 10;
            NSString * number = [digits substringFromIndex: index];
            if( [number rangeOfString:searchString].location != NSNotFound){
                break;
            }
        }
        
        if( [parsed.username rangeOfString:searchString].location != NSNotFound || [parsed.hostname rangeOfString:searchString].location != NSNotFound){
            break;
        }
        result = nil;
    }
    return result;
}

- (NSString *) phoneForSearchString: (NSString *) searchString{
    NSDictionary * dict = [self phoneDictionaryForSearchString:searchString];
    if( dict)
        return dict[kContactPhoneDictionaryNumber];
    return nil;
}

- (BOOL) shouldBeNonvolatile{
    return [self.presence boolValue] | [self.favorite boolValue];
}


@end
