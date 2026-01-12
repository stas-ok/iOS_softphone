//
//  GroupType.m
//  softphone
//
//  Created by mikhailov on 08.08.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import "GroupType.h"
#import "IndividualType.h"

NSString * const kGroupTypeEntityName         = @"GroupType";
@implementation GroupType

@dynamic participants;


- (void)addParticipantsObject:(IndividualType *)value
{
  NSMutableOrderedSet * tmpSet = [self mutableOrderedSetValueForKey: @"participants"];
  [tmpSet addObject: value];
}

@end
