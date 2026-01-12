//
//  ConversationType.m
//  softphone
//
//  Created by mikhailov on 22.01.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import "ConversationType.h"
#import "MessageType.h"
#import "ConversationType.h"
#import "IndividualType.h"

@implementation ConversationType
@dynamic lastModified;
@dynamic impp;
@dynamic messages;

- (NSUInteger) newMessagesCount
{
  NSPredicate * predciate = [NSPredicate predicateWithFormat:@"isNew==%@", @(YES)];
  return [[self.messages filteredOrderedSetUsingPredicate:predciate] count];
}

- (void) resetNewMessages
{
  NSPredicate * predciate = [NSPredicate predicateWithFormat:@"isNew==%@", @(YES)];
  NSOrderedSet * newMessages = [self.messages filteredOrderedSetUsingPredicate:predciate];
  for( MessageType * message in newMessages)
  {
    message.isNew = @(NO);
  }
}

@end
