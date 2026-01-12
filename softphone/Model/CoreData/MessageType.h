//
//  MessageType.h
//  softphone
//
//  Created by mikhailov on 22.01.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class ConversationType;

extern NSString * const kMessageTypeEntityName;

extern NSString * const kDeliverStatusOk;
extern NSString * const kDeliverStatusFail;

@interface MessageType : NSManagedObject

@property (nonatomic, retain) NSDate * date;
@property (nonatomic, retain) NSString * deliverStatus;
@property (nonatomic, retain) NSNumber * incoming;
@property (nonatomic, retain) NSNumber * isNew;
@property (nonatomic, retain) NSNumber * msgID;
@property (nonatomic, retain) NSString * text;
@property (nonatomic, retain) ConversationType *conversation;

@end
