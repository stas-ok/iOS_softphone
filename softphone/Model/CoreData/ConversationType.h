//
//  ConversationType.h
//  softphone
//
//  Created by mikhailov on 22.01.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@class MessageType, IndividualType;

extern NSString * const kConversationTypeEntityName;

@interface ConversationType : NSManagedObject
@property (nonatomic, retain) NSString * impp;
@property (nonatomic, retain) NSDate * lastModified;
@property (nonatomic, retain) NSOrderedSet * messages;
- (NSUInteger) newMessagesCount;
- (void) resetNewMessages;
@end

@interface ConversationType (CoreDataGeneratedAccessors)
- (void)insertObject:(MessageType *)value inMessagesAtIndex:(NSUInteger)idx;
- (void)removeObjectFromMessagesAtIndex:(NSUInteger)idx;
- (void)insertMessages:(NSArray *)value atIndexes:(NSIndexSet *)indexes;
- (void)removeMessagesAtIndexes:(NSIndexSet *)indexes;
- (void)replaceObjectInMessagesAtIndex:(NSUInteger)idx withObject:(MessageType *)value;
- (void)replaceMessagesAtIndexes:(NSIndexSet *)indexes withMessages:(NSArray *)values;
- (void)addMessagesObject:(MessageType *)value;
- (void)removeMessagesObject:(MessageType *)value;
- (void)addMessages:(NSOrderedSet *)values;
- (void)removeMessages:(NSOrderedSet *)values;
@end

