//
//  Vcard+CoreDataProperties.h
//  alle-ios
//
//  Created by Stas Okunskiy on 26.08.16.
//  Copyright © 2016 Stas Okunskiy "Svetets". All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

#import "Vcard.h"

NS_ASSUME_NONNULL_BEGIN


@interface Vcard (CoreDataProperties)

@property (nonatomic, retain) NSNumber * isSync;
@property ( nonatomic, retain)NSString * organization;
@property (nonatomic, retain) NSNumber * isLocal;
@property ( nonatomic, retain)NSString * categories;
@property ( nonatomic, retain)NSString * email;
@property ( nonatomic, retain)NSNumber * favorite;
@property (nonatomic, retain) NSString * firstName;
@property ( nonatomic, retain)NSString * overhead;
@property (nonatomic, retain) NSString * fullName;
@property ( nonatomic, retain)NSString * identifier;
@property (nonatomic, retain) NSNumber * index;
@property (nonatomic, retain) NSString * imppUri;
@property (nonatomic, retain) NSString * kind;
@property (nonatomic, retain) NSString * lastName;
@property (nonatomic, retain) NSString * middleName;
@property (nonatomic, retain) NSNumber * presence;
@property (nonatomic, retain) NSString * searchName;
@property (nonatomic, retain) NSData   * thumbnailImageData;
@property (nonatomic, retain) NSData   * imageData;
@property (nonatomic, retain) NSString * uid;
@property (nonatomic, retain) NSDate   * updateDate;
@property (nonatomic, retain) NSMutableSet<NumberType *> * tels;

@end

@interface Vcard (CoreDataGeneratedAccessors)

- (void)addNumRefObject:(NumberType *)value;
- (void)removeNumRefObject:(NumberType *)value;
- (void)addNumRef:(NSSet<NumberType *> *)values;
- (void)removeNumRef:(NSSet<NumberType *> *)values;

@end

NS_ASSUME_NONNULL_END
