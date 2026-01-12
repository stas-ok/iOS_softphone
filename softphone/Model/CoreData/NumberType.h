//
//  NumberType.h
//  softphone
//
//  Created by mikhailov on 22.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

extern NSString * const kNumberTypeEntityName;

@class UseType, Vcard, VcardsStoreEntity;


extern NSString * const kPhoneTypeInner;
extern NSString * const kPhoneTypeHome;
extern NSString * const kPhoneTypeWork;
extern NSString * const kPhoneTypeCell;
extern NSString * const kPhoneTypeSip;
extern NSString * const kPhoneTypeFax;
extern NSString * const kPhoneTypeVoice;

@interface NumberType : NSManagedObject

@property (nonatomic, retain) NSNumber * favorite;
@property (nonatomic, retain) NSNumber * index;
@property (nonatomic, retain) NSString * schema;
@property (nonatomic, retain) NSString * searchUri;
@property (nonatomic, retain) NSString * type;
@property (nonatomic, retain) NSString * uri;
@property (nonatomic, retain) NSDate *  update;

@property (nonatomic, retain) Vcard *contact;
- (NSString *) displayValue;
@end

