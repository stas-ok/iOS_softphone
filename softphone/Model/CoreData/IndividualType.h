//
//  IndividualType.h
//  softphone
//
//  Created by mikhailov on 08.08.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "Vcard.h"

@class GroupType;


extern NSString * const kIndividualTypeEntityName;
@interface IndividualType : Vcard
@property (nonatomic, retain) NSSet *groups;
@property (nonatomic, retain) NSNumber * recordID;
- (NSSet *) groupNames;

@end

@interface IndividualType (CoreDataGeneratedAccessors)

- (void)addGroupsObject:(GroupType *)value;
- (void)removeGroupsObject:(GroupType *)value;
- (void)addGroups:(NSSet *)values;
- (void)removeGroups:(NSSet *)values;

@end
