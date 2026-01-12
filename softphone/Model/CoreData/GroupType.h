//
//  GroupType.h
//  softphone
//
//  Created by mikhailov on 08.08.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "Vcard.h"

@class IndividualType;

extern NSString * const kGroupTypeEntityName;

@interface GroupType : Vcard

@property (nonatomic, retain) NSOrderedSet *participants;
@end

@interface GroupType (CoreDataGeneratedAccessors)

- (void)insertObject:(IndividualType *)value inParticipantsAtIndex:(NSUInteger)idx;
- (void)removeObjectFromParticipantsAtIndex:(NSUInteger)idx;
- (void)insertParticipants:(NSArray *)value atIndexes:(NSIndexSet *)indexes;
- (void)removeParticipantsAtIndexes:(NSIndexSet *)indexes;
- (void)replaceObjectInParticipantsAtIndex:(NSUInteger)idx withObject:(IndividualType *)value;
- (void)replaceParticipantsAtIndexes:(NSIndexSet *)indexes withParticipants:(NSArray *)values;
- (void)addParticipantsObject:(IndividualType *)value;
- (void)removeParticipantsObject:(IndividualType *)value;
- (void)addParticipants:(NSOrderedSet *)values;
- (void)removeParticipants:(NSOrderedSet *)values;
@end
