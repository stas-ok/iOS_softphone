//
//  Vcard.h
//  alle-ios
//
//  Created by Stas Okunskiy on 26.08.16.
//  Copyright © 2016 Stas Okunskiy "Svetets". All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@class NumberType;

NS_ASSUME_NONNULL_BEGIN

extern NSString * const kVcardEntityName;

extern NSString * const kVcardComplexTypeEntityName;

extern NSString * const kContactPhoneDictionaryNumber;
extern NSString * const kContactPhoneDictionaryLabel;

extern NSString * const kVcardKindGroup;
extern NSString * const kVcardKindIndividual;

extern NSString * const kDomainContactType;
extern NSString * const kCommonContactType;
extern NSString * const kPersonalContactType;
extern NSString * const kMobileContactType;
extern NSString * const kTemporaryContactType;

@class CategoriesType, NumberType;

@interface Vcard : NSManagedObject

/* array of NSString * */
- (NSArray *) categoryTypes;
/* set of NSDictionary * */
- (NSSet *) phones;
/* set of NSDictionary * */
- (NSSet *) sip;

- (NSString *) phoneForSearchString: (NSString *) searchString;
- (NSDictionary *) phoneDictionaryForSearchString: (NSString *) searchString ;

- (BOOL) shouldBeNonvolatile;

@end

NS_ASSUME_NONNULL_END

#import "Vcard+CoreDataProperties.h"
